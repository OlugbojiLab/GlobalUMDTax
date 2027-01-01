# Supplementary Figures 19–25: robustness of the physical-state clustering

`clustering_robustness_figures.py` draws Supplementary Figures 19–24, on how robust the C1–C4 classification is. It
uses the stored clustering results and does not refit anything. `C4TwoDepthGroups.m` (MATLAB) draws SI 25.

| Supplementary Fig. | Output | Shows |
|---|---|---|
| 19 | `SupFig19_ClusterValidationMetrics` | Silhouette, Davies–Bouldin and Calinski–Harabasz indices for k = 3–10, CAM22 and WINTERC-G |
| 20 | `SupFig20_GMMvsKMeansComparison` | GMM and K-means classes in feature space (CAM22) |
| 21 | `SupFig21_GMMvsAgglomerativeComparison` | GMM and agglomerative classes in feature space (CAM22) |
| 22 | `SupFig22_TSNEComparisonWINTERC` | The three algorithms in t-SNE space (WINTERC-G) |
| 23 | `SupFig23_TSNEComparisonCAM22` | The three algorithms in t-SNE space (CAM22) |
| 24 | `SupFig24_ClusterNumberSensitivity` | GMM at k = 4, 5, 6: t-SNE, contingency tables, adjusted Rand index |
| 25 | `SupFig25_C4TwoDepthGroups` | The two groups of C4 at k = 5 (MATLAB; see below) |

Outputs (PDF and PNG) are named by their Supplementary Figure number.

## Inputs

From `../../Data/MachineLearningData/rf_global_clustering/results/`, written by the clustering code in
`../../Data/MachineLearningData/rf_global_clustering/codes/`:
- `clustered_data_Neg_{CAM22,WINT}.csv`: the labels for every algorithm and k, and the t-SNE coordinates;
- `clustering_metrics_Neg_{CAM22,WINT}.csv`: the three validation indices.

## How the classes are named

The manuscript classes are the CAM22 GMM k = 4 labels (2 → C1, 3 → C2, 0 → C3, 1 → C4). Each other partition is matched to them
with the assignment that maximises the number of stations they share:
- WINTERC-G GMM to the CAM22 classes. This gives the same mapping that Figure 2 uses.
- K-means and agglomerative to the GMM classes of the same thermal model.
- GMM k = 5 and 6 to the GMM k = 4 classes. The clusters left over become C5 and C6, in the order of their stored labels.

## Running

```
cd PlotScripts/Final/SI_Clustering
python clustering_robustness_figures.py                 # writes PDF and PNG to ../../Figures/SI_Clustering/
python clustering_robustness_figures.py --outdir DIR
```

Dependencies: numpy, pandas, scipy, scikit-learn, matplotlib.

## Check against the submitted figures (2027-01-01)

The script was written after the fact: the code that drew the submitted versions (Matplotlib 3.10.7, May 2026) was not kept.
Its outputs were compared with the submitted PDFs side by side. The data match in every panel:
- the same points and class colours;
- the same three index curves;
- every contingency count and percentage;
- the adjusted Rand indices (0.88, 0.57, 0.67).

Text sizes and spacing differ slightly.

## SI 25: the two groups of C4 at five clusters (MATLAB)

`C4TwoDepthGroups.m` draws Supplementary Fig. 25. C4 is the class of the CAM-22 GMM at k = 4; at k = 5 it divides
into C4a (GMM k = 5 label 4, 66 stations, median depth 233 km) and C4b (label 1, 127 stations, median 182 km).

- (a, b) denoised Ps receiver functions as in Figure 3b-e, in the order of the C4 record section, for each group;
- (c) discontinuity depth against the CAM22 thermal LAB, with marginal distributions, as in Figure 3f,g;
- (d) the stations of the two groups on the SL2013sv regionalization of Figure 4;
- (e-h) the stations in each tectonic setting, and the discontinuity depth minus the CAM22 thermal LAB by setting.

Inputs: `../../Data/MachineLearningData/rf_global_clustering/` (the k = 4 and k = 5 labels, depths, settings and
station coordinates), `../../Data/MachineLearningData/RFs/sequenced_cluster1.mat` (the C4 record section),
`../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc` (the thermal LAB), the SL2013sv regionalization, the
coastlines, plate boundaries and craton outlines, `../../Data/m_map`, and `jbfill.m` from `../Fig3`.

Run it from this folder (about 1 min; it prints the numbers quoted in the SI text):

```
cd PlotScripts/Final/SI_Clustering
matlab -nodisplay -nosplash -batch "C4TwoDepthGroups"
```

The script is the analysis code that drew the submitted figure, with the data paths made relative and the numbers
printed instead of written to a log file. It writes 6650 x 4083, pixel-identical to the full-resolution figure it
came from (maximum channel difference 0 over the whole image). The manuscript's copy is a reduced copy
(2000 x 1228); against it the mean absolute pixel difference is 0.008, with 2.3 % of pixels differing by more than
10 % (text rendering). The map grid is the standard 0.1-degree grid that Figure 4 also uses, and the craton
outlines are read from `../../Data/GeologicalData/PearsonCratons`, as in Figure 4.

