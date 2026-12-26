#!/bin/bash
# Saves all open work for /handover in one call, because the skill runs when the machine
# must shut down or a usage limit is near: it chooses the branch, stamps STATE.md, commits,
# pushes and prints the result. The git hooks stay on.

# No `set -e`: after a failed push the script still moves the work or reports it.
set -u
sign='' staged=no
for arg in "$@"; do
  case $arg in
    --no-gpg-sign) sign=$arg ;;
    --staged) staged=yes ;;
    *) echo "save.sh: unknown argument: $arg" >&2; exit 1 ;;
  esac
done
root=$(git rev-parse --show-toplevel) || exit 1
cd "$root" || exit 1
now=$(date '+%Y-%m-%d %H:%M')

# Sets the two top lines of STATE.md that only this script knows for sure. No `sed -i`:
# macOS and Linux disagree on its arguments.
stamp() {
  local tmp
  tmp=$(mktemp) || return
  awk -v updated="Updated: $now by handover" -v branch="Branch: $branch" '
    /^Updated:/ && !u++ { print updated; next }
    /^Branch:/ && !b++ { print branch; next }
    { print }' STATE.md >"$tmp" && cat "$tmp" >STATE.md
  rm -f "$tmp"
}

wip_branch() {
  local name="chore/wip-${now% *}" n=1
  while git show-ref --quiet "refs/heads/$name" "refs/remotes/origin/$name"; do
    n=$((n + 1))
    name="chore/wip-${now% *}-$n"
  done
  git switch -q -c "$name" && branch=$name
}

commit() {
  local note=''
  # --staged is for the run after `git restore --staged` took out a file that the secret
  # scan named: `git add -A` would stage it again.
  if [ "$staged" = yes ]; then git add STATE.md; else git add -A; fi || exit 1
  git diff --cached --quiet && return
  # CLAUDE.md, Git: a commit made on main carries the reason in its body.
  [ "$branch" = main ] && note='Direct to main: docs and state only.'
  git commit -q ${sign:+"$sign"} -m "$1" ${note:+-m "$note"} && return
  echo "save.sh: git refused the commit, see above. Nothing is pushed." >&2
  exit 1
}

branch=$(git branch --show-current)
# A detached HEAD has no branch to push, and main takes only the paths below (the pre-push
# hook refuses the rest): both get a wip branch.
if [ -z "$branch" ] || { [ "$branch" = main ] && git status --porcelain --no-renames -z |
  tr '\0' '\n' | cut -c4- | grep -Evq '^(docs/|STATE\.md$|README\.md$)'; }; then
  wip_branch || exit 1
fi
stamp
commit 'chore(wip): handover'
pushed=yes
if ! git push -q -u origin HEAD; then
  pushed='no, the commit is on this machine only'
  # Main also refuses the push when an earlier commit holds other paths, or when the remote
  # is ahead. The work then goes to a wip branch. A failed push from another branch is not
  # tried again.
  if [ "$branch" = main ] && echo "save.sh: main did not take the push, trying a wip branch" && wip_branch; then
    # The commits are on the wip branch now. Left on main as well, they would make every
    # later `git switch main && git pull --ff-only` fail.
    git branch -q -f main origin/main
    stamp
    commit 'chore(wip): handover state'
    git push -q -u origin HEAD && pushed=yes
  fi
fi
echo "branch: $branch"
echo "commit: $(git log -1 --format='%h %s')"
echo "pushed: $pushed"
left=$(git status --porcelain)
[ -z "$left" ] || printf 'not in the commit:\n%s\n' "$left"
