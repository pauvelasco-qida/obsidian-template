# Obsidian + Claude Code Vault Template

An Obsidian notes vault wired for **Claude Code** with **automatic git
versioning**. Edit notes by hand in Obsidian or with Claude — changes are
committed and pushed for you.

## Quick start

```bash
# Create your own repo from this template and clone it (needs the gh CLI):
gh repo create my-vault --template pauvelasco-qida/obsidian-template --private --clone
cd my-vault

# One-shot setup: makes the hook executable, sets your git identity,
# and downloads the Obsidian Git plugin so you skip the community store.
./install.sh
```

Then in Obsidian: **Open folder as vault** → select `my-vault`. The Git plugin
loads automatically. Done.

> No `gh`? Click **"Use this template" → "Create a new repository"** on GitHub,
> `git clone` it, then run `./install.sh`. On Windows run the installer in
> **Git Bash** or **WSL**.

### What `./install.sh` does (idempotent, re-runnable)

1. `chmod +x` the auto-commit hook.
2. Sets `git config user.name` / `user.email` if missing (auto-commits need it).
3. Downloads the **Obsidian Git** plugin binary (latest release) into
   `.obsidian/plugins/obsidian-git/` — no manual community-store install.
   Re-run with `FORCE=1 ./install.sh` to upgrade the plugin.

The plugin binary is **not** committed (it's in `.gitignore`); only its config
(`data.json`) is versioned, so your vault stays small and reproducible.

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
