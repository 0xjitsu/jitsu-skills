# jitsu-skills — Agent Context

This is a persona-based AI skill ecosystem. 14 orchestration skills organized by 7 personas, shipping as a Claude Code plugin, npm package, and universal prompt files.

## Repo Structure

- `skills/<name>/SKILL.md` — Skill definition (YAML frontmatter + markdown body)
- `skills/<name>/prompt.txt` — Auto-generated portable version (no frontmatter)
- `skills/<name>/prompt-portable.txt` — Stripped of claude-code-only sections
- `skills/skill-data.json` — Skill tree graph (nodes, edges, personas, prerequisites)
- `plugin.json` — Claude Code plugin manifest
- `package.json` — npm package config (@0xjitsu/skills)
- `bin/cli.js` — CLI (list, install, uninstall, tree)
- `scripts/build-universal.sh` — Generates prompt.txt from all SKILL.md files

## SKILL.md Frontmatter Schema

```yaml
---
name: kebab-case-name
description: >
  What the skill does and when to trigger it. Under 1024 chars. Third person.
license: AGPL-3.0-or-later
metadata:
  author: 0xjitsu
  version: "1.0.0"
  persona: campaign-ops | ship-captain | guardian | machinist | architect | researcher | coordinator
---
```

## Adding a New Skill

1. Create `skills/<skill-name>/SKILL.md` with frontmatter + body
2. Run `bash scripts/build-universal.sh` to generate prompt.txt
3. Add a node entry to `skills/skill-data.json`
4. Test: symlink into `~/.claude/skills/` and invoke with `/skill-name`

## 7 Personas

| Persona | ID | Domain |
|---------|-----|--------|
| Campaign Ops | campaign-ops | Outbound, enrichment, sequencing |
| Ship Captain | ship-captain | Open source publishing, npm, changelogs |
| Guardian | guardian | Security auditing, secret scanning |
| Machinist | machinist | macOS automation, LaunchAgents, Keychain |
| Architect | architect | Full-stack dev, Supabase, visualization |
| Researcher | researcher | R&D proposals, citations |
| Coordinator | coordinator | Meeting prep, cross-tool orchestration |

## Conventions

- Skill names: kebab-case, descriptive (e.g., `campaign-sequencer`, not `cs`)
- License: always AGPL-3.0-or-later
- Author: 0xjitsu (for core skills)
- Never edit prompt.txt manually — it's auto-generated from SKILL.md
- Never edit skill-data.json fields other than nodes/edges by hand
- Stage specific files (`git add <file>`), never `git add .`
- Commit messages: present tense imperative, explain the why

## Coding Discipline (when writing/editing skill code)

When implementing skill logic, scripts under `scripts/`, or anything in `bin/`, layer the **`coding-discipline`** overlay on top of whichever persona is active. It enforces Karpathy's four LLM-coding rules:

1. **Think Before Coding** — state assumptions, ask before guessing
2. **Simplicity First** — minimum viable code; no speculative abstractions
3. **Surgical Changes** — touch only what the request requires; don't refactor adjacent code
4. **Goal-Driven Execution** — define done as a verifiable criterion, then verify

Carve-outs apply for pure exploration, throwaway prototypes, and docs-only changes — see the skill's "When NOT to apply" section.

- Canonical home: [jitsu-os/skills/coding-discipline/SKILL.md](https://github.com/0xjitsu/jitsu-os/tree/main/skills/coding-discipline)
- Worked examples: [`references/EXAMPLES.md`](https://github.com/0xjitsu/jitsu-os/blob/main/skills/coding-discipline/references/EXAMPLES.md)
- Upstream: [forrestchang/andrej-karpathy-skills](https://github.com/forrestchang/andrej-karpathy-skills) · [Karpathy on X](https://x.com/karpathy/status/2015883857489522876)

## Testing Changes

```bash
bash scripts/build-universal.sh  # Should show 0 errors
bun bin/cli.js list              # Should list all skills with status
bun bin/cli.js tree              # Should show prerequisite tree
```

## Code Navigation & Memory (for contributors)

When working in this repo or any downstream project, prefer these tools:

| Task | Tool | Notes |
|------|------|-------|
| Search code | `Grep` (native) | ripgrep-backed, no subprocess |
| File patterns | `Glob` (native) | Instant |
| Structural overview | `smart-explore` skill | Token-efficient |
| Symbol lookup | `Grep` with language anchors | e.g. `export function foo\b`, `class Foo\b` |
| Cross-session memory | `claude-mem` + `mem-search` skill | Semantic vector DB |
| Project-specific rules | This file (`CLAUDE.md`) | Always loaded first |

**Do not** add Serena as a dependency or workflow assumption in new skills. It's intentionally disabled in the default environment.
