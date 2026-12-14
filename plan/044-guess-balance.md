---
id: 044
title: "A fast, guessed balance pass"
status: done
kind: build
parent: 027
blocked_by: [043]
---

## Original ask
> #9 Balance. Do not run the full bot. The rebalance should be guesswork and fast.

## Intent
Set every number the redesign left open (advance speeds, starting distances, boss HP and lump sums, special counts and chances, and upgrade prices) by reasoning, not measurement, so a player can progress through the three levels. Fast and rough; the user will tune by hand.

## Done when
- Every level's speed, start, boss HP and lump sum, every special's count or chance, and every price are set to deliberate guesses, written in one table in redesign.md.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Guesswork and fast; no full bot run (`bot`, `bot campaign`, `bot batch`, `bot phases` are off limits).

## Your call
- How to guess (for example, a few single rounds with an Admin preset, or arithmetic from the old prices).

## Pointers
- `data/balance.tres`, `data/upgrades/`, `src/content/level_data.gd`
- `docs/design/upgrades.md` — the old prices and the old measured pay, as a starting point
- `docs/design/redesign.md`

## Feedback

## Notes
- How I guessed: arithmetic only, no rounds played. Pay per second taken as the old 20 s rounds' measured pay, so the old prices keep the old play time; boss HP from 030's maxed kill times against each boss's on-screen window. The full reasoning and the one table (levels, specials, prices) are under (044) in redesign.md.
- Calls: boss HP 20 / 100 / 120; lump sum is now its own level value (`boss_pay`, `Board.boss_pay`): 40 / 1,600 / 18,000, the old coin targets; level 3 steps every 0.8 s (was 0.6); starts stay as painted; Splitter, Booster, Cannon, Zap, Blast and Volley give 2 bricks a copy (texts say so); Valve's second copy, Black Hole's coin copies and Valve Duration start at 3,000 (level 3's band); every other price unchanged.
- Tests: the contract tables in `state.gd`, `play_hub_menu.gd` and `levels.gd` and the boss case in `rules.gd` follow the new numbers (they mirror the data, so not a loosening). `test`, `boot` and `bot check` pass.
- Gap: nothing was measured. Whether a fresh player holds level 1's front, and whether phase 3 of each level kills its boss in time, is untested; the user tunes by hand.
