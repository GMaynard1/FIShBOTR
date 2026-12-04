## ---------------------------
## Script name: fishbot_download.R
##
## Purpose of script: Downloads the fishbot data from ERDDAP according to user inputs
##
## Date Created: 2026-12-02
##
## Software code created by U.S. Government employees is
## not subject to copyright in the United States
## (17 U.S.C. §105).
##
## Email: sarah.salois@noaa.gov or george.maynard@noaa.gov
##
## ---------------------------
## Notes: This should be performance tested against rerddap if we go with .csv
##
## ---------------------------
#' fishbot_download
#' 
#' Downloads a .csv file containing oceanographic variable of interest within a
#' date range and specified area. 
#'
#' @param coords The coordinates defining the subset of the dataset to download.
#'  Values must be provided in the format lat_min, lat_max, lon_min, lon_max.
#'  The default is to download the entire region c(20,60,-90,-40).
#' @param vars Character vector of variables to download. Valid options are 
#'  'temperature', 'salinity', and 'dissolved_oxygen' (or any combination thereof).
#'   Required; no default value is provided. 
#' @param startDate The earliest date to return. Must be provided in the format 
#'  yyyy-mm-dd. Required; no default value is provided. 
#' @param endDate The latest date to return. Must be provided in the format 
#'  yyyy-mm-dd. Required; no default value is provided. 
#' 
#' @return Returns a dataframe including the following variables
#'    - time: yyyy-mm-dd (UTC)
#'    - latitude: NAD83 (decimal degrees)
#'    - longitude: NAD83 (decimal degrees)
#'    - grid_id: Grid cell identifier
#'    - depth: GEBCO depth of the cell in meters)
#'    - stat_area: NOAA statistical area the cell is in)
#'    - data_provider: Name of the program(s) contributing to observations in a cell
#'    - fishery_dependent: Flag for fishery dependent/ independent source data
#'    - temperature: Average bottom temperature of a cell (°C)
#'    - temperature_min: Minimum observed bottom temperature of a cell (°C)
#'    - temperature_max: Maximum observed bottom temperature of a cell (°C)
#'    - temperature_std: Standard deviation of bottom temperature in a cell (°C)
#'    - temperature_count: Number of observations of bottom temperature in a cell
#'    - salinity: Average bottom salinity of a cell (Absolute salinity, g/kg)
#'    - salinity_min: Minimum observed bottom salinity of a cell (g/kg)
#'    - salinity_max: Maximum observed bottom salinity of a cell (g/kg)
#'    - salinity_std: Standard deviation of bottom salinity of a cell (g/kg)
#'    - salinity_count: Number of observations of bottom salinity in a cell
#'    - dissolved_oxygen: Average bottom dissolved oxygen of a cell (mg/L)
#'    - dissolved_oxygen_min: Minimum observed dissolved oxygen of a cell (mg/L)
#'    - dissolved_oxygen_max: Maximum observed dissolved oxygen of a cell (mg/L)
#'    - dissolved_oxygen_std: Standard deviation of bottom salinity of a cell (mg/L)
#'    - dissolved_oxygen_count: Number of observations of bottom dissolved oxygen in a cell 
#'    
#'      
#'
#' @examples
#'
#' fishbot_download(
#'   coords = c(36,41.87264,-77.22503,-70), 
#'   vars = c('temperature','salinity'),
#'   startDate = '2023-08-01',
#'   endDate = '2023-08-31'
#'   )
#'   
#' @export

fishbot_download=function(coords = c(20,60,-90,-40),
                          vars=c('temperature', 'salinity', 'dissolved_oxygen'),
                          startDate,endDate){
  ## Make sure dates are strings
  if (!is.character(startDate) || !is.character(endDate)) {
    stop("startDate and endDate must be character strings in 'YYYY-MM-DD' format.")
  }
  ## Select subset if desired
  if (!is.numeric(coords) || length(coords) != 4) {
    stop("coords must be a numeric vector of length 4: c(lat_min, lat_max, lon_min, lon_max).")
  }
  if (coords[1] >= coords[2] || coords[3] >= coords[4]) {
    stop("Invalid coords: ensure lat_min < lat_max and lon_min < lon_max.")
  } 
  vars <- match.arg(vars, choices = c('temperature', 
                                      'salinity', 
                                      'dissolved_oxygen'),
                    several.ok = TRUE)
  add_stats <- c('', '_min', '_max', '_std', '_count')
  obs_vars <- as.vector(outer(vars, add_stats, paste0))
  ancillary_vars <- c('time', 'latitude', 'longitude', 'grid_id', 
                      'depth','stat_area','data_provider', 'fishery_dependent')
  all_vars <- c(ancillary_vars, obs_vars)
 
  ## Paste parameters together to create URL
  base_url <- 'https://erddap.ondeckdata.com/erddap/tabledap/fishbot_realtime.csvp?'
  var_string <- URLencode(paste(all_vars, collapse = ','), reserved = TRUE)
  url=paste0(
    base_url, 
    var_string,
    '&time%3E=',
    startDate,
    "T00%3A00%3A00Z&time%3C=",
    endDate,
    "T00%3A00%3A00Z&latitude%3E=",
    coords[1],
    "&latitude%3C=",
    coords[2],
    "&longitude%3E=",
    coords[3],
    "&longitude%3C=",
    coords[4]
  )
  data=read.csv(url)
  return(data)
}


