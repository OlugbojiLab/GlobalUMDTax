# Supplementary Figures on discontinuity depths and detection (SI 10, 17, 18)

| Supplementary Fig. | Script | Output |
|---|---|---|
| 10 | `DepthMinusLAB.m` | `SupFig10_DepthMinusLAB` |
| 17 | `LiuShearerComparison.m` | `SupFig17_LiuShearerComparison` |
| 18 | `TwoMLDs.m` | `SupFig18_TwoMLDs` |

Outputs (PNG) go to `../../Figures/SI_Discontinuities/`, named by their Supplementary Figure number.

Run each from this folder:

```
cd PlotScripts/Final/SI_Discontinuities
matlab -nodisplay -nosplash -batch "DepthMinusLAB"
matlab -nodisplay -nosplash -batch "LiuShearerComparison"
matlab -nodisplay -nosplash -batch "TwoMLDs"
```

About 15 s, 20 s and 25 s. Each script prints the numbers the SI text quotes.

## What each figure shows

**SI 10.** Seismic discontinuity depth minus the CAM-22 thermal-LAB depth at each station, for C1-C4 (CAM-22
classification), one box per tectonic setting of Figure 4 (SC, super-cratons; CM, craton margins; YC, young
continents; AM&R, active margins and ridges). Negative values lie within the lithosphere; the red dashed line is
the thermal LAB (zero). For example, the median residual is -98 km for C1 at craton margins, -5 km for C1 in young
continents, and +90 km for C4 in young continents.

**SI 17.** Comparison with the topside S reflectors of Liu & Shearer (2021):
- (a) our 396 stations inside their two regions, by class;
- (b) our depth against the depth of their nearest-in-depth reflector within 1 degree, with the depth spanned by
  one period of each signal (about 7 km for our 1.5 Hz Ps conversions, about 22 km for their S reflections);
- (c) the depth differences for the like-for-like matches (C1 in the western US against their LAB, C2 in the
  central and eastern US against their MLDs, C3 against the nearest reflector).

**SI 18.** Stations with two velocity decreases above the thermal LAB:
- (a) their denoised receiver functions, by class, ordered by the depth of the shallower MLD;
- (b) the share of stations with a second velocity decrease and with two MLDs, by class and setting, with the
  range over nine combinations of amplitude threshold and separation;
- (c) the shallower against the deeper MLD, with RSSD and ECSD from Liu et al. (2023);
- (d) the receiver functions at H24A, I23A and I31A against the MLD depths of Liu et al. (2023).

The scan that finds the second arrival runs inside `TwoMLDs.m` (it takes seconds), so there is no intermediate
file to ship.

## Inputs

- `../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_{CAM22,WINT}.csv`: picks, GMM
  k = 4 and k = 5 labels, tectonic type.
- `../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv`: station coordinates.
- `../../Data/MachineLearningData/RFs/sequenced_cluster{0..3}.mat`: the denoised, sequenced Ps-RF traces of
  Figure 3b-e, on a 6-31 s delay-time axis. SI 18 converts each trace to depth with its own factor, chosen so
  that the trough matching the catalogued pick lands at `Neg_Depth`.
- `../../Data/Velocity_Models/CAM2022-lithosphere.r0.0.nc`: CAM-22 (Priestley et al. 2024); its `thickness`
  variable is the thermal LAB.
- `../../Data/LiuShearer/`: the Liu & Shearer (2021) pick lists, region outlines and the station-match table. See
  the README there.
- `../../Data/ContinentCoastlines/`, `../../Data/m_map`: coastlines (Natural Earth) and the mapping library.

## How each was checked (2027-01-01)

Each script is the analysis code that drew the submitted figure, with the data paths made relative and the
numbers printed instead of written to a log file. Comparing its output with the manuscript's copy of the figure:

| Supplementary Fig. | Output size | Manuscript file | Mean absolute pixel difference |
|---|---|---|---|
| 10 | 5136 x 1373 | 2000 x 534 (reduced copy) | 0.006; 2.0 % of pixels differ by more than 10 % |
| 17 | 5151 x 2512 | 2000 x 975 (reduced copy) | 0.013; 4.1 % |
| 18 | 2993 x 2053 | 2000 x 1372 (reduced copy) | 0.006; 0.6 % |

The SI build shrinks the figures, so a pixel-identical match with the manuscript's file is not possible. For
SI 17 and SI 18 the full-resolution figure the script came from was available: the output here is pixel-identical
to it (maximum channel difference 0 over the whole image). For SI 10 the printed medians and counts are identical
to those of the earlier analysis log. Every number the SI text quotes is reproduced: for SI 17 the medians of +2 km
and +11 km with 70 of 90 and 67 of 100 stations within 22 km; for SI 18 the 635 matched stations, 201 with a second
velocity decrease, 82 with two MLDs, the ranges of 19-55 % and 7-25 % over the thresholds, and the depths of 89 km
(76-103) and 156 km (130-187). Side-by-side comparison shows the same panels, axes, boxes, stations and legends,
with only antialiasing and text rendering differing.
