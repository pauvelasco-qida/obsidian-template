#!/usr/bin/env bash
# Auto-commit + auto-push the Obsidian vault after Claude finishes a turn (Stop hook).
# Commits changes, then safely pushes (pull-rebase + one retry). Never blocks
# Claude (always exit 0). Pushing makes work land on the remote even when
# Obsidian is closed.
#
# Opt out per shell:
#   export OBSIDIAN_AUTOCOMMIT=0   # disable commit (and therefore push)
#   export OBSIDIAN_AUTOPUSH=0     # commit locally but do NOT push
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

# --- auto-push (safe, best-effort, never blocks) -----------------------------
[ "${OBSIDIAN_AUTOPUSH:-1}" = "0" ] && exit 0
git remote get-url origin >/dev/null 2>&1 || exit 0        # no remote configured
git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1 || exit 0  # no upstream

if ! git push -q 2>/dev/null; then
  # Remote moved (another device / Obsidian Git). Rebase our local commit on
  # top and retry once. If rebase conflicts, abort and leave the commit local —
  # Obsidian Git or the next turn will reconcile. Never fail the hook.
  if git pull --rebase -q 2>/dev/null; then
    git push -q 2>/dev/null || true
  else
    git rebase --abort >/dev/null 2>&1 || true
  fi
fi

exit 0
