# Receiver-function matrices for the CRISP-RF figures

The receiver-function matrices that Figures 1 and Supplementary Figs. 1, 5 and 11 are drawn from.
Each is a MATLAB v7 file of one matrix of traces (one row per station) with its time or depth axis.

| File | Contents | Used by |
|---|---|---|
| `Data_S1a_raw_RF.mat` | `giant_rf_matrix` (683x1001), `station_names`, `continents`, `latitudes`, `longitudes`, `time_vector` (6.025-31.025 s) | Fig. 1a, SI 5a |
| `Data_S1b_sortedRF.mat` | `rf_matrix` (677x1001) after CRISP-RF denoising and sequencing, `categories` (`LVD`, `LVL`, `HVL`), station names and coordinates, `time_vector` | Fig. 1b, SI 5b-d |
| `Hua_SpRF_Data.mat` | `RF_matrix` (122x301), `depthRange` (0-300 km), `stationNames`, `networkNames`, `NVG_depth`, `PVG_depth` and their probabilities | Fig. 1c, SI 1a |
| `Hua_subset_PsRF_data.mat` | `rf_matrix` (122x1001) for the same 122 stations, `station_names`, `continents`, `time_vector` | Fig. 1d, SI 1b |
| `Data_Residuals_unsequenced.mat` | `imageRFs` (603x1001), the residual traces (the signal removed by CRISP-RF), `t`, `RFStruct` with station coordinates | SI 11a |
| `Data_Residuals_sequenced.mat` | `dataset_imageRFs_reordered` (603x1001), the same traces after sequencing, `time_vector` | SI 11b-c |

## Source

The Ps receiver-function matrices, the residual traces and the denoised and sequenced matrix were
computed for this study from the global Ps receiver functions of the network (see the main text's
Methods); the repository holds the processed matrices, not the raw waveform archive. The Sp receiver
functions in `Hua_SpRF_Data.mat` and the 122-station Ps subset in `Hua_subset_PsRF_data.mat` are from
the global Sp-RF study of Hua et al. (2023) cited in the manuscript, restricted to the stations the two
studies share. No licence is stated with that compilation; it is redistributed here only as the 122
traces the figure draws.

The Ps-RF lag time is converted to depth with `Vp` = 8.1 km/s and `Vs` = 4.55 km/s (the conversion used
throughout the analysis), which gives 10.38 km per second of lag time.

The scripts that compute these matrices from the raw receiver functions (CRISP-RF denoising, the
Sequencer ordering and the residual stack) are not part of this repository; CRISP-RF is at
github.com/OlugbojiLab/CRISP-RF (MIT).
