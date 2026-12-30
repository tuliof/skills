# Set up the papercut method in this repository

You are setting up a small continuous-improvement loop for the coding agents that work in this repository. Here is the idea. Agents run into friction: wrong docs, a confusing tool, an unclear instruction. They work around it and move on, so the same friction comes back in every task. With this setup, every agent writes one line to a log when something gets in its way. At regular intervals an agent triages the log and fixes the causes. A ledger then records whether each fix actually worked.

Do the whole setup in one pass and stop when the checklist at the end is done. Create or change only the files named below. Do not refactor anything else, and do not move existing instructions between files.

**Already set up?** If `PAPERCUTS.md` or `docs/papercuts.md` already exists, do not overwrite anything. Compare what is there with this prompt, list the differences in your report, and stop.

## Step 1: look before you write

Find out these facts and write them down in your final report. Do not ask the user about anything you can find out this way. Ask only if step 1 leaves a real contradiction, for example two different default branches.

1. **Default branch:** run `git symbolic-ref --short refs/remotes/origin/HEAD`. It prints something like `origin/main`. Drop the `origin/` part: you need the bare name, `main`. If the command fails, use whichever of `main` or `master` exists (`git rev-parse --verify --quiet main`). If the repository has no remote, use the current branch (`git symbolic-ref --short HEAD`).
2. **Agent instruction files:** the files your agents read on start, such as `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md` or a `.cursor/rules/` folder. Pick the **main file**: `AGENTS.md` if it exists, otherwise the only one that exists, otherwise create `AGENTS.md`. When several exist and none is `AGENTS.md`, pick `CLAUDE.md`. All the others are **pointer files**.
3. **Git hook manager:** look for `lefthook.yml` (or `lefthook.yaml`), a `.husky/` folder, `.pre-commit-config.yaml`, or a `simple-git-hooks` key in `package.json`. If none of these exists, you will write a plain hook file in the folder that `git rev-parse --git-path hooks` prints. That command respects `core.hooksPath` and works in worktrees, where `.git` is a file. A file in `.git/hooks` is not version-controlled, so say so in the report.
4. **Task IDs:** check whether the project names its work with IDs, such as issue numbers (`#123`), tracker keys (`ABC-42`) or Backlog.md tasks (`TASK-7`). That format replaces `<ID>` in the files below. If the project has no IDs, the log line uses `-` in that field.
5. **Claude Code:** check whether the project is used with Claude Code (a `.claude/` folder, a `CLAUDE.md`, or a `.mcp.json` file). This decides whether you do step 3d. If `.claude/settings.json` is git-ignored, say so in the report.
6. **Scripts folder:** if the project keeps its scripts in `scripts/` or `bin/`, use that folder instead of `tools/` everywhere below: in the docs, the hooks and the instruction file.

## Step 2: create the files

**With the papercuts skill installed** (`~/.claude/skills/papercuts`), run its installer instead of writing the files in 2a–2e, 3a and the main-file part of 3c by hand. It fills in the placeholders the same way, never overwrites an existing log, method doc or ledger, and writes the instruction-file section between `<!-- papercuts:begin -->` and `<!-- papercuts:end -->` markers so a later run updates it in place:

```sh
sh ~/.claude/skills/papercuts/scripts/install.sh --branch <default branch> --id '<ID pattern>' --example-id '<example ID>' \
  [--owner '<name>'] [--count merges] [--dir scripts] [--file <main file>]
```

Then go on with 3b, the pointer files in 3c, and 3d. Without the skill, write the files as below.

Write the files below exactly as given, with only these replacements:
- `<ID>`: the task-ID format from step 1, written as a pattern such as `#<issue>` or `ABC-<n>`. With no IDs, write `-`.
- `<owner>`: "the project owner", unless the main instruction file already names the person who owns the project. In that case, use that name.
- The example line in `docs/papercuts.md`: change its ID to match the format, for example `#42`, `ABC-42` or `-`.

### 2a. `PAPERCUTS.md` (repository root)

```markdown
# Papercuts

Append-only: one line per papercut, newest at the bottom, never edit or delete lines. Format and rules: `docs/papercuts.md`.

```

The file ends after the blank line.

### 2b. `.gitattributes`

Add this line, or create the file with it:

```
PAPERCUTS.md merge=union
```

Because the log is append-only, appends from parallel branches then merge without conflicts. If a hosting service merges without honouring the line and reports a conflict, keep both sides' lines.

### 2c. `docs/papercuts.md`: the method

`````markdown
# Papercuts: continuous improvement

Agents sidestep friction and move on, so the same friction repeats in every task. `PAPERCUTS.md` (repository root) collects it so it can be fixed.

## Writing a papercut (every agent)
Append one line to the end of `PAPERCUTS.md` whenever something made the work harder than it should have been: missing, wrong or hard-to-find docs; a confusing or broken tool; an environment problem; an unclear or contradictory spec or instruction; code that was hard to understand or change; a step of the process that got in the way.

```
<UTC time> | <ID> | <agent> | <category> | <what happened and what it cost>
2026-01-05T15:20Z | #42 | claude | tooling | the test runner ignored .env.test inside the worktree; three tries to find out
```

- **UTC time:** the output of `date -u +%Y-%m-%dT%H:%MZ`. Every line starts with it.
- **ID:** the task you were working on (`<ID>`).
- **agent:** your own name or tool, for example `claude`, `codex`, `cursor` or `reviewer`.
- **category:** one of `docs`, `tooling`, `environment`, `spec`, `code`, `process`.
- **What happened and what it cost:** the concrete fact and its cost (time, retries, a wrong turn). No general venting. Do not use `|` in this field.
- Append with `printf '%s\n' '<the line>' >> PAPERCUTS.md`, so that the file always ends with a newline.
- The file is append-only. Never edit or delete a line, not even a handled one. Triage marks lines as handled by quoting them in a record.
- Write the line again if the same papercut happens again: repetition is the signal.
- Never include secrets, credentials, personal data or customer data.
- Agents that cannot write files put their papercuts in their report under **Papercuts**. Whoever receives the report appends them.
- Commit papercut lines together with the work they came from.

## When to triage
Run `sh tools/papercuts-due.sh` at the start of a session and after every merge or push to the default branch. The pre-push hook also runs it. It prints `triage is due` when at least one papercut is open, and either 5 changes have landed on the default branch or 7 days have passed since the last triage. A line is open until a triage record quotes it. Thresholds can be changed with `PAPERCUTS_EVERY` and `PAPERCUTS_DAYS`. If the default branch also takes direct commits, `PAPERCUTS_COUNT=merges` counts only merges.

- **Who and when:** the agent that sees `triage is due` runs the triage itself, without asking first. If it is in the middle of a task, it finishes that task first and triages before it starts the next one. An agent that cannot write files says in its report that a triage is due.
- **Only one at a time:** before you start, run `git fetch` and look for an unmerged branch named `papercuts-triage-*` (`git branch -a --list '*papercuts-triage-*' --no-merged <default branch>`). If one exists, a triage is already in progress: do not start another.
- **Where:** on a new branch `papercuts-triage-YYYY-MM-DD`, merged the way this repository merges any other change. If the repository commits straight to the default branch, do that instead.
- A due triage is never reported as "pending" or "only if asked".

## How to triage
1. List the open lines: the dated lines in `PAPERCUTS.md` that no file in `docs/papercuts/` quotes.
2. Group similar lines. Lines about the same tool, file, doc or process step belong together.
3. For each group, decide one of these:
   - fix the docs or instructions;
   - add an automated check (lint rule, test, script) so the friction cannot recur;
   - open a task or issue for a larger fix;
   - won't fix, with the reason;
   - ask <owner>, for anything outward-facing, anything that costs money, and any product decision.
   A papercut seen 3 or more times goes ahead of feature work.
4. Write the record `docs/papercuts/YYYY-MM-DD.md` (add `-b`, `-c` and so on if the file for today exists). Use the template below. Quote every handled line exactly as it appears in `PAPERCUTS.md`, each on its own line inside a code block: the due check matches whole lines, so a changed character leaves the line open.
5. Update the ledger in `docs/papercuts-results.md`, following its upkeep steps.
6. Commit the record, the ledger, the fixes and the new tasks together.
7. Tell <owner> the outcome in a short summary: the record file, what was fixed, the tasks created and any questions for them.

### Record template

````markdown
# Papercut triage YYYY-MM-DD

## <group name>
```
<each handled line, copied exactly>
```
**Decision:** <fix the docs | add a check | task | won't fix | ask <owner>>: <what was done, with the file, task or reason>
````
`````

### 2d. `docs/papercuts-results.md`: the ledger

````markdown
# Papercut results: the ledger

Does the papercut method (`docs/papercuts.md`) pay off? This ledger records each fix that came out of a triage and what happened afterwards, the misses included. A papercut that stops showing up is the only evidence that counts. A fix that has shipped but has not been tested by later work is not a win yet.

## Verdicts
- **Win:** the fix shipped, and the same friction has not been logged again in at least 10 changes landed on the default branch since, while later work used the same tool, file, doc or step. A check that is shown to have caught the problem also counts.
- **Partial:** it came back in a narrower or different form.
- **Miss:** it came back in the same form after the fix.
- **Pending:** shipped, but fewer than 10 changes have landed since, or no later work has used that spot.

"Changes landed" counts from the commit that brought the fix to the default branch: find it with `git log --first-parent <default branch>`, then run `git rev-list --count --first-parent <that commit>..<default branch>`.

## Upkeep (at every triage)
1. Add a row for each fix the triage ships, with the verdict Pending. In **Fixed**, write the date and the record file. The commit is not known yet; add its short hash at the next triage.
2. Check every Pending and Partial row again against the papercut lines logged since. Update the verdict and the evidence, and set the date in the ledger heading.
3. Never delete a row and never change a Miss. When a Miss gets a follow-up fix, that fix gets its own row.

## Ledger (checked: never)

| Fixed | Friction | Seen before the fix | Fix | Evidence since | Verdict |
|---|---|---|---|---|---|
````

The ledger columns mean:
- **Fixed:** the date, the record file and, later, the commit.
- **Friction:** a short name.
- **Seen before the fix:** how many lines reported it.
- **Fix:** what changed.
- **Evidence since:** the lines or checks that support the verdict.
- **Verdict.**

### 2e. `docs/papercuts/.gitkeep`

An empty file, so git tracks the folder. The due check uses the folder's history to find the last triage, and the setup commit counts as the first.

## Step 3: make the triage trigger itself

### 3a. `tools/papercuts-due.sh`

Write this file, replace `__DEFAULT_BRANCH__` with the bare default branch name from step 1, change the `changes` default to `merges` if the default branch also takes direct commits (docs, chores) that should not count, and make it executable (`chmod +x`). If `shellcheck` is installed, run it on the file.

```sh
#!/bin/sh
# Prints a line when a papercut triage is due (docs/papercuts.md). Never fails, never blocks.
# Open papercut: a dated line in PAPERCUTS.md that no record in docs/papercuts/ quotes yet.
# Due: at least one open papercut, and either PAPERCUTS_EVERY changes have landed on the default
# branch or PAPERCUTS_DAYS days have passed since the last triage. The last triage is the last
# change on the default branch that touched docs/papercuts/ (the setup commit counts as one).
# PAPERCUTS_COUNT=merges counts only merge commits: use it when the default branch also takes
# direct commits (docs, chores) that should not bring a triage closer.
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" || exit 0
[ -f PAPERCUTS.md ] || exit 0

every=${PAPERCUTS_EVERY:-5}
days=${PAPERCUTS_DAYS:-7}
name=${PAPERCUTS_BRANCH:-__DEFAULT_BRANCH__}
count=${PAPERCUTS_COUNT:-changes}

handled=$(mktemp 2>/dev/null) || exit 0
trap 'rm -f "$handled"' EXIT
cat docs/papercuts/*.md >"$handled" 2>/dev/null
echo '#papercuts: no record matches this line#' >>"$handled"
open=$(grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}' PAPERCUTS.md | grep -cvxF -f "$handled")
[ "${open:-0}" -gt 0 ] 2>/dev/null || exit 0

if [ "$name" = HEAD ]; then
  ref=HEAD
elif git rev-parse --verify --quiet "refs/remotes/origin/$name" >/dev/null; then
  ref=origin/$name
elif git rev-parse --verify --quiet "refs/heads/$name" >/dev/null; then
  ref=$name
else
  echo "papercuts: branch $name not found, so whether a triage is due is unknown"
  exit 0
fi
if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = true ]; then
  echo "papercuts: $open open; shallow clone, so whether a triage is due is unknown (git fetch --unshallow)"
  exit 0
fi

last=$(git log --first-parent -1 --format=%H "$ref" -- docs/papercuts/ 2>/dev/null)
[ -n "$last" ] || exit 0 # the setup has not reached the default branch yet
if [ "$count" = merges ]; then
  changes=$(git rev-list --count --first-parent --merges "$last..$ref" 2>/dev/null) || changes=0
else
  changes=$(git rev-list --count --first-parent "$last..$ref" 2>/dev/null) || changes=0
fi
stamp=$(git log -1 --format=%ct "$last" 2>/dev/null) || stamp=$(date +%s)
age=$((($(date +%s) - stamp) / 86400))

if [ "$changes" -ge "$every" ] || [ "$age" -ge "$days" ]; then
  echo "papercuts: $open open, $changes changes and $age days since the last triage: triage is due (docs/papercuts.md)"
fi
exit 0
```

How the script decides:
- **Open lines** come from the files on disk.
- **Changes** are counted on `origin/<default branch>` when that branch exists, otherwise on the local branch. `--first-parent` makes a merge commit and a squash commit each count as one change. It also means a triage counts from the moment it lands on the default branch, not from when its branch was made.
- **Unknowns:** a shallow clone or a missing branch prints a short notice instead of guessing.

### 3b. Run it from the pre-push hook

The hook line must be `sh tools/papercuts-due.sh || true`. The `|| true` matters: on an older branch without the script, the hook must still let the push through. If a pre-push hook already exists, add the line near the top, before any `exit` or `exec`, and keep everything else.

- **lefthook:** under `pre-push:` → `commands:`, add a `papercuts` command with `run: sh tools/papercuts-due.sh || true`. Then run `lefthook install` if the project does not do that already.
- **husky:** add the line to `.husky/pre-push`, creating the file if needed. Match the style of the other files in `.husky/`. Older husky versions start each hook with a shebang and a `husky.sh` source line.
- **pre-commit:** add a local hook, then make sure pre-push hooks are installed. Either add `default_install_hook_types: [pre-commit, pre-push]` at the top level of the config, or run `pre-commit install --hook-type pre-push`.
  ```yaml
  - repo: local
    hooks:
      - id: papercuts-due
        name: papercuts triage check
        entry: sh -c 'sh tools/papercuts-due.sh || true'
        language: system
        stages: [pre-push]
        pass_filenames: false
        always_run: true
        verbose: true
  ```
  `verbose: true` is needed because pre-commit hides the output of hooks that pass.
- **simple-git-hooks:** in `package.json`, add `sh tools/papercuts-due.sh || true` to the `pre-push` command, joined with `&&` before what is already there, then run `npx simple-git-hooks`.
- **No manager:** write `<hooks folder>/pre-push`, where the folder is what `git rev-parse --git-path hooks` prints. The file contains a `#!/bin/sh` line and the hook line. Make it executable.

### 3c. Tell the agents

Add this section to the **main file** from step 1:

```markdown
## Papercuts
When something made your work harder than it should have been (missing or wrong docs, a confusing tool, an environment problem, an unclear spec), append one line to `PAPERCUTS.md`: `<UTC time> | <ID> | <agent> | <category> | <what happened and what it cost>`. Never put secrets or personal data in it. Details: `docs/papercuts.md`.
Run `sh tools/papercuts-due.sh` at the start of a session and after every merge or push to the default branch. If it prints `triage is due`, do the triage (`docs/papercuts.md`) before you start the next task, without asking first.
```

Add this one line at the end of each **pointer file** (in a `.cursor/rules/` folder, as a new file `papercuts.md`): `Papercuts: follow the Papercuts section of <main file>.` Skip a pointer file that already imports the main file, for example a `CLAUDE.md` that contains `@AGENTS.md`.

### 3d. Only if step 1 found Claude Code: a session-start hook

Add a `SessionStart` hook to `.claude/settings.json`. Create the file if needed, and merge it with any existing `hooks` without replacing them. The hook runs the script when a session starts, and Claude Code puts the output in front of the agent:

```json
{
  "hooks": {
    "SessionStart": [
      { "hooks": [ { "type": "command", "command": "sh \"$CLAUDE_PROJECT_DIR/tools/papercuts-due.sh\" || true" } ] }
    ]
  }
}
```

Check this format against the current Claude Code hooks documentation. If the documented format differs, follow the docs and say so in your report.

## Step 4: commit

Create a branch `chore/papercuts` from the default branch. Commit everything there in one commit: `chore: add the papercut method (log, triage, results ledger)`. If the repository has its own commit conventions, follow them. If its checks or linters complain about the new files (Markdown lint, unused files), fix the files, not the checks. Do not push or open a pull request unless the user asked for it.

## Step 5: prove it works, in a throwaway clone

Clone the repository to a temporary folder and run the tests there, so that test commits never touch the real repository. The commands also confirm that the files you just committed work:

```sh
tmp=$(mktemp -d) && git clone --quiet --branch chore/papercuts "file://$PWD" "$tmp/r" && cd "$tmp/r"
```

`PAPERCUTS_BRANCH=HEAD` is needed below because the setup is not on the default branch yet.

1. Run `PAPERCUTS_BRANCH=HEAD PAPERCUTS_EVERY=0 sh tools/papercuts-due.sh`. It must print nothing, because the log is empty.
2. Append a test line with `printf '%s\n' '2026-01-01T00:00Z | - | setup | tooling | test line' >> PAPERCUTS.md` and commit it. Run the command from test 1 again. It must print the `triage is due` line.
3. Run the hook line from 3b exactly as written, with `PAPERCUTS_BRANCH=HEAD PAPERCUTS_EVERY=0` in front. It must print the due line and exit 0. Rename the script (`mv tools/papercuts-due.sh /tmp/`), run the hook line again, check that it exits 0, and move the script back.
4. Run `PAPERCUTS_BRANCH=HEAD sh tools/papercuts-due.sh` with the default thresholds. It must print nothing: only 1 change and 0 days since the setup commit.
5. Quote the test line in a record: write `docs/papercuts/2026-01-01.md` with the line inside a code block, and commit it. Run the command from test 1 again. It must print nothing, because the line is now handled.
6. Delete the clone (`cd - && rm -rf "$tmp"`). In the real repository, `git status` must show a clean tree on `chore/papercuts`.

## Step 6: report

Your final report lists:
- the facts from step 1;
- each file created or changed;
- which triggers are active: the pre-push hook, the instruction-file rule and the session-start hook;
- the results of step 5;
- anything you could not do, and anything a person has to do, such as installing hooks on other machines.

## Checklist
- [ ] `PAPERCUTS.md`, the `.gitattributes` line, `docs/papercuts.md`, `docs/papercuts-results.md` and `docs/papercuts/.gitkeep` exist.
- [ ] `tools/papercuts-due.sh` exists, is executable and has the bare default branch name.
- [ ] The pre-push hook runs it with `|| true`.
- [ ] The main instruction file has the Papercuts section, and each pointer file has its line.
- [ ] The session-start hook is added, if Claude Code is used.
- [ ] One commit on `chore/papercuts`, and nothing pushed.
- [ ] The step 5 checks passed in the clone, and the clone is deleted.
