% MeltLikelihoodFromSolidusRatio.m
%
% Supplementary Fig. 26: how close each negative-velocity discontinuity is to melting. Tz/Ts is the
% temperature at the discontinuity divided by the dry-solidus temperature at the same depth. Each station is
% plotted with its CAM22 value (x) against its WINTERC-G value (y): (a) classes C1-C3, (b) class C4.
%
% Reference values of Tz/Ts, drawn on both axes:
%   ds  dry solidus            1.00
%   w   200 ppm H2O solidus    0.95
%   vs  vapour-saturated solidus 0.80
% R is the correlation coefficient between the two models' Tz/Ts for the stations in the panel. R1 and R2 mark
% the regions below and above the dry solidus under CAM22.
%
% Insets: for each reference value, the percentage of a class whose CAM22 Tz/Ts reaches it (red, "Melt"),
% inside an outline in the class colour. Panel (a) shows a class only where that percentage is at least
% minShown; panel (b) shows C4 at every reference value. These are the values and display choices of the
% submitted figure.
%
% Adapted from Jean-Joel Legre's Compare_TModels_Interpretation_P.m (Nov 2024; copy in Provenance/), which
% grouped the stations by depth band and coloured them by point density. This version groups and colours
% them by class and reads Tz/Ts from the clustering results table.
%
% Inputs
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv
%       T_N_solidus_norm_CAM22, T_N_solidus_norm_WINT and the GMM k = 4 labels
% Output
%   ../../Figures/SI_Thermal/FigureS5_MeltLikelihoodAnalysis.pdf (+ .png), the file name the SI includes
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "MeltLikelihoodFromSolidusRatio"

clear; close all;
set(groot, 'defaultAxesFontName', 'Arial', 'defaultTextFontName', 'Arial', 'defaultLegendFontName', 'Arial');

dataDir = fullfile('..', '..', 'Data');
outDir  = fullfile('..', '..', 'Figures', 'SI_Thermal');
if ~exist(outDir, 'dir'), mkdir(outDir); end

stations = readtable(fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'results', ...
                              'clustered_data_Neg_CAM22.csv'));
labelOfClass = [2, 3, 0, 1];               % stored CAM22 GMM k = 4 label of C1..C4
classColor = [0.361 0.318 0.541;           % C1 #5c518a
              0.659 0.310 0.631;           % C2 #a84fa1
              0.408 0.655 0.435;           % C3 #68a76f
              0.827 0.506 0.098];          % C4 #d38119
cls = zeros(height(stations), 1);
for c = 1:4, cls(stations.GMM_k4 == labelOfClass(c)) = c; end
xCAM  = stations.T_N_solidus_norm_CAM22;
yWINT = stations.T_N_solidus_norm_WINT;

refValue = [1.00, 0.95, 0.80];             % ds, w, vs
refName  = {'ds', 'w', 'vs'};
minShown = 5;                              % percent; smaller shares are left out of the inset in panel (a)
melt     = [0.929 0.110 0.141];            % red

letterFont = 'Georgia';                    % Garamond bold, as submitted, where installed
if any(strcmpi(listfonts, 'Garamond')), letterFont = 'Garamond'; end

fs = 26;
panels = struct('classes', {[1 2 3], 4}, 'title', {'Tz/Ts at C1-3', 'Tz/Ts at C4'}, 'letter', {'(a)', '(b)'}, ...
                'left', {0.07, 0.56}, 'showR2', {true, false}, 'alwaysShow', {false, true});

fig = figure('Color', 'w', 'Position', [100 100 2000 940]);
for p = 1:2
    P = panels(p);
    ax = axes(fig, 'Position', [P.left 0.13 0.40 0.78]); hold(ax, 'on');
    inPanel = ismember(cls, P.classes);

    line(ax, [0 2], [0 2], 'LineWidth', 2, 'Color', 'k');
    for c = P.classes
        sel = cls == c;
        scatter(ax, xCAM(sel), yWINT(sel), 200, 'o', 'MarkerFaceColor', classColor(c, :), ...
                'MarkerEdgeColor', 'k', 'LineWidth', 1);
    end
    R = corrcoef(xCAM(inPanel), yWINT(inPanel));
    text(ax, 0.4, 0.3, sprintf('R = %.2f', R(1, 2)), 'FontWeight', 'bold', 'FontSize', fs + 5);

    referenceLines(ax, fs);
    xlim(ax, [0 2]); ylim(ax, [0 2]); xticks(ax, 0:2); yticks(ax, 1:2);
    xlabel(ax, 'CAM-22', 'FontWeight', 'bold', 'FontSize', fs + 10);
    ylabel(ax, 'WINTERC-G', 'FontWeight', 'bold', 'FontSize', fs + 10);
    title(ax, P.title, 'FontWeight', 'bold', 'FontSize', fs);
    set(ax, 'FontSize', fs + 10, 'LineWidth', 2, 'FontName', 'Arial'); box(ax, 'on');
    regionBox(ax, 0.0, 'R1', fs);
    if P.showR2, regionBox(ax, 2.0, 'R2', fs); end
    text(ax, -0.0, 1.78, P.letter, 'FontName', letterFont, 'FontWeight', 'bold', 'FontSize', fs + 14, ...
         'HorizontalAlignment', 'right');

    if p == 1   % legend: one circle per class, and the melt colour
        h = gobjects(4, 1);
        for c = 1:3
            h(c) = scatter(ax, NaN, NaN, 80, 'o', 'MarkerFaceColor', classColor(c, :), 'MarkerEdgeColor', 'k');
        end
        h(4) = plot(ax, NaN, NaN, '-', 'Color', melt, 'LineWidth', 8);
        legend(ax, h, {'C1', 'C2', 'C3', 'Melt'}, 'Location', 'northeast', 'FontSize', fs, 'LineWidth', 1.5);
    end

    % Inset: percentage of each class at or above each reference value (CAM22)
    inset = axes(fig, 'Position', [P.left + 0.037 0.62 0.10 0.25]); hold(inset, 'on');
    for r = 1:3
        shown = [];
        for c = P.classes
            share = 100 * mean(xCAM(cls == c) >= refValue(r));
            if P.alwaysShow || round(share) >= minShown, shown(end + 1, :) = [c, share]; end %#ok<AGROW>
        end
        x0 = 2 * r - 1;
        for i = 1:size(shown, 1)
            x = x0 + (i - 1) * 0.55;
            meltBar(inset, x, shown(i, 2), classColor(shown(i, 1), :), melt);
            labelX = x + 0.35;
            if size(shown, 1) > 1 && i < size(shown, 1), labelX = x - 0.35; end   % keep paired labels apart
            text(inset, labelX, 100 - shown(i, 2) / 2, sprintf('%d', round(shown(i, 2))), ...
                 'FontSize', fs - 5, 'FontWeight', 'bold', ...
                 'HorizontalAlignment', ternary(labelX < x, 'right', 'left'));
        end
    end
    xlim(inset, [0.5 7]); ylim(inset, [0 100]);
    set(inset, 'FontSize', fs - 5, 'LineWidth', 2, 'FontName', 'Arial', 'YTick', 20:20:100, ...
        'XTick', [1 3 5], 'XTickLabel', refName); box(inset, 'on');
    ylabel(inset, 'Percentage', 'FontSize', fs - 8, 'FontWeight', 'bold');
    xlabel(inset, 'Referencial Value', 'FontSize', fs - 8, 'FontWeight', 'bold');
end

outBase = fullfile(outDir, 'FigureS5_MeltLikelihoodAnalysis');
exportgraphics(fig, [outBase '.pdf'], 'ContentType', 'vector');
exportgraphics(fig, [outBase '.png'], 'Resolution', 200);
fprintf('wrote %s.pdf\n', outBase);

% ---------------------------------------------------------------------------------------------------------
function referenceLines(ax, fs)
% The three reference values on both axes, labelled as in the submitted figure.
    spec = {0.95, '--', '200 ppm H_{2}O (w)', '200 ppm H_{2}O';
            1.00, '-',  'Dry solidi (ds)',    'Dry solidi';
            0.80, '--', 'Vapor saturation (vs)', 'Vapor saturation'};
    for k = 1:3
        xl = xline(ax, spec{k, 1}, ['k' spec{k, 2}], spec{k, 3}, 'LineWidth', 1.5, 'FontSize', fs + 5, ...
                   'Interpreter', 'tex', 'LabelHorizontalAlignment', 'center');
        yl = yline(ax, spec{k, 1}, ['k' spec{k, 2}], spec{k, 4}, 'LineWidth', 1.5, 'FontSize', fs + 5, ...
                   'Interpreter', 'tex', 'LabelVerticalAlignment', 'middle');
        if k == 2
            xl.LabelVerticalAlignment = 'bottom'; yl.LabelHorizontalAlignment = 'left';
        else
            xl.LabelVerticalAlignment = 'top';    yl.LabelHorizontalAlignment = 'right';
        end
    end
end

function regionBox(ax, x, name, fs)
% A boxed region name on the bottom edge of the axes, at the left (x = 0) or right (x = 2) corner.
    align = 'left'; if x > 1, align = 'right'; end
    text(ax, x, 0.02, [' ' name ' '], 'FontWeight', 'bold', 'FontSize', fs + 5, 'EdgeColor', 'k', ...
         'BackgroundColor', 'w', 'LineWidth', 1.5, 'HorizontalAlignment', align, 'VerticalAlignment', 'bottom', ...
         'Margin', 6);
end

function meltBar(ax, x, share, edgeColor, meltColor)
% A full-height bar outlined in the class colour, with the melt share filled in red from the top down.
    w = 0.42;
    rectangle(ax, 'Position', [x - w / 2, 0, w, 100], 'EdgeColor', edgeColor, 'LineWidth', 4);
    if share > 0
        inner = 0.45 * w;
        rectangle(ax, 'Position', [x - inner / 2, 100 - share, inner, share], 'FaceColor', meltColor, ...
                  'EdgeColor', 'none');
    end
end

function out = ternary(cond, a, b)
    if cond, out = a; else, out = b; end
end
