function w = load_season(site,year)
%LOAD_SEASON  April to September weather and the rain forecasts that were really issued.
t = readtable(fullfile(fileparts(mfilename('fullpath')),'data',[site '.csv']),'Delimiter',','); if iscell(t.time)||isstring(t.time), d = datetime(t.time,'InputFormat','yyyy-MM-dd''T''HH:mm'); else, d = t.time; end
k = d.Year==year; t = t(k,:); d = d(k); L = {'Alexandria',31.2,29.9,5;'Valencia',39.47,-0.38,10;'Bologna',44.5,11.34,55;'Toulouse',43.6,1.44,150}; i = strcmp(L(:,1),site); w.site = site; w.year = year; w.hour = d.Hour; w.rain = t.rain; w.solar = t.solar; w.T = t.T; w.ref = t.ET0_reference;
w.et0 = reference_et(t.T,t.RH,t.wind10,t.solar,t.pressure,L{i,2},floor(datenum(d)-datenum(year,1,1))+1,d.Hour,L{i,3},L{i,4}); N = numel(d); a = t.rain_forecast_24h; b = t.rain_forecast_48h; a(isnan(a)) = 0; b(isnan(b)) = a(isnan(b)); w.fc = zeros(N,2);
ca = [0;cumsum(a)]; cb = [0;cumsum(b)]; for j = 1:N, e1 = min(N,j+24); e2 = min(N,j+48); w.fc(j,1) = ca(e1+1)-ca(j+1); w.fc(j,2) = w.fc(j,1)+cb(e2+1)-cb(e1+1); end          % issued one day ahead for hours 1-24, two days ahead for 25-48
end
