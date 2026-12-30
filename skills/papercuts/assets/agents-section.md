## Papercuts
When something made your work harder than it should have been (missing or wrong docs, a confusing tool, an environment problem, an unclear spec), append one line to `PAPERCUTS.md`: `<UTC time> | <ID> | <agent> | <category> | <what happened and what it cost>`. Never put secrets or personal data in it. Details: `docs/papercuts.md`.
Run `sh tools/papercuts-due.sh` at the start of a session and after every merge or push to the default branch. If it prints `triage is due`, do the triage (`docs/papercuts.md`) before you start the next task, without asking first.
