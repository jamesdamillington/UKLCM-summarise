---
id: 01M8RE6G7AKB32KEXR9RVZEHPN
order: 1000
---
A record of methods decisions and open questions for a solo research project on the UK rural-urban interface (RUI) and wildfire risk, written for James Millington and the coding agents working in this repository. The project summarises UKCEH Land Cover Map data to LSOAs and tests which RUI definitions best explain where UK fires have occurred and how much firefighting they needed. Read [How we write this wiki](How%20we%20write%20this%20wiki.md "id=01M8RE7RQN61BKR3Y39DNB54YN") before editing.

## Start here

- [Overview](Overview.md "id=01M8RE9GB6K98HBZERW81STD40"): aims, research questions, phases and the pipeline at a glance
- [Data](Data.md "id=01M8RE8DSK1BDPQ67SSWPNRMJZ"): LCM, LSOA boundaries, census and deprivation, fire incidents; with the [LCM class key](Data/LCM%20class%20key.md "id=01M8RF3ABE2Z9RF0SPZYD3F7N7") for quick reference
- [RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"): typology, vegetation classes, parameter space, neighbourhood stage
- [Validation](Validation.md "id=01M8RE9855TFG4VYTWD7M9VMQ9"): outcomes, ignition pressure, cross-validation, independent checks
- [Decisions](Decisions.md "id=01M8REABK3JVV79NDN2HS4V1FQ") and [Open questions](Open%20questions.md "id=01M8REABKRXRV97VXJ8YM4SJJE"): indexes of everything marked across the pages

## Where things stand (2026-12-02)

Phase 1 (Greater London and surrounding counties, LCM 2022) has a tested zone-composition stage. The neighbourhood stage was designed on 2026-12-01 (masks, surface-spread and spotting distances, focal vegetation share, patches, edge length, long-format zone summaries). Masks and the surface-spread and straight-line distances are built and tested in `R/neighbourhood.R` and wired into `_targets.R`; the first pipeline run on the London clip (2026-12-01) took 16.7 minutes and peaked at 13.9 GB of memory (details on [RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5")). Its rasters were checked in QGIS on 2026-12-02 (reference fire sites, water barriers, NoData at the clip edge, masks); rock and sediment classes were made barriers to surface spread, and the wiring code was fixed so that the slow surface distances rerun only when their inputs change. A rerun with these changes (2026-12-02, 22 minutes, 13.9 GB peak) showed the one remaining problem, a 7.1 km route from Southend Pier through unmapped estuary (NoData), which is to be fixed by making NoData a barrier once the 5 km buffered clip exists. Next are patches, focal share, edge length and zone summaries one file at a time, for surface-spread-only definitions while ember questions are with colleagues. Terms are defined in `GLOSSARY.md`.

## Recent decisions

- 2026-12-02: NoData becomes a barrier to surface spread once the 5 km buffered clip exists ([RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"))
- 2026-12-02: Phase 1 spotting is unweighted by fuel, independent of weather (summer drought assumed), with every built cell a receiver; surface-only definitions are developed while ember questions go to Tom Smith and Francesco Restuccia ([RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"))
- 2026-12-02: rock and sediment classes (LCM 12, 15-18) are barriers to surface spread, like water ([RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"))
- 2026-12-02: classes regrouped from LCM2022 definitions (acid grassland with bracken separate; heath and bog together); ember sets cross deciduous woodland with heath_bog ([RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"))
- 2026-12-02: LCM built classes used as they are; OS data for vegetation inside 20/21 left to a later iteration ([Data](Data.md "id=01M8RE8DSK1BDPQ67SSWPNRMJZ"))
- 2026-12-01: "vegetation" replaces "wildland"; composites are `veg_seminatural`, `veg_grassland`, `veg_all` ([RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"))
- 2026-12-01: reach = surface spread around water or spotting from ember-producing vegetation ([RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"))
- 2026-12-01: structures from OS Open UPRN, no AddressBase ([Data](Data.md "id=01M8RE8DSK1BDPQ67SSWPNRMJZ"))
- 2026-12-01: primary outcome is a binary NFCC-qualifying wildfire per LSOA-year, secondary is appliance-hours ([Validation](Validation.md "id=01M8RE9855TFG4VYTWD7M9VMQ9"))
- 2026-12-01: spatial block CV by county or FRS area, with multiple-testing correction ([Validation](Validation.md "id=01M8RE9855TFG4VYTWD7M9VMQ9"))
- 2026-12-01: LCM 2022 throughout Phase 1, year-matched LCM in Phase 2 ([Data](Data.md "id=01M8RE8DSK1BDPQ67SSWPNRMJZ"))

All [decisions](Decisions.md "id=01M8REABK3JVV79NDN2HS4V1FQ").

## Key open questions

- Which LCM classes count as vegetation, and which grassland classes are fire-relevant
- Vegetation and urban share thresholds, and whether adjacency across zones counts
- Whether NFCC resource criteria are an outcome filter or a tested parameter
- How to harmonise 2013-2021 fires to LSOA 2021 boundaries
- Geocoded incident data outside London likely needs a data-access agreement
- Pruning the parameter sweep (432 combinations for one measure)

All [open questions](Open%20questions.md "id=01M8REABKRXRV97VXJ8YM4SJJE").
