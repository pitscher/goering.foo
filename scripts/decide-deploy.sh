#!/bin/bash
# Decides whether the checked-out commit, the newest of a push to main, is deployed. Prints
# deploy=true or deploy=false for the workflow, and the reason on stderr.
# Usage: decide-deploy.sh <the commit main was on before the push>
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

# site_commits <a> <b>: the commits that only one of the two has and that change the site.
site_commits() {
  git log --oneline "$1...$2" -- . ':!docs/' ':!STATE.md' ':!README.md'
}

pushed=$(site_commits "$1" HEAD)
if [[ -z $pushed ]]; then
  echo "Nothing to deploy: this push touches only docs/, STATE.md or README.md." >&2
  echo "deploy=false"
  exit
fi

echo "This commit is deployed." >&2
echo "deploy=true"
