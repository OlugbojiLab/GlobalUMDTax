# Supplementary Figures 12-16: the sparse Radon transform and its mask

| Supplementary Fig. | Script | Output | Runtime |
|---|---|---|---|
| 12 | `SparseSolverSynthetic.m` | `SupFig12_SparseSolverSynthetic` | about 20 s |
| 13 | `SparseSolverKMBL.m` | `SupFig13_SparseSolverKMBL` | about 25 s |
| 14 | `RealData70to80km.m` | `SupFig14_RealData70to80km` | about 60 s |
| 15 | `Synthetic70kmThinCrust.m` | `SupFig15_Synthetic70kmThinCrust` | about 40 s |
| 16 | `MaskBounds.m` | `SupFig16_MaskBounds` | about 30 s |

The outputs (PNG) go to `../../Figures/SI_SparseRadon/`. Runtimes are wall times, MATLAB start-up included. Run
each script from this folder, for example:

```
cd PlotScripts/Final/SI_SparseRadon
matlab -nodisplay -nosplash -batch "SparseSolverSynthetic"
```

Figures 12, 13 and 15 are the step-by-step explainer of the method on a synthetic with known structure (12), on a
real station (13), and on the thin-crust case the method is tested on (15). Figure 14 applies the same processing
to three stations with a negative arrival near 70 km. Figure 16 tests the mask against realistic Earth models.

## What the figures show

**Supplementary Fig. 12, a synthetic with known structure (`SparseSolverSynthetic.m`).** Crust 20 km and a 5 %
shear-velocity decrease at 70 km, 60 traces with noise. Row 1: the input receiver functions (a), those rebuilt from
the sparse model at lambda = 0.8 (b), the stacks of the input, of the two sparse models and of the second solver,
each normalised in the window and shown for noise realisation 1 with the other nine as thin lines (c), and the
objective of Eq. 1 with the iteration snapshots (d). Row 2: the Radon models after 0, 1, 3 and 30 iterations (e-h)
and the second solver's model (i), with the mask band in green and the predicted arrival curves dashed.

**Supplementary Fig. 13, real data at AU.KMBL (`SparseSolverKMBL.m`).** The 80 binned receiver functions of Fig. 7
of Olugboji et al. (2023). Row 1: input (a), rebuilt from the sparse model (b), the migrated phase-weighted stacks
of the input without CRISP-RF and of the two sparse models and the second solver, with an approximate depth axis
(c), and the objective (d). Row 2: the Radon models after 0, 1, 10 and 30 iterations (e-h) and the second solver
(i). Row 3: model amplitude along the Moho Ps streak (j) and along the MLD streak (k), for the least-squares model,
the two sparse models and the second solver.

**Supplementary Fig. 14, three stations with an arrival near 70 km (`RealData70to80km.m`).** One row per station
(MY.KOM, AU.PSA00, TM.SRDT): the binned receiver functions (a, d, g), the sparse model at the station's lambda with
the mask band (b, e, h), and the input linear stack beside the output stacks at the station's lambda and at
lambda = 1.4, with an approximate depth axis (c, f, i). Markers are the pick of this study, the Moho Ps observed on
the input stack, and the Moho multiples predicted from a crust fitted to the data. The script prints, per station,
the fitted crust, the H-kappa stack check, the depths and the lambda screen.

**Supplementary Fig. 15, a 70-km discontinuity under thin crust (`Synthetic70kmThinCrust.m`).** The synthetic of
Fig. 12 and the null model without the 70-km layer. Row 1: input (a), rebuilt (b), the stacks with a depth axis,
including the null model's empty output (c), and the retrieved depth against lambda for all 20 values, with the
ten-realisation range at lambda = 0.8 and 1.4 (d). Row 2: the least-squares model (e), the two sparse models (f, g),
the second solver (h), and the null model's sparse model (i).

**Supplementary Fig. 16, the mask against realistic Earth models (`MaskBounds.m`).** See below.

## Shared code

`lib/` holds the functions the scripts call, added to the path with a relative `addpath`:

| File | What | Source |
|---|---|---|
| `WiggleGather.m`, `RadonImage.m`, `ObjectivePanel.m`, `MigratedPhaseWeightedStack.m`, `LambdaScan.m` | the plotting and post-processing helpers of these figures | written for this study |
| `KdiagMask2.m`, `migrateAndStackRF.m`, `pws_stack.m` | mask builder, moveout correction and phase-weighted stack | CRISP-RF, [github.com/OlugbojiLab/CRISP-RF](https://github.com/OlugbojiLab/CRISP-RF) (MIT licence) |
| `forward_radon_freq_umd.m`, `seismic.m` | forward parabolic Radon transform and the seismic colour map | SeismicLab, Signal Analysis and Imaging Group, University of Alberta (GPL) |
| `RealFFT.m`, `InverseRealFFT.m`, `NextPowerOfTwo.m`, `GaussianSpectrum.m`, `BandpassSpectrum.m`, `StaticShift.m` | the numerical dependencies of the moveout correction: half-spectrum transform and its inverse, zero padding to a power of two, Gaussian roll-off, bandpass filter design, and the frequency-domain time shift | written for this repository |

`get_q_t.m` and `travelTimesAppx.m` sit beside the scripts: the Ps travel-time and curvature functions of
CRISP-RF, unmodified. `get_q_t` uses the approximation of Shi et al. (2020).

The CRISP-RF functions keep their original names and licence headers. `seismic.m` and
`forward_radon_freq_umd.m` are GPL code from SeismicLab (Signal Analysis and Imaging Group, University of
Alberta); the licence text is in each file's header. The six numerical helpers are our own, written for this
repository from what each one has to do, and carry no third-party licence. Each was checked against the
implementation of the same function that CRISP-RF distributes, on the traces these figures pass: the filter, the
spectra and the shifted traces agree to a maximum absolute difference of 0 over all 80 traces of Fig. 13, and the
migrated phase-weighted stacks are bit-identical.

## Inputs

The scripts read one file each from `../../Data/SparseRadon/`, which holds the stored results of the processing runs
cut to the arrays the figures draw:

- `SparseSolverSyntheticResults.mat` (Fig. 12): the SRTFISTA run of the synthetic at lambda 0.8 and the ten noise
  realisations of the stacks, the second solver's model, and the data.
- `SparseSolverKMBLResults.mat` (Fig. 13): the AU.KMBL data, the SRTFISTA runs at lambda 0.8 and 1.4, the second
  solver's model, and the masked reconstructions.
- `RealData70to80kmResults.mat` (Fig. 14): for each station, the binned receiver functions, the 20 saved SRTFISTA
  models, its CRUST1.0 crust and its pick.
- `Synthetic70kmThinCrustResults.mat` (Fig. 15): the synthetic's SRTFISTA models, the ten realisations, and the
  20-lambda scans of the 70-km and the null model.
- `MaskBoundsCurves.mat` (Fig. 16): the per-station curvature curves.

See the README in that folder for the contents, the processing that made them and the citations.

## What produced the stored results

The processing runs behind those files use the CRISP-RF package with the configuration of the global study: a
parabolic Radon transform over `q = -800` to `800 s/(s/km)^2` in 600 samples from `tau = 6.025 s`, a band of
0 to 10 Hz, damping `mu = 50`, 30 iterations, and `lambda = 0.8` to `2.7` in 20 steps; the mask `KdiagMask2` in
`negative` mode on the interface at 4 in the reference model `H [2.8 14.83 13.18 120 0]`,
`Vp [5.0 6.10 6.50 6.90 8.15]`, `Vs [2.85 3.53 3.71 3.93 4.52]`, band from `q_ref - 10` to `q_ref + 300` over
`tau = 6-35 s`. The synthetic is 60 traces at `p = 0.080` to `0.042 s/km`, a 20-km crust (`Vp` 6.3, `Vs` 3.6
km/s) over a mantle of 8.1/4.5 with a 5 % shear-velocity decrease at 70 km, a Gaussian pulse of 0.25 s, and the
noise model of Olugboji et al. (2023) at signal-to-noise ratio 1 (6 traces at 0.5). The second solver is SRTIS
with `q = -3000` to `3000` in 400 samples, 0 to 10 Hz, `mu = 50`, step 0.5, 30 iterations, and the mask `KdiagMask`
on the interface at 2 of the reference model `H [31 34 0]`, `Vp [6.4 8.1 8.0]`, `Vs [3.85 4.5 4.3]`, band
`+/- 50` keeping both polarities.

The steps that ran these processing jobs are not part of this repository: they need the full station archive and the
ten-realisation sweeps, and the sweeps take hours. They are, in order: the SRTIS run on AU.KMBL; the instrumented
SRTFISTA runs on AU.KMBL and on the synthetic (about a minute per call); the mask-and-reconstruction step behind
Fig. 13; the synthetic generator with its ten-realisation and 20-lambda sweeps; and the global run's SRTFISTA step
that saved the 20 models per station and the binned receiver functions of Fig. 14. Recomputing any of them from the
raw archives uses the CRISP-RF package with the parameters above.

## Sources

- The sparse Radon method, the AU.KMBL receiver functions, the noise model and the SRTIS solver: Olugboji, T.,
  Zhang, Z., Carr, S., Ekmekci, C. & Cetin, M. (2023), *Geophys. J. Int.* 236, 748-763.
- The sparse solver SRTFISTA: Beck, A. & Teboulle, M. (2009), *SIAM J. Imaging Sci.* 2, 183-202, and Zhang, Z. &
  Olugboji, T. (2024), *Bull. Seismol. Soc. Am.* 114, 1600-1612.
- The crustal model behind the fitted crust of Fig. 14: CRUST1.0, Laske, G., Masters, G., Ma, Z. & Pasyanos, M.
  (2013), *Geophys. Res. Abstr.* 15, EGU2013-2658.
- The depth of the picks in Fig. 14: this study's 3-D depth migration, on the 3-D model of the crust and
  uppermost mantle of the Central and Western United States, as in the earlier CRISP-RF studies: Shen, W.,
  Ritzwoller, M. H. & Schulte-Pelkum, V. (2013), *J. Geophys. Res. Solid Earth* 118, 262-276.
- The H-kappa stack of Fig. 14: Zhu, L. & Kanamori, H. (2000), *J. Geophys. Res.* 105, 2969-2980.

## How they were checked (2027-01-01)

Each script is the analysis code that drew the submitted figure, with the data paths made relative, the stored
results cut to the arrays it reads, and the numbers printed instead of written to a log file. Each was run headless
from this folder, and the printed numbers are identical to those of the analysis runs.

| Fig. | Output size | Against the manuscript's reduced copy | Against the full-resolution figure |
|---|---|---|---|
| 12 | 2060 x 1173 | mean abs difference 0.005, 0.2 % of pixels by more than 10 % | pixel-identical |
| 13 | 2062 x 1752 | 0.019, 5.2 % | pixel-identical |
| 14 | 2056 x 1855 | 0.009, 1.8 % | pixel-identical |
| 15 | 2059 x 1245 | 0.021, 6.9 % | pixel-identical |

The manuscript's copies are reduced to 2000 pixels wide, so they cannot be pixel-identical; the side-by-side
images show the same panels, axes, labels, colour scaling, marker positions and printed percentages, and differ
only in antialiasing and text rendering. Against the full-resolution figure files of the analysis, the outputs of
these scripts are pixel-identical (maximum channel difference 0), including the same figure drawn from the full
stored results before they were cut, so the reduction loses nothing.

All five scripts were run again on 2027-01-01, after the six numerical helpers of the moveout correction replaced
the third-party versions of them. Each output is pixel-identical to the file listed above (same image size,
maximum channel difference 0), and the printed numbers are unchanged.

## Supplementary Fig. 16: the Radon mask contains the conversions of realistic Earth models

The output (PNG) goes to `../../Figures/SI_SparseRadon/`. Run it from this folder (about 30 s):

```
cd PlotScripts/Final/SI_SparseRadon
matlab -nodisplay -nosplash -batch "MaskBounds"
```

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
centre. It reads `../../Data/SparseRadon/MaskBoundsCurves.mat`, described in that folder's README with its sources
(CRUST1.0; CAM-22, Priestley et al. 2024). The script that recomputes the curves from CRUST1.0 and CAM-22,
`ComputeMaskBoundsCurves.m`, is not in this repository, because it needs the CRUST1.0 database; it is named in that
folder's README.

Its output is 5103 x 2534 and pixel-identical to the full-resolution figure file. Against the manuscript's copy
(2000 x 993) the mean absolute pixel difference is 0.007, with 1.9 % of pixels differing by more than 10 %.
