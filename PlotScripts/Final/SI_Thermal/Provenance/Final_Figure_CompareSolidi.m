clear
close all
clc

%% Adiabat Geotherm and Solidi
solidi = readtable('./Data/Thermal_Models_From_Liu/katz_solidi.csv');
solidi_depth_km = solidi.km(4:end);
solidi_TLiq_C_ = solidi.TLiq_C_(4:end);
solidi_TSol_C_ = solidi.TSol_C_(4:end);
solidi_THydrSolidus = solidi.THydrSolidus(4:end);

adiabat = readtable('./Data/Thermal_Models_From_Liu/katz_adiabat.csv');
HF45_HP_0_4 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.4.txt');
HF45_HP_0_5 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.5.txt');
HF45_HP_0_6 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.6.txt');
HF45_HP_0_7 =load('./Data/Thermal_Models_From_Liu/Geotherm_HF45_HP0.7.txt');

W_solidi_Gr = readtable('./Data/Thermal_Models_From_Liu/Wet_Solidi_from_Green_etal.csv');
W_solidi_Gr_Depth = ((W_solidi_Gr.Pressure_GPa_ * 1e9) / (3.3*1e3*9.81))/1000;
W_solidi_Gr.Depth_km = W_solidi_Gr_Depth

D_solidi_Gr = readtable('./Data/Thermal_Models_From_Liu/Dry_Solidi_from_Green_etal.csv');
D_solidi_Gr_Depth = ((D_solidi_Gr.Pressure_GPa_ * 1e9) / (3.3*1e3*9.81))/1000;
D_solidi_Gr.Depth_km = D_solidi_Gr_Depth

solidi_Gr_1000ppm = readtable('./Data/Thermal_Models_From_Liu/1000ppm_Solidi_from_Green_etal.csv');
solidi_Gr_1000ppm_Depth = ((solidi_Gr_1000ppm.Pressure_GPa_ * 1e9) / (3.3*1e3*9.81))/1000;
solidi_Gr_1000ppm.Depth_km = solidi_Gr_1000ppm_Depth

solidi_Gr_500ppm = readtable('./Data/Thermal_Models_From_Liu/500ppm_Solidi_from_Green_etal.csv');
solidi_Gr_500ppm_Depth = ((solidi_Gr_500ppm.Pressure_GPa_ * 1e9) / (3.3*1e3*9.81))/1000;
solidi_Gr_500ppm.Depth_km = solidi_Gr_500ppm_Depth

Data_Global_RF_AllInterpretation = readtable('./Data/Final_Global_RF_Interpretation/Data_Global_RF_AllInterpretation.csv');




%%
fs=30
Mod= ["WINTERC-G","CAM22"]
Models = ["Temperature_N_WINT","Temperature_N_CAM22"]
class = ["Mt", "M-C", "M-P", "T", "U"];
clr = ["red","blue","blue","green","white"]

figure(1)
set(gcf,'Position',[100,500,2000,1000])
clf
for ifig =1:2
    hc= struct('class',{})
    subplot(1,2,ifig)
    hold on
    for ic =1:5
        iclass = find(string(Data_Global_RF_AllInterpretation.Hypothesis) == class(ic));
        for ci = 1:length(iclass)
            if string(Data_Global_RF_AllInterpretation.Category(iclass(ci))) == "LVD"
                   marker = 'o';
            elseif string(Data_Global_RF_AllInterpretation.Category(iclass(ci))) == "LVL"
                   marker = 's';
            elseif string(Data_Global_RF_AllInterpretation.Category(iclass(ci))) == "HVL"
                   marker = 'v';
            end
    
            if ic == 2 | ic == 3
                 DispName = "M";
            elseif ic == 4
                 DispName = "R";
            elseif ic == 5
                 DispName = "S";
            else 
                 DispName = class(ic);
            end
            VarTM = Models(ifig);
            hc{ic}.class = scatter(Data_Global_RF_AllInterpretation.(VarTM)(iclass(ci)),Data_Global_RF_AllInterpretation.Neg_Depth(iclass(ci)),80,'Marker',marker,'MarkerFaceColor',clr(ic),'MarkerEdgeColor','k','DisplayName',DispName,'LineWidth',1.5);   
            hold on
        end
    end
    plot(solidi_THydrSolidus,solidi_depth_km,'--','LineWidth',3,'color',[0      0.44706      0.74118])
    hold on
    plot(solidi_TSol_C_ ,solidi_depth_km,'--','LineWidth',3,'color',[0     0     0])
    %h0 =  plot(solidi_TLiq_C_,solidi_depth_km,'--','LineWidth',3,'color',[0.92941      0.69412      0.12549],'DisplayName','Liq.');
    
    h1 = plot(D_solidi_Gr.Temperature_Celc_,D_solidi_Gr.Depth_km,'--','LineWidth',3,'color',[0     0     0],'DisplayName','Dry Sol.');
    h2 = plot(W_solidi_Gr.Temperature_Celc_,W_solidi_Gr.Depth_km,'--','LineWidth',3,'color',[0      0.44706      0.74118],'DisplayName','Wet Sol.');
    h3 = plot(solidi_Gr_500ppm.Temperature_Celc_,solidi_Gr_500ppm.Depth_km,'--','LineWidth',3, 'color',[0.50196      0.50196      0.50196],'DisplayName','500ppm');
    h4 = plot(solidi_Gr_1000ppm.Temperature_Celc_,solidi_Gr_1000ppm.Depth_km,'--','LineWidth',3,'color',[0.65098      0.65098      0.65098],'DisplayName','1000ppm');
    Modname = Mod(ifig);
    xlabel("Temperature (°C)",'fontsize',fs, 'FontWeight','bold'); title(Modname,'fontsize',fs+15)
    xlim([0 2000])
    set(gca,'YDir','reverse','XAxisLocation','top', 'fontsize',fs-5,'LineWidth',3)
    box on
    if ifig == 1
        ylabel("Depht LVD (km)",'fontsize',fs, 'FontWeight','bold');
        legend([hc{1}.class,hc{2}.class,hc{4}.class,hc{5}.class,h1,h2,h3,h4])
    end
end
%%
saveas(figure(1),'./Figures/Global_Study/Final_Figure_SolidiCompare.pdf')