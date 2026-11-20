#!/bin/sh
set -eu
cd "$(git rev-parse --show-toplevel)"
current=$(git config --get core.hooksPath || true)
if [ -n "$current" ] && [ "$current" != ".githooks" ]; then
    echo "Existing hooksPath '$current'; refusing to replace it." >&2
    exit 1
fi
chmod +x .githooks/pre-commit
git config --local core.hooksPath .githooks
echo "Enabled .githooks for this repository. Inspect hooks before running them."
