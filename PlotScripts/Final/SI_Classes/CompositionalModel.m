% CompositionalModel.m
%
% Supplementary Figs. 7 and 8: the C3 class against the compositional evidence. Four panels:
%   (a) world map of the C3 stations and the carbonate occurrences, with the share of the class in
%       each category as a bar inset;
%   (b) the C3 stations in the 30-40 kbar window, the pargasite field of the main text;
%   (c) pressure against temperature by category, with the mantle solidi and the 30 and 40 kbar limits;
%   (d) the t-SNE map of the clustering, with C1 (purple) and the C3 stations by category.
% See CompositionalModelFigure.m for the drawing code and the category definitions.
%
% SI 7 uses the CAM-22 temperature, SI 8 the WINTERC-G temperature. The t-SNE coordinates are the
% stored tsne_1 and tsne_2 columns of the clustering table, not recomputed.
%
% Inputs (see README.md)
%   ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_{CAM22,WINT}.csv
%   ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv
%   ../../Data/MachineLearningData/rf_global_clustering/data/CarbonateProximity.csv
%   ../../Data/CarbonateDistribution/Carbonate_Distribution.csv
%   ../../Data/MantleSolidi/*.csv,  ../../Data/m_map
% Outputs
%   ../../Figures/SI_Classes/SupFig07_CompositionalModelCAM22.pdf   (+ .png)
%   ../../Figures/SI_Classes/SupFig08_CompositionalModelWINTERC.pdf (+ .png)
%
% Run from this folder:  matlab -nodisplay -nosplash -batch "CompositionalModel"   (about 60 s)

CompositionalModelFigure('CAM22', 'CAM22',     'SupFig07_CompositionalModelCAM22');
CompositionalModelFigure('WINT',  'WINTERC-G', 'SupFig08_CompositionalModelWINTERC');
