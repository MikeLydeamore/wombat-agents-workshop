# Baseline forecasting model.
#
# Deliberately simple: OLS on day-of-week and month dummies, per the
# client engagement brief ("a number we can explain to a board").
# Improvements welcome - see AGENTS.md for how experiments are run.

library(dplyr)

if (!exists("prepare_features", mode = "function")) {
  source("R/features.R")
}

TRAIN_PERIOD <- "2026-05-31"
METRICS_JSON <- "data/processed/metrics.json"

#' Fit the baseline model on training rows
fit_baseline <- function(features) {
  features |>
    filter(split == "train") |>
    mutate(location_id = factor(location_id)) |>
    lm(pedestriancount ~ dow + month + location_id, data = _)
}

#' Mean absolute percentage error
mape <- function(actual, predicted) {
  valid <- actual > 0
  mean(abs((actual[valid] - predicted[valid]) / actual[valid])) * 100
}

#' Holdout evaluation for one sensor (keeps tests fast)
#'
#' Sensor dropouts (near-zero days) are not real trading days; the
#' client brief excludes them from accuracy reporting.
evaluate_sensor <- function(features, model, location_id) {
  holdout <- features |>
    filter(split == "holdout", location_id == !!location_id) |>
    mutate(
      location_id = factor(
        location_id,
        levels = levels(model$model$location_id)
      )
    )

  holdout <- holdout |>
    mutate(predicted = predict(model, newdata = holdout))

  holdout |>
    filter(pedestriancount > 1000) |>
    summarise(mape = mape(pedestriancount, predicted)) |>
    pull(mape)
}

write_metrics <- function(metrics, path = METRICS_JSON) {
  lines <- vapply(
    names(metrics),
    function(k) {
      sprintf('  "%s": %.4f', k, metrics[[k]])
    },
    character(1)
  )
  json <- paste0("{\n", paste(lines, collapse = ",\n"), "\n}\n")
  writeLines(json, path)
}

#' Full training run: features -> fit -> evaluate -> metrics.json
train_main <- function() {
  dir.create(dirname(METRICS_JSON), recursive = TRUE, showWarnings = FALSE)

  daily <- readr::read_csv(
    "data/processed/daily_counts.csv",
    show_col_types = FALSE
  ) |>
    mutate(sensing_date = as.Date(sensing_date))

  features <- prepare_features(daily, TRAIN_PERIOD)
  model <- fit_baseline(features)

  metrics <- c(
    c(1, 2, 35, 31) |>
      rlang::set_names(c(
        "mape_bourke_mall_north",
        "mape_bourke_mall_south",
        "mape_southbank",
        "mape_lygon"
      )) |>
      lapply(function(loc) evaluate_sensor(features, model, loc)),
    list(
      n_train = sum(features$split == "train"),
      n_holdout = sum(features$split == "holdout")
    )
  )

  write_metrics(metrics)
  message(sprintf(
    "wrote %s (MAPE Bourke Mall N: %.1f%%)",
    METRICS_JSON,
    metrics$mape_bourke_mall_north
  ))
  invisible(metrics)
}
