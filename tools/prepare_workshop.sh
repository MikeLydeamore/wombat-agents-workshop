#!/usr/bin/env bash
# Export committed workshop source into a new participant repository.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:?Usage: bash tools/prepare_workshop.sh NEW_DESTINATION [TAG] [BASE_REPOSITORY]}"
RELEASE_TAG="${2:-workshop-start-v2}"
BASE_REPOSITORY="${3:-$ROOT/tools/legacy-history.bundle}"
git check-ref-format "refs/tags/$RELEASE_TAG"
if [ -e "$DEST" ]; then
    echo "Destination already exists; choose a new directory: $DEST" >&2
    exit 1
fi
if [ -n "$(git -C "$ROOT" status --porcelain --untracked-files=all)" ]; then
    echo "Commit the outer workshop changes first; the export uses HEAD." >&2
    exit 1
fi
git clone --branch main "$BASE_REPOSITORY" "$DEST"
if git -C "$DEST" show-ref --verify --quiet "refs/tags/$RELEASE_TAG"; then
    echo "Tag '$RELEASE_TAG' already exists; choose a new release tag." >&2
    exit 1
fi
for branch in feature-holiday-effects fix-date-parsing; do
    if git -C "$DEST" show-ref --verify --quiet "refs/remotes/origin/legacy/$branch"; then
        git -C "$DEST" branch "legacy/$branch" "origin/legacy/$branch"
    else
        git -C "$DEST" branch "legacy/$branch" "origin/$branch"
    fi
done
# Replace the tracked snapshot so removed teaching helpers do not survive.
git -C "$DEST" rm -r --quiet -- .
git -C "$ROOT" archive HEAD melb-pedestrian-forecasts |
    tar -x -C "$DEST" --strip-components=1
chmod +x "$DEST/.githooks/pre-commit"
git -C "$DEST" add --all
git -C "$DEST" -c user.name="Wombat Analytics" \
    -c user.email="analytics@wombatanalytics.example" \
    commit -m "Prepare $RELEASE_TAG participant baseline"
git -C "$DEST" -c user.name="Wombat Analytics" \
    -c user.email="analytics@wombatanalytics.example" \
    tag -a "$RELEASE_TAG" -m "Reviewed baseline for the reproducibility workshop"
# Publication is a separate step after restoration, rehearsal and review.
git -C "$DEST" remote remove origin
echo "Prepared $DEST at $RELEASE_TAG. Restore packages, then run Rscript scripts/verify.R."
echo "No remote is configured and no hook has been enabled."
