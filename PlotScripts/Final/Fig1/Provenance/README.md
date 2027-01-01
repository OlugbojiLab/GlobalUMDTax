# Provenance: the CRISP-RF processing scripts (Steve Carr)

The original processing scripts behind Figure 1 and Supplementary Figs. 1, 5 and 11 (files
`FigureS3_*`, `FigureS1_*` and `FigureS2_*` of the submitted SI), with the intermediate data they use.
They are kept for the record. `Figure1_CRISP_Denoising.m` one level up does not use them: it reads only
the four `.mat` files beside it.

**Reference only, not verified runnable.** Some `load()` calls name files that are not here; for example
`Code_S1_scatter.m` loads `All_stations_nvg_sequenced.mat`. Local paths in comments have been redacted
for the public repository; nothing else was changed.

| File | What |
|---|---|
| `Code_S1_scatter.m` | denoising across the global taxonomy (Supplementary Fig. 5) |
| `Code_S2_Residuals_matrix.m` | residual-noise validation (Supplementary Fig. 11) |
| `Code_S3_Hua_Sp_Ps.m` | Sp benchmark against Ps (Supplementary Fig. 1) |
| `Data_Hua_neg_subset.mat`, `Data_Hua_pos_subset.mat`, `Data_Residuals_sequenced.mat`, `Data_Residuals_unsequenced.mat` | intermediate data the scripts read or write |
| `Extracted_Metadata.txt` | station metadata used by `Code_S3_Hua_Sp_Ps.m` |
