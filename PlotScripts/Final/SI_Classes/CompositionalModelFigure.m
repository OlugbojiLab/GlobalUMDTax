function CompositionalModelFigure(model, modelTitle, outStem)
% CompositionalModelFigure  draws one of the two compositional-model supplementary figures (SI 7, SI 8).
%
% Four panels for the stations of class C3:
%   (a) world map of the C3 stations over the carbonate occurrences of the compilation, with the
%       percentage of C3 stations in each category as a bar inset and a legend;
%   (b) world map of the C3 stations that fall in the pargasite pressure window;
%   (c) pressure against temperature for each category, with the mantle solidi and the 30-40 kbar
%       pargasite window (temperature axis on top, pressure increasing downwards);
%   (d) the t-SNE map of the clustering, with C1 and C3 highlighted.
%
% Categories of a C3 station, from the physical state at its discontinuity:
%   Carb(No age), Carb(<200Ma), Carb(>200Ma)  near a carbonate occurrence (CarbonateProxim = Yes),
%       split by the age of the nearest occurrence in the compilation;
%   Pargasite   pressure between 30 and 40 kbar, the depth of the metasomatic layer in the main text.
% A station can be in more than one category.  Every C3 station is drawn first as a pale marker and
% its categories are drawn on top, so a station in two categories shows both markers.  The bar inset
% shows the share of the class in each category, and the remaining share (no compositional
% evidence) as the white bar.
%
% Inputs
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_<model>.csv
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv
%   ../../Data/MachineLearningData/rf_global_clustering/data/CarbonateProximity.csv   station flag
%   ../../Data/CarbonateDistribution/Carbonate_Distribution.csv   ages and positions (see README)
%   ../../Data/MantleSolidi/*.csv
%   ../../Data/m_map
% Output
%   ../../Figures/SI_Classes/<outStem>.pdf and .png

set(groot, 'defaultAxesFontName', 'Arial', 'defaultTextFontName', 'Arial');
addpath(fullfile('..', '..', 'Data', 'm_map'));

dataDir = fullfile('..', '..', 'Data');
outDir  = fullfile('..', '..', 'Figures', 'SI_Classes');
if ~exist(outDir, 'dir'), mkdir(outDir); end

%% data
resDir  = fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'results');
metaDir = fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'data');
M  = readtable(fullfile(metaDir, 'Data_Global_R1Meta.csv'), 'TextType', 'string');
ML = readtable(fullfile(resDir, ['clustered_data_Neg_' model '.csv']), 'TextType', 'string');
CP = readtable(fullfile(metaDir, 'CarbonateProximity.csv'), 'TextType', 'string');
assert(all(string(M.StationName) == string(ML.StationName)), 'station order differs');
[hasCP, iCP] = ismember(string(M.StationName), string(CP.StationName));
assert(all(hasCP), 'every station needs a carbonate-proximity flag');

switch model
    case 'CAM22', temp = ML.Temperature_N_CAM22;
    case 'WINT',  temp = ML.Temperature_N_WINT;
end
press = ML.Negdep_Isostat_pressure;
labelOfClass = [2, 3, 0, 1];
cls = nan(height(ML), 1);
for c = 1:4, cls(ML.GMM_k4 == labelOfClass(c)) = c; end

% carbonate compilation and the age of the nearest occurrence
C = readtable(fullfile(dataDir, 'CarbonateDistribution', 'Carbonate_Distribution.csv'), ...
              'TextType', 'string', 'VariableNamingRule', 'preserve');
cLon = C.("Long"); cLat = C.("Lat"); cAge = C.("Age");
nearAge = nan(height(M), 1);
for i = 1:height(M)
    if isnan(M.Longitude(i)) || isnan(M.Latitude(i)), continue; end
    d = 2 * 6371 * asin(min(1, sqrt(sin(deg2rad(cLat - M.Latitude(i))/2).^2 + ...
        cosd(M.Latitude(i)) .* cosd(cLat) .* sin(deg2rad(cLon - M.Longitude(i))/2).^2)));
    [~, j] = min(d);
    nearAge(i) = cAge(j);
end
isCarb = string(CP.CarbonateProxim(iCP)) == "Yes";
cat = strings(height(M), 1);                 % carbonate category, empty = not carbonate-proximate
cat(cls == 3 & isCarb & isnan(nearAge)) = "No age";
cat(cls == 3 & isCarb & nearAge < 200)  = "<200Ma";
cat(cls == 3 & isCarb & nearAge > 200)  = ">200Ma";
inWin = cls == 3 & press >= 30 & press <= 40;
catMin = strings(height(M), 1);
catMin(inWin) = "Pargasite";
% a station can be in a carbonate category and in the pargasite window at the same time; both
% markers are drawn (the carbonate one first), so keep the two masks apart
isNoAge = cls == 3 & cat == "No age";
isLt200 = cls == 3 & cat == "<200Ma";
isGt200 = cls == 3 & cat == ">200Ma";
isParg  = inWin;
isC3    = cls == 3;

% colours sampled from the published figure (sRGB): pale green for the class, then one colour per
% category, pargasite red, and the purple of C1 in panel (d)
catColor  = [0.000 0.000 0.000; 0.373 0.761 0.196; 0.231 0.294 0.655; 0.929 0.114 0.137];
catNames  = ["No age", "<200Ma", ">200Ma", "Pargasite"];
catLabel  = ["Carb(No age)", "Carb(<200Ma)", "Carb(>200Ma)", "Pargasite"];
catMask   = {isNoAge, isLt200, isGt200, isParg};
mapCol    = [0.400 0.651 0.431];
purple    = [0.659 0.306 0.627];

%% layout, as fractions of the page (page 1746.0 x 1130.3 pt)
pageW = 24.2504; pageH = 15.6991;      % 1746.03 x 1130.33 pt (1758.29 x 1130.33 for SI 8)
if model(1) == 'W', pageW = 24.4190; end
fig = figure('Units', 'inches', 'Position', [1 1 pageW pageH], 'Color', 'w', ...
             'PaperUnits', 'inches', 'PaperSize', [pageW pageH], 'PaperPosition', [0 0 pageW pageH]);
axA = axes('Position', [0.1008 0.6076 0.3840 0.3006]); hold(axA, 'on');
axB = axes('Position', [0.6052 0.6073 0.3841 0.3006]); hold(axB, 'on');
axC = axes('Position', [0.1006 0.0780 0.3846 0.3515]); hold(axC, 'on');
axD = axes('Position', [0.6052 0.0780 0.3845 0.3515]); hold(axD, 'on');
overlay = axes('Position', [0 0 1 1], 'XLim', [0 1], 'YLim', [0 1], 'Visible', 'off');
hold(overlay, 'on');
text(0.525, 0.9513, ['C3 (' modelTitle ')'], 'Parent', overlay, 'HorizontalAlignment', 'center', ...
     'FontWeight', 'bold', 'FontSize', 38, 'Color', [0.25 0.25 0.25], 'VerticalAlignment', 'baseline');

S1 = shaperead(fullfile(dataDir, 'ContinentCoastlines', 'ne_110m_coastline', 'ne_110m_coastline.shp'));

%% marker sizes, in points (diameter), measured from the published figure
szCat   = 5.5;          % a category marker, as a diameter in points
szC3pt  = 6.3;          % pale class marker in the P-T and t-SNE panels
szMap   = 8.3;          % m_scatter marker area (points squared) that draws the same 9 pt marker
                        % on the two maps (m_scatter does not take a diameter)

%% (a) map: C3 stations and carbonate occurrences
axes(axA); %#ok<LAXES>
m_proj('robinson', 'long', [-180 180], 'lat', [-90 90]);
hLeg = gobjects(1, numel(catNames) + 1);
legNames = cell(1, numel(catNames) + 1);
hLeg(1) = m_scatter(M.Longitude(isC3), M.Latitude(isC3), szMap, 'o', 'MarkerFaceColor', ...
                    mapCol, 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
legNames{1} = 'C3';
for k = 1:numel(catNames)
    w = catMask{k};
    if any(w)
        hLeg(k + 1) = m_scatter(M.Longitude(w), M.Latitude(w), szMap, 'o', 'MarkerFaceColor', ...
                                catColor(k, :), 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
        legNames{k + 1} = catLabel(k);
    end
end
for ic = 1:numel(S1), m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 0.4); end
m_line([-180*ones(1, 181), -180:2:180, 180*ones(1, 181), 180:-2:-180], ...
       [-90:1:90, 90*ones(1, 181), 90:-1:-90, -90*ones(1, 181)], 'color', 'k', 'linewidth', 1.2);
set(axA, 'Visible', 'off');
xl = xlim(axA); yl = ylim(axA);
set(axA, 'Position', [0.1008 0.6076 0.3840 0.3840 * pageW / pageH / (diff(xl) / diff(yl))]);
text(0.0588, 0.7260, '(a)', 'Parent', overlay, 'FontSize', 45, 'FontWeight', 'bold', ...
     'FontName', 'Times New Roman', 'VerticalAlignment', 'baseline');
keep = isgraphics(hLeg);
lg = legend(axA, hLeg(keep), legNames(keep), 'FontSize', 20, 'Box', 'on');
lg.Position = [0.1169 0.6048 0.0965 0.1302];
lg.ItemTokenSize = [12 7];

% bar inset: share of C3 stations in each category
bx = axes('Position', [0.0429 0.7793 0.1045 0.1607]);
nC3 = sum(cls == 3);
pcCarb = sum(cls == 3 & cat ~= "") / nC3 * 100;
pcParg = sum(catMin == "Pargasite") / nC3 * 100;
pc = [100 - pcCarb - pcParg, pcCarb, pcParg];
segs = [sum(cls == 3 & cat == "No age"), sum(cls == 3 & cat == "<200Ma"), sum(cls == 3 & cat == ">200Ma")] / nC3 * 100;
hold(bx, 'on');
wbar = 0.55;
rectangle(bx, 'Position', [1 - wbar/2 0 wbar pc(1)], 'FaceColor', 'w', ...
          'EdgeColor', [0.45 0.65 0.45], 'LineWidth', 1.6);
y0 = 0;
for k = 1:3
    if segs(k) > 0
        rectangle(bx, 'Position', [2 - wbar/2 y0 wbar segs(k)], 'FaceColor', catColor(k, :), ...
                  'EdgeColor', 'k', 'LineWidth', 0.8);
        y0 = y0 + segs(k);
    end
end
rectangle(bx, 'Position', [3 - wbar/2 0 wbar pc(3)], 'FaceColor', catColor(4, :), ...
          'EdgeColor', 'k', 'LineWidth', 0.8);
yMax = 45; if model(1) == 'W', yMax = 62; end     % y range of the published inset
set(bx, 'XTick', 1:3, 'XTickLabel', {'C3', '', ''}, 'FontSize', 22, 'Box', 'on', 'LineWidth', 1.2, ...
        'XLim', [0.4 3.6], 'YLim', [0 yMax], 'YTick', 0:20:yMax - 2);
ylabel(bx, 'Percentage (%)', 'FontSize', 22, 'FontWeight', 'bold');
fprintf('%s C3 n=%d: none %.1f%%, carbonate %.1f%% (no age %.1f, <200 %.1f, >200 %.1f), pargasite %.1f%%\n', ...
    modelTitle, nC3, pc(1), pc(2), segs, pc(3));

%% (b) map: pargasite sites, over the C3 stations
axes(axB); %#ok<LAXES>
m_proj('robinson', 'long', [-180 180], 'lat', [-90 90]);
m_scatter(M.Longitude(isC3), M.Latitude(isC3), szMap, 'o', 'MarkerFaceColor', mapCol, ...
          'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
m_scatter(M.Longitude(isParg), M.Latitude(isParg), szMap, 'o', 'MarkerFaceColor', ...
          catColor(4, :), 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
for ic = 1:numel(S1), m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 0.4); end
m_line([-180*ones(1, 181), -180:2:180, 180*ones(1, 181), 180:-2:-180], ...
       [-90:1:90, 90*ones(1, 181), 90:-1:-90, -90*ones(1, 181)], 'color', 'k', 'linewidth', 1.2);
set(axB, 'Visible', 'off');
xl = xlim(axB); yl = ylim(axB);
set(axB, 'Position', [0.6052 0.6073 0.3841 0.3841 * pageW / pageH / (diff(xl) / diff(yl))]);
text(0.5624, 0.7390, '(b)', 'Parent', overlay, 'FontSize', 45, 'FontWeight', 'bold', ...
     'FontName', 'Times New Roman', 'VerticalAlignment', 'baseline');

%% (c) pressure against temperature
axes(axC); %#ok<LAXES>
solFiles = {'Dry_Solidi_from_Green_etal.csv', 'Wet_Solidi_from_Green_etal.csv', ...
            '500ppm_Solidi_from_Green_etal.csv', '1000ppm_Solidi_from_Green_etal.csv'};
solColor = [0 0 0; 0.15 0.35 0.75; 0.55 0.55 0.55; 0.75 0.75 0.75];
hSol = gobjects(1, 4);
for k = 1:numel(solFiles)
    T = readtable(fullfile(dataDir, 'MantleSolidi', solFiles{k}));
    V = T.Variables;
    hSol(k) = plot(V(:, 1), V(:, 2) * 10, '--', 'Color', solColor(k, :), 'LineWidth', 1.6);
end
plot(temp(isC3), press(isC3), 'o', 'MarkerSize', szC3pt, 'MarkerFaceColor', mapCol, ...
     'MarkerEdgeColor', 'k', 'LineWidth', 0.5, 'LineStyle', 'none');
for k = 1:numel(catNames)
    w = catMask{k};
    if k == 4, mk = 's'; else, mk = 'o'; end      % pargasite is a square here, as published
    if any(w), plot(temp(w), press(w), mk, 'MarkerSize', szCat, 'MarkerFaceColor', catColor(k, :), ...
                    'MarkerEdgeColor', 'k', 'LineWidth', 0.5, 'LineStyle', 'none'); end
end
yline(30, ':', 'Color', [0.85 0.1 0.1], 'LineWidth', 1.4);
yline(40, ':', 'Color', [0.85 0.1 0.1], 'LineWidth', 1.4);
set(axC, 'YDir', 'reverse', 'XAxisLocation', 'top', 'XLim', [550 1650], 'YLim', [0 60], ...
         'FontSize', 18, 'LineWidth', 1.2, 'Box', 'on');
xlabel(axC, 'Temperature (°C)', 'FontWeight', 'bold', 'FontSize', 20);
ylabel(axC, 'Pressure(Kbar)', 'FontWeight', 'bold', 'FontSize', 20);
legend(hSol, {'Dry Sol.', 'Wet Sol.', '500ppm', '1000ppm'}, 'Location', 'northeast', 'FontSize', 18);
text(axC, 0.02, 0.96, '(c)', 'Units', 'normalized', 'FontSize', 45, 'FontWeight', 'bold', ...
     'FontName', 'Times New Roman', 'VerticalAlignment', 'top');

%% (d) t-SNE
axes(axD); %#ok<LAXES>
plot(ML.tsne_1(cls == 1), ML.tsne_2(cls == 1), 'o', 'MarkerSize', szCat, ...
     'MarkerFaceColor', purple, 'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
plot(ML.tsne_1(isC3), ML.tsne_2(isC3), 'o', 'MarkerSize', szC3pt, 'MarkerFaceColor', mapCol, ...
     'MarkerEdgeColor', 'k', 'LineWidth', 0.5);
for k = 1:numel(catNames)
    w = catMask{k};
    if k == 4, mk = 's'; else, mk = 'o'; end      % pargasite is a square here, as published
    if any(w), plot(ML.tsne_1(w), ML.tsne_2(w), mk, 'MarkerSize', szCat, 'MarkerFaceColor', catColor(k, :), ...
                    'MarkerEdgeColor', 'k', 'LineWidth', 0.5); end
end
set(axD, 'FontSize', 18, 'LineWidth', 1.2, 'Box', 'on');
xlabel(axD, 'tsne_1', 'FontWeight', 'bold', 'FontSize', 22);
ylabel(axD, 'tsne_2', 'FontWeight', 'bold', 'FontSize', 22);
text(axD, 0.02, 0.96, '(d)', 'Units', 'normalized', 'FontSize', 45, 'FontWeight', 'bold', ...
     'FontName', 'Times New Roman', 'VerticalAlignment', 'top');

print(fig, fullfile(outDir, [outStem '.pdf']), '-dpdf', '-painters');
print(fig, fullfile(outDir, [outStem '.png']), '-dpng', '-r200');
close(fig);
end
