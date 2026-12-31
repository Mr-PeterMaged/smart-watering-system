function E = run_sensor()
%RUN_SENSOR  Accuracy of the reflectometry probe against a cheap resistive probe, when salt changes.
rng(1); cal = calibrate_tdr(); fprintf('Calibration: offset %.0f ps, scale %.3f\n',cal(1)*1e12,cal(2)); th = 0.10:0.02:0.42; ec = [0.5 1 2 4]; E = nan(4,3); Q = nan(4,numel(th));
for i = 1:4, a = nan(numel(th),20); for j = 1:numel(th), for k = 1:20, [t,v] = tdr_trace(th(j),ec(i),0.003); [x,ok] = tdr_moisture(t,v,cal); if ok, a(j,k) = x-th(j); end, end, end, Q(i,:) = mean(a,2,'omitnan')+th'; E(i,1) = sqrt(mean(a(:).^2,'omitnan')); E(i,2) = 100*mean(isnan(a(:)));
    s = ec(i)*(1.45*th.^2+0.1*th); R = interp1(1*(1.45*(0:.001:1).^2+0.1*(0:.001:1)),0:.001:1,min(s,1.5)); E(i,3) = sqrt(mean((R-th).^2)); fprintf('Soil water %.1f dS/m: reflectometry error %.3f (%.0f%% rejected), resistive probe error %.3f\n',ec(i),E(i,:)); end
f = figure('Visible','off','Position',[0 0 1100 420]); subplot(1,2,1); hold on; for x = [0.12 0.25 0.38], [t,v] = tdr_trace(x,1,0.003); plot(t*1e9,v,'LineWidth',1.1); end, xlim([-1 9]); grid on; xlabel('Time after the pulse enters the probe (ns)'); ylabel('Reflection (V per V)'); legend('dry, 12% water','25%','wet, 38%','Location','best');
subplot(1,2,2); plot(th,Q,'.-'); hold on; plot([.1 .42],[.1 .42],'k:'); grid on; xlabel('True water content'); ylabel('Measured'); legend('0.5 dS/m','1','2','4','Location','northwest'); title('Salt in the soil water'); print(f,'-dpng','-r130','results/sensor.png'); close(f)
end
