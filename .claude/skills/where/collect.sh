#!/bin/bash
# Prints the facts /where answers from: branch and working tree, pull requests,
# main with its workflow runs, STATE.md.
# It changes no file, branch or commit: its only write is `git fetch`.

# No `set -e`: every section must print even when an earlier one fails.
set -u
if ! root=$(git rev-parse --show-toplevel 2>/dev/null) || ! cd "$root"; then
  echo "not available: not inside a git repository"
  exit 0
fi

# macOS has no timeout(1). An unreachable network stalls gh for 30 seconds and
# git for longer, so network commands are killed after 10.
limited() {
  "$@" &
  local cmd=$!
  ( sleep 10; kill "$cmd" ) >/dev/null 2>&1 &
  local watchdog=$!
  wait "$cmd" 2>/dev/null
  local rc=$?
  kill "$watchdog" 2>/dev/null
  wait "$watchdog" 2>/dev/null
  return "$rc"
}

online=yes
# The fetch refreshes origin/main, so that the facts about main are current.
limited git fetch --quiet origin >/dev/null 2>&1 || online=no
main=origin/main
log_format='  %h %ad %s'

echo "== branch"
branch=$(git branch --show-current 2>/dev/null)
echo "branch: ${branch:-detached HEAD}"
if upstream=$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null); then
  echo "upstream: $upstream (unpushed commits: $(git rev-list --count '@{upstream}..HEAD'), behind: $(git rev-list --count 'HEAD..@{upstream}'))"
else
  echo "upstream: none, this branch was never pushed"
fi
echo "commits not on $main (latest 5 listed): $(git rev-list --count "$main..HEAD" 2>/dev/null)"
git log -5 --date=short --format="$log_format" "$main..HEAD" 2>/dev/null
dirty=$(git status --porcelain 2>/dev/null)
echo "dirty files (first 15 listed): $(printf '%s' "$dirty" | grep -c .)"
[ -n "$dirty" ] && printf '%s\n' "$dirty" | head -n 15

echo "== pull requests"
pr_format='.[] | "  #\(.number) \(.state) \(.headRefName) mergeable: \(.mergeable) checks: \(
  [.statusCheckRollup[] | if .__typename == "StatusContext" then .state
    elif .status == "COMPLETED" then .conclusion else "PENDING" end]
  | if length == 0 then "none"
    elif any(.[]; test("FAIL|ERROR|CANCEL|TIMED_OUT|ACTION_REQUIRED")) then "failing"
    elif any(.[]; test("PENDING|EXPECTED")) then "pending"
    else "passing" end) - \(.title)"'
prs() {
  limited gh pr list --json number,state,title,headRefName,mergeable,statusCheckRollup --jq "$pr_format" "$@" 2>&1
}
if [ "$online" = no ]; then
  echo "not available: git fetch failed or timed out, so the facts about main may be stale too"
elif open=$(prs --state open); then
  echo "open:"
  echo "${open:-  none}"
  if [ -n "$branch" ] && [ "$branch" != main ]; then
    echo "this branch:"
    this=$(prs --state all --head "$branch" --limit 1)
    echo "${this:-  none}"
  fi
else
  open=$(printf '%s' "$open" | head -n 1)
  echo "not available: ${open:-gh timed out}"
fi

echo "== main ($main)"
git log -5 --date=short --format="$log_format" "$main" 2>/dev/null || echo "not available"

echo "== workflow runs on main: the newest of each workflow in its last 100 runs (result at commit, trigger)"
run_format='group_by(.workflowName)[] | max_by(.createdAt) | "  \(.workflowName): \(
  if .status == "completed" then .conclusion else .status end) at \(.headSha[0:7]) (\(.event))"'
if [ "$online" = no ]; then
  echo "not available: git fetch failed or timed out"
elif runs=$(limited gh run list --branch main --limit 100 --json \
  workflowName,status,conclusion,headSha,event,createdAt --jq "$run_format" 2>&1); then
  echo "${runs:-  none}"
else
  echo "not available: $(printf '%s' "${runs:-gh timed out}" | head -n 1)"
fi

echo "== STATE.md"
cat STATE.md 2>/dev/null || echo "not available: no STATE.md"
# Always 0: a failing injected command aborts the skill.
exit 0
