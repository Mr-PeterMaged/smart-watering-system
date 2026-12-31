function [theta,ok,tt] = tdr_moisture(t,v,cal)
%TDR_MOISTURE  Water content from one reflection, by the tangent method. cal: [offset s, scale] from calibrate_tdr.
if nargin<3, cal = [0 1]; end, dt = t(2)-t(1); w = sgolayfilt(v,2,21); g = gradient(w,dt); [~,a] = min(abs(t));                    % the pulse enters the probe at t = 0, measured once with the probe in air
r = find(t>t(a)+1.0e-9&t<t(a)+11e-9); [gm,b] = max(g(r)); b = r(b); q = a+round(0.6e-9/dt):b; [~,m] = min(w(q)); m = q(m); tt = t(b)-(w(b)-w(m))/gm-t(a); tt = max(0,(tt-cal(1))*cal(2));                       % end reflection: tangent of the rise meets the base line
e = (2.998e8*tt/(2*0.15))^2; theta = -5.3e-2+2.92e-2*e-5.5e-4*e^2+4.3e-6*e^3; base = std(v(t<-1e-9)); ok = theta>0&&theta<0.6&&gm*dt*10>4*base;                             % Topp; the rise must stand out from the noise
end
