function TwoMLDs()
% Supplementary Figure 18: stations with two velocity decreases above the thermal LAB.
% (a) Denoised receiver functions of the stations with two MLDs, by class, ordered by the depth of the shallower
% MLD. Each trace is on its own depth axis, scaled to its catalogued arrival and clipped at 1.5 times it; lobes
% smaller than 10% of the catalogued arrival are not shaded. Triangles, the catalogued arrival; circles, the
% second arrival. (b) Share of stations with a second velocity decrease (dashed outline) and with two MLDs
% (filled), by class and tectonic setting (SC, super-cratons; CM, craton margins; YC, young continents; AM&R,
% active margins and ridges). Whiskers, the range over nine combinations of amplitude threshold (0.3, 0.5, 0.7)
% and separation (15, 20, 30 km). (c) Depth of the shallower against the deeper MLD. Stars, RSSD and ECSD from
% Liu et al. (2023). (d) Receiver functions at H24A, I23A and I31A; orange bars, the MLD depths of Liu et al.
% (2023).
%
% Method. The sequenced, denoised traces of Figure 3b-e are on a Ps delay-time axis (6-31 s). Each trace is
% converted to depth with its own factor k (km/s), chosen so that the trough matching the catalogued pick
% (Neg_Depth) lands exactly at Neg_Depth; this keeps the conversion consistent with the 3-D migration behind
% Neg_Depth, and the 1-D value K0 = 1/(1/4.55 - 1/8.1) = 10.38 km/s is the starting guess for the match. A second
% negative arrival is a trough at 67-300 km depth, at least SEP km from the pick, with amplitude at least RATIO
% times the pick's, and not the side lobe of a positive arrival (no positive peak at least twice its size within
% 12 km). "Two MLDs" means the pick and the second arrival are both shallower than the CAM-22 thermal LAB.
%
% Inputs
%   ../../Data/MachineLearningData/RFs/sequenced_cluster{0..3}.mat                             denoised traces
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv   picks, GMM k = 4, settings
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_WINT.csv    WINTERC-G classes
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv            station coordinates
%   ../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc    Priestley et al. (2024); 'thickness' is the thermal LAB
% Output
%   ../../Figures/SI_Discontinuities/SupFig18_TwoMLDs.png
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "TwoMLDs"   (about 1 min)
% Prints the scan counts, the sensitivity to the thresholds, and the comparison with Liu et al. (2023).
R = '../../Data/MachineLearningData/';
T = readtable([R 'rf_global_clustering/results/clustered_data_Neg_CAM22.csv']);
TW = readtable([R 'rf_global_clustering/results/clustered_data_Neg_WINT.csv']);
M = readtable([R 'rf_global_clustering/data/Data_Global_R1Meta.csv']);
assert(all(string(M.StationName) == string(T.StationName)) && all(string(TW.StationName) == string(T.StationName)));
K0 = 1/(1/4.55 - 1/8.1);
ZMIN = 67; ZMAX = 300;                 % first ~0.45 s of the window carries edge energy; window ends ~31 s
RATIO = 0.5; SEP = 20;                 % main criteria; sensitivity below
ML2C = [3 4 1 2];                      % ML label 0..3 -> paper class C3, C4, C1, C2
% CAM-22 thermal LAB at each station (as Figure 3: 'thickness', linear interpolation)
nc = '../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc';
cv = {ncinfo(nc).Variables.Name}; lo = double(ncread(nc, cv{contains(cv,'lon','IgnoreCase',true)}));
la = double(ncread(nc, cv{contains(cv,'lat','IgnoreCase',true)})); th = double(ncread(nc, 'thickness'));
[LO, LA] = ndgrid(lo, la); LO(LO > 180) = LO(LO > 180) - 360;
F = scatteredInterpolant(LO(:), LA(:), th(:), 'linear', 'none'); LAB = F(M.Longitude, M.Latitude);
tec = T.TectonicType; tec(tec == 5) = 2; tec(tec == 6) = 3; TEC = {'SC','CM','YC','AM&R'};

%% scan: the second negative arrival in each trace
S = struct('name',{},'cls',{},'clsW',{},'tec',{},'lab',{},'k',{},'matched',{},'zp',{},'ap',{},'z',{},'x',{},'trz',{},'tra',{},'pnb',{});
for c = 0:3
  d = load(sprintf('%sRFs/sequenced_cluster%d.mat', R, c)); t = d.time_vector(:)';
  sn = strtrim(string(d.station_names_sorted(:))); [~, loc] = ismember(sn, string(T.StationName)); assert(all(loc > 0));
  X = d.rf_matrix_sorted; X = X - mean(X, 2); X = X ./ max(abs(X), [], 2);     % as the Fig. 3 record sections
  for i = 1:size(X, 1)
    j0 = loc(i); x = X(i, :); nd = T.Neg_Depth(j0);
    id = find(islocalmin(x, 'MinProminence', 0.02) & x < 0);
    s.name = sn(i); s.cls = ML2C(c+1); s.clsW = ML2C(TW.GMM_k4(j0)+1); s.tec = tec(j0); s.lab = LAB(j0); s.x = x;
    [dt, jm] = min(abs(t(id) - nd/K0)); kk = nd / t(id(jm));
    s.matched = ~isempty(jm) && dt <= 2.0 && kk >= 9.0 && kk <= 11.2;   % k bound does the screening (3-D spread)
    if s.matched, s.k = kk; s.zp = nd; s.ap = -x(id(jm)); else, s.k = K0; s.zp = nd; s.ap = NaN; end
    s.z = s.k * t; s.trz = s.z(id); s.tra = -x(id);
    % side-lobe guard: largest positive within 12 km of each trough, relative to the trough's size
    s.pnb = arrayfun(@(q) max(x(abs(s.z - s.z(q)) <= 12)) / -x(q), id);
    S(end+1) = s; %#ok<SAGROW>
  end
end
n = numel(S); mt = [S.matched];
P = @(varargin) fprintf(varargin{:});
kk = [S(mt).k];
P('Two-MLD scan. %d stations; pick matched to a trough in the trace: %d (%.0f%%); unmatched (excluded): %d\n', n, sum(mt), 100*mean(mt), sum(~mt));
P('depth factor k (km/s): median %.2f, IQR %.2f-%.2f; 1-D K0 = %.2f\n', median(kk), quantile(kk,.25), quantile(kk,.75), K0);
for c = 1:4, P('  C%d unmatched: %d/%d\n', c, sum(~mt & [S.cls]==c), sum([S.cls]==c)); end

% main criteria
[sec, zs, as] = scan(S, RATIO, SEP, ZMIN, ZMAX);
two = sec & zs < [S.lab] & [S.zp] < [S.lab];
shal = sec & zs < [S.zp]; deep = sec & zs > [S.zp];
P('\nMain criteria: second trough >= %.0f%% of the pick, >= %d km from it, %d-%d km depth\n', 100*RATIO, SEP, ZMIN, ZMAX);
P('%-6s %4s | %-18s | %-9s %-9s | %-16s\n', 'class', 'n', 'second negative', 'shallower', 'deeper', 'two MLDs (<LAB)');
for c = 1:4
  m = mt & [S.cls] == c; P('C%-5d %4d | %4d (%3.0f%%)       | %4d      %4d      | %4d (%3.0f%%)\n', c, sum(m), sum(sec & m), 100*sum(sec&m)/sum(m), sum(shal&m), sum(deep&m), sum(two&m), 100*sum(two&m)/sum(m));
end
m = mt; P('%-6s %4d | %4d (%3.0f%%)       | %4d      %4d      | %4d (%3.0f%%)\n', 'all', sum(m), sum(sec&m), 100*sum(sec&m)/sum(m), sum(shal&m), sum(deep&m), sum(two&m), 100*sum(two&m)/sum(m));
P('\nBy tectonic setting (SL2013sv, merged as Fig. 4)\n');
for g = 1:4
  m = mt & [S.tec] == g; P('%-6s %4d | %4d (%3.0f%%)       | %4d      %4d      | %4d (%3.0f%%)\n', TEC{g}, sum(m), sum(sec&m), 100*sum(sec&m)/sum(m), sum(shal&m), sum(deep&m), sum(two&m), 100*sum(two&m)/sum(m));
end
% where the two MLDs lie
z1 = min([S.zp; zs]); z2 = max([S.zp; zs]);
P('\nTwo-MLD stations (n %d): shallower MLD median %.0f km (IQR %.0f-%.0f); deeper MLD median %.0f km (IQR %.0f-%.0f); separation median %.0f km\n', ...
  sum(two), median(z1(two)), quantile(z1(two),.25), quantile(z1(two),.75), median(z2(two)), quantile(z2(two),.25), quantile(z2(two),.75), median(z2(two)-z1(two)));
for c = 1:4
  m = two & [S.cls] == c; if ~any(m), continue; end
  P('  C%d (n %d): shallower %.0f [%.0f-%.0f], deeper %.0f [%.0f-%.0f]; catalogued pick is the shallower one at %d/%d\n', c, sum(m), median(z1(m)), quantile(z1(m),.25), quantile(z1(m),.75), median(z2(m)), quantile(z2(m),.25), quantile(z2(m),.75), sum(m & [S.zp] == z1), sum(m));
end
P('  both within 70-100 and 105-135 km (Liu-like pairing): %d\n', sum(two & z1 >= 70 & z1 <= 100 & z2 >= 105 & z2 <= 135));
% C3 depth groups
m3 = mt & [S.cls] == 3; dg = m3 & [S.zp] >= 110 & [S.zp] <= 160; sg = m3 & [S.zp] >= 60 & [S.zp] < 100;
P('\nC3 depth groups: pick 60-100 km n %d (second neg %d, two MLD %d); pick 110-160 km n %d (second neg %d, of which shallower %d; two MLD %d)\n', ...
  sum(sg), sum(sg&sec), sum(sg&two), sum(dg), sum(dg&sec), sum(dg&shal), sum(dg&two));

% sensitivity
P('\nSensitivity (matched stations; stations with a second negative / two MLDs):\n');
for r = [0.3 0.5 0.7]
  for sp = [15 20 30]
    [q, qz] = scan(S, r, sp, ZMIN, ZMAX); q2 = q & qz < [S.lab] & [S.zp] < [S.lab];
    P('  ratio %.1f, sep %2d km: %3d (%2.0f%%) / %3d (%2.0f%%)   [C1 %d, C2 %d, C3 %d, C4 %d two-MLD]\n', r, sp, sum(q&mt), 100*sum(q&mt)/sum(mt), sum(q2&mt), 100*sum(q2&mt)/sum(mt), ...
      sum(q2&mt&[S.cls]==1), sum(q2&mt&[S.cls]==2), sum(q2&mt&[S.cls]==3), sum(q2&mt&[S.cls]==4));
  end
end

% Liu, Chin & Shearer (2023) stations: closest of ours (IRIS/EarthScope coordinates)
REF = {'RSSD', 44.1212, -104.0359, [85 115]; 'ECSD', 43.7337, -96.6141, [85 120]};
CMP = {'H24A', 44.7473, -104.5524, 1; 'I23A', 43.9605, -105.4629, 1; 'I31A', 44.0297, -98.5352, 2};
P('\nLiu et al. 2023 comparison (their MLD1/MLD2: RSSD ~85/~115 km, ECSD ~85/~120 km)\n');
for q = 1:size(CMP, 1)
  j = find([S.name] == CMP{q,1}); s = S(j); r = REF(CMP{q,4}, :);
  dkm = deg2km(distance(r{2}, r{3}, CMP{q,2}, CMP{q,3}));
  ok = s.trz >= ZMIN & s.trz <= ZMAX & s.tra >= 0.3 * s.ap;
  P('  %s (%.0f km from %s): C%d (WINTERC-G C%d), %s; LAB %.0f km; k %.2f; pick %.0f km; troughs >= 30%% of pick: %s km (amp %s)\n', ...
    CMP{q,1}, dkm, r{1}, s.cls, s.clsW, TEC{s.tec}, s.lab, s.k, s.zp, mat2str(round(s.trz(ok))), mat2str(s.tra(ok)/s.ap, 2));
end

%% figure
COL = {[0.8 0.1 0.1], [0.1 0.3 0.8], [0.1 0.6 0.3], [0 0 0]}; SHP = {'o','^','s','d'};
CN = {'C1','C2','C3','C4'}; FS.tick = 19; FS.label = 23; FS.title = 23; FS.small = 17;
cls = [S.cls];
f = figure('Visible', 'off', 'Position', [0 0 1500 1100], 'Color', 'w');

%% (a) record section of the two-MLD stations, by class, then by the shallower MLD depth
ax = axes('Position', [0.065 0.09 0.40 0.74]); hold(ax, 'on');
ord = []; edges = 0;
for c = 1:4
  q = find(two & cls == c); [~, o] = sort(z1(q)); ord = [ord q(o)]; edges(end+1) = numel(ord); %#ok<AGROW>
end
for ii = 1:numel(ord)
  s = S(ord(ii)); x = max(min(s.x / s.ap, 1.5), -1.5); z = s.z; y = 0.6*x + ii; base = ii*ones(size(z));   % scaled to the pick
  wfill(ax, z, y, base, x > 0, [0 0 1], 0.06); wfill(ax, z, y, base, x < 0, [1 0 0], 0.06);   % 0.06 = 10% of the pick (scale 0.6)
  plot(ax, s.zp, ii, 'v', 'MarkerSize', 7, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'w');
  plot(ax, zs(ord(ii)), ii, 'o', 'MarkerSize', 7, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 1.2);
end
for c = 1:4
  if c > 1, plot(ax, [60 300], edges(c)+0.5*[1 1], '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.5); end
  text(ax, 293, mean(edges(c:c+1)) + 0.5, sprintf('%s (%d)', CN{c}, edges(c+1)-edges(c)), 'Color', COL{c}, 'FontSize', FS.small, ...
    'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'BackgroundColor', 'w', 'Margin', 1);
end
xlim(ax, [60 300]); ylim(ax, [0 numel(ord)+1]); xticks(ax, [60 100:50:300]);
xlabel(ax, 'Depth (km)', 'FontSize', FS.label, 'FontWeight', 'bold'); ylabel(ax, 'Station', 'FontSize', FS.label, 'FontWeight', 'bold');
set(ax, 'LineWidth', 2, 'FontSize', FS.tick, 'YAxisLocation', 'right', 'YTick', [], 'Box', 'on'); camroll(ax, 270);
text(ax, 60, numel(ord)+1, '(a)', 'FontSize', FS.title, 'FontWeight', 'bold', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right');

%% (b) share of stations: any second negative (outline) and two MLDs (filled), with the range over thresholds
bx = axes('Position', [0.56 0.55 0.42 0.28]); hold(bx, 'on');
grp = {cls == 1, cls == 2, cls == 3, cls == 4, [S.tec] == 1, [S.tec] == 2, [S.tec] == 3, [S.tec] == 4};
gx = [1 2 3 4 5.6 6.6 7.6 8.6]; gcol = [COL, repmat({[0.45 0.45 0.45]}, 1, 4)];
lo = inf(1, 8); hi = -inf(1, 8);
for r = [0.3 0.5 0.7]
  for sp = [15 20 30]
    [q, qz] = rescan(S, r, sp, ZMIN, ZMAX); q2 = q & qz < [S.lab] & [S.zp] < [S.lab];
    for g = 1:8, m = mt & grp{g}; v = 100*sum(q2 & m)/sum(m); lo(g) = min(lo(g), v); hi(g) = max(hi(g), v); end
  end
end
for g = 1:8
  m = mt & grp{g}; pa = 100*sum(sec & m)/sum(m); p2 = 100*sum(two & m)/sum(m);
  bar(bx, gx(g), pa, 0.7, 'FaceColor', 'none', 'EdgeColor', gcol{g}, 'LineWidth', 1.8, 'LineStyle', '--');
  bar(bx, gx(g), p2, 0.7, 'FaceColor', gcol{g}, 'EdgeColor', 'none', 'FaceAlpha', 0.85);
  plot(bx, gx(g)*[1 1], [lo(g) hi(g)], 'k-', 'LineWidth', 2);
end
set(bx, 'XTick', gx, 'XTickLabel', [CN, TEC], 'FontSize', FS.tick, 'LineWidth', 1.5, 'Box', 'on', 'XLim', [0.4 9.2], 'YLim', [0 88], 'YTick', 0:20:80);
ylabel(bx, 'Stations (%)', 'FontSize', FS.label, 'FontWeight', 'bold'); grid(bx, 'on'); bx.XGrid = 'off';
xtl = bx.XTickLabel; for g = 1:4, xtl{g} = sprintf('\\color[rgb]{%g,%g,%g}%s', COL{g}, CN{g}); end; bx.XTickLabel = xtl;
text(bx, 0.45, 86, '(b)', 'FontSize', FS.title, 'FontWeight', 'bold', 'VerticalAlignment', 'top');
lg = axes('Position', [0.62 0.725 0.36 0.10], 'Visible', 'off'); hold(lg, 'on'); xlim(lg, [0 1]); ylim(lg, [-1 2]);
rectangle(lg, 'Position', [0.02 1.15 0.07 0.6], 'EdgeColor', [0.3 0.3 0.3], 'LineStyle', '--', 'LineWidth', 1.5);
text(lg, 0.12, 1.45, 'second negative arrival', 'FontSize', FS.small);
rectangle(lg, 'Position', [0.02 0.2 0.07 0.6], 'FaceColor', [0.3 0.3 0.3], 'EdgeColor', 'none');
text(lg, 0.12, 0.5, 'two MLDs (both above thermal LAB)', 'FontSize', FS.small);
plot(lg, [0.055 0.055], [-0.75 -0.15], 'k-', 'LineWidth', 2); text(lg, 0.12, -0.45, 'two MLDs: range over threshold choices', 'FontSize', FS.small);

%% (c) shallower vs deeper MLD at the two-MLD stations; Liu et al. (2023) RSSD and ECSD
cx = axes('Position', [0.56 0.09 0.19 0.37]); hold(cx, 'on');
hc = gobjects(1, 4);
for c = 1:4
  m = two & cls == c; hc(c) = scatter(cx, z1(m), z2(m), 70, COL{c}, SHP{c}, 'filled', 'MarkerFaceAlpha', 0.75);
end
plot(cx, 85, 115, 'p', 'MarkerSize', 22, 'MarkerFaceColor', [1 0.8 0], 'MarkerEdgeColor', 'k', 'LineWidth', 1.2);
plot(cx, 85, 120, 'p', 'MarkerSize', 22, 'MarkerFaceColor', [1 0.5 0], 'MarkerEdgeColor', 'k', 'LineWidth', 1.2);
text(cx, 92, 108, 'RSSD, ECSD', 'FontSize', FS.small, 'FontWeight', 'bold');
legend(cx, hc, CN, 'Location', 'southeast', 'FontSize', FS.small, 'Box', 'on');
set(cx, 'XLim', [60 160], 'YLim', [90 260], 'YDir', 'reverse', 'FontSize', FS.tick, 'LineWidth', 1.5, 'Box', 'on'); grid(cx, 'on');
xlabel(cx, 'Shallower MLD (km)', 'FontSize', FS.label, 'FontWeight', 'bold'); ylabel(cx, 'Deeper MLD (km)', 'FontSize', FS.label, 'FontWeight', 'bold');
text(cx, 60, 90, '(c)', 'FontSize', FS.title, 'FontWeight', 'bold', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right');

%% (d) our stations closest to RSSD and ECSD, against the MLD depths of Liu et al. (2023)
dx = axes('Position', [0.80 0.09 0.18 0.37]); hold(dx, 'on');
CMP = {'H24A', 'RSSD', 81, [85 115]; 'I23A', 'RSSD', 115, [85 115]; 'I31A', 'ECSD', 157, [85 120]};
for q = 1:3
  j = find([S.name] == CMP{q,1}); s = S(j); x = max(min(s.x / s.ap, 1.5), -1.5); z = s.z; y = 0.3*x + q; base = q*ones(size(z));
  for dd = CMP{q,4}, plot(dx, [dd dd], q + [-0.48 0.48], '-', 'Color', [1 0.65 0 0.6], 'LineWidth', 9); end
  wfill(dx, z, y, base, x > 0, [0 0 1], 0.03); wfill(dx, z, y, base, x < 0, [1 0 0], 0.03);   % 10% of the pick (scale 0.3)
  text(dx, 56, q, sprintf('%s', CMP{q,1}), 'FontSize', FS.small, 'FontWeight', 'bold', 'Color', COL{s.cls}, 'HorizontalAlignment', 'center', 'Rotation', 0);
end
xlim(dx, [60 200]); ylim(dx, [0.4 3.6]); xticks(dx, 60:20:200);
xlabel(dx, 'Depth (km)', 'FontSize', FS.label, 'FontWeight', 'bold');
set(dx, 'LineWidth', 2, 'FontSize', FS.tick, 'YTick', [], 'YAxisLocation', 'right', 'Box', 'on'); camroll(dx, 270);
text(dx, 60, 3.6, '(d)', 'FontSize', FS.title, 'FontWeight', 'bold', 'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right');

%% symbol key (top strip)
kx = axes('Position', [0.03 0.85 0.95 0.10], 'Visible', 'off'); hold(kx, 'on'); xlim(kx, [0 1]); ylim(kx, [0 2]);
plot(kx, 0.012, 1.5, 'v', 'MarkerSize', 12, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'w');
text(kx, 0.025, 1.5, 'negative arrival used in this study''s classification (the depth in the manuscript)', 'FontSize', FS.small);
plot(kx, 0.55, 1.5, 'o', 'MarkerSize', 11, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 1.4);
text(kx, 0.563, 1.5, 'second negative arrival (at least half as strong, at least 20 km away)', 'FontSize', FS.small);
fill(kx, [0.004 0.02 0.02 0.004], [0.3 0.3 0.7 0.7], [1 0 0], 'EdgeColor', 'none'); text(kx, 0.025, 0.5, 'velocity decrease with depth', 'FontSize', FS.small);
fill(kx, [0.23 0.246 0.246 0.23], [0.3 0.3 0.7 0.7], [0 0 1], 'EdgeColor', 'none'); text(kx, 0.251, 0.5, 'velocity increase', 'FontSize', FS.small);
plot(kx, [0.40 0.43], [0.5 0.5], '-', 'Color', [1 0.65 0 0.6], 'LineWidth', 9); text(kx, 0.437, 0.5, 'MLD depths of Liu et al. (2023)', 'FontSize', FS.small);
plot(kx, 0.68, 0.5, 'p', 'MarkerSize', 18, 'MarkerFaceColor', [1 0.65 0], 'MarkerEdgeColor', 'k');
text(kx, 0.693, 0.5, 'RSSD and ECSD, Liu et al. (2023)', 'FontSize', FS.small);

out_dir = '../../Figures/SI_Discontinuities'; if ~isfolder(out_dir), mkdir(out_dir); end
exportgraphics(f, fullfile(out_dir, 'SupFig18_TwoMLDs.png'), 'Resolution', 150);
disp('wrote ../../Figures/SI_Discontinuities/SupFig18_TwoMLDs.png');
fprintf('ranges over thresholds (two-MLD %%): %s\n', mat2str([lo; hi], 2));
end

function wfill(ax, z, y, base, m, col, thr)
% filled wiggle: each lobe on one side of zero (m marks that side) as its own polygon, drawn into ax without touching hold
d = diff([0, m(:)', 0]); i0 = find(d == 1); i1 = find(d == -1) - 1;       % one polygon per lobe (no baseline slivers)
for r = 1:numel(i0)
  k = i0(r):i1(r); if numel(k) < 2 || max(abs(y(k) - base(k))) < thr, continue; end   % display only: lobes smaller than thr are not shaded
  fill(ax, [z(k), fliplr(z(k))], [y(k), fliplr(base(k))], col, 'EdgeColor', 'none');
end
end

function [sec, zs, as] = scan(S, ratio, sep, zmin, zmax)
% strongest qualifying secondary trough per station
n = numel(S); sec = false(1, n); zs = nan(1, n); as = nan(1, n);
for i = 1:n
  s = S(i); if ~s.matched, continue; end
  ok = s.trz >= zmin & s.trz <= zmax & abs(s.trz - s.zp) >= sep & s.tra >= ratio * s.ap & s.pnb < 2;
  if any(ok)
    [a, j] = max(s.tra .* ok); sec(i) = true; zs(i) = s.trz(j); as(i) = a / s.ap;
  end
end
end

function [sec, zs] = rescan(S, ratio, sep, zmin, zmax)
n = numel(S); sec = false(1, n); zs = nan(1, n);
for i = 1:n
  s = S(i); if ~s.matched, continue; end
  ok = s.trz >= zmin & s.trz <= zmax & abs(s.trz - s.zp) >= sep & s.tra >= ratio * s.ap & s.pnb < 2;
  if any(ok), [~, j] = max(s.tra .* ok); sec(i) = true; zs(i) = s.trz(j); end
end
end
