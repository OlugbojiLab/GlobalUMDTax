function WiggleGather(ax, t, p, d, tw, fs, ttl, ylab, tmk, cmk, xt)
% Wiggle plot of an RF gather d (np x nt), one trace per slowness p (p increases downward).
% Positive fill blue, negative red (same convention as the Radon images). tmk/cmk: arrival times and colours marked by
% triangles above the gather. xt: x ticks.
axes(ax); hold on; iw = t >= tw(1) & t <= tw(2); tt = t(iw); tt = tt(:)'; dp = median(abs(diff(p)));
g = 2.0*dp / prctile(abs(d(:,iw)), 99.5, 'all');
for i = 1:numel(p)
    y = d(i,iw)*g; y = max(min(y, 2.5*dp), -2.5*dp); b = p(i);
    patch([tt fliplr(tt)], [b - max(y,0), b*ones(size(tt))], [0.1 0.3 0.85], 'EdgeColor', 'none');
    patch([tt fliplr(tt)], [b - min(y,0), b*ones(size(tt))], [0.85 0.15 0.1], 'EdgeColor', 'none');
    plot(tt, b - y, 'k-', 'LineWidth', 0.25);
end
set(gca,'YDir','reverse'); xlim(tw); ylim([min(p) - 2*dp, max(p) + 2*dp]);
set(gca,'FontSize',fs-1,'XTick',xt,'Layer','top'); box on;
for j = 1:numel(tmk), plot(tmk(j), min(p) - 1.6*dp, 'v', 'MarkerSize', 4, 'MarkerFaceColor', cmk{j}, 'MarkerEdgeColor', cmk{j}); end
title(ttl,'FontSize',fs); xlabel('t (s)','FontSize',fs);
if ylab, ylabel('p (s/km)','FontSize',fs); else, set(gca,'YTickLabel',[]); end
end
