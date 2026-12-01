---
id: 01M8RE6G7AKB32KEXR9RVZEHPN
order: 1000
---
A record of methods decisions and open questions for a solo research project on the UK rural-urban interface (RUI) and wildfire risk, written for James Millington and the coding agents working in this repository. The project summarises UKCEH Land Cover Map data to LSOAs and tests which RUI definitions best explain where UK fires have occurred and how much firefighting they needed. Read [How we write this wiki](How%20we%20write%20this%20wiki.md "id=01M8RE7RQN61BKR3Y39DNB54YN") before editing.

## Start here

- [Overview](Overview.md "id=01M8RE9GB6K98HBZERW81STD40"): aims, research questions, phases and the pipeline at a glance
- [Data](Data.md "id=01M8RE8DSK1BDPQ67SSWPNRMJZ"): LCM, LSOA boundaries, census and deprivation, fire incidents; with the [LCM class key](Data/LCM%20class%20key.md "id=01M8RF3ABE2Z9RF0SPZYD3F7N7") for quick reference
- [RUI definition](RUI%20definition.md "id=01M8RE8Z4H1BMXF4YRFGBN5CR5"): typology, wildland classes, parameter space, pixel-level stage
- [Validation](Validation.md "id=01M8RE9855TFG4VYTWD7M9VMQ9"): outcomes, ignition pressure, cross-validation, independent checks
- [Decisions](Decisions.md "id=01M8REABK3JVV79NDN2HS4V1FQ") and [Open questions](Open%20questions.md "id=01M8REABKRXRV97VXJ8YM4SJJE"): indexes of everything marked across the pages

## Where things stand (2026-12-01)

Phase 1 (Greater London and surrounding counties, LCM 2022) has a tested zone-composition stage. The next step is the pixel-level stage on the full raster: masks, distance to the urban edge, focal wildland share and large patches, summarised to LSOAs.

## Recent decisions

- 2026-12-01: primary outcome is a binary NFCC-qualifying wildfire per LSOA-year, secondary is appliance-hours ([Validation](Validation.md "id=01M8RE9855TFG4VYTWD7M9VMQ9"))
- 2026-12-01: spatial block CV by county or FRS area, with multiple-testing correction ([Validation](Validation.md "id=01M8RE9855TFG4VYTWD7M9VMQ9"))
- 2026-12-01: LCM 2022 throughout Phase 1, year-matched LCM in Phase 2 ([Data](Data.md "id=01M8RE8DSK1BDPQ67SSWPNRMJZ"))

All [decisions](Decisions.md "id=01M8REABK3JVV79NDN2HS4V1FQ").

## Key open questions

- Which LCM classes count as wildland, and which grassland classes are fire-relevant
- Wildland and urban share thresholds, and whether adjacency across zones counts
- Whether NFCC resource criteria are an outcome filter or a tested parameter
- How to harmonise 2013-2021 fires to LSOA 2021 boundaries
- Geocoded incident data outside London likely needs a data-access agreement

All [open questions](Open%20questions.md "id=01M8REABKRXRV97VXJ8YM4SJJE").
