% ClassStatistics.m
%
% Supplementary Figs. 3 and 4: the statistics of the four classes C1-C4 by tectonic setting, as box
% plots. (a) temperature at the discontinuity, (b) shear-velocity perturbation, (c) discontinuity
% depth, (d) attenuation. Each panel has one wide box per class and one narrow filled box per
% tectonic setting present in that class; the letter above a narrow box marks its setting, in the
% order of the SL2013sv regionalization: 1 Cratons (C), 2 Precambrian fold-and-thrust belts and
% modified cratons (B), 3 Phanerozoic continents (P), 4 Ridges and backarcs (R), 5 Oceanic (O),
% 6 Oldest oceanic (O.). See ClassStatisticsFigure.m for the drawing code.
%
% SI 3 uses the CAM-22 temperature and velocity perturbation, SI 4 the WINTERC-G ones. The classes
% are the repo's GMM k = 4 labels with the mapping of Figure 2 (stored labels 2, 3, 0, 1 for C1-C4).
%
% Inputs (see README.md)
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_{CAM22,WINT}.csv
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv
% Outputs
%   ../../Figures/SI_Classes/SupFig03_ClassStatisticsCAM22.pdf   (+ .png)
%   ../../Figures/SI_Classes/SupFig04_ClassStatisticsWINTERC.pdf (+ .png)
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "ClassStatistics"   (about 40 s)

ClassStatisticsFigure('CAM22', 'CAM22',     'SupFig03_ClassStatisticsCAM22');
ClassStatisticsFigure('WINT',  'WINTERC-G', 'SupFig04_ClassStatisticsWINTERC');
