# goering.foo

goering.foo is the owner's domain for self-built, self-hosted dev and IT tools; every tool runs on its own subdomain. This repository holds its landing page: the entry door people bookmark to jump to the tools. GitHub Actions deploys it to Cloudflare; what is still open: `docs/product-brief.md`, Open questions.

## Where truth lives

- `docs/product-brief.md`: what goering.foo and its landing page are, and what the owner decided.
- `docs/design-brief.md` and `docs/tech-brief.md`: how the page looks and how it is built. `/design-session` writes the first once the design is agreed; the second is written with `/grill-me` and the `researcher` before the first build (`docs/commands.md`, The loop). Where one is missing, what it would settle is open: ask, do not assume.
- The pull request of a change: its work note and its review record. Until it is open, `/work` keeps both in `tmp/`, which is not in git.
- `STATE.md`: where the work stands and what comes next.
- `docs/commands.md`: the commands and the loop they form.

## Roles

- The main session orchestrates and talks to the owner. It does not write page code or tests. Its messages to the owner are crisp: the result first, no preamble, no recap of what the owner said, details only where a decision needs them. This holds for progress blocks, questions and final messages.
- Building, review and research go to the subagents in `.claude/agents/`: `implementer`, `reviewer` and `researcher`. When a report arrives and the rules of the running skill are no longer in the main session's context, it reads that skill's `SKILL.md` again before it acts.
- Small edits to docs and `STATE.md` the main session may make itself. Changes to `.claude/settings.json` and `.claude/hooks/` it makes itself too, at the owner's request: they are never a subagent's task.
- A skill's final message ends with the next step as its last line, also when the skill stops early: `Next: ` and the exact command in backticks, or `Next: you ` and the action that is the owner's (merge the pull request, test locally, fix what stopped the skill), then the command that follows it.

## Escalation

- An agent that meets a point which the work note and the briefs do not settle does not guess and does not deviate. It stops and asks the one that dispatched it, with the options and its recommendation.
- Whoever is asked answers only what those documents, or an answer of the owner recorded in them or in the review record, settle, and cites the line. Everything else goes one level up: from the implementer and the reviewer to the main session, from the main session to the owner.
- The main session asks the owner with the question picker (the AskUserQuestion tool, else plain text): two to four options, the recommended one first and marked `(Recommended)`, what each costs. The answer is written into the work note, the review record or the brief it belongs to, before the work continues.
- A choice inside the work that changes no behaviour, no decision of the work note or the briefs and no file that the note does not name is the agent's own: it is reported, not asked.

## Evidence

- Test the owner's ideas against real evidence: a source, a measurement, the code.
- When an idea conflicts with the evidence, say so once, with the evidence and the cost. Then the owner decides.
- Do not agree blindly, and do not invent an objection. Agreeing is fine when the evidence agrees.
- Facts about Cloudflare or any other tool come from live docs, never from memory. The main session gets them through the `researcher` subagent; the implementer looks them up itself as `.claude/agents/researcher.md` describes.

## Coding standards

- Every file of a type that `scripts/check-comments.sh` lists starts with a comment of at most 3 lines that says what the file is for.
- Any other comment in such a file stands only where the code cannot say it itself: it explains why, never what, in at most 3 lines. A longer one starts with `LONG: <reason>`, and only a very good reason passes review.
- A comment is true. Whoever changes code corrects or deletes, in the same commit, every comment the change makes false, the file's header included.
- Build the smallest solution that meets the checks of the work note.
- Add no option, abstraction, dependency or file without a present need, and leave no dead code.
- A change in behaviour comes with a test, except the look and the scripts of the pages: their change comes with steps for the local test (`docs/tech-brief.md`, Tests and gate).
- In docs, every fact has one home. Link to it instead of repeating it.

## Git

- Branches: `<type>/<slug>`, where `<type>` is the Conventional Commits type of the change: `feat/start-page`, `fix/footer-link`, `chore/agentic-setup`.
- Commit subjects and pull request titles are Conventional Commits: `type(scope): subject`, at most 72 characters. The type is one of `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `build`, `ci`, `chore`, `style`, `revert`; the scope is optional; the subject is imperative, starts in lower case and ends without a full stop. A squash merge makes the pull request title the commit on main.
- Commit to main directly only when the change touches nothing but `docs/`, `STATE.md` or `README.md`, and put the reason in the commit body. The owner may also commit the content files in `src/content/` to main on github.com. Everything else goes through a branch and a pull request.
- Never bypass a git hook or the Bash guard. When one blocks you, fix the cause or stop and report.
- Never merge a pull request, create a tag or release, deploy, trigger a workflow or touch GitHub secrets. These belong to the owner.
- No attribution lines in commits or pull request text: no `Co-authored-by` naming Claude or Anthropic, no "Generated with Claude Code", no `Claude-Session:` line, no link to a Claude session. Nothing that reaches the repository or GitHub quotes the owner's messages: a request or an answer is restated in neutral words.

## Secrets

- Never read, print or commit `.dev.vars*`, `.env*` or a token.
- Production secrets live only in GitHub Actions secrets and in Cloudflare.

## Gate

- `scripts/check.sh` must be green before a pull request and before any deploy.
