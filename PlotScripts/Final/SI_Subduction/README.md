# Supplementary Figure on C4 and Mesozoic subduction (SI 9)

| Supplementary Fig. | Script | Output |
|---|---|---|
| 9 | `C4SubductionCorrelation.m` | `FigureS20_C4SubductionCorrelation.png` |

The output name is the file name the SI includes. It goes to `../../Figures/SI_Subduction/`.

Run from this folder, with a display for pixel-identical output:

```
cd PlotScripts/Final/SI_Subduction
matlab -nosplash -batch "C4SubductionCorrelation"
```

## What the figure shows

Three Robinson maps, one per phase of Mesozoic subduction (260–170, 160–120 and 110–50 Ma), each over
the paleo-coastlines of its era (200, 150 and 90 Ma). The C4 stations are marked as proximal to the
reconstructed subduction zones of that phase (within 1°, filled) or distal (open). The inset compares,
per continent, the share of C4 stations near subduction with the share expected from a random model.

## Inputs

- `../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv` and
  `../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv`: classes and stations.
- `../../Data/VedSlabContours/Reconstructed_Subduction_Zones_Youngeta2018.mat`: reconstructed subduction
  zones (Young et al. 2019).
- `../../Data/PaleoCoastlines/SETON2012_coastlines_{90,150,200}Ma.geojson`: paleo-coastlines of the
  SETON2012 model (Seton et al. 2012), saved from the GPlates Web Service on 2027-01-01. The script used to
  fetch them live, which made the figure depend on the service being up and unchanged.
- `../../Data/m_map`, and `plot_geojson_coords.m` in this folder (draws the GeoJSON polygons).

## Check against the submitted figure (2027-01-01)

Run with a display, the output is pixel-identical to the submitted `FigureS20_C4SubductionCorrelation.png`
(0 of 9,771,190 pixels differ), so the saved coastlines are the ones the figure was made with. With
`-nodisplay` the content is the same but the image is laid out at a different size.

This script was previously `Final/Figure4_DeepStructureCratonLAB.m`, a name left from an earlier figure
numbering; it was moved here, renamed, and given the helper it needs.
