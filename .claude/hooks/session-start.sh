#!/usr/bin/env bash
# Claude Code SessionStart hook: points git at the hooks in .githooks, warns when gitleaks is
# missing and prints STATE.md into Claude's context, so every session knows where the project
# stands. It never fails the session: every path ends in exit 0.

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0

if [ "$(git config --get core.hooksPath 2>/dev/null)" != ".githooks" ]; then
  git config core.hooksPath .githooks 2>/dev/null ||
    echo "Warning: could not set core.hooksPath to .githooks. The git hooks are not active."
fi
command -v gitleaks >/dev/null 2>&1 ||
  echo "Warning: gitleaks is not installed. The git hooks refuse every commit and push without it. See docs/commands.md."
[ -f STATE.md ] && cat STATE.md
exit 0
