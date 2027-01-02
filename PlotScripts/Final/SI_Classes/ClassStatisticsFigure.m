function ClassStatisticsFigure(model, modelTitle, outStem)
% ClassStatisticsFigure  draws one of the two class-statistics supplementary figures (SI 3, SI 4).
%
% Four panels, one box per class (C1-C4, wide, unfilled) with the class split by tectonic setting
% (narrow, filled):
%   (a) temperature at the discontinuity          (b) shear-velocity perturbation
%   (c) discontinuity depth                       (d) attenuation
% The letter above each narrow box marks the tectonic setting of that box, in the order of the
% SL2013sv regionalization keys: 1 Cratons, 2 Precambrian fold-and-thrust belts and modified
% cratons, 3 Phanerozoic continents, 4 Ridges and backarcs, 5 Oceanic, 6 Oldest oceanic. A class
% that has no station in a setting has no box there, and the letters are then assigned in order to
% the settings that are present (this is how the submitted figures are lettered).
%
% Inputs
%   model       'CAM22' or 'WINT', selects the thermal model's columns
%   modelTitle  title printed above the panels ('CAM22' or 'WINTERC-G')
%   outStem     output file name without extension
% Data (see ../README.md)
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_<model>.csv
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv
% Output
%   ../../Figures/SI_Classes/<outStem>.pdf and .png

set(groot, 'defaultAxesFontName', 'Arial', 'defaultTextFontName', 'Arial', ...
           'defaultAxesFontSize', 21, 'defaultTextFontSize', 21);

dataDir = fullfile('..', '..', 'Data');
outDir  = fullfile('..', '..', 'Figures', 'SI_Classes');
if ~exist(outDir, 'dir'), mkdir(outDir); end

%% data
resDir  = fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'results');
metaDir = fullfile(dataDir, 'MachineLearningData', 'rf_global_clustering', 'data');
M  = readtable(fullfile(metaDir, 'Data_Global_R1Meta.csv'), 'TextType', 'string');
ML = readtable(fullfile(resDir, ['clustered_data_Neg_' model '.csv']), 'TextType', 'string');
assert(all(string(M.StationName) == string(ML.StationName)), 'station order differs between the two tables');

switch model
    case 'CAM22', temp = ML.Temperature_N_CAM22; velPert = ML.dVsCAM22RF_Neg;
    case 'WINT',  temp = ML.Temperature_N_WINT;  velPert = ML.dVsWINTRF_Neg;
end
depth = ML.Neg_Depth;
att   = ML.logS_AttenuationRF_Neg;
tec   = ML.TectonicType;

% stored GMM k = 4 label of C1..C4 (same mapping as Figure 2 and SI 6)
labelOfClass = [2, 3, 0, 1];
cls = nan(height(ML), 1);
for c = 1:4, cls(ML.GMM_k4 == labelOfClass(c)) = c; end
assert(all(~isnan(cls)), 'every station must belong to one of C1-C4');

classColor = [0.361 0.318 0.541;   % C1 #5c518a
              0.659 0.310 0.631;   % C2 #a84fa1
              0.408 0.655 0.435;   % C3 #68a76f
              0.827 0.506 0.098];  % C4 #d38119
classNames = {'C1', 'C2', 'C3', 'C4'};
tecLetter  = ["C", "B", "P", "R", "O", "O."];

%% layout (fractions of the page, from the submitted figures)
figPos = [0.02 0.02 0.96 0.94];
axPos  = [0.0690 0.5294 0.4279 0.4334;    % (a)
          0.5846 0.5294 0.3989 0.4334;    % (b)
          0.0690 0.0303 0.4279 0.4334;    % (c)
          0.5846 0.0303 0.3989 0.4334];   % (d)
fig = figure('Units', 'inches', 'Position', [1 1 17.65 20.89], 'Color', 'w', ...
             'PaperUnits', 'inches', 'PaperSize', [17.65 20.89], 'PaperPosition', [0 0 17.65 20.89]);
annotation('textbox', [0 0.9655 1 0.036], 'String', modelTitle, 'EdgeColor', 'none', ...
           'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', 'FontWeight', 'bold', 'FontSize', 32);

panels = {temp,    'Temperature (°C)',  [-100 1800],  0:200:1800,   'a'
          velPert, 'Vs perturbation (%)', [-20 10],   -20:2:10,     'b'
          depth,   'Depth (km)',        [45 310],     50:50:300,    'c'
          att,     'Attenuation (ln Q^{-1})', [-8 -2], -8:1:-2,     'd'};

for p = 1:4
    val = panels{p, 1};
    ax = axes('Position', axPos(p, :)); hold(ax, 'on');
    yTop = zeros(1, 4);
    for c = 1:4
        xc = 2*c - 1;                                   % class groups at 1, 3, 5, 7
        inClass = cls == c;
        % wide box for the whole class, unfilled
        h = boxplot(val(inClass), 'Positions', xc, 'Widths', 1, 'Colors', classColor(c, :), ...
                    'Symbol', '', 'Whisker', 1.5);
        styleBox(h, classColor(c, :), false, 1.6, 2.6);
        upper = upperWhisker(h);
        % narrow boxes, one per tectonic setting present in the class, filled
        present = unique(tec(inClass));
        for j = 1:numel(present)
            v = val(inClass & tec == present(j));
            if isempty(v), continue; end
            xs = xc - 0.4 + 0.16*(present(j) - 1);
            h = boxplot(v, 'Positions', xs, 'Widths', 0.1, 'Colors', classColor(c, :), ...
                        'Symbol', '', 'Whisker', 1.5);
            styleBox(h, classColor(c, :), true, 1.2, 2.0);
            upper = max(upper, upperWhisker(h));
        end
        yTop(c) = upper;
    end
    % letters above each class, one per tectonic setting present, in setting order
    yRange = diff(panels{p, 3});
    for c = 1:4
        xc = 2*c - 1;
        present = unique(tec(cls == c));
        for j = 1:numel(present)
            text(xc - 0.4 + 0.16*(present(j) - 1), yTop(c) + 0.035*yRange, tecLetter(j), ...
                 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 12);
        end
    end
    xlim(ax, [0 8]);
    ylim(ax, panels{p, 3});
    set(ax, 'YTick', panels{p, 4}, 'XTick', 1:2:7, 'XTickLabel', classNames, ...
            'TickDir', 'in', 'TickLength', [0.015 0.02], 'LineWidth', 1.6, 'Box', 'on', ...
            'Layer', 'top', 'FontSize', 21, 'XColor', 'k', 'YColor', 'k');
    ylabel(ax, panels{p, 2}, 'FontWeight', 'bold', 'FontSize', 25);
    set(ax, 'Position', axPos(p, :));     % boxplot's newplot resets the axes position
    text(ax, 0.015, 0.995, ['(' panels{p, 5} ')'], 'Units', 'normalized', 'FontSize', 34, ...
         'FontName', 'Georgia', 'FontWeight', 'bold', 'HorizontalAlignment', 'left', ...
         'VerticalAlignment', 'top', 'Clipping', 'off');
end
set(fig, 'PaperPositionMode', 'auto');
print(fig, fullfile(outDir, [outStem '.pdf']), '-dpdf', '-painters');
print(fig, fullfile(outDir, [outStem '.png']), '-dpng', '-r300');
close(fig);

%% numbers for the report and the SI text
fprintf('\n%s: n per class %d %d %d %d\n', modelTitle, histcounts(cls, 0.5:1:4.5));
fprintf('class  temp median [IQR]        Vs pert median        depth median        ln(Q^-1) median\n');
for c = 1:4
    v = cls == c;
    fprintf('%s  %6.0f [%4.0f %4.0f]   %+6.2f   %6.1f   %6.2f   (n %d)\n', classNames{c}, ...
        median(temp(v), 'omitnan'), quantile(temp(v), 0.25), quantile(temp(v), 0.75), ...
        median(velPert(v), 'omitnan'), median(depth(v), 'omitnan'), median(att(v), 'omitnan'), sum(v));
    for t = unique(tec(v))'
        w = v & tec == t;
        fprintf('   setting %d: n %3d  temp %6.0f  depth %6.1f\n', t, sum(w), ...
            median(temp(w), 'omitnan'), median(depth(w), 'omitnan'));
    end
end
end

%% ------------------------------------------------------------------------
function styleBox(h, col, filled, edgeWidth, medianWidth)
% restyle the objects boxplot returns for one box
boxH = findobj(h, 'Tag', 'Box');
for k = 1:numel(boxH)
    if filled
        patch(get(boxH(k), 'XData'), get(boxH(k), 'YData'), col, 'FaceAlpha', 1, ...
              'EdgeColor', col*0.6, 'LineWidth', edgeWidth);
    else
        set(boxH(k), 'LineStyle', '-', 'LineWidth', edgeWidth, 'Color', col);
    end
end
set(findobj(h, 'Tag', 'Median'), 'LineWidth', medianWidth, 'Color', 'k');
set(findobj(h, 'Tag', 'Whisker'), 'LineWidth', 1.0, 'Color', [0.15 0.15 0.15]);
set(findobj(h, 'Tag', 'Upper Adjacent Value'), 'LineWidth', 1.4);
set(findobj(h, 'Tag', 'Lower Adjacent Value'), 'LineWidth', 1.4);
out = findobj(h, 'Tag', 'Outliers');
if ~isempty(out)
    set(out, 'Marker', 'o', 'MarkerSize', 3, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
end
end

function y = upperWhisker(h)
% highest point drawn for one boxplot call (whisker cap or outlier)
y = -inf;
for tag = {'Upper Adjacent Value', 'Outliers'}
    o = findobj(h, 'Tag', tag{1});
    for k = 1:numel(o)
        d = get(o(k), 'YData');
        if isnumeric(d), y = max(y, max(d(:))); end
    end
end
end
