# GlobalUMDTax: figure scripts and data

This directory (`PlotScripts`) contains the scripts and data that reproduce the figures of
*The Mosaic Architecture of Continental Lithosphere*.

## Start here: which script makes which figure

**[`figure_index.csv`](figure_index.csv)** has one row per figure of the manuscript (main text 1–5,
Supplementary 1–29, in the revised manuscript's order). Each row gives:

| Column | Meaning |
|---|---|
| `figure` | `Fig N` (main text) or `SI N` (Supplementary Information) |
| `manuscript_file` | the file name of the figure the manuscript includes |
| `script` | the script that makes it, relative to `PlotScripts/` |
| `output` | where the script writes it, relative to `PlotScripts/` |
| `status` | see below |
| `notes` | anything needed to run it or to read the comparison |

| `status` | Meaning |
|---|---|
| `identical` | the script reproduces the figure file pixel for pixel (at full resolution: the Supplementary Information PDF embeds reduced copies of some figures) |
| `rebuilt_verified` | the original plotting code was not kept. The script was rebuilt and checked against the manuscript figure: same data and values, restyled drawing. |
| `rebuilt_differs` | rebuilt as for `rebuilt_verified`, but one or more panels differ from the manuscript figure in content, because the data behind them is not in this repository. The `notes` column names the difference. |
| `artwork` | an illustration, not made by code |

Outputs are named by their number in the manuscript (`Fig<N>_`, `SupFig<NN>_`); the `manuscript_file`
column keeps the file name the journal uses.

## Getting the code and data

```
git clone --recursive https://github.com/OlugbojiLab/GlobalUMDTax.git
```

`--recursive` also fetches `PlotScripts/Data/global_tectonics` (Hasterok et al. 2022), which is a git
submodule. In an existing clone, run `git submodule update --init`. Every other input is in this
repository.
Without it, Figures 3 and 4 and SI 25 stop with `Unable to open file ... plate_boundaries.shp`.

## Running the scripts

**MATLAB** (R2022b) with the Mapping Toolbox (`shaperead`, `distance`, `track2`, `reckon`, `azimuth`) and the
Statistics and Machine Learning Toolbox (`ksdensity`). Each script
uses relative paths written for a script two levels below `PlotScripts/` (`../../Data/...`), so run
it with its own folder as MATLAB's current folder:

```
cd PlotScripts/Final/Fig3
matlab -nodisplay -nosplash -batch "Figure3_Map"
```

This runs without opening any window. The figure content is exactly that of the manuscript, but the
image can come out at a different pixel size: MATLAB lays out a figure differently with and without a
display, and the manuscript's figure files were exported from a session with one. Run the same command
without `-nodisplay`, or from the MATLAB desktop, to match their pixel size.

**Python** (the clustering figures, SI 19–24): Python 3 with numpy, scipy, pandas, matplotlib and
scikit-learn; `pip install -r requirements.txt` installs the tested versions. See `Final/SI_Clustering/README.md`.

Main-text figures (details, and the order for Figure 3's three scripts, in
[`Final/README.md`](Final/README.md)):

- **Figure 1:** `Final/Fig1/Figure1_CRISP_Denoising.m`
- **Figure 2:** `Final/Fig2/Figure2_PhysicalFeatureSpace.m`
- **Figure 3:** `Final/Fig3/Figure3_Map.m`, then `Figure3_WaveformsKDE.m`, then `Figure3_Composite.m`
- **Figure 4:** `Final/Fig4/Figure4_ClassMaps.m`
- **Figure 5:** an illustration; no script

## Comparing with the manuscript

[`Tools/compare_with_submitted.py`](Tools/compare_with_submitted.py) checks every built figure
against a folder of the manuscript's figure files:

```
cd PlotScripts
python Tools/compare_with_submitted.py --submitted /path/to/manuscript/figures --out /tmp/figure_comparison
```

- It finds each `manuscript_file` by name anywhere under `--submitted`. Give `--submitted` more
  than once to search several folders; the first match wins. Put full-resolution copies first,
  since downsampled copies never match byte for byte.
- For each figure it reports `byte-identical`, `pixel-identical`, or the pixel difference after
  rendering both to the same width.
- With `--out` it also writes a manuscript | repository | difference image per figure.
- It prints a Markdown table with one line per figure, including those not built here.

Rebuilt figures (`rebuilt_verified`) are redrawn, so they are expected to differ in pixels. Their
folder README says what was checked (station counts, class shares, statistics).

It needs Python 3 with numpy, matplotlib and Pillow, and `pdftoppm` (poppler) for PDF figures.

## Layout

```text
PlotScripts/
├── figure_index.csv      # one row per manuscript figure: script, output, status
├── Tools/                # compare_with_submitted.py
├── Final/                # the figure scripts -- see Final/README.md
│   ├── Fig1/ … Fig4/     #   main-text figures
│   └── SI_*/             #   Supplementary figures, grouped by topic, each with a README
├── Data/                 # inputs, and the MATLAB libraries the scripts use (sources below)
└── Figures/              # outputs: Fig<N>/ for the main text, SI_*/ for the SI
```

## Data sources

All data here come from published, openly available studies. Please cite them if you reuse them.

| Data | Folder | Source |
|---|---|---|
| Receiver-function discontinuities, their thermal features (CAM2022 and WINTERC-G temperatures) and the clustering results | `Data/MachineLearningData/rf_global_clustering/` | this study; temperatures from the two models below |
| Receiver-function matrices behind Figures 1 and Supplementary Figs. 1, 5 and 11 (raw, denoised and sequenced Ps-RFs, the 122-station Sp-RF subset, and the residual traces) | `Data/CRISPRF_Imaging/` | this study, except the Sp receiver functions of Hua et al. (2023); see the README in that folder |
| CAM2022 velocity and temperature model | `Data/Velocity_Models/` | Priestley, K., Ho, T., Takei, Y. & McKenzie, D. (2024), *Earth Planet. Sci. Lett.* 626, 118525, [doi:10.1016/j.epsl.2023.118525](https://doi.org/10.1016/j.epsl.2023.118525); via the IRIS EMC, [doi:10.17611/dp/emc.2024.cam2022.1](https://doi.org/10.17611/dp/emc.2024.cam2022.1) |
| WINTERC-G thermochemical model (temperatures in the clustering table) | — | Fullea, J., Lebedev, S., Martinec, Z. & Celli, N. L. (2021), *Geophys. J. Int.* 226, 146–191 |
| Per-station Radon-mask curvature curves (SI 16) | `Data/SparseRadon/` | this study, from the CRUST1.0 crustal model (Laske, G., Masters, G., Ma, Z. & Pasyanos, M. (2013), *Geophys. Res. Abstr.* 15, EGU2013-2658) and the CAM2022 model above; see the README in that folder |
| Topside S reflector depths of Liu & Shearer (2021) and their two region outlines (SI 17) | `Data/LiuShearer/` | Liu & Shearer (2021), *J. Geophys. Res. Solid Earth* 126, e2020JB021624; no licence is stated with the picks |
| 3DLGL-TPESv azimuthal anisotropy | `Data/Anisotropy/` | Debayle, E., Dubuffet, F. & Durand, S. (2016), *Geophys. Res. Lett.* 43, 674–682, [doi:10.1002/2015GL067329](https://doi.org/10.1002/2015GL067329); via the IRIS EMC, [doi:10.17611/dp/emc.2015.3dlgltpesv.1](https://doi.org/10.17611/dp/emc.2015.3dlgltpesv.1) |
| SAWum-NA2 regional anisotropy model (SI 29) | `Data/Anisotropy/` | Yuan, H., Romanowicz, B., Fischer, K. M. & Abt, D. (2011), *Geophys. J. Int.* 184, 1237–1260, [doi:10.1111/j.1365-246X.2010.04901.x](https://doi.org/10.1111/j.1365-246X.2010.04901.x), and Yuan, H. & Romanowicz, B. (2010), *Nature* 466, 1063–1068, [doi:10.1038/nature09332](https://doi.org/10.1038/nature09332) (cited in the Supplementary Information); file from the IRIS EMC, [doi:10.17611/DP/9992645](https://doi.org/10.17611/DP/9992645) |
| Temperature at 100 km from the two thermal models (SI 2) | `Data/ThermalModels/` | regridded from the two models; see the README in that folder |
| Carbonatite occurrences and ages (SI 7, SI 8) | `Data/CarbonateDistribution/` | Gibson, S., McKenzie, D. & Lebedev, S. (2024), *Geology* 52(9), 667–671, [doi:10.1130/G52141.1](https://doi.org/10.1130/G52141.1); see the README in that folder |
| Mantle solidi | `Data/MantleSolidi/` | Katz, R. F., Spiegelman, M. & Langmuir, C. H. (2003), *Geochem. Geophys. Geosyst.* 4(9), [doi:10.1029/2002GC000433](https://doi.org/10.1029/2002GC000433); Green, D. H. (2015), *Phys. Chem. Miner.* 42, 95–122 (digitised) |
| SL2013sv tectonic regionalization | `Data/TectonicRegionalization/` | Schaeffer, A. J. & Lebedev, S. (2015), in *The Earth's Heterogeneous Mantle*, Springer, 3–46, [doi:10.1007/978-3-319-15627-9_1](https://doi.org/10.1007/978-3-319-15627-9_1) (see the README in that folder) |
| Plate boundaries (submodule) | `Data/global_tectonics/` | Hasterok, D. et al. (2022), *Earth-Sci. Rev.* 231, 104069, [doi:10.1016/j.earscirev.2022.104069](https://doi.org/10.1016/j.earscirev.2022.104069) |
| Craton outlines | `Data/GeologicalData/BedleCratons/`, `Data/GeologicalData/PearsonCratons/` | Bedle, H., Cooper, C. M. & Frost, C. D. (2021), *Tectonics*, [doi:10.1029/2021TC006714](https://doi.org/10.1029/2021TC006714); Pearson, D. G. et al. (2021), *Nature* 596, 199–210 (digitised) |
| Reconstructed subduction zones | `Data/VedSlabContours/` | Young, A. et al. (2019), *Geosci. Front.* 10, 989–1013, [doi:10.1016/j.gsf.2018.05.011](https://doi.org/10.1016/j.gsf.2018.05.011) |
| Paleo-coastlines at 90, 150 and 200 Ma | `Data/PaleoCoastlines/` | Seton, M. et al. (2012), *Earth-Sci. Rev.* 113, 212–270, [doi:10.1016/j.earscirev.2012.03.002](https://doi.org/10.1016/j.earscirev.2012.03.002); served by the GPlates Web Service (saved 2027-01-01) |
| Ocean mask | `Data/maskocean.mat`, `Data/landmask/` | landmask (C. Greene), MATLAB library |
| Coastlines | `Data/ContinentCoastlines/` | Natural Earth (public domain) |
| Mapping and colour maps | `Data/m_map/`, `Data/slanCM/` | M_Map (R. Pawlowicz); slanCM (Z. Liu), MATLAB libraries |

## Figure numbering

The manuscript was restructured during review: the current Figure 3 was the original Figure 1, and
the current Figure 4 the original Figure 3. Script names in `Final/` follow the current numbering.
Outputs are named by their number in the manuscript; `figure_index.csv` gives the file name the
journal uses for each.

## Contributing

- Use relative paths into `Data/` (`../../Data/...`), as the existing scripts do.
- Do not commit files over 50 MB, personal paths, or exploratory scripts.
- Add or update the figure's row in `figure_index.csv`, and re-run `Tools/compare_with_submitted.py`.
