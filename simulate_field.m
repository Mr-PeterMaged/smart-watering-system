function r = simulate_field(w,strategy,o)
%SIMULATE_FIELD  One season of the real field (hourly) with a chosen watering strategy.
% strategy: 'timer', 'threshold', 'balance' (no forecast) or 'forecast'. o: optional struct with
% noise, offline (share of hours without network), stuck (hour from which the sensor is frozen), seed.
d = struct('noise',0.012,'offline',0.05,'stuck',inf,'seed',1,'log',false); if nargin>2, for f = fieldnames(o)', d.(f{1}) = o.(f{1}); end, end, rng(d.seed); p = field_params(); q = p; for f = fieldnames(p)', q.(f{1}) = double(p.(f{1})); end
N = min(numel(w.et0),24*145); M = 25; uni = max(0.7,1+0.08*randn(1,M)); cap = max(0.75,1+0.10*randn(1,M)); D = zeros(1,M)+5; s = single([5;0]); r = struct('water',0,'rain',0,'drain',0,'stress',0,'et',0,'pot',0); left = 0; off = false; L = zeros(N,6); held = single(0); In = zeros(N,9,'single');
for k = 1:N
    day = (k-1)/24; [kc,taw,raw] = crop_state(day,q); T = taw*cap; hr = mod(w.hour(k)+1,24); th = q.fc-D(1)/T(1)*(q.fc-q.wp)+d.noise*randn; if k>=d.stuck, if k==d.stuck, held = single(th); end, th = double(held); end
    off = rand<(off*0.9+(~off)*0.1*d.offline/(1-d.offline)); jam = k>=d.stuck+24;                                          % outages come in runs; a frozen reading is noticed after a day
    in = single([th ~jam w.et0(max(k-1,1)) w.rain(max(k-1,1)) w.fc(k,:) ~off hr day]); In(k,:) = in;
    switch strategy
        case 'timer', if hr==3&&mod(floor(day),2)==0, left = 2*q.kc(2)*5.5; end, g = min(left,q.rate); left = left-g;               % every second day, sized for a hot week
        case 'threshold', if hr==3&&th<q.fc-0.8*q.pf*(q.fc-q.wp), left = taw*(q.fc-th)/(q.fc-q.wp); end, g = min(max(left,0),q.rate); left = left-g;
        case 'balance', [s,g] = irrigation_step(s,in(1),in(2)>0,in(3),in(4),in(5:6),false,in(8),in(9),p);
        case 'forecast', [s,g] = irrigation_step(s,in(1),in(2)>0,in(3),in(4),in(5:6),in(7)>0,in(8),in(9),p);
    end
    g = double(g); Ks = min(1,max(0,(T-D)./(T*(1-q.pf)))); et = kc*w.et0(k)*Ks; D = D+et-w.rain(k)-g*uni; x = max(0,-D); D = min(T,max(0,D));
    r.water = r.water+g; r.rain = r.rain+w.rain(k); r.drain = r.drain+mean(x); r.et = r.et+mean(et); r.pot = r.pot+kc*w.et0(k); L(k,:) = [th mean(D) raw g w.rain(k) double(s(1))];
end
r.loss = 100*1.05*(1-r.et/r.pot); r.balance = r.water*mean(uni)+r.rain-r.drain-r.et-(5-mean(D)); r.L = L; r.In = In;                % yield loss %, FAO-33 factor 1.05 for tomato
end
