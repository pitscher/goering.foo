# State

<!-- The skills rewrite this file as a whole and never append. 40 lines at most; what a
     handover saves of an unfinished interview does not count. Keep the headings and this
     comment. Updated is what `date '+%Y-%m-%d %H:%M'` prints, never a guess. Phase is one
     of: setup, design, tech brief, work <slug>: build | review | pr. -->

Updated: 2026-12-27 01:12 by main session
Phase: work fireworks-auto: pr
Branch: feat/fireworks-auto

## Just done

- The fireworks, the shared control, `auto` with its tested date function, both runbooks and both briefs are built: checks 1 to 7 met, the gate green.
- Review round 1 on fa3dea3..HEAD: PASS, 0 BLOCKING, 0 REMOVE, 0 QUESTION, 1 NOTE.

## In progress

- Work note: tmp/work-fireworks-auto.md

## Next

- You test locally (steps: the pull request of `feat/fireworks-auto`), merge, then `/where`; a change first: `/work <what>`.

## Open questions for the owner

- The look and the movement of the fireworks and their control were seen only in headless Chrome: your local test before the merge is the check by eye.
- Merged before 31 December, `auto` puts the fireworks on the live page that day, unseen on a real phone, in Firefox and in Safari; `off` in the content file is the way back.
