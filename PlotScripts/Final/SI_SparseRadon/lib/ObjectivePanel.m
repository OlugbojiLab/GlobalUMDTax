function J = ObjectivePanel(ax, F, d, lam, fs, snap, lab, ttl)
% Objective panel: J = 1/2||Am-d||^2 + lambda||m||_1 and its sparsity term (relative to J(m0)), nonzero fraction, and the
% iteration snapshots shown in the Radon row (circles labelled with their panel letters). F: struct with the
% fields m0, res, res0, l1 and nnz of the FISTA run (the least-squares model and the per-iteration trace).
nd = norm(d(:)); k = 0:numel(F.res);
mis = 0.5*([F.res0; F.res(:)]*nd).^2; pen = lam*[sum(abs(F.m0(:))); F.l1(:)]; J = mis + pen; J0 = J(1);
axes(ax); hold on;
plot(k, J/J0, 'k-', 'LineWidth', 1.3);   % misfit term not drawn: it rises from m0 by design
plot(k, pen/J0, '-', 'Color', [0.1 0.45 0.85], 'LineWidth', 1.1); plot(k, [1; F.nnz(:)], ':', 'Color', [0.3 0.3 0.3], 'LineWidth', 1.3);
plot(snap, J(snap+1)/J0, 'ko', 'MarkerFaceColor', 'w', 'MarkerSize', 4.5, 'LineWidth', 1);
for j = 1:numel(snap), dx = 0.7; if snap(j) > 25, dx = -2.2; end; text(snap(j) + dx, J(snap(j)+1)/J0 + 0.09, lab{j}, 'FontSize', fs-1, 'FontWeight', 'bold'); end
ylim([0 1.42]); xlim([-1 31]); set(ax,'FontSize',fs-1,'XTick',[0 10 20 30],'YTick',0:0.2:1); grid on; box on;
xlabel('Iteration i','FontSize',fs);
legend({'J (Eq. 1)','sparsity \lambda||m||_1','nonzero fraction'},'Location','north','FontSize',fs-2,'Box','off');
title(ttl,'FontSize',fs);
end
