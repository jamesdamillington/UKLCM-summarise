---
id: 01M8RF3ABE2Z9RF0SPZYD3F7N7
order: 1000
status: current
summary: The 21 LCM classes with their provisional group and wildland composite.
paths:
  - R/lcm_classes.R
  - config/**
---
A quick reference to the 21 UKCEH LCM classes (scheme `lcm2021_21class`, LCM 2017 onwards), with the class group each sits in and the narrowest wildland composite that includes it. Groups and composites follow the provisional grouping `provisional_v0` in `config/config.yml`; class names come from `lcm_class_table()` in `R/lcm_classes.R`. Both are provisional, since the wildland classes are not decided (see [RUI definition](../RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5")). Update this table when the grouping changes.

The composites are nested: Narrow is within Broad, which is within Broadest. "Narrow" in the last column means the class is in all three.

| Code | Class | Group | Wildland from |
| --- | --- | --- | --- |
| 1 | Deciduous woodland | deciduous_woodland | Narrow |
| 2 | Coniferous woodland | coniferous_woodland | Narrow |
| 3 | Arable | arable | Broadest |
| 4 | Improved grassland | improved_grassland | Broad |
| 5 | Neutral grassland | seminatural_grassland | Narrow |
| 6 | Calcareous grassland | seminatural_grassland | Narrow |
| 7 | Acid grassland | seminatural_grassland | Narrow |
| 8 | Fen | wetland | Narrow |
| 9 | Heather | heath | Narrow |
| 10 | Heather grassland | heath | Narrow |
| 11 | Bog | wetland | Narrow |
| 12 | Inland rock | bare_coastal | Never |
| 13 | Saltwater | water | Never |
| 14 | Freshwater | water | Never |
| 15 | Supralittoral rock | bare_coastal | Never |
| 16 | Supralittoral sediment | bare_coastal | Never |
| 17 | Littoral rock | bare_coastal | Never |
| 18 | Littoral sediment | bare_coastal | Never |
| 19 | Saltmarsh | wetland | Narrow |
| 20 | Urban | urban | Built |
| 21 | Suburban | suburban | Built |

Raster bands: 1 = class, 2 = per-parcel probability (0-100), 3 = parcel purity (0-100). NoData = 0.

Observed (London 2022, 2026-11-30): classes 5-7 are almost absent, because LCM puts most grassland, parks included, in class 4.
