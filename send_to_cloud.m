function n = send_to_cloud(url,key,days)
%SEND_TO_CLOUD  Play a season through the web, one upload per day with 24 hourly readings, then read it back.
% One upload a day is also what saves a real node's battery. The calls follow ThingSpeak's bulk update.
% Start cloud_server.py first.
if nargin<1, url = 'http://127.0.0.1:8219'; end, if nargin<2, key = 'LOCAL-DEMO-KEY'; end, if nargin<3, days = 60; end
w = load_season('Bologna',2024); r = simulate_field(w,'forecast'); N = 24*days; t0 = datetime(2024,4,1); o = weboptions('Timeout',10,'MediaType','application/json'); V = [r.L(1:N,1) r.L(1:N,6) w.et0(1:N) w.rain(1:N) r.L(1:N,4) double(w.fc(1:N,1))];
for d = 1:days, k = (d-1)*24+(1:24); u = struct('created_at',cellstr(datestr(t0+hours(k),'yyyy-mm-ddTHH:MM:SSZ'))); for i = 1:6, c = num2cell(round(V(k,i),4)); [u.(sprintf('field%d',i))] = c{:}; end, webwrite([url '/channels/1/bulk_update.json'],struct('write_api_key',key,'updates',u),o); end
b = webread([url '/channels/1/feeds.json'],'results',N,weboptions('Timeout',10,'ContentType','json')); g = str2double({b.feeds.field5})'; n = numel(g); fprintf('%d readings sent and read back; irrigation differs by at most %.4f mm/h; total %.0f mm\n',n,max(abs(g-V(:,5))),sum(g));
end
