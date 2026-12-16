---
id: 103
title: The boss throws bricks that match its level
status: done
kind: build
parent: 078
blocked_by: [102]
---

## Original ask
> For the boss throwing bricks we should make it match the level somehow instead of a repeated pattern, what do you suggest?

> Add a ticket for boss spawning bricks and mark it ready.

## Intent
Once the field in front of the boss is cleared, the fight goes slack: long trips with nothing to hit on the way. The boss throws bricks in front of itself, so the ball has bricks to hit again and the combo and the procs keep working through the fight. The throws match the boss's level rather than repeating one pattern.

## Done when
- During the boss fight the boss puts bricks on the field, as `docs/` says, and they match its level: each of the three levels' throws look like that level.
- A test checks the throws can't end a round on their own (none lands on or past the loss line) and can't make stalling the boss the best way to earn coins.
- `docs/design/levels.md` ("The boss"), `docs/art.md` (how a throw looks arriving) and `docs/design/overview.md` (coins, if thrown bricks pay) say this.
- The standing rules in 078 hold.

## Decided
- See 078.
- The throws match the level, not one repeated pattern.

## Your call
- How the throws match the level. The planner's suggestion, which the user did not reject: each throw is the next few columns of the level's own pattern scene, carried on from where the pattern ended before the moat and wrapping round at its end.
- How often it throws, and whether that quickens as the boss loses HP (suggested: every 6 s at full HP, every 3 s below a third).
- Whether thrown bricks are level bricks: suggested yes, with the HP of the boss's depth, rolling the explosive-brick chance as they arrive, growing the combo and paying coins, with a cap or lower pay against farming.
- Where they land: suggested just in front of the moat, which stays clear.
- How a throw looks arriving, within `docs/art.md`'s rules. List it under Notes as a look the user has not seen.

## Pointers
- `docs/design/levels.md` ("How a level is built", "The boss", "The advance").
- `src/sim/board.gd`, `src/sim/level_move.gd`, `src/sim/round.gd`.
- `levels/level_1.tscn` to `level_3.tscn` (Columns, Pairs, Checkerboard), `src/content/levels.gd`.

## Feedback

## Notes
- Built: `Round._throw_bricks` (THE BOSS), `Brick.thrown`, the `thrown` signal and the arena's flight; tests in `rules.gd` (`_boss`: cadence, landing, no pay) and `levels.gd` (`_throws`: each level's throws are its painted columns, back HP, never within 6 columns of the line, pay nothing); shot strips `play_throw_1..3` in `tests/shots/level.gd`. Docs: levels.md "The boss", art.md "Boss throw", overview.md coins, architecture.md signals.
- Matching: as suggested, each throw is the next 2 pattern columns that hold bricks, carried on from the moat and wrapping round `repeat` (empty columns skipped, so level 1 always throws its 2-wide wall; level 2 alternates its two pair rows; level 3 alternates half-squares of the checkerboard). Lands in the 2 columns just in front of the moat, skipping cells off the grid, on a brick, on a ball, or within 6 columns of the loss line (`THROW_CLEAR`).
- Cadence as suggested: every 6 s of clock from the round's start, every 3 s below a third of the boss's HP (attempts before the landing columns are on the grid land nothing).
- Pay: thrown bricks are level bricks (back HP, explosive roll, combo, procs, Shove) but their HP pays nothing, like the boss's: the simplest rule that makes farming them worth zero. If they should pay, a cap or share is the next step, with a bot measure.
- Unseen look: the throw flies from the boss's face across the moat to its cell over 0.25 s, easing out, with no flash, sound or shake; the owner has not seen it in motion (stills in `tests/out/shots/level/play_throw_*`).
