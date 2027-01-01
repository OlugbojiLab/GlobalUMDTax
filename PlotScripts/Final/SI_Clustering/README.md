# Supplementary Figures 19–24: robustness of the physical-state clustering

`clustering_robustness_figures.py` draws the six Supplementary Figures on how robust the C1–C4 classification is. It uses the
stored clustering results and does not refit anything.

| Supplementary Fig. | Output | Shows |
|---|---|---|
| 19 | `FigureS7_ClusterValidationMetrics` | Silhouette, Davies–Bouldin and Calinski–Harabasz indices for k = 3–10, CAM22 and WINTERC-G |
| 20 | `FigureS8_GMMvsKMeansComparison` | GMM and K-means classes in feature space (CAM22) |
| 21 | `FigureS9_GMMvsAgglomerativeComparison` | GMM and agglomerative classes in feature space (CAM22) |
| 22 | `FigureS10_TSNEComparisonWINTERC` | The three algorithms in t-SNE space (WINTERC-G) |
| 23 | `FigureS11_TSNEComparisonCAM22` | The three algorithms in t-SNE space (CAM22) |
| 24 | `FigureS12_ClusterNumberSensitivity` | GMM at k = 4, 5, 6: t-SNE, contingency tables, adjusted Rand index |

The output names are the file names the SI includes, so a verified output can replace the old file directly.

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
