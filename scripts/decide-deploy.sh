#!/bin/bash
# Decides whether the checked-out commit, the newest of a push to main, is deployed. Prints
# deploy=true or deploy=false for the workflow, and the reason on stderr.
# Usage: decide-deploy.sh <the commit main was on before the push>
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

# site_commits <a> <b>: the commits that only one of the two has and that change the site.
site_commits() {
  git log --oneline "$1...$2" -- . ':!docs/' ':!STATE.md' ':!README.md' \
    ':!CLAUDE.md' ':!.claude/' ':!.githooks/'
}

pushed=$(site_commits "$1" HEAD)
if [[ -z $pushed ]]; then
  echo "Nothing to deploy: this push touches only docs/, STATE.md, README.md, CLAUDE.md, .claude/ or .githooks/." >&2
  echo "deploy=false"
  exit
fi

# Asked of GitHub again: after a rerun, actions/checkout leaves origin/main at the old commit.
git fetch --quiet origin main
newer=$(site_commits HEAD FETCH_HEAD)
if [[ -n $newer ]]; then
  printf 'Nothing to deploy: main has moved on. The site has changed since with:\n%s\n' "$newer" >&2
  echo "deploy=false"
  exit
fi

echo "This commit is deployed." >&2
echo "deploy=true"
