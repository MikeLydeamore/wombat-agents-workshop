# Select a stated calendar window without substituting older observations.
select_report_window <- function(daily, sensor_id, end_date, days = 84L) {
  end_date <- as.Date(end_date)
  stopifnot(length(end_date) == 1L, !is.na(end_date))
  stopifnot(length(days) == 1L, is.finite(days), days >= 1, days == floor(days))
  start_date <- end_date - (days - 1L)

  daily |>
    dplyr::filter(
      .data$location_id == .env$sensor_id,
      .data$sensing_date >= .env$start_date,
      .data$sensing_date <= .env$end_date
    ) |>
    dplyr::arrange(.data$sensing_date)
}
