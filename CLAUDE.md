# CLAUDE.md

This is an **Obsidian knowledge vault**. Files are Obsidian-flavored Markdown
notes; git versions the notes. Help the user capture, link, and organize ideas.

## Use the bundled skills

Vendored under `.agents/skills/` (locked in `skills-lock.json`). Use them:

- **obsidian-markdown** — for ALL note authoring: wikilinks, callouts,
  frontmatter, embeds, highlights. Default skill when writing notes.
- **json-canvas** — when creating/editing `.canvas` files.
- **obsidian-bases** — when creating/editing `.base` (database) files.
- **obsidian-cli** — when a live Obsidian instance is available (open notes,
  run commands).
- **defuddle** — when clipping/cleaning web content into a note.

## Note conventions

- Add YAML frontmatter to new notes: `title`, `date`, `tags`, `aliases`.
- Prefer `[[wikilinks]]` for internal links; Markdown links only for external URLs.
- Use callouts (`> [!note]`) and `==highlights==` per Obsidian syntax.
- **No imposed folder tree** — this vault is intentionally minimal. Place notes
  where the user indicates, or at vault root. Don't invent folder hierarchies
  unprompted.

## Git rules

- A **Stop hook auto-commits AND auto-pushes** at the end of each turn (see
  `.claude/hooks/auto-commit.sh`). You normally don't need to run git yourself —
  don't manually `git commit`/`git push` mid-turn (avoid double commits / push
  races). Let the Stop hook handle the turn-final commit + push, or group changes
  deliberately with `/commit` (which commits only; the hook pushes).
- The push is best-effort and self-healing (pull-rebase + retry); it never blocks.
- Conventional Commits when you do commit:
  - `docs:` — note content changes
  - `chore(vault):` — `.obsidian` / config changes
  - `feat(vault):` — new structures (templates, bases, canvases)

## Secrets

Never write credentials, tokens, or `.env` values into notes — the vault
auto-pushes to a remote. `.gitignore` excludes `.env*` and `*.local`.
