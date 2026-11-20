# melb-pedestrian-forecasts

## Workshop quickstart

Use the instructor-prepared `workshop-start` baseline. Restore dependencies
with `Rscript -e 'renv::restore(prompt = FALSE)'`, install Air 0.12.0,
then run `make verify`. Inspect `.githooks/` before enabling it with
`make hooks`. See `AGENTS.md` and `evidence/TEMPLATE.md`.

The original regression remains in the history for optional bisection.
The main workshop starts with a passing day-of-week baseline. Run
`Rscript scripts/seed-review.R` only on a clean practice branch when instructed.

Foot traffic forecasting for Melbourne CBD stakeholders.
Built by Wombat Analytics on the City of Melbourne Pedestrian
Counting System.

Work in progress.
