test_that("report selection uses inclusive calendar boundaries and the selected sensor", {
  daily <- data.frame(
    location_id = c(2L, 2L, 2L, 2L, 2L, 5L),
    sensing_date = as.Date(c(
      "2025-11-10",
      "2026-05-28",
      "2026-05-29",
      "2026-08-20",
      "2026-08-21",
      "2026-06-01"
    )),
    pedestriancount = seq_len(6L)
  )
  result <- select_report_window(daily, 2L, "2026-08-20")
  expect_equal(result$sensing_date, as.Date(c("2026-05-29", "2026-08-20")))
  expect_true(all(result$location_id == 2L))
})

test_that("missing dates do not pull older observations into a report window", {
  daily <- data.frame(
    location_id = 2L,
    sensing_date = as.Date(c("2025-11-10", "2026-08-19", "2026-08-20")),
    pedestriancount = c(10, 20, 30)
  )
  result <- select_report_window(daily, 2L, "2026-08-20")
  expect_equal(result$sensing_date, as.Date(c("2026-08-19", "2026-08-20")))
})

test_that("report selection rejects an invalid window", {
  daily <- data.frame(location_id = 2L, sensing_date = as.Date("2026-08-20"))
  expect_error(select_report_window(daily, 2L, NA_character_))
  expect_error(select_report_window(daily, 2L, "2026-08-20", days = 0L))
})

test_that("the selected introductory sensor has 84 complete recorded days", {
  hourly <- read_hourly("../../data/raw/hourly_counts_snapshot.csv")
  selected <- hourly[
    hourly$location_id == 2L &
      hourly$sensing_date >= as.Date("2026-05-29") &
      hourly$sensing_date <= as.Date("2026-08-20"),
  ]
  counts <- table(selected$sensing_date)
  expect_length(counts, 84L)
  expect_true(all(counts == 24L))
  keys <- paste(selected$sensing_date, selected$hourday)
  expect_equal(length(unique(keys)), 84L * 24L)
})
