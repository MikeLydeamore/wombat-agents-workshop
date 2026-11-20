# Wombat Analytics - pedestrian forecasting pipeline
#
# Ingest: read the City of Melbourne hourly counts snapshot and
# aggregate to sensor-day totals.

library(dplyr)
library(readr)
library(lubridate)

RAW_HOURLY <- "data/raw/hourly_counts_snapshot.csv"
LOCATIONS <- "data/raw/sensor_locations.csv"
PROCESSED <- "data/processed/daily_counts.csv"

#' Read the sensor location lookup table
read_sensor_locations <- function(path = LOCATIONS) {
  read_csv(path, show_col_types = FALSE) |>
    mutate(location_id = as.integer(location_id))
}

#' Read the raw hourly counts snapshot
read_hourly <- function(path = RAW_HOURLY) {
  read_csv(path,
           col_types = cols(
             id = col_double(),
             location_id = col_integer(),
             sensing_date = col_date(),
             hourday = col_integer(),
             pedestriancount = col_integer(),
             .default = col_character()
           ))
}

#' Basic sanity checks on the hourly data.
#'
#' Note: DST transitions are known to be odd in this feed. When AEDT
#' ends in April an hour is observed twice; when it starts in October
#' an hour goes missing. validate_hourly() reports these but does not
#' yet correct them (see AGENTS.md).
validate_hourly <- function(hourly) {
  stopifnot(is.data.frame(hourly))
  stopifnot(all(c("location_id", "sensing_date", "hourday", "pedestriancount") %in%
                  names(hourly)))
  stopifnot(!anyNA(hourly$pedestriancount))
  stopifnot(all(hourly$pedestriancount >= 0))

  dupes <- hourly |>
    filter(location_id == 1) |>
    mutate(timestamp = ymd_h(paste(sensing_date, hourday),
                             tz = "UTC")) |>
    summarise(n_dupes = sum(duplicated(timestamp))) |>
    pull(n_dupes)

  if (dupes > 0) {
    message(sprintf("note: %d duplicate timestamps at Bourke Street Mall (North)", dupes))
  }
  invisible(hourly)
}

#' Aggregate hourly counts to daily totals per sensor
aggregate_daily <- function(hourly) {
  hourly |>
    group_by(location_id, sensing_date) |>
    summarise(pedestriancount = sum(pedestriancount), .groups = "drop") |>
    arrange(sensing_date, location_id)
}

#' Full ingest run: snapshot -> processed daily counts
ingest_main <- function() {
  dir.create(dirname(PROCESSED), recursive = TRUE, showWarnings = FALSE)

  daily <- read_hourly() |>
    validate_hourly() |>
    aggregate_daily() |>
    left_join(read_sensor_locations(),
              by = "location_id") |>
    select(location_id, sensing_date, pedestriancount,
           sensor_name, sensor_description)

  write_csv(daily, PROCESSED)
  message(sprintf("wrote %s (%d rows)", PROCESSED, nrow(daily)))
  invisible(daily)
}
