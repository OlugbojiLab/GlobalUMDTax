# Figure scripts

One subfolder per main-text figure and one per group of Supplementary figures. Which script makes
which manuscript figure, and how its output was checked, is listed in
[`../figure_index.csv`](../figure_index.csv).

## How to run a script

Each script uses relative paths written for a script two levels below `PlotScripts/`
(`../../Data/...`, `../../Figures/...`), so run it with its own folder as MATLAB's current folder:

```
cd PlotScripts/Final/Fig3
matlab -nodisplay -nosplash -batch "Figure3_Map"
```

Headless runs give the manuscript's content; pixel sizes can differ from the submitted files (see `../README.md`). Main-text outputs go to
`PlotScripts/Figures/Global_Study/`; each `SI_*` folder writes to `PlotScripts/Figures/SI_*` of the
same name.

## Main-text figures

**Figure 1, CRISP-RF denoising validation (`Fig1/`).** `Figure1_CRISP_Denoising.m` draws all four
panels: raw Ps receiver functions, denoised Ps, the Sp benchmark, and denoised Ps on the subset
matched to the Sp stations. It reads the four `.mat` files in its folder and uses `jbfill.m`.
Output: `Figure1_CRISP_Denoising.png`. `Fig1/Provenance/` keeps the processing scripts that produced
those `.mat` files, for the record (see its README).

**Figure 2, the physical feature space (`Fig2/`).** `Figure2_FeatureStatsFinal.m` draws the t-SNE
embedding, the GMM covariance ellipses and the grid of box plots and joint densities. Output:
`Figure2_FeatureStatsFinal.png`. The revised manuscript's Figure 2 is this figure with larger fonts;
that version is not yet in this repository.

**Figure 3, reclassifying continental layering (`Fig3/`).** The figure is built from two pieces, so
three scripts run in order:
1. `Figure3_Map.m`: panel (a), the world map with its legend and the C4 depth inset. Output:
   `Figure3_Map.png` (and `Figure3_Map_USInset.png`, not used in the manuscript).
2. `Figure3_WaveformsKDE.m`: panels (b)–(g), the receiver-function record sections and the joint
   density plots of depth. Output: `Figure3_WaveformsKDE.png`.
3. `Figure3_Composite.m`: stacks the two images, moving the panel grid up into the empty
   south-polar area of the map. Output: `Figure3_Composite.png`, the file the manuscript includes.

**Figure 4, tectonic validation (`Fig4/`).** `Figure4_TectonicValidation.m` draws the submitted
version: three regional maps with craton outlines, and the grid of counts and box plots. Output:
`Figure4_TectonicValidation.png`. The revised manuscript's Figure 4 (the four classes on global
maps over the tectonic regionalization) reuses this script's map code; its script is not yet in
this repository.

**Figure 5, the mosaic model.** An illustration (Nicoletta Barolini and Lauren Waszek); no script.

## Supplementary figures

| Folder | Supplementary Figs. | What |
|---|---|---|
| [`SI_Thermal/`](SI_Thermal/README.md) | 6, 26 | Discontinuity temperatures against mantle solidi, and melt likelihood from the solidus ratio |
| [`SI_Subduction/`](SI_Subduction/README.md) | 9 | C4 stations against reconstructed Mesozoic subduction zones |
| [`SI_Clustering/`](SI_Clustering/README.md) | 19–24 | Clustering robustness: validation indices, GMM against k-means and agglomerative clustering, t-SNE against other embeddings, number of clusters (Python) |
| [`SI_Anisotropy/`](SI_Anisotropy/README.md) | 28 | Discontinuity depths against the depth gradient of the azimuthal-anisotropy fast axis, along ten continental transects |
| `Fig1/Provenance/` | 1, 5, 11 | The original CRISP-RF processing scripts, kept for the record; not verified runnable |

Each `SI_*` folder has a README giving its inputs, the original script it was adapted from (kept in
its `Provenance/`), and how its output was checked against the submitted figure. Supplementary
figures not listed here are not yet reproducible from this repository; `../figure_index.csv` gives
their status.

## Figure numbering

The manuscript was restructured during review: the current Figure 3 was the original Figure 1, and
the current Figure 4 the original Figure 3. Script names here follow the current numbering.
Supplementary file names keep the numbers of the submitted SI.
