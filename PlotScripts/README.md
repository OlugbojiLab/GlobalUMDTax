# GlobalUMDTax: Plotting Scripts & Data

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
| `notes` | anything needed to run or read the comparison |

| `status` | Meaning |
|---|---|
| `identical` | the script's output matches the manuscript file, byte for byte or pixel for pixel |
| `rebuilt_verified` | the original plotting code was not kept. The script was rebuilt and checked against the manuscript figure: same data and values, restyled drawing. |
| `rebuilt_pending` | rebuilt; the check against the manuscript figure is not finished |
| `in_repo_unverified` | the original script is here but has not been re-run and checked |
| `not_rebuilt` | the original script has been located but not yet adapted to this repository |
| `revision_analysis` | made by a revision-round analysis script not yet in this repository |
| `artwork` | an illustration, not made by code |

Supplementary file names keep the numbers of the submitted SI (e.g. Supplementary Fig. 28 is
`FigureS18_AnisotropyCrossSections.pdf`); the index maps one to the other.

## Comparing with the manuscript

[`Tools/compare_with_submitted.py`](Tools/compare_with_submitted.py) checks every built figure
against the manuscript's copy:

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

Needs Python 3 with numpy, matplotlib and Pillow, and `pdftoppm` (poppler) for PDF figures.

## Project structure

```text
PlotScripts/
├── figure_index.csv      # one row per manuscript figure: script, output, status
├── Tools/                # compare_with_submitted.py
├── Final/                # canonical scripts -- see Final/README.md
│   ├── Fig1/ … Fig4/     #   main-text figures
│   └── SI_*/             #   Supplementary figures, grouped by topic, each with a README
├── Data/                 # data and the MATLAB libraries the scripts use (sources below)
├── Figures/              # script outputs (Global_Study/ for the main text, SI_*/ for the SI)
├── Draft/                # exploratory and working scripts (not guaranteed current)
├── Archive/              # confirmed-superseded scripts, kept for history
└── README.md             # this guide
```

## Running the scripts

**MATLAB** (R2022b or newer). Scripts use relative paths written for a script sitting **two
levels below `PlotScripts/`** (`../../Data/...`), so run each one with its own folder as
MATLAB's current directory, not the `PlotScripts/` root:

```
cd PlotScripts/Final/Fig3
matlab -nodisplay -nosplash -batch "Figure3_Map"
```

**Python** (the clustering figures, SI 19–24): Python 3 with numpy, scipy, pandas, matplotlib and
scikit-learn. See `Final/SI_Clustering/README.md`.

Main-text figures, in short (details and the Figure 3 pipeline order in `Final/README.md`):

- **Figure 1:** `Final/Fig1/Figure1_CRISP_Denoising.m`
- **Figure 2:** `Final/Fig2/Figure2_FeatureStatsFinal.m`
- **Figure 3:** `Final/Fig3/Figure3_Map.m` + `Figure3_WaveformsKDE.m` + `Figure3_Composite.m` (run in that order)
- **Figure 4:** `Final/Fig4/Figure4_TectonicValidation.m` (the submitted Figure 4; see `Final/README.md` for the revised one)
- **Figure 5:** no script; an illustration

## Data sources

All data here come from published, openly available studies. Please cite them if you reuse them.

| Data | Folder | Source |
|---|---|---|
| Receiver-function discontinuities, thermal features and clustering results | `Data/MachineLearningData/rf_global_clustering/` | this study |
| CAM2022 velocity and temperature model | `Data/Velocity_Models/` | Priestley, K., Ho, T., Takei, Y. & McKenzie, D. (2024), *Earth Planet. Sci. Lett.* 626, 118525, [doi:10.1016/j.epsl.2023.118525](https://doi.org/10.1016/j.epsl.2023.118525); via the IRIS EMC, [doi:10.17611/dp/emc.2024.cam2022.1](https://doi.org/10.17611/dp/emc.2024.cam2022.1) |
| WINTERC-G thermochemical model | `Data/WINTERC_G/` | Fullea, J., Lebedev, S., Martinec, Z. & Celli, N. L. (2021), *Geophys. J. Int.* 226, 146–191 |
| 3DLGL-TPESv azimuthal anisotropy | `Data/Anisotropy/` | Debayle, E., Dubuffet, F. & Durand, S. (2016), *Geophys. Res. Lett.* 43, 674–682, [doi:10.1002/2015GL067329](https://doi.org/10.1002/2015GL067329); via the IRIS EMC, [doi:10.17611/dp/emc.2015.3dlgltpesv.1](https://doi.org/10.17611/dp/emc.2015.3dlgltpesv.1) |
| Melt content (DBRD-NATURE2020) | `Data/MeltContent/` | Debayle, E., Bodin, T., Durand, S. & Ricard, Y. (2020), *Nature* 586, 555–559, [doi:10.1038/s41586-020-2809-4](https://doi.org/10.1038/s41586-020-2809-4) |
| Mantle solidi | `Data/MantleSolidi/` | Katz, R. F., Spiegelman, M. & Langmuir, C. H. (2003), *Geochem. Geophys. Geosyst.* 4(9), [doi:10.1029/2002GC000433](https://doi.org/10.1029/2002GC000433); Green, D. H. (2015), *Phys. Chem. Miner.* 42, 95–122 (digitised) |
| SL2013sv tectonic regionalization | `Data/TectonicRegionalization/` | Schaeffer, A. J. & Lebedev, S. (2015), in *The Earth's Heterogeneous Mantle*, Springer, 3–46, [doi:10.1007/978-3-319-15627-9_1](https://doi.org/10.1007/978-3-319-15627-9_1) (see the README in that folder) |
| Reconstructed subduction zones | `Data/VedSlabContours/` | the plate reconstruction of Young et al. (file `Reconstructed_Subduction_Zones_Youngeta2018.mat`); the caption of Supplementary Fig. 9 cites Ritsema, J. & Lekić, V. (2020), *Annu. Rev. Earth Planet. Sci.* 48, 377–401 |
| Global tectonics: cratons, plate boundaries | `Data/global_tectonics/` | Hasterok, D. et al. (2022), *Earth-Sci. Rev.* 231, 104069, [doi:10.1016/j.earscirev.2022.104069](https://doi.org/10.1016/j.earscirev.2022.104069) |
| Craton boundaries (EarthByte) | `Data/EarthByte_Craton_Boundaries/` | [doi:10.1016/j.gsf.2025.102176](https://doi.org/10.1016/j.gsf.2025.102176) (see the README and LICENSE in that folder) |
| Craton outlines (KML) | `Data/GeologicalData/BedleCratons/` | Bedle, H., Cooper, C. M. & Frost, C. D. (2021), *Tectonics*, [doi:10.1029/2021TC006714](https://doi.org/10.1029/2021TC006714) |
| Coastlines | `Data/ContinentCoastlines/` | Natural Earth (public domain) |
| Mapping and colour maps | `Data/m_map/`, `Data/slanCM/`, `Data/landmask/` | M_Map (R. Pawlowicz); slanCM; landmask (C. Greene), MATLAB libraries |

The exploratory `Draft/FigX/PlotCratons.m` also reads regional outlines under
`Data/GeologicalData/` (North America physiographic regions, Geological Regions of Australia,
African Archean blocks and cratons).

## Important note on large data files

> [!WARNING]
> Due to GitHub's file size limits, the `votemap_100_km.mat` file (~397MB) is **not included in this repository**.
> **To run `Figure2b` and `Figure2c`, you must download this file separately.**
>
> **Download location:**
> It is hosted on our internal NAS (`repovibranium`) and can be downloaded via this shareable link:
> **[Download Large Files (including votemap_100_km.mat)](https://repovibranium.quickconnect.to/sharing/phF28aHED)**
>
> **Installation:**
> Place the downloaded `votemap_100_km.mat` file into the following directory relative to the scripts:
> `Data/GlobalVs_Models/votemap_100_km.mat`

## `Draft/` and `Archive/`

`Draft/` holds exploratory and working scripts; nothing in it is guaranteed current. `Archive/`
holds scripts confirmed superseded during the 2026-09-24 cleanup (moved with `git mv`, so history
is intact); each file name carries why it was retired (`_STALE`, `_BROKEN`, `_WrongContent`,
`_no_cratons`, etc.).

## Figure-numbering trap

The manuscript was restructured mid-review (current Figure 3 was the old Figure 1; current
Figure 4 was the old Figure 3). Some file names in `Draft/` reflect the *old* numbering. The
Supplementary files keep the numbers of the submitted SI. Go by `figure_index.csv`, not by file
names.

## Contributing

When modifying or adding scripts:
- **Always use relative paths** pointing to the `Data/` directory (`../../Data/...`).
- **Never commit massive files** (>50MB). Add them to `.gitignore` and host them externally.
- **Dependencies:** if a script needs a new toolbox or library, place it in `Data/` and update this README.
- **Add or update the figure's row in `figure_index.csv`**, and re-run
  `Tools/compare_with_submitted.py` on it.
- **If you promote a `Draft/` script to canonical status**, move it into `Final/` with `git mv`
  (so history follows), archive whatever it superseded, and update `Final/README.md`.
