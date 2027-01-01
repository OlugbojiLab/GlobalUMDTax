% AnisotropyGradientCrossSections.m
%
% Supplementary Fig. 28: the full set of continental cross-sections comparing discontinuity depths with the
% depth gradient of the fast-axis direction of azimuthal anisotropy, dphi/dz, in 3DLGL-TPESv (2022).
%   Top:    SL2013sv tectonic regionalization (cratons C., Precambrian belts and modified cratons PB&MC,
%           Phanerozoic P.) with the ten transects A-J and the stations within 2 degrees of each (red).
%   Bottom: dphi/dz (deg/km) along each transect, 50-325 km. Circles are discontinuities: red LVD, blue HVD
%           (at the positive-gradient depth, for LVL and HVL stations). Filled circles are discontinuities
%           matched to an anisotropy-gradient peak, open circles are unmatched. Squares along the top show the
%           regionalization at each station.
%
% Adapted from Jean-Joel Legre's Final_GlobalRF_Figure3_S14_AnisotropyTransect.m (Oct 2025; copy in
% Provenance/). The computation is unchanged: interpolation to 0.5 deg and 10 km, the gradient, the transects
% and the station projection. Changes: paths point into the repository, the dVs figure the original also drew
% is left out, and the map and the cross-sections are drawn in one figure, as submitted.
%
% Inputs
%   ../../Data/Anisotropy/3DLGL-TPESv-depth.v2022-11.r0.0.nc     anisotropy model (fast-axis azimuth 'az')
%   ../../Data/Anisotropy/Data_Global_RF_AnisGradient.csv        stations: depths, type, matched gradients
%       (written by Legre's Final_Data_Global_RF_2aAnisotropyAnalysis.m, Aug 2025)
%   ../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d   Schaeffer & Lebedev (2015)
%   ../../Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp       Natural Earth
%   ../../Data/m_map, ../../Data/slanCM, and projection.m in this folder
% Output
%   ../../Figures/SI_Anisotropy/FigureS18_AnisotropyCrossSections.pdf (+ .png), the file name the SI includes
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "AnisotropyGradientCrossSections"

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

% Tectonic regionalization: columns lon, lat, type. Type 1 cratons, 2 Precambrian fold-and-thrust belts and
% modified cratons, 3 Phanerozoic continents, 4 ridges and back-arcs, 5 oceanic, 6 oldest oceanic.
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

%% Interpolated regionalization, azimuth and its depth gradient
F_TecReg = scatteredInterpolant(TecRegn(:, 1), TecRegn(:, 2), TecRegn(:, 3), 'linear', 'none');
F_Az = scatteredInterpolant(xqo(:), yqo(:), zqo(:), DirFastAxis_win(:), 'linear', 'none');
TecRegMap = F_TecReg(xq(:, :, 1), yq(:, :, 1));
AzMap = F_Az(xq, yq, zq);

AsMap_dgradient = diff(AzMap, 1, 3) ./ diff(zq, 1, 3);
xqgrad = xq(:, :, 2:length(depthwin)); yqgrad = yq(:, :, 2:length(depthwin)); zqgrad = zq(:, :, 2:length(depthwin));
F_AzGrad = scatteredInterpolant(xqgrad(:), yqgrad(:), zqgrad(:), AsMap_dgradient(:), 'linear', 'none');
depthgrad = depthwin(2:end);

%% Regions and transects
Refsphere = referenceSphere('Earth'); methline = 'rh';
RegionsCoord = [-130 -50 30 70; -15 60 36 75; 20 175 10 80; -90 -20 -30 15; 15 40 -40 -10; 110 170 -40 -10];
ntransbyreg = [2; 1; 1; 2; 2; 2];                                    % transects per region
transects = [-125 -85 69 32; -70 -115 48 45; -8 40 37 60; 30 100 65 27; -75 -39 11 -20; -57 -35 -23 -8; ...
             23 30 -34 -11; 15 30 -20 -28; 115 153 -20 -35; 115 153 -34 -23];   % lon1 lon2 lat1 lat2
transectsLabel = ["A","A'"; "B","B'"; "C","C'"; "D","D'"; "E","E'"; "F","F'"; "G","G'"; "H","H'"; "I","I'"; "J","J'"];
npoints = 100;

AllTransRFdata = struct([]); AllRFtransProj = struct([]); AllRFtransMod = struct([]);
for iR = 1:size(RegionsCoord, 1)
    indRF = Data_Global_RF.Longitude > RegionsCoord(iR, 1) & Data_Global_RF.Longitude < RegionsCoord(iR, 2) & ...
            Data_Global_RF.Latitude > RegionsCoord(iR, 3) & Data_Global_RF.Latitude < RegionsCoord(iR, 4);
    RFinRegion = Data_Global_RF(indRF, :);
    n_shift = sum(ntransbyreg(1:iR - 1));
    for it = 1:ntransbyreg(iR)
        it_s = it + n_shift;
        Coord_transect = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                                transects(it_s, 2), Refsphere, 'degrees', npoints);
        Coord_transect = flip(Coord_transect, 2);

        % Stations within 2 degrees of the transect, and their projections onto it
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
end

%% Colours
cmapTec = flipud(slanCM('hawaii', 6));
cmapTec(1, :) = [1 1 1];
cmapTec(2, :) = [0.5020 0.5020 0.5020];       % cratons
cmapTec(3, :) = [0.8196 0.7804 0.7216];       % Precambrian belts and modified cratons
cmapTec(4, :) = [0.8000 0.8000 0.8000];       % Phanerozoic
cmapTec(5, :) = [1 1 1];
cmapTec(6, :) = [1 1 1];
Tecticks = 0:6;
fs = 25;

fig = figure('Color', 'w', 'Position', [100 100 2000 2200]);

%% Map with the transects
axMap = axes(fig, 'Position', [0.13 0.585 0.74 0.40]);
m_proj('robinson', 'clongitude', 0); hold(axMap, 'on');
m_pcolor(xq(:, :, 1), yq(:, :, 1), TecRegMap);
for ic = 1:length(S1)
    m_line(S1(ic).X, S1(ic).Y, 'color', 'k', 'linewidth', 1);
end
for it_s = 1:size(transects, 1)
    [gclat, gclon] = track2(methline, transects(it_s, 3), transects(it_s, 1), transects(it_s, 4), ...
                            transects(it_s, 2), Refsphere, 'degrees', npoints);
    m_line(gclon, gclat, 'color', 'k', 'linewidth', 2);
    m_scatter(transects(it_s, 1:2), transects(it_s, 3:4), 50, 'MarkerFacecolor', 'k', 'MarkerEdgecolor', 'k', 'linewidth', 2);
    m_text(transects(it_s, 1) - 1, transects(it_s, 3), transectsLabel(it_s, 1), 'color', 'k', 'fontsize', fs, ...
           'VerticalAlignment', 'top', 'HorizontalAlignment', 'right');
    m_text(transects(it_s, 2) - 1, transects(it_s, 4), transectsLabel(it_s, 2), 'color', 'k', 'fontsize', fs, ...
           'VerticalAlignment', 'top', 'HorizontalAlignment', 'right');
    RF = AllTransRFdata(it_s).RFdata;
    m_scatter(AllRFtransProj(it_s).RFtransProjLon, AllRFtransProj(it_s).RFtransProjLat, 60, 'Marker', '*', ...
              'MarkerFacecolor', 'k', 'MarkerEdgecolor', 'k', 'linewidth', 1);
    m_scatter(RF.Longitude, RF.Latitude, 20, 'Marker', 'o', 'MarkerFacecolor', 'r', 'MarkerEdgecolor', 'k', 'linewidth', 1);
end
m_grid('linestyle', '-', 'ytick', [], 'xtick', [], 'tickdir', 'out', 'linewi', 2, 'gridcolor', 'k', ...
       'backcolor', 'w', 'fontsize', fs);
caxis(axMap, [0 6]); colormap(axMap, cmapTec);
h = colorbar(axMap, 'southoutside', 'fontsize', fs);
h.Limits = [1 4]; h.Ticks = [1.5 2.5 3.5]; h.TickLabels = {'C.', 'PB&MC', 'P.'};
h.Position = [0.40 0.585 0.20 0.008];
ylabel(h, 'Regionalization', 'fontweight', 'bold', 'fontsize', fs + 10);

%% Cross-sections of dphi/dz
cmapGrad = slanCM('vanimo');
colW = 0.25; colGap = 0.075; rowH = 0.095; rowGap = 0.045; left0 = 0.05; top0 = 0.515;
for it_s = 1:size(transects, 1)
    row = ceil(it_s / 3); col = it_s - 3 * (row - 1);
    ax = axes(fig, 'Position', [left0 + (col - 1) * (colW + colGap), top0 - row * rowH - (row - 1) * rowGap, colW, rowH]);
    hold(ax, 'on');
    RF = AllTransRFdata(it_s).RFdata;
    ip = AllRFtransProj(it_s).ipkst;

    imagesc(ax, 1:npoints, depthgrad, AllRFtransMod(it_s).AzGrad_trans_2D);
    scatter(ax, [1 npoints], [50 50], 100, 'o', 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'linewidth', 2);
    text(ax, [1 npoints + 1], [10 10], transectsLabel(it_s, :), 'color', 'k', 'fontsize', fs, 'HorizontalAlignment', 'center');
    scatter(ax, ip, 50 * ones(size(ip)), 80, '*', 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k', 'linewidth', 2);

    % LVD: every station, at the negative-gradient depth
    matched = ~isnan(RF.AsGradient_matchd_LVD);
    scatter(ax, ip(~matched), RF.Neg_Depth(~matched), 100, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'r', 'linewidth', 2);
    scatter(ax, ip(matched),  RF.Neg_Depth(matched),  100, 'o', 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'r', 'linewidth', 2);
    % HVD: LVL and HVL stations, at the positive-gradient depth
    hvd = ismember(RF.Category, {'LVL', 'HVL'});
    matched = hvd & ~isnan(RF.AsGradient_matchd_HVD);
    unmatched = hvd & isnan(RF.AsGradient_matchd_HVD);
    scatter(ax, ip(unmatched), RF.Pos_Depth(unmatched), 100, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', 'b', 'linewidth', 2);
    scatter(ax, ip(matched),   RF.Pos_Depth(matched),   100, 'o', 'MarkerFaceColor', 'b', 'MarkerEdgeColor', 'b', 'linewidth', 2);

    % Regionalization at each station, above the section
    valTec = AllRFtransMod(it_s).TecRegMap_line(ip);
    for icp = 1:numel(ip)
        idtec = round(abs(valTec(icp)) / 6 * (size(cmapTec, 1) - 1)) + 1;
        scatter(ax, ip(icp), 35, 150, 's', 'MarkerFaceColor', cmapTec(idtec, :), 'MarkerEdgeColor', 'k', 'linewidth', 1);
    end
    ax.Clipping = 'off';

    caxis(ax, [-5 5]); colormap(ax, cmapGrad);
    xlim(ax, [0.5 npoints + 0.5]); ylim(ax, [50 325]); set(ax, 'YDir', 'reverse');
    ylabel(ax, 'Depth (km)', 'fontweight', 'bold', 'Fontsize', fs - 10);
    hc = colorbar(ax, 'eastoutside', 'fontsize', fs - 10);
    ylabel(hc, '$\bf{d\phi/dz}$', 'Interpreter', 'latex', 'Fontsize', fs - 5);
    set(ax, 'xtick', [], 'YMinorTick', 'on', 'fontsize', fs - 10, 'linewidth', 2, 'Layer', 'top');
    box(ax, 'on');
end

outBase = fullfile(outDir, 'FigureS18_AnisotropyCrossSections');
% The PNG is the master: 150 dpi on this 20-inch-wide figure is about 600 dpi at the SI's print width.
% The PDF wraps that PNG: a vector PDF export did not finish in 45 min, and an image-PDF export of the full figure
% comes out blank without a display, while a figure holding only the image exports correctly (2027-01-01).
exportgraphics(fig, [outBase '.png'], 'Resolution', 150);
img = imread([outBase '.png']);
[h, w, ~] = size(img);
wrap = figure('Visible', 'off', 'Units', 'pixels', 'Position', [0 0 w h] / 4);
wrapAx = axes(wrap, 'Position', [0 0 1 1]);
image(wrapAx, img); axis(wrapAx, 'image', 'off');
exportgraphics(wrapAx, [outBase '.pdf'], 'ContentType', 'image', 'Resolution', 300);
close(wrap);
fprintf('wrote %s.png and .pdf\n', outBase);
