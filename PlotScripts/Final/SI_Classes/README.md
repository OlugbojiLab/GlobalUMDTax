# Supplementary Figures on the four classes: statistics and composition (SI 3, 4, 7, 8)

| Supplementary Fig. | Script | Output |
|---|---|---|
| 3 | `ClassStatistics.m` | `SupFig03_ClassStatisticsCAM22` |
| 4 | (same script) | `SupFig04_ClassStatisticsWINTERC` |
| 7 | `CompositionalModel.m` | `SupFig07_CompositionalModelCAM22` |
| 8 | (same script) | `SupFig08_CompositionalModelWINTERC` |

Outputs (PDF and PNG) go to `../../Figures/SI_Classes/`, named by their Supplementary Figure number.
`ClassStatistics.m` draws SI 3 and SI 4 in one run, and `CompositionalModel.m` draws SI 7 and SI 8;
the drawing code is in `ClassStatisticsFigure.m` and `CompositionalModelFigure.m` beside them.

Run each from this folder:

```
cd PlotScripts/Final/SI_Classes
matlab -nodisplay -nosplash -batch "ClassStatistics"
matlab -nodisplay -nosplash -batch "CompositionalModel"
```

About 40 s for the pair of statistics figures and 60 s for the pair of compositional figures. Each script prints the numbers its
figure shows.

## What each figure shows

**SI 3 and SI 4.** The four classes C1–C4 as box plots of the physical variables at the
discontinuity: (a) temperature, (b) shear-velocity perturbation, (c) depth, (d) attenuation. Each
class has one wide unfilled box for the whole class and one narrow filled box per tectonic setting
present in it. SI 3 uses the CAM-22 temperature and velocity perturbation, SI 4 the WINTERC-G ones;
the class labels are the same in both (stored GMM labels 2, 3, 0, 1 for C1–C4, the mapping Figure 2
uses).

The letter above a narrow box marks its tectonic setting, in the order of the SL2013sv
regionalization: 1 Cratons (C), 2 Precambrian fold-and-thrust belts and modified cratons (B),
3 Phanerozoic continents (P), 4 Ridges and backarcs (R), 5 Oceanic (O), 6 Oldest oceanic (O.). A
class with no station in a setting has no box there; the letters are then assigned in order to the
settings that are present, which is how the submitted figures letter them. So a class whose
subgroups are settings 2, 3, 4 and 5 is lettered C, B, P, R rather than B, P, R, O. The letters
mark *which box belongs to which subgroup*; read them with the setting order above, not as the
initial of the setting name.

Panel (c) of both figures groups the stations by tectonic setting, as panel (a) does. The
manuscript caption says "by continent"; the submitted figures have no continent grouping, and the
letters above the boxes of panel (c) are the same as those of panel (a).

**SI 7 and SI 8.** The C3 class against the compositional evidence, with the CAM-22 (SI 7) and
WINTERC-G (SI 8) temperatures:
- (a) C3 stations and the carbonate occurrences of the compilation, with the share of the class in
  each category as a bar inset: C3 with no compositional evidence, carbonate-proximate stations split
  by the age of their nearest occurrence, and stations in the pargasite window;
- (b) the C3 stations inside the 30–40 kbar window, which is the pargasite field of the main text;
- (c) pressure against temperature for the C3 stations by category, with the dry, water-saturated,
  500 ppm and 1000 ppm H2O solidi of Green (2015) and the 30 and 40 kbar limits;
- (d) the t-SNE map of the clustering, with C1 (purple) and the C3 stations by category.

The submitted figures have a fourth bar, labelled Phlogopite, and a matching legend entry. It is left
out here: the main text gives 1350 C as the *upper* stability limit of phlogopite, not a window that
selects stations, and neither the repository nor the manuscript defines a phlogopite category. The
caption calls those sites "previous site of analysis involving Phlogopite influence", a list from
earlier work that the plotting code does not record.

## Inputs

- `../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_{CAM22,WINT}.csv`:
  depth, temperature, velocity perturbation, attenuation, tectonic setting, class labels, t-SNE
  coordinates.
- `../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv`: station
  positions and continents.
- `../../Data/MachineLearningData/rf_global_clustering/data/CarbonateProximity.csv`: the
  carbonate-proximity flag of each station (`Yes`/`No`), as the submitted figures used it.
- `../../Data/CarbonateDistribution/`: the global compilation of carbonate occurrences and their
  ages (see that folder's README).
- `../../Data/MantleSolidi/`: the solidi of Green (2015), digitised.

## How the figures were checked

The code that drew the submitted versions (May 2026) was not kept. Both groups were rebuilt by
comparing their output with the submitted PDFs side by side (2027-01-01).

**SI 3 and SI 4** (`rebuilt_verified`). Class counts, box medians and quartiles, whiskers, outliers,
the letters and the axis ranges match. Examples from SI 3, submitted against rebuilt: C1 temperature
median 1373 against 1371 °C, C2 514 against 514 °C, C4 depth 197 against 197.5 km, C1 attenuation
−5.2 against −5.22. The submitted figures use a condensed font; the rebuild uses Arial, so text and
letter spacing differ slightly.

**SI 7 and SI 8** (`rebuilt_differs`). The page size, the four panel frames, the bar inset and the
legend box were measured from the submitted PDFs at 200 dpi and reproduced. The bar heights below
are read off the submitted insets against the 0:20:40 and 0:20:60 axes, and from the rebuilt ones:

| Bar | CAM-22 submitted | CAM-22 rebuilt | WINTERC-G submitted | WINTERC-G rebuilt |
|---|---|---|---|---|
| C3, no compositional evidence | 45.0 | 46.5 | 48 | 50.0 |
| Carbonate | 31.7 | 30.6 | 27 | 28.2 |
| Pargasite | 22.2 | 22.9 | 21.5 | 21.8 |
| Phlogopite | 2.4 | (left out) | 0.7 | (left out) |

The carbonate bar and its age split match within a point, and so does the pargasite bar. The
phlogopite bar is left out for the reason given above; the submitted figures give it 2.4 and 0.7 %,
which is the share the rebuilt "no compositional evidence" bar gains.

Panel (d) plots the `tsne_1` and `tsne_2` columns of the clustering table, the embedding Figure 2
uses. It is not the submitted panel's embedding: the submitted axes span about -40 to 20 and -20 to
15, while the stored coordinates span -36.5 to 24.3 and -24.6 to 41.9, so the cloud has a different
shape. No record of the submitted run survives in the staged material: the 83 plotting scripts of
J. Legre's folder have no t-SNE call, no random seed and no fixed embedding (grep for tsne, rng,
RandStream and seed, 0 hits), and his 41-column station table has no t-SNE columns. The panel is
drawn from the stored embedding rather than left out, so that the figure still shows which C3
stations sit near C1.

Over the page the mean absolute difference is 0.055 (SI 7) and 0.060 (SI 8), with 9.8 % and 10.4 %
of pixels more than 10 % apart.

Markers follow the submitted figures. Every C3 station is drawn first as a pale marker
(sRGB 102,166,110) and its categories are drawn on top, so a station that is both carbonate
proximate and inside the pargasite window shows two markers, as in the submitted panels. The
category colours are sampled from the submitted PDFs: black for Carb(No age), 95,194,50 for
Carb(<200Ma), 59,75,167 for Carb(>200Ma), 237,29,35 for Pargasite, and 168,78,160 for C1 in
panel (d). Pargasite is a square in panels (c) and (d) and a circle on the two maps, as submitted.
Marker diameters were matched against isolated markers in the submitted PDFs rendered at 1200 dpi;
the map markers come out within about a point of the submitted ones, and the legend symbols stay
larger than the submitted ones because the legend scales the scatter size.

Two differences are deliberate. The title of SI 8 reads "C3 (WINTERC-G)" where the submitted figure
abbreviates it to "C3 (WINT)". Panel (c) uses the same axis ranges in both figures (550-1650 C,
0-60 kbar) where the submitted ranges follow each model's data (SI 8 shows 800-1600 C and 0-70 kbar).
