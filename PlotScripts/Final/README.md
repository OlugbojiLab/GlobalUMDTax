# Finalized Plotting Scripts

This directory contains the canonical scripts for the manuscript's figures: one subfolder per
main-text figure (**current** numbering; see the numbering note below if you ever touch `Draft/`
or `Archive/`) and one subfolder per group of Supplementary figures (`SI_*`).

**Which script makes which figure, and whether its output has been checked against the
manuscript, is listed in [`../figure_index.csv`](../figure_index.csv).** To compare outputs with
the manuscript's figure files, see "Comparing with the manuscript" in
[`../README.md`](../README.md).

## How to run any script here

Each script expects its own containing folder (e.g. `Final/Fig3/`) as the MATLAB working
directory — not the `PlotScripts/` root. That's because their relative paths (`../../Data/...`,
`../../Figures/...`) are written for a script sitting two levels below `PlotScripts/`. Run as:

```
cd PlotScripts/Final/Fig3
matlab -nodisplay -nosplash -batch "Figure3_Map"
```

Main-text outputs are written to `PlotScripts/Figures/Global_Study/`; each `SI_*` folder writes
to `PlotScripts/Figures/SI_*` of the same name.

## Figure 1 — CRISP-RF denoising validation (`Fig1/`)

* **`Figure1_CRISP_Denoising.m`** — builds all four panels (raw Ps-RF, denoised Ps-RF, Sp-RF
  benchmark, denoised Ps-RF on the Hua-matched subset). Depends on the four `.mat` files sitting
  alongside it in this folder (`Data_S1a_raw_RF.mat`, `Data_S1b_sortedRF.mat`,
  `Hua_SpRF_Data.mat`, `Hua_subset_PsRF_data.mat`) and `jbfill.m`.
  Output: `Figure1_CRISP_Denoising.png`

## Figure 2 — GMM clustering / physical feature space (`Fig2/`)

* **`Figure2_FeatureStatsFinal.m`** — t-SNE embedding, GMM covariance ellipses, and the
  8-panel box/joint-KDE statistics grid. Self-contained.
  Output: `Figure2_FeatureStatsFinal.png`
* The revised manuscript's Figure 2 is this script re-rendered with larger fonts; that wrapper
  is not yet in this repository.

## Figure 3 — Reclassifying continental layering (`Fig3/`)

Three scripts, run in order, because the final figure is a **manual composite of two
independently-generated pieces** (this is not documented anywhere else — it cost real time to
rediscover this session):

1. **`Figure3_Map.m`** — panel (a): the world map, legend, and the C4 depth inset.
   Depends on `jbfill.m` (copy kept in this folder) and reaches into
   `../../Draft/PearsonCratons/digitization` for the Pearson craton KML files (that data is not
   duplicated here). Output: `Figure3_Map.png` (+ `Figure3_Map_USInset.png`, currently unused).
2. **`Figure3_WaveformsKDE.m`** — panels (b)-(g): the 2x3 grid of waveform record-sections and
   joint-KDE depth scatter plots. Output: `Figure3_WaveformsKDE.png`.
3. **`Figure3_Composite.m`** — stacks the two PNGs above into the final figure, shifting the
   panel grid up to overlap the map's blank south-pole region (detected automatically, never
   clips real content). Run this last. Output: `Figure3_Composite.png` — **this is the file to
   embed in the manuscript.**

## Figure 4 — Tectonic validation (`Fig4/`)

* **`Figure4_TectonicValidation.m`** — three regional maps + Bedle/Pearson craton overlays +
  the below-map C1-C4 legend + the 2x2 count/box-plot grid on the right.
  Reaches into `../../Draft/PearsonCratons/digitization` the same way `Figure3_Map.m` does.
  Output: `Figure4_TectonicValidation.png`
* This is Figure 4 of the submitted manuscript. The revised manuscript's Figure 4 (class maps over
  the tectonic regionalization) reuses this script's map helpers; its script is not yet in this
  repository.

## Figure 5 — Mosaic Model

No script — illustrator-produced (Nicoletta Barolini / Lauren Waszek).

## Figure-numbering note

The manuscript was restructured mid-review (current Figure 3 was the old Figure 1, current
Figure 4 was the old Figure 3). Everything in this `Final/` folder is named for the **current**
numbering. Older scripts still using the old numbers, and superseded/duplicate/broken variants
discovered during the 2026-09-24 cleanup, were moved to `../Archive/` (via `git mv`, so their
history is intact) rather than deleted — see filenames there for why each one was retired
(e.g. `_STALE`, `_BROKEN`, `_WrongContent`, `_no_cratons`).

## Supplementary figures

| Folder | Supplementary Figs. | What |
|---|---|---|
| [`SI_Clustering/`](SI_Clustering/README.md) | 19–24 | Clustering robustness: validation indices, GMM against k-means and agglomerative clustering, t-SNE against other embeddings, number of clusters. Python; reads the stored clustering results, no refit. |
| [`SI_Thermal/`](SI_Thermal/README.md) | 6, 26 | Discontinuity temperatures against mantle solidi, and melt likelihood from the solidus ratio. |
| [`SI_Anisotropy/`](SI_Anisotropy/README.md) | 28 | Discontinuity depths against the depth gradient of the azimuthal-anisotropy fast axis, ten continental transects. |
| `Figure4_DeepStructureCratonLAB.m` (this folder) | 9 | C4 depth against slab proximity. Output byte-identical to the submitted file. |
| `Fig1/Provenance/` | 1, 5, 11 | The original CRISP-RF processing scripts, kept for the record; not verified runnable. |

Each `SI_*` folder has a README giving its inputs, the original script it was adapted from (an
unmodified copy sits in its `Provenance/`), and how its output was checked against the submitted
figure. Supplementary figures not listed here are not yet rebuilt; `../figure_index.csv` gives
their status.

No manuscript figure has been traced to `FigSup1_SeisVsThermal_Full.m` or
`Revision1_Summary_Scatter_LAB.m` in this folder. Unlike the others, they read their data relative
to `PlotScripts/` (run them from there), and they have not been re-verified.
