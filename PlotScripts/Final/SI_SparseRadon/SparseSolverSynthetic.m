% Supplementary Fig. 12: sparse Radon processing of a synthetic with known structure.
% Two rows. Row 1, data domain: the input and the filtered receiver functions (wiggles, shared p axis), the
% stacks as filled wiggles in the style of Fig. 7 of Olugboji et al. (2023) (input; CRISP-RF at lambda 0.8 and
% 1.4, noise realisation 1 filled, the other nine realisations as thin lines; SRTIS), and the objective with
% the iteration snapshots. Row 2, Radon domain, shared q axis: iterations i = 0, 1, 3, 30 (lambda 0.8) and the
% GJI solver (SRTIS). Noisy case only, window 6-15 s.
% Synthetic: crust 20 km and a 5 % shear-velocity decrease at 70 km, noise of Olugboji et al. (2023), realisation
% 1, 60 traces p 0.080-0.042 s/km, inversion tau 6-35 s, |q| <= 800, 30 iterations.
% Input: ../../Data/SparseRadon/SparseSolverSyntheticResults.mat (the SRTFISTA run and the ten noise
% realisations; see the README in that folder). Helpers: lib/WiggleGather.m, lib/RadonImage.m,
% lib/ObjectivePanel.m, lib/seismic.m, and get_q_t.m and travelTimesAppx.m of CRISP-RF beside this script.
% Run from this folder:  matlab -nodisplay -nosplash -batch "SparseSolverSynthetic"
% Runtime: about 20 s.
clear; close all;
here = fileparts(mfilename('fullpath')); addpath(here, fullfile(here, 'lib'));
D = load(fullfile(here, '..', '..', 'Data', 'SparseRadon', 'SparseSolverSyntheticResults.mat'));
syn = D.syn; gji = D.gji; seeds = D.seeds;
F = syn.F{1}; t = syn.tC; qs = syn.qs; rayP = syn.rayP; p2 = mean(rayP.^2); lam = syn.lams(1); fs = 8;
tw = [6 15]; xt = 8:2:14; snap = [0 1 3 30];
% truth markers [tau q]: 70-km Ps, Moho PpPs, Moho PpSs. Circle = direct conversion, square = multiple; blue +, red -
tq = [syn.tauM(2,1) syn.qM(2,1); syn.tauM(1,2) syn.qM(1,2); syn.tauM(1,3) syn.qM(1,3)];
mk = {'o','s','s'}; ce = {'r','b','r'};
% exact arrival times at <p^2> in the synthetic's 1-D model (crust 20 km 6.3/3.6, mantle 8.1/4.5): 70-km Ps, PpPs, PpSs
eta = @(v) sqrt(1./v.^2 - p2); tTrue = [20*(eta(3.6) - eta(6.3)) + 50*(eta(4.5) - eta(8.1)); 20*(eta(3.6) + eta(6.3)); 40*eta(3.6)];
tNVG = tTrue(1);
FW = 7.0; FH = 4.2; mb = 0.40; ph = 1.45; gy = 0.60;
fig = figure('Visible','off','Units','inches','Position',[0.5 0.5 FW FH],'Color','w','PaperPositionMode','auto');
colormap(fig, seismic(3));
Y1 = (mb + ph + gy)/FH; Y2 = mb/FH; H = ph/FH; n = @(x) x/FW;
% ---- row 1: data domain
WiggleGather(axes('Position',[n(0.50) Y1 n(1.45) H]), t, rayP, syn.d, tw, fs, '(a) Synthetic (noisy)', 1, tTrue, ce, xt);
WiggleGather(axes('Position',[n(2.01) Y1 n(1.45) H]), t, rayP, syn.R.drec{1}', tw, fs, '(b) Synthetic (filtered)', 0, tNVG, ce(1), xt);
ax = axes('Position',[n(3.76) Y1 n(1.40) H]); hold on; cl = 1.1; sp = 2.4; iw = @(tt) tt >= tw(1) & tt <= tw(2);
nw = @(tt, x) max(min(x(:)'/max(abs(x(iw(tt)))), cl), -cl);                       % normalise within the window, clip
wfill(t(iw(t)), nw(t(iw(t)), mean(syn.d(:,iw(t)),1)), 0);
for j = 1:2
    for s_ = 2:size(seeds.st,1), tt = seeds.st{s_,j}.t; plot(tt(iw(tt)), -j*sp + nw(tt(iw(tt)), seeds.st{s_,j}.stack(iw(tt))), '-', 'Color', [0.45 0.45 0.45], 'LineWidth', 0.3); end
    tt = seeds.st{1,j}.t; wfill(tt(iw(tt)), nw(tt(iw(tt)), seeds.st{1,j}.stack(iw(tt))), -j*sp);
end
for j = 1:2   % spread of the 10 seeds about seed 1 (normalised, within the window) and trough times
    tt = seeds.st{1,j}.t; y1 = nw(tt(iw(tt)), seeds.st{1,j}.stack(iw(tt))); dv = 0; tk = zeros(1,size(seeds.st,1));
    for s_ = 1:size(seeds.st,1), tt = seeds.st{s_,j}.t; y = nw(tt(iw(tt)), seeds.st{s_,j}.stack(iw(tt))); dv = max(dv, max(abs(y - y1))); [~, i_] = min(y); ts = tt(iw(tt)); tk(s_) = ts(i_); end
    fprintf('lambda %.1f: max |seed - seed 1| = %.3f; trough t %.3f-%.3f s (truth 70-km conversion %.3f)\n', seeds.lam(j), dv, min(tk), max(tk), tNVG);
end
dG = gji.R.dfilt; if size(dG,2) ~= numel(gji.t), dG = dG'; end
wfill(gji.t(iw(gji.t)), nw(gji.t(iw(gji.t)), mean(dG(:,iw(gji.t)),1)), -3*sp);
xline(tNVG, 'r:', 'LineWidth', 0.8);
lb = {'input', 'CRISP-RF, \lambda = 0.8', 'CRISP-RF, \lambda = 1.4', 'SRTIS (GJI)'};
for j = 0:3, text(14.8, -j*sp + 0.95, lb{j+1}, 'HorizontalAlignment','right','FontSize',fs-2); end
for j = 1:numel(tTrue), plot(tTrue(j), 1.75, 'v', 'MarkerSize', 4, 'MarkerFaceColor', ce{j}, 'MarkerEdgeColor', ce{j}); end
xlim(tw); ylim([-3*sp - 1.3, 2.1]); set(ax,'YTick',[],'FontSize',fs-1,'XTick',xt,'Layer','top'); box on; xlabel('t (s)','FontSize',fs);
title('(c) Stacks','FontSize',fs);
ObjectivePanel(axes('Position',[n(5.58) Y1 n(1.38) H]), F, syn.d, lam, fs, snap, {'e','f','g','h'}, '(d) Objective, \lambda = 0.8');
% ---- row 2: Radon domain, shared q axis
o = struct('tw', tw, 'qw', [-400 600], 'tq', tq, 'mk', {mk}, 'ce', {ce}, 'p2', p2, 'fs', fs, 'xt', xt, 'yt', -400:200:600);
band = struct('t', t, 'lo', max(syn.R.qref - 10, 0), 'hi', syn.R.qref + 300, 'tr', [6 35]);
M = {F.m0, F.mk{F.keep==1}, F.mk{F.keep==3}, F.m}; ttl = {'(e) i = 0 (m_0)', '(f) i = 1', '(g) i = 3', '(h) i = 30'};
nzf = [1 F.nnz(1) F.nnz(3) F.nnz(30)]; w2 = (6.96 - 0.50 - 4*0.06)/5;
for j = 1:4
    oj = o; oj.ttl = ttl{j}; oj.ylab = j == 1; oj.nz = nzf(j); oj.band = []; if j == 4, oj.band = band; end
    RadonImage(axes('Position',[n(0.50 + (j-1)*(w2 + 0.06)) Y2 n(w2) H]), t, qs, M{j}, oj);
end
qsG = linspace(-3000, 3000, 400); oj = o; oj.ttl = '(i) GJI solver (SRTIS)'; oj.ylab = false; oj.clp = 0.6; oj.inw = abs(qsG) <= 800;
RadonImage(axes('Position',[n(0.50 + 4*(w2 + 0.06)) Y2 n(w2) H]), gji.t, qsG, gji.R.mk1, oj);
fprintf('nonzero fraction i=1 %.3f i=3 %.3f i=30 %.3f\n', F.nnz([1 3 30]));
exportgraphics(fig, fullfile(here, '..', '..', 'Figures', 'SI_SparseRadon', 'SupFig12_SparseSolverSynthetic.png'), 'Resolution', 300);

function wfill(t, y, b)
% filled wiggle about baseline b: positive blue, negative red (as WiggleGather)
t = t(:)'; y = y(:)';
patch([t fliplr(t)], [b + max(y,0), b*ones(size(t))], [0.1 0.3 0.85], 'EdgeColor', 'none');
patch([t fliplr(t)], [b + min(y,0), b*ones(size(t))], [0.85 0.15 0.1], 'EdgeColor', 'none');
plot(t, b + y, 'k-', 'LineWidth', 0.4);
end
