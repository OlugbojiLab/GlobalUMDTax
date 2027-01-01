function SpRFMethodBenchmark()
% Supplementary Figure 1: method benchmark, Sp-RFs against Ps-RFs.
% Two record sections for the same 122 stations: (a) the Sp receiver
% functions of Hua et al. (2022) and (b) this study's denoised Ps receiver
% functions. Both are ordered by this study's NVG pick so that row i is the
% same station in both panels.
%
% Inputs (relative to this folder):
%   ../../Data/CRISPRF_Imaging/Hua_SpRF_Data.mat          Sp-RFs, 122 stations, 0-300 km
%   ../../Data/CRISPRF_Imaging/Hua_subset_PsRF_data.mat   Ps-RFs for the same stations
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv
%                                                         the NVG depth used as the sort key
%
% Run from this folder:
%   matlab -nodisplay -nosplash -batch "SpRFMethodBenchmark"
% Runtime: about 30 s (the two record sections are drawn trace by trace).
%
% Output: ../../Figures/SI_Imaging/SupFig01_SpRFMethodBenchmark.png

    clear; close all; clc;

    addpath(fileparts(mfilename('fullpath')));   % plotRecordSection, timeToDepth
    addpath('../Fig1');                          % jbfill

    cfg = style();

    %% Data
    dataDir = '../../Data/CRISPRF_Imaging/';
    sp = load([dataDir, 'Hua_SpRF_Data.mat']);
    ps = load([dataDir, 'Hua_subset_PsRF_data.mat']);

    csvFile = ['../../Data/MachineLearningData/rf_global_clustering/results/', ...
               'clustered_data_Neg_CAM22.csv'];
    key = nvgDepth(ps.station_names, csvFile);
    [~, order] = sort(key);              % NaN picks sort to the end

    RFsp = sp.RF_matrix(order, :);
    RFps = ps.rf_matrix(order, :);
    depthSp = double(sp.depthRange(:)');
    depthPs = timeToDepth(ps.time_vector(:)');

    %% Figure
    fig = figure('Position', [50, 50, cfg.figW, cfg.figH], 'Color', 'w', 'Visible', 'off');

    axA = axes('Position', cfg.posA);
    plotRecordSection(axA, RFsp, depthSp, cfg.colours, false);
    ylim(axA, [0, 300]);
    yticks(axA, 0:50:300);
    xticks(axA, 20:20:120);
    set(axA, 'XAxisLocation', 'top', 'FontSize', cfg.tick, 'LineWidth', cfg.lw, ...
        'TickDir', 'out', 'Layer', 'top');
    ylabel(axA, 'Depth (km)', 'FontSize', cfg.label, 'FontWeight', 'bold');
    title(axA, 'Sp-RFs (Hua et al. 2022)', 'FontSize', cfg.title, 'FontWeight', 'bold');
    panelLetter(fig, cfg.posA, 'a', cfg);

    axB = axes('Position', cfg.posB);
    plotRecordSection(axB, RFps, depthPs, cfg.colours, false);
    ylim(axB, [60, 300]);
    yticks(axB, [60, 100:50:300]);
    xticks(axB, 20:20:120);
    set(axB, 'FontSize', cfg.tick, 'LineWidth', cfg.lw, 'TickDir', 'out', 'Layer', 'top');
    xlabel(axB, 'Station Index', 'FontSize', cfg.label, 'FontWeight', 'bold');
    ylabel(axB, 'Depth (km)', 'FontSize', cfg.label, 'FontWeight', 'bold');
    title(axB, 'Filtered Ps-RFs (This study)', 'FontSize', cfg.title, 'FontWeight', 'bold');
    panelLetter(fig, cfg.posB, 'b', cfg);

    %% Export
    outDir = '../../Figures/SI_Imaging';
    if ~exist(outDir, 'dir'), mkdir(outDir); end
    outFile = fullfile(outDir, 'SupFig01_SpRFMethodBenchmark.png');
    set(fig, 'PaperUnits', 'inches', 'PaperPosition', [0, 0, cfg.paperW, cfg.paperH], ...
        'PaperSize', [cfg.paperW, cfg.paperH], 'PaperPositionMode', 'manual');
    print(fig, outFile, '-dpng', '-r300');
    fprintf('Saved %s\n', outFile);
end

function cfg = style()
    cfg.figW = 1228;
    cfg.paperW = 3838 / 300;
    cfg.paperH = 2696 / 300;
    cfg.figH = 863;
    cfg.posA = [0.092, 0.560, 0.886, 0.347];
    cfg.posB = [0.093, 0.096, 0.886, 0.334];
    cfg.title = 20;
    cfg.label = 20;
    cfg.tick = 18;
    cfg.letter = 20;
    cfg.lw = 1.2;
    cfg.colours = [0.00, 0.00, 1.00;    % positive: blue
                   1.00, 0.00, 0.00];   % negative: red
end

function panelLetter(fig, pos, letter, cfg)
    annotation(fig, 'textbox', [pos(1) - 0.075, pos(2) + pos(4) + 0.018, 0.06, 0.06], ...
        'String', sprintf('(%s)', letter), 'EdgeColor', 'none', ...
        'FontSize', cfg.letter, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
end

function depth = nvgDepth(stationNames, csvFile)
% Match a station list to this study's NVG pick (Neg_Depth) by bare code.
    tbl = readtable(csvFile);
    csvCodes = bareCode(string(tbl.StationName));
    codes = bareCode(string(stationNames));
    depth = nan(numel(codes), 1);
    [tf, idx] = ismember(codes, csvCodes);
    depth(tf) = tbl.Neg_Depth(idx(tf));
end

function codes = bareCode(names)
    codes = strings(size(names));
    for i = 1:numel(names)
        parts = strsplit(names(i), {'-', '_'});
        codes(i) = parts{end};
    end
end
