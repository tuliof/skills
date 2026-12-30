#!/bin/sh
# Installs or updates the papercut method in the current git repository (papercuts skill).
# Safe to run again: it never overwrites the log, the method doc or the ledger; it always
# refreshes the due-check script and the managed block in the instruction file.
#
# Usage: install.sh --branch <default branch> [--id <ID pattern>] [--example-id <ID>]
#                   [--owner <name>] [--count changes|merges] [--dir tools] [--file AGENTS.md]
#   --id          task-ID pattern for the log line, e.g. '#<issue>' or 'TASK-<n>' (default '-')
#   --example-id  the ID in the example line, e.g. '#42' (default: same as --id)
#   --owner       who approves outward-facing changes (default 'the project owner')
#   --count       merges: only merge commits bring a triage closer (default changes)
#   --dir         folder for papercuts-due.sh (default tools)
#   --file        main agent instruction file (default AGENTS.md)
set -eu

skill=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
branch='' id='-' example='' owner='the project owner' count=changes dir=tools file=AGENTS.md
while [ $# -gt 0 ]; do
  case $1 in
    --branch) branch=$2 ;;
    --id) id=$2 ;;
    --example-id) example=$2 ;;
    --owner) owner=$2 ;;
    --count) count=$2 ;;
    --dir) dir=$2 ;;
    --file) file=$2 ;;
    *) echo "install.sh: unknown option $1" >&2; exit 2 ;;
  esac
  shift 2
done
[ -n "$branch" ] || { echo "install.sh: --branch is required" >&2; exit 2; }
case $count in changes | merges) ;; *) echo "install.sh: --count must be changes or merges" >&2; exit 2 ;; esac
[ -n "$example" ] || example=$id
root=$(git rev-parse --show-toplevel) || exit 2
cd "$root"

# render <asset> : prints the asset with the placeholders replaced literally.
render() {
  P_ID=$id P_EX=$example P_OWNER=$owner P_DIR=$dir awk '
    function rep(s, from, to,   out, i) {
      out = ""
      while ((i = index(s, from)) > 0) { out = out substr(s, 1, i - 1) to; s = substr(s, i + length(from)) }
      return out s
    }
    {
      line = $0
      line = rep(line, "| #42 |", "| " ENVIRON["P_EX"] " |")
      line = rep(line, "<ID>", ENVIRON["P_ID"])
      line = rep(line, "<owner>", ENVIRON["P_OWNER"])
      line = rep(line, "tools/papercuts-due.sh", ENVIRON["P_DIR"] "/papercuts-due.sh")
      print line
    }' "$skill/assets/$1"
}

# create <asset> <path> : writes the rendered asset only when the path does not exist.
create() {
  if [ -e "$2" ]; then
    echo "kept     $2 (exists)"
  else
    mkdir -p "$(dirname -- "$2")"
    render "$1" >"$2"
    echo "created  $2"
  fi
}

create PAPERCUTS.md PAPERCUTS.md
create papercuts.md docs/papercuts.md
create papercuts-results.md docs/papercuts-results.md
mkdir -p docs/papercuts
if [ -z "$(ls -A docs/papercuts)" ]; then : >docs/papercuts/.gitkeep && echo "created  docs/papercuts/.gitkeep"; fi

if grep -qxF 'PAPERCUTS.md merge=union' .gitattributes 2>/dev/null; then
  echo "kept     .gitattributes line"
else
  if [ -s .gitattributes ] && [ -n "$(tail -c 1 .gitattributes)" ]; then echo >>.gitattributes; fi
  echo 'PAPERCUTS.md merge=union' >>.gitattributes
  echo "added    .gitattributes line"
fi

mkdir -p "$dir"
sed -e "s|__DEFAULT_BRANCH__|$branch|" -e "s|count=\${PAPERCUTS_COUNT:-changes}|count=\${PAPERCUTS_COUNT:-$count}|" \
  "$skill/scripts/papercuts-due.sh" >"$dir/papercuts-due.sh"
chmod +x "$dir/papercuts-due.sh"
echo "wrote    $dir/papercuts-due.sh (branch $branch, count $count)"

# The managed block in the instruction file, between markers so a re-run replaces it.
begin='<!-- papercuts:begin (managed by the papercuts skill: edit the skill, not this block) -->'
end='<!-- papercuts:end -->'
block=$(mktemp)
trap 'rm -f "$block" "$block.new"' EXIT
{ echo "$begin"; render agents-section.md; echo "$end"; } >"$block"
if [ -f "$file" ] && grep -qF '<!-- papercuts:begin' "$file"; then
  awk -v blk="$block" '
    /<!-- papercuts:begin/ { while ((getline l < blk) > 0) print l; skip = 1; next }
    /<!-- papercuts:end -->/ { skip = 0; next }
    !skip { print }' "$file" >"$block.new"
  cat "$block.new" >"$file"
  echo "updated  $file (managed block)"
elif [ -f "$file" ] && grep -qE '^#+ +Papercuts' "$file"; then
  echo "WARNING  $file has a Papercuts section without markers: left alone. Replace it by hand with:" >&2
  cat "$block" >&2
else
  if [ -s "$file" ]; then
    [ -z "$(tail -c 1 "$file")" ] || echo >>"$file"
    echo >>"$file"
  fi
  cat "$block" >>"$file"
  echo "added    $file (managed block)"
fi
echo "next: hooks (pre-push, session start) and pointer files: references/setup.md, step 3"
