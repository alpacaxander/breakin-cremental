---
id: 288
title: The 10-level addition, built in stages
status: ready
kind: group
---

## Original ask
> Plan out the tickets for these in the following stages:
> All non map work.
> Build out the game to just use level 1 pattern 10 times.
> Run balance passes to tune upgrades.
> - Pause here to identify any major issues with the upgrade tree that need resolving for a reasonably balanced first pass.
> Build out all levels.
> Run a pass to determin the new upgrade factor for each level pattern.
> Use the results of the upgrade factor to determine the order, higher impact of upgrades goes later.

On the planner's questions:

> 1. We will rebuild the demo as just the first 3 levels of this full game.
> 2. Always
> 3. you pick
> 4. Scale hp and arena size as we normally do with new levels.
>
> Use your suggestions.

(2 answered "should the Cannon's layout move apply always, or only while Cannon is owned?"; 3 answered 287's four questions; 4 answered "is Columns at its own size with only HP rising what you meant by 'level 1 pattern 10 times'?". The suggestions: a final balance pass on the real levels; each pattern's settings fixed before the factor ranking; 228, 219, 220 and 221 folded in, not duplicated; the pause as its own ticket.)

## Intent
The game grows from 3 levels to 10, with the mechanics mocked up this month: the Black hole, the Cannon, Frag thrown from the ball, and the 10-level upgrade web. It is built in stages, each finished before the next starts:

1. **Everything but the maps** (289 to 294): Frag, the Black hole, the Cannon, the web's new upgrades and the web itself.
2. **Ten levels on level 1's pattern** (295), HP and arena size growing per level as they do today.
3. **Balance** (296, then 228): upgrades tuned to the 10-level pacing table; then the tree's major problems resolved (297) before the levels go in.
4. **All levels** (220, 298): every pattern's density goals and settings, and levels 4 to 10 on their own patterns.
5. **Upgrade factor** (299): how much upgrades count on each pattern, on the new web.
6. **Order** (300): the levels ordered by that factor, higher factor later; then a last balance pass on the real levels (301), and CLAUDE.md brought up to date (302).

From stage 3 on nothing stops for the owner: a ticket that meets a question only the owner could answer decides it, records it in a `### For review` list in its Notes, and goes on. The demo is then rebuilt as this game's first 3 levels *(not ticketed yet)*.

## Decided
- The demo will be rebuilt as the first 3 levels of the full game, so this work changes levels 1 to 3 as well.
- The Cannon's layout move applies always, whether or not Cannon is owned.
- 287's four questions were left to the planner ("you pick"): see 292 and 294.
- Stage 2's levels scale HP and arena size "as we normally do with new levels".
- No stops for the owner: from stage 3 on, each ticket makes the adjustments and decisions it needs itself and records them for the owner's later review, in a `### For review` list in its Notes; the runner keeps going until every ticket is done.
- Levels with a higher upgrade factor go later (211's goal).
- 10 levels, 3 phases each, paced to 229's table; 9 keys, one per first clear of levels 1 to 9 (229 Decided).
- 64 rows is the hard cap on any level, Arena Size included (209, in 211).

## Pointers
- `plan/229-ten-level-web.md`: the web's decisions and pacing table. `plan/211-level-generators.md`: the generator and the factor's purpose.
- `plan/mockups-ball/index.html` and its rounds under `plan/mockups-ball/r/`: every mockup named below. Gallery: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui
- `docs/design.md`, `docs/design/*.md`, `docs/art.md`, `docs/architecture.md`: each build keeps the docs it touches true.

## Feedback

> Middle path

(Answering the planner's choice: no bot runs in 220, 298 and 300; the bot kept for 299's measurement and 301's final balance.)

- "Instead of pausing at phase 3 I want you to have tickets make necessary adjustments and decisions themselves and record them for my later review. Continue working until all these are done." (228, 297 and 299 became build tickets that decide, apply and record; 300 takes 299's order as given; every build from 296 on keeps a For review list; 302 added to bring CLAUDE.md up to date at the end.)
- Planner, under that instruction: added 303 (the physics fuzz failures 294 and 295 found on big levels and with the tiers) before 296, since the balance bot plays those levels. For review.

## Notes
