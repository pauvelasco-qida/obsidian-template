#!/usr/bin/env bash
# Auto-commit Obsidian vault after Claude finishes a turn (Stop hook).
# Commits ONLY — Obsidian Git owns pushing. Never blocks Claude (always exit 0).
#
# Opt out for a session/shell with:  export OBSIDIAN_AUTOCOMMIT=0
set -uo pipefail

payload="$(cat || true)"

# Loop guard: if Claude is already in a Stop-hook-forced continuation, no-op.
if command -v jq >/dev/null 2>&1; then
  [ "$(printf '%s' "$payload" | jq -r '.stop_hook_active // false')" = "true" ] && exit 0
fi

# Opt-out switch.
[ "${OBSIDIAN_AUTOCOMMIT:-1}" = "0" ] && exit 0

# Must be inside a git work tree.
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

# Nothing to do? (also catches the all-ignored-changes case)
if git diff --quiet && git diff --cached --quiet \
   && [ -z "$(git ls-files --others --exclude-standard)" ]; then
  exit 0
fi

git add -A
git diff --cached --quiet && exit 0   # everything staged was gitignored

count="$(git diff --cached --name-only | wc -l | tr -d ' ')"
files="$(git diff --cached --name-only | head -3 | sed 's#^#  - #')"
ts="$(date '+%Y-%m-%d %H:%M:%S')"

git commit --no-verify -q -m "chore(vault): auto-commit ${count} file(s) via Claude Code

Automated by the Claude Code Stop hook on ${ts}.
Touched:
${files}" || true

exit 0
