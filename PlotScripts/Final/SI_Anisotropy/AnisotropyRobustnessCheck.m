% AnisotropyRobustnessCheck.m
%
% Supplementary Fig. 29, "Robustness check using an alternative regional anisotropy model": the same
% discontinuity-anisotropy comparison for North America using two anisotropy models, 3DLGL-TPESv (2022) and the
% older regional model SAWum-NA2 (2011).
%   Each column: the LVD stations on the SL2013sv tectonic regionalization with the four transects A-D, the HVD
%   stations below (transects dashed), and the dphi/dz section along each transect from 50 to 325 km. Circles are
%   discontinuities: red LVD, blue HVD; filled where the discontinuity is matched to a gradient peak, open where it
%   is not (drawn for SAWum-NA2 only, as in the submitted figure). Squares along the top give the regionalization
%   at each station.
%
% Inputs
%   ../../Data/Anisotropy/3DLGL-TPESv-depth.v2022-11.r0.0.nc     global anisotropy model (fast-axis azimuth 'az')
%   ../../Data/Anisotropy/SAWUMNA2_kmps.nc                       SAWum-NA2, Yuan and Romanowicz (2011), IRIS EMC
%   ../../Data/Anisotropy/Data_Global_RF_AnisGradient.csv        stations: depths, category, matched gradients
%   ../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d   Schaeffer & Lebedev (2015)
%   ../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp        Natural Earth
%   ../../Data/m_map, ../../Data/slanCM, and projection.m in this folder
% Output
%   ../../Figures/SI_Anisotropy/SupFig29_AnisotropyRobustnessCheck.pdf (+ .png)
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "AnisotropyRobustnessCheck"
% Runtime: about 7 minutes, most of it the 3-D interpolation of the two models.

clear; close all;
set(groot, 'defaultAxesFontName', 'Arial', 'defaultTextFontName', 'Arial', 'defaultLegendFontName', 'Arial');
addpath('../../Data/m_map');
addpath('../../Data/slanCM');

dataDir = fullfile('..', '..', 'Data');
outDir  = fullfile('..', '..', 'Figures', 'SI_Anisotropy');
if ~exist(outDir, 'dir'), mkdir(outDir); end

%% Inputs
S1 = shaperead(fullfile(dataDir, 'ContinentCoastlines', 'ne_110m_coastline', 'ne_110m_coastline.shp'));
Data_Global_RF = readtable(fullfile(dataDir, 'Anisotropy', 'Data_Global_RF_AnisGradient.csv'));
TecRegn = load(fullfile(dataDir, 'TectonicRegionalization', 'SL2013sv_TectRegn_2d', 'SL2013sv_Cluster_2d'));

% 3DLGL-TPESv
AniModelfile = fullfile(dataDir, 'Anisotropy', '3DLGL-TPESv-depth.v2022-11.r0.0.nc');
longrid = ncread(AniModelfile, 'longitude'); latgrid = ncread(AniModelfile, 'latitude');
depth = ncread(AniModelfile, 'depth'); DirFastAxis = ncread(AniModelfile, 'az');
longridinterp = min(longrid):0.5:max(longrid); latgridinterp = min(latgrid):0.5:max(latgrid);
imaxModdep = find(depth == 325);
depthwino = depth(1:imaxModdep);
depthwin = depthwino(1):10:depthwino(end);
DirFastAxis_win = DirFastAxis(:, :, 1:imaxModdep);

% SAWum-NA2 (longitudes come as 220-314 east, wrapped here to -180..180)
AniModelfileYuan = fullfile(dataDir, 'Anisotropy', 'SAWUMNA2_kmps.nc');
longrid2 = ncread(AniModelfileYuan, 'longitude'); latgrid2 = ncread(AniModelfileYuan, 'latitude');
longrid2 = wrapTo180(longrid2);
longridinterp2 = min(longrid2):0.5:max(longrid2); latgridinterp2 = min(latgrid2):0.5:max(latgrid2);
depth2 = ncread(AniModelfileYuan, 'depth'); DirFastAxis2 = ncread(AniModelfileYuan, 'az');
iModdep2 = find(depth2 <= 330);
depthwin2 = depth2(iModdep2);
DirFastAxis_win2 = DirFastAxis2(:, :, iModdep2);

[yqo, xqo, zqo] = meshgrid(latgrid, longrid, depthwino);            % pages are transposed
xqo = double(xqo); yqo = double(yqo); zqo = double(zqo);
[yq, xq, zq] = meshgrid(latgridinterp, longridinterp, depthwin);
xq = double(xq); yq = double(yq); zq = double(zq);
[yq02, xq02, zq02] = meshgrid(latgrid2, longrid2, depthwin2);
xq02 = double(xq02); yq02 = double(yq02); zq02 = double(zq02);

%% Interpolated regionalization and depth gradient of the fast-axis direction
F_TecReg = scatteredInterpolant(TecRegn(:, 1), TecRegn(:, 2), TecRegn(:, 3), 'linear', 'none');
F_Az = scatteredInterpolant(xqo(:), yqo(:), zqo(:), DirFastAxis_win(:), 'linear', 'none');
TecRegMap = F_TecReg(xq(:, :, 1), yq(:, :, 1));

AsMap_dgradient = diff(F_Az(xq, yq, zq), 1, 3) ./ diff(zq, 1, 3);
xqgrad = xq(:, :, 2:end); yqgrad = yq(:, :, 2:end); zqgrad = zq(:, :, 2:end);
F_AzGrad = scatteredInterpolant(xqgrad(:), yqgrad(:), zqgrad(:), AsMap_dgradient(:), 'linear', 'none');
depthgrad = depthwin(2:end);

AsMap_dgradient02 = diff(DirFastAxis_win2, 1, 3) ./ diff(zq02, 1, 3);
xqgrad02 = xq02(:, :, 2:end); yqgrad02 = yq02(:, :, 2:end); zqgrad02 = zq02(:, :, 2:end);
F_AzGrad02 = scatteredInterpolant(xqgrad02(:), yqgrad02(:), zqgrad02(:), AsMap_dgradient02(:), 'linear', 'none');
depthgrad2 = depthwin2(2:end);

%% North American stations, and the SAWum-NA2 gradient at each
iNA = string(Data_Global_RF.Continent) == "north america";
Data_Global_RF_Ans = Data_Global_RF(iNA, :);
stalon = Data_Global_RF_Ans.Longitude; stalat = Data_Global_RF_Ans.Latitude;

Anisot_SAWUMNA2_LVD = NaN(height(Data_Global_RF_Ans), 1);
Anisot_SAWUMNA2_HVD = NaN(height(Data_Global_RF_Ans), 1);
for iRF = 1:height(Data_Global_RF_Ans)
    [ixks, ~] = dsearchn(longrid2, stalon(iRF));
    [iyks, ~] = dsearchn(latgrid2, stalat(iRF));
    [Ndiff, iNDepth] = min(abs(depthwin2 - Data_Global_RF_Ans.Neg_Depth(iRF)));
    [Pdiff, iPDepth] = min(abs(depthwin2 - Data_Global_RF_Ans.Pos_Depth(iRF)));
    if Ndiff < 10
        Anisot_SAWUMNA2_LVD(iRF) = AsMap_dgradient02(ixks, iyks, iNDepth);
    end
    if Pdiff < 10
        Anisot_SAWUMNA2_HVD(iRF) = AsMap_dgradient02(ixks, iyks, iPDepth);
    end
end
Data_Global_RF_Ans.Anisot_SAWUMNA2_LVD = Anisot_SAWUMNA2_LVD;
Data_Global_RF_Ans.Anisot_SAWUMNA2_HVD = Anisot_SAWUMNA2_HVD;

%% Discontinuities with and without a matched gradient
Category = string(Data_Global_RF_Ans.Category);
isLVD = Category == "LVD";
isVL = ismember(Category, ["LVL", "HVL"]);
matchedLVD = ~isnan(Data_Global_RF_Ans.depth_AsGradient_matchd_LVD);
matchedHVD = ~isnan(Data_Global_RF_Ans.depth_AsGradient_matchd_HVD);

Data_Global_RF_AnsLVD      = Data_Global_RF_Ans(matchedLVD & isLVD, :);
Data_Global_RF_noAnsLVD    = Data_Global_RF_Ans(~matchedLVD & isLVD, :);
Data_Global_RF_AnsVL_LVD   = Data_Global_RF_Ans(matchedLVD & isVL, :);
Data_Global_RF_noAnsVL_LVD = Data_Global_RF_Ans(~matchedLVD & isVL, :);
Data_Global_RF_AnsVL_HVD   = Data_Global_RF_Ans(matchedHVD & isVL, :);
Data_Global_RF_noAnsVL_HVD = Data_Global_RF_Ans(~matchedHVD & isVL, :);

%% The four transects
Refsphere = referenceSphere('Earth'); methline = 'rh';
RegionsCoord = [-130 -50 30 70];
transects = [-125 -85 69 32; -120 -80 69 32; -70 -115 58 55; -70 -115 45 36];
transectsLabel = ["A", "B", "C", "D"];
npoints = 100;

AllTransRFdata = struct([]); AllRFtransProj = struct([]); AllRFtransMod = struct([]); AllRFtransMod2 = struct([]);
indRF = Data_Global_RF_Ans.Longitude > RegionsCoord(1) & Data_Global_RF_Ans.Longitude < RegionsCoord(2) & ...
        Data_Global_RF_Ans.Latitude > RegionsCoord(3) & Data_Global_RF_Ans.Latitude < RegionsCoord(4);
RFinRegion = Data_Global_RF_Ans(indRF, :);

for it_s = 1:size(transects, 1)
    Coord_transect = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                            transects(it_s, 2), Refsphere, 'degrees', npoints);
    Coord_transect = flip(Coord_transect, 2);

    [Ksrn, Ksrdist] = dsearchn([RFinRegion.Longitude RFinRegion.Latitude], Coord_transect);
    Ksrn = unique(Ksrn(Ksrdist < 2));
    RFtransect = RFinRegion(Ksrn, :);
    AllTransRFdata(it_s).RFdata = RFtransect;
    RFtransProj = zeros(height(RFtransect), 2);
    for itRF = 1:height(RFtransect)
        RFtransProj(itRF, :) = projection(transects(it_s, 1), transects(it_s, 2), transects(it_s, 3), ...
            transects(it_s, 4), RFtransect.Longitude(itRF), RFtransect.Latitude(itRF), methline, Refsphere);
    end
    AllRFtransProj(it_s).RFtransProjLon = RFtransProj(:, 1);
    AllRFtransProj(it_s).RFtransProjLat = RFtransProj(:, 2);

    longtransect = min(transects(it_s, 1:2)):0.05:max(transects(it_s, 1:2));
    lattransect  = min(transects(it_s, 3:4)):0.05:max(transects(it_s, 3:4));

    % Profile grid and projections, 3DLGL-TPESv
    [yqtrans, xqtrans, zqtrans] = meshgrid(lattransect, longtransect, depthwin);
    xqtrans = double(xqtrans); yqtrans = double(yqtrans); zqtrans = double(zqtrans);
    ks_trans = dsearchn([xqtrans(:), yqtrans(:)], Coord_transect);
    ixkst = dsearchn(longtransect', xqtrans(ks_trans));
    iykst = dsearchn(lattransect', yqtrans(ks_trans));
    AllRFtransProj(it_s).ipkst = dsearchn([xqtrans(ks_trans) yqtrans(ks_trans)], RFtransProj);
    AzGrad_transarea = F_AzGrad(xqtrans(:, :, 2:end), yqtrans(:, :, 2:end), zqtrans(:, :, 2:end));
    TecRegMap_transarea = F_TecReg(xqtrans(:, :, 1), yqtrans(:, :, 1));
    AzGrad_trans_3D = AzGrad_transarea(ixkst, iykst, :);
    TecRegMap_trans_top = TecRegMap_transarea(ixkst, iykst, :);
    AzGrad_trans_2D = zeros(length(depthgrad), npoints); TecRegMap_line = zeros(1, npoints);
    for icol = 1:npoints
        AzGrad_trans_2D(:, icol) = AzGrad_trans_3D(icol, icol, 1:length(depthgrad));
        TecRegMap_line(icol) = TecRegMap_trans_top(icol, icol);
    end
    AllRFtransMod(it_s).AzGrad_trans_2D = AzGrad_trans_2D;
    AllRFtransMod(it_s).TecRegMap_line = TecRegMap_line;

    % Profile grid and projections, SAWum-NA2
    [yqtrans2, xqtrans2, zqtrans2] = meshgrid(lattransect, longtransect, depthwin2);
    xqtrans2 = double(xqtrans2); yqtrans2 = double(yqtrans2); zqtrans2 = double(zqtrans2);
    ks_trans2 = dsearchn([xqtrans2(:), yqtrans2(:)], Coord_transect);
    ixkst2 = dsearchn(longtransect', xqtrans2(ks_trans2));
    iykst2 = dsearchn(lattransect', yqtrans2(ks_trans2));
    AllRFtransProj(it_s).ipkst2 = dsearchn([xqtrans2(ks_trans2) yqtrans2(ks_trans2)], RFtransProj);
    AzGrad_transarea2 = F_AzGrad02(xqtrans2(:, :, 2:end), yqtrans2(:, :, 2:end), zqtrans2(:, :, 2:end));
    TecRegMap_transarea2 = F_TecReg(xqtrans2(:, :, 1), yqtrans2(:, :, 1));
    AzGrad_trans_3D2 = AzGrad_transarea2(ixkst2, iykst2, :);
    TecRegMap_trans_top2 = TecRegMap_transarea2(ixkst2, iykst2, :);
    AzGrad_trans_2D2 = zeros(length(depthgrad2), npoints); TecRegMap_line2 = zeros(1, npoints);
    for icol = 1:npoints
        AzGrad_trans_2D2(:, icol) = AzGrad_trans_3D2(icol, icol, 1:length(depthgrad2));
        TecRegMap_line2(icol) = TecRegMap_trans_top2(icol, icol);
    end
    AllRFtransMod2(it_s).AzGrad_trans_2D = AzGrad_trans_2D2;
    AllRFtransMod2(it_s).TecRegMap_line = TecRegMap_line2;
end

%% Colours
minAsG = -20; maxAsG = 20;
cmapAsG = slanCM('vanimo', 20);
cmapAsG(10, :) = [1 1 1];
cmapAsG(11, :) = [1 1 1];
szcmapAsG = size(cmapAsG, 1);

minTec = 0; maxTec = 6;
cmapTec = flipud(slanCM('hawaii', 6));
cmapTec(1, :) = [1 1 1];
cmapTec(2, :) = [0.5020 0.5020 0.5020];
cmapTec(3, :) = [0.8196 0.7804 0.7216];
cmapTec(4, :) = [0.8000 0.8000 0.8000];
cmapTec(5, :) = [1 1 1];
cmapTec(6, :) = [1 1 1];
cmapGrad = slanCM('vanimo');
Tecticks = 0:6;

psz = 100;
fs = 25;

fig = figure('Color', 'w', 'Units', 'pixels', 'Position', [50 50 1896 2153]);

%% Maps: LVD and HVD stations for each model
mapPos = {[0.089 0.693 0.352 0.280], [0.052 0.526 0.260 0.207], ...
          [0.638 0.694 0.351 0.279], [0.609 0.526 0.260 0.207]};
for iModel = 1:2
    axLVD = axes(fig, 'Position', mapPos{2 * iModel - 1});
    m_proj('miller', 'lat', [10 70], 'lon', [-135 -52]); hold(axLVD, 'on');
    m_pcolor(xq(:, :, 1), yq(:, :, 1), TecRegMap);
    for ic = 1:length(S1)
        m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 1);
    end
    if iModel == 1
        % 3DLGL-TPESv: open symbols where no gradient is matched, filled where one is
        m_scatter(Data_Global_RF_noAnsLVD.Longitude, Data_Global_RF_noAnsLVD.Latitude, psz - 30, ...
                  'Marker', 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 1);
        for i = 1:height(Data_Global_RF_noAnsVL_LVD)
            marker = 's';
            if string(Data_Global_RF_noAnsVL_LVD.Category(i)) == "HVL", marker = 'v'; end
            m_scatter(Data_Global_RF_noAnsVL_LVD.Longitude(i), Data_Global_RF_noAnsVL_LVD.Latitude(i), psz - 10, ...
                      'Marker', marker, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 1);
        end
        for i = 1:height(Data_Global_RF_AnsLVD)
            rgb = cmapAsG(round((Data_Global_RF_AnsLVD.AsGradient_matchd_LVD(i) - minAsG) / ...
                                (maxAsG - minAsG) * (szcmapAsG - 1)) + 1, :);
            m_scatter(Data_Global_RF_AnsLVD.Longitude(i), Data_Global_RF_AnsLVD.Latitude(i), psz - 10, ...
                      'Marker', 'o', 'MarkerFaceColor', rgb, 'MarkerEdgeColor', 'k', 'LineWidth', 2);
        end
        for i = 1:height(Data_Global_RF_AnsVL_LVD)
            rgb = cmapAsG(round((Data_Global_RF_AnsVL_LVD.AsGradient_matchd_LVD(i) - minAsG) / ...
                                (maxAsG - minAsG) * (szcmapAsG - 1)) + 1, :);
            marker = 's';
            if string(Data_Global_RF_AnsVL_LVD.Category(i)) == "HVL", marker = 'v'; end
            m_scatter(Data_Global_RF_AnsVL_LVD.Longitude(i), Data_Global_RF_AnsVL_LVD.Latitude(i), psz - 10, ...
                      'Marker', marker, 'MarkerFaceColor', rgb, 'MarkerEdgeColor', 'k', 'LineWidth', 2);
        end
    else
        % SAWum-NA2: every station, filled with the SAWum-NA2 gradient
        sets = {Data_Global_RF_AnsLVD, 'o', 2; Data_Global_RF_AnsVL_LVD, 's', 2; ...
                Data_Global_RF_noAnsLVD, 'o', 1; Data_Global_RF_noAnsVL_LVD, 's', 1};
        for iSet = 1:size(sets, 1)
            T = sets{iSet, 1};
            for i = 1:height(T)
                if string(T.Category(i)) == "HVL", marker = 'v'; else, marker = sets{iSet, 2}; end
                if isnan(T.Anisot_SAWUMNA2_LVD(i))
                    rgb = [1 1 1];
                else
                    rgb = cmapAsG(round((T.Anisot_SAWUMNA2_LVD(i) - minAsG) / (maxAsG - minAsG) * ...
                                        (szcmapAsG - 1)) + 1, :);
                end
                m_scatter(T.Longitude(i), T.Latitude(i), psz - 10, 'Marker', marker, ...
                          'MarkerFaceColor', rgb, 'MarkerEdgeColor', 'k', 'LineWidth', sets{iSet, 3});
            end
        end
    end
    for it_s = 1:size(transects, 1)
        [gclat, gclon] = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                                transects(it_s, 2), Refsphere, 'degrees', npoints);
        m_line(gclon, gclat, 'color', 'k', 'linestyle', '-', 'linewidth', 3);
        m_scatter(transects(it_s, 1:2), transects(it_s, 3:4), 50, 'MarkerFacecolor', 'k', ...
                  'MarkerEdgecolor', 'k', 'linewidth', 3);
        m_text(transects(it_s, 1) - 1, transects(it_s, 3), transectsLabel(it_s), 'color', 'k', 'fontsize', fs, ...
               'VerticalAlignment', 'Bottom', 'HorizontalAlignment', 'right');
    end
    m_grid('linestyle', '-', 'yticklabel', [], 'xticklabel', [], 'tickdir', 'out', 'linewi', 2, ...
           'gridcolor', 'k', 'backcolor', 'w', 'fontsize', fs);
    title('LVD', 'fontweight', 'bold', 'fontsize', fs + 15);
    caxis(axLVD, [minTec maxTec]); colormap(axLVD, cmapTec);

    axHVD = axes(fig, 'Position', mapPos{2 * iModel});
    m_proj('miller', 'lat', [10 70], 'lon', [-135 -52]); hold(axHVD, 'on');
    m_pcolor(xq(:, :, 1), yq(:, :, 1), TecRegMap);
    for ic = 1:length(S1)
        m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 1);
    end
    for i = 1:height(Data_Global_RF_noAnsVL_HVD)
        marker = 's';
        if string(Data_Global_RF_noAnsVL_HVD.Category(i)) == "HVL", marker = 'v'; end
        m_scatter(Data_Global_RF_noAnsVL_HVD.Longitude(i), Data_Global_RF_noAnsVL_HVD.Latitude(i), psz - 30, ...
                  'Marker', marker, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 1);
    end
    for i = 1:height(Data_Global_RF_AnsVL_HVD)
        if iModel == 1
            value = Data_Global_RF_AnsVL_HVD.AsGradient_matchd_HVD(i);
        else
            value = Data_Global_RF_AnsVL_HVD.Anisot_SAWUMNA2_HVD(i);
        end
        if isnan(value)
            rgb = [1 1 1];
        else
            rgb = cmapAsG(round((value - minAsG) / (maxAsG - minAsG) * (szcmapAsG - 1)) + 1, :);
        end
        marker = 's';
        if string(Data_Global_RF_AnsVL_HVD.Category(i)) == "HVL", marker = 'v'; end
        m_scatter(Data_Global_RF_AnsVL_HVD.Longitude(i), Data_Global_RF_AnsVL_HVD.Latitude(i), psz - 30, ...
                  'Marker', marker, 'MarkerFaceColor', rgb, 'MarkerEdgeColor', 'k', 'LineWidth', 2);
    end
    for it_s = 1:size(transects, 1)
        [gclat, gclon] = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                                transects(it_s, 2), Refsphere, 'degrees', npoints);
        m_line(gclon, gclat, 'color', 'k', 'linestyle', '--', 'linewidth', 2);
    end
    m_grid('linestyle', '-', 'tickdir', 'out', 'linewi', 2, 'gridcolor', 'k', 'backcolor', 'w', 'fontsize', fs);
    title('HVD', 'fontweight', 'bold', 'fontsize', fs + 15);
    caxis(axHVD, [minTec maxTec]); colormap(axHVD, cmapTec);
end

%% Colour key of the gradient, between the two columns
gradTickLabels = arrayfun(@num2str, -20:8:20, 'UniformOutput', false);
HorizontalColourBar(fig, [0.32 0.548 0.20 0.012], cmapAsG, [minAsG maxAsG], [minAsG maxAsG], ...
                    -20:8:20, gradTickLabels, '\bf{d\phi/dz}', fs);

%% Column titles and divider
annotation(fig, 'textbox', [0.10 0.470 0.36 0.035], 'String', '3DLGL-TPESv (2022)', 'EdgeColor', 'none', ...
           'FontWeight', 'bold', 'FontSize', fs + 20, 'HorizontalAlignment', 'center', 'Interpreter', 'none');
annotation(fig, 'textbox', [0.60 0.470 0.36 0.035], 'String', 'SAWum-NA2 (2011)', 'EdgeColor', 'none', ...
           'FontWeight', 'bold', 'FontSize', fs + 20, 'HorizontalAlignment', 'center', 'Interpreter', 'none');
annotation(fig, 'line', [0.503 0.503], [0.47 1.0], 'Color', 'k', 'LineWidth', 1);

%% Cross-sections along the four transects, both models
panelTop = [0.539 0.661 0.783 0.905];   % top edge of each panel, from the top of the page
for iModel = 1:2
    for it_s = 1:size(transects, 1)
        xLeft = 0.117 + (iModel - 1) * 0.463;
        ax = axes(fig, 'Position', [xLeft 1 - panelTop(it_s) - 0.091 0.331 0.091], 'Color', 'k');
        hold(ax, 'on');
        RF = AllTransRFdata(it_s).RFdata;
        if iModel == 1
            Mod = AllRFtransMod(it_s); ip = AllRFtransProj(it_s).ipkst; yvec = depthgrad;
        else
            Mod = AllRFtransMod2(it_s); ip = AllRFtransProj(it_s).ipkst2; yvec = depthgrad2;
        end

        imagesc(ax, 1:npoints, yvec, Mod.AzGrad_trans_2D);
        scatter(ax, [1 npoints], [50 50], 100, 'o', 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'linewidth', 2);
        text(ax, 0, 25, transectsLabel(it_s), 'color', 'k', 'fontsize', fs, 'HorizontalAlignment', 'left');
        scatter(ax, ip, 50 * ones(size(ip)), 80, '*', 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'linewidth', 2);

        % LVD at the negative-gradient depth, HVD at the positive-gradient depth
        lvdMatched = ~isnan(RF.AsGradient_matchd_LVD);
        hvd = ismember(string(RF.Category), ["LVL", "HVL"]);
        hvdMatched = hvd & ~isnan(RF.AsGradient_matchd_HVD);
        hvdUnmatched = hvd & isnan(RF.AsGradient_matchd_HVD);
        if iModel == 2
            % the submitted figure draws the unmatched discontinuities in the SAWum-NA2 column only
            scatter(ax, ip(~lvdMatched), RF.Neg_Depth(~lvdMatched), 80, 'o', 'MarkerFaceColor', 'w', ...
                    'MarkerEdgeColor', 'r', 'linewidth', 2);
            scatter(ax, ip(hvdUnmatched), RF.Pos_Depth(hvdUnmatched), 80, 'o', 'MarkerFaceColor', 'w', ...
                    'MarkerEdgeColor', 'b', 'linewidth', 2);
        end
        scatter(ax, ip(lvdMatched), RF.Neg_Depth(lvdMatched), 100, 'o', 'MarkerFaceColor', 'r', ...
                'MarkerEdgeColor', 'r', 'linewidth', 2);
        scatter(ax, ip(hvdMatched), RF.Pos_Depth(hvdMatched), 100, 'o', 'MarkerFaceColor', 'b', ...
                'MarkerEdgeColor', 'b', 'linewidth', 2);

        % Regionalization at each station, above the section
        valTec = Mod.TecRegMap_line(ip);
        for icp = 1:numel(ip)
            idtec = round(abs(valTec(icp)) / 6 * (size(cmapTec, 1) - 1)) + 1;
            scatter(ax, ip(icp), 35, 150, 's', 'MarkerFaceColor', cmapTec(idtec, :), ...
                    'MarkerEdgeColor', 'k', 'linewidth', 1);
        end
        ax.Clipping = 'off';

        caxis(ax, [-5 5]); colormap(ax, cmapGrad);
        xlim(ax, [0.5 npoints + 0.5]); ylim(ax, [50 325]); set(ax, 'YDir', 'reverse');
        ylabel(ax, 'Depth (km)', 'fontweight', 'bold', 'Fontsize', fs - 10);
        hc = colorbar(ax, 'eastoutside', 'fontsize', fs - 10);
        hc.Ticks = [-5 0 5];
        hc.Units = 'normalized';
        hc.Position = [xLeft + 0.336 1 - panelTop(it_s) - 0.091 0.010 0.091];
        ylabel(hc, '$\bf{d\phi/dz}$', 'Interpreter', 'latex', 'Fontsize', fs - 5);
        set(ax, 'xtick', [], 'YMinorTick', 'on', 'fontsize', fs - 10, 'linewidth', 2, 'Layer', 'top');
        box(ax, 'on');
    end
end

%% Output
outBase = fullfile(outDir, 'SupFig29_AnisotropyRobustnessCheck');
% The PNG is the master; the PDF wraps it (a vector PDF export of a figure this size does not finish headless,
% and an image-PDF export of the full figure comes out blank without a display).
exportgraphics(fig, [outBase '.png'], 'Resolution', 150);
img = imread([outBase '.png']);
[h, w, ~] = size(img);
wrap = figure('Visible', 'off', 'Units', 'pixels', 'Position', [0 0 w h] / 4);
wrapAx = axes(wrap, 'Position', [0 0 1 1]);
image(wrapAx, img); axis(wrapAx, 'image', 'off');
exportgraphics(wrapAx, [outBase '.pdf'], 'ContentType', 'image', 'Resolution', 300);
close(wrap);
fprintf('wrote %s.png and .pdf\n', outBase);
