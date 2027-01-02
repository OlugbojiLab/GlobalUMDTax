% ThermalModelComparison.m
%
% Supplementary Fig. 2: temperature at 100 km depth from the two thermal models, CAM-22 (top row)
% and WINTERC-G (bottom row).  Each row has three regional maps (Americas, Europe-Africa,
% Asia-Australia) in a Miller projection, with the 676 stations coloured by class and shaped by
% discontinuity type (circle LVD, square LVL, triangle HVL), a bar inset with the share of the
% stations in each class (C1-C4) and a global Robinson inset at the lower left.  One colour bar
% between the two rows is shared by all six maps.
%
% Inputs
%   ../../Data/ThermalModels/TemperatureAt100km.mat   temperature at 100 km, 1-degree grid (README there)
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_{CAM22,WINT}.csv
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv   station positions
%   ../../Data/maskocean.mat                                                          land/ocean mask
%   ../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp            Natural Earth
%   ../../Data/m_map
% Output
%   ../../Figures/SI_Thermal/SupFig02_ThermalModelComparison.pdf (+ .png)
%
% Adapted from Jean-Joel Legre's Final_GlobalRF_Figure2_Continent_{CAM22,WINTERCG}.m (regional maps,
% class bar inset and global inset).  The page size, panel positions, font sizes and the colour
% bands follow the figure as published; the positions are given as fractions of the page.
% Run from this folder:  matlab -nodisplay -nosplash -batch "ThermalModelComparison"   (about 2 min)

clear; close all;
set(groot, 'defaultAxesFontName', 'Arial', 'defaultTextFontName', 'Arial');
addpath(fullfile('..', '..', 'Data', 'm_map'));

dataDir = fullfile('..', '..', 'Data');
outDir  = fullfile('..', '..', 'Figures', 'SI_Thermal');
if ~exist(outDir, 'dir'), mkdir(outDir); end

%% temperature field
G = load(fullfile(dataDir, 'ThermalModels', 'TemperatureAt100km.mat'));
Mo = load(fullfile(dataDir, 'maskocean.mat')).maskocean;
[~, iy] = min(abs((-90:0.1:90)' - G.lat(:)'), [], 1);
[~, ix] = min(abs((-180:0.1:180)' - G.lon(:)'), [], 1);
ocean = Mo(iy, ix);          % ocean cells on the 1-degree grid
[LON, LAT] = meshgrid(G.lon, G.lat);

% Colour bands: 100 C steps from 400 to 1500 C, eleven colours.  The colours are sampled from the
% published colour bar (sRGB/255), in band order from 400-500 C (white) to 1400-1500 C (ochre).
edges = 400:100:1500;
bandColor = [1.000 1.000 1.000; 0.910 0.910 0.906; 0.800 0.796 0.792; 0.635 0.635 0.631;
             0.478 0.482 0.482; 0.278 0.275 0.282; 0.580 0.326 0.361; 0.718 0.404 0.447;
             0.063 0.055 0.047; 0.965 0.969 0.871; 0.784 0.702 0.278];

%% stations
resDir  = fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'results');
metaDir = fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'data');
M = readtable(fullfile(metaDir, 'Data_Global_R1Meta.csv'), 'TextType', 'string');
labelOfClass = [2, 3, 0, 1];
classColor = [0.361 0.318 0.541; 0.659 0.310 0.631; 0.408 0.655 0.435; 0.827 0.506 0.098];
typeMarker = containers.Map({'LVD', 'LVL', 'HVL'}, {'o', 's', '^'});
for m = ["CAM22", "WINT"]
    ML = readtable(fullfile(resDir, "clustered_data_Neg_" + m + ".csv"), 'TextType', 'string');
    assert(all(string(M.StationName) == string(ML.StationName)), 'station order differs');
    cls = nan(height(ML), 1);
    for c = 1:4, cls(ML.GMM_k4 == labelOfClass(c)) = c; end
    S.(m).lon = M.Longitude; S.(m).lat = M.Latitude;
    S.(m).cls = cls; S.(m).type = string(ML.Category);
end

%% layout, as fractions of the page
pageW = 25.7376; pageH = 24.0378;                    % inches (1853.11 x 1730.72 pt)
fig = figure('Units', 'inches', 'Position', [1 1 pageW pageH], 'Color', 'w', ...
             'PaperUnits', 'inches', 'PaperSize', [pageW pageH], ...
             'PaperPosition', [0 0 pageW pageH]);
mapX = [0.0427 0.4184 0.7148];                        % left edge of the three regional maps
mapW = [0.3238 0.2199 0.2749];                        % their widths
rowY = [0.5772 0.5763; 0.0200 0.0191];                % bottom edge: [Americas; side panels] per row
lonLat = {[-135 -20 -60 55], [-20 60 -38 75], [60 179 -50 80]};   % Miller limits, as published
rows     = ["CAM22", "WINT"];
rowTitle = ["CAM-22", "WINTERC-G"];
titleXY  = [0.0455 0.9765; 0.0457 0.4270];
barPos   = [0.0645 0.7045 0.0969 0.1178; 0.0645 0.1473 0.0969 0.1178];
robPos   = [0.0016 0.5618 0.2119 0.0000; 0.0016 0.0060 0.2119 0.0000];
field  = struct('CAM22', G.T_CAM22, 'WINT', G.T_WINTERC);
S1 = shaperead(fullfile(dataDir, 'ContinentCoastlines', 'ne_110m_coastline', 'ne_110m_coastline.shp'));

% invisible axes over the whole page, for text placed at page fractions
overlay = axes('Position', [0 0 1 1], 'XLim', [0 1], 'YLim', [0 1], 'Visible', 'off');
hold(overlay, 'on');

for r = 1:2
    m = rows(r);
    T = field.(m);
    T(T < edges(1)) = edges(1);                       % model fill values below the first band
    T(T > edges(end)) = edges(end) - 0.01;
    Tmap = T; Tmap(ocean) = NaN;                      % regional maps: land only

    % --- three regional maps ---
    for k = 1:3
        ax = axes('Position', [mapX(k) rowY(r, min(k, 2)) mapW(k) 0.39]);
        m_proj('miller', 'long', lonLat{k}(1:2), 'lat', lonLat{k}(3:4));
        hold(ax, 'on');
        m_pcolor(LON, LAT, Tmap); shading flat;
        colormap(ax, bandColor); caxis(ax, [edges(1) edges(end)]);
        for ic = 1:numel(S1), m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 3); end
        d = S.(m);
        for c = 3:-1:1     % the published regional maps show C1-C3; C4 is in the global inset
            for ty = ["LVD", "LVL", "HVL"]
                w = d.cls == c & d.type == ty;
                if any(w)
                    % clip off: stations outside the window are drawn beyond the axes and cut by
                    % the frame, as in the published figure (m_ll2xy would otherwise pin them to the
                    % edge and stack them on the frame line)
                    [sx, sy] = m_ll2xy(d.lon(w), d.lat(w), 'clip', 'off');
                    scatter(sx, sy, 42, typeMarker(ty), 'MarkerFaceColor', classColor(c, :), ...
                            'MarkerEdgeColor', 'k', 'LineWidth', 1.2);
                end
            end
        end
        m_grid('linestyle', 'none', 'xtick', [], 'ytick', [], 'box', 'on', 'linewidth', 2);
        % set the panel box so that the map fills it exactly (equal aspect inside the projection)
        xl = xlim; yl = ylim;
        h = mapW(k) * pageW / pageH / (diff(xl) / diff(yl));
        set(ax, 'Position', [mapX(k) rowY(r, min(k, 2)) mapW(k) h]);
    end

    % --- row title, above the Americas panel ---
    text(titleXY(r, 1), titleXY(r, 2), rowTitle(r), 'Parent', overlay, 'FontWeight', 'bold', ...
         'FontSize', 43, 'Color', [0.25 0.25 0.25], 'VerticalAlignment', 'baseline');

    % --- class-share bar inset ---
    bx = axes('Position', barPos(r, :)); hold(bx, 'on');
    pc = 100 * histcounts(S.(m).cls, 0.5:1:4.5) / numel(S.(m).cls);
    b = bar(bx, 1:4, pc, 0.68, 'FaceColor', 'flat', 'EdgeColor', 'k', 'LineWidth', 2);
    for c = 1:4, b.CData(c, :) = classColor(c, :); end
    set(bx, 'XTick', 1:4, 'XTickLabel', {'C1', 'C2', 'C3', 'C4'}, 'XTickLabelRotation', 45, ...
            'FontSize', 26, 'XLim', [0.2 4.8], 'YLim', [0 31.5], 'YTick', 0:10:30, ...
            'LineWidth', 2, 'Box', 'on', 'TickLength', [0.015 0.015]);
    ylabel(bx, 'Percentage(%)', 'FontSize', 24);
    fprintf('%s class percentages: %.1f %.1f %.1f %.1f\n', rowTitle(r), pc);

    % --- global Robinson inset ---
    ix = axes('Position', robPos(r, :));
    m_proj('robinson', 'long', [-180 180], 'lat', [-90 90]);
    hold(ix, 'on');
    m_pcolor(LON, LAT, Tmap); shading flat;
    colormap(ix, bandColor); caxis(ix, [edges(1) edges(end)]);
    for ic = 1:numel(S1), m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 1); end
    w = S.(m).cls == 4;                               % the high-temperature class, as published
    [sx, sy] = m_ll2xy(S.(m).lon(w), S.(m).lat(w), 'clip', 'off');
    scatter(sx, sy, 8, 'o', 'MarkerFaceColor', classColor(4, :), ...
            'MarkerEdgeColor', 'k', 'LineWidth', 0.7);
    m_grid('linestyle', 'none', 'xtick', [], 'ytick', [], 'box', 'fancy', 'linewidth', 2);
    xl = xlim; yl = ylim;
    set(ix, 'Position', [robPos(r, 1) robPos(r, 2) robPos(r, 3) ...
                         robPos(r, 3) * pageW / pageH / (diff(xl) / diff(yl))]);
end

%% shared colour bar between the rows
cb = axes('Position', [0.3129 0.5384 0.4319 0.0166]); hold(cb, 'on');
for k = 1:numel(edges) - 1
    patch(cb, [k-1 k k k-1], [0 0 1 1], bandColor(k, :), 'EdgeColor', 'none');
end
% the published bar is boxed, with short ticks pointing inwards, so that the white 400-500 C band
% is visible against the page
patch(cb, [0 11 11 0], [0 0 1 1], [1 1 1], 'FaceColor', 'none', ...
      'EdgeColor', [0.15 0.15 0.15], 'LineWidth', 1.2);
for k = 0:2:10
    plot(cb, [k k], [0 0.25], '-', 'Color', [0.15 0.15 0.15], 'LineWidth', 1.2);
end
set(cb, 'XLim', [0 numel(edges)-1], 'YLim', [0 1], 'YTick', [], 'Box', 'off', ...
        'XTick', [], 'XColor', 'none', 'YColor', 'none');
% tick labels and the label as text objects, so that their distance below the bar matches the
% published figure (the tick labels are almost as large as the label)
for k = 0:2:10
    text(k, -0.850, sprintf('%d', edges(k + 1)), 'Parent', cb, 'HorizontalAlignment', 'center', ...
         'VerticalAlignment', 'middle', 'FontSize', 31);
end
text(5.5, -2.17, 'Temperature (°C,100 km)', 'Parent', cb, 'HorizontalAlignment', 'center', ...
     'VerticalAlignment', 'middle', 'FontWeight', 'bold', 'FontSize', 31);

print(fig, fullfile(outDir, 'SupFig02_ThermalModelComparison.pdf'), '-dpdf', '-painters');
print(fig, fullfile(outDir, 'SupFig02_ThermalModelComparison.png'), '-dpng', '-r200');
close(fig);
disp('wrote ../../Figures/SI_Thermal/SupFig02_ThermalModelComparison.pdf');
