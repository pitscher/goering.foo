#!/bin/bash
# The single quality gate: "tested successfully" means this script exits 0, locally
# and in CI. A pass on a clean working tree writes the HEAD commit id to
# <git dir>/check-passed: the Bash guard wants that stamp before `gh pr create`.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
export ASTRO_TELEMETRY_DISABLED=1 WRANGLER_SEND_METRICS=false

stamp=$(git rev-parse --git-dir)/check-passed
log=$(mktemp)
trap 'rm -f "$log"' EXIT
# Removed first, so a failed or interrupted run never leaves an old stamp behind.
rm -f "$stamp"

step() {
  local name=$1
  shift
  if ! "$@" >"$log" 2>&1; then
    cat "$log" >&2
    echo "check: $name failed" >&2
    exit 1
  fi
}

shell_files=()
while IFS= read -r -d '' file; do
  # A file that was deleted but not committed yet is still listed.
  if [[ -f $file ]]; then shell_files+=("$file"); fi
done < <(git ls-files -z --cached --others --exclude-standard -- '*.sh' '.githooks/*')

step shellcheck shellcheck "${shell_files[@]}"
step comments scripts/check-comments.sh
step "file sizes" scripts/check-sizes.sh
step "guard tests" scripts/test-guards.sh
step "check tests" scripts/test-checks.sh
step format npm run -s check:format
step types npm run -s check:types
step content npm run -s check:content
step build npm run -s build
step "inline code" npm run -s check:inline
step tests npm run -s test

if [[ -n $(git status --porcelain) ]]; then
  echo "check: passed, but the working tree is not clean. Commit, then run it again before opening a pull request."
else
  git rev-parse HEAD >"$stamp"
  echo "check: passed at $(git rev-parse --short HEAD)"
fi
