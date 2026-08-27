#!/usr/bin/env bash
# =============================================================================
# ytdl-fix — diagnoses and repairs a broken youtube-dl / yt-dlp setup
#
# What it does, in order:
#   1. Confirms python3 + pip/pipx are present
#   2. Force-reinstalls yt-dlp to the absolute latest release (not just "upgrade",
#      which sometimes no-ops if pip thinks the version is already current)
#   3. Installs/updates Deno, which recent yt-dlp releases need to solve
#      YouTube's JS challenge (this is the #1 cause of silent 403s right now)
#   4. Confirms ffmpeg is installed (needed to merge video+audio streams)
#   5. Runs a real extraction test against a known-good public video and
#      reports exactly which stage fails, if any
#
# Usage:
#   chmod +x ytdl-fix.sh
#   ./ytdl-fix.sh
# =============================================================================

set -uo pipefail   # NOTE: no -e here on purpose — this script needs to keep
                    # going after individual checks fail so it can report a
                    # full diagnosis instead of dying on the first problem.

GRN='\033[0;32m'; YLW='\033[0;33m'; RED='\033[0;31m'; BLU='\033[0;34m'; BLD='\033[1m'; RST='\033[0m'
ok()   { echo -e "${GRN}[+]${RST} $*"; }
info() { echo -e "${BLU}[*]${RST} $*"; }
warn() { echo -e "${YLW}[!]${RST} $*"; }
err()  { echo -e "${RED}[x]${RST} $*"; }

PROBLEMS=()

echo -e "${BLD}== ytdl-fix: full repair ==${RST}\n"

# ── 1. Python / pip / pipx ───────────────────────────────────────────────
info "Checking Python toolchain..."
if ! command -v python3 &>/dev/null; then
  err "python3 not found. On Omarchy (Arch-based): sudo pacman -S python python-pip"
  PROBLEMS+=("python3 missing")
else
  ok "python3 found: $(python3 --version)"
fi

PIP_CMD=""
if command -v pipx &>/dev/null; then
  PIP_CMD="pipx"
  ok "pipx found"
elif command -v pip3 &>/dev/null; then
  PIP_CMD="pip3"
  ok "pip3 found"
elif command -v pip &>/dev/null; then
  PIP_CMD="pip"
  ok "pip found"
else
  err "No pip/pipx found. Install with: sudo pacman -S python-pipx"
  PROBLEMS+=("pip/pipx missing")
fi

# ── 2. Force-reinstall yt-dlp to latest ──────────────────────────────────
if [[ -n "$PIP_CMD" ]]; then
  info "Force-reinstalling yt-dlp to the latest version (this is the main fix)..."
  case "$PIP_CMD" in
    pipx)
      pipx install --force yt-dlp &>/tmp/ytdlp_install.log \
        || pipx upgrade yt-dlp &>>/tmp/ytdlp_install.log
      ;;
    pip3)
      pip3 install -q --upgrade --force-reinstall --break-system-packages yt-dlp \
        &>/tmp/ytdlp_install.log \
        || pip3 install -q --upgrade --force-reinstall yt-dlp &>>/tmp/ytdlp_install.log
      ;;
    pip)
      pip install -q --upgrade --force-reinstall --break-system-packages yt-dlp \
        &>/tmp/ytdlp_install.log \
        || pip install -q --upgrade --force-reinstall yt-dlp &>>/tmp/ytdlp_install.log
      ;;
  esac

  if command -v yt-dlp &>/dev/null; then
    INSTALLED_VER=$(yt-dlp --version 2>/dev/null)
    ok "yt-dlp installed: $INSTALLED_VER"

    # Compare against the latest tag on GitHub so we can warn if pip served a stale cache
    LATEST_VER=$(curl -fsSL --max-time 5 \
      https://api.github.com/repos/yt-dlp/yt-dlp/releases/latest 2>/dev/null \
      | grep -m1 '"tag_name"' | sed -E 's/.*"([0-9.]+)".*/\1/')
    if [[ -n "$LATEST_VER" && "$INSTALLED_VER" != "$LATEST_VER" ]]; then
      warn "Installed ($INSTALLED_VER) differs from latest GitHub release ($LATEST_VER)."
      warn "If problems persist, try the standalone binary instead of pip — see end of script."
    fi
  else
    err "yt-dlp still not on PATH after install. Check /tmp/ytdlp_install.log"
    err "If you used pip3/pip, make sure ~/.local/bin is in your PATH:"
    err '  echo '"'"'export PATH="$HOME/.local/bin:$PATH"'"'"' >> ~/.bashrc && source ~/.bashrc'
    PROBLEMS+=("yt-dlp not on PATH")
  fi
fi

# ── 3. Deno (needed for YouTube's JS challenge in recent yt-dlp) ────────
info "Checking Deno..."
if command -v deno &>/dev/null; then
  ok "Deno found: $(deno --version | head -1)"
else
  warn "Deno not found — installing (needed by recent yt-dlp to solve YouTube's JS challenge)..."
  curl -fsSL https://deno.land/install.sh | sh -s -- &>/tmp/deno_install.log
  # deno installer puts the binary in ~/.deno/bin
  export PATH="$HOME/.deno/bin:$PATH"
  if command -v deno &>/dev/null; then
    ok "Deno installed: $(deno --version | head -1)"
    SHELL_RC="$HOME/.bashrc"
    [[ -n "${ZSH_VERSION:-}" ]] && SHELL_RC="$HOME/.zshrc"
    if ! grep -q '.deno/bin' "$SHELL_RC" 2>/dev/null; then
      echo 'export PATH="$HOME/.deno/bin:$PATH"' >> "$SHELL_RC"
      info "Added Deno to PATH in $SHELL_RC (open a new terminal, or run: source $SHELL_RC)"
    fi
  else
    err "Deno install failed. Check /tmp/deno_install.log"
    PROBLEMS+=("Deno install failed")
  fi
fi

# ── 4. ffmpeg ─────────────────────────────────────────────────────────────
info "Checking ffmpeg..."
if command -v ffmpeg &>/dev/null; then
  ok "ffmpeg found: $(ffmpeg -version | head -1 | awk '{print $1, $3}')"
else
  err "ffmpeg not found. On Omarchy: sudo pacman -S ffmpeg"
  PROBLEMS+=("ffmpeg missing")
fi

# ── 5. Real extraction test ──────────────────────────────────────────────
if command -v yt-dlp &>/dev/null; then
  info "Running a real extraction test against a known-good video..."
  TEST_URL="https://www.youtube.com/watch?v=jNQXAC9IVRw"  # "Me at the zoo" — first YT video ever
  TEST_LOG=$(mktemp)
  if yt-dlp --extractor-args "youtube:player_client=default,-tv" \
       -f "best[height<=480]" --simulate --no-warnings "$TEST_URL" \
       &> "$TEST_LOG"; then
    ok "Extraction test passed — yt-dlp can talk to YouTube fine now."
  else
    err "Extraction test still failing. Last relevant lines:"
    tail -n 8 "$TEST_LOG" | sed 's/^/    /'
    if grep -qi "sign in to confirm\|not a bot" "$TEST_LOG"; then
      warn "YouTube is asking for bot-confirmation. This needs your login cookies:"
      warn "  yt-dlp --cookies-from-browser chromium '<url>'   (or firefox/brave/etc.)"
      PROBLEMS+=("YouTube requires cookies/login on this network")
    else
      PROBLEMS+=("Extraction still failing after full update — see log above")
    fi
  fi
  rm -f "$TEST_LOG"
fi

# ── Summary ───────────────────────────────────────────────────────────────
echo ""
echo -e "${BLD}== Summary ==${RST}"
if [[ ${#PROBLEMS[@]} -eq 0 ]]; then
  ok "Everything checks out. Try your download again:"
  ok "  youtube-dl 'https://www.youtube.com/watch?v=...'"
else
  err "Unresolved issues:"
  for p in "${PROBLEMS[@]}"; do echo -e "  ${RED}-${RST} $p"; done
  echo ""
  warn "Fallback: if pip's yt-dlp keeps lagging behind, use the standalone binary instead:"
  warn "  sudo curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp"
  warn "  sudo chmod a+rx /usr/local/bin/yt-dlp"
fi
