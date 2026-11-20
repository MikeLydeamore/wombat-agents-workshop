#!/usr/bin/env bash
#
# Rebuilds the workshop repository's git history from scratch.
# The working tree files are the FINAL state; this script stages them
# into a realistic sequence of commits, plants a silent accuracy
# regression, leaves junk tip commits, and creates two conflicting
# feature branches.
#
# Usage: tools/build_history.sh   (run once; destroys existing history)

set -euo pipefail
# Target repo: first argument, or <script-dir>/../melb-pedestrian-forecasts
REPO_DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)/melb-pedestrian-forecasts}"
cd "$REPO_DIR"

TMP="$(mktemp -d)"
# NOTE: TMP is deliberately NOT deleted on failure — it holds the only
# copy of the final-state files until each is copied back.

# ------------------------------------------------------------------
# Stash the final-state files away; we'll copy each back at the right
# point in the history.
# ------------------------------------------------------------------
for item in R tests reports notebooks data README.md AGENTS.md \
            DESCRIPTION Makefile renv renv.lock .gitignore .Rprofile; do
  [ -e "$item" ] && mv "$item" "$TMP/"
done

# Normalise files that later commits mutate back to their pre-mutation
# states, so re-runs after a partial build are always safe.
sed -i '' 's/lm(pedestriancount ~ is_weekend + month/lm(pedestriancount ~ dow + month/' \
    "$TMP/R/train.R"
sed -i '' 's/sensor dropouts appear as near-zero days/known sensor outages appear as near-zero days/' \
    "$TMP/reports/weekly_report.Rmd"

rm -rf .git
git init -q -b main
git config user.name "Wombat Analytics"
git config user.email "analytics@wombatanalytics.example"

commit() { # commit "<iso-date>" "<message>"
  GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -qm "$2"
}

# ------------------------------------------------------------------
# 1. Project scaffold
# ------------------------------------------------------------------
cat > README.md <<'EOF'
# melb-pedestrian-forecasts

Foot traffic forecasting for Melbourne CBD stakeholders.
Built by Wombat Analytics on the City of Melbourne Pedestrian
Counting System.

Work in progress.
EOF
cp "$TMP/.gitignore" .
cp "$TMP/DESCRIPTION" .
git add README.md .gitignore DESCRIPTION
commit "2026-03-02T09:14:00+1100" "Initial project setup"

# ------------------------------------------------------------------
# 2-3. Data
# ------------------------------------------------------------------
mkdir -p data/raw
cp "$TMP/data/raw/sensor_locations.csv" data/raw/
git add data/raw/sensor_locations.csv
commit "2026-03-02T15:47:00+1100" "Add sensor location lookup"

cp "$TMP/data/raw/hourly_counts_snapshot.csv" data/raw/
git add data/raw/hourly_counts_snapshot.csv
commit "2026-03-03T10:22:00+1100" "Import hourly counts snapshot from CoM open data"

# ------------------------------------------------------------------
# 4-6. Pipeline
# ------------------------------------------------------------------
mkdir -p R
cp "$TMP/R/ingest.R" R/
git add R/ingest.R
commit "2026-03-05T11:03:00+1100" "Add ingest pipeline"

cp "$TMP/R/features.R" R/
git add R/features.R
commit "2026-03-09T14:31:00+1100" "Add day-type feature engineering"

cp "$TMP/R/train.R" R/
cp "$TMP/Makefile" .
git add R/train.R Makefile
commit "2026-03-12T16:08:00+1100" "Fit first baseline model"

# ------------------------------------------------------------------
# 7-9. Tests, report, notebook
# ------------------------------------------------------------------
mkdir -p tests/testthat
cp "$TMP/tests/testthat.R" tests/
cp "$TMP/tests/testthat/helper.R" tests/testthat/
cp "$TMP/tests/testthat/test-ingest.R" tests/testthat/
cp "$TMP/tests/testthat/test-features.R" tests/testthat/
cp "$TMP/tests/testthat/test-train.R" tests/testthat/
git add tests/
commit "2026-03-16T09:41:00+1100" "Add testthat suite with accuracy guard"

mkdir -p reports
cp "$TMP/reports/weekly_report.Rmd" reports/
git add reports/weekly_report.Rmd
commit "2026-03-19T13:26:00+1100" "Render weekly stakeholder report"

mkdir -p notebooks
cp "$TMP/notebooks/01_eda.Rmd" notebooks/
git add notebooks/01_eda.Rmd
commit "2026-03-23T10:55:00+1100" "Add exploratory notebook"

# ------------------------------------------------------------------
# 10-11. Docs + lockfile
# ------------------------------------------------------------------
cp "$TMP/AGENTS.md" .
git add AGENTS.md
commit "2026-04-01T09:18:00+1100" "Document conventions for agents and analysts"

cp "$TMP/renv.lock" .
mkdir -p renv
cp "$TMP/renv/activate.R" renv/
cp "$TMP/renv/settings.json" renv/
cp "$TMP/.Rprofile" .
cp "$TMP/renv/.gitignore" renv/
git add renv.lock renv/activate.R renv/settings.json renv/.gitignore .Rprofile
commit "2026-04-07T15:52:00+1100" "Pin dependencies with renv"
git tag renv-pinned

# ------------------------------------------------------------------
# 12. THE PLANTED REGRESSION
#     Replacing seven day-of-week dummies with a single weekend flag
#     sounds like parsimony; it silently degrades holdout accuracy
#     past the test threshold.
# ------------------------------------------------------------------
grep -q "lm(pedestriancount ~ dow + month" "$TMP/R/train.R" \
  || { echo "FATAL: stashed train.R is not the pre-regression version"; exit 1; }
sed 's/lm(pedestriancount ~ dow + month + location_id/lm(pedestriancount ~ is_weekend + month + location_id/' \
    "$TMP/R/train.R" > R/train.R
git add R/train.R
commit "2026-04-14T11:37:00+1000" "Simplify weekday effects to a weekend flag"

# ------------------------------------------------------------------
# 13. Report tweak
# ------------------------------------------------------------------
python3 - <<'PY'
import pathlib
p = pathlib.Path("reports/weekly_report.Rmd")
t = p.read_text()
if "known sensor outages appear" not in t:
    raise SystemExit("FATAL: stashed report is not the pre-edit version")
p.write_text(t.replace("known sensor outages appear",
                       "sensor dropouts appear"))
PY
git add reports/weekly_report.Rmd
commit "2026-04-21T17:04:00+1000" "Clarify outage language in report notes"

# ------------------------------------------------------------------
# 14-16. Junk tip commits (autosquash/rebase exercise material)
# These edit the stub README that exists at this point in history.
# ------------------------------------------------------------------
sed -i '' 's/Foot traffic forecasting/Foot trafic forecasting/' README.md
git add README.md
commit "2026-04-22T08:59:00+1000" "fix"

sed -i '' 's/Foot trafic forecasting/Foot traffic forecasting/' README.md
git add README.md
commit "2026-04-22T09:07:00+1000" "actually fix"

sed -i '' 's/Work in progress\./Work in progess./' README.md
git add README.md
commit "2026-04-24T12:30:00+1000" "typo"

# Restore final-state files that were never varied
cp "$TMP/README.md" README.md
git add README.md
GIT_AUTHOR_DATE="2026-05-05T10:00:00+1000" \
GIT_COMMITTER_DATE="2026-05-05T10:00:00+1000" \
git commit -qm "Expand README with quickstart and licence notes"

# ------------------------------------------------------------------
# Branch A: feature-holiday-effects
# ------------------------------------------------------------------
git checkout -qb feature-holiday-effects
python3 - <<'PY'
import pathlib
p = pathlib.Path("R/features.R")
t = p.read_text()
helper = '''
#' Victorian public holiday indicator (approximate, fixed-date only)
add_public_holidays <- function(dates) {
  years <- unique(year(dates))
  holidays <- as.Date(c(
    sprintf("%s-01-01", years),   # New Year's Day
    sprintf("%s-12-25", years),   # Christmas Day
    sprintf("%s-12-26", years),   # Boxing Day
    sprintf("%s-04-25", years)    # Anzac Day
  ))
  tibble::tibble(is_public_holiday = dates %in% holidays)
}
'''
anchor = "#' Month seasonality"
assert anchor in t
t = t.replace(anchor, helper + "\n" + anchor)
p.write_text(t)
PY
git add R/features.R
commit "2026-05-11T14:02:00+1000" "Flag Victorian public holidays"

# ------------------------------------------------------------------
# Branch B: fix-date-parsing  (edits the SAME region -> guaranteed
# merge conflict against feature-holiday-effects)
# ------------------------------------------------------------------
git checkout -q main
git checkout -qb fix-date-parsing
python3 - <<'PY'
import pathlib
p = pathlib.Path("R/features.R")
t = p.read_text()
helper = '''
#' Strict sensor date parser; rejects nonsense instead of NA-ing it
parse_sensor_date <- function(x) {
  parsed <- as.Date(x, format = "%Y-%m-%d", optional = FALSE)
  stopifnot(!anyNA(parsed))
  parsed
}
'''
anchor = "#' Month seasonality"
assert anchor in t
t = t.replace(anchor, helper + "\n" + anchor)
t = t.replace("mutate(sensing_date = as.Date(sensing_date))",
              "mutate(sensing_date = parse_sensor_date(sensing_date))")
p.write_text(t)
PY
git add R/features.R
commit "2026-05-13T09:44:00+1000" "Harden sensor date parsing"

git checkout -q main

# ------------------------------------------------------------------
# Sanity report
# ------------------------------------------------------------------
echo "---- history ----"
git log --oneline --date=short --pretty="%h %ad %s" | head -20
echo "---- branches ----"
git branch
echo
echo "NOTE: main intentionally carries the planted regression;"
echo "make test at main is expected to FAIL the accuracy guard."
