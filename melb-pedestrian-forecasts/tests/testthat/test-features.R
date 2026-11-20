test_that("day_type_features flags weekends correctly", {
  dates <- as.Date(c("2026-08-19", "2026-08-22")) # Wednesday, Saturday
  f <- day_type_features(dates)
  expect_equal(as.character(f$dow), c("Wednesday", "Saturday"))
  expect_equal(f$is_weekend, c(FALSE, TRUE))
})

test_that("prepare_features assigns train/holdout split by date", {
  daily <- data.frame(
    sensing_date = as.Date(c("2023-01-01", "2024-01-01")),
    location_id = c(1L, 1L),
    pedestriancount = c(100L, 200L)
  )
  out <- prepare_features(daily, train_period = "2023-06-30")
  expect_equal(out$split, c("train", "holdout"))
})
