function p = field_params()
%FIELD_PARAMS  Drip-irrigated tomato field on loam, single precision for the microcontroller.
% FAO-56 values: soil water limits, root depth, crop factors and stress threshold.
p.fc = single(0.27); p.wp = single(0.12); p.sat = single(0.44);        % water content at field capacity, wilting, saturation
p.root = single([0.25 0.7]); p.grow = single([30 40 45 30]);           % root depth range, m; lengths of the four growth stages, days
p.kc = single([0.6 1.15 0.8]); p.pf = single(0.40);                    % crop factor early, middle, end; share of water used before stress
p.k = single(0.15); p.rate = single(4); p.margin = single(0.8);        % sensor correction gain; drip rate mm/h; water at 80 % of the stress limit
p.rainuse = single(0.5); p.hour = single(3);                           % trusted share of forecast rain; watering starts at 3:00
end
