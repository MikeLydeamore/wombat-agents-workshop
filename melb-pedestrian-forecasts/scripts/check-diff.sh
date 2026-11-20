#!/bin/sh
set -eu
base=${1:?Supply the pull-request base commit}
git diff --check "$base" HEAD -- .
if ! git diff --quiet "$base" HEAD -- data/raw; then
    echo "Frozen raw-data changes require a separate reviewed data-update process." >&2
    exit 1
fi
git diff --name-only --diff-filter=ACM -z "$base" HEAD -- . |
    Rscript --vanilla scripts/check-sizes.R HEAD
