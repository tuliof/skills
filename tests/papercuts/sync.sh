#!/bin/sh
# references/setup.md is the source: the files in assets/ and scripts/papercuts-due.sh must
# match the blocks it shows, or the installer and the hand-written setup would differ.
set -eu
dir="$(git rev-parse --show-toplevel)/skills/papercuts"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# block <heading prefix> <opening fence line>: the lines between the first opening fence after
# the heading and the next line that is exactly the bare fence.
block() {
  awk -v head="$1" -v open="$2" '
    BEGIN { fence = open; sub(/[a-z]+$/, "", fence) }
    index($0, head) == 1 { seen = 1; next }
    seen && !inside && $0 == open { inside = 1; next }
    inside && $0 == fence { exit }
    inside { print }' "$dir/references/setup.md"
}

fail=0
check() {
  block "$1" "$2" >"$tmp/want"
  if [ ! -s "$tmp/want" ]; then echo "sync: no block after '$1'"; fail=1; return; fi
  diff -u "$tmp/want" "$dir/$3" >/dev/null || { echo "sync: $3 differs from setup.md ($1)"; diff -u "$tmp/want" "$dir/$3" | head -20; fail=1; }
}
check '### 2a.' '```markdown' assets/PAPERCUTS.md
check '### 2c.' '`````markdown' assets/papercuts.md
check '### 2d.' '````markdown' assets/papercuts-results.md
check '### 3a.' '```sh' scripts/papercuts-due.sh
check '### 3c.' '```markdown' assets/agents-section.md
exit "$fail"
