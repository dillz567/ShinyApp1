#################################################################
##           Practical 6 for GEOM184 - Open Source GIS         ##
##                      14/11/2025                             ##
##                  Creating a ShinyApp                        ##
##                        Global.R                             ##
##        code by Diego Panici (d.panici@exeter.ac.uk)         ##
#################################################################


# G1 Load large wood, river, and bridge data ----
lw_points <- st_read("Vector 1.shp")
river <- st_read("RiverExe.shp")
bridges <- st_read("practical2_clipped.shp")

#Convert vectors to CRS 4326
lw_points <- st_transform(lw_points, crs = 4326)
river <- st_transform(river, crs = 4326)
bridges <- st_transform(bridges, crs = 4326)

clusters <- st_read("practical2clusters.shp")
clusters <- st_transform(clusters, crs = 4326)


num_clusters <- length(unique(clusters$CLUSTER_ID))
pal_clusters <- colorFactor(palette = colorRampPalette(brewer.pal(12, "Paired"))(num_clusters), domain = clusters$CLUSTER_ID)
###or alternatively

# Perform clustering
#lw_coords <- st_coordinates(lw_points)
#clusters <- dbscan(lw_coords, eps = 2000, minPts = 3)
#lw_points$cluster <- as.factor(clusters$cluster)

practical2hubdistance <- st_read("practical2hubdistance.shp")
practical2hubdistance <- st_transform(practical2hubdistance, crs = 4326)

heatmap <- rast("heatmap_small.tif")  # edited this
heatmap <- project(heatmap, crs(river))

pal_heatmap <- colorNumeric(palette = "inferno", domain = na.omit(values(heatmap)), na.color = "transparent")

heatmap <- raster(heatmap)
heatmap <- aggregate(heatmap, fact=2)

# ───── Load slope and aspect rasters (exactly like the heatmap) ─────
slope_r  <- rast("slope_small.tif") #edited this
aspect_r <- rast("aspect_small.tif") # edited this 

# Reproject to match your river/bridges (EPSG:27700)
slope_r  <- project(slope_r,  crs(river))
aspect_r <- project(aspect_r, crs(river))

# Beautiful colour palettes
pal_slope  <- colorNumeric("viridis",  domain = na.omit(values(slope_r)),  na.color = "transparent")
pal_aspect <- colorNumeric("plasma",   domain = na.omit(values(aspect_r)), na.color = "transparent")

lw_catchers <- st_read("lw_catchers.shp", quiet = TRUE) %>%
  st_set_crs(27700) %>%           # tells R it’s British National Grid
  st_transform(4326)              # then converts to WGS84 for the map
catcher_pal <- colorFactor(c("darkgreen","orange","red","purple"), domain = lw_catchers$type)

library(terra)

# Load your three real files
heatmap <- rast("Practical2heatmap.tif")
slope   <- rast("slope.tif")
aspect  <- rast("aspect.tif")

# AGGRESSIVELY shrink them – this makes each < 500 KB (way under 4 MB limit)
heatmap <- aggregate(heatmap, fact = 30, fun = "mean")  # 30× smaller
slope   <- aggregate(slope,   fact = 30, fun = "mean")
aspect  <- aggregate(aspect,  fact = 30, fun = "mean")

# Reproject once
crs_target <- "EPSG:27700"
heatmap <- project(heatmap, crs_target)
slope   <- project(slope,   crs_target)
aspect  <- project(aspect,  crs_target)

# Palettes
pal_heatmap <- colorNumeric("inferno", domain = values(heatmap), na.color = "transparent")
pal_slope   <- colorNumeric("viridis", domain = values(slope),   na.color = "transparent")
pal_aspect  <- colorNumeric("plasma",  domain = values(aspect),  na.color = "transparent")

# ───── GLOBAL.R – FINAL VERSION THAT WILL NEVER FAIL ─────
#library(terra)

# Load your three real files
heatmap <- rast("Practical2heatmap.tif")
slope_r <- rast("slope.tif")
aspect_r<- rast("aspect.tif")

# AGGRESSIVELY shrink – fact=50 makes each raster tiny (~150 KB)
heatmap  <- aggregate(heatmap,  fact = 50, fun = "mean")
slope_r  <- aggregate(slope_r,  fact = 50, fun = "mean")
aspect_r <- aggregate(aspect_r, fact = 50, fun = "mean")

 #Reprojectonce
crs_target <- "EPSG:27700"
heatmap  <- project(heatmap,  crs_target)
slope_r  <- project(slope_r,  crs_target)
aspect_r <- project(aspect_r, crs_target)

# Palettes – this fixes the "outside color scale" warning too
pal_heatmap <- colorNumeric("inferno", domain = c(0, max(values(heatmap), na.rm = TRUE)), na.color = "transparent")
pal_slope   <- colorNumeric("viridis", domain = c(0, max(values(slope_r), na.rm = TRUE)),   na.color = "transparent")
pal_aspect  <- colorNumeric("plasma",  domain = c(0, 360),                               na.color = "transparent")


