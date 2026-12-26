#!/bin/bash
# Size check: fails when a file of the AI-dev setup has more lines than its limit, so that
# the setup stays small. The limits have their one home in the table below. A file at its
# limit is tightened elsewhere before it grows.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

failed=0
while IFS= read -r -d '' file; do
  [[ -f $file ]] || continue
  # The first match decides, so test-guards.sh stands before the other scripts. Its limit
  # is higher because it is a table of cases that grows by one line per case.
  case $file in
    CLAUDE.md) limit=60 ;;
    docs/commands.md) limit=170 ;;
    .claude/skills/*/SKILL.md) limit=120 ;;
    .claude/agents/*.md) limit=80 ;;
    scripts/test-guards.sh) limit=250 ;;
    .claude/hooks/* | .githooks/* | scripts/*.sh | .claude/skills/*/*.sh) limit=110 ;;
    *) continue ;;
  esac
  lines=$(($(wc -l <"$file")))
  if [[ $lines -gt $limit ]]; then
    echo "$file: $lines lines, limit $limit" >&2
    failed=1
  fi
done < <(git ls-files -z --cached --others --exclude-standard)

if [[ $failed -ne 0 ]]; then
  echo "check-sizes: each file above is over its line limit. Tighten the file; the limits are in scripts/check-sizes.sh." >&2
  exit 1
fi
