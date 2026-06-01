#!/usr/bin/env bash
# One-shot setup for the Obsidian + Claude Code vault template.
# Idempotent — safe to re-run. Removes the manual friction of:
#   1. making the auto-commit hook executable
#   2. setting a git identity (so auto-commits work)
#   3. installing the Obsidian Git plugin binary (no community-store hunt)
#
# Usage:   ./install.sh
# Windows: run inside Git Bash or WSL.
set -uo pipefail

# Resolve repo root = directory of this script.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

GIT_PLUGIN_REPO="Vinzent03/obsidian-git"
PLUGIN_DIR=".obsidian/plugins/obsidian-git"
HOOK=".claude/hooks/auto-commit.sh"

say()  { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

# --- 0. sanity ---------------------------------------------------------------
command -v git >/dev/null 2>&1 || die "git not found in PATH."
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "Not a git repo. Clone the template first."

# --- 1. executable hook ------------------------------------------------------
if [ -f "$HOOK" ]; then
  chmod +x "$HOOK"
  say "Made $HOOK executable."
else
  warn "$HOOK missing — auto-commit hook not installed."
fi

# --- 2. git identity ---------------------------------------------------------
if ! git config user.name >/dev/null 2>&1 || ! git config user.email >/dev/null 2>&1; then
  if [ -t 0 ]; then
    say "Git identity not set for this repo. Enter it (used by auto-commits):"
    printf '    name : '; read -r GN
    printf '    email: '; read -r GE
    [ -n "$GN" ] && git config user.name  "$GN"
    [ -n "$GE" ] && git config user.email "$GE"
    say "Set identity: $(git config user.name) <$(git config user.email)>"
  else
    warn "Git identity unset and no TTY. Set it manually:"
    warn "  git config user.name 'You'; git config user.email 'you@example.com'"
  fi
else
  say "Git identity: $(git config user.name) <$(git config user.email)>"
fi

# --- 3. Obsidian Git plugin binary ------------------------------------------
install_plugin() {
  mkdir -p "$PLUGIN_DIR"
  if [ -f "$PLUGIN_DIR/main.js" ] && [ "${FORCE:-0}" != "1" ]; then
    say "Obsidian Git plugin already present (FORCE=1 to re-download)."
    return 0
  fi
  local files="main.js manifest.json styles.css"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    say "Downloading Obsidian Git plugin via gh..."
    gh release download --repo "$GIT_PLUGIN_REPO" --pattern 'main.js' --pattern 'manifest.json' \
       --pattern 'styles.css' --dir "$PLUGIN_DIR" --clobber \
      && { say "Plugin installed into $PLUGIN_DIR."; return 0; }
    warn "gh download failed; trying curl..."
  fi
  local base="https://github.com/$GIT_PLUGIN_REPO/releases/latest/download"
  local dl ok=1
  if command -v curl >/dev/null 2>&1; then dl="curl -fsSL -o"
  elif command -v wget >/dev/null 2>&1; then dl="wget -qO"
  else warn "No gh/curl/wget — install the Git plugin from Obsidian's community store instead."; return 1; fi
  for f in $files; do
    if ! $dl "$PLUGIN_DIR/$f" "$base/$f"; then warn "Failed to download $f"; ok=0; fi
  done
  [ "$ok" = "1" ] && say "Plugin installed into $PLUGIN_DIR." || warn "Plugin install incomplete."
}
install_plugin

# --- 4. done -----------------------------------------------------------------
cat <<'EOF'

==> Setup complete.
    Next:
      1. Open this folder as a vault in Obsidian (Open folder as vault).
      2. The Git plugin loads automatically (already enabled in community-plugins.json).
         If Obsidian shows it disabled: Settings > Community plugins > enable "Git".
      3. Edit notes — Claude Code commits on each turn; Obsidian Git pushes every 10 min.

    Disable auto-commit for a shell:  export OBSIDIAN_AUTOCOMMIT=0
EOF
