#################################################################
##           Practical 6 for GEOM184 - Open Source GIS         ##
##                      14/11/2025                             ##
##                  Creating a ShinyApp                        ##
##                         App.R                               ##
##        code by Diego Panici (d.panici@exeter.ac.uk)         ##
#################################################################


# Load packages ----

install.packages("sp")
install.packages("shiny")
install.packages("leaflet")
install.packages("raster")
install.packages("ggplot2")
install.packages("ggiraph")
install.packages("RColorBrewer")
install.packages("terra")
install.packages("leafem")
install.packages("dplyr")
library(shiny)
library(leaflet)
library(sf)
library(raster)
library(ggplot2)
library(ggiraph)
library(RColorBrewer)
library(terra)
library(leafem)
library(dplyr)

options(shiny.maxRequestSize = 1000 * 1024^2)


# Run global script containing all your relevant data ----
source("textcolorpurpleGlobal.R")

# Define UI for visualisation ----
source("textcolorpurpleUI.R")

ui <- navbarPage("Instream large wood on the River EXE", id = 'nav',
                 tabPanel("Map", 
                          div(class="outer",
                              leafletOutput("map", height = "calc(100vh - 70px)")
                          )
                 )
)

# Define the server that performs all necessary operations ----
server <- function(input, output, session){
  source("textcolorpurpleServer.R", local = TRUE)
}

# Run the application ----
shinyApp(ui, server)
