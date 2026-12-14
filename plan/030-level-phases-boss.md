---
id: 030
title: "Level phases and the boss"
status: done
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
- Built: `Round` places the boss (`Round.boss`, one `Brick` of kind `&"boss"` shared by 8 × 2 brick cells) from `Board.length` as it builds. Phase 1's pattern goes on above and below it as phase 2. A blast or a Zap hurts it once per hit. Its death takes all its cells, pays its HP again as a flat lump sum (`tally.boss`) and ends the round `CLEARED`, which is now the only clear. `target` is gone from the levels, `Round`, `Tally`, the HUD, the Summary, the hints, the play log and the bot.
- Decided: keep the painted scenes as the phase 1 patterns. End distances are 72, 88 and 120 columns. Boss HP is 20, 150 and 250; a maxed save kills each in about 26, 49 and 109 s in contracts' play. The boss is drawn as one deep-violet square with a magenta HP bar. The footer and a short Summary show BOSS HP left / full, and the Summary has a Boss row. The bot's clear is still `tally.cleared`. All of this is recorded in redesign.md.
- Tests: the random-round fuzz plays the real levels with the boss off, because its model keeps HP per cell. `rules.gd` `_boss()` checks the boss directly: its cells, blast and Zap damage, the kill pay and clear, and the loss line. `test`, `boot` and `bot check` pass.
