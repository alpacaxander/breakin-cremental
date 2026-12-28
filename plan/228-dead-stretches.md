---
id: 228
title: Dead stretches in the pacing, and how to alleviate them
status: done
kind: build
parent: 288
blocked_by: [296]
---

## Original ask
> Write a /planner ticket to investigate these dead stretches more and how to aleviate them. Mark it as needs input from me

And folded into 288 on "Use your suggestions" (the suggestion: "Dead stretches (228) becomes part of the balance stage").

Later, replacing "Mark it as needs input from me":

> Instead of pausing at phase 3 I want you to have tickets make necessary adjustments and decisions themselves and record them for my later review. Continue working until all these are done.

From the planning session before it: "The genre works hard to avoid stretches with nothing to buy. Level 2's slump (8 copies over a 9-round phase 2) is the kind of thing players notice and quit over."

## Intent
On the new web and the 10 Columns levels, after the balance pass (296), find where the bot's paths go a stretch of rounds buying little or nothing, say why each happens, and propose ways to alleviate them. Level 2's phase 2 on the best-value path (8 copies in 9 rounds) was the known case on the old web *(assumed: rechecked on the new one)*. Then apply the fixes it judges best, and record each choice for the owner's later review.

## Done when
- A report in the ball build gallery (`plan/mockups-ball/r/228-1-*.html`) shows, for each strategy's path, the copies bought each round, with the dead stretches marked, and for each stretch its cause in plain words (for example: nothing on offer is affordable, or what is affordable isn't worth buying).
- The report proposes fixes for each stretch, each with its expected effect on the stretch and on the phases' lengths (design.md, "Progression"), measured where it can be with the bot.
- The chosen fixes are applied and committed, with the bot's before and after in the report; `tests/run.sh test` and `bot check` pass.
- **For the owner's later review:** append a `### For review` list under `## Notes`, one line per decision you made in the owner's place: what you chose, the other options, and why.

## Decided
- The ticket picks and applies the fixes itself, and records them for the owner's later review (288 Feedback).

## Your call
- What counts as a dead stretch (copies a round below some line, or rounds with none, over how many rounds).
- Which fixes to try and which to apply. The planning session's candidates: price ladders set from income growth (copies a level ≈ ln(income growth) ÷ ln(price growth)), stat tiers (+0.5, +5, +50 Damage as separate nodes), and moving a node's first price into the slump's band.
- Whether to measure candidate fixes with the bot or only argue them, and how many seeds.

## Pointers
- `docs/design.md` — "Progression": the phases, their round bands and the "a purchase at least every 2 rounds" rule; "Where it stands": the latest measurements.
- `docs/design/upgrades.md` — "Mechanics by level" (the price bands) and "The list" (prices and growth).
- `src/debug/phases.json` — every strategy's path: `bought` in order and `cuts` at each phase.
- `tests/balance.gd` and `tests/run.sh bot paths` / `bot page` — the bot and how its reports are made.
- `plan/mockups-ball/r/165-1-bot-report.html` — the last report, its look.

## Feedback

## Notes
- **Found** (296's final presets run; report `plan/mockups-ball/r/228-1-dead-stretches.html`, in the ball build gallery): five kinds of stretch. (1) Level 1, 9 of 11 paths: from about 14 Damage copies a round loses its ball at the same point and pays 227 however hard it hits, and Multiball (450), the gate to the paddle's branch, cost two of those rounds, so the paths bought a useless Damage copy a round for 7 to 46 rounds. (2) Level 1's phase 2 before Combo, in the paths whose strategy puts cheaper or own-category copies first; the boss's bar still moves. (3) Damage and procs first's unmeasured ×5 bias. (4) The proc personalities buying upgrades priced for later levels. (5) The late coin flip: after a big buy a level 8 round pays ~1% of the one before (no single upgrade; a third of the kinds bought flip it back), and the bot falls back only one level, so chain lightning first bought 2 copies in 30 rounds.
- **Changed:** Multiball 450 → 300 (data, upgrades.md, the two test tables), `bot presets` again (`phases.json` recut; design.md's "Where it stands" gets a line). Best value: no dead stretch, level 10 in 71 rounds (77), level 1's phases 7/11/6 (14/8/8); save up 70 (81), cheapest 89 (95); the Damage stretch halved (rounds 6–12, from 6–19) for cheapest, control first and the proc personalities; chain lightning first 131 (104), from (5). `tests/run.sh test` and `bot check` pass.
- **Your call:** a dead stretch is 4+ rounds on one level, none above the level's copies a round in 229's table and together at most half of it a round. Tried with the bot, 11 seeds, best value: Multiball 225 and 300 (~23 min each), then the full presets once; the rest argued in the report (Paddle Speed off the seed sampled; level 1 HP, Combo 500, price ladders from income growth, the tiers, the bot's probes and fallback argued).

### For review
- **Multiball 300** (other options: 225, which did the same on level 1 but showed stretch 5 on best value; leaving 450 and fixing the bot's probes instead): 300 is about one and a half of the flat rounds' pay, so best value buys it on round 6, and its second copy stays at 1,200.
- **Level 1's phase 1 now 7 rounds**, under design.md's 10–20 band (229: 15): the 7 rounds it lost were the dead ones. To get it back with live rounds, raise level 1's HP or the boss's (not done: the round ends on a lost ball, not the bricks, so more HP mostly lowers every round's pay, round 1's included).
- **Paddle Speed stays behind Multiball** although design.md's first-round rule says "Paddle Speed off it (the seed)": sampled, Paddle Speed and Size without Multiball pay no more, and the web is the owner's layout.
- **No bot changes** (other options: best value probing what it could buy after two rounds; category paths weighing their bias by measured worth; the fallback reaching back more than one level, or the mean of a sample rather than its median): each would end a stretch in the bot (3, 5) but move every path's numbers; left for 297, whose all-or-nothing late round is stretch 5's real cause, or the next bot change.
- **Combo stays at 800** (other option 500): its stretch comes from strategies that put cheaper or own-category copies first at any price; best value has none there.
