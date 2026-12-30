#!/bin/sh
# The installer in a scratch repository: creates every file, is idempotent (one managed block
# after two runs), fills the placeholders, and the due check it writes works.
set -eu
install="$(git rev-parse --show-toplevel)/skills/papercuts/scripts/install.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Hooks export GIT_DIR and friends; unset, so the scratch repo's commits never reach this one.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_PREFIX
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

fail() { echo "install test: $1" >&2; exit 1; }
cd "$tmp"
git init -q -b main
printf '# Agents\n\nBe kind.' >AGENTS.md
git add -A && git commit -qm init

for _ in 1 2; do
  sh "$install" --branch main --id '#<issue>' --example-id '#42' --count merges --dir scripts >/dev/null
done
for f in PAPERCUTS.md docs/papercuts.md docs/papercuts-results.md docs/papercuts/.gitkeep scripts/papercuts-due.sh; do
  [ -e "$f" ] || fail "missing $f"
done
[ "$(grep -c 'papercuts:begin' AGENTS.md)" = 1 ] || fail "managed block not exactly once"
grep -q 'Be kind.' AGENTS.md || fail "existing AGENTS.md text lost"
[ "$(grep -c 'PAPERCUTS.md merge=union' .gitattributes)" = 1 ] || fail ".gitattributes line not exactly once"
grep -q '| #42 |' docs/papercuts.md || fail "example ID not filled in"
grep -q '<ID>\|<owner>' docs/papercuts.md AGENTS.md && fail "placeholder left"
grep -q 'sh scripts/papercuts-due.sh' AGENTS.md || fail "script folder not filled in"
# shellcheck disable=SC2016 # literal text, not an expansion
grep -qx 'count=${PAPERCUTS_COUNT:-merges}' scripts/papercuts-due.sh || fail "count mode not set"
# shellcheck disable=SC2016 # literal text, not an expansion
grep -qx 'name=${PAPERCUTS_BRANCH:-main}' scripts/papercuts-due.sh || fail "branch not set"

git add -A && git commit -qm setup
[ -z "$(PAPERCUTS_EVERY=0 sh scripts/papercuts-due.sh)" ] || fail "due check printed with an empty log"
printf '%s\n' '2026-01-01T00:00Z | #1 | test | tooling | a test line' >>PAPERCUTS.md
git commit -qam line
PAPERCUTS_EVERY=0 sh scripts/papercuts-due.sh | grep -q 'triage is due' || fail "due check silent with an open line"
