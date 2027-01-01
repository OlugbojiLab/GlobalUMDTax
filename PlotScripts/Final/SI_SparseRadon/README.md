# Supplementary Figure 16: the Radon mask contains the conversions of realistic Earth models

| Supplementary Fig. | Script | Output |
|---|---|---|
| 16 | `MaskBounds.m` | `SupFig16_MaskBounds` |

The output (PNG) goes to `../../Figures/SI_SparseRadon/`.

Run it from this folder (about 30 s):

```
cd PlotScripts/Final/SI_SparseRadon
matlab -nodisplay -nosplash -batch "MaskBounds"
```

## What the figure shows

- **(a)** The mask applied by the sparse Radon transform in this study: the green band, +-155 about its centre
  line, drawn symmetric here as its equivalent (the mask is coded as its centre line minus 10 to plus 300). The
  thick green line is the centre line, the Ps curvature of an interface swept through the reference model.
  Coloured lines, one per station, are the curvature of a direct Ps conversion through a CRUST1.0 crust over the
  station's CAM-22 mantle, by class. The top axis gives the approximate depth of a direct conversion in the
  reference model.
- **(b)** Zoom on 50-150 km depth, without the stations' discontinuities. 663 of the 676 station curves stay
  inside the applied mask at every intercept time.
- **(c)** The same, with each station's discontinuities added to its model at 5 % velocity contrast (grey curves
  underneath: without them). The same 663 stations stay inside, so the discontinuities do not move a curve out
  of the mask.

Curvature `q` is in s/(s/km)^2. The script prints the counts and the offset of the realistic curves from the mask
centre.

## Inputs

- `../../Data/SparseRadon/MaskBoundsCurves.mat`: the per-station curves `C0` and `CU` on the intercept-time axis
  `tg`, with each station's class. See the README in that folder for how they were made and for the sources
  (CRUST1.0; CAM-22, Priestley et al. 2024).
- `get_q_t.m` and `travelTimesAppx.m`, beside this script: the Ps travel-time and curvature functions of CRISP-RF
  ([github.com/OlugbojiLab/CRISP-RF](https://github.com/OlugbojiLab/CRISP-RF), MIT licence; authors Evan Zhang).
  They are unmodified, and they build the reference centre line and the top depth axis. `get_q_t` uses the
  approximation of Shi et al. (2020).

The script that recomputes the curves from CRUST1.0 and CAM-22 is not in this repository, because it needs the
CRUST1.0 database. It is named in `../../Data/SparseRadon/README.md`.

## How it was checked (2027-01-01)

The script is the analysis code that drew the submitted figure, with the data paths made relative and the
numbers printed instead of written to a log file. Its output is 5103 x 2534; the manuscript's copy is a reduced
copy (2000 x 993), so the two cannot be pixel-identical. Against the manuscript file, the mean absolute pixel
difference is 0.007, with 1.9 % of pixels differing by more than 10 % (antialiasing and text rendering). The
printed numbers are identical to those of the analysis log:

- inside the applied mask at every intercept time: 663 of 676, without the discontinuities and with them at 5 %
  and at 10 % contrast, the same stations in all three cases;
- realistic curve minus mask centre: median -72, 1st percentile -145, 99th +38, minimum -190, maximum +66, in a
  band of half-width 155.
