---
name: papercuts
description: The papercut method for coding agents (friction log, self-triggering triage, results ledger). Use to set it up in a repository ("set up papercuts"), to run a triage when `papercuts-due.sh` prints "triage is due" or the user asks for one, or to bring a project's copy up to date with this skill.
---

# Papercuts

Agents work around friction and move on, so the same friction comes back in every task. With the papercut method, every agent appends one line to `PAPERCUTS.md` when something gets in its way. A triage fixes the causes, and a ledger (`docs/papercuts-results.md`) records whether each fix worked.

Each project keeps its own rules in `docs/papercuts.md`. The logging rules must live in the repository, because every agent writes lines, including agents that never load this skill. This skill holds what is the same everywhere: the setup, the canonical due-check script and the triage checklist. **When the project's `docs/papercuts.md` and this skill disagree, the project's doc wins.**

## Which mode

- **Set up:** the repository has no `PAPERCUTS.md` → follow `references/setup.md` from step 1. Its step 2 runs `scripts/install.sh`, which writes every file and the instruction-file section; you do the hooks, the pointer files and the tests.
- **Triage:** `tools/papercuts-due.sh` (or the project's equivalent) printed `triage is due`, or the user asked → follow the triage checklist below.
- **Upgrade:** the project has the method, but an older copy → follow the upgrade section below.

## Triage checklist

Read the project's `docs/papercuts.md` first: who decides, where the triage is committed (a branch or straight to the default branch), and what needs the owner's approval. Then:

1. Run the triage at once, before other work, and do not ask first. A due triage is never reported as "pending". If you are mid-task, finish the task first.
2. List the open lines: the dated lines in `PAPERCUTS.md` that no file in `docs/papercuts/` quotes. Never edit or delete a line in `PAPERCUTS.md`. The log is append-only, and the union merge brings deleted lines back anyway.
3. Group the lines by the tool, file, doc or process step they are about. Decide each group:
   - fix the docs or instructions;
   - add a check (lint rule, test, script). Prefer a check when the friction can be detected mechanically;
   - open a task;
   - won't fix, with the reason;
   - ask the owner: anything outward-facing, anything that costs money, any product decision.
   A papercut seen 3 or more times goes ahead of feature work.
4. Write the record `docs/papercuts/YYYY-MM-DD.md` (`-b`, `-c` for more than one a day). It ends with a `## Lines handled` section. Copy each handled line exactly, one per line: the due check matches whole lines, so a changed character leaves the line open. Paste the lines; do not retype them.
5. Update the ledger, following its own Upkeep section:
   - add a Pending row for each fix shipped;
   - check every Pending and Partial row again against the lines logged since;
   - never change a Miss, and never delete a row.
   Do not call anything a Win before it has been tested by later work.
6. Commit the record, the ledger, the fixes and the new tasks together.
7. Run the due check again (`PAPERCUTS_EVERY=0 sh tools/papercuts-due.sh`). It must print nothing, unless lines were logged during the triage.
8. Tell the owner in a short summary: the record file, what was fixed, the tasks created and any questions.

## Upgrade

1. Run `scripts/install.sh` again with the project's values (read them from its current script's `name=` and `count=` lines, and its log format). It rewrites the due-check script and the managed block in the instruction file, and keeps everything else. If it warns that the file has a Papercuts section without markers, replace that section by hand with the block it prints, keeping any project-specific sentences after the end marker.
2. Compare the project's `docs/papercuts.md`, `PAPERCUTS.md` header, hooks and instruction-file section with `references/setup.md`. Bring over what is missing, but keep the project's own rules (roles, names, task IDs, where triage is committed).
3. If the project still deletes lines at triage (the old method), switch it to append-only:
   - first check whether merges have brought handled lines back;
   - every line already quoted in a record counts as handled;
   - do not delete anything.
4. Run the setup's step 5 tests in a throwaway clone. Commit on a branch, and follow the project's workflow to land it.

## Keeping this skill current

- This skill lives in the `skills` repository, under `skills/papercuts/`. Edit it there, and let the repository's checks run (`tools/check.sh`).
- `references/setup.md` is the source of the setup. `assets/` and the script block in its step 3a must match it: `tools/check.sh` checks both.
- When a triage in any project shows that the method itself caused the friction, fix it here, then upgrade the projects (see Upgrade).
