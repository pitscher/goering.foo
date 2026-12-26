---
name: work
description: Make one change that is not docs-only, from the request to its pull request. Write the work note, branch, implement, check, review, open the pull request, watch CI. Run again, it continues where it stopped.
argument-hint: "<what to build or change>"
disable-model-invocation: true
---

The owner's request: $ARGUMENTS

You orchestrate. You never write page code or tests and never read source, diffs or test
output: subagents do that and report in a few lines. Command output goes to files in `tmp/`
(`mkdir -p tmp`); you read only the verdict.

## Rules

- Subagents run in the background, one at a time, a fresh one for every dispatch. After a
  dispatch, end your turn with one line saying what is running; continue when the report
  arrives in a later turn. A report without its agent's final-message shape is no report:
  dispatch a fresh agent for the same step once, then stop and tell the owner. Stop and tell
  the owner too when an agent failed, was denied a tool or still runs while `/work` is typed again.
- After every report, tell the owner in at most 6 lines what it settled (checks met, gate
  verdict, the implementer's decisions, review verdict with counts) and go on without waiting.
- Briefs carry pointers, never content; more than about ten lines go into a `tmp/` file.
- `tmp/work-<slug>.md` is the work note, `tmp/review-<branch, each / written as ->.md` the review
  record: what the owner asks or answers stands there restated, never quoted (CLAUDE.md, Git).
  Git ignores both; the pull request's body keeps a copy: write a lost file again from it.
- STATE.md is your memory and the resume point. After every subagent report, rewrite it in its
  format and commit it: `git add STATE.md && git commit -m "chore: update work state"`.
  Phase: `work <slug>: build` in steps 2-3, `review` in 4, `pr` in 5. Just done: checks met so
  far; each review round with verdict and counts. In progress: only `Work note: <path>`,
  `Open findings: <path>, <section>` and a question the owner must answer. Next: the step to
  continue at, e.g. `/work step 4: review round 2 on abc1234..HEAD`. Open questions for the
  owner: keep what is still open, the owner's own steps included.
- Questions: an implementer's `Questions:` line, a QUESTION line of the reviewer. Answer with
  the line that settles it, else ask the owner with the picker (CLAUDE.md, Escalation). The
  owner's answer goes into the note where it changes a check, and into the record as
  `Owner: <question and answer>`. Send the implementer `Answer: <the answer>. Continue.` with
  SendMessage (`to`: the id its dispatch returned); failing that, a fresh agent gets it in its brief.

## 1. Start

Run this, then continue at the first line that applies:
`git branch --show-current; git status --porcelain | head -5; gh pr view --json state,url,number 2>/dev/null || echo "no PR"`
- Dirty tree: stop with Next: `/handover`, then `/work <the request>`.
- STATE.md's Next names a step of `/work` and its `Branch:` is this branch: that step. A request
  that comes while Next names step 5 is a new one: the open pull request's line.
- Work on the page that `docs/design-brief.md` and `docs/tech-brief.md` do not both cover: stop
  with Next: `/design-session` for the look, or `/grill-me tech brief` for the build.
- The branch has an `OPEN` pull request, Dependabot's included: the change request of step 2.
- `main`, or a branch whose pull request is `MERGED` or `CLOSED`: step 2, after
  `git switch main && git pull --ff-only` as one command; if that fails, stop and say why.
- Any other branch: the work goes on there, under its name. Step 2.

## 2. Work note and branch

Write `tmp/work-<slug>.md`, the slug two to four words: the title `# Work: <type>/<slug>`, then
the lines that `templates/pr-body.md` in this skill's directory shows under What and why, with
three to seven checks. More is more than one change: ask the owner which part comes first.
`<type>` is the change's Conventional Commits type (CLAUDE.md, Git). Read only the briefs'
sections on the area and `git ls-files`; a fact about a tool comes from the `researcher`. What
the request, the briefs and `CLAUDE.md` do not settle goes to the owner first (CLAUDE.md,
Escalation), and the answer into the note as `Owner: <question and answer>`. Show the owner the
goal and the checks, and go on without waiting: on main run `git switch -c <type>/<slug>`, then
start the record with `# Review: <branch>` and `## Build - <YYYY-MM-DD>` and commit STATE.md.

A change request on an open pull request: change the checks it affects to what the request means; a
branch without a note, such as Dependabot's, gets one. Append `## Change request <n> - <YYYY-MM-DD>`
to the record and per request `BLOCKING owner: <it, restated>`. Commit STATE.md; step 3, second brief.

## 3. Implement and check

Dispatch `implementer` and end the turn. The brief is `Work note: tmp/work-<slug>.md.` and one
of `Build it.`, `Fix exactly the open findings in <review record>.` and
`scripts/check.sh fails on HEAD, log: tmp/check.log. Fix only that.`

When it reports, append its `Decisions:` and `Local test:` lines to the last section of the
record, and after a fix one line per finding: `Fixed: <file:line> in <commit id>` or
`Not fixed: <file:line> - <why>`. Run this, then update and commit STATE.md:
`if scripts/check.sh > tmp/check.log 2>&1; then echo GREEN; else echo RED; fi; tail -1 tmp/check.log`
- Its `Questions:` line is not `none`: the Questions rule, then this step at its next report.
- A dirty tree (`git status --porcelain`), RED, or a check `not met`: dispatch `implementer`
  again with what is missing. Answers and dispatches: two at most, then stop and tell the owner.
- Clean, GREEN and nothing `not met`: step 4.

## 4. Review, at most 3 rounds

Dispatch `reviewer`, end the turn:
`Round <n> of 3. Work note: tmp/work-<slug>.md. Diff range: <base>..HEAD. Review record: <path>. Commits that touch only STATE.md are bookkeeping.`
`<n>` starts at 1 for the build and again for each change request and CI failure. `<base>` is
the head in the last `Reviewed:` line of the record, else `git merge-base origin/main HEAD`: the
range then holds every commit since the last review, a `chore(wip): handover` commit included.

Append its report to the record, verbatim, under `## Round <n> - <range> at <short head>`.
- QUESTION lines: the Questions rule; a change the answer asks for is added as `BLOCKING owner:`.
- No BLOCKING and no REMOVE line: the verdict is PASS, step 5. Else it is FINDINGS: in round 1
  or 2 step 3 with the second brief, then the next round.
- FINDINGS in round 3: with only REMOVE left, step 5. Else the owner chooses in the picker: one
  more fix with its round, then step 5; the pull request with the finding listed as open and
  the owner's reason as an `Owner:` line; or stop.

## 5. Pull request and CI

1. STATE.md: Phase `work <slug>: pr`; keep In progress; Next is the `Next:` line below, which
   stays true after the merge. Commit. After the push, commit only a fix: every push restarts CI.
2. Run the check of step 3: the Bash guard refuses `gh pr create` unless it passed on HEAD with
   a clean tree. Write `tmp/pr-body.md` from `templates/pr-body.md`.
3. `git push -u origin HEAD`, then `gh pr create --title "<type>: <subject>" --body-file tmp/pr-body.md`:
   the title becomes the commit subject on main (CLAUDE.md, Git). With an open pull request
   instead: `git push`, then `gh pr edit --body-file tmp/pr-body.md`.
4. Watch CI: run this in the background and end the turn; when it ends, read
   `grep -w fail tmp/ci.log; tail -2 tmp/ci.log`:
   `gh pr checks --watch --fail-fast > tmp/ci.log 2>&1; echo "exit=$?" >> tmp/ci.log`
   - `no checks reported`: run it again with `sleep 20;` in front, 3 times at most, then stop.
   - `exit=0` and no `fail` line (a cancelled check has one, yet gh exits 0): only now tell the
     owner, in at most 6 lines: CI is green, the review rounds, the findings still open in the
     record, what STATE.md lists as open for the owner. Never merge: the owner does. Last:
     Next: you test locally (steps: <PR url>), merge, then `/where`; a change first: `/work <what>`
   - Anything else: append to the record `## CI failure <n> - <YYYY-MM-DD>` and, from the `fail`
     line, `BLOCKING ci: <failed check> - <run link>; log: gh run view <run-id> --log-failed`.
     Update STATE.md, then steps 3 to 5 with the second brief, at most twice, then stop and say so.
