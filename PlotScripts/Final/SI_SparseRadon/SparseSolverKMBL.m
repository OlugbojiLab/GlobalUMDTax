% Supplementary Fig. 13: sparse Radon processing of real data, station AU.KMBL.
% Input: the 80 binned receiver functions of Fig. 7 of Olugboji et al. (2023), window t 1-22 s. Row 1, data domain:
% raw and filtered receiver functions (wiggles, shared p axis; the mask of Olugboji et al.), the filtered stacks as
% in their Fig. 7e (migrated phase-weighted stacks, filled wiggles, arrivals marked) for CRISP-RF at lambda 0.8 and
% 1.4 and for SRTIS, beside a conventional phase-weighted stack of the raw receiver functions (same migration and
% stacking, no CRISP-RF), so the panel shows what CRISP-RF adds; the top axis of (c) is the approximate depth of a Ps
% conversion at p = 0 in their migration model (H [31 34 0], Vp [6.4 8.1 8.0], Vs [3.85 4.5 4.3]); and the objective
% with the iteration snapshots. Row 2, Radon domain, shared q axis: i = 0, 1, 10, 30 (lambda 0.8) and SRTIS.
% Row 3: model amplitude along the Moho Ps and MLD streaks, for the least-squares model, the two sparse models and SRTIS.
% Input: ../../Data/SparseRadon/SparseSolverKMBLResults.mat (see the README in that folder). Helpers:
% lib/WiggleGather.m, lib/RadonImage.m, lib/ObjectivePanel.m, lib/MigratedPhaseWeightedStack.m, lib/seismic.m,
% and get_q_t.m and travelTimesAppx.m of CRISP-RF beside this script. Printed size 7.0 x 5.95 in.
% Run from this folder:  matlab -nodisplay -nosplash -batch "SparseSolverKMBL"
% Runtime: about 30 s.
clear; close all;
here = fileparts(mfilename('fullpath')); addpath(here, fullfile(here, 'lib'));
D = load(fullfile(here, '..', '..', 'Data', 'SparseRadon', 'SparseSolverKMBLResults.mat'));
rf = D.rf; srtfista = D.srtfista; filt = D.filt;
F = srtfista.F{1}; qs = srtfista.qs; t = rf.t(:)'; rayP = rf.rayP; p2 = mean(rayP.^2); tq = rf.tq; lam = srtfista.lams(1); fs = 8;
tw = [1 22]; xt = 5:5:20; snap = [0 1 10 30];
mk = {'o','o','s','s'}; ce = {'b','r','b','r'};               % Moho Ps, MLD, PpPs, PpSs; circle direct, square multiple; blue +, red -
tA = tq(:,1) + tq(:,2)*p2;

FW = 7.0; mb = 0.40; ph = 1.45; ph3 = 1.15; gy = 0.60; FH = mb + ph3 + 2*(gy + ph) + 0.45;
fig = figure('Visible','off','Units','inches','Position',[0.5 0.5 FW FH],'Color','w','PaperPositionMode','auto');
colormap(fig, seismic(3));
Yr = [mb + ph3 + gy + ph + gy, mb + ph3 + gy, mb]/FH; H = ph/FH; n = @(x) x/FW;
% ---- row 1: data domain
WiggleGather(axes('Position',[n(0.50) Yr(1) n(1.45) H]), t, rayP, rf.d, tw, fs, '(a) AU.KMBL (raw)', 1, tA, ce, xt);
WiggleGather(axes('Position',[n(2.01) Yr(1) n(1.45) H]), t, rayP, filt.drec{1}', tw, fs, '(b) AU.KMBL (filtered)', 0, tA(1:2), ce(1:2), xt);
ax = axes('Position',[n(3.76) Yr(1) n(1.40) H]); hold on; i6 = t >= 6; sp = 2.5; cl = 1.1;   % normalised over tau >= 6 s; Moho clipped
V = {filt.drec{1}', filt.drec{2}', rf.R.dfilt'}; off = -(1:3)*sp;
lb = {'denoised: FISTA, \lambda = 0.8', 'FISTA, \lambda = 1.4', 'SRTIS (GJI)'};
for j = 1:3
    [pw_, dm] = MigratedPhaseWeightedStack(rf.d, V{j}, t, rayP); pw_ = pw_(:)'/max(abs(pw_(i6)));
    if j == 1
        p0 = MigratedPhaseWeightedStack(rf.d, rf.d, t, rayP); p0 = p0(:)'/max(abs(p0(i6))); wfill(t, max(min(p0, cl), -cl), 0);
        for k = 1:4, [~, ik] = min(abs(t - tq(k,1))); w = max(ik-8,1):min(ik+8,numel(t)); [~, mx] = max(abs(p0(w)));
            fprintf('input PWS (no CRISP-RF) at arrival %d (tau %.2f): %.2f\n', k, tq(k,1), p0(w(mx))); end
        i8 = t > 7 & t < 9; [v8, k8] = min(p0(i8)); t8 = t(i8); fprintf('input PWS trough 7-9 s at tau %.2f (%.2f)\n', t8(k8), v8);
    end
    wfill(t, max(min(pw_, cl), -cl), off(j)); text(21.7, off(j) + 0.95, lb{j}, 'HorizontalAlignment','right','FontSize',fs-2);
    it = t > 11 & t < 14; [v, i] = min(pw_(it)); tt = t(it); i8 = t > 7 & t < 9; [v8, k8] = min(pw_(i8)); t8 = t(i8);
    fprintf('migrated PWS %s: MLD trough tau %.2f (%.2f); trough 7-9 s at tau %.2f (%.2f) [normalised tau >= 6 s]\n', lb{j}, tt(i), v, t8(k8), v8);
end
text(21.7, 0.95, 'input (PWS, no CRISP-RF)', 'HorizontalAlignment','right','FontSize',fs-2);
for j = 1:4, plot(tq(j,1), 1.75, 'v', 'MarkerSize', 4, 'MarkerFaceColor', ce{j}, 'MarkerEdgeColor', ce{j}); end
xlim(tw); ylim([off(3) - 1.4, 2.1]); set(ax,'YTick',[],'FontSize',fs-1,'XTick',xt,'Layer','top','Box','off'); xlabel('\tau (s)','FontSize',fs);
sl = 1./[3.85 4.5 4.3] - 1./[6.4 8.1 8.0]; Hz = cumsum([31 34]);                % Ps delay per km at p = 0, migration model of Olugboji et al. (2023)
tz = @(z) arrayfun(@(zz) sum(sl .* max(0, min(zz, [Hz Inf]) - [0 Hz])), z); zt = [50 100 150];
ax2 = axes('Position', get(ax,'Position'), 'Color','none', 'XAxisLocation','top', 'YAxisLocation','right', 'YTick',[], ...
    'XLim', tw, 'XTick', tz(zt), 'XTickLabel', [string(zt(1:end-1)) zt(end)+" km"], 'FontSize', fs-2, 'Box', 'off', 'TickLength', [0.02 0.02], 'XTickLabelRotation', 0);
title(ax2, '(c) AU.KMBL stacks (PWS)', 'FontSize', fs);
zz = 0:0.1:250; tzz = tz(zz); fprintf('approx. depth: Moho tau %.2f -> %.0f km; MLD tau %.2f -> %.0f km; tau 7.9 -> %.0f km\n', ...
    tq(1,1), interp1(tzz, zz, tq(1,1)), tq(2,1), interp1(tzz, zz, tq(2,1)), interp1(tzz, zz, 7.9));
J = ObjectivePanel(axes('Position',[n(5.58) Yr(1) n(1.38) H]), F, rf.d, lam, fs, snap, {'e','f','g','h'}, '(d) Objective, \lambda = 0.8');
fprintf('J/J0 at snapshots: %s\n', sprintf('%.3f ', J(snap+1)/J(1)));
% ---- row 2: Radon domain, shared q axis
o = struct('tw', tw, 'qw', [-600 800], 'tq', tq, 'mk', {mk}, 'ce', {ce}, 'p2', p2, 'fs', fs, 'xt', xt, 'yt', -600:200:800);
band = struct('t', t, 'lo', max(filt.qref - 50, 0), 'hi', filt.qref + 50, 'tr', tw);
Mi = {F.m0, F.mk{F.keep==1}, F.mk{F.keep==10}, F.m}; ttl = {'(e) i = 0 (m_0)', '(f) i = 1', '(g) i = 10', '(h) i = 30'};
nzf = [1 F.nnz(1) F.nnz(10) F.nnz(30)]; w2 = (6.96 - 0.50 - 4*0.06)/5;
for j = 1:4
    oj = o; oj.ttl = ttl{j}; oj.ylab = j == 1; oj.nz = nzf(j); oj.band = []; if j == 4, oj.band = band; end
    RadonImage(axes('Position',[n(0.50 + (j-1)*(w2 + 0.06)) Yr(2) n(w2) H]), t, qs, Mi{j}, oj);
end
oj = o; oj.ttl = '(i) GJI solver (SRTIS)'; oj.ylab = false; oj.clp = 0.6; oj.inw = abs(rf.qsGJI) <= 800; oj.band = band;
RadonImage(axes('Position',[n(0.50 + 4*(w2 + 0.06)) Yr(2) n(w2) H]), t, rf.qsGJI, rf.R.mk1, oj);
% ---- row 3: (j), (k) signed amplitude along the streaks (shared y); (l) data, prediction, residual
nm = {'(j) Along the Moho Ps streak','(k) Along the MLD streak'}; xs = [0.50 3.81]; hh = gobjects(4,1);
for jj = 1:2
    ax = axes('Position',[n(xs(jj)) Yr(3) n(3.15) ph3/FH]); hold on;
    sq = linspace(-790, 790, 801); st = tq(jj,1) - (sq - tq(jj,2))*p2; ok = st >= t(1) & st <= t(end) & abs(sq - tq(jj,2)) <= 600;
    dq = sq(ok) - tq(jj,2); Mm = {F.m0, F.m, srtfista.F{2}.m, rf.R.mk1}; Qm = {qs, qs, qs, rf.qsGJI};
    cl = {[0.6 0.6 0.6], [0.85 0.2 0.1], [0.1 0.45 0.85], [0 0 0]}; lsy = {'-', '-', '-', '--'}; wv = zeros(1,4); pq = wv;
    for v = 1:4
        pr = interp2(Qm{v}, t, Mm{v}, sq(ok), st(ok)); [wv(v), pk, pq(v)] = hw(dq, pr);
        hh(v) = plot(dq, pr/abs(pk), lsy{v}, 'Color', cl{v}, 'LineWidth', 1.3 - 0.3*(v==1));
    end
    yline(0, ':', 'Color', [0.5 0.5 0.5]); xline(0, 'k:');
    xlim([-600 600]); ylim([-1.25 1.25]); set(ax,'FontSize',fs-1,'XTick',-400:400:400,'YTick',-1:0.5:1); grid on; box on;
    xlabel('q - q_{arrival}','FontSize',fs); title(nm{jj},'FontSize',fs);
    if jj == 1, ylabel('amplitude (norm.)','FontSize',fs);
    else, set(ax,'YTickLabel',[]); legend(hh, {'m_0 (least squares)','FISTA, \lambda = 0.8','FISTA, \lambda = 1.4','SRTIS (GJI)'}, ...
        'Location','north','NumColumns',2,'FontSize',fs-2,'Box','off'); end
    fprintf('%s: half-max width along q (|dq|<=500): m0 %.0f, FISTA0.8 %.0f, FISTA1.4 %.0f, SRTIS %.0f; peak dq: %s\n', nm{jj}, wv, sprintf('%.0f ', pq));
end
d = rf.d'; ld = mean(d,2); lr = mean(d - F.dpred, 2);   % numbers of the data / prediction / residual panel
fprintf('stack energy: residual/data = %.3f ; per-trace residual/data = %.3f\n', norm(lr)/norm(ld), norm(d(:)-F.dpred(:))/norm(d(:)));
fprintf('nonzero i=1 %.3f i=10 %.3f i=30 %.3f; misfit m0 %.3f -> %.3f\n', F.nnz([1 10 30]), F.res0, F.res(30));
exportgraphics(fig, fullfile(here, '..', '..', 'Figures', 'SI_SparseRadon', 'SupFig13_SparseSolverKMBL.png'), 'Resolution', 300);

function [w, pk, pdq] = hw(dq, y)
% half-max width of the arrival's own lobe: peak searched within |dq| <= 200, crossings within |dq| <= 500
a = abs(y); a(abs(dq) > 500) = 0; c = find(abs(dq) <= 200); [~, ic] = max(a(c)); i = c(ic); pk = y(i);
above = a >= a(i)/2; l = find(~above(1:i), 1, 'last'); r = find(~above(i:end), 1, 'first') + i - 1;
if isempty(l), l = find(abs(dq) <= 500, 1, 'first'); end; if isempty(r), r = find(abs(dq) <= 500, 1, 'last'); end
w = dq(r) - dq(l); pdq = dq(i);
end

function wfill(t, y, b)
% filled wiggle about baseline b: positive blue, negative red (as WiggleGather)
patch([t fliplr(t)], [b + max(y,0), b*ones(size(t))], [0.1 0.3 0.85], 'EdgeColor', 'none');
patch([t fliplr(t)], [b + min(y,0), b*ones(size(t))], [0.85 0.15 0.1], 'EdgeColor', 'none');
plot(t, b + y, 'k-', 'LineWidth', 0.4);
end
