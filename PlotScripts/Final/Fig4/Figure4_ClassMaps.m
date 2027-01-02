function Figure4_ClassMaps()
% Figure 4: the four classes on identical global maps over the same tectonic regionalization.
% Each panel maps one class (C1-C4, CAM22 GMM k = 4 labels) over the SL2013sv regionalization merged to
% SC/CM/YC/AM&R, with cratons and plate boundaries drawn on top, and beside it the tectonic composition of that
% class against the composition of the whole network. Purpose: C1-C3 each concentrate in particular settings
% while C4 does not.
%
% Inputs
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv           station metadata
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv  GMM k = 4 labels
%   ../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d   Schaeffer & Lebedev (2015)
%   ../../Data/maskocean.mat
%   ../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp        Natural Earth
%   ../../Data/global_tectonics/plates&provinces/shp/plate_boundaries.shp         Global Tectonics
%   ../../Data/GeologicalData/BedleCratons/*.kml, ../../Data/GeologicalData/PearsonCratons/*.kml
%   ../../Data/m_map
% Output
%   ../../Figures/Fig4/Fig4_ClassMaps.png
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "Figure4_ClassMaps"   (about 1 min)
addpath('../../Data/m_map'); close all;
%% data (as Fig. 4)
S1 = shaperead('../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp');
res_dir = '../../Data/MachineLearningData/rf_global_clustering/results'; meta_dir = '../../Data/MachineLearningData/rf_global_clustering/data';
M = readtable(fullfile(meta_dir, 'Data_Global_R1Meta.csv')); ML = readtable(fullfile(res_dir, 'clustered_data_Neg_CAM22.csv'));
assert(all(string(M.StationName) == string(ML.StationName)), 'meta/ML station order differs');
D = M; D.GMM_k4 = ML.GMM_k4; D.TectonicType = ML.TectonicType;
D.TectonicType(D.TectonicType == 5) = 2; D.TectonicType(D.TectonicType == 6) = 3;       % merges as Fig. 4
TecRegn = load("../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d");
FT = scatteredInterpolant(TecRegn(:,1), TecRegn(:,2), TecRegn(:,3), 'nearest', 'none');
% Standard 0.1-degree global grid, aligned with maskocean. Bit-identical to the xq/yq grid stored in
% votemap_100_km.mat (checked 2027-01-01), so that 397 MB file is not needed.
[xq, yq] = meshgrid(-180:0.1:180, -90:0.1:90);
TR = FT(xq, yq); TR(load('../../Data/maskocean.mat').maskocean) = NaN; TR(TR == 5) = 2; TR(TR == 6) = 3;
%% settings (Fig. 4)
PAPER_TO_ML = [2, 3, 0, 1];
PAPER_COLORS = {[0.8, 0.1, 0.1], [0.1, 0.3, 0.8], [0.1, 0.6, 0.3], [0.0, 0.0, 0.0]};
PAPER_SHAPES = {'o', '^', 's', 'd'};
C_NAMES = {'C1 (Melt)', 'C2 (Rheological)', 'C3 (Metasomatic)', 'C4 (Deep)'};
TEC = {'SC','CM','YC','AM&R'}; cmapTec = [0 0 0; 0.502 0.502 0.502; 1 0.85 0.3; 1 0.55 0.05];
SHOW_STATS = false;   % significance tests are printed, not drawn on the figure
% Printed at \linewidth (6.3 in) from a 26.4-in canvas: printed pt = FS x 0.24. Sizes below print at ~6-7.5 pt,
% matching Fig. 3 (tick labels ~6.8 pt); the earlier 16-22 pt printed at 3.8-5.3 pt (2026-12-28).
FS.title = 31; FS.tick = 26; FS.label = 27; FS.pct = 25; FS.stat = 22; FS.key = 26; psz = 90;
%% statistics: class composition vs network composition
net = histcounts(D.TectonicType, 0.5:1:4.5); pnet = net / sum(net);
P = @(varargin) fprintf(varargin{:});
P('CAM22 GMM k=4, %d stations. Network tectonic mix (SC/CM/YC/AM&R): %s (%s%%)\n', sum(net), strjoin(compose('%d', net), '/'), strjoin(compose('%.0f', 100*pnet), '/'));
cnt = zeros(4,4); pv = zeros(1,4); tvd = zeros(1,4);
for c = 1:4
    o = histcounts(D.TectonicType(D.GMM_k4 == PAPER_TO_ML(c)), 0.5:1:4.5); cnt(c,:) = o; n = sum(o); e = pnet * n;
    chi = sum((o - e).^2 ./ e); pv(c) = gammainc(chi/2, 3/2, 'upper');               % chi-square, 3 d.o.f.
    tvd(c) = 0.5 * sum(abs(o/n - pnet));
    P('%s: n %d; %s (%s%%); chi2 %.1f, p %.2g; total-variation distance from network %.2f\n', C_NAMES{c}, n, ...
      strjoin(compose('%d', o), '/'), strjoin(compose('%.0f', 100*o/n), '/'), chi, pv(c), tvd(c));
end
%% figure: 2 x 2 (map + composition bars)
% layout (Tolu 2026-12-28): maps take most of the width, little white space
% compact (Tolu 2026-12-28): maps are width-limited (aspect ~2.16), so the rows are fitted to the map height and the
% bar block is tightened to give the maps more width; this closes the white band between the rows
f = figure('Position', [50 50 1900 860], 'Color', 'w', 'Visible', 'off');
xm = [0.0 0.5]; ym = [0.575 0.145]; wm = 0.350; hm = 0.36; wb = 0.064; gapb = 0.075;   % gapb leaves room for the larger setting labels
lbl = 'abcd';
for c = 1:4
    col = mod(c-1, 2) + 1; row = ceil(c/2);
    ax = axes('Position', [xm(col) ym(row) wm hm]); hold(ax, 'on');
    m_proj('robinson', 'long', [-180 180], 'lat', [-60 85]);
    m_pcolor(xq, yq, TR); shading flat;
    for ic = 1:length(S1), m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 0.6); end
    plot_plate_boundaries(); plot_bedle_cratons(0.6); plot_pearson_cratons(0.8);
    d = D(D.GMM_k4 == PAPER_TO_ML(c), :);
    m_scatter(d.Longitude, d.Latitude, psz, PAPER_SHAPES{c}, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', PAPER_COLORS{c}, 'LineWidth', 1.9);
    colormap(ax, cmapTec); caxis(ax, [1 5]);
    m_grid('linestyle', 'none', 'ytick', [], 'xtick', [], 'box', 'on', 'backcolor', 'w');
    title(ax, sprintf('(%s) %s, n = %d', lbl(c), C_NAMES{c}, height(d)), 'FontSize', FS.title, 'FontWeight', 'bold', 'Color', PAPER_COLORS{c});
    % composition bars: class (coloured) vs network (outline)
    bx = axes('Position', [xm(col)+wm+gapb ym(row)+0.085 wb hm-0.10]); hold(bx, 'on');
    pc = 100 * cnt(c,:) / sum(cnt(c,:));
    barh(bx, 1:4, pc, 0.62, 'FaceColor', PAPER_COLORS{c}, 'EdgeColor', 'none', 'FaceAlpha', 0.85);
    barh(bx, 1:4, 100*pnet, 0.62, 'FaceColor', 'none', 'EdgeColor', [0.35 0.35 0.35], 'LineWidth', 1.6, 'LineStyle', '--');
    for t = 1:4, text(bx, max(pc(t), 100*pnet(t)) + 2, t, sprintf('%.0f%%', pc(t)), 'FontSize', FS.pct, 'VerticalAlignment', 'middle'); end
    % setting labels carry a dot in the regionalization colour (Tolu 2026-12-28)
    TECc = arrayfun(@(k) sprintf('{\\color[rgb]{%.2f,%.2f,%.2f}\\fontsize{%d}\\bullet} %s', cmapTec(k,:), round(FS.tick*1.9), TEC{k}), 1:4, 'UniformOutput', false);
    set(bx, 'TickLabelInterpreter', 'tex');
    set(bx, 'YDir', 'reverse', 'YTick', 1:4, 'YTickLabel', TECc, 'FontSize', FS.tick, 'LineWidth', 1.2, 'Box', 'on', 'XLim', [0 128], 'XTick', [0 50 100], 'XTickLabelRotation', 0, 'YLim', [0.4 4.6]);
    xlabel(bx, 'Stations (%)', 'FontSize', FS.label);
    if pv(c) < 1e-3, ex = floor(log10(pv(c))); ps = sprintf('p < 10^{%d}', ex + 1); else, ps = sprintf('p = %.2f', pv(c)); end
    if SHOW_STATS, title(bx, {sprintf('vs all stations: %s', ps), sprintf('distance %.2f', tvd(c))}, 'FontSize', FS.stat, 'FontWeight', 'normal', 'Interpreter', 'tex'); end
end
% bar key: next to the lower-right bar chart (Tolu 2026-12-28)
lg = axes('Position', [0.80 0.008 0.195 0.115]); axis(lg, 'off'); hold(lg, 'on'); xlim(lg, [0 1]); ylim(lg, [0 1]);
patch(lg, [0.02 0.14 0.14 0.02], [0.60 0.60 0.90 0.90], [0.5 0.5 0.5], 'EdgeColor', 'none');
text(lg, 0.18, 0.75, 'class', 'FontSize', FS.label, 'VerticalAlignment', 'middle');
patch(lg, [0.02 0.14 0.14 0.02], [0.10 0.10 0.40 0.40], 'w', 'EdgeColor', [0.35 0.35 0.35], 'LineWidth', 1.6, 'LineStyle', '--');
text(lg, 0.18, 0.25, 'all 676 stations', 'FontSize', FS.label, 'VerticalAlignment', 'middle');
% regionalization key: directly under the maps, bold swatches and spelled-out labels (Tolu 2026-12-28)
rk = axes('Position', [0.003 0.004 0.79 0.13]); axis(rk, 'off'); hold(rk, 'on'); xlim(rk, [0 1]); ylim(rk, [0 1]);
text(rk, 0.0, 0.85, 'Regionalization (SL2013sv)', 'FontSize', FS.label, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
TEC_LONG = {'SC  Super-cratons', 'CM  Craton margins', 'YC  Young continents', 'AM&R  Active margins & ridges'};
xs = [0.00 0.205 0.42 0.645];
for t = 1:4
    patch(rk, xs(t) + [0 0.035 0.035 0], [0.06 0.06 0.50 0.50], cmapTec(t,:), 'EdgeColor', 'k', 'LineWidth', 1.5);
    text(rk, xs(t) + 0.045, 0.28, TEC_LONG{t}, 'FontSize', FS.key, 'FontWeight', 'normal', 'VerticalAlignment', 'middle', 'Interpreter', 'none');
end
out_dir = '../../Figures/Fig4'; if ~isfolder(out_dir), mkdir(out_dir); end
exportgraphics(f, fullfile(out_dir, 'Fig4_ClassMaps.png'), 'Resolution', 200);
disp('wrote ../../Figures/Fig4/Fig4_ClassMaps.png');
end

function plot_plate_boundaries()
    S_plates = shaperead('../../Data/global_tectonics/plates&provinces/shp/plate_boundaries.shp');
    for i = 1:length(S_plates)
        ptype = S_plates(i).type;
        x = S_plates(i).X;
        y = S_plates(i).Y;
        if strcmp(ptype, 'subduction zone') || strcmp(ptype, 'collision zone')
            if strcmp(ptype, 'subduction zone')
                pc = [0.1 0.3 0.6]; % Muted Blue
            else
                pc = 'k';
            end
            m_line(x, y, 'color', pc, 'linewidth', 1.0);
            if strcmp(ptype, 'subduction zone')
                valid = find(~isnan(x) & ~isnan(y));
                if isempty(valid), continue; end
                mx = x(valid(1));
                my = y(valid(1));
                dist = 0;
                for k = 2:length(valid)
                    idx = valid(k);
                    prev = valid(k-1);
                    if idx ~= prev + 1
                        dist = 0;
                        mx(end+1) = x(idx);
                        my(end+1) = y(idx);
                        continue;
                    end
                    d = sqrt((x(idx) - x(prev))^2 + (y(idx) - y(prev))^2);
                    dist = dist + d;
                    if dist >= 10
                        mx(end+1) = x(idx);
                        my(end+1) = y(idx);
                        dist = 0;
                    end
                end
                m_line(mx, my, 'color', pc, 'linestyle', 'none', 'marker', '^', 'markersize', 1.8, 'markerfacecolor', pc);
            end
        else
            m_line(x, y, 'color', [0.7 0.7 0.7], 'linewidth', 0.6);
        end
    end
end

function plot_bedle_cratons(lw)
    if nargin < 1, lw = 2.0; end
    kml_dir = '../../Data/GeologicalData/BedleCratons';
    kml_files = dir(fullfile(kml_dir, '*.kml'));
    
    for i = 1:length(kml_files)
        filename = fullfile(kml_dir, kml_files(i).name);
        str = fileread(filename);
        idx1 = strfind(str, '<coordinates>');
        idx2 = strfind(str, '</coordinates>');
        
        if ~isempty(idx1) && ~isempty(idx2)
            coord_str = str(idx1(1)+13:idx2(1)-1);
            C = textscan(coord_str, '%f,%f,%f');
            lon = C{1};
            lat = C{2};
            
            if length(lon) > 1
                m_line(lon, lat, 'color', [0 0.8 0], 'linewidth', lw);
            end
        end
    end
end

function plot_pearson_cratons(lw)
    if nargin < 1, lw = 2.0; end
    kml_dir = '../../Data/GeologicalData/PearsonCratons';
    kml_files = dir(fullfile(kml_dir, '*.kml'));
    
    for i = 1:length(kml_files)
        filename = fullfile(kml_dir, kml_files(i).name);
        str = fileread(filename);
        idx1 = strfind(str, '<coordinates>');
        idx2 = strfind(str, '</coordinates>');
        
        if ~isempty(idx1) && ~isempty(idx2)
            coord_str = str(idx1(1)+13:idx2(1)-1);
            C = textscan(coord_str, '%f,%f,%f');
            lon = C{1};
            lat = C{2};
            
            if length(lon) > 1
                m_line(lon, lat, 'color', [0 0.8 0], 'linewidth', lw);
            end
        end
    end
end
