# Temperature at 100 km depth from two thermal models

`TemperatureAt100km.mat` holds the temperature at 100 km depth on a 1-degree global grid
(360 longitudes centred on whole degrees, 180 latitudes), for the two thermal models the
manuscript uses:

| Variable | Model | Source |
|---|---|---|
| `T_CAM22` | CAM-22 | Priestley, K., Ho, T., Takei, Y. & McKenzie, D. (2024), *Earth Planet. Sci. Lett.* 626, 118525, doi:10.1016/j.epsl.2023.118525 (`Data/Velocity_Models/CAM2022-vs-tmp.r0.0.nc` in this repository) |
| `T_WINTERC` | WINTERC-G | Fullea, J., Lebedev, S., Martinec, Z. & Celli, N. L. (2021), *Geophys. J. Int.* 226, 146-191 |

`lon` and `lat` are the grid axes in degrees; `T_CAM22` and `T_WINTERC` are
`numel(lat) x numel(lon)` arrays in degrees Celsius. Cells where a model has no value are `NaN`
(CAM-22 is defined over continents only).

## How this file was made

Each field is the model's temperature interpolated to 100 km depth on the grid above. For CAM-22
the temperature volume `tmp` of the netCDF file is read directly and interpolated linearly. The
WINTERC-G field is the same interpolation applied to the published WINTERC-G temperature volume.

Rebuilding the CAM-22 field from the netCDF in this repository takes about two minutes on a laptop
(reading the volume and interpolating 64,800 points). The WINTERC-G model files are not
redistributed here; download them from the source above and interpolate in the same way.

## Citation

Cite the two model papers above for the temperatures. This file only regrids them.
