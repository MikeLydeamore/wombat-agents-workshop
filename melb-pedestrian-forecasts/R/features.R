# Feature engineering for the pedestrian forecasting model.
#
# Conventions (see AGENTS.md):
# - features take a daily counts data frame and return one with extra
#   columns, never fewer
# - no model fitting in this file

library(dplyr)
library(lubridate)

#' Day-of-week and weekend flags from a Date vector
day_type_features <- function(dates) {
  tibble::tibble(dates = dates) |>
    transmute(
      dow = wday(dates, label = TRUE, abbr = FALSE, week_start = 1),
      is_weekend = dow %in% c("Saturday", "Sunday")
    )
}


#' Victorian public holiday indicator (approximate, fixed-date only)
add_public_holidays <- function(dates) {
  years <- unique(year(dates))
  holidays <- as.Date(c(
    sprintf("%s-01-01", years),   # New Year's Day
    sprintf("%s-12-25", years),   # Christmas Day
    sprintf("%s-12-26", years),   # Boxing Day
    sprintf("%s-04-25", years)    # Anzac Day
  ))
  tibble::tibble(is_public_holiday = dates %in% holidays)
}

#' Month seasonality
month_features <- function(dates) {
  tibble::tibble(dates = dates) |>
    transmute(
      month = month(dates, label = TRUE, abbr = FALSE),
      year = year(dates)
    )
}

#' Build the full modelling frame from processed daily counts.
#'
#' train_period: rows up to and including this date are training data;
#' everything after is the holdout.
prepare_features <- function(daily, train_period = "2026-05-31") {
  stopifnot(all(c("sensing_date", "location_id", "pedestriancount") %in%
                  names(daily)))

  daily |>
    mutate(sensing_date = as.Date(sensing_date)) |>
    bind_cols(day_type_features(daily$sensing_date),
              month_features(daily$sensing_date)) |>
    mutate(split = if_else(sensing_date <= as.Date(train_period),
                           "train", "holdout"))
}
