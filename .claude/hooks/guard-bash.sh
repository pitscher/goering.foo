#!/usr/bin/env bash
# Claude Code PreToolUse hook for the Bash tool: blocks (exit 2, one reason on stderr) what the
# git hooks cannot catch, by the rules G1 to G5 below. A speed bump, not a sandbox: it reads the
# command as text, so a wrapper script gets past it. The pre-push hook and CI are the control.

# No `set -e`: a grep that finds nothing is the normal case here.
set -u
# Match bytes, so an emoji or an odd encoding in the command cannot break a pattern.
export LC_ALL=C
block() { echo "Blocked: $1" >&2; exit 2; }
input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input") || block "guard-bash.sh could not read the hook input."
cd "$(jq -r '.cwd // "."' <<<"$input")" 2>/dev/null || :

# The rules look at one simple command per line, so that words inside a commit message, a grep
# pattern or a heredoc do not trigger them. Heredoc bodies and redirections are dropped, quoted
# text becomes Q (a quoted single word is kept), and the inside of $(...) gets its own line.
segs=$(printf '%s\n' "$cmd" | awk '
  end != "" { t = $0; sub(/^[ \t]+/, "", t); if (t == end) end = ""; next }
  { s = s $0 "\n" }
  match($0, /<<-?[ \t]*["\047\\]?[A-Za-z_][A-Za-z0-9_]*/) && (RSTART == 1 || substr($0, RSTART - 1, 1) != "<") {
    end = substr($0, RSTART, RLENGTH); sub(/.*[^A-Za-z0-9_]/, "", end)
  }
  END {
    gsub(/\\[^\n]/, "", s); gsub(/\\\n/, " ", s)
    while (match(s, /"[^"]*"|\047[^\047]*\047/)) {
      t = substr(s, RSTART + 1, RLENGTH - 2)
      if (t !~ "^[A-Za-z0-9_.,:=/@+~^%{}$?-]+$") t = "Q"
      s = substr(s, 1, RSTART - 1) t substr(s, RSTART + RLENGTH)
    }
    while (match(s, /\$\([^()]*\)/))
      s = substr(s, 1, RSTART - 1) "Q" substr(s, RSTART + RLENGTH) "\n" substr(s, RSTART + 2, RLENGTH - 3)
    gsub(/&?[0-9]*[<>]+&?[ \t]*[^ \t\n;&|()]*/, " ", s)
    gsub(/[;&|()`]+/, "\n", s)
    print s
  }') || block "guard-bash.sh could not parse the command."

has() { grep -Eq -e "$1" <<<"$segs"; }
S='[[:space:]]' W='[^[:space:]]'
# A command may start with variable assignments, a wrapper word or a path. Options may
# sit between a tool and its subcommand (git -C dir push, gh -R owner/repo pr merge).
PRE="^$S*((sudo|command|exec|time|env|if|then|elif|else|while|until|do|!|\\{|[A-Za-z_][A-Za-z0-9_]*=$W*)$S+)*($W*/)?"
OPT="($S+-$W+($S+[^-[:space:]]$W*)?)*"
GIT="${PRE}git${OPT}$S+" GH="${PRE}gh${OPT}$S+"

# G1: git hooks switched off. In a short-flag bundle n counts when it comes before a
# flag that takes a value (-nm, -an), not after one (-uno, -m n).
if has "${PRE}git$S(.*$S)?--no-verify($S|\$)" || has "${GIT}commit$S+(.*$S)?-[^-mFCctuS[:space:]]*n" ||
  grep -Eiq -e "${PRE}git$S.*core\\.hookspath=" \
    -e "${GIT}config$S.*(unset.*core\\.hookspath|core\\.hookspath$S+[^-[:space:]])" <<<"$segs"; then
  block "this switches the git hooks off or reconfigures them (--no-verify, commit -n, core.hooksPath). Fix what the hook reports instead."
fi

# G4: owner-only actions. `git tag` passes only when it lists, wrangler only with --dry-run or
# --help. `gh api`: merge, dispatch, rerun and GraphQL mutations are always blocked; release, ref,
# tag, secret and variable paths pass only with GET, or with no method and no field or input flag.
OWNER_GH="secret|variable|pr$S+merge|run$S+rerun|release$S+(create|new|edit|delete|upload)"
OWNER_GH="$OWNER_GH|workflow$S+(run|enable|disable)|repo$S+(edit|delete|rename|archive)"
FORCE="--force$W*|--mirror|-[a-zA-Z]*f[a-zA-Z]*|\\+$W+"
TAGS="--tags|--follow-tags|tag|$W*refs/tags/$W*|v?[0-9]+\\.[0-9]$W*"
DEPLOY="deploy|rollback|delete|secret|versions$S+upload" API="${GH}api$S+(.*$S)?$W*/"
LIST="-[ln][ln0-9]*|--(list|sort|format|contains|points-at|merged|no-merged)"
if has "${GH}($OWNER_GH)" || has "${GIT}push$S+(.*$S)?($FORCE|$TAGS)($S|\$)" ||
  has "${API}(pulls/$W+/merge|merges|dispatches|rerun)" ||
  { has "${GH}api$S+(.*$S)?graphql($S|\$)" && grep -qi mutation <<<"$cmd"; } ||
  grep -E -e "${API}(releases|git/(refs|tags)|secrets|variables)" <<<"$segs" | grep -Eiv -e "$S(-X|--method)[=[:space:]]*GET($S|\$)" |
  grep -Eq -e "$S(-X|--method|-f|-F|--field|--raw-field|--input)" ||
  grep -E -e "(^|[^[:alnum:]_.-])wrangler(@$W*)?$S+(.*$S)?($DEPLOY)($S|\$)" <<<"$segs" | grep -Evq -e "$S--(dry-run|help)($S|\$)" ||
  grep -E -e "${GIT}tag$S+$W" <<<"$segs" | grep -Evq -e "${S}tag$S+($LIST)($S|=|\$)"; then
  block "owner-only action (merge, tag, release, deploy, force push, workflow run, secret, variable or repo setting). Leave it to the owner."
fi

# G3: a pull request needs a check that passed on exactly this commit. Untracked files
# do not count as dirty: they are not part of the commit, and the PR body file is one.
if has "${GH}pr$S+(create|new)"; then
  stamp=$(cat "$(git rev-parse --git-dir 2>/dev/null)/check-passed" 2>/dev/null)
  if [ -z "$stamp" ] || [ "$stamp" != "$(git rev-parse HEAD 2>/dev/null)" ] ||
    [ -n "$(git status --porcelain --untracked-files=no 2>&1)" ]; then
    block "scripts/check.sh has not passed on this commit with a clean tree. Commit, run scripts/check.sh, then open the pull request."
  fi
fi

# G2: text that goes to GitHub never passes a git hook, so it is checked here.
ATTRIBUTION='co-authored-by:.*(claude|anthropic)|generated with[^[:alnum:]]*claude code|claude-session:|claude\.ai/code/session_'
if has "${GH}(api|(pr|issue)$S+(create|new|edit|comment|review))"; then
  text=$cmd
  while IFS= read -r f; do
    [ -f "$f" ] && text=$text$'\n'$(cat "$f")
  done < <(grep -oE -e '(--body-file|-F)[= ]+[^[:space:]]+' <<<"$cmd" | sed -E -e 's/^(--body-file|-F)[= ]+//' -e "s/[\"']//g")
  grep -oE -e '--body-file[= ]+[^[:space:]]+' <<<"$cmd" | sed -E -e 's/^--body-file[= ]+//' -e "s/[\"']//g" | { while IFS= read -r f; do [ -f "$f" ] || exit 1; done; } ||
    block "the guard cannot read the --body-file of this command. Name a file that exists by a plain path: no variable, tilde, blank or stdin."
  grep -Eiq -e "$ATTRIBUTION" <<<"$text" &&
    block "the gh text or its --body-file carries AI attribution. Remove it and run the command again."
  gitleaks stdin --config "${CLAUDE_PROJECT_DIR:-.}/.gitleaks.toml" --ignore-gitleaks-allow <<<"$text" >/dev/null 2>&1 ||
    block "gitleaks found a secret in the gh text or its --body-file, or could not run. Remove the value and run the command again."
fi

# G5: a squash merge makes the title the commit on main; the commit-msg hook checks it.
if has "${GH}pr$S+(create|new)" || has "${GH}pr$S+edit$S+(.*$S)?(--title|-t)"; then
  title=$(tr '\n' ' ' <<<"$cmd" | grep -oE -e "pr$S+(create|new|edit)$S.*" | grep -oE -e "$S(--title|-t)[=[:space:]]+(\"[^\"]*\"|'[^']*'|$W+)" |
    sed -E -e "s/^$S(--title|-t)[=[:space:]]+//" -e 's/^"(.*)"$/\1/' -e "s/^'(.*)'\$/\\1/" -e q)
  grep -q '[$`\\]' <<<"$title" && block "write the pull request title as plain text in quotes: no variable, command substitution or backslash."
  grep -Eq -e '^(Merge |(Revert|Reapply) "|(fixup|squash|amend)! )' <<<"$title" &&
    block "a pull request title has no exempt form: it becomes the commit on main. Write type(scope): subject; a revert is \"revert: ...\"."
  t=$(mktemp) && trap 'rm -f "$t"' EXIT && printf '%s\n' "$title" >"$t"
  why=$(cd "${CLAUDE_PROJECT_DIR:-.}" && "${0%/*}/../../.githooks/commit-msg" "$t" 2>&1 >/dev/null) ||
    block "the pull request title must stand after --title as plain text and pass the commit-msg hook. $why"
fi
exit 0
