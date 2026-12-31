function cal = calibrate_tdr()
%CALIBRATE_TDR  Two-parameter calibration against known mixtures, as in a lab with weighed soil samples.
th = 0.08:0.04:0.44; x = zeros(size(th)); y = x; for i = 1:numel(th), [t,v] = tdr_trace(th(i),0.5,0); [~,~,x(i)] = tdr_moisture(t,v); y(i) = 2*0.15*sqrt(3.03+9.3*th(i)+146*th(i)^2-76.7*th(i)^3)/2.998e8; end
c = polyfit(x,y,1); cal = [-c(2)/c(1) c(1)];
end
