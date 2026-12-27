#!/usr/bin/env bash
# Prints the milestone to work on next: its ID, its status, and its phase document.
#
# The current phase is the lowest-numbered phase in docs/phases/index.md that is not COMPLETE. The current milestone
# is the first row of that phase's milestone table whose status is not DONE.
#
# Usage: scripts/next-milestone.sh
# Output: "5.2 NOT STARTED docs/phases/phase-5-expenses-and-splits.md", or "ALL COMPLETE".
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
index="$root/docs/phases/index.md"

phase="$(awk -F'|' '
  $2 ~ /^ *\[[0-9]+\]/ {
    num = $2
    gsub(/^ *\[|\].*$/, "", num)
    status = $5
    gsub(/^ +| +$/, "", status)
    if (status != "COMPLETE") { print num; exit }
  }
' "$index")"

if [ -z "$phase" ]; then
  echo "ALL COMPLETE"
  exit 0
fi

shopt -s nullglob
docs=("$root"/docs/phases/phase-"$phase"-*.md)
if [ "${#docs[@]}" -ne 1 ]; then
  echo "expected exactly one document for phase $phase, found ${#docs[@]}" >&2
  exit 1
fi
doc="${docs[0]}"

line="$(awk -F'|' -v p="$phase" '
  $2 ~ ("^ *" p "\\.[0-9]+ *$") {
    id = $2
    gsub(/^ +| +$/, "", id)
    status = $5
    gsub(/^ +| +$/, "", status)
    if (status != "DONE") { print id " " status; exit }
  }
' "$doc")"

if [ -z "$line" ]; then
  echo "phase $phase is not COMPLETE in the index, but every milestone in ${doc#"$root"/} is DONE" >&2
  echo "finish its Artifact Sync steps: set the phase to COMPLETE and update both index files" >&2
  exit 1
fi

echo "$line ${doc#"$root"/}"
