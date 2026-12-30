# Agent skills

Skills for coding agents, in the open [Agent Skills](https://agentskills.io) format: one folder per skill under `skills/`, each with a `SKILL.md`.

| Skill | What it does |
|---|---|
| [papercuts](skills/papercuts/SKILL.md) | A friction log for coding agents, a triage that triggers itself, and a ledger that records whether each fix worked. |

## Install

With the [`skills` CLI](https://github.com/vercel-labs/skills):

```sh
npx skills add tuliof/skills --list               # see what is here
npx skills add tuliof/skills --skill papercuts    # into the current project
npx skills add tuliof/skills --skill papercuts -g # for every project (user level)
```

Or clone the repository and link a skill folder into your agent's skills directory, for example `ln -s "$PWD/skills/papercuts" ~/.claude/skills/papercuts`.

## Adding a skill

1. Create `skills/<name>/SKILL.md`. The front matter `name` must equal the folder name, and `description` says when an agent should use it.
2. Put the skill's own files next to it: `references/` for longer docs, `scripts/` for scripts, `assets/` for templates.
3. Put tests for the skill in `tests/<name>/*.sh`. They are not installed with the skill.
4. Add a row to the table above.

## Conventions

- **Scripts are POSIX `sh`** and must pass shellcheck. They run inside git hooks and agent sandboxes, where `sh` and `git` are always present and other runtimes may not be. Use Python (standard library only) only for a script that must edit structured files such as JSON, YAML or TOML, where `sh` would have to parse them by hand.
- **No secrets, ever.** gitleaks runs on every commit and push (lefthook) and over the whole history in CI.

## Checks

```sh
mise install && lefthook install   # once per clone: gitleaks, shellcheck, hooks
sh tools/check.sh                  # front matter, shellcheck, each skill's tests
```

CI (`.github/workflows/ci.yml`) runs gitleaks over the whole history, actionlint and `tools/check.sh`.

## Licence

MIT
