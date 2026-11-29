#!/bin/sh
# No auto-fixes: inspect the exact snapshot being proposed for commit.
set -eu
cd "$(git rev-parse --show-toplevel)"
git diff --cached --check
if ! git diff --cached --quiet -- data/raw; then
    echo "Frozen raw-data change: review separately; workshop commits must not edit data/raw." >&2
    exit 1
fi
# --numstat reports binary files as '-', so check blob sizes instead.
git diff --cached --name-only --diff-filter=ACM -z |
    Rscript --vanilla scripts/check-sizes.R
snapshot=$(mktemp -d "${TMPDIR:-/tmp}/wombat-index.XXXXXX")
trap 'rm -rf "$snapshot"' EXIT HUP INT TERM
git checkout-index --all --prefix="$snapshot/"
cd "$snapshot"
sh scripts/check-air.sh
air format --no-configuration --check R tests scripts run_pipeline.R
Rscript --vanilla scripts/check-source.R
