% DiscontinuityTemperatureVsSolidi.m
%
% Supplementary Fig. 6: temperature at each negative-velocity discontinuity against its depth, for the
% WINTERC-G (a) and CAM22 (b) thermal models, with the mantle solidi. Marker shape gives the discontinuity
% type (circle LVD, square LVL, triangle HVL). Each panel colours the stations by the classes found with its own
% thermal model: (b) the manuscript classes C1-C4 (CAM22 GMM k = 4); (a) the WINTERC-G GMM k = 4 clusters,
% named C1-C4 by the mapping Figure 2 uses (the same stored labels 2, 3, 0, 1).
%
% Solidi, all drawn as dashed lines:
%   dry and hydrous (wet) peridotite solidi of Katz et al. (2003), from 46 km down;
%   dry, water-saturated (wet), 500 ppm and 1000 ppm H2O solidi digitised from Green (2015),
%   with pressure converted to depth as P / (rho g), rho = 3300 kg/m3, g = 9.81 m/s2.
% The Katz and Green curves of the same kind share a colour and nearly coincide, so each reads as a single line.
%
% Adapted from Jean-Joel Legre's Final_Figure_CompareSolidi.m (Nov 2025; copy in Provenance/). Changes:
% stations are coloured by the manuscript classes C1-C4 instead of the earlier hypothesis labels, the
% stations come from the clustering results table, and the legend shows one circle per class.
%
% Inputs
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_{WINT,CAM22}.csv
%       depth, temperature, discontinuity type and the GMM k = 4 labels for each thermal model
%   ../../Data/MantleSolidi/*.csv   the solidus tables above
% Output
%   ../../Figures/SI_Thermal/FigureS6_PTConditionsSolidus.pdf (+ .png), the file name the SI includes
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "DiscontinuityTemperatureVsSolidi"

clear; close all;
set(groot, 'defaultAxesFontName', 'Arial', 'defaultTextFontName', 'Arial', 'defaultLegendFontName', 'Arial');

dataDir = fullfile('..', '..', 'Data');
outDir  = fullfile('..', '..', 'Figures', 'SI_Thermal');
if ~exist(outDir, 'dir'), mkdir(outDir); end

%% Stations and classes
resultsDir = fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'results');
readStations = @(model) readtable(fullfile(resultsDir, ['clustered_data_Neg_' model '.csv']), 'TextType', 'string');
% Stored GMM k = 4 label of C1..C4: 2 -> C1, 3 -> C2, 0 -> C3, 1 -> C4, for both thermal models
% (for WINTERC-G this is the assignment that best matches the CAM22 classes; see Final/SI_Clustering).
labelOfClass = [2, 3, 0, 1];
classColor = [0.361 0.318 0.541;   % C1 #5c518a
              0.659 0.310 0.631;   % C2 #a84fa1
              0.408 0.655 0.435;   % C3 #68a76f
              0.827 0.506 0.098];  % C4 #d38119
typeMarker = containers.Map({'LVD', 'LVL', 'HVL'}, {'o', 's', 'v'});

%% Solidi
rho = 3300; g = 9.81;
toDepthKm = @(pGPa) pGPa * 1e9 / (rho * g) / 1000;
readGreen = @(name) readtable(fullfile(dataDir, 'MantleSolidi', name));   % columns Temperature_Celc_, Pressure_GPa_

katz = readtable(fullfile(dataDir, 'MantleSolidi', 'katz_solidi.csv'));     % columns km, TSol_C_, THydrSolidus
katz = katz(4:end, :);                       % from 46 km down, as in the original
greenDry  = readGreen('Dry_Solidi_from_Green_etal.csv');
greenWet  = readGreen('Wet_Solidi_from_Green_etal.csv');
green500  = readGreen('500ppm_Solidi_from_Green_etal.csv');
green1000 = readGreen('1000ppm_Solidi_from_Green_etal.csv');

dryColor  = [0 0 0];
wetColor  = [0.204 0.431 0.749];             % #346ebf
c500      = [0.502 0.502 0.502];
c1000     = [0.651 0.651 0.651];

%% Figure
fs = 30;
models = {'WINT', 'Temperature_N_WINT', 'WINTERC-G'; 'CAM22', 'Temperature_N_CAM22', 'CAM22'};
% Panel letters in Garamond bold, as submitted; Georgia where Garamond is not installed.
letterFont = 'Georgia';
if any(strcmpi(listfonts, 'Garamond')), letterFont = 'Garamond'; end
letters = {'(a)', '(b)'};

fig = figure('Color', 'w', 'Position', [100 500 2000 1000]);
for p = 1:2
    ax = subplot(1, 2, p); hold(ax, 'on');
    stations = readStations(models{p, 1});
    T = stations.(models{p, 2});
    for c = 1:4
        inClass = stations.GMM_k4 == labelOfClass(c);
        for type = ["LVD", "LVL", "HVL"]
            sel = inClass & stations.Category == type;
            scatter(ax, T(sel), stations.Neg_Depth(sel), 80, 'Marker', typeMarker(char(type)), ...
                    'MarkerFaceColor', classColor(c, :), 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
        end
    end

    plot(ax, katz.THydrSolidus, katz.km, '--', 'LineWidth', 3, 'Color', wetColor);
    plot(ax, katz.TSol_C_, katz.km, '--', 'LineWidth', 3, 'Color', dryColor);
    hDry  = plot(ax, greenDry.Temperature_Celc_,  toDepthKm(greenDry.Pressure_GPa_),  '--', 'LineWidth', 3, 'Color', dryColor);
    hWet  = plot(ax, greenWet.Temperature_Celc_,  toDepthKm(greenWet.Pressure_GPa_),  '--', 'LineWidth', 3, 'Color', wetColor);
    h500  = plot(ax, green500.Temperature_Celc_,  toDepthKm(green500.Pressure_GPa_),  '--', 'LineWidth', 3, 'Color', c500);
    h1000 = plot(ax, green1000.Temperature_Celc_, toDepthKm(green1000.Pressure_GPa_), '--', 'LineWidth', 3, 'Color', c1000);

    xlim(ax, [0 2000]); ylim(ax, [0 300]);
    set(ax, 'YDir', 'reverse', 'XAxisLocation', 'top', 'FontName', 'Arial', 'FontSize', fs - 5, 'LineWidth', 2);
    box(ax, 'on');
    xlabel(ax, 'Temperature (°C)', 'FontSize', fs, 'FontWeight', 'bold');
    title(ax, models{p, 3}, 'FontSize', fs, 'FontWeight', 'bold');
    text(ax, 0.02, 0.965, letters{p}, 'Units', 'normalized', 'FontName', letterFont, 'FontWeight', 'bold', ...
         'FontSize', fs + 12, 'VerticalAlignment', 'top');

    if p == 1
        ylabel(ax, 'Depth LVD (km)', 'FontSize', fs, 'FontWeight', 'bold');
        hClass = gobjects(4, 1);
        for c = 1:4   % legend-only markers: one circle per class
            hClass(c) = scatter(ax, NaN, NaN, 80, 'o', 'MarkerFaceColor', classColor(c, :), ...
                                'MarkerEdgeColor', 'k', 'LineWidth', 0.8);
        end
        legend(ax, [hClass; hDry; hWet; h500; h1000], ...
               {'C1', 'C2', 'C3', 'C4', 'Dry Sol.', 'Wet Sol.', '500ppm', '1000ppm'}, ...
               'Location', 'northeast', 'FontSize', fs - 8, 'LineWidth', 2);
    end
end

outBase = fullfile(outDir, 'FigureS6_PTConditionsSolidus');
exportgraphics(fig, [outBase '.pdf'], 'ContentType', 'vector');
exportgraphics(fig, [outBase '.png'], 'Resolution', 200);
fprintf('wrote %s.pdf\n', outBase);
