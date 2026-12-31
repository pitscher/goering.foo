#!/bin/bash
# The single quality gate: "tested successfully" means this script exits 0, locally
# and in CI. A pass on a clean working tree writes the HEAD commit id to
# <git dir>/check-passed: the Bash guard wants that stamp before `gh pr create`.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
export ASTRO_TELEMETRY_DISABLED=1 WRANGLER_SEND_METRICS=false

stamp=$(git rev-parse --git-dir)/check-passed
logs=$(mktemp -d)
running=()
# Each background job is a process group of its own, so this reaches what its steps started.
stop_running() {
  trap '' HUP INT TERM
  for i in "${!running[@]}"; do
    kill -TERM -- "-${running[i]}" || true
    wait "${running[i]}" || true
  done 2>/dev/null
  rm -rf "$logs"
}
trap stop_running EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
# Removed first, so a failed or interrupted run never leaves an old stamp behind.
rm -f "$stamp"

step() { # step <name> <command>: the log holds the output of the newest step of its job only
  local name=$1
  shift
  if ! "$@" >"$log" 2>&1; then
    echo "check: $name failed" >>"$log"
    exit 1
  fi
}

beside() { # beside <command>: runs it as a background job
  log=$logs/${#running[@]}
  set -m
  "$@" </dev/null &
  set +m
  running+=($!)
}

shell_files=()
while IFS= read -r -d '' file; do
  # A file that was deleted but not committed yet is still listed.
  if [[ -f $file ]]; then shell_files+=("$file"); fi
done < <(git ls-files -z --cached --others --exclude-standard -- '*.sh' '.githooks/*')

# One after the other: the first two write the same generated files, the last two read the build.
site() {
  step types npm run -s check:types
  step build npm run -s build
  step "inline code" npm run -s check:inline
  step tests npm run -s test
}

# The quick ones first: the first job in this order that fails ends the gate.
beside step shellcheck shellcheck "${shell_files[@]}"
beside step comments scripts/check-comments.sh
beside step "file sizes" scripts/check-sizes.sh
beside step content npm run -s check:content
beside step format npm run -s check:format
beside step "check tests" scripts/test-checks.sh
beside site
beside step "guard tests" scripts/test-guards.sh

for i in "${!running[@]}"; do
  if ! wait "${running[i]}"; then
    cat "$logs/$i" >&2
    exit 1
  fi
  unset "running[i]"
done

if [[ -n $(git status --porcelain) ]]; then
  echo "check: passed, but the working tree is not clean. Commit, then run it again before opening a pull request."
else
  git rev-parse HEAD >"$stamp"
  echo "check: passed at $(git rev-parse --short HEAD)"
fi
