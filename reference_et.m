function et = reference_et(T,RH,u10,Rs,P,lat,day,hourUTC,lon,z)
%REFERENCE_ET  Hourly FAO-56 Penman-Monteith reference evapotranspiration, mm/h.
% T C, RH %, u10 wind at 10 m in m/s, Rs W/m^2, P hPa, hourUTC end of the averaging hour.
u = u10*4.87/log(67.8*10-5.42); es = 0.6108*exp(17.27*T./(T+237.3)); ea = es.*RH/100; D = 4098*es./(T+237.3).^2; g = 0.665e-3*P/10; R = Rs*0.0036;            % MJ/m^2/h
dr = 1+0.033*cos(2*pi/365*day); dl = 0.409*sin(2*pi/365*day-1.39); b = 2*pi*(day-81)/364; Sc = 0.1645*sin(2*b)-0.1255*cos(b)-0.025*sin(b); w = pi/12*(hourUTC-0.5+lon/15+Sc-12); w = mod(w+pi,2*pi)-pi; f = lat*pi/180; ws = acos(-tan(f)*tan(dl));
w1 = max(-ws,min(ws,w-pi/24)); w2 = max(-ws,min(ws,w+pi/24)); Ra = max(0,12*60/pi*0.0820*dr.*((w2-w1).*sin(f).*sin(dl)+cos(f)*cos(dl).*(sin(w2)-sin(w1)))); Rso = (0.75+2e-5*z)*Ra;
r = Rs*0+0.7; k = Rso>0.4; r(k) = min(1,max(0.3,R(k)./Rso(k))); last = 0.7; for i = 1:numel(r), if k(i), last = r(i); else, r(i) = last; end, end          % night keeps the evening's cloudiness
Rnl = 2.043e-10*(T+273.16).^4.*(0.34-0.14*sqrt(ea)).*(1.35*r-0.35); Rn = 0.77*R-Rnl; day1 = Rn>0; G = Rn.*(0.1*day1+0.5*~day1); cd = 0.24*day1+0.96*~day1;
et = max(0,(0.408*D.*(Rn-G)+g.*37./(T+273).*u.*(es-ea))./(D+g.*(1+cd.*u)));
end
