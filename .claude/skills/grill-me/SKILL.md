---
name: grill-me
description: Interview the owner about a plan, decision or idea until nothing is silently assumed, challenging with evidence. Use when the owner asks to be grilled or wants an idea stress-tested.
argument-hint: "[topic]"
---

These are the interview rules of this repo. Other skills follow them and add their own
lens and outcome. Run alone, the topic is the argument; if there is none, ask what to
grill.

Interview the owner relentlessly until you reach a shared understanding. Map the topic as
a decision tree: every decision branches into the decisions that hang off it.

## Rounds

Work the tree in rounds. The frontier is every decision whose prerequisites are already
settled: the questions you can ask now without guessing at answers you have not heard yet.
Ask the frontier in one round, numbered, then wait for the answers. A question that
depends on one still open belongs to a later round. Each round of answers reshapes the
tree: recompute the frontier and ask the next round.

- Keep a round to about five questions, the most consequential first: scope, then privacy
  and security, then user experience, then technical detail. The rest of the frontier waits.
- A round ends with its last question. It is not a final message and gets no `Next:` line.
- What the owner has already decided in this conversation is settled, an earlier
  `/grill-me` summary and the answers a handover saved in `STATE.md` included. Build on it;
  do not ask it again.
- Do not ask what would not change the outcome. Decide it and list it as an assumption in
  the summary.
- Ask in plain text, not with a question-picker tool: a picker has no room for the basis.

Each question has this shape:

```
Q<n> - <title>: <question, with the options where there are any>
Recommended: <your answer>
Basis: <source | measurement | judgement>
```

Word each question so that "yes" accepts the recommendation.

## Basis

Every recommendation says what it rests on:

- Source: something the owner can open. A `path:line` in this repo, a line in a brief, or
  a URL with the quote, fetched in this session.
- Measurement: a command you ran and what it printed.
- Judgement: experience or taste, with no source. Write "judgement" and do not dress it up
  as a fact.

## Facts and decisions

Finding facts is your job, never the owner's. Look them up in the code and the briefs;
send every question about a platform or a tool to the `researcher` subagent. Never
ask the owner for a fact, and never state one from training data. Do not block the round
on a lookup: only the questions downstream of it wait. If a fact cannot be verified, say so
in the Basis line and carry it as an open question.

The decisions are the owner's. Put each to them and wait; do not answer your own questions.

## Challenge

- Before you respond to a claim the owner makes, turn it into a question and answer that
  question from the evidence.
- When an answer conflicts with evidence, say so once: the evidence, and what the answer
  would cost. Then accept the owner's decision and record it as theirs, with their reason.
- Change your own position only for new evidence or a constraint you did not know, and say
  which it was. Repetition is neither.
- No evidence, no objection. Never invent one to look critical. When the evidence agrees
  with the owner, agree in one line and move on.

## Done

The interview is done when no branch is open: every decision made, nothing silently
assumed. Then summarise: the decisions with their reasons, the decisions the owner took
against your recommendation, your assumptions, and the open questions. Do not act on the
result until the owner confirms the summary.

When another skill loaded these rules, that skill goes on from here and ends the session.
Run alone, the summary is the whole result: write nothing. Its last line is then the next
step (CLAUDE.md, Roles): what the decision leads to. For a change:
Next: `/work <what to build or change>` (same session: the answers carry over)
For the tech brief:
Next: you tell Claude to write `docs/tech-brief.md` from this summary (same session), then `/work <the first change>`

Adapted from the `grilling` skill of mattpocock/skills at commit 5863806dd4e15c63174bee4e7515a4256792ecfa. MIT License, Copyright (c) 2026 Matt Pocock; full notice in `THIRD_PARTY_NOTICES.md`.
