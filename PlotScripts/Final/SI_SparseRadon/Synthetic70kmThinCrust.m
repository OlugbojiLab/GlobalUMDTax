% Supplementary Fig. 15: a 70-km discontinuity beneath a 20-km crust, with noise, retrieved accurately.
% The synthetic of Supplementary Fig. 12 (crust 20 km and a 5 % shear-velocity decrease at 70 km, noise of Olugboji
% et al. (2023); 60 traces p 0.080-0.042 s/km) and the null model (same crust, no 70-km layer), processed with the
% configuration of the global study.
%   Row 1, data domain: (a) noisy input, (b) filtered (lambda 0.8), (c) stacks with a depth axis (input; CRISP-RF at
%   lambda 0.8 and 1.4 over 10 noise realisations; SRTIS; null model output), (d) retrieved depth against lambda (all 20
%   values; 10-realisation range at 0.8 and 1.4) and the null model result.
%   Row 2, Radon domain: (e) m0, (f) sparse lambda 0.8, (g) sparse lambda 1.4, (h) SRTIS, (i) null model at lambda 0.8.
% Depth: the synthetic's own 1-D model at <p^2> (crust 20 km 6.3/3.6, mantle 8.1/4.5), so depth error = time error.
% Input: ../../Data/SparseRadon/Synthetic70kmThinCrustResults.mat (the SRTFISTA run, the ten noise realisations and
% the 20-lambda scans of the 70-km and the null model; see the README in that folder). Helpers: lib/WiggleGather.m,
% lib/RadonImage.m, lib/LambdaScan.m, lib/KdiagMask2.m, lib/forward_radon_freq_umd.m, lib/seismic.m, and get_q_t.m
% and travelTimesAppx.m of CRISP-RF beside this script.
% Run from this folder:  matlab -nodisplay -nosplash -batch "Synthetic70kmThinCrust"
% Runtime: about 40 s.
clear; close all;
here = fileparts(mfilename('fullpath')); addpath(here, fullfile(here, 'lib'));
D = load(fullfile(here, '..', '..', 'Data', 'SparseRadon', 'Synthetic70kmThinCrustResults.mat'));
syn = D.syn; gji = D.gji; seeds = D.seeds; nullseeds = D.nullseeds; scan = D.scan; nullscan = D.nullscan;
for r = 1:size(scan.results,1)   % the file stores the models sparse (they are mostly zeros)
    scan.results{r,3} = full(scan.results{r,3}); nullscan.results{r,3} = full(nullscan.results{r,3});
end
t = syn.tC; qs = syn.qs; rayP = syn.rayP; p2 = mean(rayP.^2); dt = t(2) - t(1); fs = 8; tw = [6 15]; xt = 8:2:14;
tq = [syn.tauM(2,1) syn.qM(2,1); syn.tauM(1,2) syn.qM(1,2); syn.tauM(1,3) syn.qM(1,3)]; mk = {'o','s','s'}; ce = {'r','b','r'};
% ---- exact arrival times at <p^2> in the synthetic's 1-D model (crust 20 km 6.3/3.6, mantle 8.1/4.5); depth from time
eta = @(v) sqrt(1./v.^2 - p2); tM = 20*(eta(3.6) - eta(6.3)); rate = eta(4.5) - eta(8.1);
zt = @(tt) 20 + (tt - tM)/rate; tz = @(z) tM + (z - 20)*rate;
tTrue = [tz(70); 20*(eta(3.6) + eta(6.3)); 40*eta(3.6)]; tNVG = tTrue(1);   % 70-km Ps, Moho PpPs, Moho PpSs

fprintf('exact times at <p^2>: 70-km Ps %.3f s, PpPs %.3f s, PpSs %.3f s (tau+q<p^2> approximation: %.3f %.3f %.3f); depth rate %.4f s/km, Moho Ps %.2f s\n', tTrue, tq(:,1) + tq(:,2)*p2, rate, tM);
% ---- lambda scans (seed 1) and 10-seed stats
L1 = LambdaScan(scan.results, dt, rayP, 7.8, 0.5); L0 = LambdaScan(nullscan.results, dt, rayP, 7.8, 0.5);
ok = ~isnan(L1.amax) & L1.a <= -0.5; lam = L1.lambda;
fprintf('70-km model, seed 1: %d/20 lambda give a nonzero output; recovered (trough <= -0.5 within 0.5 s) at %d; dominant at %d\n', ...
    sum(~isnan(L1.amax)), sum(ok), sum(L1.dom & ok));
fprintf('   lambda %.1f-%.1f: t %.3f -> %.3f s, z %.1f -> %.1f km (true %.1f)\n', min(lam(ok)), max(lam(ok)), L1.tk(find(ok,1)), ...
    L1.tk(find(ok,1,'last')), zt(L1.tk(find(ok,1))), zt(L1.tk(find(ok,1,'last'))), zt(tNVG));
fprintf('null model, seed 1: %d/20 lambda give a nonzero output\n', sum(~isnan(L0.amax)));
zS = nan(size(seeds.st)); okS = false(size(seeds.st)); n0 = zeros(1, size(nullseeds.st,2));
for j = 1:size(seeds.st,2)
    for s = 1:size(seeds.st,1), okS(s,j) = seeds.st{s,j}.a <= -0.5; zS(s,j) = zt(seeds.st{s,j}.tk); end
    for s = 1:size(nullseeds.st,1), n0(j) = n0(j) + ~isnan(nullseeds.st{s,j}.amax); end
    fprintf('lambda %.1f, 10 seeds: recovered %d/10; z %.1f-%.1f km (error %.1f to %.1f km); null model nonzero output %d/10\n', seeds.lam(j), ...
        sum(okS(:,j)), min(zS(:,j)), max(zS(:,j)), min(zS(:,j)) - 70, max(zS(:,j)) - 70, n0(j));
end
% ---- figure
FW = 7.0; FH = 4.45; mb = 0.40; ph = 1.45; gy = 0.70; n = @(x) x/FW;
fig = figure('Visible','off','Units','inches','Position',[0.5 0.5 FW FH],'Color','w','PaperPositionMode','auto');
colormap(fig, seismic(3)); Y1 = (mb + ph + gy)/FH; Y2 = mb/FH; H = ph/FH;
WiggleGather(axes('Position',[n(0.50) Y1 n(1.45) H]), t, rayP, syn.d, tw, fs, '(a) Synthetic (noisy)', 1, tTrue, ce, xt);
WiggleGather(axes('Position',[n(2.01) Y1 n(1.45) H]), t, rayP, syn.R.drec{1}', tw, fs, '(b) Synthetic (filtered)', 0, tNVG, ce(1), xt);
% (c) stacks
ax = axes('Position',[n(3.70) Y1 n(1.50) H]); hold on; cl = 1.1; sp = 2.2; iw = @(tt) tt >= tw(1) & tt <= tw(2);
nw = @(tt, x) max(min(x(:)'/max(abs(x(iw(tt)))), cl), -cl);
wfill(t(iw(t)), nw(t(iw(t)), mean(syn.d(:,iw(t)),1)), 0);
for j = 1:2
    for s_ = 2:size(seeds.st,1), tt = seeds.st{s_,j}.t; plot(tt(iw(tt)), -j*sp + nw(tt(iw(tt)), seeds.st{s_,j}.stack(iw(tt))), '-', 'Color', [0.45 0.45 0.45], 'LineWidth', 0.3); end
    tt = seeds.st{1,j}.t; wfill(tt(iw(tt)), nw(tt(iw(tt)), seeds.st{1,j}.stack(iw(tt))), -j*sp);
end
dG = gji.R.dfilt; if size(dG,2) ~= numel(gji.t), dG = dG'; end
wfill(gji.t(iw(gji.t)), nw(gji.t(iw(gji.t)), mean(dG(:,iw(gji.t)),1)), -3*sp);
plot(tw, -4*sp*[1 1], 'k-', 'LineWidth', 0.6);                                   % null model: empty output
xline(tNVG, 'r:', 'LineWidth', 0.8);
lb = {'input', 'CRISP-RF, \lambda = 0.8', 'CRISP-RF, \lambda = 1.4', 'SRTIS (GJI)', 'no 70-km layer: empty'};
for j = 0:4, text(14.8, -j*sp + 0.95, lb{j+1}, 'HorizontalAlignment','right','FontSize',fs-2); end
for j = 1:numel(tTrue), plot(tTrue(j), 1.75, 'v', 'MarkerSize', 4, 'MarkerFaceColor', ce{j}, 'MarkerEdgeColor', ce{j}); end
xlim(tw); ylim([-4*sp - 0.9, 2.1]); set(ax,'YTick',[],'FontSize',fs-1,'XTick',xt,'Layer','top','Box','off'); xlabel('t (s)','FontSize',fs);
zk = [60 80 100 120];
ax2 = axes('Position', get(ax,'Position'), 'Color','none', 'XAxisLocation','top', 'YAxisLocation','right', 'YTick',[], ...
    'XLim', tw, 'XTick', tz(zk), 'XTickLabel', [string(zk(1:end-1)) zk(end)+" km"], 'FontSize', fs-2, ...
    'Box', 'off', 'TickLength', [0.02 0.02], 'XTickLabelRotation', 0);
title(ax2, '(c) Stacks', 'FontSize', fs);
% (d) retrieved depth vs lambda
ax = axes('Position',[n(5.62) Y1 n(1.34) H]); hold on; box on;
yline(70, 'k-', 'LineWidth', 0.6); text(2.75, 70.6, 'true', 'HorizontalAlignment','right','VerticalAlignment','top','FontSize',fs-2.5);
h1 = plot(lam(ok), zt(L1.tk(ok)), 'o', 'MarkerSize', 3.5, 'MarkerFaceColor', [0.85 0.15 0.1], 'MarkerEdgeColor', 'k', 'LineWidth', 0.3);
emp = isnan(L1.amax); plot(lam(emp), 70*ones(sum(emp),1), 'x', 'Color', [0.5 0.5 0.5], 'MarkerSize', 4);
for j = 1:2, plot(seeds.lam(j)*[1 1], [min(zS(:,j)) max(zS(:,j))], '-', 'Color', [0.1 0.3 0.85], 'LineWidth', 2.5); end
set(ax, 'Layer', 'top', 'FontSize', fs-1, 'XTick', 1:0.5:2.5, 'YDir', 'reverse'); xlim([0.7 2.8]); ylim([60 80]);
xlabel('\lambda','FontSize',fs); ylabel('retrieved depth (km)','FontSize',fs);
text(0.05, 0.95, sprintf('no 70-km layer:\nempty at %d/20 \\lambda', sum(isnan(L0.amax))), 'Units','normalized', ...
    'VerticalAlignment','top','FontSize',fs-2.5,'BackgroundColor','w','Margin',1);
text(0.95, 0.05, 'x: empty output', 'Units','normalized','HorizontalAlignment','right','FontSize',fs-2.5,'Color',[0.4 0.4 0.4]);
title('(d) Retrieved depth','FontSize',fs);
% ---- row 2: Radon domain, shared q axis
o = struct('tw', tw, 'qw', [-400 600], 'tq', tq, 'mk', {mk}, 'ce', {ce}, 'p2', p2, 'fs', fs, 'xt', xt, 'yt', -400:200:600);
band = struct('t', t, 'lo', max(syn.R.qref - 10, 0), 'hi', syn.R.qref + 300, 'tr', [6 35]);
M = {syn.F{1}.m0, syn.F{1}.m, syn.F{2}.m}; ttl = {'(e) Least squares (m_0)', '(f) Sparse, \lambda = 0.8', '(g) Sparse, \lambda = 1.4'};
nzf = [1 syn.F{1}.nnz(end) syn.F{2}.nnz(end)]; w2 = (6.96 - 0.50 - 4*0.06)/5;
for j = 1:3
    oj = o; oj.ttl = ttl{j}; oj.ylab = j == 1; oj.nz = nzf(j); oj.band = []; if j > 1, oj.band = band; end
    RadonImage(axes('Position',[n(0.50 + (j-1)*(w2 + 0.06)) Y2 n(w2) H]), t, qs, M{j}, oj);
end
qsG = linspace(-3000, 3000, 400); oj = o; oj.ttl = '(h) SRTIS (GJI)'; oj.ylab = false; oj.clp = 0.6; oj.inw = abs(qsG) <= 800;
RadonImage(axes('Position',[n(0.50 + 3*(w2 + 0.06)) Y2 n(w2) H]), gji.t, qsG, gji.R.mk1, oj);
m0n = nullscan.results{1,3}; oj = o; oj.ttl = '(i) No 70-km layer'; oj.ylab = false; oj.band = band; oj.tq = tq(2:3,:);
oj.mk = mk(2:3); oj.ce = ce(2:3); oj.nz = nnz(m0n)/numel(m0n);
RadonImage(axes('Position',[n(0.50 + 4*(w2 + 0.06)) Y2 n(w2) H]), t, qs, m0n, oj);
exportgraphics(fig, fullfile(here, '..', '..', 'Figures', 'SI_SparseRadon', 'SupFig15_Synthetic70kmThinCrust.png'), 'Resolution', 300);



function wfill(t, y, b)
% filled wiggle about baseline b: positive blue, negative red (as WiggleGather)
t = t(:)'; y = y(:)';
patch([t fliplr(t)], [b + max(y,0), b*ones(size(t))], [0.1 0.3 0.85], 'EdgeColor', 'none');
patch([t fliplr(t)], [b + min(y,0), b*ones(size(t))], [0.85 0.15 0.1], 'EdgeColor', 'none');
plot(t, b + y, 'k-', 'LineWidth', 0.4);
end
