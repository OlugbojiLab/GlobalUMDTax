function S = LambdaScan(results, dt, rayP, tPub, win)
% Post-processing of the global run applied to EVERY saved lambda model:
%   KdiagMask2 'negative' (target 4, fixed global reference model, tau 6-35 s) -> forward_radon_freq_umd -> mean stack,
%   normalised by max|stack| (as in the global run).
% For each lambda: trough nearest the published pick (|t - tPub| <= win) and whether it is the dominant negative arrival.
% results: 20x3 cell {lambda, maxiter, m (nt x 600)}; global config q = -800..800 (600), tau starts at 6.025 s.
qs = -800 + (1600/599)*(0:599);
Href = [2.8 14.83 13.18 120 0]; Vpr = [5.0 6.10 6.50 6.90 8.15]; Vsr = [2.85 3.53 3.71 3.93 4.52];
nl = size(results,1); m1 = results{1,3}; nt = size(m1,1); t = 6.025 + (0:nt-1)*dt;
S.t = t; S.lambda = cell2mat(results(:,1)); S.stack = nan(nl, nt); S.a = nan(nl,1); S.tk = nan(nl,1); S.dom = false(nl,1); S.nnz = nan(nl,1); S.amax = nan(nl,1);
for k = 1:nl
    m = results{k,3}; S.nnz(k) = nnz(m);
    if size(m,2) ~= numel(qs), error('LambdaScan: q grid %d != 600', size(m,2)); end
    Kn = KdiagMask2(m', t, qs, Href, Vpr, Vsr, 4, [6 35], 'negative');
    d = forward_radon_freq_umd((m'.*Kn)', dt, rayP, qs, 2, 0, 10);
    if size(d,1) ~= nt, d = d'; end
    s = mean(d, 2)'; if ~any(s), continue; end
    S.amax(k) = max(abs(s)); s = s / S.amax(k); S.stack(k,:) = s;
    iw = abs(t - tPub) <= win; [v, j] = min(s(iw)); tw = t(iw);
    S.a(k) = v; S.tk(k) = tw(j);
    [~, jg] = min(s); S.dom(k) = abs(t(jg) - tPub) <= win;
end
S.a(S.a > 0) = 0;
end
