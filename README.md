# Obsidian + Claude Code Vault Template

An Obsidian notes vault wired for **Claude Code** with **automatic git
versioning**. Edit notes by hand in Obsidian or with Claude — changes are
committed and pushed for you.

## Use this template

1. Click **"Use this template" → "Create a new repository"** on GitHub.
2. (Maintainers of this template repo: enable the button under
   **Settings → General → check "Template repository"**.)
3. `git clone` your new repo, then in Obsidian: **Open folder as vault** →
   select the cloned folder.

## First-time setup

1. **Set your git identity** (this template ships with none):
   ```bash
   git config user.name  "Your Name"
   git config user.email "you@example.com"
   ```
2. **Add a remote and make the first push** (the template has no commits / no remote):
   ```bash
   git add -A && git commit -m "chore: initial vault"
   git remote add origin git@github.com:you/your-vault.git
   git push -u origin main
   ```
3. **Install the Obsidian Git plugin**: Obsidian → Settings → Community plugins →
   turn off Restricted mode → **Browse** → install **"Git"** (by Vinzent03) →
   **Enable**. The shipped `.obsidian/plugins/obsidian-git/data.json` config then
   takes effect (commit-and-sync + push every 10 min).

## How the automatic git flow works (3 layers)

| Layer | What it does | When |
|-------|--------------|------|
| **Obsidian Git plugin** | commit-and-sync **+ push** every 10 min | edits made directly in Obsidian |
| **Claude Code Stop hook** | **commits** changes (no push) | after Claude finishes a turn |
| **Conventional commits + `/commit`** | clean, typed commit messages | manual / triggered |

**Coordination model: Claude commits, Obsidian Git pushes.** Never both push, so
there are no push races. In normal Claude editing the tree is already clean when
the plugin's timer fires, so it just pushes Claude's commit.

- Disable the Claude auto-commit for a shell: `export OBSIDIAN_AUTOCOMMIT=0`.
- Disable it permanently: remove the `Stop` hook from `.claude/settings.json`.
- The `/commit` slash command (`.claude/commands/commit.md`) works without any
  plugin; if you have the official commit plugin its `/commit` works too.

## Skills

This vault vendors [kepano's Obsidian skills](https://github.com/kepano/obsidian-skills)
under `.agents/skills/` (locked in `skills-lock.json`): `obsidian-markdown`,
`json-canvas`, `obsidian-bases`, `obsidian-cli`, `defuddle`. Claude uses them
automatically (see `CLAUDE.md`).

## Security

Cloning a repo that contains `.claude/settings.json` means its hooks run once you
**trust** the directory in Claude Code — there is no separate per-hook prompt.
This template's only hook is `.claude/hooks/auto-commit.sh`, which **commits
local changes and never pushes, never sends data anywhere, and always exits 0**.
Review it before trusting the repo.

Never store secrets in notes — the vault auto-pushes to a remote. `.gitignore`
already excludes `.env*` and `*.local`.

## Multi-device note

Running the same vault on two devices at once can cause push conflicts. The
plugin is configured with pull-on-boot + `pullBeforePush` + `merge` to minimize
this; resolve any conflicts via the Obsidian Git "conflict" view.
