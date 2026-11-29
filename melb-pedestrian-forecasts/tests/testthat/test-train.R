# The baseline model must beat this error on the holdout period.
# Guards against silent regressions in feature engineering.
MAPE_THRESHOLD_BOURKE <- 17

test_that("baseline model meets holdout accuracy on Bourke St Mall", {
  skip_if_not(
    file.exists("../../data/processed/daily_counts.csv"),
    message = "run Rscript scripts/test.R to rebuild inputs and test"
  )

  daily <- readr::read_csv(
    "../../data/processed/daily_counts.csv",
    show_col_types = FALSE
  ) |>
    dplyr::mutate(sensing_date = as.Date(sensing_date))

  features <- prepare_features(daily, TRAIN_PERIOD)
  model <- fit_baseline(features)

  mape_bourke <- evaluate_sensor(features, model, location_id = 1)
  expect_lt(mape_bourke, MAPE_THRESHOLD_BOURKE)
})
