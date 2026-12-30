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
