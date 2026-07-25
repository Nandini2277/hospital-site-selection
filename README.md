# GIS-Based Hospital Site Suitability Analysis (Kancheepuram District, Tamil Nadu)

## Abstract

This project identifies suitable locations for new hospital facilities in **Kancheepuram District, Tamil Nadu, India**, using a **GIS-based multi-criteria overlay analysis**. Five criteria—**elevation**, **population density**, **distance from historical flood events**, **distance from historical cyclone tracks**, and **proximity to the road network**—were each reclassified onto a common **1–5 ordinal suitability scale** and summed with equal weighting to produce a composite suitability raster.

The top candidate sites were then extracted using a minimum inter-site spacing constraint of **20 km**, ensuring geographic spread and reducing redundant clustering of recommendations.



\---



\## 1. Introduction



\### 1.1 Background



Hospital placement strongly influences healthcare access, emergency response times, and equity of service delivery. Poorly sited facilities can leave dense populations underserved or place critical infrastructure in hazard-prone zones. GIS enables a transparent, repeatable, data-driven approach for evaluating potential hospital locations across multiple criteria simultaneously.



\### 1.2 Problem Statement



Kancheepuram District requires a systematic approach to identify future hospital locations that balance:



\- population need,

\- terrain suitability,

\- flood and cyclone exposure, and

\- accessibility through road infrastructure.



\### 1.3 Objectives



\- Compile and align multi-source geospatial data (boundary, elevation, population, flood events, cyclone tracks, roads) to a common grid.

\- Reclassify each criterion onto a common ordinal suitability scale.

\- Combine criteria into a composite suitability surface using equal weighting.

\- Identify and map top candidate sites spaced at least \*\*20 km\*\* apart.



\### 1.4 Study Area



The analysis focuses on \*\*Kancheepuram District, Tamil Nadu, India\*\* (approximately \*\*79.55°E–80.26°E\*\* and \*\*12.21°N–13.13°N\*\*).  

The district boundary was extracted from \*\*GADM Level-2\*\* administrative data (`gadm41\_IND\_2.shp`, filtered where `NAME\_2 == "Kancheepuram"`).



\---



\## 2. Data Sources



All layers were reprojected to a common CRS (\*\*EPSG:4326\*\*) and aligned to the elevation raster grid (used as reference resolution).



| Criterion | Dataset | Source | Format |

|---|---|---|---|

| Administrative boundary | GADM Level-2 (India) | gadm.org v4.1 | Shapefile |

| Elevation | SRTM 30m DEM | NASA/USGS SRTM via `geodata::elevation\_30s()` | GeoTIFF |

| Population density | GPW v4 | CIESIN via `geodata::population()` | GeoTIFF |

| Flood hazard proxy | Historical flood event centroids | Dartmouth Flood Observatory | Shapefile |

| Cyclone hazard proxy | IBTrACS North Indian Ocean track points | NOAA NCEI IBTrACS v04r01 | CSV |

| Road network | OSM road lines | BBBike extract / OpenStreetMap | Vector |



\### 2a. Files used in the pipeline



\- `district\_boundary.shp`: Kancheepuram district boundary (1 feature, EPSG:4326)

\- `gadm41\_IND\_2.\*`: upstream GADM source files

\- `elevation.tif`: cropped elevation raster (85 × 109 cells, \~0.0083° resolution)

\- `population.tif`: cropped population raster (same grid/CRS as elevation)

\- `flood\_events.shp`: flood-event centroids

\- `cyclone\_tracks.csv`: IBTrACS NI track points (with units-description row removed during load)

\- `roads\_raw.gpkg`: raw OSM extract

\- `roads.shp`: cleaned final road layer (87,910 features; vehicle-accessible highway types)



\---



\## 3. Methodology



\### 3.1 Overview



This is an \*\*ordinal MCDA overlay\*\* workflow. Each criterion is reclassified into suitability bands:



\- \*\*1 = least suitable\*\*

\- \*\*5 = most suitable\*\*



Scores are summed directly.



\### 3.2 Data Preparation



Using R (`terra`, `sf`):



\- raster layers loaded and aligned to a common grid,

\- road data filtered to vehicle-accessible classes and clipped to district,

\- hazard points converted/validated and projected as needed.



\### 3.3 Distance Surfaces



Three Euclidean distance rasters were created:



\- distance to nearest flood-event centroid,

\- distance to nearest cyclone track point,

\- distance to nearest road segment.



\### 3.4 Reclassification Rules (1–5)



| Criterion | Rule |

|---|---|

| Elevation | lower elevation → higher score |

| Population density | higher density → higher score |

| Distance from flood events | farther → higher score |

| Distance from cyclone tracks | farther → higher score |

| Distance from roads | closer → higher score |



\#### Class breaks



\- \*\*Elevation (m):\*\* `<100→5`, `100–300→4`, `300–600→3`, `600–1000→2`, `>1000→1`

\- \*\*Population density:\*\* `<100→1`, `100–500→2`, `500–1500→3`, `1500–5000→4`, `>5000→5`

\- \*\*Flood distance (m):\*\* `<1000→1`, `1000–3000→2`, `3000–6000→3`, `6000–10000→4`, `>10000→5` \*(confirm/finalize based on event density)\*

\- \*\*Cyclone distance (m):\*\* `<10000→1`, `10000–30000→2`, `30000–60000→3`, `60000–100000→4`, `>100000→5`

\- \*\*Road distance (m):\*\* `<500→5`, `500–1500→4`, `1500–3000→3`, `3000–6000→2`, `>6000→1`



\### 3.5 Composite Suitability



\\\[

\\text{Suitability} = E + P + F + C + R

\\]



Where:



\- `E` = elevation score

\- `P` = population score

\- `F` = flood-distance score

\- `C` = cyclone-distance score

\- `R` = road-distance score



Total score range: \*\*5 (worst) to 25 (best)\*\*.



\### 3.6 Candidate Site Extraction



Cells are ranked by descending suitability score, then selected greedily under a minimum spacing rule of \*\*20 km\*\* (distance checked in projected CRS \*\*EPSG:32644\*\*).



\---



\## 4. Results



> Replace placeholders below with values from your final run outputs.



\### 4.1 Suitability Distribution



High-suitability zones are expected where favorable terrain and road access align with population demand while maintaining lower hazard exposure.



\### 4.2 Candidate Sites



| Rank | Latitude, Longitude | Suitability Score |

|---|---|---|

| 1 | \[lat, lon] | \[XX] |

| 2 | \[lat, lon] | \[XX] |

| 3 | \[lat, lon] | \[XX] |

| ... | ... | ... |



\---



\## 5. Discussion



\- \*\*Population alignment:\*\* Evaluate whether top-ranked sites coincide with high-demand areas.

\- \*\*Hazard trade-offs:\*\* Coastal/high-demand zones may be down-ranked by flood/cyclone proximity.

\- \*\*Elevation vs flood tension:\*\* Lower elevation improves construction/access score but may worsen flood-risk score.

\- \*\*Limitations:\*\*

&#x20; - equal weighting may not reflect policy priorities,

&#x20; - ordinal bands reduce precision vs continuous scaling,

&#x20; - OSM completeness varies spatially,

&#x20; - flood/cyclone proximity is a historical proxy, not a probabilistic forecast model.

\- \*\*Sensitivity:\*\* Consider testing alternate class breaks, weights, and spacing thresholds.



\---



\## 6. Conclusion



This project demonstrates a reproducible open-data GIS workflow in R for screening hospital sites using ordinal multi-criteria overlay. The resulting top-ranked, spatially separated candidates are intended as a \*\*decision-support shortlist\*\* for further ground validation, planning review, and stakeholder consultation.



\---



\## 7. Repository Structure



```text

.

├── district\_boundary.shp

├── gadm41\_IND\_2.shp (+ supporting files)

├── elevation.tif

├── population.tif

├── flood\_events.shp

├── cyclone\_tracks.csv

├── roads\_raw.gpkg

├── roads.shp

├── <analysis\_script>.R

└── README.md

```



\---



\## 8. Reproducibility



\### Requirements



\- R (recommended >= 4.2)

\- Packages: `terra`, `sf`, `geodata` (if re-downloading base rasters)



\### Suggested workflow



1\. Load boundary, elevation, population rasters.

2\. Load and clean roads; load flood/cyclone point data.

3\. Build distance rasters.

4\. Reclassify each criterion to 1–5.

5\. Sum criteria equally to create composite suitability raster.

6\. Rank cells and extract top candidates with 20 km minimum spacing.

7\. Export maps and site table.



\---



\## 9. References



\- \*\*GADM\*\* v4.1 — https://gadm.org  

\- \*\*NASA/USGS SRTM\*\* (via `geodata::elevation\_30s()`)  

\- \*\*CIESIN GPW v4\*\* (via `geodata::population()`)  

\- \*\*Dartmouth Flood Observatory\*\* — https://floodobservatory.colorado.edu/Archives/index.html  

\- \*\*NOAA NCEI IBTrACS v04r01\*\* — https://www.ncei.noaa.gov/products/international-best-track-archive  

\- \*\*OpenStreetMap contributors (ODbL)\*\* via BBBike — https://extract.bbbike.org  

\- Hijmans, R.J. — `terra` R package  

\- Pebesma, E. — `sf` R package  

\- Hijmans, R.J. — `geodata` R package



\---


## 10. License & Data Attribution

### Code License
This repository’s **code** is licensed under the **MIT License**.  

### Data Licensing and Attribution
Geospatial datasets in `data/` are provided for reproducibility and remain subject to their **original source licenses and terms**.  
Users are responsible for verifying reuse permissions before redistribution or commercial use.

Key sources include:

- **OpenStreetMap (via BBBike extract):** ODbL 1.0  
- **NOAA IBTrACS:** NOAA/NCEI terms  
- **GADM:** academic/non-commercial restrictions may apply (check latest terms)  
- **Dartmouth Flood Observatory:** follow provider terms  
- **SRTM / GPW inputs (via geodata):** provider-specific terms
