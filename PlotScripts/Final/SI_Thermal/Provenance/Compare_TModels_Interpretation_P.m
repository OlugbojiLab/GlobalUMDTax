
clear 
close all
clc

addpath slanCM/


%% Adiabat Geotherm and Solidi
solidi = readtable('./Data/Thermal_Models_From_Liu/katz_solidi.csv');
adiabat = readtable('./Data/Thermal_Models_From_Liu/katz_adiabat.csv');
HF45_HP_0_4 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.4.txt');
HF45_HP_0_5 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.5.txt');
HF45_HP_0_6 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.6.txt');
HF45_HP_0_7 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.7.txt');

solidi_depth_km = solidi.km(4:end);
solidi_TLiq_C_ = solidi.TLiq_C_(4:end);
solidi_TSol_C_ = solidi.TSol_C_(4:end);
solidi_THydrSolidus = solidi.THydrSolidus(4:end);
adiabat_depth_km = adiabat.Depth_km;
adiabat_T_C = adiabat.T_C;

%interpolate
depth_minerl_interp = [min(solidi_depth_km):1:310]';
adiabat_depth_km_interp= [min(adiabat_depth_km):1:310]';
solidi_THydrSolidus_interp = interp1(solidi_depth_km,solidi_THydrSolidus,depth_minerl_interp,'linear','extrap');
solidi_TSol_C_interp = interp1(solidi_depth_km,solidi_TSol_C_,depth_minerl_interp,'linear','extrap');
solidi_TLiq_C_interp = interp1(solidi_depth_km,solidi_TLiq_C_,depth_minerl_interp,'linear','extrap');
adiabat_T_C_interp = interp1(adiabat_depth_km ,adiabat_T_C,adiabat_depth_km_interp,'linear','extrap');

 %
depth_minerl_interp = depth_minerl_interp(5:end);  
solidi_THydrSolidus_interp = solidi_THydrSolidus_interp(5:end);  
solidi_TSol_C_interp = solidi_TSol_C_interp(5:end); 
solidi_TLiq_C_interp = solidi_TLiq_C_interp(5:end);
TableModelValues = table(depth_minerl_interp, adiabat_depth_km_interp, solidi_THydrSolidus_interp,  solidi_TSol_C_interp,  solidi_TLiq_C_interp, adiabat_T_C_interp)

norm = solidi_TSol_C_interp;
solidi_THydrSolidus_norm = solidi_THydrSolidus_interp ./ norm; 
solidi_TSol_C_norm = solidi_TSol_C_interp ./norm;
solidi_TLiq_C_norm = solidi_TLiq_C_interp ./ norm;
adiabat_T_C_norm = adiabat_T_C_interp ./ norm;
tableModelsNorm = table(depth_minerl_interp, adiabat_depth_km_interp, solidi_THydrSolidus_norm,  solidi_TSol_C_norm,  solidi_TLiq_C_norm, adiabat_T_C_norm);

%% Get Category
TableT_CAM22_WINT = load('./Data/Models_CAM22_WINTERC/RFUMD_Temp_Depth_Global.mat').TableT_CAM22_WINT;
TableT_CAM22_WINT = sortrows(TableT_CAM22_WINT,5,'descend')
Layer_types = TableT_CAM22_WINT.Category;

%%
iLVL = find(ismember(Layer_types,"LVL"));
iHVL = find(ismember(Layer_types,"HVL"));
iLVD = find(ismember(Layer_types,"LVD"));

%
LVL_table = TableT_CAM22_WINT(iLVL,:);
HVL_table = TableT_CAM22_WINT(iHVL,:);
LVD_table = TableT_CAM22_WINT(iLVD,:);

%
iHVL2a =  find(HVL_table.N_depths >= 50  & HVL_table.N_depths < 140 & HVL_table.P_depths >= 90 & HVL_table.P_depths < 190)
HVL_table_2a = HVL_table(iHVL2a,:)
iLVL2a =  find(LVL_table.N_depths >= 50  & LVL_table.N_depths < 140 & LVL_table.P_depths >= 90 & LVL_table.P_depths < 190)
LVL_table_2a = LVL_table(iLVL2a,:)

%
iHVL3a =  find(HVL_table.N_depths >= 140  & HVL_table.N_depths <= 300 & HVL_table.P_depths >= min(HVL_table.P_depths) & HVL_table.P_depths < 190)
HVL_table_3a = HVL_table(iHVL3a,:)
iLVL3a =  find(LVL_table.N_depths >= 140  & LVL_table.N_depths <= 300 & LVL_table.P_depths >= min(HVL_table.P_depths) & LVL_table.P_depths < 190)
LVL_table_3a = LVL_table(iLVL3a,:)

%
iHVL2b =  find( HVL_table.P_depths >= 190 & HVL_table.P_depths <= 250) %HVL_table.N_depths >= 50  & HVL_table.N_depths <= 250 &
HVL_table_2b = HVL_table(iHVL2b,:)
iLVL2b =  find( LVL_table.P_depths >= 190 & LVL_table.P_depths <= 250) %LVL_table.N_depths >= 50  & LVL_table.N_depths <= 250 &
LVL_table_2b = LVL_table(iLVL2b,:)

%
iHVL1min_2min =  find(HVL_table.P_depths > 250 & HVL_table.P_depths <= 300) %HVL_table.N_depths >= 50  & HVL_table.N_depths <= 250 & 
HVL_table_1min_2min = HVL_table(iHVL1min_2min,:)
iLVL1min_2min =  find( LVL_table.P_depths > 250 & LVL_table.P_depths <= 300)%LVL_table.N_depths >= 50  & LVL_table.N_depths <= 250 &
LVL_table_1min_2min = LVL_table(iLVL1min_2min,:)
iLVD1min_2min=  find(LVD_table.P_depths > 250 & LVD_table.P_depths <= 300)
LVD_table_1min_2min= LVD_table(iLVD1min_2min,:)

%
Table2a = [HVL_table_2a;LVL_table_2a]
Table3a = [HVL_table_3a;LVL_table_3a]
Table2a_3a = [Table2a;Table3a]
Table2b = [HVL_table_2b;LVL_table_2b]
Table1min_2min = [HVL_table_1min_2min;LVL_table_1min_2min;LVD_table_1min_2min]

% Table2b(Table2b.Continents == "Africa",:)
% Table2a_3a(Table2a_3a.Continents == "Africa",:)
% Table1min_2min(Table1min_2min.Continents == "Africa",:)

% test =  [Table2a_3a; Table2b]
% test = test(test.Continents == "Africa",1)
% Tabletest1 = LVL_table(LVL_table.Continents == "Africa",:)
% Tabletest2 = HVL_table(HVL_table.Continents == "Africa",:)
% Tabletest = [Tabletest1;Tabletest2]
% find(~ismember(string(Tabletest.Station_names),string(table2array(test))))

%% Tables 2a 3a
%----regions for dry solidy
iR1 = find(Table2a_3a.T_P_solidus_norm_CAM22 < 1);
iR2 = find(Table2a_3a.T_P_solidus_norm_CAM22 >=1);
Table2a_3aR1 = Table2a_3a(iR1 ,:);
Table2a_3aR2 = Table2a_3a(iR2 ,:);

%----regions for 200 ppm
iRLW_1 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 < 0.95 & Table2a_3aR1.T_P_solidus_norm_WINT < 0.95);
iRLW_2 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 >= 0.95 & Table2a_3aR1.T_P_solidus_norm_WINT < 0.95);
iRLW_3 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 >= 0.95 & Table2a_3aR1.T_P_solidus_norm_WINT >= 0.95);
iRLW_4 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 < 0.95 & Table2a_3aR1.T_P_solidus_norm_WINT >= 0.95);

Table2a_3aRLW1 = Table2a_3aR1(iRLW_1,:);
Table2a_3aRLW2 = Table2a_3aR1(iRLW_2,:);
Table2a_3aRLW3 = Table2a_3aR1(iRLW_3,:);
Table2a_3aRLW4 = Table2a_3aR1(iRLW_4,:);

%----regions for vapor saturation
iRVS_1 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 < 0.8 & Table2a_3aR1.T_P_solidus_norm_WINT < 0.8);
iRVS_2 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 >= 0.8 & Table2a_3aR1.T_P_solidus_norm_WINT < 0.8);
iRVS_3 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 >= 0.8 & Table2a_3aR1.T_P_solidus_norm_WINT >= 0.8);
iRVS_4 = find(Table2a_3aR1.T_P_solidus_norm_CAM22 < 0.8 & Table2a_3aR1.T_P_solidus_norm_WINT >= 0.8);

Table2a_3aRVS1 = Table2a_3aR1(iRVS_1,:);
Table2a_3aRVS2 = Table2a_3aR1(iRVS_2,:);
Table2a_3aRVS3 = Table2a_3aR1(iRVS_3,:);
Table2a_3aRVS4 = Table2a_3aR1(iRVS_4,:);


%% Tables 2b
%----regions for dry solidy
iR1 = find(Table2b.T_P_solidus_norm_CAM22 < 1);
iR2 = find(Table2b.T_P_solidus_norm_CAM22 >=1);
Table2bR1 = Table2b(iR1 ,:);
Table2bR2 = Table2b(iR2 ,:);

%----regions for 200 ppm
iRLW_1 = find(Table2bR1.T_P_solidus_norm_CAM22 < 0.95 & Table2bR1.T_P_solidus_norm_WINT < 0.95);
iRLW_2 = find(Table2bR1.T_P_solidus_norm_CAM22 >= 0.95 & Table2bR1.T_P_solidus_norm_WINT < 0.95);
iRLW_3 = find(Table2bR1.T_P_solidus_norm_CAM22 >= 0.95 & Table2bR1.T_P_solidus_norm_WINT >= 0.95);
iRLW_4 = find(Table2bR1.T_P_solidus_norm_CAM22 < 0.95 & Table2bR1.T_P_solidus_norm_WINT >= 0.95);

Table2bRLW1 = Table2bR1(iRLW_1,:);
Table2bRLW2 = Table2bR1(iRLW_2,:);
Table2bRLW3 = Table2bR1(iRLW_3,:);
Table2bRLW4 = Table2bR1(iRLW_4,:);

%----regions for vapor saturation
iRVS_1 = find(Table2bR1.T_P_solidus_norm_CAM22 < 0.8 & Table2bR1.T_P_solidus_norm_WINT < 0.8);
iRVS_2 = find(Table2bR1.T_P_solidus_norm_CAM22 >= 0.8 & Table2bR1.T_P_solidus_norm_WINT < 0.8);
iRVS_3 = find(Table2bR1.T_P_solidus_norm_CAM22 >= 0.8 & Table2bR1.T_P_solidus_norm_WINT >= 0.8);
iRVS_4 = find(Table2bR1.T_P_solidus_norm_CAM22 < 0.8 & Table2bR1.T_P_solidus_norm_WINT >= 0.8);

Table2bRVS1 = Table2bR1(iRVS_1,:);
Table2bRVS2 = Table2bR1(iRVS_2,:);
Table2bRVS3 = Table2bR1(iRVS_3,:);
Table2bRVS4 = Table2bR1(iRVS_4,:);

%% Tables 1min2min
%----regions for dry solidy
iR1 = find(Table1min_2min.T_P_solidus_norm_CAM22 < 1);
iR2 = find(Table1min_2min.T_P_solidus_norm_CAM22 >=1);
Table1min_2minR1 = Table1min_2min(iR1 ,:);
Table1min_2minR2 = Table1min_2min(iR2 ,:);

%----regions for 200 ppm
iRLW_1 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 < 0.95 & Table1min_2minR1.T_P_solidus_norm_WINT < 0.95);
iRLW_2 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 >= 0.95 & Table1min_2minR1.T_P_solidus_norm_WINT < 0.95);
iRLW_3 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 >= 0.95 & Table1min_2minR1.T_P_solidus_norm_WINT >= 0.95);
iRLW_4 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 < 0.95 & Table1min_2minR1.T_P_solidus_norm_WINT >= 0.95);

Table1min_2minRLW1 = Table1min_2minR1(iRLW_1,:);
Table1min_2minRLW2 = Table1min_2minR1(iRLW_2,:);
Table1min_2minRLW3 = Table1min_2minR1(iRLW_3,:);
Table1min_2minRLW4 = Table1min_2minR1(iRLW_4,:);

%----regions for vapor saturation
iRVS_1 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 < 0.8 & Table1min_2minR1.T_P_solidus_norm_WINT < 0.8);
iRVS_2 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 >= 0.8 & Table1min_2minR1.T_P_solidus_norm_WINT < 0.8);
iRVS_3 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 >= 0.8 & Table1min_2minR1.T_P_solidus_norm_WINT >= 0.8);
iRVS_4 = find(Table1min_2minR1.T_P_solidus_norm_CAM22 < 0.8 & Table1min_2minR1.T_P_solidus_norm_WINT >= 0.8);

Table1min_2minRVS1 = Table1min_2minR1(iRVS_1,:);
Table1min_2minRVS2 = Table1min_2minR1(iRVS_2,:);
Table1min_2minRVS3 = Table1min_2minR1(iRVS_3,:);
Table1min_2minRVS4 = Table1min_2minR1(iRVS_4,:);


%% statitistics
% 
[p2a_3a_Temperature_P_CAM22,t2a_3a_Temperature_P_CAM22] = histcounts(Table2a_3a.Temperature_P_CAM22,'BinWidth',200, 'Normalization', 'count');
[p2a_3a_Temperature_P_WINT,t2a_3a_Temperature_P_WINT] = histcounts(Table2a_3a.Temperature_P_WINT ,'BinWidth',200, 'Normalization', 'count');

% 
[p2b_Temperature_P_CAM22,t2b_Temperature_P_CAM22] = histcounts(Table2b.Temperature_P_CAM22,'BinWidth',50, 'Normalization', 'count');
[p2b_Temperature_P_WINT,t2b_Temperature_P_WINT] = histcounts(Table2b.Temperature_P_WINT ,'BinWidth',50, 'Normalization', 'count');

% 
[p1min_2min_Temperature_P_CAM22,t1min_2min_Temperature_P_CAM22] = histcounts(Table1min_2min.Temperature_P_CAM22,'BinWidth',50, 'Normalization', 'count');
[p1min_2min_Temperature_P_WINT,t1min_2min_Temperature_P_WINT] = histcounts(Table1min_2min.Temperature_P_WINT ,'BinWidth',50, 'Normalization', 'count');

%% Histogram  
percent2a_3aR1 = (size(Table2a_3aR1,1) / size(Table2a_3a,1))*100
percent2a_3aR2 = (size(Table2a_3aR2,1) / size(Table2a_3a,1))*100
percent2a_3astack = [round(percent2a_3aR1,0) round(percent2a_3aR2,0)]

percent2a_3aRLW1 = (size(Table2a_3aRLW1,1) / size(Table2a_3a,1))*100 
percent2a_3aRLW2 = (size(Table2a_3aRLW2,1) / size(Table2a_3a,1))*100
percent2a_3aRLW3 = (size(Table2a_3aRLW3,1) / size(Table2a_3a,1))*100
percent2a_3aRLW4 = (size(Table2a_3aRLW4,1) / size(Table2a_3a,1))*100
percent2a_3aRLWstack = [round(percent2a_3aRLW1,0) round(percent2a_3aRLW2,2)  round(percent2a_3aRLW3,2)  round(percent2a_3aRLW4,2) round(percent2a_3aR2,2)]



percent2a_3aRVS1 = (size(Table2a_3aRVS1,1) / size(Table2a_3a,1))*100
percent2a_3aRVS2 = (size(Table2a_3aRVS2,1) / size(Table2a_3a,1))*100
percent2a_3aRVS3 = (size(Table2a_3aRVS3,1) / size(Table2a_3a,1))*100
percent2a_3aRVS4 = (size(Table2a_3aRVS4,1) / size(Table2a_3a,1))*100
percent2a_3aRVSstack = [round(percent2a_3aRVS1,1) round(percent2a_3aRVS2,1)  round(percent2a_3aRVS3,1)  round(percent2a_3aRVS4,1)  round(percent2a_3aR2,0)]

%
percent2bR1 = (size(Table2bR1,1) / size(Table2b,1))*100
percent2bstack = [round(percent2bR1,0)]

percent2bRLW1 = (size(Table2bRLW1,1) / size(Table2b,1))*100
percent2bRLW2 = (size(Table2bRLW2,1) / size(Table2b,1))*100
percent2bRLW3 = (size(Table2bRLW3,1) / size(Table2b,1))*100
percent2bRLW4 = (size(Table2bRLW4,1) / size(Table2b,1))*100
percent2bRLWstack = [round(percent2bRLW1,0) round(percent2bRLW2,0)  round(percent2bRLW3,0)  round(percent2bRLW4,0)]

percent2bRVS1 = (size(Table2bRVS1,1) / size(Table2b,1))*100
percent2bRVS2 = (size(Table2bRVS2,1) / size(Table2b,1))*100
percent2bRVS3 = (size(Table2bRVS3,1) / size(Table2b,1))*100
percent2bRVS4 = (size(Table2bRVS4,1) / size(Table2b,1))*100
percent2bRVSstack = [round(percent2bRVS1,0) round(percent2bRVS2,0)  round(percent2bRVS3,0)  round(percent2bRVS4,0)]

%
percent1min_2minR1 = (size(Table1min_2minR1,1) / size(Table1min_2min,1))*100
percent1min_2minstack = [round(percent1min_2minR1,0)]

percent1min_2minRLW1 = (size(Table1min_2minRLW1,1) / size(Table1min_2min,1))*100
percent1min_2minRLW2 = (size(Table1min_2minRLW2,1) / size(Table1min_2min,1))*100
percent1min_2minRLW3 = (size(Table1min_2minRLW3,1) / size(Table1min_2min,1))*100
percent1min_2minRLW4 = (size(Table1min_2minRLW4,1) / size(Table1min_2min,1))*100
percent1min_2minRLWstack = [round(percent2bRLW1,0) round(percent2bRLW2,0)  round(percent2bRLW3,0)  round(percent2bRLW4,0)]

percent1min_2minRVS1 = (size(Table1min_2minRVS1,1) / size(Table1min_2min,1))*100
percent1min_2minRVS2 = (size(Table1min_2minRVS2,1) / size(Table1min_2min,1))*100
percent1min_2minRVS3 = (size(Table1min_2minRVS3,1) / size(Table1min_2min,1))*100
percent1min_2minRVS4 = (size(Table1min_2minRVS4,1) / size(Table1min_2min,1))*100
percent1min_2minRVSstack = [round(percent1min_2minRVS1,0) round(percent1min_2minRVS2,0)  round(percent1min_2minRVS3,0)  round(percent1min_2minRVS4,0)]

%%
fs=26

%% verification plot 1
figure(1)
clf
set(gcf,'Position',[200,500,2000,700])
subplot(1,2,1)
scatter(Table2a.N_depths,Table2a.P_depths,50,"Marker",'o',"MarkerFaceColor",'r')
hold on
scatter(Table3a.N_depths,Table3a.P_depths,50,"Marker",'o',"MarkerFaceColor",'y')
scatter(Table2b.N_depths,Table2b.P_depths,50,"Marker",'o',"MarkerFaceColor",'g')
scatter(Table1min_2min.N_depths,Table1min_2min.P_depths,50,"Marker",'o',"MarkerFaceColor",'b')

line([35,350],[35,350], 'Linewidth',2,'color','k')
xlim([35 350])
ylim([35 350])

subplot(1,2,2)
scatter(Table2a_3a.N_depths,Table2a_3a.P_depths,50,"Marker",'o',"MarkerFaceColor",'k')
hold on
scatter(Table2b.N_depths,Table2b.P_depths,50,"Marker",'o',"MarkerFaceColor",'r')
scatter(Table1min_2min.N_depths,Table1min_2min.P_depths,50,"Marker",'o',"MarkerFaceColor",'b')

line([35,350],[35,350], 'Linewidth',2,'color','k')
xlim([35 350])
ylim([35 350])

%% verification plot 2
figure(2)
clf
set(gcf,'Position',[200,500,2000,1500])
subplot(2,3,1)

scatter(Table2a_3aRLW1.T_P_solidus_norm_CAM22,Table2a_3aRLW1.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'g',"MarkerEdgeColor",'k')
hold on
scatter(Table2a_3aRLW2.T_P_solidus_norm_CAM22,Table2a_3aRLW2.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2a_3aRLW3.T_P_solidus_norm_CAM22,Table2a_3aRLW3.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2a_3aRLW4.T_P_solidus_norm_CAM22,Table2a_3aRLW4.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')

line([0,2],[0,2], 'Linewidth',2,'color','k')

xw = xline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')
yw = yline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')


xw.FontSize = fs + 5
yw.FontSize = fs + 5
xw.LabelVerticalAlignment = 'bottom';
xw.LabelHorizontalAlignment = 'center';
yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'left';

scatter(0.5,0.3,250,'marker','o','MarkerFaceColor','r','MarkerEdgeColor','k')
text(0.525,0.3,"Melt",'FontWeight','bold','fontsize',fs)
scatter(0.5,0.2,250,'marker','o','MarkerFaceColor','g','MarkerEdgeColor','g')
text(0.525,0.2,"No melt",'FontWeight','bold','fontsize',fs)


xticks([0,0.95])
yticks([0.95])
xlim([0,1]); ylim([0 1])
%xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
title('Tz/Ts at [150±52] km, R1','FontWeight','bold','fontsize',fs, 'interpreter', 'tex')
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on




subplot(2,3,4)

scatter(Table2a_3aRVS1.T_P_solidus_norm_CAM22,Table2a_3aRVS1.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'g',"MarkerEdgeColor",'k')
hold on
scatter(Table2a_3aRVS2.T_P_solidus_norm_CAM22,Table2a_3aRVS2.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2a_3aRVS3.T_P_solidus_norm_CAM22,Table2a_3aRVS3.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2a_3aRVS4.T_P_solidus_norm_CAM22,Table2a_3aRVS4.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')

line([0,2],[0,2], 'Linewidth',2,'color','k')

xw = xline(0.8,'--',{'Vapor saturation'},'linewidth',2,'Interpreter','tex')
yw = yline(0.8,'--',{'Vapor saturation'},'linewidth',2,'Interpreter','tex')


xw.FontSize = fs + 5
yw.FontSize = fs + 5
xw.LabelVerticalAlignment = 'bottom';
xw.LabelHorizontalAlignment = 'center';
yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'left';


xticks([0,0.8])
yticks([0.8])
xlim([0,1]); ylim([0 1])
xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
%title('R1 at 50-140 km','FontWeight','bold','fontsize',fs, 'interpreter', 'tex')
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on



subplot(2,3,2)
scatter(Table2bRLW1.T_P_solidus_norm_CAM22,Table2bRLW1.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'g',"MarkerEdgeColor",'k')
hold on
scatter(Table2bRLW2.T_P_solidus_norm_CAM22,Table2bRLW2.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2bRLW3.T_P_solidus_norm_CAM22,Table2bRLW3.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2bRLW4.T_P_solidus_norm_CAM22,Table2bRLW4.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')

line([0,2],[0,2], 'Linewidth',2,'color','k')

xw = xline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')
yw = yline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')


xw.FontSize = fs + 5
yw.FontSize = fs + 5
xw.LabelVerticalAlignment = 'bottom';
xw.LabelHorizontalAlignment = 'center';
yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'left';


xticks([0,0.95])
yticks([0.95])
xlim([0,1]); ylim([0 1])
%xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
%ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
title('Tz/Ts at [225±30] km, R1','FontWeight','bold','fontsize',fs, 'interpreter', 'tex')
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on




subplot(2,3,5)
scatter(Table2bRVS1.T_P_solidus_norm_CAM22,Table2bRVS1.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'g',"MarkerEdgeColor",'k')
hold on
scatter(Table2bRVS2.T_P_solidus_norm_CAM22,Table2bRVS2.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2bRVS3.T_P_solidus_norm_CAM22,Table2bRVS3.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table2bRVS4.T_P_solidus_norm_CAM22,Table2bRVS4.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')

line([0,2],[0,2], 'Linewidth',2,'color','k')

xw = xline(0.8,'--',{'Vapor saturation'},'linewidth',2,'Interpreter','tex')
yw = yline(0.8,'--',{'Vapor saturation'},'linewidth',2,'Interpreter','tex')


xw.FontSize = fs + 5
yw.FontSize = fs + 5
xw.LabelVerticalAlignment = 'bottom';
xw.LabelHorizontalAlignment = 'center';
yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'left';


xticks([0,0.8])
yticks([0.8])
xlim([0,1]); ylim([0 1])
xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
%ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
%title('R1 at 50-140 km','FontWeight','bold','fontsize',fs, 'interpreter', 'tex')
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on






subplot(2,3,3)
scatter(Table1min_2minRLW1.T_P_solidus_norm_CAM22,Table1min_2minRLW1.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'g',"MarkerEdgeColor",'k')
hold on
scatter(Table1min_2minRLW2.T_P_solidus_norm_CAM22,Table1min_2minRLW2.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table1min_2minRLW3.T_P_solidus_norm_CAM22,Table1min_2minRLW3.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table1min_2minRLW4.T_P_solidus_norm_CAM22,Table1min_2minRLW4.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')

line([0,2],[0,2], 'Linewidth',2,'color','k')

xw = xline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')
yw = yline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')


xw.FontSize = fs + 5
yw.FontSize = fs + 5
xw.LabelVerticalAlignment = 'bottom';
xw.LabelHorizontalAlignment = 'center';
yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'left';

% scatter(0.5,0.3,250,'marker','o','MarkerFaceColor','k','MarkerEdgeColor','k')
% text(0.525,0.3,"Melt",'FontWeight','bold','fontsize',fs)
% scatter(0.5,0.2,250,'marker','o','MarkerFaceColor','g','MarkerEdgeColor','g')
% text(0.525,0.2,"No melt",'FontWeight','bold','fontsize',fs)


xticks([0,0.95])
yticks([0.95])
xlim([0,1]); ylim([0 1])
%xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
%ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
title('Tz/Ts at [275±25] km, R1','FontWeight','bold','fontsize',fs, 'interpreter', 'tex')
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on



subplot(2,3,6)
scatter(Table1min_2minRVS1.T_P_solidus_norm_CAM22,Table1min_2minRVS1.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'g',"MarkerEdgeColor",'k')
hold on
scatter(Table1min_2minRVS2.T_P_solidus_norm_CAM22,Table1min_2minRVS2.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table1min_2minRVS3.T_P_solidus_norm_CAM22,Table1min_2minRVS3.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')
scatter(Table1min_2minRVS4.T_P_solidus_norm_CAM22,Table1min_2minRVS4.T_P_solidus_norm_WINT,200,"Marker",'o',"MarkerFaceColor",'r',"MarkerEdgeColor",'k')

line([0,2],[0,2], 'Linewidth',2,'color','k')

xw = xline(0.8,'--',{'Vapor saturation'},'linewidth',2,'Interpreter','tex')
yw = yline(0.8,'--',{'Vapor saturation'},'linewidth',2,'Interpreter','tex')


xw.FontSize = fs + 5
yw.FontSize = fs + 5
xw.LabelVerticalAlignment = 'bottom';
xw.LabelHorizontalAlignment = 'center';
yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'left';


xticks([0,0.8])
yticks([0.8])
xlim([0,1]); ylim([0 1])
xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
%ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
%title('R1 at 50-140 km','FontWeight','bold','fontsize',fs, 'interpreter', 'tex')
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on




%% save
dataTname = strcat("./Data/GlobalVs_Models/DataTGlobal_P_50_300_km")
save(dataTname,...
    'Table2a_3aR1', 'Table2a_3aR2','Table2bR1',...
    'Table1min_2minR1',...
    'Table2a_3aRLW1', 'Table2a_3aRLW2', 'Table2a_3aRLW3', 'Table2a_3aRLW4',...
    'Table2a_3aRVS1', 'Table2a_3aRVS2', 'Table2a_3aRVS3', 'Table2a_3aRVS4',...
    'Table2bRLW1', 'Table2bRLW2', 'Table2bRLW3', 'Table2bRLW4',...
    'Table2bRVS1', 'Table2bRVS2', 'Table2bRVS3', 'Table2bRVS4',...
    'Table1min_2minRLW1', 'Table1min_2minRLW2', 'Table1min_2minRLW3', 'Table1min_2minRLW4',...
    'Table1min_2minRVS1', 'Table1min_2minRVS2', 'Table1min_2minRVS3', 'Table1min_2minRVS4','-v7.3')

%%
figure(3)
clf
set(gcf,'Position',[200,500,2000,1500])

pos1 = [0.07 0.43 0.4 0.52];
ax1 = subplot('Position',pos1)


R = corrcoef(Table2a_3a.T_P_solidus_norm_CAM22,Table2a_3a.T_P_solidus_norm_WINT)
R = round(R(2,1),2)
d=densityScatterChart(Table2a_3a.T_P_solidus_norm_CAM22,Table2a_3a.T_P_solidus_norm_WINT);
[tcl11,ax11,scat] = unmanage(d)
scat.SizeData = 200
colormap(ax11,slanCM('eclipse'))
h=ax11.Colorbar
h.Limits = [1 max(scat.CData)]
ylabel(h,'Density','fontsize',fs+10,'FontWeight','bold')
tcl11.Interruptible = 'off'
line([0,2],[0,2], 'Linewidth',2,'color','k')
hold on
scatter(1.05,1.9,250,'marker','o','MarkerFaceColor','r','MarkerEdgeColor','k')
text(1.1,1.9,"Melt",'FontWeight','bold','fontsize',fs)
scatter(1.05,1.8,250,'marker','o','MarkerFaceColor','g','MarkerEdgeColor','g')
text(1.1,1.8,"No melt",'FontWeight','bold','fontsize',fs)
Rname = strcat("R = ", num2str(R))
text(0.4,0.3,Rname,'FontWeight','bold','fontsize',fs+5)


xw = xline(0.95,'--',{'200 ppm H_{2}O (w)'},'linewidth',2,'Interpreter','tex')
yw = yline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')
xl = xline(1,'k-',{'Dry solidi (ds)'},'linewidth',2)
yl =yline(1,'k-',{'Dry solidi'},'linewidth',2)
xr1 = xline(0.8,'k--',{'Vapor saturation (vs)'},'linewidth',2)
yr1 = yline(0.8,'k--',{'Vapor saturation'},'linewidth',2)

xw.FontSize = fs + 5
yw.FontSize = fs + 5
xl.FontSize = fs + 5
yl.FontSize = fs + 5
xr1.FontSize = fs + 5
yr1.FontSize = fs + 5
xw.LabelVerticalAlignment = 'top';
xw.LabelHorizontalAlignment = 'center';
xr1.LabelVerticalAlignment = 'top';
xr1.LabelHorizontalAlignment = 'center';

yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'right';
xl.LabelVerticalAlignment = 'bottom';
xl.LabelHorizontalAlignment = 'center';
yl.LabelVerticalAlignment = 'middle';
yl.LabelHorizontalAlignment = 'left';
yr1.LabelVerticalAlignment = 'middle';
yr1.LabelHorizontalAlignment = 'right';

t =  annotation('textbox',[.0425 .166 .1 .3],'String',' R1','FitBoxToText','on','FontWeight','bold','color','k','BackgroundColor','w' )
t.FontSize = fs+5;
t.HorizontalAlignment = 'center'

t =  annotation('textbox',[0.3975 .166 .1 .3],'String',' R2','FitBoxToText','on','FontWeight','bold','color','k','BackgroundColor','w' )
t.FontSize = fs+5;
t.HorizontalAlignment = 'center'


xticks([0,1,2,3])
yticks([1,2,3])
xlim([0,2]); ylim([0,2])
xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
title('Tz/Ts at [150±52] km','FontWeight','bold','fontsize',fs)
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on




%%
pos2 = [0.55 0.43 0.4 0.52];
ax2 = axes('Position',pos2)

R = corrcoef(Table2b.T_P_solidus_norm_CAM22,Table2b.T_P_solidus_norm_WINT)
R = round(R(2,1),2)
d=densityScatterChart(Table2b.T_P_solidus_norm_CAM22,Table2b.T_P_solidus_norm_WINT);
[tcl11,ax12,scat] = unmanage(d)

hold on
scat.SizeData = 200
colormap(ax12,slanCM('eclipse'))
h=ax12.Colorbar
h.Limits = [1 max(scat.CData)]
%h.Ticks = 1:1:5

ylabel(h,'Density','fontsize',fs+10,'FontWeight','bold')
tcl11.Interruptible = 'off'
line([0,2],[0,2], 'Linewidth',2,'color','k')

xw = xline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')
yw = yline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')
xl = xline(1,'k-',{'Dry solidi'},'linewidth',2)
yl =yline(1,'k-',{'Dry solidi'},'linewidth',2)
xr1 = xline(0.8,'k--',{'Vapor saturation'},'linewidth',2)
yr1 = yline(0.8,'k--',{'Vapor saturation'},'linewidth',2)

xw.FontSize = fs + 5
yw.FontSize = fs + 5
xl.FontSize = fs + 5
yl.FontSize = fs + 5
xr1.FontSize = fs + 5
yr1.FontSize = fs + 5
xw.LabelVerticalAlignment = 'top';
xw.LabelHorizontalAlignment = 'center';
xr1.LabelVerticalAlignment = 'top';
xr1.LabelHorizontalAlignment = 'center';

yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'right';
xl.LabelVerticalAlignment = 'bottom';
xl.LabelHorizontalAlignment = 'center';
yl.LabelVerticalAlignment = 'middle';
yl.LabelHorizontalAlignment = 'left';
yr1.LabelVerticalAlignment = 'middle';
yr1.LabelHorizontalAlignment = 'right';

t =  annotation('textbox',[.5225 .166 .1 .3],'String',' R1','FitBoxToText','on','FontWeight','bold','color','k','BackgroundColor','w' )
t.FontSize = fs+5;
t.HorizontalAlignment = 'center'
Rname = strcat("R = ", num2str(R))
text(0.4,0.3,Rname,'FontWeight','bold','fontsize',fs+5)


xticks([0,1,2,3])
yticks([1,2,3])
xlim([0,2]); ylim([0,2])
xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
%ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
title('Tz/Ts at [225±30] km','FontWeight','bold','fontsize',fs)
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on

%% Histogram plot 
%
pos = [0.07 0.07 0.4 0.14];
axes('Position',pos)

plot(t2a_3a_Temperature_P_CAM22(1:end-1)+100,p2a_3a_Temperature_P_CAM22,'linewidth',4,'linestyle','-','color','k')
hold on
plot(t2a_3a_Temperature_P_WINT(1:end-1)+100,p2a_3a_Temperature_P_WINT ,'linewidth',4,'linestyle','-.','color','k')


xlim([0,2000])
box on
grid on
grid minor
xlabel('Temperatures (°C)','FontWeight','bold','fontsize',fs+10)
ylabel('Count','FontWeight','bold','fontsize',fs+10)
set(gca,'fontsize',fs,'XMinorTick','on','LineWidth', 2)



%
pos = [0.55 0.07 0.4 0.14];
axes('Position',pos)
plot(t2b_Temperature_P_CAM22(1:end-1)+100,p2b_Temperature_P_CAM22,'linewidth',4,'linestyle','-','color','k')
hold on
plot(t2b_Temperature_P_WINT(1:end-1)+100,p2b_Temperature_P_WINT,'linewidth',4,'linestyle','-.','color','k')

legend({"CAM22","WINTERC-G"},'location','northwest','FontWeight','bold','fontsize',fs)
xlim([0,2000])
box on
grid on
grid minor
xlabel('Temperatures (°C)','FontWeight','bold','fontsize',fs+10)
set(gca,'fontsize',fs,'XMinorTick','on','LineWidth', 2)


%% Histogram 2a_3a
pos = [0.107 0.77 0.1 0.15];
axes('Position',pos)
bh = bar(1,percent2a_3astack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
bh(2).FaceColor = 'r'
bh(2).EdgeColor = 'r'
bh(2).BarWidth = 0.5
hold on
y1 = bh(1).YEndPoints / 2
y2 = (bh(2).YEndPoints + bh(1).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(bh(1).YData),'fontsize',fs-5,'fontweight','bold')
text(bh(2).XData+0.4,y2,num2str(bh(2).YData),'fontsize',fs-5,'fontweight','bold')

hold on
bh = bar(3,percent2a_3aRLWstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
bh(2).FaceColor = 'r'
bh(2).EdgeColor = 'r'
bh(2).BarWidth = 0.5
bh(3).FaceColor = 'r'
bh(3).EdgeColor = 'r'
bh(3).BarWidth = 0.5
bh(4).FaceColor = 'r'
bh(4).EdgeColor = 'r'
bh(4).BarWidth = 0.5
bh(5).FaceColor = 'r'
bh(5).EdgeColor = 'r'
bh(5).BarWidth = 0.5


y1 = bh(1).YEndPoints / 2
y2 = (bh(1).YEndPoints + bh(5).YEndPoints ) / 2
%y3 = (bh(3).YEndPoints + bh(2).YEndPoints) / 2
%y4 = (bh(4).YEndPoints + bh(3).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(bh(1).YData),'fontsize',fs-5,'fontweight','bold')
text(bh(2).XData+0.4,y2,num2str(round(bh(2).YData + bh(3).YData + bh(4).YData + bh(5).YData ,0)),'fontsize',fs-5,'fontweight','bold')
%text(bh(3).XData+0.4,y3,num2str(bh(3).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(4).XData+0.4,y4,num2str(bh(4).YData),'fontsize',fs-5,'fontweight','bold')

bh = bar(5,percent2a_3aRVSstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
bh(2).FaceColor = 'r'
bh(2).EdgeColor = 'r'
bh(2).BarWidth = 0.5
bh(3).FaceColor = 'r'
bh(3).EdgeColor = 'r'
bh(3).BarWidth = 0.5
bh(4).FaceColor = 'r'
bh(4).EdgeColor = 'r'
bh(4).BarWidth = 0.5
bh(5).FaceColor = 'r'
bh(5).EdgeColor = 'r'
bh(5).BarWidth = 0.5

y1 = bh(1).YEndPoints / 2
y2 = (bh(1).YEndPoints + bh(5).YEndPoints ) / 2
%y3 = (bh(3).YEndPoints + bh(2).YEndPoints) / 2
%y4 = (bh(4).YEndPoints + bh(3).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(round(bh(1).YData),2),'fontsize',fs-5,'fontweight','bold')
text(bh(2).XData+0.4,y2,num2str(round(bh(2).YData + bh(3).YData + bh(4).YData + bh(5).YData ,0)),'fontsize',fs-5,'fontweight','bold')
%text(bh(3).XData+0.4,y3,num2str(bh(3).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(4).XData+0.4,y4,num2str(bh(4).YData),'fontsize',fs-5,'fontweight','bold')


box on


xlim([0.5 7])
ylabel('Percentage','fontsize',fs-5,'fontweight','bold')
xlabel('Referencial Value','fontsize',fs-5,'fontweight','bold')
set(gca,'fontsize',fs-5,'XMinorTick','off','LineWidth', 2,'ytick', 20:20:100,'xtick',[1,3,5],'xticklabels',["ds","w", "vs"])

%% Histogram 2b

pos = [0.587 0.77 0.1 0.15];
axes('Position',pos)

bh = bar(1,percent2bstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
% bh(2).FaceColor = [0 0 0]
% bh(2).EdgeColor = [0 0 0]
% bh(2).BarWidth = 0.5
hold on
y1 = bh(1).YEndPoints / 2
%y2 = (bh(2).YEndPoints + bh(1).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(bh(1).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(2).XData+0.4,y2,num2str(bh(2).YData),'fontsize',fs-5,'fontweight','bold')

hold on
bh = bar(3,percent2bRLWstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
bh(2).FaceColor = 'b'
bh(2).EdgeColor = 'b'
bh(2).BarWidth = 0.5
bh(3).FaceColor = [0.8500 0.3250 0.0980]
bh(3).EdgeColor = [0.8500 0.3250 0.0980]
bh(3).BarWidth = 0.5
bh(4).FaceColor = [0.3010 0.7450 0.9330]
bh(4).EdgeColor = [0.3010 0.7450 0.9330]
bh(4).BarWidth = 0.5

y1 = bh(1).YEndPoints / 2
% y2 = (bh(2).YEndPoints + bh(1).YEndPoints) / 2
% y3 = (bh(3).YEndPoints + bh(2).YEndPoints) / 2
% y4 = (bh(4).YEndPoints + bh(3).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(bh(1).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(2).XData+0.4,y2,num2str(bh(2).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(3).XData+0.4,y3,num2str(bh(3).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(4).XData+0.4,y4,num2str(bh(4).YData),'fontsize',fs-5,'fontweight','bold')

bh = bar(5,percent2bRVSstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
bh(2).FaceColor = 'r'
bh(2).EdgeColor = 'r'
bh(2).BarWidth = 0.5
bh(3).FaceColor = 'r'
bh(3).EdgeColor = 'r'
bh(3).BarWidth = 0.5
bh(4).FaceColor = 'r'
bh(4).EdgeColor = 'r'
bh(4).BarWidth = 0.5

y1 = bh(1).YEndPoints / 2
y2 = (bh(1).YEndPoints + bh(4).YEndPoints ) / 2
%y3 = (bh(3).YEndPoints + bh(2).YEndPoints) / 2
%y4 = (bh(4).YEndPoints + bh(3).YEndPoints) / 2
%text(bh(1).XData+0.4,y1,num2str(bh(1).YData),'fontsize',fs-5,'fontweight','bold')
text(bh(2).XData+0.4,y2,num2str(bh(2).YData + bh(4).YData + bh(3).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(3).XData+0.4,y3,num2str(bh(3).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(4).XData+0.4,y4,num2str(bh(4).YData),'fontsize',fs-5,'fontweight','bold')


box on


xlim([0.5 7])
ylabel('Percentage','fontsize',fs-5,'fontweight','bold')
xlabel('Referencial Value','fontsize',fs-5,'fontweight','bold')
set(gca,'fontsize',fs-5,'XMinorTick','off','LineWidth', 2,'ytick', 20:20:100,'xtick',[1,3,5],'xticklabels',["ds","w", "vs"])



%%
figure(4)
clf
set(gcf,'Position',[200,500,2000,1500])

pos1 = [0.07 0.43 0.4 0.52];
ax1 = subplot('Position',pos1)


R = corrcoef(Table1min_2min.T_P_solidus_norm_CAM22,Table1min_2min.T_P_solidus_norm_WINT)
R = round(R(2,1),2)
d=densityScatterChart(Table1min_2min.T_P_solidus_norm_CAM22,Table1min_2min.T_P_solidus_norm_WINT);
[tcl11,ax11,scat] = unmanage(d)
scat.SizeData = 200
colormap(ax11,slanCM('eclipse'))
h=ax11.Colorbar
h.Limits = [1 max(scat.CData)]
ylabel(h,'Density','fontsize',fs+10,'FontWeight','bold')
tcl11.Interruptible = 'off'
line([0,2],[0,2], 'Linewidth',2,'color','k')
hold on
scatter(1.05,1.9,250,'marker','o','MarkerFaceColor','r','MarkerEdgeColor','k')
text(1.1,1.9,"Melt",'FontWeight','bold','fontsize',fs)
scatter(1.05,1.8,250,'marker','o','MarkerFaceColor','g','MarkerEdgeColor','g')
text(1.1,1.8,"No melt",'FontWeight','bold','fontsize',fs)
Rname = strcat("R = ", num2str(R))
text(0.4,0.3,Rname,'FontWeight','bold','fontsize',fs+5)


xw = xline(0.95,'--',{'200 ppm H_{2}O (w)'},'linewidth',2,'Interpreter','tex')
yw = yline(0.95,'--',{'200 ppm H_{2}O'},'linewidth',2,'Interpreter','tex')
xl = xline(1,'k-',{'Dry solidi (ds)'},'linewidth',2)
yl =yline(1,'k-',{'Dry solidi'},'linewidth',2)
xr1 = xline(0.8,'k--',{'Vapor saturation (vs)'},'linewidth',2)
yr1 = yline(0.8,'k--',{'Vapor saturation'},'linewidth',2)

xw.FontSize = fs + 5
yw.FontSize = fs + 5
xl.FontSize = fs + 5
yl.FontSize = fs + 5
xr1.FontSize = fs + 5
yr1.FontSize = fs + 5
xw.LabelVerticalAlignment = 'top';
xw.LabelHorizontalAlignment = 'center';
xr1.LabelVerticalAlignment = 'top';
xr1.LabelHorizontalAlignment = 'center';

yw.LabelVerticalAlignment = 'middle';
yw.LabelHorizontalAlignment = 'right';
xl.LabelVerticalAlignment = 'bottom';
xl.LabelHorizontalAlignment = 'center';
yl.LabelVerticalAlignment = 'middle';
yl.LabelHorizontalAlignment = 'left';
yr1.LabelVerticalAlignment = 'middle';
yr1.LabelHorizontalAlignment = 'right';

t =  annotation('textbox',[.0425 .166 .1 .3],'String',' R1','FitBoxToText','on','FontWeight','bold','color','k','BackgroundColor','w' )
t.FontSize = fs+5;
t.HorizontalAlignment = 'center'

t =  annotation('textbox',[0.3975 .166 .1 .3],'String',' R2','FitBoxToText','on','FontWeight','bold','color','k','BackgroundColor','w' )
t.FontSize = fs+5;
t.HorizontalAlignment = 'center'


xticks([0,1,2,3])
yticks([1,2,3])
xlim([0,2]); ylim([0,2])
xlabel('CAM-22','FontWeight','bold','fontsize',fs+10)
ylabel('WINTERC-G','FontWeight','bold','fontsize',fs+10)
%legend({'LVL','HVL','LVD'},'Location','northwest')
title('Tz/Ts at [275±25] km','FontWeight','bold','fontsize',fs)
set(gca,'fontsize',fs+10,'LineWidth', 2)
box on


%
pos = [0.07 0.07 0.4 0.14];
axes('Position',pos)

plot(t1min_2min_Temperature_P_CAM22(1:end-1)+100,p1min_2min_Temperature_P_CAM22,'linewidth',4,'linestyle','-','color','k')
hold on
plot(t1min_2min_Temperature_P_WINT(1:end-1)+100,p1min_2min_Temperature_P_WINT ,'linewidth',4,'linestyle','-.','color','k')


xlim([0,2000])
box on
grid on
grid minor
xlabel('Temperatures (°C)','FontWeight','bold','fontsize',fs+10)
ylabel('Count','FontWeight','bold','fontsize',fs+10)
set(gca,'fontsize',fs,'XMinorTick','on','LineWidth', 2)



%
pos = [0.107 0.77 0.1 0.15];
axes('Position',pos)
bh = bar(1,percent1min_2minstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
%bh(2).FaceColor = [0 0 0]
%bh(2).EdgeColor = [0 0 0]
%bh(2).BarWidth = 0.5
hold on
y1 = bh(1).YEndPoints / 2
%y2 = (bh(2).YEndPoints + bh(1).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(bh(1).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(2).XData+0.4,y2,num2str(bh(2).YData),'fontsize',fs-5,'fontweight','bold')

hold on
bh = bar(3,percent1min_2minRLWstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
bh(2).FaceColor = 'r'
bh(2).EdgeColor = 'r'
bh(2).BarWidth = 0.5
bh(3).FaceColor = 'r'
bh(3).EdgeColor = 'r'
bh(3).BarWidth = 0.5
bh(4).FaceColor = 'r'
bh(4).EdgeColor = 'r'
bh(4).BarWidth = 0.5
%bh(5).FaceColor = 'k'
%bh(5).EdgeColor = 'k'
%bh(5).BarWidth = 0.5


y1 = bh(1).YEndPoints / 2
y2 = (bh(1).YEndPoints + bh(4).YEndPoints ) / 2
%y3 = (bh(3).YEndPoints + bh(2).YEndPoints) / 2
%y4 = (bh(4).YEndPoints + bh(3).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(bh(1).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(2).XData+0.4,y2,num2str(round(bh(2).YData + bh(3).YData + bh(4).YData ,0)),'fontsize',fs-5,'fontweight','bold')
%text(bh(3).XData+0.4,y3,num2str(bh(3).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(4).XData+0.4,y4,num2str(bh(4).YData),'fontsize',fs-5,'fontweight','bold')

bh = bar(5,percent1min_2minRVSstack,"stacked")
set(bh, 'FaceColor', 'Flat')
bh(1).FaceColor = [0 1 0]
bh(1).EdgeColor = [0 1 0]
bh(1).BarWidth = 0.5
bh(2).FaceColor = 'r'
bh(2).EdgeColor = 'r'
bh(2).BarWidth = 0.5
bh(3).FaceColor = 'r'
bh(3).EdgeColor = 'r'
bh(3).BarWidth = 0.5
bh(4).FaceColor = 'r'
bh(4).EdgeColor = 'r'
bh(4).BarWidth = 0.5
%bh(5).FaceColor = 'k'
%bh(5).EdgeColor = 'k'
%bh(5).BarWidth = 0.5

y1 = bh(1).YEndPoints / 2
y2 = (bh(1).YEndPoints + bh(4).YEndPoints ) / 2
%y3 = (bh(3).YEndPoints + bh(2).YEndPoints) / 2
%y4 = (bh(4).YEndPoints + bh(3).YEndPoints) / 2
text(bh(1).XData+0.4,y1,num2str(round(bh(1).YData),2),'fontsize',fs-5,'fontweight','bold')
text(bh(2).XData+0.4,y2,num2str(round(bh(2).YData + bh(3).YData + bh(4).YData,0)),'fontsize',fs-5,'fontweight','bold')
%text(bh(3).XData+0.4,y3,num2str(bh(3).YData),'fontsize',fs-5,'fontweight','bold')
%text(bh(4).XData+0.4,y4,num2str(bh(4).YData),'fontsize',fs-5,'fontweight','bold')


box on


xlim([0.5 7])
ylabel('Percentage','fontsize',fs-5,'fontweight','bold')
xlabel('Referencial Value','fontsize',fs-5,'fontweight','bold')
set(gca,'fontsize',fs-5,'XMinorTick','off','LineWidth', 2,'ytick', 20:20:100,'xtick',[1,3,5],'xticklabels',["ds","w", "vs"])


%%
saveas(figure(2),'./Figures/Global_Study/Figure_3_S6.pdf')
%saveas(figure(2),'./Figures/Global_Study/Figure_3_S5.png')
saveas(figure(3),'./Figures/Global_Study/Figure_3_S5.pdf')
%saveas(figure(3),'./Figures/Global_Study/Figure_3_S4.png')
saveas(figure(4),'./Figures/Global_Study/Figure_3_S7.pdf')
%saveas(figure(4),'./Figures/Global_Study/Figure_3_S6.png')