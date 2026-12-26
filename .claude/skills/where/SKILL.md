---
name: where
description: Reports where the project stands, what was just done, what is next, and the one command to run next.
disable-model-invocation: true
effort: low
allowed-tools: Bash(bash ${CLAUDE_SKILL_DIR}/collect.sh) Bash(git switch main) Bash(git pull --ff-only)
---

Facts collected just now by `collect.sh` in this skill's directory:

!`bash ${CLAUDE_SKILL_DIR}/collect.sh`

Answer the owner from these facts in at most 15 lines, in this order:

1. **Where we are**: the phase, the work (in phase `work <slug>`), the branch, its pull
   request and check state.
2. **Just done**: the last finished steps, from the commits and `STATE.md`.
3. **What comes next**: what happens next and who does it, the owner or Claude.
4. The last line is the next step (CLAUDE.md, Roles). For a local test it points to the steps
   in the pull request.

Rules:

- Git and GitHub are the truth. Where `STATE.md` disagrees with them, say so in one line
  and go with git.
- Failed run: each line under "workflow runs" is the newest run of one workflow on main, as
  `<workflow>: <result> at <commit> (<trigger>)`. When one ended in anything but `success` or
  `skipped`, say so first, before point 1: the workflow, the result and the commit. A status
  such as `queued` or `in_progress` is no result: that run has not ended. When you answer for
  main and the failed run is at its newest commit, the first line under "main", that is the
  next step: "Next: `/work fix the failing <workflow> run on main`". Any other failed run is
  named first and nothing more.
- Take the next command from `## Next` in `STATE.md`. If the facts show that step is done,
  read the loop in `docs/commands.md` and name the step after it. When that step is a new
  `/work`, the change is the owner's to name: "Next: `/work <what>`".
- This branch's pull request is the line under "this branch"; on main there is none. The
  next three rules hold for it only.
- Open with `checks: passing`, unless `## Next` names a step of `/work` that is still to do:
  the owner tests it locally, then merges. The last line names both ways, "Next: you test
  pull request #<n> locally with the steps in it (Test locally before you merge), then merge
  it with "Squash and merge", then `/where`; a change to it first: `/work <what>`".
- Open with `checks: failing` and no such step still to do in `## Next`: it is not the
  owner's to merge. The last line is "Next: `/work fix the failing checks`".
- Open with `mergeable: CONFLICTING`, whatever its checks say: GitHub cannot merge it. Say so,
  and the next step is `/work merge origin/main into the branch`, not the owner's merge.
  `UNKNOWN` on an open pull request is a fact not available; on a merged or closed one it
  means nothing.
- Another open pull request: name it in point 1 with its check state. It does not change
  the next step: the one of `## Next` in `STATE.md` stays. A change to it is
  `gh pr checkout <n>`, then `/work <what>`.
- A pull request without the section Test locally before you merge (Dependabot's, until a
  `/work` rewrites its description): the owner merges it as
  `docs/runbooks/update-the-dependencies.md` says. For this branch's, the last line names the
  runbook in place of the local test; for another, say so in point 1.
- Merged pull request: when "this branch" shows the pull request as MERGED and no file is
  dirty, say so, run `git switch main && git pull --ff-only` as one command, and answer for
  main. With dirty files, say so and switch nothing.
- On a `chore/wip-*` branch without a pull request: its commits reach main only through a
  pull request. Say so; unless `## Next` names a step of `/work`, the last line is
  "Next: `/work <what the saved change is for>`", typed on this branch.
- A fact marked "not available" is unknown. Say so; do not guess it.
- Apart from the merged case, run no commands and change nothing.
