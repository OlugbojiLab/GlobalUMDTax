# Supplementary Figures on temperature and melting (SI 6, 26)

| Supplementary Fig. | Script | Output |
|---|---|---|
| 6 | `DiscontinuityTemperatureVsSolidi.m` | `FigureS6_PTConditionsSolidus` |
| 26 | `MeltLikelihoodFromSolidusRatio.m` | `FigureS5_MeltLikelihoodAnalysis` |

The output names are the file names the SI includes. Outputs (PDF and PNG) go to `../../Figures/SI_Thermal/`.

Run each from this folder:

```
cd PlotScripts/Final/SI_Thermal
matlab -nodisplay -nosplash -batch "DiscontinuityTemperatureVsSolidi"
matlab -nodisplay -nosplash -batch "MeltLikelihoodFromSolidusRatio"
```

## What each figure shows

**SI 6.** Temperature at each negative-velocity discontinuity against its depth, under WINTERC-G (a) and CAM22 (b),
with the mantle solidi:
- the dry and hydrous peridotite solidi of Katz et al. (2003);
- the dry, water-saturated, 500 ppm and 1000 ppm H2O solidi digitised from Green (2015).

Each panel colours the stations by the classes found with its own thermal model. WINTERC-G clusters are named
C1–C4 with the same mapping as Figure 2.

**SI 26.** Tz/Ts (temperature at the discontinuity over the dry-solidus temperature) under CAM22 against WINTERC-G:
C1–C3 in (a), C4 in (b). R is computed from the stations in each panel. The insets give the percentage of each class
whose CAM22 Tz/Ts reaches the three reference values:
- dry solidus, 1.00;
- 200 ppm H2O, 0.95;
- vapour saturation, 0.80.

## Inputs

- `../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_{CAM22,WINT}.csv`: depth,
  temperature, Tz/Ts, discontinuity type and class labels.
- `../../Data/MantleSolidi/`: the solidus tables of Katz et al. (2003) and, digitised, Green (2015). They
  were copied from Legre's working folder, where the Green tables are dated 10 Nov 2025.

## Provenance

Both scripts are adapted from Jean-Joel Legre's scripts. Unmodified copies are in `Provenance/`.
- `Final_Figure_CompareSolidi.m` (Nov 2025). Joel coloured the stations by the earlier hypothesis labels. Here they
  are coloured by class, and the legend shows one circle per class.
- `Compare_TModels_Interpretation_P.m` (Nov 2024). Joel grouped the stations by depth band and coloured them by point
  density. Here they are grouped and coloured by class.

The code that drew the submitted versions (May 2026) was not kept. These scripts were rebuilt by comparing their
output with the submitted PDFs side by side (2027-01-01).
- **SI 6.** Stations, classes, marker shapes and solidus curves match.
- **SI 26.** Stations and classes match, along with R = 0.84 in both panels and every inset percentage:
  - C1: 30, 67, 100;
  - C3: 29 at vapour saturation;
  - C4: 0, 0, 92.

  Panel (a) of the submitted figure leaves out classes below 5 % at a reference value; `minShown` reproduces this.

Garamond bold is used for the panel letters where installed, and Georgia otherwise. Text sizes and spacing differ
slightly from the submitted figures.

"Referencial Value" (inset x-axis label) and "Dry solidi" are kept as in the submitted figure.
