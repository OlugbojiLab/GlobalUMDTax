# Supplementary Figures on the thermal models (SI 2, 6, 26)

| Supplementary Fig. | Script | Output |
|---|---|---|
| 2 | `ThermalModelComparison.m` | `SupFig02_ThermalModelComparison` |
| 6 | `DiscontinuityTemperatureVsSolidi.m` | `SupFig06_PTConditionsSolidus` |
| 26 | `MeltLikelihoodFromSolidusRatio.m` | `SupFig26_MeltLikelihoodAnalysis` |

Outputs (PDF and PNG) go to `../../Figures/SI_Thermal/`, named by their Supplementary Figure number.

Run each from this folder:

```
cd PlotScripts/Final/SI_Thermal
matlab -nodisplay -nosplash -batch "ThermalModelComparison"
matlab -nodisplay -nosplash -batch "DiscontinuityTemperatureVsSolidi"
matlab -nodisplay -nosplash -batch "MeltLikelihoodFromSolidusRatio"
```

About 2 min for SI 2, 15 s for SI 6 and 20 s for SI 26.

## What each figure shows

**SI 2.** Temperature at 100 km depth from the two thermal models: CAM-22 on the top row and
WINTERC-G on the bottom row. Each row has three regional maps (the Americas, Africa and Europe, Asia
and Australia) with the stations coloured by class and shaped by discontinuity type, a bar inset with
the share of the 676 stations in each class, and a global inset. The oceans are blank on the regional
maps and coloured in the global inset. The class shares are CAM-22 28.1, 21.9, 21.3, 28.7 % and
WINTERC-G 19.5, 31.1, 29.9, 19.5 % for C1-C4, the same numbers as the bar insets of the submitted
figure.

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
- `../../Data/ThermalModels/`: temperature at 100 km from CAM-22 and WINTERC-G on a 1-degree grid
  (see that folder's README).
- `../../Data/MantleSolidi/`: the solidus tables of Katz et al. (2003) and, digitised, Green (2015). They
  were copied from Legre's working folder, where the Green tables are dated 10 Nov 2025.

## How SI 2 was checked

The submitted figure embeds raster copies of the two model maps, so the plotting code was rebuilt
from the figure and the data (2027-01-01). The temperature fields come from the published models
(`../../Data/ThermalModels/`, 1-degree grid at 100 km), the class shares and station positions from
the clustering table.

The page and the panel geometry were measured from the submitted PDF at 200 dpi and reproduced: the
six regional map frames land within 0.002 of the page in both directions, the two bar insets within
0.001, and the two global insets within 0.002. The maps are Miller projections with the limits the
submitted figure uses (Americas 135-20 W, 60 S-55 N; Europe-Africa 20 W-60 E, 38 S-75 N;
Asia-Australia 60 E-179 E, 50 S-80 N), confirmed by fitting the Natural Earth coastline to the
submitted map ink (mean residual under 0.1 pixel).

The eleven colour bands are 100 C steps from 400 to 1500 C, and their colours were sampled from the
submitted colour bar (white, four greys, two reds, near-black, cream, ochre). The bar is boxed and
carries short inward ticks, which is what makes the white 400-500 C band visible against the page;
its tick labels are drawn at 31 pt, the same size as the axis labels of the maps, and the label at
31 pt, both measured from the submitted bar (digits 46 px high at 150 dpi in both). The class shares
match exactly: CAM-22 28.1, 21.9, 21.3, 28.7 % and WINTERC-G 19.5, 31.1, 29.9, 19.5 % for C1-C4.

The temperature field is the one difference in content. The submitted maps were drawn on a
0.1-degree grid, which this repository does not hold; the field here is the published model
interpolated to 1 degree, so band boundaries are blockier and individual cells are up to 1 degree
from the submitted ones. At 22 named sites (Canadian Shield, Kaapvaal, East African Rift, Tibet and
so on) 18 fall in the same 100 C band as in the submitted map; the four that differ sit on a band
boundary (for example Kaapvaal, where the 1-degree cell is 402 C against about 750 C at the same
point in the submitted map). Over the whole page the mean absolute difference is 0.065, with 13.1 %
of pixels more than 10 % apart, mostly along band edges and at the coastlines.

Two smaller differences. The published regional maps show only C1-C3; the C4 stations appear only as
the orange dots of the global inset, and the inset is reproduced that way. The inset in the
submitted figure shows between 40 and 100 dots, fewer than the 194 C4 stations the data holds; no rule that
would select those 60 is recorded, so all 194 are drawn. The submitted figures use a condensed font;
the rebuild uses Arial, so text is slightly wider.

The reference palette, the station clipping and the insets are the parts a reader would notice; the
panel positions, the colour bar and the bar insets are measured values, not estimates.

## Provenance

Both scripts are adapted from Jean-Joel Legre's scripts:
- `Final_Figure_CompareSolidi.m` (Nov 2025), for SI 6;
- `Compare_TModels_Interpretation_P.m` (Nov 2024), for SI 26.

Legre coloured the stations by his earlier hypothesis labels, or by depth band and point density. Here
they are grouped and coloured by class, and the legend shows one circle per class.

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
