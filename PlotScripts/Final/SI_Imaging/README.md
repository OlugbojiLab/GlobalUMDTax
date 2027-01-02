# Supplementary Figures 1, 5 and 11: the CRISP-RF imaging panels

| Supplementary Fig. | Script | Output |
|---|---|---|
| 1 | `SpRFMethodBenchmark.m` | `SupFig01_SpRFMethodBenchmark.png` |
| 5 | `DenoisingGlobalTaxonomy.m` | `SupFig05_DenoisingGlobalTaxonomy.png` |
| 11 | `ResidualNoiseValidation.m` | `SupFig11_ResidualNoiseValidation.png` |

Outputs go to `../../Figures/SI_Imaging/`, named by their Supplementary Figure number. Run each
script from this folder:

```
cd PlotScripts/Final/SI_Imaging
matlab -nodisplay -nosplash -batch "SpRFMethodBenchmark"
```

Runtime: about 30 s for SI 1, 2 min for SI 5 (1400 traces drawn one at a time) and 50 s for SI 11.

Helpers in this folder: `plotRecordSection.m` (record sections), `semblanceWeightedStack.m` (the
semblance-weighted mean trace, after `compute_semblance` in CRISP-RF) and `timeToDepth.m` (the
Ps-RF lag-time to depth conversion used throughout the analysis, `Vp` = 8.1 km/s and
`Vs` = 4.55 km/s). `SpRFMethodBenchmark.m` adds `../Fig1` to the path for `jbfill.m`.

## What the figures show

**SI 1.** Two record sections for the same 122 stations: the Sp receiver functions of Hua et al.
(2022) on a 0-300 km depth axis, and this study's denoised Ps receiver functions on a 60-300 km depth
axis. Both are ordered by this study's NVG pick (the `Neg_Depth` column of the clustered table), so row
i is the same station in both panels. The Sp traces are scaled by their largest amplitude without
removing the mean, as the original processing script did.

**SI 5.** (a) raw Ps receiver functions for 683 stations; (b) the same data after denoising, in the
sequenced order of the saved matrix; (c) the semblance-weighted stack of the negative polarity signal
and (d) of the positive polarity signal, drawn against depth; (e) the taxonomy in the NVG-PVG depth
plane, with the one-to-one and +/-20, 40, 60 and 80 km lines, the average crustal boundary at 35 km and
a count inset of single (Sd) and double (Dd) discontinuities.

**SI 11.** (a) the residual wavefield (the part of the signal CRISP-RF removed), one trace per station;
(b) the same traces after sequencing; (c) their stack.
The saved traces are lag-time series starting at 0.025 s. They are drawn against conversion depth after
adding a lag offset of 5.45 s, which puts the panel at 57-316 km so that it can be shown over 100-300 km.
The offset was not recorded with the data: it was found by matching the depths of the coherent band in (b)
and of the stack lobe in (c) to the published figure. An offset of 6.0 s, which an earlier version of the
plotting code carried in a comment, puts every feature about 5 km deeper.

## Inputs

- `../../Data/CRISPRF_Imaging/Data_S1a_raw_RF.mat`, `Data_S1b_sortedRF.mat`: raw and denoised Ps
  receiver functions, 683 and 677 stations. This study; see the folder README.
- `../../Data/CRISPRF_Imaging/Hua_SpRF_Data.mat`, `Hua_subset_PsRF_data.mat`: the Sp receiver
  functions of Hua et al. (2023), the global Sp-RF study cited in the manuscript, and this study's Ps
  receiver functions for the same 122 stations.
- `../../Data/CRISPRF_Imaging/Data_Residuals_unsequenced.mat`, `Data_Residuals_sequenced.mat`: the
  residual traces, 603 stations. This study.
- `../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv`: the NVG
  and PVG picks and the polarity categories used for the sort key and the taxonomy.

## Check against the submitted figures (2027-01-01)

All three scripts were rebuilt: the submitted figure files were drawn by scripts that were not kept
(`Code_S3_Hua_Sp_Ps.m`, `Code_S1_scatter.m` and `Code_S2_Residuals_matrix.m` in the repository history
save nothing, and their panel layouts differ from the submitted files). Each output is drawn at the
submitted file's pixel size and compared with it by `Tools/compare_with_submitted.py`:

| Fig. | Size (output / submitted) | Mean abs difference | What differs |
|---|---|---|---|
| 1 | 3838x2696 / 3838x2696 | 0.164 | same panels, same stations, same order; the submitted file has heavier black trace outlines and slightly larger type |
| 5 | 5046x2482 / 5046x2482 | 0.106 | same traces, picks and panel layout; see the notes below |
| 11 | 4020x2728 / 4020x2728 | 0.083 | same bands at the same depths and stations; see the note below |

Notes on SI 5, panel by panel:

- (a) and (b): drawn from the repository matrices. The share of red and blue fill per depth band
  matches the submitted panel to within 0.01 (for example 0.091 against 0.098 in the upper part of
  (a)). The submitted panels have no black trace outline; neither do these.
- (c) and (d): the submitted curves are reproduced in shape and in the depth of their main lobe. The
  deepest point of the negative stack is at 91 km here and at 91 km in the submitted file (amplitude
  -0.148 against -0.153); the positive stack's largest lobe is at 67 km (submitted 65-67 km). The
  amplitude axes are set from the submitted panels: (c) -0.234 to 0.048 and (d) 0 to 0.058, with the
  depth axis of (d) increasing upwards like (e), so its largest lobe is at the bottom.
- (e): the same 676 stations from the clustered table and the category rules of the original script
  (LVD single, LVL and HVL double, split at 130 km in NVG depth and at 250 km in PVG depth). The counts
  are 234 and 120 single, 199 and 112 double. The submitted inset bars measure 233 and 124 single, 184
  and 118 double, so its station table puts about 15 more stations in the deeper double sub-category
  than the 676-row table does; that table is not in the repository. In the submitted panel the single
  stations whose PVG pick is below 250 km are also drawn light green rather than green, a sub-category
  rule the kept script does not record. The dashed vertical line is at 120 km NVG depth in both.

Note on SI 11: the traces are the saved residual matrices, one amplitude unit being one station
spacing, with the 5.45 s lag offset described above. Panel (b)'s coherent band is at 133 km for
stations 1-40 and 160 km for stations 110-150, and the red band at 181 km for stations 150-200,
against 133, 160 and 180 km in the submitted panel; the traces reach the 300 km axis limit in both.
Panel (c) is the plain mean of the 603 traces; its largest (negative) lobe is at 191 km, against 189 km
in the submitted panel. The submitted curve's positive lobes are about four times larger, relative to
the negative lobe, than those of the mean stack, so the positive side of (c) does not match; no
combination of normalisation, semblance weighting, median or subset tested reproduces it from the saved
matrices.

## Credit

`jbfill.m` (J. Bockstege, MATLAB File Exchange, 2006) is used from `../Fig1`.
