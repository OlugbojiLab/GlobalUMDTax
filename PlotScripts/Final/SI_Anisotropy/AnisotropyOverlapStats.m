% AnisotropyOverlapStats.m
%
% Supplementary Fig. 27, "Full statistical analysis reveals low probability of anisotropy overlap": how often
% mantle discontinuities coincide with a sharp depth gradient of the fast-axis direction of azimuthal
% anisotropy, dphi/dz, in 3DLGL-TPESv (2022).
%   Top:    SL2013sv tectonic regionalization (cratons C., Precambrian belts and modified cratons PB&MC,
%           Phanerozoic P.) with every station: circles are LVD, squares LVL and triangles HVL; filled symbols
%           are discontinuities matched to a dphi/dz peak, open symbols unmatched, and the fill colour is the
%           matched gradient. Inset: the HVD stations. The two short transects A and B are drawn solid (LVD map)
%           and dashed (HVD inset), and their dphi/dz sections are at the right.
%   Bottom: stacked bars of matched against unmatched stations, globe and by continent, and the probability of
%           |dphi/dz| and of the tectonic regionalization, globe and by continent, for LVD and for HVD.
%
% Inputs
%   ../../Data/Anisotropy/3DLGL-TPESv-depth.v2022-11.r0.0.nc     anisotropy model (fast-axis azimuth 'az')
%   ../../Data/Anisotropy/Data_Global_RF_AnisGradient.csv        stations: depths, category, matched gradients
%   ../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d   Schaeffer & Lebedev (2015)
%   ../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp        Natural Earth
%   ../../Data/m_map, ../../Data/slanCM, and projection.m and hatchfill2.m in this folder
% Output
%   ../../Figures/SI_Anisotropy/SupFig27_AnisotropyOverlapStats.pdf (+ .png)
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "AnisotropyOverlapStats"
% Runtime: about 7 minutes, most of it the 3-D interpolation of the anisotropy model.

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

AniModelfile = fullfile(dataDir, 'Anisotropy', '3DLGL-TPESv-depth.v2022-11.r0.0.nc');
longrid = ncread(AniModelfile, 'longitude'); latgrid = ncread(AniModelfile, 'latitude');
depth = ncread(AniModelfile, 'depth');
DirFastAxis = ncread(AniModelfile, 'az');      % fast-axis direction
longridinterp = min(longrid):0.5:max(longrid); latgridinterp = min(latgrid):0.5:max(latgrid);
imaxModdep = find(depth == 325);
depthwino = depth(1:imaxModdep);
depthwin = depthwino(1):10:depthwino(end);
DirFastAxis_win = DirFastAxis(:, :, 1:imaxModdep);

[yqo, xqo, zqo] = meshgrid(latgrid, longrid, depthwino);            % pages are transposed
xqo = double(xqo); yqo = double(yqo); zqo = double(zqo);
[yq, xq, zq] = meshgrid(latgridinterp, longridinterp, depthwin);
xq = double(xq); yq = double(yq); zq = double(zq);

%% Tectonic regionalization at every station
% The original station table carried the type of the nearest regionalization cell (the step that built it).
% The same rule is applied here, so the figure reads the one station table the repository ships.
F_TecReg = scatteredInterpolant(TecRegn(:, 1), TecRegn(:, 2), TecRegn(:, 3), 'linear', 'none');
F_TecRegNearest = scatteredInterpolant(TecRegn(:, 1), TecRegn(:, 2), TecRegn(:, 3), 'nearest', 'none');
TecRegCells = F_TecRegNearest(double(xqo(:, :, 1)), double(yqo(:, :, 1)));
stalon = round(Data_Global_RF.Longitude, 1); stalat = round(Data_Global_RF.Latitude, 1);
TectonicType = NaN(height(Data_Global_RF), 1);
for iRF = 1:height(Data_Global_RF)
    [ixks, ~] = dsearchn(longrid, stalon(iRF));
    [iyks, ~] = dsearchn(latgrid, stalat(iRF));
    TectonicType(iRF) = TecRegCells(ixks, iyks);
end
Data_Global_RF.TectonicType = TectonicType;

%% Interpolated regionalization, azimuth and its depth gradient
F_Az = scatteredInterpolant(xqo(:), yqo(:), zqo(:), DirFastAxis_win(:), 'linear', 'none');
TecRegMap = F_TecReg(xq(:, :, 1), yq(:, :, 1));
AzMap = F_Az(xq, yq, zq);

AsMap_dgradient = diff(AzMap, 1, 3) ./ diff(zq, 1, 3);
xqgrad = xq(:, :, 2:length(depthwin)); yqgrad = yq(:, :, 2:length(depthwin)); zqgrad = zq(:, :, 2:length(depthwin));
F_AzGrad = scatteredInterpolant(xqgrad(:), yqgrad(:), zqgrad(:), AsMap_dgradient(:), 'linear', 'none');
depthgrad = depthwin(2:end);

%% Stations and the two transects of this figure
Category = string(Data_Global_RF.Category);
isLVD = Category == "LVD";
isVL  = ismember(Category, ["LVL", "HVL"]);
matchedLVD = ~isnan(Data_Global_RF.depth_AsGradient_matchd_LVD);
matchedHVD = ~isnan(Data_Global_RF.depth_AsGradient_matchd_HVD);

Data_Global_RF_AnsLVD      = Data_Global_RF(matchedLVD & isLVD, :);
Data_Global_RF_noAnsLVD    = Data_Global_RF(~matchedLVD & isLVD, :);
Data_Global_RF_AnsVL_LVD   = Data_Global_RF(matchedLVD & isVL, :);
Data_Global_RF_noAnsVL_LVD = Data_Global_RF(~matchedLVD & isVL, :);
Data_Global_RF_AnsVL_HVD   = Data_Global_RF(matchedHVD & isVL, :);
Data_Global_RF_noAnsVL_HVD = Data_Global_RF(~matchedHVD & isVL, :);

Anis_all_LVD = [Data_Global_RF_AnsLVD; Data_Global_RF_AnsVL_LVD];
noAni_all_LVD = [Data_Global_RF_noAnsLVD; Data_Global_RF_noAnsVL_LVD];

% Transects F and J of the ten, drawn here as A and B
Refsphere = referenceSphere('Earth'); methline = 'rh';
transects = [-57 -35 -23 -8; 115 153 -34 -23];
transectsLabel = ["A", "B"];
npoints = 100;

AllTransRFdata = struct([]); AllRFtransProj = struct([]); AllRFtransMod = struct([]);
for it_s = 1:size(transects, 1)
    Coord_transect = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                            transects(it_s, 2), Refsphere, 'degrees', npoints);
    Coord_transect = flip(Coord_transect, 2);

    % Stations within 2 degrees of the transect, and their projections onto it
    [Ksrn, Ksrdist] = dsearchn([Data_Global_RF.Longitude Data_Global_RF.Latitude], Coord_transect);
    Ksrn = unique(Ksrn(Ksrdist < 2));
    RFtransect = Data_Global_RF(Ksrn, :);
    AllTransRFdata(it_s).RFdata = RFtransect;
    RFtransProj = zeros(height(RFtransect), 2);
    for itRF = 1:height(RFtransect)
        RFtransProj(itRF, :) = projection(transects(it_s, 1), transects(it_s, 2), transects(it_s, 3), ...
            transects(it_s, 4), RFtransect.Longitude(itRF), RFtransect.Latitude(itRF), methline, Refsphere);
    end
    AllRFtransProj(it_s).RFtransProjLon = RFtransProj(:, 1);
    AllRFtransProj(it_s).RFtransProjLat = RFtransProj(:, 2);

    % Profile grid along the transect
    longtransect = min(transects(it_s, 1:2)):0.05:max(transects(it_s, 1:2));
    lattransect  = min(transects(it_s, 3:4)):0.05:max(transects(it_s, 3:4));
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
end

%% Statistics
globeLVDperc = round(100 * height(Anis_all_LVD) / (height(Anis_all_LVD) + height(noAni_all_LVD)), 1);
globeHVDperc = round(100 * height(Data_Global_RF_AnsVL_HVD) / ...
                     (height(Data_Global_RF_AnsVL_HVD) + height(Data_Global_RF_noAnsVL_HVD)), 1);
GlobLVDstat = [globeLVDperc 100 - globeLVDperc];
GlobHVDstat = [globeHVDperc 100 - globeHVDperc];

Ct = ["north america", "europe", "asia", "south america", "Africa", "oceania"];
CtTickLabels = {'N. America', 'Europe', 'Asia', 'S. America', 'Africa', 'Oceania'};
TecLabels = {'C.', 'PB&MC', 'P.', 'RB', 'O', 'O.O'};

stackedAnisStatLVD = zeros(6, 2); stackedAnisStatHVD = zeros(6, 2);
for iCt = 1:length(Ct)
    nAnis = sum(string(Anis_all_LVD.Continent) == Ct(iCt));
    nNo   = sum(string(noAni_all_LVD.Continent) == Ct(iCt));
    stackedAnisStatLVD(iCt, :) = 100 * [nAnis nNo] / (nAnis + nNo);
    nAnis = sum(string(Data_Global_RF_AnsVL_HVD.Continent) == Ct(iCt));
    nNo   = sum(string(Data_Global_RF_noAnsVL_HVD.Continent) == Ct(iCt));
    stackedAnisStatHVD(iCt, :) = 100 * [nAnis nNo] / (nAnis + nNo);
end

% Probability of |dphi/dz| in 2 deg/km bins, and of the regionalization type
[all_LVDanis, all_LVDanisedges] = histcounts(round(abs(Anis_all_LVD.AsGradient_matchd_LVD), 1), ...
    'BinWidth', 2, 'Normalization', 'probability');
[all_HVDanis, all_HVDanisedges] = histcounts(round(abs(Data_Global_RF_AnsVL_HVD.AsGradient_matchd_HVD), 1), ...
    'BinWidth', 2, 'Normalization', 'probability');
LVDanis = cell(6, 1); LVDanisedges = cell(6, 1); HVDanis = cell(6, 1); HVDanisedges = cell(6, 1);
LVDanisTecReg = zeros(6, 6); HVDanisTecReg = zeros(6, 6);
for iCt = 1:length(Ct)
    s = Anis_all_LVD(string(Anis_all_LVD.Continent) == Ct(iCt), :);
    [LVDanis{iCt}, LVDanisedges{iCt}] = histcounts(round(abs(s.AsGradient_matchd_LVD), 1), 'BinWidth', 2, ...
                                                   'Normalization', 'probability');
    LVDanis{iCt} = round(LVDanis{iCt}, 2);
    LVDanisTecReg(iCt, :) = round(histcounts(categorical(s.TectonicType, 1:6, TecLabels), ...
                                             'Normalization', 'probability'), 1);
    s = Data_Global_RF_AnsVL_HVD(string(Data_Global_RF_AnsVL_HVD.Continent) == Ct(iCt), :);
    [HVDanis{iCt}, HVDanisedges{iCt}] = histcounts(round(abs(s.AsGradient_matchd_HVD), 1), 'BinWidth', 2, ...
                                                   'Normalization', 'probability');
    HVDanis{iCt} = round(HVDanis{iCt}, 2);
    HVDanisTecReg(iCt, :) = round(histcounts(categorical(s.TectonicType, 1:6, TecLabels), ...
                                             'Normalization', 'probability'), 1);
end
all_LVDanis = round(all_LVDanis, 2); all_HVDanis = round(all_HVDanis, 2);
all_LVDanisTecReg = round(histcounts(categorical(Anis_all_LVD.TectonicType, 1:6, TecLabels), ...
                                     'Normalization', 'probability'), 1);
all_HVDanisTecReg = round(histcounts(categorical(Data_Global_RF_AnsVL_HVD.TectonicType, 1:6, TecLabels), ...
                                     'Normalization', 'probability'), 1);

%% Colours
minAsG = -20; maxAsG = 20; deltaAsG = 2;
AsGticks = minAsG:deltaAsG:maxAsG;
cmapAsG = slanCM('vanimo', length(AsGticks) - 1);
cmapAsG(10, :) = [1 1 1];
cmapAsG(11, :) = [1 1 1];
szcmapAsG = size(cmapAsG, 1);

minTec = 0; maxTec = 6;
cmapTec = flipud(slanCM('hawaii', 6));
cmapTec(1, :) = [1 1 1];
cmapTec(2, :) = [0.5020 0.5020 0.5020];       % cratons
cmapTec(3, :) = [0.8196 0.7804 0.7216];       % Precambrian belts and modified cratons
cmapTec(4, :) = [0.8000 0.8000 0.8000];       % Phanerozoic
cmapTec(5, :) = [1 1 1];
cmapTec(6, :) = [1 1 1];
cmapGrad = slanCM('vanimo');
Tecticks = 0:6;

psz = 100;
fs = 25;

fig = figure('Color', 'w', 'Units', 'pixels', 'Position', [50 50 2000 1830]);

%% Map of the LVD stations
axMap = axes(fig, 'Position', [0.02 0.555 0.96 0.42]);
m_proj('robinson', 'clongitude', 0); hold(axMap, 'on');
m_pcolor(xq(:, :, 1), yq(:, :, 1), TecRegMap);
for ic = 1:length(S1)
    m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 1);
end

% Stations with no matched gradient: open symbols by category
m_scatter(Data_Global_RF_noAnsLVD.Longitude, Data_Global_RF_noAnsLVD.Latitude, psz - 30, ...
          'Marker', 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
for i = 1:height(Data_Global_RF_noAnsVL_LVD)
    marker = 's';
    if string(Data_Global_RF_noAnsVL_LVD.Category(i)) == "HVL", marker = 'v'; end
    m_scatter(Data_Global_RF_noAnsVL_LVD.Longitude(i), Data_Global_RF_noAnsVL_LVD.Latitude(i), psz - 30, ...
              'Marker', marker, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
end
% Stations with a matched gradient: fill colour is the gradient
for i = 1:height(Data_Global_RF_AnsLVD)
    rgb = cmapAsG(round((Data_Global_RF_AnsLVD.AsGradient_matchd_LVD(i) - minAsG) / ...
                        (maxAsG - minAsG) * (szcmapAsG - 1)) + 1, :);
    m_scatter(Data_Global_RF_AnsLVD.Longitude(i), Data_Global_RF_AnsLVD.Latitude(i), psz - 30, ...
              'Marker', 'o', 'MarkerFaceColor', rgb, 'MarkerEdgeColor', rgb, 'LineWidth', 1.5);
end
for i = 1:height(Data_Global_RF_AnsVL_LVD)
    rgb = cmapAsG(round((Data_Global_RF_AnsVL_LVD.AsGradient_matchd_LVD(i) - minAsG) / ...
                        (maxAsG - minAsG) * (szcmapAsG - 1)) + 1, :);
    marker = 's';
    if string(Data_Global_RF_AnsVL_LVD.Category(i)) == "HVL", marker = 'v'; end
    m_scatter(Data_Global_RF_AnsVL_LVD.Longitude(i), Data_Global_RF_AnsVL_LVD.Latitude(i), psz - 30, ...
              'Marker', marker, 'MarkerFaceColor', rgb, 'MarkerEdgeColor', rgb, 'LineWidth', 1.5);
end
% The two transects
for it_s = 1:size(transects, 1)
    [gclat, gclon] = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                            transects(it_s, 2), Refsphere, 'degrees', npoints);
    m_line(gclon, gclat, 'color', 'k', 'linestyle', '-', 'linewidth', 2);
    m_scatter(transects(it_s, 1:2), transects(it_s, 3:4), 50, 'MarkerFacecolor', 'k', ...
              'MarkerEdgecolor', 'k', 'linewidth', 2);
    m_text(transects(it_s, 1) - 1, transects(it_s, 3), transectsLabel(it_s), 'color', 'k', 'fontsize', fs, ...
           'VerticalAlignment', 'Bottom', 'HorizontalAlignment', 'right');
end
m_grid('linestyle', '-', 'ytick', [], 'xtick', [], 'tickdir', 'out', 'linewi', 2, 'gridcolor', 'k', ...
       'backcolor', 'w', 'fontsize', fs);
title('LVD', 'fontweight', 'bold', 'fontsize', fs + 15);
caxis(axMap, [minTec maxTec]); colormap(axMap, cmapTec);

%% Inset: map of the HVD stations
axHVD = axes(fig, 'Position', [0.02 0.503 0.36 0.20]);
m_proj('robinson', 'clongitude', 0); hold(axHVD, 'on');
m_pcolor(xq(:, :, 1), yq(:, :, 1), TecRegMap);
for ic = 1:length(S1)
    m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 1);
end
for i = 1:height(Data_Global_RF_noAnsVL_HVD)
    marker = 's';
    if string(Data_Global_RF_noAnsVL_HVD.Category(i)) == "HVL", marker = 'v'; end
    m_scatter(Data_Global_RF_noAnsVL_HVD.Longitude(i), Data_Global_RF_noAnsVL_HVD.Latitude(i), psz - 60, ...
              'Marker', marker, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
end
for i = 1:height(Data_Global_RF_AnsVL_HVD)
    rgb = cmapAsG(round((Data_Global_RF_AnsVL_HVD.AsGradient_matchd_HVD(i) - minAsG) / ...
                        (maxAsG - minAsG) * (szcmapAsG - 1)) + 1, :);
    marker = 's';
    if string(Data_Global_RF_AnsVL_HVD.Category(i)) == "HVL", marker = 'v'; end
    m_scatter(Data_Global_RF_AnsVL_HVD.Longitude(i), Data_Global_RF_AnsVL_HVD.Latitude(i), psz - 60, ...
              'Marker', marker, 'MarkerFaceColor', rgb, 'MarkerEdgeColor', rgb, 'LineWidth', 1.5);
end
for it_s = 1:size(transects, 1)
    [gclat, gclon] = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                            transects(it_s, 2), Refsphere, 'degrees', npoints);
    m_line(gclon, gclat, 'color', 'k', 'linestyle', '-.', 'linewidth', 2);
end
m_grid('linestyle', '-', 'ytick', [], 'xtick', [], 'tickdir', 'out', 'linewi', 2, 'gridcolor', 'k', ...
       'backcolor', 'w', 'fontsize', fs);
title('HVD', 'fontweight', 'bold', 'fontsize', fs + 15);
caxis(axHVD, [minTec maxTec]); colormap(axHVD, cmapTec);

%% Colorbars
gradTickLabels = arrayfun(@num2str, -20:4:20, 'UniformOutput', false);
HorizontalColourBar(fig, [0.345 0.526 0.375 0.014], cmapAsG, [minAsG maxAsG], [minAsG maxAsG], ...
                    -20:4:20, gradTickLabels, '\bf{d\phi/dz}', fs);
HorizontalColourBar(fig, [0.44 0.452 0.175 0.014], cmapTec, [minTec maxTec], [1 4], ...
                    [1.5 2.5 3.5], {'C.', 'PB&MC', 'P.'}, 'Regionalization', fs);

%% Cross-sections of dphi/dz along the two transects
axFrame = axes(fig, 'Position', [0.735 0.372 0.263 0.266], 'XTick', [], 'YTick', [], 'Box', 'on', ...
               'Color', 'w', 'LineWidth', 1);
for it_s = 1:size(transects, 1)
    yBase = 0.505 - (it_s - 1) * 0.115;
    ax = axes(fig, 'Position', [0.77 yBase 0.185 0.105]);
    hold(ax, 'on');
    RF = AllTransRFdata(it_s).RFdata;
    ip = AllRFtransProj(it_s).ipkst;

    imagesc(ax, 1:npoints, depthgrad, AllRFtransMod(it_s).AzGrad_trans_2D);
    scatter(ax, [1 npoints], [50 50], 100, 'o', 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'linewidth', 2);
    text(ax, 0, 25, transectsLabel(it_s), 'color', 'k', 'fontsize', fs, 'HorizontalAlignment', 'left');
    scatter(ax, ip, 50 * ones(size(ip)), 80, '*', 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'linewidth', 2);

    % LVD: every station, at the negative-gradient depth
    matched = ~isnan(RF.AsGradient_matchd_LVD);
    scatter(ax, ip(~matched), RF.Neg_Depth(~matched), 100, 'o', 'MarkerFaceColor', 'w', ...
            'MarkerEdgeColor', 'r', 'linewidth', 2);
    scatter(ax, ip(matched), RF.Neg_Depth(matched), 100, 'o', 'MarkerFaceColor', 'r', ...
            'MarkerEdgeColor', 'r', 'linewidth', 2);
    % HVD: LVL and HVL stations, at the positive-gradient depth
    hvd = ismember(string(RF.Category), ["LVL", "HVL"]);
    matchedH = hvd & ~isnan(RF.AsGradient_matchd_HVD);
    unmatchedH = hvd & isnan(RF.AsGradient_matchd_HVD);
    scatter(ax, ip(unmatchedH), RF.Pos_Depth(unmatchedH), 100, 'o', 'MarkerFaceColor', 'w', ...
            'MarkerEdgeColor', 'b', 'linewidth', 2);
    scatter(ax, ip(matchedH), RF.Pos_Depth(matchedH), 100, 'o', 'MarkerFaceColor', 'b', ...
            'MarkerEdgeColor', 'b', 'linewidth', 2);

    % Regionalization at each station, above the section
    valTec = AllRFtransMod(it_s).TecRegMap_line(ip);
    for icp = 1:numel(ip)
        idtec = round(abs(valTec(icp)) / 6 * (size(cmapTec, 1) - 1)) + 1;
        scatter(ax, ip(icp), 35, 150, 's', 'MarkerFaceColor', cmapTec(idtec, :), ...
                'MarkerEdgeColor', 'k', 'linewidth', 1);
    end
    ax.Clipping = 'off';

    caxis(ax, [-5 5]); colormap(ax, cmapGrad);
    xlim(ax, [0.5 npoints + 0.5]); ylim(ax, [50 325]); set(ax, 'YDir', 'reverse');
    ylabel(ax, 'Depth (km)', 'fontweight', 'bold', 'Fontsize', fs - 10);
    if it_s == 1
        hc = colorbar(ax, 'eastoutside', 'fontsize', fs - 10);
        hc.Ticks = [-5 0 5];
        hc.Units = 'normalized';
        hc.Position = [0.958 yBase 0.012 0.105];
        ylabel(hc, '$\bf{d\phi/dz}$', 'Interpreter', 'latex', 'Fontsize', fs - 5);
    end
    set(ax, 'xtick', [], 'YMinorTick', 'on', 'fontsize', fs - 10, 'linewidth', 1, 'Layer', 'top');
    box(ax, 'on');
end

%% Matched against unmatched, globe and by continent
barPos = {[0.055 0.220 0.053 0.132], [0.150 0.220 0.300 0.132], ...
          [0.055 0.055 0.053 0.132], [0.150 0.055 0.300 0.132]};
axG_LVD = axes(fig, 'Position', barPos{1});
globlvd = bar(axG_LVD, 1, GlobLVDstat, 'stacked');
hatchfill2(globlvd(1), 'cross', 'HatchAngle', 45, 'hatchcolor', 'r');
globlvd(1).FaceColor = 'w'; globlvd(1).EdgeColor = 'k'; globlvd(1).LineWidth = 3;
globlvd(2).FaceColor = 'w'; globlvd(2).EdgeColor = 'k'; globlvd(2).LineWidth = 3;
ylim(axG_LVD, [0 100]); xticklabels(axG_LVD, []); yticklabels(axG_LVD, []);
set(axG_LVD, 'linewidth', 1, 'fontsize', fs - 5);

axC_LVD = axes(fig, 'Position', barPos{2});
blvd = bar(axC_LVD, stackedAnisStatLVD, 'stacked');
hatchfill2(blvd(1), 'cross', 'HatchAngle', 45, 'hatchcolor', 'r');
blvd(1).FaceColor = 'w'; blvd(1).EdgeColor = 'k'; blvd(1).LineWidth = 3;
blvd(2).FaceColor = 'w'; blvd(2).EdgeColor = 'k'; blvd(2).LineWidth = 3;
ylim(axC_LVD, [0 100]); xticklabels(axC_LVD, []);
ylabel(axC_LVD, 'Percentage (%)', 'fontweight', 'bold', 'fontsize', fs);
set(axC_LVD, 'linewidth', 1, 'fontsize', fs - 5);

axG_HVD = axes(fig, 'Position', barPos{3});
globhvd = bar(axG_HVD, 1, GlobHVDstat, 'stacked');
hatchfill2(globhvd(1), 'cross', 'HatchAngle', 45, 'hatchcolor', 'b');
globhvd(1).FaceColor = 'w'; globhvd(1).EdgeColor = 'k'; globhvd(1).LineWidth = 3;
globhvd(2).FaceColor = 'w'; globhvd(2).EdgeColor = 'k'; globhvd(2).LineWidth = 3;
ylim(axG_HVD, [0 100]); xticklabels(axG_HVD, {'Globe'}); yticklabels(axG_HVD, []);
axG_HVD.XAxis.FontWeight = 'bold'; xtickangle(axG_HVD, 45);
set(axG_HVD, 'linewidth', 1, 'fontsize', fs - 5);

axC_HVD = axes(fig, 'Position', barPos{4});
bhvd = bar(axC_HVD, stackedAnisStatHVD, 'stacked');
hatchfill2(bhvd(1), 'cross', 'HatchAngle', 45, 'hatchcolor', 'b');
bhvd(1).FaceColor = 'w'; bhvd(1).EdgeColor = 'k'; bhvd(1).LineWidth = 3;
bhvd(2).FaceColor = 'w'; bhvd(2).EdgeColor = 'k'; bhvd(2).LineWidth = 3;
ylim(axC_HVD, [0 100]);
ylabel(axC_HVD, 'Percentage (%)', 'fontweight', 'bold', 'fontsize', fs);
xticklabels(axC_HVD, CtTickLabels); xtickangle(axC_HVD, 45);
axC_HVD.XAxis.FontWeight = 'bold';
set(axC_HVD, 'linewidth', 1, 'fontsize', fs - 5);

%% Probability of |dphi/dz| and of the regionalization
gradPos = {[0.532 0.220 0.203 0.132], [0.752 0.220 0.200 0.132], ...
           [0.532 0.055 0.203 0.132], [0.752 0.055 0.200 0.132]};
lineStyles = {'-', '--', ':', '-', '--', ':'};
lineColors = {'k', 'k', 'k', 'm', 'm', 'm'};

axH_LVD = axes(fig, 'Position', gradPos{1});
b = bar(axH_LVD, all_LVDanisedges(1:end-1) + 1, all_LVDanis, 'BarWidth', 1, 'FaceColor', [0.5 0.5 0.5]);
hold(axH_LVD, 'on');
for iCt = 1:6
    plot(axH_LVD, LVDanisedges{iCt}(1:end-1) + 1, LVDanis{iCt}, 'Color', lineColors{iCt}, ...
         'marker', 'o', 'MarkerFaceColor', lineColors{iCt}, 'LineWidth', 2, 'LineStyle', lineStyles{iCt});
end
ylim(axH_LVD, [0 1]); xlim(axH_LVD, [2 18]); xticks(axH_LVD, 2:2:18); yticks(axH_LVD, 0:0.2:1);
set(axH_LVD, 'linewidth', 2, 'fontsize', fs - 5);
ylabel(axH_LVD, 'Probability', 'fontweight', 'bold', 'fontsize', fs);
legend(axH_LVD, [{'Global'}, CtTickLabels], 'Location', 'northeast');

axR_LVD = axes(fig, 'Position', gradPos{2});
bar(axR_LVD, 1:6, all_LVDanisTecReg, 'BarWidth', 0.8, 'FaceColor', [0.5 0.5 0.5]);
hold(axR_LVD, 'on');
for iCt = 1:6
    plot(axR_LVD, 1:6, LVDanisTecReg(iCt, :), 'Color', lineColors{iCt}, 'marker', 'o', ...
         'MarkerFaceColor', lineColors{iCt}, 'LineWidth', 2, 'LineStyle', lineStyles{iCt});
end
xticks(axR_LVD, 1:6); yticks(axR_LVD, 0:0.2:1); yticklabels(axR_LVD, []);
xticklabels(axR_LVD, TecLabels); xlim(axR_LVD, [0 7]); ylim(axR_LVD, [0 1]);
set(axR_LVD, 'linewidth', 2, 'fontsize', fs - 5);

axH_HVD = axes(fig, 'Position', gradPos{3});
bar(axH_HVD, all_HVDanisedges(1:end-1) + 1, all_HVDanis, 'BarWidth', 1, 'FaceColor', [0.5 0.5 0.5]);
hold(axH_HVD, 'on');
for iCt = 1:6
    plot(axH_HVD, HVDanisedges{iCt}(1:end-1) + 1, HVDanis{iCt}, 'Color', lineColors{iCt}, ...
         'marker', 'o', 'MarkerFaceColor', lineColors{iCt}, 'LineWidth', 2, 'LineStyle', lineStyles{iCt});
end
ylim(axH_HVD, [0 1]); xlim(axH_HVD, [2 18]); xticks(axH_HVD, 2:2:18); yticks(axH_HVD, 0:0.2:1);
set(axH_HVD, 'linewidth', 2, 'fontsize', fs - 5);
ylabel(axH_HVD, 'Probability', 'fontweight', 'bold', 'fontsize', fs);
xlabel(axH_HVD, '$\bf{|d\phi/dz|}$', 'Interpreter', 'latex', 'fontweight', 'bold', 'fontsize', fs + 5);

axR_HVD = axes(fig, 'Position', gradPos{4});
bar(axR_HVD, 1:6, all_HVDanisTecReg, 'BarWidth', 0.8, 'FaceColor', [0.5 0.5 0.5]);
hold(axR_HVD, 'on');
for iCt = 1:6
    plot(axR_HVD, 1:6, HVDanisTecReg(iCt, :), 'Color', lineColors{iCt}, 'marker', 'o', ...
         'MarkerFaceColor', lineColors{iCt}, 'LineWidth', 2, 'LineStyle', lineStyles{iCt});
end
xticks(axR_HVD, 1:6); yticks(axR_HVD, 0:0.2:1); yticklabels(axR_HVD, []);
xticklabels(axR_HVD, TecLabels); xlim(axR_HVD, [0 7]); ylim(axR_HVD, [0 1]);
set(axR_HVD, 'linewidth', 2, 'fontsize', fs - 5);
xlabel(axR_HVD, 'Regionalization', 'fontweight', 'bold', 'fontsize', fs);

% Row labels
annotation(fig, 'textbox', [0.005 0.265 0.06 0.05], 'String', 'LVD', 'EdgeColor', 'none', ...
           'FontWeight', 'bold', 'FontSize', fs + 5, 'Interpreter', 'none');
annotation(fig, 'textbox', [0.005 0.100 0.06 0.05], 'String', 'HVD', 'EdgeColor', 'none', ...
           'FontWeight', 'bold', 'FontSize', fs + 5, 'Interpreter', 'none');

%% Output
outBase = fullfile(outDir, 'SupFig27_AnisotropyOverlapStats');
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
fprintf('LVD matched %.1f%%, HVD matched %.1f%%\n', globeLVDperc, globeHVDperc);
