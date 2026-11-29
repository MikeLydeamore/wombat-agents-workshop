#!/usr/bin/env bash
# Create a new participant repository without changing the development repo.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:?Usage: bash tools/prepare_workshop.sh NEW_DESTINATION}"
if [ -e "$DEST" ]; then
    echo "Destination already exists; choose a new directory: $DEST" >&2
    exit 1
fi
if [ -n "$(git -C "$ROOT" status --porcelain --untracked-files=all)" ]; then
    echo "Commit the outer workshop changes first; the export uses HEAD." >&2
    exit 1
fi
git clone --branch main "$ROOT/tools/legacy-history.bundle" "$DEST"
git -C "$DEST" branch legacy/feature-holiday-effects origin/feature-holiday-effects
git -C "$DEST" branch legacy/fix-date-parsing origin/fix-date-parsing
git -C "$ROOT" archive HEAD melb-pedestrian-forecasts |
    tar -x -C "$DEST" --strip-components=1
chmod +x "$DEST/.githooks/pre-commit"
git -C "$DEST" add --all
git -C "$DEST" -c user.name="Wombat Analytics" \
    -c user.email="analytics@wombatanalytics.example" \
    commit -m "Prepare passing workshop baseline and quality gates"
git -C "$DEST" -c user.name="Wombat Analytics" \
    -c user.email="analytics@wombatanalytics.example" \
    tag -a workshop-start -m "Reviewed baseline for the reproducibility workshop"
# A local bundle is not a distribution remote; avoid suggesting it is one.
git -C "$DEST" remote remove origin
echo "Prepared $DEST at workshop-start. Restore packages, then run Rscript scripts/verify.R."
echo "No remote is configured and no hook has been enabled."
