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

- **Scripts are POSIX `sh`** (`#!/bin/sh`, no bash features, no GNU-only flags) and must pass `shellcheck -s sh`, with the optional checks turned on in `.shellcheckrc`. CI runs every check on Linux and macOS to prove it. They run inside git hooks and agent sandboxes, where `sh` and `git` are always present and other runtimes may not be. Use Python (standard library only) only for a script that must edit structured files such as JSON, YAML or TOML, where `sh` would have to parse them by hand.
- **No secrets, ever.** gitleaks runs on every commit and push (lefthook) and over the whole history in CI.

## Checks

Commits go straight to `main`; there are no pull requests. So the checks that can stop a mistake run on this machine, before anything leaves it:

| When | What runs | Stops |
|---|---|---|
| `git commit` (pre-commit hook) | gitleaks on the staged changes; shellcheck on the staged `*.sh` files | the commit |
| `git push` (pre-push hook) | gitleaks on the commits being pushed; `tools/check.sh` (front matter, shellcheck on every script, each skill's tests) | the push |
| On GitHub, during the push | secret scanning push protection (known token formats) | the push, even from a clone without hooks |
| After the push to `main` (CI) | gitleaks over the whole history, actionlint, and `tools/check.sh` on Linux and macOS | nothing: it fails loudly, as the backstop |

The hooks exist only in a clone where they were installed:

```sh
mise install && lefthook install   # once per clone
sh tools/check.sh                  # the same checks by hand
```

Never bypass them with `--no-verify`. If a secret does reach GitHub, rotate it at once: removing the commit does not un-publish it. `main` refuses force pushes and deletion for the same reason.

## Licence

MIT
