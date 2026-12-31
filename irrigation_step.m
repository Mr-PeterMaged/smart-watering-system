function [s,water] = irrigation_step(s,theta,ok,et0,rain,fc,online,hour,day,p) %#codegen
%IRRIGATION_STEP  Hourly decision on the sensor node. Generates C for a small microcontroller.
% s: [estimated depletion mm; water still to give mm]. theta: soil moisture, ok: sensor is plausible.
% et0, rain: last hour, mm. fc: rain forecast for the next 24 h and 48 h, mm; online: forecast is fresh.
[kc,taw,raw] = crop_state(day,p); d = s(1); q = s(2);
stress = min(single(1),max(single(0),(taw-d)/(taw-raw))); d = d+kc*et0*stress-rain;                  % water balance
if ok && theta>p.wp*single(0.5) && theta<p.sat, m = max(single(0),(p.fc-theta)/(p.fc-p.wp)*taw); d = d+p.k*(m-d); end   % corrected by the sensor
d = min(taw,max(single(0),d));
if hour==p.hour && q<=0
    credit = single(0); wait = single(1); if online, credit = p.rainuse*fc(1); if p.rainuse*fc(2)>=single(0.6)*d, wait = single(1.2); end, end      % real rain is coming: wait a little longer
    if d>=p.margin*wait*raw, q = max(single(0),d-credit); if q<single(3), q = single(0); end, end
end
water = min(q,p.rate); q = q-water; d = max(single(0),d-water); s = [d;q];
end
