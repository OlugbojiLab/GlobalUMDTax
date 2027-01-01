function LiuShearerComparison()
% Supplementary Figure 17: comparison with the topside S reflectors of Liu & Shearer (2021).
% (a) Our 396 stations in their two regions (brown line, boundary between WUS and CEUS), by class.
% (b) Our depth against the depth of their nearest-in-depth reflector at the nearest grid node within 1 degree.
% Red dashed line, 1:1; dotted lines, +-20 km. Grey, depths below 150 km, outside their depth range: theirs
% (right) and ours (bottom; no counterpart). Bars, the depth spanned by one period of each signal: theirs
% (horizontal, 22 km) and ours (vertical, 7 km).
% (c) Depth differences for our C1 in the WUS against their LAB (red), our C2 in the CEUS against their MLDs
% (blue), and our C3 against the nearest reflector (green); vertical lines, medians. Grey, +-11 km, half a
% period of their signal.
%
% Resolution (one period expressed in depth): this study 1.5 Hz Ps-RFs, 0.67 s at about 0.099 s/km = about 7 km;
% their topside S reflections low-pass filtered below 0.1 Hz (>= 10 s), two-way at 4.5 km/s -> >= 22 km.
%
% Inputs
%   ../../Data/LiuShearer/LiuShearerStationMatches.csv   our stations matched to their reflectors
%                                                        (built by BuildLiuShearerStationMatches.py)
%   ../../Data/LiuShearer/WesternUS.xy, CentralEasternUS.xy   their region outlines
%   ../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp
%   ../../Data/m_map
% Output
%   ../../Figures/SI_Discontinuities/SupFig17_LiuShearerComparison.png
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "LiuShearerComparison"   (about 20 s)
% Prints the median depth difference and the share of stations within one period of their signal.
close all;
addpath('../../Data/m_map');
M = readtable('../../Data/LiuShearer/LiuShearerStationMatches.csv', 'TextType','string', 'VariableNamingRule','preserve');
RW = readmatrix('../../Data/LiuShearer/WesternUS.xy', 'FileType','text');
RC = readmatrix('../../Data/LiuShearer/CentralEasternUS.xy', 'FileType','text');
S1 = shaperead('../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp');
cn = ["C1","C2","C3","C4"]; colr = {[0.8 0.1 0.1], [0.1 0.3 0.8], [0.1 0.6 0.3], [0 0 0]}; shp = {'o','^','s','d'};   % as Fig. 4
liuz = nan(height(M),1); for i = 1:height(M), if ~ismissing(M.nearest(i)) && M.nearest(i) ~= "", liuz(i) = M.(M.nearest(i))(i); end, end
zOurs = 1/(1.5*(1/4.5 - 1/8.1)); zLiu = 1/(0.1*(2/4.5));      % one period in depth
fs = 21;
fig = figure('Visible','off','Position',[40 40 1500 760],'Color','w');
%% (a) map
axa = axes('Position',[0.04 0.16 0.42 0.76]); hold on;
m_proj('lambert','lon',[-126 -66],'lat',[24 50]);
for k = 1:numel(S1), m_line(S1(k).X, S1(k).Y, 'color', [0.4 0.4 0.4], 'linewidth', 0.8); end
m_line(RW(:,1), RW(:,2), 'color', [0.55 0.35 0.10], 'linewidth', 2);
hp = gobjects(4,1);
for k = 1:4
    m = M.cls == cn(k);
    hp(k) = m_scatter(M.lon(m), M.lat(m), 28, shp{k}, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', colr{k}, 'LineWidth', 1.3);
end
m_text(-122, 30.5, 'WUS', 'FontSize', fs, 'FontWeight','bold', 'Color', [0.55 0.35 0.10]);
m_text(-90, 27.5, 'CEUS', 'FontSize', fs, 'FontWeight','bold', 'Color', [0.55 0.35 0.10]);
m_grid('linestyle','none','tickdir','out','fontsize',fs-3,'xtick',-120:10:-70,'ytick',25:5:50);
legend(hp, compose('%s (%d)', cn', arrayfun(@(c) sum(M.cls == c), cn')), 'Location','southoutside', 'NumColumns', 4, 'FontSize', fs-4);
text(axa, -0.07, 1.03, '(a)', 'Units','normalized', 'FontSize', fs+2, 'FontWeight','bold');
%% (b) depth vs depth
axb = axes('Position',[0.545 0.565 0.44 0.33]); hold on; box on; set(axb,'FontSize',fs);
fill([150 270 270 150], [30 30 270 270], [0.93 0.93 0.93], 'EdgeColor','none');
fill([30 150 150 30], [150 150 270 270], [0.93 0.93 0.93], 'EdgeColor','none');
text(158, 272, 'below their depth range: no counterpart', 'FontSize', fs-5, 'HorizontalAlignment','right', 'VerticalAlignment','bottom', 'Color', [0.3 0.3 0.3]);
plot([30 270], [30 270], 'r--', 'LineWidth', 1.5); plot([30 270], [50 290], 'k:', 'LineWidth', 1); plot([30 270], [10 250], 'k:', 'LineWidth', 1);
for k = 1:4
    m = M.cls == cn(k) & ~isnan(liuz);
    scatter(liuz(m), M.z(m), 30, shp{k}, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', colr{k}, 'LineWidth', 1.1);
end
x0 = 146; y0 = 37; plot(x0 + [-1 1]*zLiu/2, [y0 y0], 'k-', 'LineWidth', 3); plot([x0 x0], y0 + [-1 1]*zOurs/2, 'k-', 'LineWidth', 3);
text(x0 - 13, y0, {sprintf('one period: Liu & Shearer %.0f km (-)', zLiu), sprintf('this study %.0f km (|)', zOurs)}, 'HorizontalAlignment','right', 'VerticalAlignment','middle', 'FontSize', fs-6);
xlim([40 160]); ylim([20 280]); set(axb, 'YDir','reverse', 'XAxisLocation','top');
xlabel('Liu & Shearer reflector depth (km)'); ylabel('This study (km)');
text(axb, -0.13, 1.22, '(b)', 'Units','normalized', 'FontSize', fs+2, 'FontWeight','bold');
%% (c) depth differences, like-for-like matches
axc = axes('Position',[0.545 0.105 0.44 0.33]); hold on; box on; set(axc,'FontSize',fs);
e = -60:5:70; dz = M.z - liuz;
m1 = M.cls == "C1" & M.region == "WUS" & ~isnan(dz); m2 = M.cls == "C2" & M.region == "CEUS" & ~isnan(dz); m3 = M.cls == "C3" & ~isnan(dz);
hb = fill([-zLiu/2 zLiu/2 zLiu/2 -zLiu/2], [0 0 40 40], [0.85 0.85 0.85], 'EdgeColor','none');
h1 = histogram(dz(m1), e, 'FaceColor', colr{1}, 'FaceAlpha', 0.55, 'EdgeColor', 'k');
h2 = histogram(dz(m2), e, 'FaceColor', colr{2}, 'FaceAlpha', 0.45, 'EdgeColor', 'k');
h3 = histogram(dz(m3), e, 'DisplayStyle', 'stairs', 'EdgeColor', colr{3}, 'LineWidth', 2.2);
yl = 1.6*max([h1.Values h2.Values]); ylim([0 yl]); xlim([-60 70]);
xline(0, 'k-', 'LineWidth', 1); xline(median(dz(m1)), '-', 'Color', colr{1}, 'LineWidth', 2.5); xline(median(dz(m2)), '-', 'Color', colr{2}, 'LineWidth', 2.5); xline(median(dz(m3)), '--', 'Color', colr{3}, 'LineWidth', 2.2);
legend([h1 h2 h3 hb], {sprintf('C1, WUS vs LAB (%d; median %+.0f km)', sum(m1), median(dz(m1))), ...
    sprintf('C2, CEUS vs MLD (%d; median %+.0f km)', sum(m2), median(dz(m2))), sprintf('C3 vs nearest reflector (%d; median %+.0f km)', sum(m3), median(dz(m3))), sprintf('\\pm%.0f km, half their period', zLiu/2)}, 'Location','northeast', 'FontSize', fs-6);
xlabel('This study - Liu & Shearer (km)'); ylabel('Stations');
text(axc, -0.13, 1.08, '(c)', 'Units','normalized', 'FontSize', fs+2, 'FontWeight','bold');
out_dir = '../../Figures/SI_Discontinuities'; if ~isfolder(out_dir), mkdir(out_dir); end
exportgraphics(fig, fullfile(out_dir, 'SupFig17_LiuShearerComparison.png'), 'Resolution', 250);
disp('wrote ../../Figures/SI_Discontinuities/SupFig17_LiuShearerComparison.png');
fprintf('one period in depth: ours %.1f km, Liu %.1f km\n', zOurs, zLiu);
fprintf('C1-WUS n %d median dz %+.1f |dz| %.1f; within 11 km %d; C2-CEUS n %d median dz %+.1f |dz| %.1f; within 11 km %d\n', ...
    sum(m1), median(dz(m1)), median(abs(dz(m1))), sum(abs(dz(m1)) <= zLiu/2), sum(m2), median(dz(m2)), median(abs(dz(m2))), sum(abs(dz(m2)) <= zLiu/2));
fprintf('C3 all n %d median dz %+.1f |dz| %.1f within 22 km %d\n', sum(m3), median(dz(m3)), median(abs(dz(m3))), sum(abs(dz(m3)) <= zLiu));
fprintf('C1-WUS within 22 km %d; C2-CEUS within 22 km %d\n', sum(abs(dz(m1)) <= zLiu), sum(abs(dz(m2)) <= zLiu));
end
