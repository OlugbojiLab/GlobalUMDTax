# Carbonate occurrences

`Carbonate_Distribution.csv` is the global compilation of carbonate occurrences used by SI 7 and
SI 8: 594 rows, one per occurrence, with longitude, latitude and age.

Source: the compilation of carbonatite occurrences and ages in the supplementary material of
Gibson, S., McKenzie, D. & Lebedev, S. (2024), The distribution and generation of carbonatites,
*Geology* 52(9), 667–671, [doi:10.1130/G52141.1](https://doi.org/10.1130/G52141.1). The file is the
table as used in the study, unchanged. Column `Age` is in millions of years and is empty where the age is
unknown.

The scripts use the compilation only to split the carbonate-proximate stations by the age of their
nearest occurrence (`Age` < 200 Ma, > 200 Ma, or unknown). The proximity flag itself is in
`Data/MachineLearningData/rf_global_clustering/data/CarbonateProximity.csv`.

## Columns

`ID Number`, `Long`, `Lat`, `Age_WK_2008`, `Age for distribution`, `Age`, `Age Error`,
`Method(Target)`, `Method(System)`, `Method(Rock type)`, `Method(Technique)`, `Locality`, `Country`,
`Continent`.
