test_that("aggregate_daily sums hourly counts per sensor-day", {
  hourly <- make_fixture_hourly()
  daily <- aggregate_daily(hourly)

  expect_equal(nrow(daily), 7 * 2)
  expect_setequal(unique(daily$location_id), c(1L, 9L))

  one <- daily |>
    dplyr::filter(location_id == 1,
                  sensing_date == as.Date("2023-04-02")) |>
    pull(pedestriancount)

  expected <- make_fixture_hourly() |>
    dplyr::filter(location_id == 1,
                  sensing_date == as.Date("2023-04-02")) |>
    pull(pedestriancount) |>
    sum()

  expect_equal(one, expected)
})

test_that("validate_hourly accepts well-formed data", {
  expect_silent(validate_hourly(make_fixture_hourly()))
})

test_that("validate_hourly rejects negative counts", {
  bad <- make_fixture_hourly()
  bad$pedestriancount[1] <- -5
  expect_error(validate_hourly(bad))
})
