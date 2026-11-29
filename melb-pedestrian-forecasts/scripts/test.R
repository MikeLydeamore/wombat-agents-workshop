# Rebuild the test input before running the suite; run from the project root.
local({
  if (!file.exists("R/ingest.R")) {
    stop("Run from the project root containing run_pipeline.R.")
  }
  source("R/ingest.R", local = TRUE)
  ingest_main()
  testthat::test_dir("tests/testthat", stop_on_failure = TRUE)
})
