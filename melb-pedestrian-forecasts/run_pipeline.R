# Run from the project root, either with source("run_pipeline.R") in R
# or Rscript run_pipeline.R in a terminal. No Make or agent is required.
local({
  if (!file.exists("R/ingest.R") || !file.exists("renv.lock")) {
    stop("Run from the project root containing run_pipeline.R and renv.lock.")
  }

  # Load the recorded implementation, not helpers left in an R workspace.
  source("R/ingest.R", local = TRUE)
  source("R/features.R", local = TRUE)
  source("R/train.R", local = TRUE)

  message("1/3: Build daily counts from the frozen hourly snapshot")
  ingest_main()
  message("2/3: Fit and evaluate the existing daily model")
  train_main()
  message("3/3: Render the weekly report")
  rmarkdown::render(
    "reports/weekly_report.Rmd",
    params = list(sensor_id = 2, end_date = "2026-08-20"),
    envir = new.env(parent = globalenv()),
    quiet = TRUE
  )
  message("Analysis complete. Open reports/weekly_report.html.")
  message("This runs the analysis; use scripts/verify.R to check a change.")
})
