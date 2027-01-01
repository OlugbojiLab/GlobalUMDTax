function RadonImage(ax, t, q, m, o)
% Radon-domain image m (nt x nq) on (t = tau, q). Options struct o:
%  tw, qw (axis windows), tq (nx2 markers tau,q), mk, ce (marker shapes/colours), p2 (<p^2>, for the dashed streak lines),
%  fs, ttl, ylab (true: q label + tick labels), clp (colour clip, default 0.3), inw (logical over q for normalisation),
%  band (struct t, lo, hi, tr = tau range of the mask), xt, yt (ticks), nz (nonzero fraction to print, [] = none),
%  note (text in the upper left, '' = none).
if ~isfield(o,'clp') || isempty(o.clp), o.clp = 0.3; end
if ~isfield(o,'inw') || isempty(o.inw), o.inw = true(size(q)); end
axes(ax); it = t >= o.tw(1) & t <= o.tw(2); mx = max(abs(m(it,o.inw)),[],'all'); if mx == 0, mx = 1; end
imagesc(t, q, (m/mx)'); set(gca,'YDir','normal'); caxis([-o.clp o.clp]); hold on; yline(0,'k-','LineWidth',0.6);
xlim(o.tw); ylim(o.qw); set(gca,'FontSize',o.fs-1,'XTick',o.xt,'YTick',o.yt,'Layer','top'); box on;
if isfield(o,'band') && ~isempty(o.band)
    b = o.band; ok = b.t >= b.tr(1) & b.t <= b.tr(2);
    plot(b.t(ok), b.lo(ok), '-', 'Color', [0 0.6 0], 'LineWidth', 0.9); plot(b.t(ok), b.hi(ok), '-', 'Color', [0 0.6 0], 'LineWidth', 0.9);
end
tt = linspace(o.tw(1), o.tw(2), 50);
for j = 1:size(o.tq,1), plot(tt, o.tq(j,2) - (tt - o.tq(j,1))/o.p2, 'k--', 'LineWidth', 0.4); end
for j = 1:size(o.tq,1), plot(o.tq(j,1), o.tq(j,2), o.mk{j}, 'MarkerSize', 5, 'LineWidth', 1.1, 'MarkerEdgeColor', o.ce{j}); end
title(o.ttl, 'FontSize', o.fs); xlabel('\tau (s)','FontSize',o.fs);
if o.ylab, ylabel('q [s/(s/km)^2]','FontSize',o.fs); else, set(gca,'YTickLabel',[]); end
if isfield(o,'nz') && ~isempty(o.nz)
    text(0.05, 0.07, sprintf('%.1f%%', 100*o.nz), 'Units','normalized','FontSize',6.5,'BackgroundColor','w','Margin',1);
end
if isfield(o,'note') && ~isempty(o.note)
    text(0.05, 0.93, o.note, 'Units','normalized','FontSize',6.5,'BackgroundColor','w','Margin',1);
end
end
