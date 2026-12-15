---
id: 084
title: Crit, Crit Damage and Combo Damage
status: done
kind: build
parent: 078
blocked_by: [083, 074]
---

## Original ask
> 73: ... Crit A

> Combo damage multiplier can be a late game upgrade.

> Update relevent tickets to be blocked by 74

## Intent
Crit (a chance a hit deals more), Crit Damage, and Combo Damage (the combo multiplies damage too, as a late upgrade), with 072's numbers and 073's Crit look A (Heavy).

## Done when
- The three upgrades work with 072's numbers and are on the web.
- A crit shows as 073's look A: the ball and brick swell, chips fly further, a short freeze, shake and flash, with no hue of its own and no number.
- The standing rules in 078 hold.

## Decided
- See 078. Crit look A.
- Blocked by 074 (the cascade mockup), so a look the user changes there reaches this ticket and the procs after it.

## Your call
- How Combo Damage reads the combo (its multiplier or its count).

## Pointers
- `plan/mockups-ball/r/073-1-procs.html`: Crit A.
- `src/sim/round.gd` (`hit_brick`), `src/sim/combo.gd`, `src/level/fx/fx.gd`.

## Feedback

## Notes
- Three Balance stats (`crit_chance` 0, `crit_damage` 2, `combo_damage` 0) moved by Crit, Crit Damage and Combo Damage (072's copies and prices, the Damage category's stand-in BRICKS). `Round._bounce` rolls a crit on `rng` (only when `crit_chance` > 0, so rounds without it draw no number), multiplies the hit by `crit_damage` and emits a new `crit(ball, cell)` signal just before the hit. Rules checks for both in `tests/cases/rules.gd` `_damage`.
- Crit look A in Fx (`_on_crit`, `CRIT_` constants): the ball swells to 22 units over 0.14 s (`Fx.ball_size`, which Arena draws), the brick swells 14 over 0.2 s, 16 chips 28–130 off the face in place of a hit's, 0.06 s freeze, 0.35 shake, 0.15 flash; no hue. Strip `tests/run.sh shots fx` → `crit_*` beside a plain hit. No crit cue yet (audio.md's "Crit" is the cues ticket's).
- Your call: Combo Damage reads the combo's multiplier, as bricks.md says, as it stands when the hit lands (before the hit grows it): `ball_damage()` = damage × (1 + damage %) × (1 + combo_damage × (multiplier − 1)). bricks.md now says so.
- Web stand-ins until 093: Crit ×6 left of the seed off it (so the seed now opens four), Crit Damage ×4 above them off Crit, Combo Damage ×2 off Multiball (a Combo-only path; nothing near Combo had room). `contracts.gd` NEEDS gains crit_damage→crit and combo_damage→combo. The bot's phases and presets buy none yet (095). Verified: `test`, `boot`, `bot check` pass.
