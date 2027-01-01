# Supplementary Figure on azimuthal anisotropy (SI 28)

| Supplementary Fig. | Script | Output |
|---|---|---|
| 28 | `AnisotropyGradientCrossSections.m` | `FigureS18_AnisotropyCrossSections` |

The output name is the file name the SI includes. Outputs (PDF and PNG) go to `../../Figures/SI_Anisotropy/`.

Run from this folder (about 10 minutes, mostly the 3-D interpolation):

```
cd PlotScripts/Final/SI_Anisotropy
matlab -nodisplay -nosplash -batch "AnisotropyGradientCrossSections"
```

## What the figure shows

Discontinuity depths compared with the depth gradient of the fast-axis direction of azimuthal anisotropy,
dφ/dz, in 3DLGL-TPESv.
- **Top.** The SL2013sv tectonic regionalization with ten continental transects, A–J. Stations within 2° of a
  transect are marked in red.
- **Bottom.** dφ/dz (deg/km) along each transect from 50 to 325 km depth.
  - Circles are discontinuities, red for LVD and blue for HVD.
  - Filled circles are discontinuities matched to a peak in the anisotropy gradient. Open circles are unmatched.
  - Squares along the top give the regionalization at each station.

## Inputs

- `../../Data/Anisotropy/3DLGL-TPESv-depth.v2022-11.r0.0.nc`: the anisotropy model (fast-axis azimuth `az`),
  Debayle et al. (2016), distributed by the IRIS EMC.
- `../../Data/Anisotropy/Data_Global_RF_AnisGradient.csv`: per-station discontinuity depths and types, with the
  matched anisotropy-gradient depths (677 stations).
- `../../Data/TectonicRegionalization/SL2013sv_TectRegn_2d/`: Schaeffer & Lebedev (2015).
- `../../Data/ContinentCoastlines/ne_110m_coastline/`: Natural Earth.
- `../../Data/m_map`, `../../Data/slanCM`, and `projection.m` in this folder (projects stations onto a transect).

## Provenance

Adapted from Jean-Joel Legre's `Final_GlobalRF_Figure3_S14_AnisotropyTransect.m` (Oct 2025). A copy, unchanged apart from one redacted local path, is
in `Provenance/`. The computation is unchanged:
- interpolation to 0.5° and 10 km;
- the depth gradient;
- the ten transects and the projection of stations onto them.

What changed:
- paths point into this repository;
- the dVs figure the original also drew is left out;
- the map and the cross-sections are drawn in one figure, as in the SI.

The model file and the station table are identical (MD5) to the copies in Legre's working folder.

**Check against the submitted figure (2027-01-01).** The two were compared side by side, panel by panel. They agree on:
- the ten transects and the stations on each;
- every discontinuity marker: its position, and whether it is filled (matched) or open;
- the regionalization squares and the dφ/dz patterns.

Two differences are styling:
- the rebuilt panels are slightly less tall;
- the submitted red and blue are muted (#e8181f, #38489f). Those are what pure RGB red and blue become after a CMYK
  conversion, so the submitted file went through one (the figure was finished in Illustrator). The script keeps the
  original code's `'r'` and `'b'`.

The PNG (150 dpi, about 600 dpi at the SI's print width) is the master, and the PDF wraps it. A vector PDF export
did not finish in 45 minutes, and an image-PDF export of the full figure comes out blank without a display, so the
script exports the PNG, then draws it alone in a hidden figure and exports that as the PDF.
