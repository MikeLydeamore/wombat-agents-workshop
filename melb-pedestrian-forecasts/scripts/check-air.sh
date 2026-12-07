#!/bin/sh
set -eu
if ! command -v air >/dev/null 2>&1; then
    echo "Install Air 0.13.0 and put air on PATH; see the workshop setup page." >&2
    exit 1
fi
if [ "$(air --version)" != "air 0.13.0" ]; then
    echo "This workshop uses Air 0.13.0; found: $(air --version)" >&2
    exit 1
fi
