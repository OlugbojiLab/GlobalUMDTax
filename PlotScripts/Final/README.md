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

Headless runs give the manuscript's content; pixel sizes can differ from the manuscript's figure files (see
`../README.md`). Main-text outputs go to `PlotScripts/Figures/Fig<N>/`; each `SI_*` folder writes to
`PlotScripts/Figures/SI_*` of the same name.

## Main-text figures

**Figure 1, CRISP-RF denoising validation (`Fig1/`).** `Figure1_CRISP_Denoising.m` draws all four
panels: raw Ps receiver functions, denoised Ps, the Sp benchmark, and denoised Ps on the subset
matched to the Sp stations. It reads the four receiver-function matrices in
`../Data/CRISPRF_Imaging/` and uses `jbfill.m`. Output: `Fig1/Fig1_CRISPRFDenoising.png`.

**Figure 2, the physical feature space (`Fig2/`).** `Figure2_PhysicalFeatureSpace.m` draws the joint
densities of depth against attenuation, temperature and shear-wave speed perturbation, the t-SNE
embedding with the GMM covariance ellipses, and the box plots of each class under the two thermal
models. Output: `Fig2/Fig2_PhysicalFeatureSpace.png`.

**Figure 3, reclassifying continental layering (`Fig3/`).** The figure is built from two pieces, so
three scripts run in order:
1. `Figure3_Map.m`: panel (a), the world map with its legend and the C4 depth inset. Output:
   `Fig3/Fig3_Map.png` (and `Fig3/Figure3_Map_USInset.png`, not used in the manuscript).
2. `Figure3_WaveformsKDE.m`: panels (b)–(g), the receiver-function record sections and the joint
   density plots of depth. Output: `Fig3/Fig3_WaveformsKDE.png`.
3. `Figure3_Composite.m`: stacks the two images, moving the panel grid up into the empty
   south-polar area of the map. Output: `Fig3/Fig3_ReclassifyingContinentalLayering.png`, the figure
   the manuscript includes.

**Figure 4, the four classes on global maps (`Fig4/`).** `Figure4_ClassMaps.m` draws each class over
the SL2013sv tectonic regionalization, with craton outlines and plate boundaries, and beside each map
the tectonic composition of that class against the composition of the whole network. Output:
`Fig4/Fig4_ClassMaps.png`.

**Figure 5, the mosaic model.** An illustration (Nicoletta Barolini and Lauren Waszek); no script.

## Supplementary figures

| Folder | Supplementary Figs. | What |
|---|---|---|
| [`SI_Thermal/`](SI_Thermal/README.md) | 2, 6, 26 | Temperature at 100 km in the two thermal models, discontinuity temperatures against mantle solidi, and melt likelihood from the solidus ratio |
| [`SI_Classes/`](SI_Classes/README.md) | 3, 4, 7, 8 | Class statistics in the two thermal models, and the compositional models for C3 |
| [`SI_Subduction/`](SI_Subduction/README.md) | 9 | C4 stations against reconstructed Mesozoic subduction zones |
| [`SI_Discontinuities/`](SI_Discontinuities/README.md) | 10, 17, 18 | Depth of each class relative to the thermal LAB; comparison with the topside S reflectors of Liu & Shearer (2021); stations with two MLDs |
| [`SI_SparseRadon/`](SI_SparseRadon/README.md) | 12–16 | The sparse Radon transform step by step on a synthetic and on real data, three stations with an arrival near 70 km, and the Radon mask against the conversions of realistic Earth models (CRUST1.0 crust over the CAM-22 mantle) |
| [`SI_Clustering/`](SI_Clustering/README.md) | 19–25 | Clustering robustness: validation indices, GMM against k-means and agglomerative clustering, t-SNE against other embeddings, number of clusters (Python), and the two groups of C4 at five clusters (MATLAB) |
| [`SI_Anisotropy/`](SI_Anisotropy/README.md) | 27, 28, 29 | Discontinuity depths against the depth gradient of the azimuthal-anisotropy fast axis: the overlap statistics, the ten continental transects, and the same test for North America with a second anisotropy model |
| [`SI_Imaging/`](SI_Imaging/README.md) | 1, 5, 11 | The Sp-RF benchmark against Ps-RFs, the denoising and taxonomy figure, and the residual-noise validation |

Each `SI_*` folder has a README giving its inputs, the original script it was adapted from, and how its
output was checked against the manuscript figure. Supplementary figures not in the table above are not
built by any script in this repository; `../figure_index.csv` gives their status.

## Figure numbering

The manuscript was restructured during review: the current Figure 3 was the original Figure 1, and
the current Figure 4 the original Figure 3. Script names here follow the current numbering, and so do
the outputs; the file name the journal uses for each figure is in `../figure_index.csv`.
