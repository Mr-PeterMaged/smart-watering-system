function T = run_study()
%RUN_STUDY  Four ways to water the same field, in four places and two seasons, on real weather.
sites = {'Alexandria','Valencia','Bologna','Toulouse'}; S = {'timer','threshold','balance','forecast'}; T = zeros(numel(sites),2,4,4);
for i = 1:4, for y = 1:2, w = load_season(sites{i},2023+y); for k = 1:4, a = zeros(5,4); for e = 1:5, r = simulate_field(w,S{k},struct('seed',e)); a(e,:) = [r.water r.drain r.loss r.rain]; end, T(i,y,k,:) = mean(a); end
    fprintf('%-10s %d rain %3.0f mm |',sites{i},2023+y,T(i,y,1,4)); for k = 1:4, fprintf(' %s %3.0f mm, %.1f%% loss |',S{k},T(i,y,k,1),T(i,y,k,3)); end, fprintf('\n'); end, end
fprintf('\nFaults (Bologna 2024, forecast strategy)\n'); w = load_season('Bologna',2024); c = {'no fault',struct();'network down half the time',struct('offline',0.5);'network always down',struct('offline',0.999);'sensor frozen from day 40',struct('stuck',960);'sensor twice as noisy',struct('noise',0.024)};
for i = 1:size(c,1), a = zeros(5,2); for e = 1:5, o = c{i,2}; o.seed = e; r = simulate_field(w,'forecast',o); a(e,:) = [r.water r.loss]; end, fprintf('  %-28s %4.0f mm, yield loss %.1f%%\n',c{i,1},mean(a)); end
f = figure('Visible','off','Position',[0 0 1100 420]); subplot(1,2,1); bar(squeeze(mean(T(:,:,:,1),2))); set(gca,'XTickLabel',sites); ylabel('Irrigation per season (mm)'); legend(S,'Location','northoutside','Orientation','horizontal'); grid on
subplot(1,2,2); bar(squeeze(mean(T(:,:,:,3),2))); set(gca,'XTickLabel',sites); ylabel('Yield loss from dry soil (%)'); grid on; print(f,'-dpng','-r130','results/strategies.png'); close(f)
r = simulate_field(w,'forecast'); t = (1:size(r.L,1))/24; f = figure('Visible','off','Position',[0 0 1100 480]); subplot(2,1,1); plot(t,r.L(:,2),t,r.L(:,6),'--',t,r.L(:,3),'k:'); set(gca,'YDir','reverse'); ylabel('Water missing in root zone (mm)'); legend('field','estimated by the node','stress begins','Location','best'); title('Bologna 2024, forecast strategy'); grid on
d = floor(t-1e-9)+1; subplot(2,1,2); bar([accumarray(d',r.L(:,5)) accumarray(d',r.L(:,4))]); legend('rain','irrigation'); ylabel('mm per day'); xlabel('Days after planting'); grid on; print(f,'-dpng','-r130','results/season.png'); close(f)
end
