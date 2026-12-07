# AGENTS.md

Instructions for AI coding agents (and humans) working in this repo.

## Project

Foot-traffic forecasting for Melbourne CBD sensors, built on the City of
Melbourne Pedestrian Counting System. The client is a retail/hospitality
stakeholder group; all numbers we publish must be reproducible from this
repository.

## R-first commands

Run from the project root:

- `Rscript run_pipeline.R` — rebuild daily counts, fit/evaluate the existing
  daily model and render the weekly report; also usable as
  `source("run_pipeline.R")` from R.
- `Rscript scripts/verify.R` — check pinned Air formatting and source
  conventions, run the analysis and run the full test suite.
- `Rscript scripts/test.R` — rebuild daily inputs and run the test suite.
- `air format --no-configuration R tests scripts run_pipeline.R` — format
  R source; inspect and restage any resulting edits.
- `git config --local core.hooksPath .githooks` — enable the inspected local hook.

The analysis entry point is not a substitute for verification. Add any new
required analysis output (such as the capstone notebook render) to
`run_pipeline.R`, so both analysis runs and verification regenerate it.

## Optional Make aliases

- `make data` — regenerate `data/processed/daily_counts.csv` from the
  committed snapshot
- `make model` — fit baseline and write `data/processed/metrics.json`
- `make test` — run the full test suite (`testthat`)
- `make report` — render `reports/weekly_report.Rmd`
- `make format` / `make style` — apply / check Air 0.13.0 formatting
- `make lint` — parse R source and check native-pipe use (not general static analysis)
- `make hooks` — enable the inspected repository-local pre-commit hook
- `make verify` — calls `Rscript scripts/verify.R`

## Conventions

- Tidyverse style throughout (`dplyr`, `readr`, `lubridate`, `ggplot2`);
  follow the [tidyverse style guide](https://style.tidyverse.org/) and the
  native pipe `|>`.
- Functions live in `R/`, one concern per file. Feature engineering never
  fits models; models never touch raw hourly data.
- Every bug fix ships with a failing test written first.
- Before implementation, restate the task as observable acceptance criteria.
- Inspect the diff and stage only task-relevant changes; inspect the staged
  diff before committing. Do not bypass hooks or weaken checks to pass.
- Verification reports must distinguish computational reproducibility from
  statistical validity and identify any checks that were not performed.
- Commit messages: imperative mood, under 72 characters.
- Never edit files under `data/raw/` — they are a frozen snapshot.
  Regenerate processed data instead.
- Do not add new dependencies without updating `renv.lock` via
  `renv::snapshot()`.

## Environment

R (version pinned by `renv.lock`). After cloning run:

```r
renv::restore()
```

## Known data quirks

- Sensor outages appear as zero-count days.
- AEST/AEDT transitions (April/October) duplicate or drop an hour.
- Sensors came online at different dates; treat early rows per-sensor
  accordingly.

## Things agents should not do

- Do not "clean up" `data/raw/`.
- Do not change the train/holdout split without flagging that every
  published number becomes non-comparable.
- Do not bump package versions opportunistically; lockfile changes are
  deliberate acts.
