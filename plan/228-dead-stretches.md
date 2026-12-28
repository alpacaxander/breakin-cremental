---
id: 228
title: Dead stretches in the pacing, and how to alleviate them
status: ready
kind: explore
parent: 288
blocked_by: [296]
---

## Original ask
> Write a /planner ticket to investigate these dead stretches more and how to aleviate them. Mark it as needs input from me

And folded into 288 on "Use your suggestions" (the suggestion: "Dead stretches (228) becomes part of the balance stage").

From the planning session before it: "The genre works hard to avoid stretches with nothing to buy. Level 2's slump (8 copies over a 9-round phase 2) is the kind of thing players notice and quit over."

## Intent
On the new web and the 10 Columns levels, after the balance pass (296), find where the bot's paths go a stretch of rounds buying little or nothing, say why each happens, and propose ways to alleviate them, for the user to pick from. Level 2's phase 2 on the best-value path (8 copies in 9 rounds) was the known case on the old web *(assumed: rechecked on the new one)*. The output needs the user's input before anything is changed.

## Done when
- A report in the ball build gallery (`plan/mockups-ball/r/228-1-*.html`) shows, for each strategy's path, the copies bought each round, with the dead stretches marked, and for each stretch its cause in plain words (for example: nothing on offer is affordable, or what is affordable isn't worth buying).
- The report proposes fixes for each stretch, each with its expected effect on the stretch and on the phases' lengths (design.md, "Progression"), measured where it can be with the bot.
- The ticket ends `needs-input` with the user's choice of fixes as the open question. No balance or web change is committed.

## Decided
- Nothing is changed in the game until the user picks the fixes.

## Your call
- What counts as a dead stretch (copies a round below some line, or rounds with none, over how many rounds).
- Which fixes to try. The planning session's candidates: price ladders set from income growth (copies a level ≈ ln(income growth) ÷ ln(price growth)), stat tiers (+0.5, +5, +50 Damage as separate nodes), and moving a node's first price into the slump's band.
- Whether to measure candidate fixes with the bot or only argue them, and how many seeds.

## Pointers
- `docs/design.md` — "Progression": the phases, their round bands and the "a purchase at least every 2 rounds" rule; "Where it stands": the latest measurements.
- `docs/design/upgrades.md` — "Mechanics by level" (the price bands) and "The list" (prices and growth).
- `src/debug/phases.json` — every strategy's path: `bought` in order and `cuts` at each phase.
- `tests/balance.gd` and `tests/run.sh bot paths` / `bot page` — the bot and how its reports are made.
- `plan/mockups-ball/r/165-1-bot-report.html` — the last report, its look.

## Feedback

## Notes
