#################################################################
## GEOM184 Practical 6 – FINAL WORKING server.R (19 Nov 2025) ##
#################################################################

# ───── MAIN MAP (everything fixed: pipe chain, size, layers control) ─────
output$map <- renderLeaflet({
  leaflet() %>%
    setView(lng = -3.486690, lat = 50.899281, zoom = 9.5) %>%
    
    addProviderTiles(providers$OpenStreetMap, group = "OpenStreetMap") %>%
    
    # YOUR THREE RASTERS (already tiny & fast from global.R)
    addRasterImage(heatmap, colors = pal_heatmap, opacity = 0.7, group = "LW Heatmap") %>%
    addRasterImage(slope_r, colors = pal_slope,   opacity = 0.7, group = "Slope (°)") %>%
    addRasterImage(aspect_r,colors = pal_aspect,  opacity = 0.7, group = "Aspect (°)") %>%
    
    # Mouse-over value query on heatmap
    addImageQuery(heatmap,
                  layerId = "Heatmap",
                  prefix = "Density: ",
                  digits = 2,
                  position = "topright",
                  type = "mousemove",
                  group = "LW Heatmap") %>%
    
    # Bridges
    addCircles(data = bridges,
               color = "black", fillColor = "purple", fillOpacity = 0.8,
               weight = 2, radius = 50, group = "Bridges") %>%
    
    # Large wood catchers
    addCircleMarkers(data = lw_catchers,
                     radius = 12, color = "black", weight = 3,
                     fillColor = "red", fillOpacity = 0.9,
                     popup = ~paste("<b>Large Wood Catcher</b><br>ID:", id),
                     group = "LW Catchers") %>%
    
    # ←←←← EVERYTHING BELOW IS NOW CORRECTLY CHAINED →→→→
    addLayersControl(
      baseGroups = "OpenStreetMap",
      overlayGroups = c("LW Heatmap", "Slope (°)", "Aspect (°)",
                        "Bridges", "LW Catchers", "Large Wood", "Hub Distances"),
      options = layersControlOptions(collapsed = FALSE)
    ) %>%
    addLegend("bottomleft", pal = pal_heatmap, values = values(heatmap), title = "LW Density") %>%
    addLegend("bottomleft", pal = pal_slope,   values = values(slope_r),   title = "Slope (°)") %>%
    addLegend("bottomleft", pal = pal_aspect,  values = values(aspect_r),  title = "Aspect (°)") %>%
    
    # Start with rasters off so the app loads instantly
    hideGroup(c("LW Heatmap", "Slope (°)", "Aspect (°)"))
})

# ───── LARGE WOOD POINTS (clusters) ─────
observe({
  leafletProxy("map") %>%
    clearGroup("Large Wood") %>%
    addCircleMarkers(data = clusters,
                     fillColor = ~pal_clusters(CLUSTER_ID),
                     color = "black", weight = 1, radius = 5,
                     fillOpacity = 0.7,
                     popup = ~paste("<b>Type:</b>", LW_Type,
                                    "<br><b>Imagery:</b>", Satellite,
                                    "<br><b>Cluster:</b>", CLUSTER_ID),
                     group = "Large Wood")
})

# ───── BRIDGES POP-UP ─────
observe({
  leafletProxy("map") %>%
    clearGroup("Bridges") %>%
    addCircleMarkers(data = bridges,
                     color = "red", weight = 2, radius = 6,
                     fillColor = "yellow", fillOpacity = 0.8,
                     popup = ~paste("<b>Owner:</b>", OWNER,
                                    "<br><b>Bridge:</b>", BRIDGE.NAM),
                     group = "Bridges")
})

# ───── HUB DISTANCE LINES (if you have them) ─────
observe({
  leafletProxy("map") %>%
    clearGroup("Hub Distances") %>%
    addPolylines(data = practical2hubdistance,
                 color = "black", weight = 2, opacity = 0.8,
                 group = "Hub Distances")
})