---
id: 01M8RE8Z4H1BMXF4YRFGBN5CR5
order: 4000
status: current
summary: 'How the RUI is operationalised from LCM: typology, wildland classes, parameters, pixel-level stage.'
paths:
  - R/**
  - analysis/**
  - config/**
---
How the rural-urban interface (RUI) is turned into reproducible rules from LCM (RQ1). The approach adapts the Radeloff WUI framework and [Schug et al. 2023](https://doi.org/10.1038/s41586-023-06320-0 "cite") to UK land cover and administrative units. Inputs are described on [Data](Data.md "id=01M8RE8DSK1BDPQ67SSWPNRMJZ"); how definitions are compared against fires is on [Validation](Validation.md "id=01M8RE9855TFG4VYTWD7M9VMQ9").

## Target typology

[The target typology is the Forestry Commission's four RUI sub-types.]{decided by="James Millington"} They come from the FC's written evidence to the EFRA wildfire inquiry (CWR0180, Rob Gazzard, 2026-05-14):

- **Classic interface:** the urban edge pressing against natural areas, including green belt; a distinct line.
- **Intermix:** land in transition from farm or forest to urban use; rural and urban uses mixed.
- **Isolated interface:** scattered structures (homes, farms) amid large areas of vegetation.
- **Interface islands:** undeveloped land inside urban areas, such as post-industrial sites and river corridors.

No quantitative criteria exist for these sub-types. [What quantitative criteria, if any, does the Forestry Commission intend for each sub-type?]{open by="James Millington"} Clarification has been sought from Rob Gazzard.

## Unit of classification and order of work

[Classify at pixel or edge level from LCM, then aggregate to LSOA 2021 as the reporting unit (edge length, area within d of the edge, address counts by sub-type).]{decided by="James Millington" over="classifying whole LSOAs from their composition"} The 2022 site checks support this: the three fire sites sit in LSOAs in the bottom 10% for built share and straddle LSOA boundaries, so LSOA composition misses the urban edge.

[Compute per-zone composition first (aspatial), then wall-to-wall pixel neighbourhood layers summarised to zones.]{decided by="James Millington" over="per-zone raster tiles"}

[Schug et al. thresholds, such as the 5 km2 minimum large-patch size, are US-derived and are treated as sensitivity ranges, not fixed values.]{decided by="James Millington"}

[An OS-style urban-edge buffer is a candidate rule, with d from 75 to 125 m.]{decided by="James Millington"} Ordnance Survey reports 1.8 million homes (7% of British homes) within 100 m of urban-rural edges, but has not published its method ([OS, 2025-08-12](https://www.ordnancesurvey.co.uk/insights/how-location-data-supports-wildfire-preparedness-across-britain "cite")).

## Wildland classes

[Which LCM classes count as wildland?]{open by="James Millington"} Three nested composites are kept for sensitivity comparison (class by class in the [LCM class key](Data/LCM%20class%20key.md "id=01M8RF3ABE2Z9RF0SPZYD3F7N7")):

| Composite | Adds |
| --- | --- |
| Narrow | Woodland, semi-natural grassland, heath, wetland |
| Broad | Improved grassland (4) |
| Broadest | Arable (3) |

[Improved grassland (class 4) is kept whole.]{decided by="James Millington" on=2026-11-30 over="splitting class 4 into amenity and agricultural grassland"} Pixel-level rules (distance to the urban edge, focal shares) are expected to exclude remote pasture instead. Splitting class 4 with OS Open Greenspace remains a possible sensitivity test.

Observed in the first run (London 2022): LCM puts most grassland, parks included, in class 4, so semi-natural grassland is almost absent and the narrow composite is effectively woodland only. Within 250 m of each 2022 fire site, class 4 is 91% at Wanstead Flats, 49% at Dagenham and 38% at Wennington (plus 31% arable), so the narrow composite misses all three. The sites span sub-types: Wennington is classic interface, Wanstead Flats an interface island. Caveats: three sites only, and a fixed 250 m circle stands in for the burned area.

- [Which grassland classes are fire-relevant in the UK: improved (4) against neutral, calcareous and acid (5-7)?]{open by="James Millington"}
- [Should a minimum wildland patch size exclude urban parks and small fragments, given that Wanstead Flats shows parks can be fire sites in their own right?]{open by="James Millington"}
- [Hierarchical typology (rural/urban first, then woodland, heath-bog, grassland or arable subtype) or a single composite scale?]{open by="James Millington"} Current leaning (restated 2026-12-01, not decided): hierarchical subtypes (woodland, heath-bog, grassland, arable), with narrow and broad as a sensitivity setting on the first-step thresholds only.

## Parameter space

Each of these is to be tested empirically rather than fixed in advance:

- [What minimum wildland share qualifies as RUI (candidates 10%, 25%, 50%)?]{open by="James Millington"}
- [What minimum urban (LCM 20/21) share is needed so that remote moorland is not classed as RUI?]{open by="James Millington"}
- [Does adjacency to wildland in a neighbouring zone confer RUI status (Radeloff interface logic), or only co-occurrence within the zone?]{open by="James Millington"}
- [Which spatial arrangement metrics, if any, should be used (landscapemetrics is under consideration)?]{open by="James Millington"}

## Pixel-level stage

The planned layers, computed once per wildland definition on the full raster, with thresholds applied only at the zone-summary step so the parameter sweep stays cheap:

1. Wildland masks per composite, and the built mask (20/21).
2. Distance to the urban edge (the buffer rule, and the exclusion of remote class 4 pasture); the reverse, built to wildland, for exposure (RQ3).
3. Focal wildland share in circular windows (r = 100, 250, 500 m).
4. Large wildland patches (minimum size 0.5-5 km2) and distance to them, to separate interface islands from classic interface.
5. Zone summaries: wildland area within d of the edge, built area within d of wildland, mean focal share, edge length.

[How should study-area edge effects be handled: flag zones within the largest radius of the raster edge, or clip a wider LCM extent?]{open by="James Millington"}
