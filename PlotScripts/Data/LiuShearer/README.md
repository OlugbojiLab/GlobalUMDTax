# Liu & Shearer (2021) negative-polarity S reflectors, contiguous US (Supplementary Fig. 17)

Picked depths of topside S reflectors beneath the contiguous United States, on a 1-degree grid, and the outlines
of the two regions the picks are grouped into. Supplementary Fig. 17 compares them with this study's
discontinuity depths.

| File | Contents |
|---|---|
| `Liu_LAB.txt` | lithosphere-asthenosphere boundary, western US: 223 nodes, `Latitude Longitude Depth` (km), median 79 km |
| `Liu_shallow_MLD.txt` | shallow mid-lithospheric discontinuity, central and eastern US: 376 nodes, median 75 km |
| `Liu_deep_MLD.txt` | deep mid-lithospheric discontinuity, central and eastern US: 194 nodes, median 123 km |
| `WesternUS.xy` | outline of the western US region, `lon lat` |
| `CentralEasternUS.xy` | outline of the central and eastern US region, `lon lat` |
| `LiuShearerStationMatches.csv` | this study's 396 contiguous-US stations matched to their nearest-in-depth reflector within 1 degree; built by `../../Final/SI_Discontinuities/BuildLiuShearerStationMatches.py` |

`LiuShearerStationMatches.csv` columns: `station`, `lat`, `lon`, `region` (WUS or CEUS), `cls` (C1-C4),
`z` (our depth, km), `shallow MLD`, `deep MLD`, `LAB` (their depth at the nearest node within 1 degree, blank if
none), `nearest` (the horizon nearest in depth to ours), `dz` (`z` minus that horizon's depth).

Rebuild the table from the files above and the repository's station tables (about 1 s):

```
cd PlotScripts/Final/SI_Discontinuities
python BuildLiuShearerStationMatches.py
```

The rebuild reproduces the committed table byte for byte (checked 2027-01-01).

## Source

Liu & Shearer (2021), *J. Geophys. Res. Solid Earth* 126, e2020JB021624: topside S reflections,
stacked in 2 x 2 degree cells to 150 km depth, with a LAB picked in the western US and shallow and deep MLDs in the
central and eastern US. The depth lists here are their picks on a 1-degree grid. No licence is stated with them.
