#!/bin/sh
# Every check this repository runs, locally (pre-push) and in CI.
# 1. Each skills/<name>/SKILL.md has front matter whose name matches its folder, and a description.
# 2. shellcheck passes on every shell script.
# 3. Each skill's own tests in tests/<name>/*.sh pass.
# 4. No two paths differ only in case (macOS and Windows file systems would merge them).
# 5. Every shell script starts with #!/bin/sh (POSIX; shellcheck then checks it as sh).
set -eu
root=$(git rev-parse --show-toplevel)
cd "$root"
fail=0

for skill in skills/*/; do
  name=$(basename "$skill")
  file="$skill/SKILL.md"
  if [ ! -f "$file" ]; then echo "FAIL $name: no SKILL.md"; fail=1; continue; fi
  head -1 "$file" | grep -qx -- '---' || { echo "FAIL $name: SKILL.md does not start with front matter"; fail=1; }
  fm=$(awk 'NR == 1 { next } /^---$/ { exit } { print }' "$file")
  printf '%s\n' "$fm" | grep -qx "name: $name" || { echo "FAIL $name: front matter name is not '$name'"; fail=1; }
  printf '%s\n' "$fm" | grep -q '^description: .' || { echo "FAIL $name: front matter has no description"; fail=1; }
done

# Lint every tracked or new *.sh file.
scripts=$(git ls-files --cached --others --exclude-standard '*.sh')
if [ -n "$scripts" ]; then
  # shellcheck disable=SC2086 # one word per path; paths have no spaces (checked below)
  shellcheck -s sh $scripts || fail=1
fi
if printf '%s\n' "$scripts" | grep -q ' '; then echo "FAIL a script path contains a space"; fail=1; fi

dupes=$(git ls-files --cached --others --exclude-standard | tr '[:upper:]' '[:lower:]' | sort | uniq -d)
if [ -n "$dupes" ]; then echo "FAIL paths that differ only in case: $dupes"; fail=1; fi

for f in $scripts; do
  [ "$(head -1 "$f")" = '#!/bin/sh' ] || { echo "FAIL $f: first line is not #!/bin/sh"; fail=1; }
done

for t in tests/*/*.sh; do
  [ -f "$t" ] || continue
  if sh "$t"; then echo "ok   $t"; else echo "FAIL $t"; fail=1; fi
done

exit "$fail"
