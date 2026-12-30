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
