# Verification is separate from running the analysis. Run from the project root.
local({
  if (
    !file.exists("run_pipeline.R") || !file.exists("scripts/check-source.R")
  ) {
    stop("Run from the project root containing run_pipeline.R.")
  }
  air <- Sys.which("air")
  if (!nzchar(air)) {
    stop("Install Air 0.13.0 and put it on PATH; see the workshop setup page.")
  }
  version <- system2(air, "--version", stdout = TRUE)
  if (!identical(version, "air 0.13.0")) {
    stop(
      "This workshop requires Air 0.13.0; found: ",
      paste(version, collapse = " ")
    )
  }
  message("Check formatting (no files will be reformatted)")
  status <- system2(
    air,
    c(
      "format",
      "--no-configuration",
      "--check",
      "R",
      "tests",
      "scripts",
      "run_pipeline.R"
    )
  )
  if (status != 0L) {
    stop(
      "Formatting check failed. Inspect the named files; format, review and restage."
    )
  }
  source("scripts/check-source.R", local = TRUE)
  source("run_pipeline.R", local = TRUE)
  testthat::test_dir("tests/testthat", stop_on_failure = TRUE)
  message(
    "Verification complete: style, source, analysis, report and tests passed."
  )
})
