# State

<!-- The skills rewrite this file as a whole and never append. 40 lines at most; what a
     handover saves of an unfinished interview does not count. Keep the headings and this
     comment. Updated is what `date '+%Y-%m-%d %H:%M'` prints, never a guess. Phase is one
     of: setup, design, tech brief, work <slug>: build | review | pr. -->

Updated: 2026-12-27 01:43 by main session
Phase: work fireworks-auto: pr
Branch: main

## Just done

- `fireworks-auto` is merged as c289170 (#3); `ci` is green at that commit: `check`, `deploy` and `live`.
- All five steps of `docs/tech-brief.md`, Order of the work, are built and live at goering.foo; the effects file ships `auto`.
- The docs were checked against the code and GitHub and corrected where they were behind.

## In progress

Nothing.

## Next

- `/work <what>`: you name the next change.

## Open questions for the owner

- Under `auto` the fireworks show on the live page on 31 December and 1 January, unseen on a real phone, in Firefox and in Safari; the snow shows now. `off` in the content file is the way back (`docs/runbooks/switch-the-effects.md`).
- The runbook for undoing a release is not written (`docs/tech-brief.md`, Content and runbooks).
- `CLAUDE.md` is behind in three lines and changes only through a pull request: line 3 points to the product brief's empty open questions, line 8 speaks of the briefs as still to be written, line 41 leaves out the test of the date function of `auto`.
- The other open points: `docs/tech-brief.md`, Open questions and risks.
