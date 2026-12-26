#!/bin/bash
# Tests for .claude/hooks/guard-bash.sh, .githooks/commit-msg, .githooks/pre-push,
# scripts/check-sizes.sh and .claude/skills/handover/save.sh. Everything runs in a temporary
# git repository with its own bare remote, without network. Needs jq and gitleaks.
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
guard=$root/.claude/hooks/guard-bash.sh hook=$root/.githooks/commit-msg
tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT
cd "$tmp" || exit 1
# Nothing here may reach the real repository or the user's git configuration.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null CLAUDE_PROJECT_DIR=$tmp
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
# The fake token is built at run time, so that no scan finds a secret in this file.
tok="cfut_$(printf 'aB3%.0s' 1 2 3 4 5 6 7 8 9 10 11 12)" robot=$'\360\237\244\226'
cp "$root/.gitleaks.toml" . && git init -q . && echo one >file.txt && git add file.txt && git commit -qm init || exit 1
printf 'Summary\n\nTests: scripts/check.sh green\n' >clean.md
printf 'Summary\n\n%s Generated with [Claude Code](https://claude.com/claude-code)\n' "$robot" >attr.md
pass=0 fail=0
expect() { if [ "$1" = "$2" ]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL (want $1, got $2): $3"; fi; }
guard_cases() { # reads lines of "<expected exit code> <command>"
  local want cmd
  while read -r want cmd; do
    printf '%b' "$cmd" | jq -Rs --arg cwd "$tmp" '{tool_name: "Bash", tool_input: {command: .}, cwd: $cwd}' | "$guard" >/dev/null 2>&1
    expect "$want" $? "guard: $cmd"
  done
}
strip_case() { # strip_case <commit message> <text the hook must leave>
  printf '%b' "$1" >msg && printf '%b' "$2" >want && "$hook" msg >/dev/null 2>&1 && cmp -s msg want
  expect 0 $? "commit-msg strip: $1"
}
subject_cases() { # reads lines of "<expected exit code> <commit message>"
  local want msg
  while read -r want msg; do
    printf '%b\n' "$msg" >msg; "$hook" msg >/dev/null 2>&1
    expect "$want" $? "commit-msg subject: $msg"
  done
}

# G1 (git hooks switched off) and G4 (owner-only actions), plus commands the skills and
# docs/commands.md give.
guard_cases <<'EOF'
2 git commit --no-verify -m x
2 git commit -n -m x
2 git commit -anm x
2 git commit -m x -n
2 git -c core.hooksPath=/dev/null commit -m x
2 git config core.hooksPath /dev/null
2 git config --unset core.hooksPath
0 git config --get core.hooksPath
0 git commit -am "feat: x"
0 git commit --no-gpg-sign -m "chore(wip): handover"
0 bash .claude/skills/handover/save.sh --staged --no-gpg-sign
0 git commit -m "docs: never use --no-verify, commit -n, git push --force or gh pr merge"
0 git commit -m "$(cat <<'MSG'\nfix: guard\n\nBlocks git commit -n, git tag v1 and wrangler deploy.\nMSG\n)"
0 git add -A docs STATE.md\ngit commit -m "docs: add design brief" \\\n  -m "Direct to main: docs and state only."\ngit push origin main
0 git log -n 5 && git commit -m x
2 gh pr merge 12 --squash
2 gh -R o/r release new v1.0.0
2 gh release create v1.0.0 --generate-notes
2 gh workflow run deploy.yml
2 gh run rerun 123
2 gh secret set CF_TOKEN
2 gh variable set X --body y
2 gh repo edit --visibility public
0 gh pr checks --watch --fail-fast > tmp/ci.log 2>&1; echo "exit=$?" >> tmp/ci.log
0 gh run view 123 --log-failed
2 gh api -X PUT repos/o/r/pulls/12/merge
2 gh api repos/o/r/merges -f base=main -f head=topic
2 gh api graphql -f query='mutation{mergePullRequest(input:{pullRequestId:"x"}){clientMutationId}}'
0 gh api graphql -f query='query{viewer{login}}'
2 gh api -X PUT "repos/o/r/pulls/$PR/merge"
2 gh api "repos/{owner}/{repo}/pulls/12/merge" --method PUT -f merge_method=squash
2 gh api repos/o/r/actions/workflows/ci.yml/dispatches -f ref=main
2 gh api --method POST repos/o/r/actions/runs/123/rerun-failed-jobs
2 gh api repos/o/r/releases -f tag_name=v1.0.0
2 gh api -X DELETE repos/o/r/releases/42
2 gh api repos/{owner}/{repo}/git/refs -f ref=refs/tags/v1.0.0 -f sha=abc123
2 gh api --method=PATCH repos/o/r/git/refs/heads/main -f sha=abc123 -F force=true
2 gh api repos/o/r/git/tags -f tag=v1.0.0 -f object=abc123 -f type=commit
2 gh api -XPUT repos/o/r/actions/secrets/CF_TOKEN --input body.json
2 gh api repos/o/r/actions/variables -F name=X -F value=y
0 gh api --paginate "repos/{owner}/{repo}/pulls/comments"
0 gh api repos/{owner}/{repo}/pulls/12/comments --paginate
0 gh api repos/o/r/pulls/12 --jq .merged
0 gh api repos/o/r/releases/latest --jq .tag_name
0 gh api -X GET repos/o/r/releases -f per_page=5
0 gh api repos/o/r/git/refs/tags && gh api repos/o/r/actions/variables
2 git tag v1.0.0
2 git push origin v1.0.0
2 git push --tags
2 git push -f origin HEAD
2 git push --force-with-lease origin HEAD
2 git push origin +HEAD:main
0 git tag --list "v*"
0 git switch -c feat/start-page && git push -u origin HEAD
2 wrangler deploy
2 npm exec wrangler deploy --env dev --dry-run=false
2 npx wrangler versions upload
2 ./node_modules/.bin/wrangler rollback
2 wrangler secret put API_KEY
2 wrangler delete
0 wrangler dev && npm exec wrangler deploy --dry-run --outdir dist
0 npx wrangler deploy --help
2 npx wrangler deploy --env dev --helpful
0 grep -rn "wrangler deploy" .github/
0 if scripts/check.sh > tmp/check.log 2>&1; then echo GREEN; else echo RED; fi; tail -1 tmp/check.log\ngrep -w fail tmp/ci.log; tail -2 tmp/ci.log
0 grep -HE '^(model|effort):' .claude/agents/*.md
EOF

# G3 (check stamp) and G2 (attribution or a secret in text that goes to GitHub).
pr='gh pr create --title "feat: t" --body-file clean.md'
guard_cases <<<"2 $pr" # no stamp yet
git rev-parse HEAD >.git/check-passed
guard_cases <<EOF
0 $pr
0 gh pr create --title "feat: t" --body "Co-authored-by: Jane Doe <jane@example.invalid>"
2 gh pr create --title "feat: t" --body "Generated with Claude Code"
2 gh pr create --title "feat: t" --body-file attr.md
2 gh issue new --title t -F attr.md
2 gh pr edit 3 --body "Co-Authored-By: Claude <noreply@anthropic.com>"
2 gh pr comment 3 --body "Claude-Session: https://claude.ai/code/session_01ABC"
2 gh issue comment 3 --body "see $tok"
2 gh api repos/o/r/issues/1/comments -f body="token $tok"
2 gh pr create --title "feat: t" --body-file ~/pr-body.md
2 cat attr.md | gh pr create --title "feat: t" --body-file -
EOF
# G5 (pull request title): a new pull request needs a conventional title that the guard can
# read, `gh pr edit` only when it sets one. An issue title is free.
guard_cases <<'EOF'
2 gh pr create --body-file clean.md
2 gh pr create --title "Add the start page" --body-file clean.md
2 gh pr create --title "feat: $SUBJECT" --body-file clean.md
2 gh pr new -t "$(cat tmp/title.txt)" --body-file clean.md
0 gh pr new -t 'fix(footer): keep the link' --body-file clean.md
0 git push -u origin HEAD && gh pr create \\\n  --title "feat: start page" \\\n  --body-file clean.md
2 gh pr edit 3 --title "Update the title."
2 gh pr edit 3 -t"Bad title"
0 gh pr edit 3 --title="docs: explain the loop"
0 gh pr edit 3 --add-label bug
0 gh issue create --title "Footer loses the link" --body x
2 gh pr create --title "fixup! feat: start page" --body-file clean.md
2 gh pr edit 3 --title 'Revert "feat: add x"'
EOF
echo two >>file.txt && guard_cases <<<"2 $pr" # a tracked file is modified
git commit -qam two && guard_cases <<<"2 ${pr/create/new}" # the stamp is older than HEAD
printf 'not json' | "$guard" >/dev/null 2>&1; expect 2 $? "guard: invalid hook input"

# commit-msg: attribution goes, blank lines next to it and at the end may go with it, and
# every line with text stays byte for byte.
ai='Co-Authored-By: Claude <noreply@anthropic.com>' jane='Co-authored-by: Jane Doe <jane@example.invalid>'
strip_case "feat: add x\n\nBody\n\n$robot Generated with [Claude Code](https://claude.com/claude-code)\n\n$ai\n" 'feat: add x\n\nBody\n'
strip_case "feat: add x\n\n$jane\n$ai\nClaude-Session: https://claude.ai/code/session_01ABC\n" "feat: add x\n\n$jane\n"
strip_case 'feat: add x\n\nco-authored-by: Some Model <noreply@anthropic.com>\n' 'feat: add x\n'
strip_case 'feat: add x\n\nGenerated with Claude Code\n\nMore body\n' 'feat: add x\n\nMore body\n'
for same in 'fix: footer' "docs: subject  \n\n\tbody  \n\n\n\n$jane\r\n" 'docs: explain\n\nGenerated with Claude Code tooling in mind.\nProse about Claude-Session: stays.\n'; do
  strip_case "$same" "$same"
done
printf 'feat: add x\n\ntoken %s\n' "$tok" >msg && "$hook" msg >/dev/null 2>&1; expect 1 $? "commit-msg: secret in the message"

# commit-msg: the subject check. $long makes subjects of 72 and of 73 characters.
long=$(printf '%066d' 0)
subject_cases <<EOF
0 feat: add x
0 chore(wip): handover
0 Merge branch 'main' into feat/start-page
0 Revert "feat: add x"
0 fixup! feat: add x
0 \n# A comment.\nfeat: $long\n\nThe body may end with a full stop.
1 Add x
1 Merge the two guards
1 Revert to the old look
1 wip: handover
1 feat: Add x
1 feat: add x.
1 feat: add x.\r
1 feat:add x
1 feat: ${long}0
1 feat: add x\n\nhttps://claude.ai/code/session_01ABC
1 feat: add x (claude.ai/code/session_01ABC)
EOF

# check-sizes.sh: a file may be as long as its limit, not longer.
seq 61 >CLAUDE.md; "$root/scripts/check-sizes.sh" >/dev/null 2>&1; expect 1 $? "check-sizes: file over its limit"
seq 60 >CLAUDE.md; "$root/scripts/check-sizes.sh" >/dev/null 2>&1; expect 0 $? "check-sizes: file at its limit"

# pre-push: main takes only docs/, STATE.md and README.md; a branch takes anything.
# The bare remote lives inside .git, where it is never an untracked file. Its main is
# created without the hook, as the hook refuses a push that creates main with other files.
git init -q --bare .git/remote.git && git remote add origin .git/remote.git && git push -q origin HEAD:refs/heads/main || exit 1
push() { # push <branch on the remote> <expected exit code> <case name>
  git -c core.hooksPath="$root/.githooks" push -q origin "HEAD:refs/heads/$1" >/dev/null 2>&1
  expect "$2" $? "pre-push: $3"
}
mkdir docs specs scripts && echo notes >docs/a.md && git add docs && git commit -qm docs || exit 1
push main 0 "docs-only push to main"
echo state >STATE.md && echo readme >README.md && git add STATE.md README.md && git commit -qm state || exit 1
push main 0 "push to main with STATE.md and README.md"
echo spec >specs/a.md && git add specs && git commit -qm spec || exit 1
push main 1 "push to main that touches specs/"
git rm -qr specs && git commit -qm "no spec" && echo 'echo hi' >scripts/a.sh && git add scripts && git commit -qm script || exit 1
push main 1 "push to main that touches scripts/"
push feat/start-page 0 "branch push"
git commit -q --allow-empty -m "feat: x" -m "Claude-Session: https://claude.ai/code/session_01ABC" || exit 1
push feat/attribution 1 "branch push with a Claude-Session trailer in a commit message"; git reset -q --hard HEAD~1 || exit 1

# save.sh: main starts level with the remote, the git hooks are on as in a real checkout, and
# a fake `date` makes the stamp and the name of the wip branch the same in every run.
printf 'Updated: never\nPhase: setup\nBranch: none\n' >STATE.md
git add -A && git commit -qm rest && git branch -M main && git push -q origin main || exit 1
mkdir .git/bin && printf '#!/bin/sh\necho "2026-01-02 03:04"\n' >.git/bin/date && chmod +x .git/bin/date || exit 1
git config core.hooksPath "$root/.githooks"
save() { PATH=$tmp/.git/bin:$PATH bash "$root/.claude/skills/handover/save.sh" "$@" >.git/save.out 2>&1; }
remote() { git --git-dir=.git/remote.git rev-parse -q --verify "refs/heads/$1"; }
# A branch: one commit, pushed, STATE.md stamped. A second run has nothing to commit.
git switch -qc feat/save && echo x >>file.txt && n=$(git rev-list --count HEAD)
save; expect 0 $? "save: a changed file on a branch"
expect "$((n + 1)) chore(wip): handover" "$(git rev-list --count HEAD) $(git log -1 --format=%s)" "save: exactly one commit, the handover"
expect "$(git rev-parse HEAD)" "$(remote feat/save)" "save: the branch is pushed"
expect "$(printf 'Updated: 2026-01-02 03:04 by handover\nPhase: setup\nBranch: feat/save')" "$(cat STATE.md)" "save: Updated and Branch are stamped"
save; expect "0 $((n + 1))" "$? $(git rev-list --count HEAD)" "save: nothing to commit"
# Main with a path it does not take: a wip branch is pushed, main gets no commit and no push.
git switch -q main && echo y >>file.txt && m=$(remote main)
save; expect "0 chore/wip-2026-01-02" "$? $(git branch --show-current)" "save: a code change on main ends on a wip branch"
expect "$(git rev-parse HEAD) $m $m" "$(remote chore/wip-2026-01-02) $(remote main) $(git rev-parse main)" "save: the wip branch is pushed, main is untouched"
git switch -q main && mkdir specs && echo z >specs/a.md && save
expect "chore/wip-2026-01-02-2 chore(wip): handover" "$(git branch --show-current) $(git log -1 --format=%s)" "save: specs/ on main goes to a wip branch too, and a taken wip name gets -2"
# Main with a docs change only: it stays on main and pushes it.
git switch -q main && echo n >>docs/a.md
save; expect "0 main Direct to main: docs and state only." "$? $(git branch --show-current) $(git log -1 --format=%b)" "save: a docs change stays on main"
expect "$(git rev-parse HEAD)" "$(remote main)" "save: main is pushed"
# Main refuses the push because an earlier commit holds code: the work moves to a wip branch.
echo s >>file.txt && git commit -qam "chore: stray" && m=$(remote main)
save; expect "0 chore/wip-2026-01-02-3 chore(wip): handover state" "$? $(git branch --show-current) $(git log -1 --format=%s)" "save: a push that main refuses moves to a wip branch"
expect "$(git rev-parse HEAD) $m $m" "$(remote chore/wip-2026-01-02-3) $(remote main) $(git rev-parse main)" "save: that wip branch is pushed, main is not, local main is back at the remote's"
git switch -q --detach && echo d >>docs/a.md && save; expect chore/wip-2026-01-02-4 "$(git branch --show-current)" "save: no branch gets a wip branch"
# A refused commit exits 1; the two arguments are what the skill runs after it.
git switch -q feat/save && echo "$tok" >leak.txt && echo k >>file.txt
save; expect 1 $? "save: a commit that the secret scan refuses"
git restore --staged -- leak.txt && save --staged; expect "0 ?? leak.txt" "$? $(git status --porcelain)" "save --staged: commits the rest, leaves the file out"
rm leak.txt && git config commit.gpgsign true && git config gpg.program false && echo g >>file.txt
save; expect 1 $? "save: a commit that cannot be signed"
save --no-gpg-sign; expect "0 " "$? $(git status --porcelain)" "save --no-gpg-sign: the commit is made unsigned"
# A push that fails on another branch is reported and the branch stays.
git remote set-url origin .git/none.git && echo p >>file.txt
save --no-gpg-sign; expect "0 feat/save pushed: no" "$? $(git branch --show-current) $(grep -o '^pushed: no' .git/save.out)" "save: a failed push on a branch is reported"
echo "test-guards: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
