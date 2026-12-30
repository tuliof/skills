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
