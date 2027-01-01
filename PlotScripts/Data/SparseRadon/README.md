# Per-station Radon-mask curvature curves (Supplementary Fig. 16)

`MaskBoundsCurves.mat` (MATLAB v7) holds, for each of the 676 stations, the curvature `q` (s/(s/km)^2) of a
direct Ps conversion as a function of intercept time `tau`, for the mask test of Supplementary Fig. 16.

| Variable | Size | Meaning |
|---|---|---|
| `tg` | 1 x 117 | intercept time (s), 6 to 35 s in 0.25 s steps |
| `C0` | 676 x 117 | `q` for a CRUST1.0 crust over the station's CAM-22 mantle, without the station's discontinuities |
| `CU` | 676 x 117 x 2 | the same with the station's own discontinuities, at 5 % (`:,:,1`) and 10 % (`:,:,2`) velocity contrast |
| `cls` | 676 x 1 | the station's class (C1-C4), CAM-22 GMM k = 4 |

The entries are NaN where the swept interface does not exist in the station's model (thick crust, short `tau`).

## How the curves were made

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

## Sources

- **CRUST1.0** crustal model: Laske, G., Masters, G., Ma, Z. & Pasyanos, M. (2013), *Geophys. Res. Abstr.* 15,
  EGU2013-2658. The MATLAB structure and the `findCrust1cell.m` / `getCrust1.m` access functions are distributed
  with the model. No licence is stated with it.
- **CAM-22** thermal model: Priestley, K., Ho, T., Takei, Y. & McKenzie, D. (2024), *Earth Planet. Sci. Lett.*
  626, 118525, [doi:10.1016/j.epsl.2023.118525](https://doi.org/10.1016/j.epsl.2023.118525); via the IRIS EMC,
  [doi:10.17611/dp/emc.2024.cam2022.1](https://doi.org/10.17611/dp/emc.2024.cam2022.1). The copy used here is
  `../Velocity_Models/CAM2022-lithosphere.r0.0.nc`.
- The picks, classes and `dVsCAM22RF_Neg` are this study's, in `../MachineLearningData/rf_global_clustering/`.
