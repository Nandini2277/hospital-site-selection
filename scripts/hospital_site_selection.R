# ============================================================
# Hospital Site Selection - Full Pipeline
# ============================================================

library(terra)      # raster handling
library(sf)          # vector handling

# Create district boundary (filtered from GADM level-2 file)
boundary <- st_read("data/district_boundary.shp")
plot(st_geometry(boundary), main = "District Boundary")

# Download elevation data and crop to district
elev <- rast("data/elevation.tif")
plot(elev, main = "Elevation (m)")

# Download population data (coarser resolution - avoids huge file) and crop
pop <- rast("data/population.tif")
plot(pop, main = "Population Density")

# Download road network 
roads <- st_read("data/roads.shp")  
roads <- st_transform(roads, crs(elev))
plot(st_geometry(roads), main = "Road Network", col = "gray40", lwd = 0.5)

# Cyclone points -> distance raster
cyclone <- read.csv("data/cyclone_tracks.csv")
cyclone <- cyclone[-1, ]
cyclone$LAT <- as.numeric(cyclone$LAT)
cyclone$LON <- as.numeric(cyclone$LON)
cyclone_sf <- st_as_sf(cyclone, coords = c("LON", "LAT"), crs = 4326)
cyclone_sf <- st_transform(cyclone_sf, crs(elev))
plot(st_geometry(boundary), main = "Historical Cyclone Track Points")
plot(st_geometry(cyclone_sf), add = TRUE, col = "purple", pch = 4, cex = 0.5)

cyclone_dist <- distance(elev, vect(cyclone_sf))

# Road distance raster
roads <- st_transform(roads, crs(elev))
road_dist <- distance(elev, vect(roads))

# Reclassify each layer into suitability scores (1 = worst, 5 = best)

# lower elevation = better construction/access
elev_rcl <- classify(elev, rbind(
  c(-Inf, 100, 5),
  c(100, 300, 4),
  c(300, 600, 3),
  c(600, 1000, 2),
  c(1000, Inf, 1)
))

# higher population density = more need = better
pop_rcl <- classify(pop, rbind(
  c(-Inf, 100, 1),
  c(100, 500, 2),
  c(500, 1500, 3),
  c(1500, 5000, 4),
  c(5000, Inf, 5)
))

# farther from cyclones = safer = better
cyclone_rcl <- classify(cyclone_dist, rbind(
  c(-Inf, 10000, 1),
  c(10000, 30000, 2),
  c(30000, 60000, 3),
  c(60000, 100000, 4),
  c(100000, Inf, 5)
))

# closer to roads = more accessible = better
road_rcl <- classify(road_dist, rbind(
  c(-Inf, 500, 5),
  c(500, 1500, 4),
  c(1500, 3000, 3),
  c(3000, 6000, 2),
  c(6000, Inf, 1)
))

# Combine all layers into one suitability map (equal weights)

suitability <- elev_rcl + pop_rcl + road_rcl + cyclone_rcl
plot(suitability, main = "Hospital Site Suitability (higher = better)")

# Identify and plot best candidate sites
vals <- values(suitability, na.rm = TRUE)
cell_nums <- which(!is.na(values(suitability)))

# Rank cells by suitability score, descending
ord <- order(vals, decreasing = TRUE)

# Take top 3 cells
top_n <- 3
selected_cells <- c()
i <- 1
while (length(selected_cells) < top_n && i <= length(ord)) {
  candidate <- cell_nums[ord[i]]
  cand_xy <- xyFromCell(suitability, candidate)
  
  # check it's not too close to an already-selected site
  too_close <- FALSE
  if (length(selected_cells) > 0) {
    existing_xy <- xyFromCell(suitability, selected_cells)
    d <- sqrt((existing_xy[,1] - cand_xy[1])^2 + (existing_xy[,2] - cand_xy[2])^2)
    if (any(d < 0.18)) too_close <- TRUE   # ~20km in degree units, adjust as needed
  }
  
  if (!too_close) selected_cells <- c(selected_cells, candidate)
  i <- i + 1
}

best_xy <- xyFromCell(suitability, selected_cells)
best_pts <- vect(best_xy, crs = crs(suitability))

# Plot
plot(st_geometry(boundary), main = "Top 3 Candidate Hospital Sites")
plot(best_pts, add = TRUE, col = "red", pch = 19, cex = 1.5)
text(best_xy[,1], best_xy[,2], labels = 1:nrow(best_xy), pos = 3, col = "red", font = 2)
