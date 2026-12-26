---
name: handover
description: Saves all open work right now, rewrites STATE.md, pushes and stops, so that a new session can continue with /where.
disable-model-invocation: true
effort: low
allowed-tools: Bash(bash ${CLAUDE_SKILL_DIR}/save.sh *) Bash(git restore --staged *) Edit(STATE.md)
---

Stop now. Do not finish the step you were on, and start nothing new. The machine may be
about to shut down, or a usage limit is near: work through these steps in order, with as
few tool calls as they need. The git hooks stay on.

1. **Stop the helpers.** Stop every running subagent and background command with the
   TaskStop tool. Do not wait for them and do not read their results. Remember what each
   was doing for step 2.

2. **Rewrite `STATE.md`** from what this conversation knows. Keep its headings. Keep every
   entry that is still true, such as the pointer `Open findings: <path>, <section>` of a
   running `/work`: the findings themselves are in the review record it names.
   Replace the rest.
   - Top lines: leave `Updated:` and `Branch:` as they are, the script of step 3 sets
     them. The phase is unchanged while `/design-session` or `/grill-me` runs, and
     `work <slug>: build`, `review` or `pr` while `/work` runs: the one of the step that
     was interrupted (its Rules name the phase of each step).
   - `Just done`: the entries that are still true, then what was finished since `STATE.md`
     was last written.
   - `In progress`: the skill with its argument, restated (CLAUDE.md, Git), the step that was
     interrupted and how far it got; what each stopped subagent was doing, and that its
     unfinished work is in the commit `chore(wip): handover` that carries this file; a
     file in `tmp/` that a later step needs, such as the work note and the review record
     of a `/work`, `tmp/work-<slug>.md` and `tmp/review-<branch, each / written as ->.md`
     (git ignores `tmp/`, they stay on this machine).
   - `Next`: the command that resumes the work and the step to continue at, for example
     "`/work` step 4: review round 2".
   - `Open questions for the owner`: each entry that is still open, the owner's steps that
     are still to do, and what was asked and not yet answered.

   Write only what git and GitHub cannot tell a new session, and nothing about what is
   pushed: step 3 pushes after this file is written. Point to briefs, pull requests
   and commits by path, number or id; do not copy their content. No secrets, tokens or
   personal data. Mark what you believe but did not check as "unverified". Files that were
   already changed when this conversation began get one line under `In progress` that names
   them, and nothing under the open questions.

   Unfinished interview: the owner's confirmed answers exist only in this conversation.
   For `/grill-me` and for `/design-session` (its approved decisions and the canvas's
   name), list them under `In progress`, one bullet per answer, also where an existing
   entry lumps several; these bullets and the open questions of an interview may take
   `STATE.md` past its 40 lines.

3. **Save.** Run `bash ${CLAUDE_SKILL_DIR}/save.sh` once. It does the rest in one call: it
   chooses the branch (a new `chore/wip-<date>` where the current one cannot take the
   work), sets `Updated:` and `Branch:` in `STATE.md`, commits everything as
   `chore(wip): handover`, pushes, and prints the branch, the commit and whether it is
   pushed. Run it again only as these two cases say:
   - The secret scan blocks the commit: run `git restore --staged -- <file>` for every
     `File:` line it printed, name these files under `In progress`, then run the script
     with `--staged`. It then commits what is staged and adds nothing but `STATE.md`. The
     file stays in the working tree.
   - Signing fails (`gpg failed to sign the data`): note the unsigned commit under
     `In progress`, then run the script with `--no-gpg-sign`, and with `--staged` too if
     the secret scan blocked a run before.

   When it prints `pushed: no`, do not retry and do not work around it: the work is then
   committed on this machine only. When it stops for another reason, go on to step 4 with
   what it printed.

4. **Report and stop.** From what the script printed, tell the owner only:
   - the branch, the commit, and whether it is pushed;
   - what is not saved in git: a file under `not in the commit:`, a `tmp/` file that the
     next step of the interrupted skill needs, a failed push, a commit that git refused;
   - that another clone needs `git fetch && git switch <branch> && git pull --ff-only`
     before `/where`.

   The last line is the next step (CLAUDE.md, Roles):
   Next: `/where` in a new session

   Then stop: no further tool calls, no summary of the session.

Adapted from the `handoff` skill of mattpocock/skills at commit 5863806dd4e15c63174bee4e7515a4256792ecfa. MIT License, Copyright (c) 2026 Matt Pocock; full notice in `THIRD_PARTY_NOTICES.md`.
