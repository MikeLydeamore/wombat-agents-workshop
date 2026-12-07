# melb-pedestrian-forecasts

## Workshop quickstart

Use the instructor-prepared `workshop-start-v5` baseline. Open R in the project
root, beside this file and `run_pipeline.R`. Restore recorded packages once:

```r
renv::restore(prompt = FALSE)
```

Run the existing analysis:

```r
source("run_pipeline.R")
```

This reads the frozen hourly snapshot, writes
`data/processed/daily_counts.csv`, fits and evaluates the daily model into
`data/processed/metrics.json`, and renders `reports/weekly_report.html`.
Open that HTML file in your browser. This runs the existing daily analysis;
worked extensions are described separately in the participant notes.

To verify a proposed change, install Air 0.13.0 and run:

```r
source("scripts/verify.R")
```

This additionally checks formatting, source conventions and the test suite.
Running the analysis successfully is not the same as passing verification.
From a terminal, `Rscript run_pipeline.R` and
`Rscript scripts/verify.R` run those same entry points in fresh R processes.
`Rscript scripts/test.R` rebuilds daily inputs and runs just the test suite.

No Make installation is required. The `Makefile` remains as optional
convenience commands. Inspect `.githooks/` before enabling the hook with
`git config --local core.hooksPath .githooks`. See `AGENTS.md` and `evidence/TEMPLATE.md`.

The original regression remains in the history for optional bisection.
The main workshop starts with a passing day-of-week baseline. Run
`Rscript scripts/seed-review.R` only on a clean practice branch when instructed.

Foot traffic forecasting for Melbourne CBD stakeholders.
Built by Wombat Analytics on the City of Melbourne Pedestrian
Counting System.

Work in progress.
