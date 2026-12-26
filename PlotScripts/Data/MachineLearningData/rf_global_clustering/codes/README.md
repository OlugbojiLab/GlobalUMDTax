# Physical-state clustering of continental discontinuities

This folder holds the Python code that classifies the seismic discontinuity observed at each station by the physical state of the
mantle at its depth. It produces the station classes (C1–C4) used in the figures.

## Contents

| File | Purpose |
|---|---|
| `clustering.py` | Feature selection, standardisation, and the K-means, Gaussian-mixture and agglomerative fits for k = 3–10, with internal validation indices |
| `plotting.py` | Validation-index plots, feature correlation matrix, t-SNE embedding (display only), per-run dashboards, summary tables, feature importance and ANOVA plots |
| `main.py` | Runs the full experiment for one thermal model, for the negative- and positive-polarity discontinuities |

Inputs, in `../data/`:
- `Data_Global_R1Prop.csv`: one row per station (676), with discontinuity depths and the physical properties sampled at them.
- `Data_Global_R1Meta.csv`: station continent, coordinates and category.

Outputs, in `../results/` and `../figures/`:
- `clustering_metrics_{Neg,Pos}_{CAM22,WINT}.csv`: validation indices for every algorithm and k.
- `clustered_data_{Neg,Pos}_{CAM22,WINT}.csv`: the input rows with scaled features, the cluster labels for every algorithm and k, and t-SNE coordinates.
- Summary tables and figures.

## Method

For the negative-polarity discontinuity, six features are used:
- depth (`Neg_Depth`);
- seismic attenuation (`logS_AttenuationRF_Neg`);
- shear-velocity change (`dVs{model}RF_Neg`);
- isostatic pressure (`Negdep_Isostat_pressure`);
- temperature (`Temperature_N_{model}`);
- temperature normalised by the solidus (`T_N_solidus_norm_{model}`).

`{model}` is the thermal model, `CAM22` or `WINT` (WINTERC-G).

Each feature is standardised (`StandardScaler`), and three methods are fitted for each k:
- `GaussianMixture(n_components=k, random_state=42)`
- `KMeans(n_clusters=k, random_state=42)`
- `AgglomerativeClustering(n_clusters=k)`

All other settings are scikit-learn defaults. The silhouette, Davies–Bouldin and Calinski–Harabasz indices are computed on the
standardised features. The t-SNE embedding (`TSNE(n_components=2, random_state=42)`, default perplexity 30) is used only to plot
the results; it plays no part in the clustering.

The manuscript classes correspond to the labels in column `GMM_k4` of `clustered_data_Neg_CAM22.csv`:

| `GMM_k4` | Class |
|---|---|
| 2 | C1 |
| 3 | C2 |
| 0 | C3 |
| 1 | C4 |

## Running

Run from this folder:

```
python main.py --model CAM22
python main.py --model WINT
```

`main.py` locates the data through `base_dir = '../rf_global_clustering'`. That path resolves correctly only when the parent folder
keeps the name `rf_global_clustering`; otherwise edit that line. A full run writes several hundred figures to `../figures/`.

Dependencies: Python 3, numpy, pandas, scikit-learn, scipy, matplotlib, seaborn.

A refit with scikit-learn 1.10.0 reproduces the stored `GMM_k3`, `GMM_k4` and `GMM_k5` labels exactly, for both thermal models.
