#!/usr/bin/env bash
# Prints the parts of a phase document that one milestone needs, so an agent does not have to read the whole file.
#
# The output holds everything before "## Implementation" (header, scope, design decisions, planning choices, and the
# milestone table), the milestone's own "#### N.M" subsection of Changes Required, its "### Phase N.M" acceptance
# criteria, and any "## Blockers" section.
#
# Usage: scripts/milestone-context.sh 4.2
set -euo pipefail

if [ "$#" -ne 1 ] || ! [[ "$1" =~ ^[0-9]+\.[0-9]+$ ]]; then
  echo "usage: $0 <phase>.<milestone>, for example 4.2" >&2
  exit 2
fi

milestone="$1"
phase="${milestone%%.*}"
root="$(git rev-parse --show-toplevel)"

shopt -s nullglob
docs=("$root"/docs/phases/phase-"$phase"-*.md)
if [ "${#docs[@]}" -ne 1 ]; then
  echo "expected exactly one document for phase $phase, found ${#docs[@]}" >&2
  exit 1
fi

echo "# Context for milestone $milestone from ${docs[0]#"$root"/}"
echo

awk -v m="$milestone" '
  function is_changes_heading(line, prefix) {
    prefix = "#### " m
    if (substr(line, 1, length(prefix)) != prefix) return 0
    return length(line) == length(prefix) || substr(line, length(prefix) + 1, 1) == " "
  }

  BEGIN { mode = "head"; fence = 0; found_changes = 0; found_accept = 0 }

  /^```/ {
    fence = !fence
    if (mode == "head" || mode == "changes" || mode == "accept" || mode == "blockers") print
    next
  }

  fence {
    if (mode == "head" || mode == "changes" || mode == "accept" || mode == "blockers") print
    next
  }

  /^## / {
    if ($0 ~ /^## Implementation/) { mode = "impl"; next }
    if ($0 ~ /^## Acceptance Criteria/) { mode = "accepts"; next }
    if ($0 ~ /^## Blockers/) { mode = "blockers"; print ""; print; next }
    if (mode == "head") { print; next }
    mode = "skip"
    next
  }

  mode == "head" || mode == "blockers" { print; next }

  mode == "impl" || mode == "changes" {
    if ($0 ~ /^####? /) {
      if (is_changes_heading($0)) {
        mode = "changes"
        found_changes = 1
        print ""
        print "## Changes Required for " m
        print ""
        print
        next
      }
      mode = "impl"
      next
    }
    if (mode == "changes") print
    next
  }

  mode == "accepts" || mode == "accept" {
    if ($0 ~ /^### /) {
      if ($0 == "### Phase " m) {
        mode = "accept"
        found_accept = 1
        print ""
        print "## Acceptance Criteria for " m
        print ""
        print
        next
      }
      mode = "accepts"
      next
    }
    if (mode == "accept") print
    next
  }

  END {
    if (!found_changes) {
      print "\nWARNING: no \"#### " m "\" subsection found under Changes Required." > "/dev/stderr"
    }
    if (!found_accept) {
      print "\nWARNING: no \"### Phase " m "\" subsection found under Acceptance Criteria." > "/dev/stderr"
    }
    if (!found_changes || !found_accept) exit 1
  }
' "${docs[0]}"
