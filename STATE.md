# State

<!-- The skills rewrite this file as a whole and never append. 40 lines at most; what a
     handover saves of an unfinished interview does not count. Keep the headings and this
     comment. Updated is what `date '+%Y-%m-%d %H:%M'` prints, never a guess. Phase is one
     of: setup, design, tech brief, work <slug>: build | review | pr. -->

Updated: 2026-12-27 01:10 by main session
Phase: work fireworks-auto: review
Branch: feat/fireworks-auto

## Just done

- The fireworks, the shared control, `auto` with its tested date function, both runbooks and both briefs are built: checks 1 to 7 met, the gate green at 98ee000.
- Checks 3 to 6 were walked in headless Chrome only.

## In progress

- Work note: tmp/work-fireworks-auto.md

## Next

- `/work` step 4: review round 1 on fa3dea3..HEAD.

## Open questions for the owner

- The look and the movement of the fireworks and their control were seen only in headless Chrome: your local test before the merge is the check by eye.
- Merged before 31 December, `auto` puts the fireworks on the live page that day, unseen on a real phone, in Firefox and in Safari; `off` in the content file is the way back.
