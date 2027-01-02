function C4TwoDepthGroups()
% Supplementary Figure 25: the two groups of the Deep Discontinuity (C4) at five clusters (CAM22).
% C4a (black) and C4b (purple). (a, b) Denoised Ps receiver functions as in Figure 3b-e, in the order of the C4
% record section, shown separately for each group. (c) Discontinuity depth against the CAM22 thermal LAB, with
% marginal distributions, as in Figure 3f,g; red dashed line, 1:1. (d) Locations of C4a (filled) and C4b (open)
% stations on the tectonic regionalization of Figure 4. (e, g) Stations in each tectonic setting, as in
% Figure 4d-g (SC, super-cratons; CM, craton margins; YC, young continents; AM&R, active margins and ridges).
% (f, h) Discontinuity depth minus CAM22 thermal LAB, by setting; red dashed line, zero.
%
% The split. C4 is the class of the CAM-22 GMM at k = 4; at k = 5 it divides into C4a (GMM k = 5 label 4, the
% deeper stations) and C4b (label 1, the shallower ones).
%
% Inputs
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv           station metadata
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv  GMM k = 4 and k = 5, settings
%   ../../Data/MachineLearningData/RFs/sequenced_cluster1.mat                                 the C4 record section
%   ../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc    Priestley et al. (2024); 'thickness' is the thermal LAB
%   ../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d   Schaeffer & Lebedev (2015)
%   ../../Data/maskocean.mat
%   ../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp        Natural Earth
%   ../../Data/global_tectonics/plates&provinces/shp/plate_boundaries.shp         Global Tectonics
%   ../../Data/GeologicalData/PearsonCratons/*.kml
%   ../../Data/m_map; ../Fig3/jbfill.m
% Output
%   ../../Figures/SI_Clustering/SupFig25_C4TwoDepthGroups.png
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "C4TwoDepthGroups"   (about 3 min)
% Prints the size, depth and setting composition of each group, and the offset of the discontinuity from the LAB.
addpath('../../Data/m_map'); addpath('../Fig3');      % jbfill
close all;
%% data (as Figure 4)
S1 = shaperead('../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp');
res_dir = '../../Data/MachineLearningData/rf_global_clustering/results'; meta_dir = '../../Data/MachineLearningData/rf_global_clustering/data';
M = readtable(fullfile(meta_dir, 'Data_Global_R1Meta.csv')); ML = readtable(fullfile(res_dir, 'clustered_data_Neg_CAM22.csv'));
D = M; D.GMM_k4 = ML.GMM_k4; D.GMM_k5 = ML.GMM_k5; D.TectonicType = ML.TectonicType; D.Neg_Depth = ML.Neg_Depth; D.Station = string(ML.StationName);
assert(all(string(M.StationName) == D.Station), 'meta/ML station order differs');
CAMF = '../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc'; ci = ncinfo(CAMF); cv = {ci.Variables.Name};
lo = ncread(CAMF, cv{contains(cv,'lon','IgnoreCase',true)}); la = ncread(CAMF, cv{contains(cv,'lat','IgnoreCase',true)}); g = ncread(CAMF, 'thickness');
[LO, LA] = ndgrid(lo, la); LO(LO > 180) = LO(LO > 180) - 360;
F = scatteredInterpolant(double(LO(:)), double(LA(:)), double(g(:)), 'linear', 'none');
D.LAB = F(D.Longitude, D.Latitude); D.Residual = D.Neg_Depth - D.LAB;
D.TectonicType(D.TectonicType == 5) = 2; D.TectonicType(D.TectonicType == 6) = 3;       % merges as Figure 4
TecRegn = load("../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d");
FT = scatteredInterpolant(TecRegn(:,1), TecRegn(:,2), TecRegn(:,3), 'nearest', 'none');
% Standard 0.1-degree global grid, aligned with maskocean.
[xq, yq] = meshgrid(-180:0.1:180, -90:0.1:90);
TR = FT(xq, yq); TR(load('../../Data/maskocean.mat').maskocean) = NaN; TR(TR == 5) = 2; TR(TR == 6) = 3;
%% sub-populations: C4 (k4 = 1) split by k5 (CAM22): k5 = 4 -> C4a (deep), k5 = 1 -> C4b
isC4 = D.GMM_k4 == 1; sub = strings(height(D),1); sub(isC4 & D.GMM_k5 == 4) = "C4a"; sub(isC4 & D.GMM_k5 == 1) = "C4b";
other = isC4 & sub == ""; D.sub = sub;
cA = [0 0 0]; cB = [0.55 0.25 0.70]; TEC = {'SC','CM','YC','AM&R'};
cmapTec = [0 0 0; 0.502 0.502 0.502; 1 0.85 0.3; 1 0.55 0.05];
P = @(varargin) fprintf(varargin{:});
P('C4 (k4 = 1, CAM22): %d stations; C4a (k5 = 4) %d, C4b (k5 = 1) %d, other k5 %d\n', sum(isC4), sum(sub=="C4a"), sum(sub=="C4b"), sum(other));
for s = ["C4a","C4b"]
    m = sub == s; r = D.Residual(m); c = histcounts(D.TectonicType(m), 0.5:1:4.5);
    P('%s: n %d; depth median %.0f [IQR %.0f-%.0f] km; CAM22 LAB median %.0f km; seismic - LAB median %+.0f km, |res| <= 50 km: %d/%d\n', ...
        s, sum(m), median(D.Neg_Depth(m)), quantile(D.Neg_Depth(m), 0.25), quantile(D.Neg_Depth(m), 0.75), median(D.LAB(m),'omitnan'), ...
        median(r,'omitnan'), sum(abs(r) <= 50), sum(~isnan(r)));
    P('   tectonic: %s (%s%%)\n', strjoin(compose('%s %d', string(TEC'), c'), ', '), strjoin(compose('%.0f', 100*c'/sum(c)), '/'));
    for t = 1:4, mt = m & D.TectonicType == t; if any(mt), P('     %-4s seismic - LAB median %+.0f km (n %d)\n', TEC{t}, median(D.Residual(mt),'omitnan'), sum(mt)); end, end
end
%% figure
CFG.font_tick = 14; CFG.font_label = 16; CFG.font_title = 16; CFG.font_ax_tick = 12; CFG.font_ax_label = 14; CFG.font_bar_pct = 12; CFG.line_width_ax = 1.5;
f = figure('Position', [50 50 1700 1050], 'Color', 'w', 'Visible', 'off');
% (a, b) record sections, split from the sequenced C4 matrix (sequence order kept)
W = load('../../Data/MachineLearningData/RFs/sequenced_cluster1.mat'); fn = fieldnames(W); nmf = fn{startsWith(fn, 'station_names')};
nm = string(W.(nmf)); [~, ix] = ismember(nm, D.Station); assert(all(ix > 0), 'unmatched station in sequenced_cluster1');
sa = D.sub(ix) == "C4a"; sb = D.sub(ix) == "C4b";
P('sequenced C4 matrix: %d traces; C4a %d, C4b %d\n', numel(nm), sum(sa), sum(sb));
y1 = 0.56; h1 = 0.36;
plotwaveforms_sub(axes('Position', [0.05 y1 0.25 h1]), W.rf_matrix_sorted(sa,:), W.time_vector, cA, sprintf('C4a (n = %d)', sum(sa)), true, true, true, CFG);
plotwaveforms_sub(axes('Position', [0.33 y1 0.25 h1]), W.rf_matrix_sorted(sb,:), W.time_vector, cB, sprintf('C4b (n = %d)', sum(sb)), true, true, false, CFG);
annotation(f, 'textbox', [0.05 y1+0.005 0.04 0.04], 'String', '(a)', 'EdgeColor', 'none', 'FontSize', CFG.font_title, 'FontWeight', 'bold');
annotation(f, 'textbox', [0.33 y1+0.005 0.04 0.04], 'String', '(b)', 'EdgeColor', 'none', 'FontSize', CFG.font_title, 'FontWeight', 'bold');
% (c) depth vs thermal LAB (Figure 3g template)
px = 0.64; wm = 0.17; mainA = axes('Position', [px y1 wm h1]); topA = axes('Position', [px y1+h1+0.01 wm 0.05]);
rightA = axes('Position', [px+wm+0.005 y1 0.025 h1]);
idx = {find(D.sub == "C4a"), find(D.sub == "C4b")};
plotjointkde(mainA, topA, rightA, D.LAB, D.Neg_Depth, idx, {cA, cB}, [1 2], true, true, true, CFG, 'Thermal LAB, CAM22 (km)');
set(mainA, 'YTickLabelMode', 'auto'); ylabel(mainA, 'Discontinuity depth (km)', 'FontSize', CFG.font_label, 'FontWeight', 'bold');
annotation(f, 'textbox', [px y1+0.005 0.04 0.04], 'String', '(c)', 'EdgeColor', 'none', 'FontSize', CFG.font_title, 'FontWeight', 'bold');
% (d) map: regionalization (Figure 4 colours) with C4a filled / C4b open diamonds
axM = axes('Position', [0.03 0.07 0.50 0.40]); m_proj('robinson', 'long', [-180 180]); hold(axM, 'on');
m_pcolor(xq, yq, TR); shading flat; for ic = 1:numel(S1), m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 0.5); end
plot_plate_boundaries(); plot_pearson_cratons(0.8);
mb = D.sub == "C4b"; ma = D.sub == "C4a";
m_scatter(D.Longitude(mb), D.Latitude(mb), 28, 'd', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', cB, 'LineWidth', 1.2);
m_scatter(D.Longitude(ma), D.Latitude(ma), 34, 'd', 'MarkerFaceColor', cA, 'MarkerEdgeColor', 'w', 'LineWidth', 0.6);
colormap(axM, cmapTec); caxis(axM, [1 5]); m_grid('linestyle', 'none', 'ytick', [], 'xtick', [], 'box', 'on', 'backcolor', 'w');
annotation(f, 'textbox', [0.03 0.42 0.04 0.04], 'String', '(d)', 'EdgeColor', 'none', 'FontSize', CFG.font_title, 'FontWeight', 'bold');
cb = colorbar(axM, 'southoutside'); cb.Ticks = 1.5:1:4.5; cb.TickLabels = TEC; cb.FontSize = CFG.font_ax_tick;
cb.Label.String = 'Regionalization (SL2013sv)'; cb.Label.FontSize = CFG.font_ax_label;
% (e-h) counts and seismic - LAB by tectonic type (Figure 4 template), C4a | C4b
G = {"C4a", "C4b"}; col = {cA, cB}; xs = [0.60 0.79]; wc = 0.17; lab = {'(e)','(f)'; '(g)','(h)'};
mx = 0; for k = 1:2, mx = max(mx, max(histcounts(D.TectonicType(D.sub == G{k}), 0.5:1:4.5))); end; ymax = 1.2*mx;
for k = 1:2
    m = D.sub == G{k};
    axB = axes('Position', [xs(k) 0.36 wc 0.12]); hold(axB, 'on'); c = histcounts(D.TectonicType(m), 0.5:1:4.5);
    for t = 1:4
        bar(axB, t, c(t), 'FaceColor', cmapTec(t,:), 'EdgeColor', 'k', 'LineWidth', 1.2);
        if c(t) > 0, text(axB, t, c(t) + 0.06*ymax, sprintf('%.0f%%', 100*c(t)/sum(c)), 'HorizontalAlignment', 'center', 'FontSize', CFG.font_bar_pct); end
    end
    xlim(axB, [0.5 4.5]); ylim(axB, [0 ymax]); set(axB, 'XTick', [], 'FontSize', CFG.font_ax_tick, 'LineWidth', CFG.line_width_ax); box(axB, 'on');
    if k == 1, ylabel(axB, 'Count', 'FontWeight', 'bold', 'FontSize', CFG.font_ax_label); else, set(axB, 'YTickLabel', []); end
    title(axB, sprintf('%s (n = %d)', G{k}, sum(m)), 'FontSize', CFG.font_title, 'Color', col{k});
    text(axB, 0.96, 0.85, lab{k,1}, 'Units', 'normalized', 'HorizontalAlignment', 'right', 'FontSize', CFG.font_title, 'FontWeight', 'bold');
    axX = axes('Position', [xs(k) 0.08 wc 0.26]); hold(axX, 'on');
    ok = m & ~isnan(D.Residual) & D.TectonicType >= 1 & D.TectonicType <= 4;
    ct = categorical(D.TectonicType(ok), 1:4, TEC);
    bc = boxchart(axX, ct, D.Residual(ok), 'GroupByColor', ct, 'MarkerStyle', 'o', 'BoxWidth', 0.7);
    for t = 1:numel(bc)
        bc(t).BoxFaceColor = cmapTec(t,:); bc(t).BoxFaceAlpha = 1; bc(t).BoxEdgeColor = 'k'; bc(t).BoxMedianLineColor = 'k';
        bc(t).WhiskerLineColor = 'k'; bc(t).MarkerColor = cmapTec(t,:); bc(t).MarkerSize = 4; bc(t).LineWidth = 1.2;
    end
    yline(axX, 0, 'r--', 'LineWidth', 2); for yl = -100:100:200, yline(axX, yl, 'k:', 'LineWidth', 1); end
    ylim(axX, [-150 250]); set(axX, 'FontSize', CFG.font_ax_tick, 'LineWidth', CFG.line_width_ax); xtickangle(axX, 45); box(axX, 'on');
    if k == 1, ylabel(axX, 'Seismic - LAB (km)', 'FontWeight', 'bold', 'FontSize', CFG.font_ax_label); else, set(axX, 'YTickLabel', []); end
    text(axX, 0.96, 0.93, lab{k,2}, 'Units', 'normalized', 'HorizontalAlignment', 'right', 'FontSize', CFG.font_title, 'FontWeight', 'bold');
end
out_dir = '../../Figures/SI_Clustering'; if ~isfolder(out_dir), mkdir(out_dir); end
exportgraphics(f, fullfile(out_dir, 'SupFig25_C4TwoDepthGroups.png'), 'Resolution', 300);
disp('wrote ../../Figures/SI_Clustering/SupFig25_C4TwoDepthGroups.png');
for s = ["C4a","C4b"], for t = 1:4
    m = D.sub == s & D.TectonicType == t & ~isnan(D.Residual);
    P('%s %-4s on LAB (|res|<=50) %d, below (res>50) %d, above (res<-50) %d\n', s, TEC{t}, sum(m & abs(D.Residual)<=50), sum(m & D.Residual>50), sum(m & D.Residual<-50));
end, end
close(f);
end

function plotwaveforms_sub(ax_handle, RFs, t, color_theme, title_str, show_depth_labels, show_yticklabels, show_ylabel, CFG)
% plotwaveforms of Figure3_WaveformsKDE.m, taking the RF matrix directly (subset of a sequenced cluster)
axes(ax_handle); hold on;
for ii = 1:size(RFs,1)
    trace = RFs(ii,:) - mean(RFs(ii,:)); trace_norm = trace/max(abs(trace));
    zeroLine = ii*ones(size(t)); yvals = trace_norm + ii; neg = trace_norm < 0; pos = trace_norm > 0;
    jbfill(t(pos), yvals(pos), zeroLine(pos), [0 0 1], 'none', 1, 1.0);
    jbfill(t(neg), yvals(neg), zeroLine(neg), [1 0 0], 'none', 1, 1.0);
end
ylim([0 size(RFs,1)]); xlim([6 max(t)]); xticks([6, 10:5:30]); xticklabels([60, 100:50:300]);
if show_ylabel, ylabel('Station Index', 'FontSize', CFG.font_label, 'FontWeight', 'bold'); end
if ~show_yticklabels, set(ax_handle, 'YTickLabel', []); end
if show_depth_labels, xlabel('Depth (km)', 'FontSize', CFG.font_label, 'FontWeight', 'bold'); else, set(ax_handle, 'XTickLabel', []); end
title(title_str, 'FontSize', CFG.font_title, 'FontWeight', 'bold', 'Color', color_theme); box on;
set(gca, 'linewidth', 2, 'fontsize', CFG.font_tick, 'XMinorTick', 'on', 'YMinorTick', 'on', 'YAxisLocation', 'right', 'XColor', color_theme, 'YColor', color_theme);
a = gca; a.XAxis.TickLabelColor = [0 0 0]; a.YAxis.TickLabelColor = [0 0 0]; a.XAxis.Label.Color = [0 0 0]; a.YAxis.Label.Color = [0 0 0];
camroll(270);
end

% ===== copies from PlotScripts/Final (Figure3_WaveformsKDE.m: plotjointkde; Figure4_ClassMaps.m: plates, cratons) =====
function plotjointkde(main_ax, top_ax, right_ax, x_all, y_all, c_indices, c_colors, cluster_ids, show_xlabel, hist_on_top, show_xticklabels, CFG, LABEL_X_SCATTER)
    % Plot 1:1 reference line on main axis
    hold(main_ax, 'on');
    plot(main_ax, [10 300], [10 300], 'r--', 'LineWidth', 1.5);
    
    hold(top_ax, 'on');
    hold(right_ax, 'on');
    
    max_density_x = 0;
    max_density_y = 0;
    
    for cluster_id = cluster_ids
        x_data = x_all(c_indices{cluster_id});
        y_data = y_all(c_indices{cluster_id});
        
        valid = ~isnan(x_data) & ~isnan(y_data);
        x_data = x_data(valid);
        y_data = y_data(valid);
        
        if length(x_data) < 5, continue; end
        
        % 1. Plot Scatter on main axis with 2D KDE density
        try
            f_density = ksdensity([x_data, y_data], [x_data, y_data]);
            f_norm = (f_density - min(f_density)) / (max(f_density) - min(f_density) + eps);
            f_norm = 0.2 + 0.8 * f_norm; 
            C_rgb = (1 - f_norm) * [0.9 0.9 0.9] + f_norm * c_colors{cluster_id};
            scatter(main_ax, x_data, y_data, 15, C_rgb, 'filled', 'MarkerFaceAlpha', 0.7, 'MarkerEdgeColor', 'none');
        catch
            scatter(main_ax, x_data, y_data, 15, c_colors{cluster_id}, 'filled', 'MarkerFaceAlpha', 0.5, 'MarkerEdgeColor', 'none');
        end
        
        % 2. Plot 1D Marginals on top/bottom axis
        [f_x, xi_x] = ksdensity(x_data, 'Support', [0, 400]);
        fill(top_ax, xi_x, f_x, c_colors{cluster_id}, 'EdgeColor', 'none', 'FaceAlpha', 0.5);
        plot(top_ax, xi_x, f_x, '-', 'Color', c_colors{cluster_id}, 'LineWidth', 1.5);
        max_density_x = max(max_density_x, max(f_x));
        
        % 3. Plot 1D Marginals on right axis
        [f_y, xi_y] = ksdensity(y_data, 'Support', [0, 400]);
        fill(right_ax, f_y, xi_y, c_colors{cluster_id}, 'EdgeColor', 'none', 'FaceAlpha', 0.5);
        plot(right_ax, f_y, xi_y, '-', 'Color', c_colors{cluster_id}, 'LineWidth', 1.5);
        max_density_y = max(max_density_y, max(f_y));
    end
    
    % Style main axis
    xlim(main_ax, [10 300]);
    ylim(main_ax, [10 300]);
    box(main_ax, 'on');
    grid(main_ax, 'on');
    
    if show_xlabel
        xlabel(main_ax, LABEL_X_SCATTER, 'FontSize', CFG.font_label, 'FontWeight', 'bold');
    else
        xlabel(main_ax, '');
    end
    ylabel(main_ax, ''); % Omit Y-label
    
    % Flip Y-axis so depth increases downward (matching the waveforms)
    set(main_ax, 'YDir', 'reverse');
    
    % Force X-axis to the bottom explicitly
    set(main_ax, 'XAxisLocation', 'bottom');
    
    % Hide Y-tick labels on the rightmost panels (scatter plots)
    set(main_ax, 'YTickLabel', []);
    
    if ~show_xticklabels
        set(main_ax, 'XTickLabel', []);
    end
    
    set(main_ax, 'linewidth', 1.5, 'fontsize', CFG.font_tick);
    
    % Style top/bottom marginal axis
    xlim(top_ax, [10 300]);
    if max_density_x > 0
        ylim(top_ax, [0 max_density_x * 1.1]);
    end
    
    % If histogram is on bottom, we can invert its Y-axis so it plots downwards
    if ~hist_on_top
        set(top_ax, 'YDir', 'reverse');
    end
    axis(top_ax, 'off');
    
    % Style right marginal axis
    ylim(right_ax, [10 300]);
    if max_density_y > 0
        xlim(right_ax, [0 max_density_y * 1.1]);
    end
    set(right_ax, 'YDir', 'reverse');
    axis(right_ax, 'off');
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
