# Sparse-Radon data

Two sets of files: the stored results of the sparse-Radon explainer figures (Supplementary Figs. 12-15), and the
per-station curvature curves of the Radon-mask test (Supplementary Fig. 16).

## Stored results of the sparse-Radon explainer figures (Supplementary Figs. 12-15)

Each file holds the arrays one figure script reads, cut from the full results of the processing runs. They are
MATLAB v7 files; sizes are in MB (10^6 bytes).

| File | Fig. | Size | Contents |
|---|---|---|---|
| `SparseSolverSyntheticResults.mat` | 12 | 9.68 | `syn`: the synthetic data `d`, the time, slowness and curvature axes, the SRTFISTA run at lambda 0.8 (least-squares model `m0`, the snapshots at iterations 1, 3, 10 and 30, the final model `m`, and the objective trace `res`, `res0`, `l1`, `nnz`), the truth positions `tauM`/`qM`, the mask centre `R.qref` and the rebuilt gather `R.drec{1}`; `gji`: the second solver's model `R.mk1`, its rebuilt gather `R.dfilt` and its time axis; `seeds`: the stacks of the ten noise realisations at lambda 0.8 and 1.4 (`st`, `lam`) |
| `SparseSolverKMBLResults.mat` | 13 | 27.46 | `rf`: the AU.KMBL data `d`, its time and slowness axes, the arrival markers `tq`, the second solver's curvature axis `qsGJI`, its model `R.mk1` and rebuilt gather `R.dfilt`; `srtfista`: the runs at lambda 0.8 and 1.4 (`F{1}`, `F{2}`: `m0`, the snapshots at iterations 1, 3 and 10, the final model, the objective trace, the predicted data `dpred`), the lambda values and curvature axis; `filt`: the masked reconstructions at both lambda (`drec`) and the mask centre `qref` |
| `RealData70to80kmResults.mat` | 14 | 19.71 | `sta`, one entry per station (MY.KOM, AU.PSA00, TM.SRDT): the binned receiver functions `radRF` with their time axis and slowness `rayP`, the 20 saved SRTFISTA models `results` with their lambda values, the station's lambda, its CRUST1.0 crust (`VpCrust`, `VsCrust`, `Moho`, `Pn`, `Sn`) and its pick (`tPub`, `zPub`) |
| `Synthetic70kmThinCrustResults.mat` | 15 | 13.48 | `syn`: the synthetic data and axes, the SRTFISTA models at lambda 0.8 and 1.4 (`m0`, final model, `nnz`), the truth positions and the rebuilt gather; `gji`: the second solver's model, gather and time axis; `seeds`, `nullseeds`: the ten-realisation stacks of the 70-km and the null model; `scan`, `nullscan`: the 20-lambda models of both |

The SRTFISTA models are stored sparse: they are 0.2 to 81 % nonzero, the least-squares models stay dense, sparse
storage is exact, and the scripts convert each model back with `full()` before use, so nothing is lost.

### What the files were cut from

The full results they were cut from, in MB: the synthetic run 24.6; the AU.KMBL data 25.6, its SRTFISTA runs 34.8
and its masked reconstruction 1.46; the synthetic's second-solver run 5.95, its ten-realisation statistics 0.46 for
each of the two models and its 20-lambda scans 3.36 and 2.98; and, for Fig. 14, the three binned-RF files (60.7,
72.6 and 76.6) with the three saved-model files (1.45, 2.74 and 6.46) and two station tables. Those files are not
part of this repository.

Only the arrays the figure scripts read were kept, and only the stations, traces and lambda values they draw. The
cut is lossless for the figures: each script's output is pixel-identical (maximum channel difference 0) both to the
full-resolution figure file and to the same script run on the full results before the cut.

### What produced them

The processing runs are the CRISP-RF pipeline of the global study: SRTFISTA over `q = -800` to `800 s/(s/km)^2` in
600 samples from `tau = 6.025 s`, 0 to 10 Hz, damping `mu = 50`, 30 iterations, and the mask `KdiagMask2` in
`negative` mode; SRTIS over `q = -3000` to `3000` in 400 samples for the second solver. The compute scripts, the
full parameter lists and the citations are in
[`../../Final/SI_SparseRadon/README.md`](../../Final/SI_SparseRadon/README.md); the method and the noise model are
those of Olugboji et al. (2023), *Geophys. J. Int.* 236, 748-763. The crust of Fig. 14 is CRUST1.0 (Laske et al.,
2013, *Geophys. Res. Abstr.* 15, EGU2013-2658).

## Per-station Radon-mask curvature curves (Supplementary Fig. 16)

`MaskBoundsCurves.mat` (MATLAB v7) holds, for each of the 676 stations, the curvature `q` (s/(s/km)^2) of a
direct Ps conversion as a function of intercept time `tau`, for the mask test of Supplementary Fig. 16.

| Variable | Size | Meaning |
|---|---|---|
| `tg` | 1 x 117 | intercept time (s), 6 to 35 s in 0.25 s steps |
| `C0` | 676 x 117 | `q` for a CRUST1.0 crust over the station's CAM-22 mantle, without the station's discontinuities |
| `CU` | 676 x 117 x 2 | the same with the station's own discontinuities, at 5 % (`:,:,1`) and 10 % (`:,:,2`) velocity contrast |
| `cls` | 676 x 1 | the station's class (C1-C4), CAM-22 GMM k = 4 |

The entries are NaN where the swept interface does not exist in the station's model (thick crust, short `tau`).

### How the curves were made

A per-station sweep script, `ComputeMaskBoundsCurves.m`, made this file. It is not part of this repository,
because it needs the CRUST1.0 database (about 2 MB as a MATLAB structure, plus two access functions); everything
the figure itself needs is in this file.

That script sweeps a target interface from just below the station's Moho to 330 km below it, through a CRUST1.0
crust over the station's CAM-22 mantle
(`Vs = 4.52 (1 + dVs)`, `Vp = 8.15 (1 + 0.5 dVs)`, from the station's `dVsCAM22RF_Neg`), and adds the station's
discontinuities by category: a velocity decrease at `Neg_Depth` (LVD); a decrease at `Neg_Depth` and a return to
the background at `Pos_Depth` (LVL); an increase at `Pos_Depth` and a return at `Neg_Depth` (HVL). It then sums,
over the layers, `tau = sum h (1/Vs - 1/Vp)` and `q = 0.5 sum h (Vp - Vs)` (the approximation of Shi et al.,
2020), for each of the 117 intercept times. The sums are closed form per station, so the cost is seconds per
station; no runtime was recorded for the run that made this file.

### Sources

- **CRUST1.0** crustal model: Laske, G., Masters, G., Ma, Z. & Pasyanos, M. (2013), *Geophys. Res. Abstr.* 15,
  EGU2013-2658. The MATLAB structure and the `findCrust1cell.m` / `getCrust1.m` access functions are distributed
  with the model. No licence is stated with it.
- **CAM-22** thermal model: Priestley, K., Ho, T., Takei, Y. & McKenzie, D. (2024), *Earth Planet. Sci. Lett.*
  626, 118525, [doi:10.1016/j.epsl.2023.118525](https://doi.org/10.1016/j.epsl.2023.118525); via the IRIS EMC,
  [doi:10.17611/dp/emc.2024.cam2022.1](https://doi.org/10.17611/dp/emc.2024.cam2022.1). The copy used here is
  `../Velocity_Models/CAM2022-lithosphere.r0.0.nc`.
- The picks, classes and `dVsCAM22RF_Neg` are this study's, in `../MachineLearningData/rf_global_clustering/`.
