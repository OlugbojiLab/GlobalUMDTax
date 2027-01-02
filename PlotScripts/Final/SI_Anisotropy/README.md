# Supplementary figures on azimuthal anisotropy (SI 27, SI 28, SI 29)

| Supplementary Fig. | Script | Output |
|---|---|---|
| 27 | `AnisotropyOverlapStats.m` | `SupFig27_AnisotropyOverlapStats` |
| 28 | `AnisotropyGradientCrossSections.m` | `SupFig28_AnisotropyCrossSections` |
| 29 | `AnisotropyRobustnessCheck.m` | `SupFig29_AnisotropyRobustnessCheck` |

Outputs (PDF and PNG) go to `../../Figures/SI_Anisotropy/`, named by their Supplementary Figure number.
Run each script from this folder:

```
cd PlotScripts/Final/SI_Anisotropy
matlab -nodisplay -nosplash -batch "AnisotropyOverlapStats"        % about 7 minutes
matlab -nodisplay -nosplash -batch "AnisotropyGradientCrossSections"  % about 10 minutes
matlab -nodisplay -nosplash -batch "AnisotropyRobustnessCheck"     % about 7 minutes
```

Most of the time is the 3-D interpolation of the anisotropy model.

## What the figures show

**SI 27 - overlap statistics.** How often a mantle discontinuity coincides with a sharp depth gradient of the
fast-axis direction of azimuthal anisotropy, dphi/dz, in 3DLGL-TPESv (2022).
- Top: the SL2013sv tectonic regionalization with every station. Circles are LVD, squares LVL, triangles HVL;
  filled symbols are discontinuities matched to a dphi/dz peak, open symbols unmatched, and the fill colour is
  the matched gradient. Inset: the HVD stations. Two transects, A (South Atlantic) and B (Australia), are drawn
  solid on the LVD map and dash-dot on the HVD map, and their dphi/dz sections from 50 to 325 km are at the right.
- Bottom: the matched share of stations, globe and by continent, as stacked bars (red cross-hatch for LVD, blue
  for HVD), and the probability of |dphi/dz| and of the regionalization type, globe (grey bars) and by continent
  (lines), for LVD and for HVD.

**SI 28 - cross-sections.** The full set of ten continental transects A-J with the dphi/dz section of each. See
the notes at the end of this file.

**SI 29 - robustness check.** The same comparison for North America with two anisotropy models side by side,
3DLGL-TPESv (2022) and the older regional model SAWum-NA2 (2011). Each column has the LVD stations on the
regionalization, the HVD stations below (transects dashed), and the dphi/dz section along each of the four
transects A-D. Circles are discontinuities: red LVD, blue HVD, filled where matched to a gradient peak, open
where not. The open circles are drawn in the SAWum-NA2 column only, as in the submitted figure.

## Inputs

- `../../Data/Anisotropy/3DLGL-TPESv-depth.v2022-11.r0.0.nc`: the global anisotropy model (fast-axis azimuth
  `az`), Debayle, Dubuffet and Durand (2016), *Geophys. Res. Lett.* 43, doi:10.1002/2015GL067329, distributed by
  the IRIS EMC, doi:10.17611/dp/emc.2015.3dlgltpesv.1.
- `../../Data/Anisotropy/SAWUMNA2_kmps.nc`: SAWum-NA2, the regional North American model of Yuan et al.
  (2011, doi:10.1111/j.1365-246X.2010.04901.x; see also Yuan & Romanowicz 2010, doi:10.1038/nature09332), distributed by the IRIS EMC, doi:10.17611/DP/9992645. Longitudes are stored
  0-360 and are wrapped in the script.
- `../../Data/Anisotropy/Data_Global_RF_AnisGradient.csv`: 677 stations with the LVD and HVD depths, the
  discontinuity category and the matched anisotropy gradients. One table serves all three figures.
- `../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/`: Schaeffer and Lebedev (2015).
- `../../Data/ContinentCoastlines/ne_110m_coastline/`: Natural Earth.
- `../../Data/m_map`, `../../Data/slanCM`, and `projection.m` (projects a station onto a transect),
  `hatchfill2.m` (the cross-hatched bars of Fig. 27) and `HorizontalColourBar.m` (the colour keys) in this folder.

### The station table

The submitted figures were made from a table that carried one more column, the tectonic type of each station,
added by the step that matched the stations to the regionalization. That column is reproduced here instead of
shipping a second, near-identical table: `AnisotropyOverlapStats.m` assigns each station the type of the nearest
regionalization cell, the rule the original step used.

The identity was checked against the source table (677 rows, matched by station name):

- every column the figures read is identical: station name, continent, latitude, longitude, category, both
  discontinuity depths, both matched gradients and both matched gradient depths, maximum absolute difference 0,
  NaN pattern agreeing in all 677 rows;
- the recomputed tectonic type equals the source table's column in all 677 rows.

`AnisotropyRobustnessCheck.m` does not use the tectonic type at all. The two anisotropy model files are
byte-identical (MD5) to the copies in the original author's working folder; his copy of the station table
survives only inside a `.mat` table, which is what the identity above was checked against.

## Provenance

- SI 27: adapted from Jean-Joel Legre's `Final_GlobalRF_Figure3_S13_AnisotropyAnalysis.m` (Oct 2025), which
  writes the LVD and HVD maps and the statistics panels as two separate figures. The computation is unchanged;
  the two figures are drawn in one page in the arrangement of the submitted file, and the two transect sections
  of the same author's `Final_GlobalRF_Figure3_S14_AnisotropyTransect.m` (the code SI 28 uses for all ten
  transects) are added at the right for the two transects the map labels.
- SI 28: adapted from the same author's `Final_GlobalRF_Figure3_S14_AnisotropyTransect.m` (Oct 2025). The
  computation is unchanged: interpolation to 0.5 degrees and 10 km, the depth gradient, the ten transects and
  the projection of stations onto them; the map and the ten sections are drawn in one figure, as in the SI.
- SI 29: adapted from `Final_GlobalRF_Figure3_S15_AnisotropyAnalysis2.m` (Oct 2025), which writes the four maps
  and the eight sections as two figures; they are drawn on one page in the arrangement of the submitted file.
  The computation is unchanged, including the SAWum-NA2 station gradient, which is read at the model layer
  nearest each discontinuity depth.

What changed in all three: paths point into this repository; the figures are composed on one page; the velocity
fields the original scripts computed but never plotted are left out; and the ocean mask of the SI 27 source is
left out too, since the oceanic regionalization types are drawn white anyway.

`hatchfill2.m` is third-party code, as downloaded from [hatchfill2](https://www.mathworks.com/matlabcentral/fileexchange/53593-hatchfill2)
on the MATLAB File Exchange (Takeshi Ikuma, based on Neil Tandon's hatchfill), unchanged. It is distributed under
the BSD licence in `hatchfill2_license.txt`, copied from the File Exchange archive. The scripts also use two third-party libraries under `Data/`: M_Map (R. Pawlowicz) and slanCM (Z. Liu,
with its licence in `Data/slanCM/license.txt`).

## Checks against the submitted figures

**SI 27.** The two were compared side by side. They agree on:
- the stations on both maps and their symbol shape and fill;
- the two transects and their labels;
- the 4 stations of transect A and the 9 of transect B, and every discontinuity marker in their sections;
- the bars: 35.9 % of the 677 stations have an LVD matched to a dphi/dz peak (submitted: 36 %), 36.2 % an HVD
  (submitted: 36 %); by continent, LVD 41.8/27.3/37.7/33.3/18.9/21.7 % and HVD 45.5/36.8/32.4/13.0/11.1/22.5 %
  for N. America, Europe, Asia, S. America, Africa and Oceania (the submitted bars read 42/27/37/34/18/22 and
  46/37/32/12/11/22);
- the probability panels: the global grey bars are 0.20/0.39/0.25/0.12/0.02/0.02 for LVD (peak at PB&MC) and
  0.23/0.29/0.32/0.11/0.02/0.03 for HVD (peak at P.), as in the submitted figure, and every continent line
  follows the same bins.

Differences:
- the submitted file was finished by hand: it carries dashed guide curves over the two sections that no script
  draws, and its red and blue are the muted CMYK values (#e8181f, #38489f). The script keeps the original
  code's `'r'` and `'b'` and does not draw the guide curves.
- the Asia line of the HVD regionalization panel: the archived script computes it from the Europe subset
  (`histcounts(CatEUHVD, ...)`), which would repeat the Europe line. The submitted panel shows the Asia
  distribution, so the script uses the Asia subset.

**SI 28.** The two were compared side by side, panel by panel. They agree on the ten transects and the stations
on each, every discontinuity marker (position, and whether it is filled or open), the regionalization squares
and the dphi/dz patterns. Two differences are styling: the rebuilt panels are slightly less tall, and the
submitted red and blue are the muted CMYK values named above.

**SI 29.** The two were compared side by side, column by column. They agree on:
- the four maps of each column: the stations, their symbols and fills, the four transects and their labels;
- the 15, 17, 0 and 37 stations within 2 degrees of transects A, B, C and D, and every discontinuity marker in
  the eight sections (transect C has no station within 2 degrees, so its sections carry none);
- the dphi/dz sections themselves, including the weaker, smoother structure of SAWum-NA2.

Differences are styling: the same CMYK colour shift, and the submitted page is about 2 % less tall.

The PNG (150 dpi, about 600 dpi at the SI's print width) is the master and the PDF wraps it, for all three
figures. A vector PDF export of a figure this size did not finish in 45 minutes, and an image-PDF export of the
full figure comes out blank without a display, while a figure holding only the image exports correctly.
