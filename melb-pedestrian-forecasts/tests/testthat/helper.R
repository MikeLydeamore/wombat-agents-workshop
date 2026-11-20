# Sourced by testthat before every test file.
# Paths are relative to tests/testthat/ (testthat sets the wd there).
for (f in list.files("../../R", full.names = TRUE)) {
  source(f, local = FALSE)
}

# Small deterministic fixture: one week of hourly data for two sensors,
# spanning a known DST transition (AEDT ended 2023-04-02).
make_fixture_hourly <- function() {
  dates <- seq(as.Date("2023-03-31"), as.Date("2023-04-06"), by = "day")
  out <- expand.grid(
    hourday = 0:23,
    location_id = c(1L, 9L),
    sensing_date = dates
  )
  out$id <- seq_len(nrow(out))
  out$pedestriancount <- as.integer(10 + (seq_len(nrow(out)) %% 7))
  out[, c("id", "location_id", "sensing_date", "hourday", "pedestriancount")]
}
