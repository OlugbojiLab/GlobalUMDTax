function MaskBounds()
% Supplementary Figure 16: the Radon mask contains the conversions of realistic Earth models.
% (a) Green band, the mask applied in this study (+-155 about its centre line, thick). Coloured lines, one per
% station, the curvature of a direct Ps conversion in CRUST1.0 crust over the station's CAM-22 mantle, by class.
% Top axis, approximate depth of a direct conversion in the reference model; box, the range of (b, c).
% (b) Zoom on 50-150 km depth. (c) The same, with each station's discontinuities added to its model (5% contrast;
% grey, without). Curvature q in s/(s/km)^2.
%
% The mask centre line is the Ps curvature of an interface swept through the fixed reference model; the applied
% mask is q_ref - 10 to q_ref + 300, drawn here as its symmetric equivalent, centre q_ref + 145, half-width 155.
%
% Inputs
%   ../../Data/SparseRadon/MaskBoundsCurves.mat   per-station realistic Ps-curvature curves (C0, CU) on tg, with
%                                                 the station's class (cls). Built by ComputeMaskBoundsCurves.m
%   get_q_t.m, travelTimesAppx.m                  CRISP-RF functions, beside this script
% Output
%   ../../Figures/SI_SparseRadon/SupFig16_MaskBounds.png
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "MaskBounds"   (about 5 s)
% Prints how many station curves stay inside the applied mask, and the offset of the realistic curves from its centre.
close all;
K = load('../../Data/SparseRadon/MaskBoundsCurves.mat'); tg = K.tg; cls = string(K.cls(:));
Href = [2.8 14.83 13.18 120 0]; Vpr = [5.0 6.10 6.50 6.90 8.15]; Vsr = [2.85 3.53 3.71 3.93 4.52];
hb = linspace(20,200,100); tq = zeros(100,2);
for k = 1:100, H = Href; H(end-1) = hb(k); [q, tau] = get_q_t(H, Vpr, Vsr); tq(k,:) = [tau(4,1) q(4,1)]; end
qref = @(t) interp1(tq(:,1), tq(:,2), t, 'linear', 'extrap'); Q = qref(tg);
mc = @(t) qref(t) + 145; hw = 155;                                            % symmetric presentation of [Q-10, Q+300]
c1 = 2.8*(1/2.85-1/5.0) + 14.83*(1/3.53-1/6.10) + 13.18*(1/3.71-1/6.50); tz = @(z) c1 + (z-30.81)*(1/4.52-1/8.15);
inside = @(C) all(abs(C - (Q + 145)) <= hw | isnan(C), 2);
in0 = inside(K.C0); in1 = inside(K.CU(:,:,1)); in2 = inside(K.CU(:,:,2)); n = numel(in0);
fs = 21; fig = figure('Visible','off','Position',[40 40 1500 800], 'Color','w');
xa = [5 35]; ya = [0 900]; xz = tz([50 150]); yz = [mc(xz(1)) - hw - 25, mc(xz(2)) + hw + 25];
axa = axes('Position',[0.072 0.115 0.37 0.72]);
hl = panel(axa, tg, K.C0, cls, mc, hw, xa, ya, fs, tz, [50 100 150 200 250 300], []);
plot(axa, xz([1 2 2 1 1]), yz([1 1 2 2 1]), 'k-', 'LineWidth', 1.5);
text(axa, xz(2) + 0.4, yz(1) + 25, '(b, c)', 'FontSize', fs-2);
legend(axa, hl, {'applied mask', 'its centre', 'Ps curvature, realistic model: C1', 'C2', 'C3', 'C4'}, ...
    'Location', 'northwest', 'FontSize', fs-4, 'AutoUpdate', 'off');
text(axa, -0.15, 1.13, '(a)', 'Units','normalized', 'FontSize', fs+2, 'FontWeight','bold');
axb = axes('Position',[0.545 0.555 0.44 0.31]);
panel(axb, tg, K.C0, cls, mc, hw, xz, yz, fs, tz, [50 75 100 125 150], []); set(axb, 'XTickLabel', []); xlabel(axb, '');
text(axb, 0.02, 0.88, sprintf('without discontinuities: %d of %d inside', sum(in0), n), 'Units','normalized', 'FontSize', fs-2);
text(axb, -0.13, 1.25, '(b)', 'Units','normalized', 'FontSize', fs+2, 'FontWeight','bold');
axc = axes('Position',[0.545 0.115 0.44 0.31]);
panel(axc, tg, K.CU(:,:,1), cls, mc, hw, xz, yz, fs, [], [], K.C0);
text(axc, 0.02, 0.88, sprintf('with discontinuities (5%%; grey, without): %d of %d inside', sum(in1), n), 'Units','normalized', 'FontSize', fs-2);
text(axc, -0.13, 1.08, '(c)', 'Units','normalized', 'FontSize', fs+2, 'FontWeight','bold');
out_dir = '../../Figures/SI_SparseRadon'; if ~isfolder(out_dir), mkdir(out_dir); end
exportgraphics(fig, fullfile(out_dir, 'SupFig16_MaskBounds.png'), 'Resolution', 250);
disp('wrote ../../Figures/SI_SparseRadon/SupFig16_MaskBounds.png');
D = K.C0 - (Q + 145);
fprintf('realistic Ps curvature inside the applied mask (centre Q+145, half-width 155 = [Q-10, Q+300]), tau 6-35 s:\n');
fprintf('  without discontinuities %d/%d; with them, 5%% contrast %d/%d; 10%% contrast %d/%d; same stations: %d\n', ...
    sum(in0), n, sum(in1), n, sum(in2), n, isequal(in0, in1, in2));
fprintf('  realistic curve - mask centre: median %+.0f, 1%% %+.0f, 99%% %+.0f, min %+.0f, max %+.0f (half-width 155)\n', ...
    median(D(:),'omitnan'), quantile(D(:),0.01), quantile(D(:),0.99), min(D(:)), max(D(:)));
fprintf('  zoom (b, c): tau %.2f-%.2f s = 50-150 km in the reference model\n', xz);
end

function hl = panel(ax, tg, C, cls, mc, hw, xl, yl, fs, tz, zt, Cgrey)
% applied mask (centre +- half-width) and one realistic Ps-curvature curve per station (by class; optional grey underlay)
hold(ax, 'on'); set(ax, 'FontSize', fs); g = [0 0.55 0]; tt = linspace(xl(1), xl(2), 200);
cn = ["C1","C2","C3","C4"]; col = [0.85 0.20 0.15; 0.15 0.45 0.80; 0.95 0.60 0.10; 0.30 0.30 0.30];
hW = fill(ax, [tt fliplr(tt)], [mc(tt)-hw fliplr(mc(tt)+hw)], [0.90 0.97 0.90], 'EdgeColor','none');
plot(ax, tt, mc(tt)-hw, '--', 'Color', g, 'LineWidth', 1.4); plot(ax, tt, mc(tt)+hw, '--', 'Color', g, 'LineWidth', 1.4);
hQ = plot(ax, tt, mc(tt), '-', 'Color', g, 'LineWidth', 3);
if ~isempty(Cgrey), plot(ax, tg, Cgrey', '-', 'Color', [0.72 0.72 0.72], 'LineWidth', 0.5); end
hc = gobjects(4,1);
for k = 1:4
    m = cls == cn(k); plot(ax, tg, C(m,:)', '-', 'Color', [col(k,:) 0.35], 'LineWidth', 0.6);
    hc(k) = plot(ax, nan, nan, '-', 'Color', col(k,:), 'LineWidth', 2.5);
end
xlim(ax, xl); ylim(ax, yl); box(ax, 'on'); xlabel(ax, 'Intercept time, \tau (s)'); ylabel(ax, 'Curvature, q');
hl = [hW hQ hc'];
if ~isempty(tz)
    a2 = axes('Position', ax.Position, 'XAxisLocation','top', 'YAxisLocation','right', 'Color','none', 'XLim', xl, ...
        'YTick', [], 'XTick', tz(zt), 'XTickLabel', string(zt), 'FontSize', fs, 'Box', 'off');
    xlabel(a2, 'Depth of a direct conversion (km)');
end
end
