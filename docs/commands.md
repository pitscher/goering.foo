# Working on goering.foo with Claude Code

The one page to read after a break. Start Claude Code in the repository and type `/where`.

## The loop

```text
before the   /design-session         five page and five logo directions on a canvas on claude.ai,
first build       |                  then the sub pages and the effects; you comment and choose.
                  |                  It writes docs/design-brief.md and the masters in docs/design/
             /grill-me tech brief    toolchain, tests, environments and deploy, with facts from
                                     the researcher; the result becomes docs/tech-brief.md

per change   /work <what>            work note, branch, the implementer builds test-first, the
                  |                  gate, one reviewer in at most 3 rounds, pull request, CI
             you test locally        steps in the pull request; if something is off:
                  |                  /work <what you saw>
             you squash and merge    main changes, and CI puts a change of the site on
                  |                  goering.foo
                  |
             /where                  switches to main and pulls; then the next /work

any time     /where                  where things stand and the next command
             /handover               save everything and stop, in a few tool calls
             /grill-me [topic]       test an idea or a decision; nothing is written
```

Every command ends with a `Next:` line: the command to type, or the step that is yours. Typed
again, `/work` and `/design-session` go on at the step that `STATE.md` names.

- `/work` is for every change that is not docs-only, except your own edits of the content files
  on github.com ([`docs/runbooks/`](runbooks/)). Asked for work on the page that the two briefs
  do not both cover, it stops and names the command that fills the gap.
- A change to `docs/`, `STATE.md` or `README.md` alone needs no command: tell Claude, and the
  main session commits it to main (`CLAUDE.md`, Git).
- No command writes `docs/tech-brief.md`: `/grill-me` interviews and writes nothing. When you
  have confirmed its summary, tell Claude to write the brief; it is a docs change. The main
  session writes it under `# Tech brief` and `Confirmed by the owner on <date>.`, one line per
  decision, `- <decision>. Why: <reason>.`, a fact about a tool with the researcher's source,
  rewrites `STATE.md` and commits both to main as `docs: add tech brief`.

## Off the main path

| Situation | What to do |
|---|---|
| Another open pull request, Dependabot's included | A change to it: `gh pr checkout <n>`, then `/work <what>`. Dependabot's has no steps of its own: merge it as [the runbook](runbooks/update-the-dependencies.md) says. |
| You must stop now | `/handover`. To pick up: a new session, `/where`, then the command it names. In another clone, first `git fetch && git switch <branch> && git pull --ff-only`. Git ignores `tmp/`: until the pull request's body carries them, the work note and the review record are on the first machine only. |
| A session ended without `/handover`, or a command stays silent | `claude --continue` reopens the last conversation of this directory. Type the command again: it says when an agent failed or still runs. If it refuses a dirty tree: `/handover`, then the command again. |
| `deploy` or `live` is red after a merge | Open the job's log: `deploy` shows Wrangler's error, `live` names each address and what differs from the build. If Cloudflare was only slow or away, press "Re-run failed jobs"; else `/work <what the log says>`. The same comparison by hand, while `npm start` runs in another terminal: `npm run check:live http://localhost:8787`. |
| You drop a change | Close its pull request if there is one, then run `git switch main && git branch -D <branch> && git push origin --delete <branch>`. Its commits lived on the branch only. |

## Who does what

| Who | Job |
|---|---|
| You | Decide, comment on the canvas, answer what is asked, test locally and merge |
| Main session | Talks to you, runs the commands, writes the docs and `STATE.md`. Writes no page code and no tests. |
| `implementer` | Builds the change of a work note test-first and fixes findings |
| `reviewer` | The one review of a diff, read-only: correctness, what can be deleted, and the checklist in its file |
| `researcher` | Facts from live docs, with quotes |

A point that the work note and the briefs do not settle comes to you in the question picker,
the recommended option first (`CLAUDE.md`, Escalation). Model and effort: the main session's
are in `.claude/settings.json`, an agent's in its file, where you tune it:
`grep -HE '^(model|effort):' .claude/agents/*.md`.

Yours once; `STATE.md` lists what is still to do:

- Squash is the only merge method, the pull request's title and description are the commit
  message, merged branches are deleted. Claude may not run this:
  `gh repo edit --enable-squash-merge --enable-merge-commit=false --enable-rebase-merge=false --squash-merge-commit-message pr-title-description --delete-branch-on-merge`
- The auto-mode rules for this repository in your Claude Code user settings.

## What is enforced by what

| Rule | Enforced by |
|---|---|
| No secret in a commit, a commit message or a push | gitleaks in `.githooks/pre-commit`, `commit-msg` and `pre-push`; CI scans the whole history, for a pull request and on main |
| No attribution lines and no link to a Claude session in commits | `attribution` in `.claude/settings.json` tells Claude not to add them; `.githooks/commit-msg` strips the lines and refuses a message with the link; `.githooks/pre-push` refuses a push whose commit messages carry either, which covers a cherry-pick, a rebase and a commit made while the hooks were not active |
| No attribution or secret in what Claude sends to GitHub with `gh pr`, `gh issue` or `gh api` | `.claude/hooks/guard-bash.sh` reads the command and its `--body-file`. A `--body-file` it cannot read is refused. It does not read the comment of a `close`, text that a command substitution inserts, or a file that `gh api` sends. |
| Commit subjects and pull request titles have the Conventional Commits form (`CLAUDE.md`, Git) | `.githooks/commit-msg` for every commit; `guard-bash.sh` for a title Claude gives with `gh pr create` or `gh pr edit`, where git's own forms (`Merge ...`, `Revert "..."`, `fixup! ...`) do not pass either. A title edited on GitHub is not checked. |
| A push to main touches only `docs/`, `STATE.md`, `README.md` | `.githooks/pre-push`, for a push from a clone. It does not see your commits on github.com, where you may also change the content files (`docs/runbooks/`). |
| The page is formatted, its types and content files are right, no built page holds inline code, and the tests pass | `scripts/check.sh`, on the machine and in CI. No test counts on your words or tools: your edits of `src/content/` turn it red only when a file has a mistake. Not covered: the look and the scripts of the pages, except the date function of `auto` ([`docs/tech-brief.md`](tech-brief.md), Tests and gate). |
| Only a build that passed the gate goes live, and goering.foo serves exactly that build | The jobs `deploy` and `live` in CI, on every push to main that changes the site ([`docs/tech-brief.md`](tech-brief.md), Release) |
| Claude does not switch the git hooks off | `guard-bash.sh` blocks `--no-verify`, `commit -n` and `core.hooksPath` set with `git config` or `-c`. Not blocked: `core.hooksPath` set through an environment variable, and an edited or removed hook file, which shows in the diff and is on the reviewer's checklist. |
| `gh pr create` only after `scripts/check.sh` passed on the current commit with a clean tree | `guard-bash.sh`, by the stamp that `check.sh` writes; CI runs the check for every push to a pull request and to main |
| Merging, tags, releases, deploys, force pushes, triggering workflows, GitHub secrets and repository settings are yours | `guard-bash.sh` for `git`, `gh`, `gh api` and `wrangler` commands; a deny rule in `.claude/settings.json` for `gh pr merge` typed as such. Not blocked: a repository setting changed with `gh api`. In auto mode also the rules in your Claude Code user settings, outside the repository, by any route: they hold once you have added them for this repository (Who does what), and a new machine or config directory has none. |
| Claude does not read or edit `.dev.vars*`, `.env*` and key files | Deny rules in `.claude/settings.json` stop the Read and Edit tools and the file commands Claude Code recognises in Bash, such as `cat`. A `grep -r` or a script is not blocked: the Secrets rule in `CLAUDE.md` covers that. |
| A file starts with a comment of at most 3 lines, and no other comment is longer unless it starts with `LONG: <reason>` | `scripts/check-comments.sh`, run by `check.sh`, for the file types it lists; not JSON, Markdown or the artboards (`*.dc.html`). Whether a comment is needed and true is for the reviewer. |
| `CLAUDE.md`, this page, the skills, agents, hooks and scripts keep to their line limits | `scripts/check-sizes.sh`, run by `check.sh`. The limits are listed there. |
| A review before the pull request, test first, no deviation without you, and the other rules in `CLAUDE.md` | Not enforced: instructions, checked in review. The pull request shows the review rounds (`Reviewed:` lines), your answers (`Owner:` lines) and the Decisions of the build. |

The hooks hold only in a clone where they are active, and the guard is a speed bump, not a
sandbox: it reads a command as text. Hooks and deny rules apply to subagents too.

## Fresh clone

1. Install `git`, `gh` (then run `gh auth login`), `gitleaks`, `jq`, `shellcheck`, Node 26 and
   Claude Code.
2. Start Claude Code in the repository: the session-start hook sets `core.hooksPath` to
   `.githooks`, which activates the git hooks. Without Claude Code, run
   `git config core.hooksPath .githooks`.
3. Run `npm ci`. Run it again when a pull request has changed `package-lock.json`.
4. Run `scripts/check.sh`. It must pass.
5. Run sessions in auto mode (`claude --permission-mode auto`). Its rules: see the table above.
