# Contributing to jitsu-skills

Thank you for your interest in contributing to the jitsu-skills ecosystem. This guide covers everything you need to submit a new skill or improve an existing one.

---

## How to Add a Skill

1. Create a `SKILL.md` file following the skill template format
2. Run `bash scripts/build-universal.sh` to generate the portable `prompt.txt`
3. Add your skill metadata to `skill-data.json`
4. Test the skill in Claude Code and verify the generated `prompt.txt` works in Claude Chat
5. Submit a PR

For the full step-by-step guide with examples, see [`docs/adding-a-skill.md`](docs/adding-a-skill.md).

---

## PR Guidelines

- Target the **`main`** branch
- **One skill per PR** — keeps reviews focused and rollbacks clean
- Include the generated `prompt.txt` alongside your `SKILL.md`
- Run `bash scripts/build-universal.sh` before submitting to ensure the build passes
- Commit messages: **present tense imperative**, explain the why
  - Good: `Add lead-scorer skill for Clay enrichment pipelines`
  - Bad: `Added new skill` / `updating stuff`
- Keep PRs small and well-scoped — if your skill touches shared infrastructure, split it into separate PRs

---

## Skill Quality Checklist

Before submitting, verify your skill meets these standards:

- [ ] **Description is under 1024 characters** — concise enough for registry display and LLM context
- [ ] **Clear trigger phrases** — the skill defines when it should activate (e.g., "when the user asks to publish an npm package")
- [ ] **Safety rules included** — where applicable, the skill specifies guardrails (e.g., "never push --force to main", "never store secrets in plaintext")
- [ ] **Covers when NOT to use the skill** — explicitly states scenarios where the skill should defer to another skill or to the user
- [ ] **Build passes** — `bash scripts/build-universal.sh` completes without errors
- [ ] **Tested in Claude Code** — the skill activates correctly and produces expected behavior
- [ ] **prompt.txt is portable** — the generated prompt works in Claude Chat and Agent SDK without modification

---

## Contributor License Agreement (CLA)

By submitting a pull request to this repository, you agree to the following terms:

You grant **0xjitsu** (the maintainer) a **perpetual, worldwide, non-exclusive, royalty-free, irrevocable license** to use, reproduce, modify, distribute, sublicense, and relicense your contributions under any license terms — including proprietary licenses.

This CLA enables the **dual-license model** that sustains this project:

- **AGPL-3.0-or-later** for the open source community — free to use, modify, and distribute under copyleft terms
- **Commercial license** for enterprises that need to use jitsu-skills in proprietary products without AGPL obligations

You represent that you have the legal right to grant this license and that your contributions are your original work (or you have permission to submit them under these terms).

---

## Code of Conduct

This project follows the [Contributor Covenant v2.1](https://www.contributor-covenant.org/version/2/1/code_of_conduct/). By participating, you agree to uphold a welcoming, inclusive, and harassment-free environment for everyone.
