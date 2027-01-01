% Supplementary Fig. 14: three stations with a negative arrival at 68-79 km, as processed in this global study.
% One row per station (MY.KOM, AU.PSA00, TM.SRDT):
%   binned RFs (wiggles) | the sparse Radon model at the value of lambda chosen for the station, with the mask band |
%   stacks: the input linear stack and the output stacks at that lambda and at lambda = 1.4, approximate depth on top.
% Everything is the processing of the global study: the saved SRTFISTA models for all 20 lambda values
% (q -800..800/600, t >= 6.025 s), KdiagMask2 'negative' (target 4, fixed reference model), forward_radon_freq_umd
% 0-10 Hz, and a mean stack normalised by its maximum.
% Markers: the pick of this study (tPub); the Moho Ps observed on the input stack; the Moho PpPs and PpSs predicted
% from a crust fitted to the data, with the thickness tied to the observed Ps time at <p^2> and Vp/Vs chosen to best
% fit the multiples' energy in the sparse Radon model (Vp fixed at CRUST1.0). Independent check: an H-kappa stack of
% the raw RFs (Zhu & Kanamori 2000; weights 0.7/0.2/0.1) agrees at MY.KOM and AU.PSA00 (Vp/Vs within 0.004) but not at
% TM.SRDT (27.0 km / 1.676 vs 24.2 km / 1.756); both are printed. Approximate depth: 1-D model at <p^2>, fitted crust,
% mantle delay rate calibrated so the pick lands on its catalogue depth (3-D model, Shen et al. 2013); the uncalibrated
% 1-D depth and the Pn/Sn rate are printed.
% Display only: bins whose waveform has a long-period baseline drift (|mean over 12-20 s| > 0.7 rms over 1-20 s) are
% left out of the wiggle panels; every bin is used in the inversion and the stacks.
% Input: ../../Data/SparseRadon/RealData70to80kmResults.mat (the binned RFs, the 20 SRTFISTA models and the CRUST1.0
% crust of each station; see the README in that folder). Helpers: lib/WiggleGather.m, lib/RadonImage.m,
% lib/KdiagMask2.m, lib/forward_radon_freq_umd.m, lib/seismic.m, and get_q_t.m and travelTimesAppx.m of CRISP-RF
% beside this script.
% Run from this folder:  matlab -nodisplay -nosplash -batch "RealData70to80km"
% Runtime: about 60 s.
clear; close all;
here = fileparts(mfilename('fullpath')); addpath(here, fullfile(here, 'lib'));
D = load(fullfile(here, '..', '..', 'Data', 'SparseRadon', 'RealData70to80kmResults.mat'));
sta = D.sta;
qs = -800 + (1600/599)*(0:599);
Href = [2.8 14.83 13.18 120 0]; Vpr = [5.0 6.10 6.50 6.90 8.15]; Vsr = [2.85 3.53 3.71 3.93 4.52];
fs = 8; tw = [1 20]; xt = 5:5:20; cl = 1.1; sp = 2.5;
FW = 7.0; mb = 0.40; ph = 1.40; gy = 0.72; FH = mb + 3*ph + 2*gy + 0.55; n = @(x) x/FW;
fig = figure('Visible','off','Units','inches','Position',[0.5 0.5 FW FH],'Color','w','PaperPositionMode','auto');
colormap(fig, seismic(3));
L = 'abcdefghi';
for k = 1:3
    nm = sta(k).name; lab = strrep(nm, '_', '.'); y0 = (mb + (3-k)*(ph + gy))/FH; H = ph/FH;
    tPub = sta(k).tPub; zPub = sta(k).zPub;
    % ---- data (drop NaN traces only)
    t0 = sta(k).time(:)'; d0 = sta(k).radRF'; rayP = sta(k).rayP;
    bad = any(isnan(d0),2); d0 = d0(~bad,:); rayP = rayP(~bad); dt = t0(2) - t0(1); p2 = mean(rayP.^2);
    % ---- saved models: the station's lambda and lambda 1.4; lambda screen over all 20
    res = sta(k).results; lam = cell2mat(res(:,1));
    for r = 1:size(res,1), res{r,3} = full(res{r,3}); end   % the file stores the models sparse (they are mostly zeros)
    [~, kh] = min(abs(lam - sta(k).lamHand)); [~, k14] = min(abs(lam - 1.4)); kk = [kh k14];
    m = res{kh,3}; nt = size(m,1); i6 = find(t0 > 6, 1); tC = t0(i6 + (0:nt-1));   % time axis of the saved models (dt 0.025 or 0.05 s)
    % ---- observed Moho Ps; crust: H tied to Ps, Vp/Vs from the multiples in the sparse Radon model; H-kappa stack as a check
    ia = t0 >= 1 - 1e-9 & t0 <= 26 + 1e-9; ta = t0(ia); st = mean(d0(:,ia), 1); w = ta > 2 & ta < 6.5; [~, iM] = max(st.*w - ~w); tPs = ta(iM);
    eta = @(v) sqrt(1./v.^2 - p2); vp = sta(k).VpCrust; H1 = tPs/(eta(sta(k).VsCrust) - eta(vp));            % CRUST1.0 Vp/Vs, H from Ps
    [Hc, kc] = radonFit(m, tC, qs, tPs, p2, vp, 1.60:0.002:2.00); vs = vp/kc;
    [Hh, kh_] = hkStack(t0, d0, rayP, vp, 15:0.1:50, 1.60:0.002:2.00);
    tPpPs = Hc*(eta(vs) + eta(vp)); tPpSs = 2*Hc*eta(vs);
    % ---- approximate depth (1-D at <p^2>): crust Hc (fitted Vp/Vs), mantle rate calibrated to the catalogue depth
    tz1 = @(z) (min(z,Hc))*(eta(vs) - eta(vp)) + max(z - Hc, 0)*(eta(sta(k).Sn) - eta(sta(k).Pn)); z1 = fzero(@(z) tz1(z) - tPub, 70);
    rM = (tPub - tz1(Hc))/(zPub - Hc);                       % mantle Ps delay per km that reproduces the catalogue depth
    tz = @(z) (min(z,Hc))*(eta(vs) - eta(vp)) + max(z - Hc, 0)*rM; zt = [50 100 150];
    Sl = scanAll(res, tC, dt, rayP, qs, Href, Vpr, Vsr, tPub);
    [~, qref] = KdiagMask2(m', tC, qs, Href, Vpr, Vsr, 4, [6 35], 'both');
    out = cell(1,2);
    for j = 1:2
        mj = res{kk(j),3}; Kn = KdiagMask2(mj', tC, qs, Href, Vpr, Vsr, 4, [6 35], 'negative');
        dj = forward_radon_freq_umd((mj'.*Kn)', dt, rayP, qs, 2, 0, 10); if size(dj,1) ~= nt, dj = dj'; end
        s = mean(dj, 2)'; out{j} = s/max(abs(s));
    end
    % markers: MLD at the pick (q from 1-D model for a conversion at the catalogue depth), Moho PpPs, PpSs
    [qM, tauM] = get_q_t([Hc, max(zPub - Hc, 1), 0], [vp sta(k).Pn sta(k).Pn], [vs sta(k).Sn 0.95*sta(k).Sn]);
    tqR = [tPub - qM(2,1)*p2, qM(2,1); tauM(1,2), qM(1,2); tauM(1,3), qM(1,3)];
    fprintf('%s: %d bins, p %.3f-%.3f; Moho Ps t %.2f; PpPs %.2f, PpSs %.2f (pick %.2f s, %.1f km)\n', ...
        lab, numel(rayP), min(rayP), max(rayP), tPs, tPpPs, tPpSs, tPub, zPub);
    fprintf('   crust (used): H %.1f km, Vp/Vs %.3f (H from Ps, Vp/Vs from Radon multiples) | H-kappa stack check: H %.1f km, Vp/Vs %.3f | CRUST1.0 Vp/Vs %.3f (H from Ps %.1f km; CRUST1 Moho %.1f km), Vp %.2f\n', ...
        Hc, kc, Hh, kh_, vp/sta(k).VsCrust, H1, sta(k).Moho, vp);
    fprintf('   mantle delay rate: CRUST1 Pn/Sn %.4f s/km, calibrated to catalogue %.4f s/km\n', eta(sta(k).Sn) - eta(sta(k).Pn), rM);
    fprintf('   1-D depth at the pick: %.1f km (catalogue, 3-D model: %.1f km); 1-D predicted MLD (tau,q) = (%.2f, %.0f); multiples (tau,q) PpPs (%.2f, %.0f) PpSs (%.2f, %.0f)\n', ...
        z1, zPub, tqR(1,:), tqR(2,:), tqR(3,:));
    for j = 1:2
        iw = abs(tC - tPub) <= 1.0; [v, i] = min(out{j}(iw)); tw_ = tC(iw); [vg, ig] = min(out{j});
        fprintf('   lambda %.1f: output trough near pick t %.2f (%.2f); global min t %.2f (%.2f); nonzero %.1f%%\n', lam(kk(j)), tw_(i), v, tC(ig), vg, 100*nnz(res{kk(j),3})/numel(m));
    end
    nOK = sum(Sl.a <= -0.5); nNE = sum(Sl.amax > 0); tk = Sl.tk(Sl.a <= -0.5);
    fprintf('   dt %.3f s; lambda screen: %d/%d non-empty lambdas recover the pick (trough <= -0.5 within 1 s); t %.2f +- %.2f s\n', dt, nOK, nNE, mean(tk), std(tk));
    fprintf('   per lambda (lambda, trough t near pick, amp, global-min t): %s\n', sprintf('[%.1f %.2f %.2f %.2f] ', [lam Sl.tk Sl.a Sl.tg]'));
    % ---- (a) raw RFs
    tA = [tPs tPub tPpPs tPpSs]; cA = {'b','r','b','r'};
    dr = abs(mean(d0(:, t0 >= 12 & t0 <= 20), 2)) ./ rms(d0(:, t0 >= 1 & t0 <= 20), 2); sh = dr <= 0.7;   % display only
    fprintf('   display: %d of %d bins shown (dropped p = %s, drift %s)\n', sum(sh), numel(sh), mat2str(rayP(~sh),3), mat2str(dr(~sh)',2));
    WiggleGather(axes('Position',[n(0.50) y0 n(1.80) H]), t0, rayP(sh), d0(sh,:), tw, fs, sprintf('(%s) %s (raw)', L(3*k-2), lab), 1, tA, cA, xt);
    text(0.97, 0.06, sprintf('%d bins', sum(sh)), 'Units','normalized','HorizontalAlignment','right','FontSize',fs-2, ...
        'BackgroundColor','w','Margin',1);
    % ---- (b) final Radon model, hand lambda, with the mask band
    o = struct('tw', [6 20], 'qw', [-400 800], 'tq', tqR, 'mk', {{'o','s','s'}}, 'ce', {{'r','b','r'}}, 'p2', p2, 'fs', fs, ...
        'xt', 10:5:20, 'yt', -400:400:800, 'ylab', true, 'nz', nnz(m)/numel(m), ...
        'ttl', sprintf('(%s) Sparse Radon model, \\lambda = %.1f', L(3*k-1), lam(kh)));
    o.band = struct('t', tC, 'lo', max(qref - 10, 0), 'hi', qref + 300, 'tr', [6 35]);
    RadonImage(axes('Position',[n(2.80) y0 n(1.80) H]), tC, qs, m, o);
    % ---- (c) stacks
    ax = axes('Position',[n(4.72) y0 n(2.24) H]); hold on;
    patch([tw(1) 6 6 tw(1)], [-10 -10 10 10], [0.93 0.93 0.93], 'EdgeColor', 'none');
    s0 = mean(d0, 1); s0 = s0/max(abs(s0(t0 >= 6 & t0 <= tw(2))));
    iw = t0 >= tw(1) & t0 <= tw(2); wfill(t0(iw), max(min(s0(iw), cl), -cl), 0);
    ic = tC <= tw(2);
    for j = 1:2, wfill(tC(ic), max(min(out{j}(ic), cl), -cl), -j*sp); end
    text(tw(2) - 0.3, 0.95, 'input (linear)', 'HorizontalAlignment','right','FontSize',fs-2);
    text(tw(2) - 0.3, -sp + 0.95, sprintf('CRISP-RF, \\lambda = %.1f', lam(kh)), 'HorizontalAlignment','right','FontSize',fs-2);
    text(tw(2) - 0.3, -2*sp + 0.95, sprintf('CRISP-RF, \\lambda = %.1f', lam(k14)), 'HorizontalAlignment','right','FontSize',fs-2);
    text(tw(1) + 0.3, -2*sp - 1.15, sprintf('pick at %d/%d \\lambda', nOK, nNE), 'FontSize', fs-2);
    xline(tPub, 'r:', 'LineWidth', 0.8);
    for j = 1:4, plot(tA(j), 1.75, 'v', 'MarkerSize', 4, 'MarkerFaceColor', cA{j}, 'MarkerEdgeColor', cA{j}); end
    xlim(tw); ylim([-2*sp - 1.45, 2.1]); set(ax,'YTick',[],'FontSize',fs-1,'XTick',xt,'Layer','top','Box','off'); xlabel('t (s)','FontSize',fs);
    ax2 = axes('Position', get(ax,'Position'), 'Color','none', 'XAxisLocation','top', 'YAxisLocation','right', 'YTick',[], ...
        'XLim', tw, 'XTick', arrayfun(tz, zt), 'XTickLabel', [string(zt(1:end-1)) zt(end)+" km"], 'FontSize', fs-2, ...
        'Box', 'off', 'TickLength', [0.02 0.02], 'XTickLabelRotation', 0);
    title(ax2, sprintf('(%s) %s stacks (pick %.0f km)', L(3*k), lab, zPub), 'FontSize', fs);
end
exportgraphics(fig, fullfile(here, '..', '..', 'Figures', 'SI_SparseRadon', 'SupFig14_RealData70to80km.png'), 'Resolution', 300);

function S = scanAll(results, tC, dt, rayP, qs, Href, Vpr, Vsr, tPub)
% post-processing at every saved lambda (as lib/LambdaScan.m, but with the station's own time axis and dt)
nl = size(results,1); S.a = nan(nl,1); S.tk = nan(nl,1); S.tg = nan(nl,1); S.amax = zeros(nl,1); nt = numel(tC);
for k = 1:nl
    m = results{k,3}; Kn = KdiagMask2(m', tC, qs, Href, Vpr, Vsr, 4, [6 35], 'negative');
    d = forward_radon_freq_umd((m'.*Kn)', dt, rayP, qs, 2, 0, 10); if size(d,1) ~= nt, d = d'; end
    s = mean(d, 2)'; if ~any(s), continue; end
    S.amax(k) = max(abs(s)); s = s/S.amax(k); iw = abs(tC - tPub) <= 1.0; [v, j] = min(s(iw)); tw = tC(iw);
    S.a(k) = v; S.tk(k) = tw(j); [~, jg] = min(s); S.tg(k) = tC(jg);
end
S.a(S.a > 0) = 0;
end

function [Hb, kb] = hkStack(t, d, p, vp, Hs, Ks)
% H-kappa stack (Zhu & Kanamori 2000) of the binned RFs d (np x nt): weights 0.7 Ps, 0.2 PpPs, -0.1 PpSs; Vp fixed
[HH, KK] = ndgrid(Hs, Ks); S = zeros(size(HH)); w = [0.7 0.2 -0.1]; np = numel(p);
for r = 1:np
    F = griddedInterpolant(t, d(r,:), 'linear', 'none'); es = sqrt((KK/vp).^2 - p(r)^2); ep = sqrt(1/vp^2 - p(r)^2);
    T = {HH.*(es - ep), HH.*(es + ep), 2*HH.*es};
    for c = 1:3, v = F(T{c}); v(isnan(v)) = 0; S = S + w(c)*v/np; end
end
[~, ix] = max(S(:)); Hb = HH(ix); kb = KK(ix);
end

function [Hb, kb] = radonFit(m, tC, qs, tPs, p2, vp, Ks)
% check: H tied to the observed Ps at <p^2>; Vp/Vs maximising sparse-model energy (+ at PpPs, - at PpSs; Gaussian 0.25 s x 60)
[TT, QQ] = ndgrid(tC, qs); sc = zeros(size(Ks)); HK = zeros(size(Ks)); mp = max(m, 0); mn = max(-m, 0);
for j = 1:numel(Ks)
    vs = vp/Ks(j); HK(j) = tPs/(sqrt(1/vs^2 - p2) - sqrt(1/vp^2 - p2)); [q, tau] = get_q_t([HK(j) 0], [vp 8.1], [vs 4.5]);
    g = @(c) exp(-((TT - tau(1,c))/0.25).^2 - ((QQ - q(1,c))/60).^2);
    sc(j) = sum(mp.*g(2), 'all') + sum(mn.*g(3), 'all');
end
[~, jb] = max(sc); Hb = HK(jb); kb = Ks(jb);
end

function wfill(t, y, b)
% filled wiggle about baseline b: positive blue, negative red (as WiggleGather)
t = t(:)'; y = y(:)';
patch([t fliplr(t)], [b + max(y,0), b*ones(size(t))], [0.1 0.3 0.85], 'EdgeColor', 'none');
patch([t fliplr(t)], [b + min(y,0), b*ones(size(t))], [0.85 0.15 0.1], 'EdgeColor', 'none');
plot(t, b + y, 'k-', 'LineWidth', 0.4);
end
