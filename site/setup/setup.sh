#!/usr/bin/env bash
#
# Wombat Agents Workshop — pre-flight checker/installer.
#
# Deliberately conservative: installs only OpenCode and Ollama (with a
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

# --- make -----------------------------------------------------------
hdr "make"
if command -v make >/dev/null; then
  ok "$(make --version | head -1)"
else
  warn "make not found — Xcode CLT / apt / choco"
fi

# --- container runtime ----------------------------------------------
hdr "container runtime"
if command -v docker >/dev/null && docker info >/dev/null 2>&1; then
  ok "docker daemon reachable ($(docker --version))"
elif command -v podman >/dev/null; then
  ok "podman found ($(podman --version)); use 'podman' wherever we say docker"
else
  warn "no running docker/podman — install OrbStack/Docker Desktop/Colima/Podman"
fi

# --- opencode ---------------------------------------------------------
hdr "opencode"
if command -v opencode >/dev/null; then
  ok "$(opencode --version 2>/dev/null | head -1)"
else
  printf "opencode not found. Install now? [y/N] "
  read -r reply
  if [ "${reply:-n}" = "y" ]; then
    curl -fsSL https://opencode.ai/install | bash \
      && ok "installed — restart your shell if 'opencode' is not found" \
      || fail "installer failed — see https://opencode.ai/docs"
  else
    warn "skipped — curl -fsSL https://opencode.ai/install | bash"
  fi
fi

# --- model access ------------------------------------------------------
hdr "model access"
echo "  (/connect supports ChatGPT Plus/Pro and GitHub Copilot subscriptions;"
echo "   Anthropic currently requires API access)"
[ -n "${ANTHROPIC_API_KEY:-}" ] && ok "ANTHROPIC_API_KEY set" \
  || echo "  - ANTHROPIC_API_KEY not set (needed only for Anthropic API models)"
[ -n "${OPENAI_API_KEY:-}" ] && ok "OPENAI_API_KEY set" \
  || echo "  - OPENAI_API_KEY not set (fine if using a subscription)"
if command -v ollama >/dev/null; then
  ok "ollama found ($(ollama --version 2>/dev/null | head -1))"
else
  printf "(optional) install Ollama for the local-model demo? [y/N] "
  read -r reply
  if [ "${reply:-n}" = "y" ]; then
    case "$(uname -s)" in
      Darwin) brew install --cask ollama 2>/dev/null \
        || warn "install manually from https://ollama.com/download" ;;
      Linux) curl -fsSL https://ollama.com/install.sh | sh ;;
      *) warn "see https://ollama.com/download" ;;
    esac
  fi
fi
if command -v ollama >/dev/null; then
  ollama list 2>/dev/null | grep -q . \
    && warn "tip: 'ollama pull qwen3-coder:30b' if you want the demo model ready" \
    || warn "no models pulled yet — optional: ollama pull qwen3-coder:30b"
fi

# --- repo -------------------------------------------------------------
hdr "workshop repo"
if [ -d .git ] && grep -qi pedestrian README.md 2>/dev/null; then
  ok "inside melb-pedestrian-forecasts"
  ls data/raw/hourly_counts_snapshot.csv >/dev/null 2>&1 \
    && ok "data snapshot present" \
    || warn "clone https://github.com/MikeLydeamore/melb-pedestrian-forecasts.git"
else
  warn "run this script from inside melb-pedestrian-forecasts after cloning"
fi

printf "\nDone. Anything marked ! needs a manual pass — see the Setup page.\n"
