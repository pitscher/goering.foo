<!-- /work writes tmp/pr-body.md from this file. Keep the headings and their order, fill
     every section and leave these comments out. -->

## What and why
<!-- The work note, verbatim from its line `Request:` on. /work writes the note in exactly
     these lines and writes a lost note again from here. Then what the implementer decided:
     the `Decisions:` lines of the review record, each with its reason, or "Decisions of the
     build: none." -->
Request: <what was asked, restated in neutral words, never quoted>
Goal: <one or two lines: what is different after the merge and why it matters>
Done when:
1. <a check that a test or a step of the local test can show>
Files: <the paths expected to be added or changed, a doc the change makes false included>
Out of scope: <what the request might suggest and this change leaves out>
Owner: <a question the owner answered before the build, and the answer, restated; one line each, no line if there is none>

Decisions of the build:
- <decision> - <reason>

## Review
<!-- The review record, verbatim from its first section on:
     tmp/review-<branch, each / written as ->.md. Write its `## ` headings as `### `, change
     nothing else. A BLOCKING or REMOVE line without a `Fixed:` line is an open finding. -->
<the review record>

## Test locally before you merge
<!-- The steps of the last `Local test:` line in the review record. The implementer writes
     them for someone who does not know the code and remembers nothing: each step is one
     thing to type or to click and what should then be seen. Step 1 is typed in a terminal
     opened in the repository's folder: name no folder of a machine. A change to the look or the
     scripts of a page has its steps here, as no test covers them. The first steps get the
     branch onto the machine and open the page; the last ones leave the branch checked out:
     /work and /where are typed there. When the change shows nothing a person can try, the
     section is one line: "None: <why there is nothing to try by hand>". The closing line
     below stays as it is. -->
1. <one thing to type or to click> -> <what should then be seen>

Something is off: say it with `/work <what you saw>`, typed on this pull request's branch. All fine: merge with "Squash and merge".

## Open points
<!-- What this pull request leaves open: each BLOCKING or REMOVE finding without a `Fixed:`
     line, with the owner's reason; what a report marked unverified; and of STATE.md's
     `## Open questions for the owner` only what must be done before this merge, with the
     step it must come before. "None." if there is nothing. -->
- <what is open, or what you do by hand> - <why it stays open, or before which step>
