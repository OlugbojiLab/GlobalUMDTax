function DepthMinusLAB()
% Supplementary Figure 10: depth of each class relative to the thermal LAB, by tectonic setting.
% (a-d) Seismic discontinuity depth minus the CAM-22 thermal-LAB depth at each station, for C1-C4 (CAM-22
% classification), in each tectonic setting of Figure 4 (SC, super-cratons; CM, craton margins; YC, young
% continents; AM&R, active margins and ridges). Negative values lie within the lithosphere; the red dashed line
% marks the thermal LAB. Boxes show the interquartile range and median, whiskers extend to 1.5 times the
% interquartile range, and circles are individual stations beyond the whiskers.
%
% Inputs
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv            station metadata
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv   picks, GMM k = 4, settings
%   ../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc    Priestley et al. (2024); 'thickness' is the thermal LAB
% Output
%   ../../Figures/SI_Discontinuities/SupFig10_DepthMinusLAB.png
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "DepthMinusLAB"   (about 15 s)
% Prints the median [IQR] (n) of the residual, per class and setting.
close all;
res_dir = '../../Data/MachineLearningData/rf_global_clustering/results'; meta_dir = '../../Data/MachineLearningData/rf_global_clustering/data';
M = readtable(fullfile(meta_dir, 'Data_Global_R1Meta.csv')); ML = readtable(fullfile(res_dir, 'clustered_data_Neg_CAM22.csv'));
assert(all(string(M.StationName) == string(ML.StationName)), 'meta/ML station order differs');
D = M; D.GMM_k4 = ML.GMM_k4; D.TectonicType = ML.TectonicType; D.Neg_Depth = ML.Neg_Depth;
D.TectonicType(D.TectonicType == 5) = 2; D.TectonicType(D.TectonicType == 6) = 3;       % merges as Fig. 4
f = '../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc'; vi = ncinfo(f); vn = {vi.Variables.Name};
lon = ncread(f, vn{contains(vn, 'lon', 'IgnoreCase', true)}); lat = ncread(f, vn{contains(vn, 'lat', 'IgnoreCase', true)});
[LO, LA] = ndgrid(lon, lat); LO(LO > 180) = LO(LO > 180) - 360;
F = scatteredInterpolant(double(LO(:)), double(LA(:)), reshape(double(ncread(f, 'thickness')), [], 1), 'linear', 'none');
D.Residual = D.Neg_Depth - F(D.Longitude, D.Latitude);
PAPER_TO_ML = [2, 3, 0, 1];
PAPER_COLORS = {[0.8, 0.1, 0.1], [0.1, 0.3, 0.8], [0.1, 0.6, 0.3], [0.0, 0.0, 0.0]};
C_NAMES = {'C1 (Melt)', 'C2 (Rheological)', 'C3 (Metasomatic)', 'C4 (Deep)'};
TEC = {'SC','CM','YC','AM&R'}; cmapTec = [0 0 0; 0.502 0.502 0.502; 1 0.85 0.3; 1 0.55 0.05];
FS.title = 22; FS.tick = 18; FS.label = 20;
fig = figure('Position', [50 50 2000 650], 'Color', 'w');
x0 = 0.08; w = 0.215; gap = 0.01; lbl = 'abcd';
fprintf('Seismic depth minus CAM-22 thermal LAB (km), median [IQR] (n), by setting SC/CM/YC/AM&R\n');
for c = 1:4
    d = D(D.GMM_k4 == PAPER_TO_ML(c) & ~isnan(D.Residual) & D.TectonicType >= 1 & D.TectonicType <= 4, :);
    ax = axes('Position', [x0 + (c-1)*(w+gap), 0.2, w, 0.68]); hold(ax, 'on');
    for t = 1:4   % one box per setting at x = t (GroupByColor would offset the boxes from their labels)
        r = d.Residual(d.TectonicType == t); if isempty(r), continue; end
        boxchart(ax, t*ones(size(r)), r, 'BoxFaceColor', cmapTec(t,:), 'BoxFaceAlpha', 1, 'BoxEdgeColor', 'k', ...
            'BoxMedianLineColor', 'k', 'WhiskerLineColor', 'k', 'MarkerColor', cmapTec(t,:), 'MarkerStyle', 'o', ...
            'MarkerSize', 5, 'LineWidth', 1.5, 'BoxWidth', 0.6);
    end
    set(ax, 'XTick', 1:4, 'XTickLabel', TEC, 'XLim', [0.4 4.6]);
    yline(ax, 0, 'r--', 'LineWidth', 2); for yl = -200:100:200, yline(ax, yl, 'k:', 'LineWidth', 1); end
    ylim(ax, [-200 200]); set(ax, 'FontSize', FS.tick, 'LineWidth', 1.5, 'Box', 'on', 'YTick', -200:100:200);
    if c == 1, ylabel(ax, 'Seismic depth - thermal LAB (km)', 'FontSize', FS.label); else, set(ax, 'YTickLabel', []); end
    title(ax, sprintf('(%s) %s', lbl(c), C_NAMES{c}), 'FontSize', FS.title, 'FontWeight', 'bold', 'Color', PAPER_COLORS{c});
    s = strings(1,4);
    for t = 1:4
        r = d.Residual(d.TectonicType == t);
        if isempty(r), s(t) = "-"; else, s(t) = sprintf('%.0f [%.0f, %.0f] (%d)', median(r), prctile(r,25), prctile(r,75), numel(r)); end
    end
    fprintf('%s: %s\n', C_NAMES{c}, strjoin(s, ' / '));
end
out_dir = '../../Figures/SI_Discontinuities'; if ~isfolder(out_dir), mkdir(out_dir); end
exportgraphics(fig, fullfile(out_dir, 'SupFig10_DepthMinusLAB.png'), 'Resolution', 200);
disp('wrote ../../Figures/SI_Discontinuities/SupFig10_DepthMinusLAB.png');
end
