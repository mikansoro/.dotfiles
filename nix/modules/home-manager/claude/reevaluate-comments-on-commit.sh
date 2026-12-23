#!/usr/bin/env bash
#
# Claude Code PreToolUse hook for Bash: holds back a `git commit` until the
# model has re-read every comment and doc line the commit adds.
#
# The first attempt to commit a given set of added comment and doc lines is
# denied, and the denial shows those lines beside the writing rules. A second
# attempt with the same lines goes through. Editing any of them makes a new
# set, which is shown again, so a commit lands only after a pass that changed
# nothing.
#
# The hook reads the index, so it denies a command that stages and commits in
# one go (`git add ... && git commit`, `git commit -a`): the index at hook
# time is not what that command commits.
#
# Environment:
#   COMMENT_AUDIT_RULES  file whose text replaces the built-in rules
#   COMMENT_AUDIT_SKIP   extended regex of paths to leave out
#   COMMENT_AUDIT_STATE  directory for the reviewed-set markers
#
# Requires jq, git, awk, sed, find and sha256sum.

set -euo pipefail

deny() {
    jq -n --arg r "$1" \
        '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
    exit 0
}

input="$(cat)"
[[ "$(jq -r '.tool_name // ""' <<<"$input")" == "Bash" ]] || exit 0
cmd="$(jq -r '.tool_input.command // ""' <<<"$input")"
dir="$(jq -r '.cwd // ""' <<<"$input")"

# `git commit`, allowing global options between the two words.
commit_re='(^|[^[:alnum:]_./-])git([[:space:]]+(-C|-c)[[:space:]]+[^[:space:]]+|[[:space:]]+--[a-z-]+(=[^[:space:]]+)?)*[[:space:]]+commit([[:space:]]|$)'
[[ $cmd =~ $commit_re ]] || exit 0

before="${cmd%%"${BASH_REMATCH[0]}"*}"
invocation="${BASH_REMATCH[0]}"
after="${cmd#*"${BASH_REMATCH[0]}"}"

# The directory git runs in: the last `cd` before the commit, then `git -C`.
resolve() {
    local p="$1"
    p="${p%\"}" p="${p#\"}" p="${p%\'}" p="${p#\'}"
    p="${p/#\~/$HOME}"
    [[ $p == /* ]] || p="$dir/$p"
    printf '%s' "$p"
}
cd_re='(^|[;&|(]|[[:space:]])cd[[:space:]]+([^[:space:];&|)]+)'
rest="$before"
while [[ $rest =~ $cd_re ]]; do
    dir="$(resolve "${BASH_REMATCH[2]}")"
    rest="${rest#*"${BASH_REMATCH[0]}"}"
done
if [[ $invocation =~ -C[[:space:]]+([^[:space:]]+) ]]; then
    dir="$(resolve "${BASH_REMATCH[1]}")"
fi
top="$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)" || exit 0

# Staging and committing in one command. Quoted text is dropped first so a
# commit message cannot look like a flag.
flags="${after%%$'\n'*}"
flags="$(sed -E "s/\"[^\"]*\"//g; s/'[^']*'//g" <<<"$flags")"
stage_re='(^|[^[:alnum:]_./-])git([[:space:]]+(-C|-c)[[:space:]]+[^[:space:]]+)*[[:space:]]+(add|rm|mv|restore|reset|stash|apply|cherry-pick)([[:space:]]|$)'
all_re='(^|[[:space:]])(-[a-zA-Z]*a[a-zA-Z]*|--all|--include|--only|-i|-o)([[:space:]]|$)'
if [[ $before =~ $stage_re || $flags =~ $all_re ]]; then
    deny "Stage first, then commit in a separate command. The comment and doc check reads the index, and this command changes what is staged before it commits."
fi

base=HEAD
if [[ $flags =~ (^|[[:space:]])--amend([[:space:]]|$) ]]; then
    base=HEAD~1
fi
git -C "$top" rev-parse -q --verify "$base" >/dev/null 2>&1 || base="$(git -C "$top" hash-object -t tree /dev/null)"

skip="${COMMENT_AUDIT_SKIP:-(\\.golden$|\\.lock$|\\.sum$|\\.gen\\.[a-z]+$|(^|/)(vendor|external|node_modules|testdata)/)}"

# Added lines that are prose: every added line of a doc file, and comment
# lines (whole-line or trailing) of any other file.
lines="$(
    git -C "$top" diff --cached --no-color --no-ext-diff -U0 "$base" -- |
        SKIP="$skip" awk '
            /^\+\+\+ / {
                file = substr($0, 5); sub(/^b\//, "", file)
                skipped = (file == "/dev/null" || file ~ ENVIRON["SKIP"])
                doc = (file ~ /\.(md|mdx|rst|adoc|txt)$/)
                next
            }
            /^@@ / { split($3, a, ","); n = substr(a[1], 2) + 0; next }
            /^\+/ && !skipped {
                text = substr($0, 2)
                is_comment = (text ~ /^[ \t]*(#[^!]|#$|\/\/|\/\*|\*[ \/]|--[ \t]|<!--|"""|;;)/ || text ~ /[ \t](#|\/\/)[ \t]/)
                if (text !~ /^[ \t]*$/ && (doc || is_comment))
                    printf "%s:%d: %s\n", file, n, substr(text, 1, 220)
                n++
            }
        '
)"
[[ -n $lines ]] || exit 0

state="${COMMENT_AUDIT_STATE:-${XDG_STATE_HOME:-$HOME/.local/state}/claude-comment-audit}"
mkdir -p "$state"
find "$state" -type f -mtime +7 -delete 2>/dev/null || true
marker="$state/$(printf '%s\n%s\n' "$top" "$lines" | sha256sum | cut -d' ' -f1)"
[[ -e $marker ]] && exit 0
: >"$marker"

if [[ -n ${COMMENT_AUDIT_RULES:-} && -r $COMMENT_AUDIT_RULES ]]; then
    rules="$(cat "$COMMENT_AUDIT_RULES")"
else
    rules='1. Comments and docs are long-term reference. Each line states what the code or system does, or why, as a fact that stays true while the code is unchanged.
2. Nothing is addressed to a person: not the user, a PR reviewer, or whoever applies the change. No instructions, setup steps, rollout steps, or one-time procedures.
3. Nothing describes the change or the moment: no "now", "still", "yet", "for now", "currently", "new", "previously", "this PR", "once X merges", "until X is done", and no status of work in progress.
4. No ticket numbers unless the user asked for them.
5. Plain and short. A comment that restates the code is deleted.
Rollout steps, review notes and status belong in the PR description or the reply to the user.'
fi

total="$(wc -l <<<"$lines")"
shown="$(head -n 150 <<<"$lines")"
more=""
if ((total > 150)); then
    more=$'\n'"... $((total - 150)) more. See them all with: git -C $top diff --cached -U0 $base"
fi

deny "Commit held for a comment and doc check. This commit adds $total comment or doc line(s). Re-read each one against these rules:

$rules

Fix every line that fails, stage the fixes, and commit again. Changed lines are checked again. If every line passes as written, run the same commit command again and it goes through.

$shown$more"
