---
id: 009
title: Level 2's first clear pays 3 keys
status: ready
kind: build
---

## Original ask
> Level 2 should pay 3. Write a ticket for it and mark it ready.

(Context: the planner had just listed the keys. First clears pay 1, 2 and 5 keys for levels 1 to 3. The Valve and Black Hole cost 1 key each, and Zap and Blast cost 2 each.)

## Intent
Level 2's first clear should pay 3 keys instead of 2. Levels 1 and 3 stay at 1 and 5, so the demo pays 9 keys in all.

## Done when
- Clearing level 2 for the first time pays 3 keys, in the game and in the level panel's "FIRST CLEAR PAYS … KEYS" line.
- Levels 1 and 3 still pay 1 and 5.
- `tests/run.sh test` passes, with the checks that expect 2 keys from level 2 updated.
- The docs that give the key payouts or the key rule's sums say 1, 3 and 5.

## Decided
- Level 2 pays 3 keys. Levels 1 and 3 and the key prices are unchanged.

## Your call
- Whether the bot's phase table or campaigns need a key-count change to match, and if so, whether to re-run them. Note in Notes what you ran.

## Pointers
- `levels/level_2.tscn` — `keys = 2`, the value to change.
- `levels/level.gd`, `src/content/levels.gd` — how a level's keys are read.
- `tests/cases/state.gd`, `tests/cases/hub.gd` — checks that expect `[1, 2, 5]` and level 2's 2 keys.
- `docs/design/upgrades.md` — "Keys" and "The key rule" under Rules (the sums 1 ≥ 1, 3 ≥ 1 + 2, 8 ≥ 1 + 2 + 4).
- `docs/design.md`, `docs/design/overview.md`, `docs/design/levels.md`, `CLAUDE.md` — each says "1, 2 and 5".
- `src/debug/phases.gd`, `tests/balance.gd` — the phase table and the bot, which may assume key counts.

## Feedback

## Notes
