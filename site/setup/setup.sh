#!/usr/bin/env bash
#
# Wombat Agents Workshop — pre-flight checker/installer.
#
# Deliberately conservative: installs only the Codex CLI (with a
# prompt), verifies everything else, and tells you what to fix by hand.
# Read it before running it. That's the point of the workshop.

set -uo pipefail

ok()   { printf "  \033[32m✔\033[0m %s\n" "$1"; }
warn() { printf "  \033[33m!\033[0m %s\n" "$1"; }
fail() { printf "  \033[31m✘\033[0m %s\n" "$1"; }
hdr()  { printf "\n== %s ==\n" "$1"; }

echo "Wombat Agents Workshop — setup"
echo "------------------------------"

# --- git ------------------------------------------------------------
hdr "git"
if command -v git >/dev/null; then
  ok "$(git --version)"
  if [ -z "$(git config --global user.name || true)" ]; then
    warn "git user.name not set: git config --global user.name \"Your Name\""
  else
    ok "user.name = $(git config --global user.name)"
  fi
else
  fail "git not found — install it manually (see setup page)"
fi

# --- R --------------------------------------------------------------
hdr "R (4.6.1 recorded)"
if command -v Rscript >/dev/null; then
  ok "$(Rscript --version | tr -d '\n')"
  Rscript -e 'if (getRversion() < "4.6.1") quit(status = 1)' >/dev/null 2>&1 \
    || warn "R is older than 4.6.1 — update it to match renv.lock"
else
  warn "R not found — install from CRAN or 'brew install --cask r'"
fi

# --- container runtime ----------------------------------------------
hdr "Air formatter"
if command -v air >/dev/null && [ "$(air --version)" = "air 0.13.0" ]; then
  ok "air 0.13.0"
else
  fail "Install Air 0.13.0; see the versioned release linked on the setup page"
fi

hdr "container runtime"
if command -v docker >/dev/null && docker info >/dev/null 2>&1; then
  ok "docker daemon reachable ($(docker --version))"
elif command -v podman >/dev/null; then
  ok "podman found ($(podman --version)); use 'podman' wherever we say docker"
else
  echo "  optional: no running docker/podman; instructor supplies the demo"
fi

# --- codex ----------------------------------------------------------
hdr "codex"
if command -v codex >/dev/null; then
  ok "$(codex --version 2>/dev/null | head -1)"
else
  printf "codex not found. Install now with npm? [y/N] "
  read -r reply
  if [ "${reply:-n}" = "y" ]; then
    if command -v npm >/dev/null; then
      npm install -g @openai/codex \
        && ok "installed — restart your shell if 'codex' is not found" \
        || fail "npm install failed — see the setup page"
    else
      fail "npm not found — use 'brew install --cask codex' or see the setup page"
    fi
  else
    warn "skipped — npm install -g @openai/codex"
  fi
fi

# --- model access ------------------------------------------------------
hdr "model access"
if command -v codex >/dev/null && codex login status >/dev/null 2>&1; then
  ok "codex is signed in ($(codex login status 2>&1 | head -1))"
else
  warn "not signed in — run 'codex login' with your approved account"
fi

# --- repo -------------------------------------------------------------
hdr "workshop repo"
if [ -d .git ] && grep -qi pedestrian README.md 2>/dev/null; then
  ok "inside melb-pedestrian-forecasts"
  ls data/raw/hourly_counts_snapshot.csv >/dev/null 2>&1 \
    && ok "data snapshot present" \
    || warn "clone the instructor-provided prepared repository"
else
  warn "run this script from inside melb-pedestrian-forecasts after cloning"
fi

printf "\nDone. Anything marked ! needs a manual pass — see the Setup page.\n"
