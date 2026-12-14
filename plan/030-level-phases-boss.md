---
id: 030
title: "Level phases and the boss"
status: running
kind: build
parent: 027
blocked_by: [029]
---

## Original ask
> The boss should be a big square and have a lot of health. Beating a level is then a damage check on being able to clear bricks fast enough and defeat the boss fast enough.

> 4. Every kind of damage damages the boss like a normal brick. Different levels may do special things with the boss but for now it just advances. The boss joins the field like any other brick and you do not need to clear bricks before it comes (you can hit it early).

> 8. Levels do not need to be hand painted. Each level can have the current patterns with some kind of end distance where the boss comes in with maybe a different pattern. So this might look like a phase 1 pattern (existing) then a phase 2 patter with a boss and maybe other bricks as well.

> 5. - yes. - yes. - yes.

## Intent
Each level is generated at the start of a round from its patterns: phase 1 is the level's current pattern, up to an end distance, then phase 2 brings in the boss, maybe with other bricks. The boss is a big square with a lot of HP that advances with the field, takes every kind of damage like a brick and can be hit early. Killing it wins the level. Coins are still paid per hit and break, plus a lump sum for the boss; keys come from the first boss kill (1, 3, 5); the coin targets go.

## Done when
- Every level runs phase 1 then a phase 2 with a boss, generated when the round starts.
- The boss is a big square with a lot of HP; balls, pierce, Zap, Blast and cannon shots all damage it; it can be hit as soon as a ball reaches it.
- Killing the boss ends the round as a win and counts as the level's clear; the boss crossing the loss line ends it as a loss.
- A boss kill pays a lump sum on top of the usual pay; the first kill per level pays 1, 3 and 5 keys; clear targets are gone.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Phase 1 uses the existing patterns. The boss only advances for now. Nothing must be cleared before the boss can be hit.

## Your call
- How patterns are represented (keep the painted level scenes as phase 1 patterns, or describe them in data), the end distance, and each level's phase 2 pattern.
- Boss size (starting value in redesign.md: 8 × 4 cells), HP per level, look, and the lump sum.
- How the Summary and HUD show boss HP and the win.
- How the bot's clear check changes (keep `bot check` working; no full runs).

## Pointers
- `levels/level_1.tscn`, `levels/level_2.tscn`, `levels/level_3.tscn`, `levels/level.gd` — the current patterns
- `src/content/levels.gd`, `src/content/level_data.gd` — level data
- `src/sim/board.gd`, `src/sim/brick.gd`, `src/sim/coins.gd`, `src/sim/round.gd`
- `src/level/summary.gd`, `src/autoload/progress.gd` — clears and keys
- `docs/design/redesign.md` — "The boss", "Levels", "Pay and keys"

## Feedback

## Notes
