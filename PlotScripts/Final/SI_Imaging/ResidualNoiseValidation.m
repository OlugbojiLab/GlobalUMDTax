function ResidualNoiseValidation()
% Supplementary Figure 11: the data residual confirms the targeted removal of
% crustal noise.
% (a) the residual wavefield, one trace per station; (b) the same traces after
% sequencing; (c) their stack. No coherent deep structure in (b) or (c).
%
% Inputs (relative to this folder):
%   ../../Data/CRISPRF_Imaging/Data_Residuals_unsequenced.mat  residual traces, 603 stations
%   ../../Data/CRISPRF_Imaging/Data_Residuals_sequenced.mat    the same traces, sequenced
%
% Run from this folder:
%   matlab -nodisplay -nosplash -batch "ResidualNoiseValidation"
% Runtime: about 60 s.
%
% Output: ../../Figures/SI_Imaging/SupFig11_ResidualNoiseValidation.png
%
% The traces are lag-time series; they are drawn against conversion depth after
% adding a 5.45 s lag offset matched to the published figure, so the panel covers
% 57-316 km and is displayed over 100-300 km. timeToDepth alone would end the
% series at 260 km.

    clear; close all; clc;

    addpath(fileparts(mfilename('fullpath')));   % plotRecordSection, timeToDepth

    cfg = style();

    %% Data
    dataDir = '../../Data/CRISPRF_Imaging/';
    uns = load([dataDir, 'Data_Residuals_unsequenced.mat']);
    seq = load([dataDir, 'Data_Residuals_sequenced.mat']);

    RFraw = uns.imageRFs;
    RFseq = 1 - seq.dataset_imageRFs_reordered;   % stored as 1 minus the trace
    lagRaw = uns.t(:)';
    lagSeq = seq.time_vector(:)';

    depthRaw = timeToDepth(lagRaw + cfg.lagOffset);
    depthSeq = timeToDepth(lagSeq + cfg.lagOffset);

    stack = mean(RFseq, 1, 'omitnan');

    %% Figure
    fig = figure('Position', [50, 50, cfg.figW, cfg.figH], 'Color', 'w', 'Visible', 'off');

    axA = axes('Position', cfg.posA);
    plotRecordSection(axA, RFraw, depthRaw, cfg.colours, false, cfg.edge, cfg.gain, cfg.edgeColour);
    setRecordAxes(axA, cfg);
    ylabel(axA, 'Depth (km)', 'FontSize', cfg.label, 'FontWeight', 'bold');
    title(axA, 'Station Index', 'FontSize', cfg.title, 'FontWeight', 'bold');
    innerLabel(axA, 'Residual Ps-RFs', cfg);
    panelLetter(fig, cfg.posA, 'a', cfg);

    axB = axes('Position', cfg.posB);
    plotRecordSection(axB, RFseq, depthSeq, cfg.colours, false, cfg.edge, cfg.gain, cfg.edgeColour);
    setRecordAxes(axB, cfg);
    ylabel(axB, 'Depth (km)', 'FontSize', cfg.label, 'FontWeight', 'bold');
    title(axB, 'Station Index', 'FontSize', cfg.title, 'FontWeight', 'bold');
    innerLabel(axB, 'Sequenced residual Ps-RFs', cfg);
    panelLetter(fig, cfg.posB, 'b', cfg);

    axC = axes('Position', cfg.posC);
    hold(axC, 'on');
    posFill = max(stack, 0);
    negFill = min(stack, 0);
    fill(axC, [posFill, zeros(size(posFill))], [depthSeq, fliplr(depthSeq)], ...
        cfg.blue, 'EdgeColor', 'none');
    fill(axC, [negFill, zeros(size(negFill))], [depthSeq, fliplr(depthSeq)], ...
        cfg.red, 'EdgeColor', 'none');
    plot(axC, stack, depthSeq, 'k', 'LineWidth', 1.5);
    plot(axC, [0, 0], [100, 300], 'k', 'LineWidth', 1.5);
    xlim(axC, cfg.stackX);
    ylim(axC, [100, 300]);
    set(axC, 'YDir', 'reverse', 'FontSize', cfg.tick, 'LineWidth', cfg.lw, ...
        'TickDir', 'out', 'Layer', 'top');
    yticklabels(axC, {});
    xticklabels(axC, {});
    panelLetter(fig, [cfg.posC(1) + 0.018, cfg.posC(2) + cfg.posC(4) + 0.012, 0.05, 0.05], 'c', cfg);

    %% Export
    outDir = '../../Figures/SI_Imaging';
    if ~exist(outDir, 'dir'), mkdir(outDir); end
    outFile = fullfile(outDir, 'SupFig11_ResidualNoiseValidation.png');
    set(fig, 'PaperUnits', 'inches', 'PaperPosition', [0, 0, cfg.paperW, cfg.paperH], ...
        'PaperSize', [cfg.paperW, cfg.paperH], 'PaperPositionMode', 'manual');
    print(fig, outFile, '-dpng', '-r300');
    fprintf('Saved %s\n', outFile);
end

function setRecordAxes(ax, cfg)
    ylim(ax, [100, 300]);
    yticks(ax, 100:20:300);
    xticks(ax, 100:100:600);
    set(ax, 'XAxisLocation', 'top', 'FontSize', cfg.tick, 'LineWidth', cfg.lw, ...
        'TickDir', 'out', 'Layer', 'top');
end

function cfg = style()
    cfg.figW = 1286;
    cfg.paperW = 4020 / 300;
    cfg.paperH = 2728 / 300;
    cfg.figH = 873;
    cfg.posA = [0.0590, 0.4802, 0.8809, 0.4212];
    cfg.posB = [0.0590, 0.0103, 0.8809, 0.4183];
    cfg.posC = [0.9532, 0.0095, 0.0448, 0.4190];
    cfg.title = 15;
    cfg.label = 15;
    cfg.tick = 11;
    cfg.letter = 17;
    cfg.lw = 1.2;
    cfg.blue = [0, 0, 1];
    cfg.red = [1, 0, 0];
    cfg.colours = [0, 0, 1; 1, 0, 0];
    cfg.lagOffset = 5.45;                 % s, lag offset of the depth axis
    cfg.edge = 0.3;                       % trace outline width, pt
    cfg.edgeColour = [0.82, 0.82, 0.82];  % trace outline colour
    cfg.gain = 0.75;                      % trace amplitude, fraction of the station spacing
    cfg.stackX = [-0.126, 0.163];         % stack axis, zero line at 44 % of the width
end

function innerLabel(ax, label, cfg)
    xl = xlim(ax);
    yl = ylim(ax);
    text(ax, xl(1) + 0.01 * diff(xl), yl(2) - 0.04 * diff(yl), label, ...
        'FontSize', cfg.title, 'BackgroundColor', 'w', 'Margin', 2, ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle');
end

function panelLetter(fig, pos, letter, cfg)
    annotation(fig, 'textbox', pos, ...
        'String', sprintf('(%s)', letter), 'EdgeColor', 'none', ...
        'FontSize', cfg.letter, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
end
