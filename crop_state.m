function [kc,taw,raw] = crop_state(day,p)
%CROP_STATE  Crop factor, total and readily available water (mm) on a day after planting.
%#codegen
g = p.grow; a = g(1); b = a+g(2); c = b+g(3); e = c+g(4); f = min(single(1),max(single(0),(day-a*0.5)/(b-a*0.5)));
if day<=a, kc = p.kc(1); elseif day<=b, kc = p.kc(1)+(p.kc(2)-p.kc(1))*(day-a)/g(2); elseif day<=c, kc = p.kc(2); else, kc = p.kc(2)+(p.kc(3)-p.kc(2))*min(single(1),(day-c)/(e-c)); end
taw = 1000*(p.fc-p.wp)*(p.root(1)+(p.root(2)-p.root(1))*f); raw = p.pf*taw;
end
