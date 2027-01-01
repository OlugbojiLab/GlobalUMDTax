clear
close all
clc

addpath <local m_map folder>;  % path redacted for the public repository
addpath ./landmask
addpath ./slanCM
debug = 1;

%% for map
S1 = shaperead('./Data/ContinentCoastlines/ne_110m_coastline/ne_110m_coastline.shp');
S1X = S1.X; S1X = S1X';
S1Y = S1.Y; S1Y = S1Y';

%% RF
Data_Global_RF = readtable('./Data/Global_RF_Data/Data_Global_RF_AnisGradient.csv');

%% Models
%Tectonic Regionalization Model
TecRegnfile = "./Data/TectonicRegionalization/SL2013sv_TectRegn_2d/SL2013sv_Cluster_2d";
TecRegn =  load(TecRegnfile); 
%1-Lon 2-Lat 3-Type
%Type key:1-Cratons,2-Precambrian F&T Belts and Modified Cratons,3-Phanerozoic Continents
%4-Ridges & Backarcs,5-Oceanic,6-Oldest Oceanic

AniModelfile = "./Data/Anisotropy_Model/3DLGL-TPESv-depth.v2022-11.r0.0.nc";
%ncdisp(AniModelfile);
longrid = ncread(AniModelfile,'longitude');latgrid = ncread(AniModelfile, 'latitude');
depth = ncread(AniModelfile, 'depth'); DirFastAxis = ncread(AniModelfile, 'az'); %direction of the fast axis
dVs = ncread(AniModelfile, 'dvs'); %velocity pertubation (ploted to check spa(ploted to check spatial concordance)
longridinterp = min(longrid):0.5:max(longrid);latgridinterp = min(latgrid):0.5:max(latgrid);
imaxModdep = find(depth == 325); 
depthwino = depth(1:imaxModdep);
depthwin = depthwino(1):10:depthwino(end);
dVs_win = dVs(:,:,1:imaxModdep);
DirFastAxis_win = DirFastAxis(:,:,1:imaxModdep);
%Reference
%A. J. Schaeffer and S. Lebedev. Global heterogeneity of the lithosphere and underlying mantle: 
% A seismological appraisal based on multimode surface-wave dispersion analysis, shear-velocity tomography, 
% and tectonic regionalization. in A. Khan and F. Deschamps (eds.), The Earth’s Heterogeneous Mantle, 
% Springer Geophysics, pg 3-46. doi:10.1007/978-3-319-15627-9_1
%Web: https://schaeffer.ca/models/sl2013sv-tectonic-regionalization/
%https://schaeffer.ca/tomography/sl2013sv/

[yqo,xqo,zqo] = meshgrid(latgrid,longrid,depthwino); %note pages are transposed
xqo = double(xqo); yqo = double(yqo); zqo = double(zqo);
[yq,xq,zq] = meshgrid(latgridinterp,longridinterp,depthwin); %note pages are transposed
xq = double(xq); yq = double(yq); zq = double(zq);
%maskocean = ~landmask(yq,xq); %for interpolated model
%maskocean_o = ~landmask(yqo,xqo); %for initial model

%% scatteredInterpolant

%Scatterinterpolant
F_TecReg = scatteredInterpolant(TecRegn(:,1),TecRegn(:,2),TecRegn(:,3),'linear', 'none');
F_dVs = scatteredInterpolant(xqo(:),yqo(:),zqo(:),dVs_win(:),'linear', 'none');
F_Az = scatteredInterpolant(xqo(:),yqo(:),zqo(:),DirFastAxis_win(:),'linear', 'none');

%Maps after change of resolution 
TecRegMap = F_TecReg(xq(:,:,1),yq(:,:,1)); 
dVsMap = F_dVs(xq,yq,zq); 
AzMap = F_Az(xq,yq,zq); 

%% Anisotropy Gradient Model
AsMap_dgradient = diff(AzMap,1,3) ./ diff(zq,1,3);
xqgrad = xq(:,:,2:length(depthwin)); yqgrad = yq(:,:,2:length(depthwin)); zqgrad = zq(:,:,2:length(depthwin));
F_AzGrad = scatteredInterpolant(xqgrad(:),yqgrad(:),zqgrad(:),AsMap_dgradient(:),'linear', 'none');
depthgrad = depthwin(2:end);

%% region and transect
Refsphere = referenceSphere('Earth'); methline = 'rh';
%Regions
RegionsCoord = [-130 -50 30 70;-15 60 36 75; 20 175 10 80;-90 -20 -30 15; 15 40 -40 -10; 110 170 -40 -10 ]; %RegionsCoord =[[R1];[R2];...]
ntransbyreg = [2;1;1;2;2;2]%number of transect bu regions =[N1;N2;...]
transects = [[-125,-85,69,32; -70,-115,48,45];[-8,40,37,60];[30 100 65 27];[-75 -39 11 -20; -57,-35,-23,-8];[[23 30 -34 -11];[15 30 -20 -28]];[115 153 -20 -35;115 153 -34 -23]]; %transect =[[A,B];[C];...]
transectsLabel = [[["A","A'"];["B","B'"]];["C","C'"];["D","D'"];[["E","E'"];["F","F'"]];[["G","G'"];["H","H'"]];[["I","I'"];["J","J'"]]];

AllRFinRegions =  struct([]);
AllTransRFdata = struct([]);
AllRFtransProj = struct([]);
AllRFtransMod = struct([]);
for iR=1:size(RegionsCoord,1)
    clc
    iR
    %Data for the region
    indRF = find(Data_Global_RF.Longitude > RegionsCoord(iR,1) & Data_Global_RF.Longitude < RegionsCoord(iR,2) & Data_Global_RF.Latitude > RegionsCoord(iR,3) &...
               Data_Global_RF.Latitude < RegionsCoord(iR,4));
    RFinRegion = Data_Global_RF(indRF,:); %table containing RF data in regions
    AllRFinRegions(iR).RFinRegion =  RFinRegion;
    %transect by region
    if iR > 1
        n_shift = sum(ntransbyreg(1:iR-1));
    else 
       n_shift = 0;
    end
    for it=1:ntransbyreg(iR)
        it_s = it+n_shift;
        %Generate points on transect line
        npoints = 100;
        Coord_transect =  track2(methline,transects(it_s,3), transects(it_s,1),transects(it_s,4), transects(it_s,2),Refsphere,'degrees',npoints);
        Coord_transect = flip(Coord_transect,2);

        %Find indices of RFs near transect line
        [Ksrn, Ksrdist] = dsearchn([RFinRegion.Longitude RFinRegion.Latitude],Coord_transect);
        ik = find(Ksrdist < 2);Ksrn = Ksrn(ik); Ksrdist = Ksrdist(ik);
        Ksrn = unique(Ksrn);
        RFtransect = RFinRegion(Ksrn,:);
        AllTransRFdata(it_s).RFdata = RFtransect;
        RFtransProj = zeros(size(RFtransect,1),2);

        %RF projections by transect
        for itRF=1:size(RFtransect,1)
            [P_proj] = projection(transects(it_s,1),transects(it_s, 2),transects(it_s,3),transects(it_s,4), RFtransect.Longitude(itRF), RFtransect.Latitude(itRF),methline,Refsphere);
            RFtransProj(itRF,1) = P_proj(1);
            RFtransProj(itRF,2) = P_proj(2);
        end
        AllRFtransProj(it_s).RFtransProjLon = RFtransProj(:,1);
        AllRFtransProj(it_s).RFtransProjLat = RFtransProj(:,2);

       %Build transect profiles
       longtransect = min([transects(it_s,1),transects(it_s,2)]):0.05:max([transects(it_s,1),transects(it_s,2)]);%0.5
       lattransect = min([transects(it_s,3),transects(it_s,4)]):0.05:max([transects(it_s,3),transects(it_s,4)]);%0.5
       [yqtrans, xqtrans, zqtrans] = meshgrid(lattransect,longtransect,depthwin);
        xqtrans = double(xqtrans); yqtrans = double(yqtrans);zqtrans = double(zqtrans);
       [ks_trans, dist_ks] = dsearchn([xqtrans(:), yqtrans(:)], Coord_transect); 

       [ixkst, xdistst] = dsearchn(longtransect',xqtrans(ks_trans)); %indices of longitudes
       [iykst, ydistst] = dsearchn(lattransect',yqtrans(ks_trans)); %indices of latitudes
       [ipkst, ipdistst] = dsearchn([xqtrans(ks_trans) yqtrans(ks_trans)],RFtransProj);%projections
       AllRFtransProj(it_s).ipkst = ipkst;
       

       %transect Vs,Az, Azgrad
       dVsMap_transarea = F_dVs(xqtrans(:,:,2:length(depthwin)), yqtrans(:,:,2:length(depthwin)), zqtrans(:,:,2:length(depthwin))); 
       AzMap_transarea = F_Az(xqtrans(:,:,2:length(depthwin)), yqtrans(:,:,2:length(depthwin)), zqtrans(:,:,2:length(depthwin)));
       AzGrad_transarea = F_AzGrad(xqtrans(:,:,2:length(depthwin)), yqtrans(:,:,2:length(depthwin)), zqtrans(:,:,2:length(depthwin)));
       TecRegMap_transarea = F_TecReg(xqtrans(:,:,1),yqtrans(:,:,1));

       dVsMap_trans_3D = dVsMap_transarea(ixkst,iykst,:);
       AzMap_trans_3D = AzMap_transarea(ixkst,iykst,:);
       AzGrad_trans_3D = AzGrad_transarea(ixkst,iykst,:);
       TecRegMap_trans_top = TecRegMap_transarea(ixkst,iykst,:);

       dVsMap_trans_2D = zeros(length(depthgrad),npoints);AzMap_trans_2D= zeros(length(depthgrad),npoints);
       AzGrad_trans_2D = zeros(length(depthgrad),npoints);TecRegMap_line = zeros(1,npoints);

       for icol =  1:npoints
           dVsMap_trans_2D(:,icol) = dVsMap_trans_3D(icol,icol,1:length(depthgrad));
           AzMap_trans_2D(:,icol) = AzMap_trans_3D(icol,icol,1:length(depthgrad));
           AzGrad_trans_2D(:,icol) = AzGrad_trans_3D(icol,icol,1:length(depthgrad));
           TecRegMap_line(icol) = TecRegMap_trans_top(icol,icol);
       end

       [xtrans2D , ytrans2D] = meshgrid(1:1:size(AzGrad_trans_2D,2),depthgrad);
       AllRFtransMod(it_s).xtrans2D = xtrans2D; AllRFtransMod(it_s).ytrans2D = ytrans2D;
       AllRFtransMod(it_s).dVsMap_trans_2D = dVsMap_trans_2D;
       AllRFtransMod(it_s).AzMap_trans_2D = AzMap_trans_2D;
       AllRFtransMod(it_s).AzGrad_trans_2D = AzGrad_trans_2D;
       AllRFtransMod(it_s).TecRegMap_line = TecRegMap_line;

    end
    
end

%% Plot
minAsG = -20; maxAsG = 20 ;deltaAsG = 2;
AsGticks = [minAsG:deltaAsG:maxAsG];
AsGscale = length(AsGticks)-1;
cmapAsG = slanCM('vanimo',AsGscale)%flipud(slanCM('holly',AsGscale));
cmapAsG(10,:) = [ 1 1 1];
cmapAsG(11,:) = [ 1 1 1];
szcmapAsG = size(cmapAsG,1);

%lengthunival = length(unique(TecRegMap));
minTec = 0; maxTec = 6;
cmapTec = flipud(slanCM('hawaii',6));
cmapTec(1,:) = [1 1 1];
cmapTec(2,:) = [0.5020    0.5020    0.5020];
cmapTec(3,:) = [0.8196    0.7804    0.7216];
cmapTec(4,:) = [0.8000    0.8000    0.8000];
cmapTec(5,:) = [1 1 1]; %[0.9412    0.9412    0.9412];
cmapTec(6,:) = [1    1    1];

Tecticks = [minTec:1:maxTec];
Tecscale = length(Tecticks)-1;
szcmapTec = size(cmapTec,1);

psz = 100;
fs=25;

%Figure (1)
figure(1)
set(gcf,'Position',[100,500,2000,1200])
clf
m_proj('robinson', 'clongitude', 0) 
hold on
hold on
m_pcolor(xq(:,:,1),yq(:,:,1),TecRegMap);
for ic = 1:length(S1)
        m_line(S1(ic).X, S1(ic).Y, 'color','k' , 'linewidth',1);  
end

for iR=1:size(RegionsCoord,1)
    if iR > 1
        n_shift = sum(ntransbyreg(1:iR-1));
    else 
       n_shift = 0;
    end
    for it=1:ntransbyreg(iR)
        it_s = it+n_shift;

        %tansect
        transectsLabel(it_s,1)
        [gctranslat gctranslon] = track2(methline,transects(it_s,3), transects(it_s,1),transects(it_s,4), transects(it_s,2),Refsphere,'degrees',npoints);
        m_line(gctranslon,gctranslat,'color','k', 'linewidth',2) %transect line
        m_scatter([transects(it_s,1) transects(it_s,2)],[transects(it_s,3) transects(it_s,4)],50,'MarkerFacecolor','k' , 'MarkerEdgecolor','k' ,'linewidth',2)
        m_text(transects(it_s,1)-1,transects(it_s,3),transectsLabel(it_s,1),'color','k' , 'fontsize',fs,'VerticalAlignment','top','HorizontalAlignment','right')%textlabel 
        m_text(transects(it_s,2)-1,transects(it_s,4),transectsLabel(it_s,2),'color','k' , 'fontsize',fs,'VerticalAlignment','top','HorizontalAlignment','right')%textlabel'

        %point near transect  
        TheTransectData = AllTransRFdata(it_s).RFdata;
        m_scatter(AllRFtransProj(it_s).RFtransProjLon,AllRFtransProj(it_s).RFtransProjLat,60,'Marker','*','MarkerFacecolor','k' , 'MarkerEdgecolor','k' ,'linewidth',1)%projection on transect
        m_scatter(TheTransectData.Longitude,TheTransectData.Latitude,20,'Marker','o','MarkerFacecolor','r' , 'MarkerEdgecolor','k' ,'linewidth',1) %the RFs matched with the transect
    end
end
m_grid('linestyle','-','ytick',[],'xtick',[],'tickdir','out','linewi',2,'gridcolor','k','backcolor','w','fontsize',fs)


caxis([minTec maxTec]);
colormap(gca,cmapTec);
h= colorbar('southoutside', 'fontsize', fs);
h.Limits = [1 4];
h.Ticks = [1.5 2.5 3.5];
TecRegticklabels = h.TickLabels;
TecRegticklabels{1} = 'C.';
TecRegticklabels{2} = 'PB&MC';
TecRegticklabels{3} = 'P.';
h.TickLabels = TecRegticklabels;
hpos = get(h,'Position')
hpos(4) = hpos(4) - 0.0005
hpos(3) = hpos(3) - 0.6
hpos(2) = hpos(2) - 0.05
hpos(1) = hpos(1) + 0.31
set(h,'position',hpos)
ylabel(h,'Regionalization','fontweight','bold','fontsize', fs+10);

%% Figure 2---Transect
figure(2)
set(gcf,'Position',[100,500,2000,1200])
clf
for iR=1:size(RegionsCoord,1)
    
    if iR > 1
        n_shift = sum(ntransbyreg(1:iR-1));
    else 
       n_shift = 0;
    end
    for it=1:ntransbyreg(iR)
        it_s = it+n_shift;
     

        %LVD
        LVDRFdata = AllTransRFdata(it_s).RFdata;
        trans_iLVD_An =find(~isnan(LVDRFdata.AsGradient_matchd_LVD));
        trans_iLVD_noAn =find(isnan(LVDRFdata.AsGradient_matchd_LVD));

        LVDAnDepth = LVDRFdata(trans_iLVD_An,:).Neg_Depth;
        LVDAnGrad = abs(LVDRFdata(trans_iLVD_An,:).AsGradient_matchd_LVD);
        ipLVDAnloc = AllRFtransProj(it_s).ipkst(trans_iLVD_An);

        LVDnoAnDepth = LVDRFdata(trans_iLVD_noAn,:).Neg_Depth;
        ipLVDnoAnloc = AllRFtransProj(it_s).ipkst(trans_iLVD_noAn);


        %HVD
        trans_iHVD =find(ismember(AllTransRFdata(it_s).RFdata.Category,["LVL","HVL"]));
        HVDRFdata = AllTransRFdata(it_s).RFdata(trans_iHVD,:);
        ipHVD = AllRFtransProj(it_s).ipkst(trans_iHVD);

        trans_iHVD_An =find(~isnan(HVDRFdata.AsGradient_matchd_HVD));
        trans_iHVD_noAn =find(isnan(HVDRFdata.AsGradient_matchd_HVD));
        
        HVDAnDepth = HVDRFdata(trans_iHVD_An,:).Pos_Depth;
        HVDAnGrad = abs(HVDRFdata(trans_iHVD_An,:).AsGradient_matchd_HVD);
        ipHVDAnloc = ipHVD(trans_iHVD_An);

        HVDnoAnDepth = HVDRFdata(trans_iHVD_noAn,:).Pos_Depth;
        ipHVDnoAnloc = ipHVD(trans_iHVD_noAn);



        subplot(4,3,it_s)
        %tansect
        imagesc(AllRFtransMod(it_s).xtrans2D(1,:), AllRFtransMod(it_s).ytrans2D(:,1),AllRFtransMod(it_s).dVsMap_trans_2D);
        hold on
        scatter([1 npoints],50*ones(2,1),100,'Marker', 'o','MarkerFaceColor','k','MarkerEdgeColor','k','linewidth',2);
        text([1 npoints+1],10*ones(2,1),transectsLabel(it_s,:),'color',"k",'fontsize',fs,'HorizontalAlignment','center');
        scatter(AllRFtransProj(it_s).ipkst,50*ones(length(AllRFtransProj(it_s).ipkst),1),80,'Marker', '*','MarkerFaceColor','k','MarkerEdgeColor','k','linewidth',2);

        %

        %Discontinuities
        scatter(ipLVDnoAnloc,LVDnoAnDepth  ,100,'Marker', 'o','MarkerFaceColor','w','MarkerEdgeColor','r','linewidth',2);
        scatter(ipHVDnoAnloc,HVDnoAnDepth  ,100,'Marker', 'o','MarkerFaceColor','w','MarkerEdgeColor','b','linewidth',2);

        for iLVDGrad =1:length(LVDAnGrad)
            codeLGrad = LVDAnGrad(iLVDGrad);
            normalized_value = (codeLGrad - min(AsGticks)) / (max(AsGticks) - min(AsGticks));
            idAsG = round(normalized_value * (szcmapAsG- 1)) + 1;
            AsGrgb = cmapAsG(idAsG, :);
            scatter(ipLVDAnloc(iLVDGrad),LVDAnDepth(iLVDGrad) ,100,'Marker', 'o','MarkerFaceColor','r','MarkerEdgeColor','r','linewidth',2);
        end

        for iHVDGrad =1:length(HVDAnGrad)
            codeHGrad = HVDAnGrad(iHVDGrad);
            normalized_value = (codeHGrad - min(AsGticks)) / (max(AsGticks) - min(AsGticks));
            idAsG = round(normalized_value * (szcmapAsG- 1)) + 1;
            AsGrgb = cmapAsG(idAsG, :);
            scatter(ipHVDAnloc(iHVDGrad),HVDAnDepth(iHVDGrad) ,100,'Marker', 'o','MarkerFaceColor','b','MarkerEdgeColor','b','linewidth',2);
        end


        valTec = AllRFtransMod(it_s).TecRegMap_line(AllRFtransProj(it_s).ipkst)
        for icp = 1:length(AllRFtransProj(it_s).ipkst)
            codeTec = abs(valTec(icp));

            normalized_value = (codeTec - min(Tecticks)) / (max(Tecticks) - min(Tecticks));
            idtec = round(normalized_value * (szcmapTec- 1)) + 1;
            Tecrgb = cmapTec(idtec, :);
            scatter(AllRFtransProj(it_s).ipkst(icp),35,150,'Marker', 's','MarkerFaceColor',Tecrgb,'MarkerEdgeColor','k','linewidth',1);
        end
        ax = gca;
        ax.Clipping = 'off'

        %color
        caxis([-4 4])
        cmap = slanCM('RdGy');
        colormap(gca,cmap)
        
        %label
        ylim([50 325])
        ylabel('Depth (km)','fontweight', 'bold', 'Fontsize', fs -10 );
        h= colorbar('eastoutside', 'fontsize', fs-10); 
        ylabel(h,'dVs(%)','fontweight', 'bold', 'Fontsize', fs -10 );
        set(gca,'xtick',[],'YMinorTick','on','fontsize',fs-10,'linewidth',2);
        box on
    end
end


%% Figure 3---Transect
figure(3)
set(gcf,'Position',[100,500,2000,1200])
clf
for iR=1:size(RegionsCoord,1)
    
    if iR > 1
        n_shift = sum(ntransbyreg(1:iR-1));
    else 
       n_shift = 0;
    end
    for it=1:ntransbyreg(iR)
        it_s = it+n_shift;


        %LVD
        LVDRFdata = AllTransRFdata(it_s).RFdata;
        trans_iLVD_An =find(~isnan(LVDRFdata.AsGradient_matchd_LVD));
        trans_iLVD_noAn =find(isnan(LVDRFdata.AsGradient_matchd_LVD));

        LVDAnDepth = LVDRFdata(trans_iLVD_An,:).Neg_Depth;
        LVDAnGrad = abs(LVDRFdata(trans_iLVD_An,:).AsGradient_matchd_LVD);
        ipLVDAnloc = AllRFtransProj(it_s).ipkst(trans_iLVD_An);

        LVDnoAnDepth = LVDRFdata(trans_iLVD_noAn,:).Neg_Depth;
        ipLVDnoAnloc = AllRFtransProj(it_s).ipkst(trans_iLVD_noAn);


        %HVD
        trans_iHVD =find(ismember(AllTransRFdata(it_s).RFdata.Category,["LVL","HVL"]));
        HVDRFdata = AllTransRFdata(it_s).RFdata(trans_iHVD,:);
        ipHVD = AllRFtransProj(it_s).ipkst(trans_iHVD);

        trans_iHVD_An =find(~isnan(HVDRFdata.AsGradient_matchd_HVD));
        trans_iHVD_noAn =find(isnan(HVDRFdata.AsGradient_matchd_HVD));
        
        HVDAnDepth = HVDRFdata(trans_iHVD_An,:).Pos_Depth;
        HVDAnGrad = abs(HVDRFdata(trans_iHVD_An,:).AsGradient_matchd_HVD);
        ipHVDAnloc = ipHVD(trans_iHVD_An);

        HVDnoAnDepth = HVDRFdata(trans_iHVD_noAn,:).Pos_Depth;
        ipHVDnoAnloc = ipHVD(trans_iHVD_noAn);


        subplot(4,3,it_s)
        %tansect
        imagesc(AllRFtransMod(it_s).xtrans2D(1,:), AllRFtransMod(it_s).ytrans2D(:,1),AllRFtransMod(it_s).AzGrad_trans_2D);
        hold on
        scatter([1 npoints],50*ones(2,1),100,'Marker', 'o','MarkerFaceColor','k','MarkerEdgeColor','k','linewidth',2);
        text([1 npoints+1],10*ones(2,1),transectsLabel(it_s,:),'color',"k",'fontsize',fs,'HorizontalAlignment','center');
        scatter(AllRFtransProj(it_s).ipkst,50*ones(length(AllRFtransProj(it_s).ipkst),1),80,'Marker', '*','MarkerFaceColor','k','MarkerEdgeColor','k','linewidth',2);

        %

        %Discontinuities
        scatter(ipLVDnoAnloc,LVDnoAnDepth  ,100,'Marker', 'o','MarkerFaceColor','w','MarkerEdgeColor','r','linewidth',2);
        scatter(ipHVDnoAnloc,HVDnoAnDepth  ,100,'Marker', 'o','MarkerFaceColor','w','MarkerEdgeColor','b','linewidth',2);

        for iLVDGrad =1:length(LVDAnGrad)
            codeLGrad = LVDAnGrad(iLVDGrad);
            normalized_value = (codeLGrad - min(AsGticks)) / (max(AsGticks) - min(AsGticks));
            idAsG = round(normalized_value * (szcmapAsG- 1)) + 1;
            AsGrgb = cmapAsG(idAsG, :);
            scatter(ipLVDAnloc(iLVDGrad),LVDAnDepth(iLVDGrad) ,100,'Marker', 'o','MarkerFaceColor','r','MarkerEdgeColor','r','linewidth',2);
        end

        for iHVDGrad =1:length(HVDAnGrad)
            codeHGrad = HVDAnGrad(iHVDGrad);
            normalized_value = (codeHGrad - min(AsGticks)) / (max(AsGticks) - min(AsGticks));
            idAsG = round(normalized_value * (szcmapAsG- 1)) + 1;
            AsGrgb = cmapAsG(idAsG, :);
            scatter(ipHVDAnloc(iHVDGrad),HVDAnDepth(iHVDGrad) ,100,'Marker', 'o','MarkerFaceColor','b','MarkerEdgeColor','b','linewidth',2);
        end

       

        valTec = AllRFtransMod(it_s).TecRegMap_line(AllRFtransProj(it_s).ipkst)
        for icp = 1:length(AllRFtransProj(it_s).ipkst)
            codeTec = abs(valTec(icp));

            normalized_value = (codeTec - min(Tecticks)) / (max(Tecticks) - min(Tecticks));
            idtec = round(normalized_value * (szcmapTec- 1)) + 1;
            Tecrgb = cmapTec(idtec, :);
            scatter(AllRFtransProj(it_s).ipkst(icp),35,150,'Marker', 's','MarkerFaceColor',Tecrgb,'MarkerEdgeColor','k','linewidth',1);
        end
        ax = gca;
        ax.Clipping = 'off'

        %color
        caxis([-5 5])
        cmap = slanCM('vanimo');
        colormap(gca,cmap)
        
        %label
        ylim([50 325])
        ylabel('Depth (km)','fontweight', 'bold', 'Fontsize', fs -10 );
        h= colorbar('eastoutside', 'fontsize', fs-10); 
        ylabel(h,'$\bf{d\phi/dz}$','Interpreter','latex','fontweight', 'bold', 'Fontsize', fs -5 );
        set(gca,'xtick',[],'YMinorTick','on','fontsize',fs-10,'linewidth',2);
        box on
    end
end

%%
saveas(figure(1),'./Figures/Global_Study/Final_Figure_S14_map.pdf')
saveas(figure(3),'./Figures/Global_Study/Final_Figure_S14_transect.pdf')
