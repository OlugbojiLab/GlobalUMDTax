function DenoisingGlobalTaxonomy()
% Supplementary Figure 5: CRISP-RF denoising and the global taxonomy.
% (a) raw Ps-RFs, one trace per station; (b) the same data after denoising
% and sequencing; (c) semblance-weighted stack of the negative polarity
% signal; (d) the same for the positive polarity; (e) the taxonomy in the
% NVG-PVG depth plane with the single- and double-discontinuity counts.
%
% Inputs (relative to this folder):
%   ../../Data/CRISPRF_Imaging/Data_S1a_raw_RF.mat         raw Ps-RFs, 683 stations
%   ../../Data/CRISPRF_Imaging/Data_S1b_sortedRF.mat       denoised and sequenced, 677 stations
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv
%                                                          NVG/PVG picks and categories
%
% Run from this folder:
%   matlab -nodisplay -nosplash -batch "DenoisingGlobalTaxonomy"
% Runtime: about 2 min (1400 traces drawn one at a time).
%
% Output: ../../Figures/SI_Imaging/SupFig05_DenoisingGlobalTaxonomy.png

    clear; close all; clc;

    addpath(fileparts(mfilename('fullpath')));   % plotRecordSection, semblanceWeightedStack, timeToDepth

    cfg = style();

    %% Data
    dataDir = '../../Data/CRISPRF_Imaging/';
    raw = load([dataDir, 'Data_S1a_raw_RF.mat']);
    den = load([dataDir, 'Data_S1b_sortedRF.mat']);
    picks = readtable(['../../Data/MachineLearningData/rf_global_clustering/results/', ...
                       'clustered_data_Neg_CAM22.csv']);

    depthRaw = timeToDepth(raw.time_vector(:)');
    depthDen = timeToDepth(den.time_vector(:)');

    %% (c) and (d): semblance-weighted stacks of the denoised traces
    RF = den.rf_matrix ./ max(abs(den.rf_matrix), [], 2);
    neg = min(RF, 0);
    pos = max(RF, 0);
    [stackNeg, depthStack] = semblanceWeightedStack(neg, den.time_vector(:)', 10);
    [stackPos, ~] = semblanceWeightedStack(pos, den.time_vector(:)', 10);

    %% Figure
    fig = figure('Position', [50, 50, cfg.figW, cfg.figH], 'Color', 'w', 'Visible', 'off');

    % (a) raw, unsorted
    axA = axes('Position', cfg.posA);
    plotRecordSection(axA, raw.giant_rf_matrix, depthRaw, cfg.colours, false, 0);
    ylim(axA, [60, 300]);
    yticks(axA, [60, 100:50:300]);
    xticks(axA, [1, 100:100:600]);
    set(axA, 'XAxisLocation', 'top', 'FontSize', cfg.tick, 'LineWidth', cfg.lw, ...
        'TickDir', 'out', 'Layer', 'top');
    ylabel(axA, 'Depth (km)', 'FontSize', cfg.label, 'FontWeight', 'bold');
    title(axA, 'Station index', 'FontSize', cfg.title, 'FontWeight', 'bold');
    innerLabel(axA, 'Raw Ps-RFs', cfg);
    panelLetter(fig, cfg.posA, 'a', cfg);

    % (b) denoised and sequenced
    axB = axes('Position', cfg.posB);
    plotRecordSection(axB, den.rf_matrix, depthDen, cfg.colours, false, 0);
    ylim(axB, [60, 300]);
    yticks(axB, [60, 100:50:300]);
    xticks(axB, [1, 100:100:600]);
    set(axB, 'XAxisLocation', 'top', 'FontSize', cfg.tick, 'LineWidth', cfg.lw, ...
        'TickDir', 'out', 'Layer', 'top');
    ylabel(axB, 'Depth (km)', 'FontSize', cfg.label, 'FontWeight', 'bold');
    title(axB, 'Station index', 'FontSize', cfg.title, 'FontWeight', 'bold');
    innerLabel(axB, 'Filtered Ps-RFs', cfg);
    panelLetter(fig, cfg.posB, 'b', cfg);

    % (c) negative-polarity stack
    axC = axes('Position', cfg.posC);
    hold(axC, 'on');
    negFill = stackNeg;
    negFill(negFill > 0) = 0;
    fill(axC, [depthStack, fliplr(depthStack)], [negFill, zeros(size(negFill))], ...
        cfg.red, 'EdgeColor', 'none');
    plot(axC, depthStack, stackNeg, 'k', 'LineWidth', 1);
    plot(axC, [120, 120], cfg.stackY, 'k--', 'LineWidth', 1);
    xlim(axC, [30, 330]);
    ylim(axC, cfg.stackY);
    yticklabels(axC, {});
    set(axC, 'FontSize', cfg.tick, 'LineWidth', cfg.lw, ...
        'TickDir', 'out', 'Layer', 'top');
    grid(axC, 'on');
    title(axC, 'NVG Depth (km)', 'FontSize', cfg.title, 'FontWeight', 'bold');
    panelLetter(fig, cfg.posC, 'c', cfg);

    % (d) positive-polarity stack, rotated
    axD = axes('Position', cfg.posD);
    hold(axD, 'on');
    posFill = stackPos;
    posFill(posFill < 0) = 0;
    fill(axD, [posFill, zeros(size(posFill))], [depthStack, fliplr(depthStack)], ...
        cfg.blue, 'EdgeColor', 'none');
    plot(axD, stackPos, depthStack, 'k', 'LineWidth', 1);
    xlim(axD, cfg.stackX);
    ylim(axD, [30, 330]);
    yticks(axD, [50, 100:50:300]);
    yticklabels(axD, {});
    set(axD, 'YAxisLocation', 'right', 'FontSize', cfg.tick, ...
        'LineWidth', cfg.lw, 'TickDir', 'out', 'Layer', 'top');
    grid(axD, 'on');
    tD = title(axD, 'PVG Depth (km)', 'FontSize', cfg.title, 'FontWeight', 'bold');
    tD.Rotation = 90;
    panelLetter(fig, [cfg.posD(1) + 0.03, cfg.posD(2), cfg.posD(3), cfg.posD(4)], 'd', cfg);

    % (e) taxonomy
    axE = axes('Position', cfg.posE);
    drawTaxonomy(axE, picks, cfg);
    panelLetter(fig, cfg.posE, 'e', cfg);

    %% Export
    outDir = '../../Figures/SI_Imaging';
    if ~exist(outDir, 'dir'), mkdir(outDir); end
    outFile = fullfile(outDir, 'SupFig05_DenoisingGlobalTaxonomy.png');
    set(fig, 'PaperUnits', 'inches', 'PaperPosition', [0, 0, cfg.paperW, cfg.paperH], ...
        'PaperSize', [cfg.paperW, cfg.paperH], 'PaperPositionMode', 'manual');
    print(fig, outFile, '-dpng', '-r300');
    fprintf('Saved %s\n', outFile);
end

function cfg = style()
    cfg.figW = 1615;
    cfg.paperW = 5046 / 300;
    cfg.paperH = 2482 / 300;
    cfg.figH = 794;
    cfg.posA = [0.0618, 0.5193, 0.4859, 0.3654];
    cfg.posB = [0.0634, 0.0761, 0.4855, 0.3634];
    cfg.posC = [0.6849, 0.7224, 0.3101, 0.1555];
    cfg.posD = [0.5943, 0.0745, 0.0642, 0.5882];
    cfg.posE = [0.6851, 0.0741, 0.3105, 0.5886];
    cfg.inset = [0.9264, 0.5322, 0.0454, 0.1132];
    cfg.title = 15;
    cfg.label = 15;
    cfg.tick = 11;
    cfg.letter = 17;
    cfg.lw = 1.2;
    cfg.blue = [0, 0, 1];
    cfg.red = [1, 0, 0];
    cfg.colours = [0, 0, 1; 1, 0, 0];
    cfg.sda = [0, 1, 0];
    cfg.sdb = [0.70, 1.00, 0.50];
    cfg.dda = [1.00, 0.50, 0.00];
    cfg.ddb = [0.85, 0.60, 0.45];
    cfg.other = [0.50, 0.50, 0.50];
    cfg.stackY = [-0.234, 0.048];   % (c) amplitude axis
    cfg.stackX = [0, 0.058];        % (d) amplitude axis
end

function innerLabel(ax, label, cfg)
    xl = xlim(ax);
    yl = ylim(ax);
    text(ax, xl(1) + 0.01 * diff(xl), yl(1) + 0.93 * diff(yl), label, ...
        'FontSize', cfg.title, 'BackgroundColor', 'w', 'Margin', 2, ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
end

function panelLetter(fig, pos, letter, cfg)
    annotation(fig, 'textbox', [pos(1) - 0.045, pos(2) + pos(4) + 0.012, 0.05, 0.05], ...
        'String', sprintf('(%s)', letter), 'EdgeColor', 'none', ...
        'FontSize', cfg.letter, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
end

function drawTaxonomy(ax, picks, cfg)
    neg = picks.Neg_Depth;
    pos = picks.Pos_Depth;
    cat = string(picks.Category);

    sda = cat == "LVD" & neg <= 130;
    sdb = cat == "LVD" & neg > 130 & neg < 250;
    dda = (cat == "LVL" | cat == "HVL") & neg <= 130 & pos < 250;
    ddb = (cat == "LVL" | cat == "HVL") & neg > 130 & pos < 250;
    other = ~(sda | sdb | dda | ddb);

    hold(ax, 'on');
    lo = 30; hi = 330;
    plot(ax, [lo, hi], [lo, hi], '-', 'Color', cfg.blue, 'LineWidth', 1.3);
    for off = [20, 40, 60, 80]
        plot(ax, [lo, hi], [lo + off, hi + off], '--', 'Color', cfg.blue, 'LineWidth', 0.6);
        plot(ax, [lo, hi], [lo - off, hi - off], '--', 'Color', cfg.blue, 'LineWidth', 0.6);
    end
    plot(ax, [lo, hi], [35, 35], '--', 'Color', [1, 0, 1], 'LineWidth', 2);
    plot(ax, [120, 120], [lo, hi], 'k--', 'LineWidth', 1);
    text(ax, 320, 40, 'Average crustal boundary', 'FontSize', cfg.tick, ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom');

    groups = {sda, cfg.sda; sdb, cfg.sdb; dda, cfg.dda; ddb, cfg.ddb; other, cfg.other};
    for k = 1:size(groups, 1)
        m = groups{k, 1};
        if any(m)
            scatter(ax, neg(m), pos(m), 25, groups{k, 2}, 'filled', ...
                'MarkerEdgeColor', 'k', 'MarkerFaceAlpha', 0.7);
        end
    end

    xlim(ax, [lo, hi]);
    ylim(ax, [lo, hi]);
    xticks(ax, 50:50:300);
    yticks(ax, 50:50:300);
    set(ax, 'FontSize', cfg.tick, 'LineWidth', cfg.lw, 'TickDir', 'out', 'Layer', 'top');
    grid(ax, 'on');

    % count inset
    axIn = axes('Position', cfg.inset);
    counts = [sum(sda), sum(sdb); sum(dda), sum(ddb)];
    b1 = bar(axIn, 1, counts(1, :), 'stacked', 'EdgeColor', 'k');
    hold(axIn, 'on');
    b2 = bar(axIn, 2, counts(2, :), 'stacked', 'EdgeColor', 'k');
    b1(1).FaceColor = cfg.sda;
    b1(2).FaceColor = cfg.sdb;
    b2(1).FaceColor = cfg.dda;
    b2(2).FaceColor = cfg.ddb;
    xlim(axIn, [0.5, 2.5]);
    ylim(axIn, [0, 400]);
    xticks(axIn, [1, 2]);
    xticklabels(axIn, {'Sd', 'Dd'});
    yticks(axIn, 0:50:400);
    set(axIn, 'FontSize', cfg.tick - 4, 'LineWidth', 1, 'TickDir', 'out', 'Layer', 'top');
    ylabel(axIn, 'Count', 'FontSize', cfg.tick, 'FontWeight', 'bold');
    grid(axIn, 'on');
end
