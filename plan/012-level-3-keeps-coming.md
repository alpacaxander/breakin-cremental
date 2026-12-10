---
id: 012
title: Level 3 keeps bringing in new bricks
status: done
kind: build
---

## Original ask
> Level 3 should continually have new blocks comming into the level like the other levels.

> It should also push the starting chess pattern back a little.

## Intent
Levels 1 and 2 repeat their pattern, so new bricks keep coming into view at the back wall for the whole round. Level 3 (Checkerboard) moves but does not repeat: its 10 × 10 checkerboard steps toward the paddle and nothing comes in behind it. Level 3 should keep bringing in new bricks the way the other two levels do. Its starting checkerboard should also start a little further back, toward the back wall, so it is further from the paddle at the start.

## Done when
- During a level 3 round, new bricks keep coming into view from the back wall for the whole round, continuing the checkerboard pattern.
- At the start of a round the checkerboard starts a little further back than today (today it covers columns 40–79, against the back wall), with part of it waiting past the back wall *(assumed: "back" means away from the paddle)*.
- `docs/design/levels.md` ("Level 3") says level 3 repeats, and "levels 1 and 2 repeat" becomes "all three levels repeat".
- `tests/run.sh test` passes, and screenshots of a level 3 round show the new bricks arriving.
- The bot's phases are re-run for level 3, and Notes say how much a round's pay and clear rate moved against the target of 12,000.

## Decided
- Use the levels' existing repeat mechanism (`repeat` in the level scene) if it can do this.
- The starting checkerboard moves back a little.

## Your call
- Whether repeated columns carry the painted Gold Bricks or only plain bricks.
- How the repeated bricks join level 3's ten move groups.
- How far back the checkerboard starts ("a little").
- Whether the target needs retuning after the bot run. Ticket 013 does the rebalancing, so leave it to that ticket.

## Pointers
- `levels/level_3.tscn` — the Checkerboard scene and its ten `moves`.
- `levels/level_1.tscn`, `levels/level_2.tscn` — levels that use `repeat`.
- `levels/level.gd` — `repeat`; `src/sim/level_move.gd` — `LevelMove`.
- `src/sim/round.gd` — MOVING LEVELS: how steps and repeats play.
- `docs/design/levels.md` — "Moving levels" and "Level 3".
- `tests/run.sh bot phases level=3 skill=all seeds=20` — the phase run.

## Feedback

## Notes
- Level 3 now repeats (`repeat` 8, one checker period) and its checkerboard starts 8 columns back (48–87, two columns of squares waiting off screen); levels.md, the level tests and two new shots (`play_moved_3`, the strip `play_moving_3`) follow. A copied column of squares first comes into view at 8.8 s, then one every 4 s.
- Copies are plain bricks: `Round` strips a painted kind from repeat seeds, so the gold is not copied (the fuzz check already said a copy is a standard brick, and copied gold would have pushed pay up further). Copies join the group of the column they copy (groups 8 and 9, the back two), so the stagger keeps the pattern intact.
- `bot phases level=3 skill=all seeds=20`, before → after, against the target of 12,000: phase 1 pays 1.2k/2.7k/3.5k → 2.1k/4.4k/4.4k (clumsy/average/good), still 0% clears; phase 2 pays ~7.2k → ~11.7–12.3k and clears 0% → 25–50% (2–4 rounds); phase 3 is unchanged (~22–23k, 100%). Retuning is left to ticket 013.
