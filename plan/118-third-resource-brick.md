---
id: 118
title: The Vault, the brick that pays a third resource
status: draft
kind: build
parent: 113
blocked_by: [117]
cleanup: simplify
---

## Original ask
> Another upgrade for a new enemy type which give a third resource matching the color with this type when destroyed and does not contribute to the normal combo system. This enemy would be a different color and could be the 'idea 2' above which breaks apart in which case it would have the same color but the shape of the 'idea 2' bricks.

## Intent
Build the brick 117's mockup settled and the resource it pays: earned in a round, counted in the HUD and the Summary, and kept in the save. Spending it is 119. See 113.

## Done when
- An upgrade brings the brick in; a level brick rolls to be one as it is made.
- It is a Vault, as 117's feedback picked: a ring of bricks around a core in the resource's colour.
- Destroyed, it pays the resource, outside the combo as 117's feedback decided.
- The HUD counts the resource and the Summary shows what the round paid; the save keeps the balance, and an older save loads with none.
- `docs/palette.md` gives its colour a meaning.
- A rules test covers the roll, the pay and that the combo is untouched; `tests/run.sh shots level` shows it; the docs say it (113's standing rules).

## Decided
- A new brick, brought in by an upgrade, that pays a third resource when destroyed.
- The resource matches the brick's colour, which differs from the plain brick's.
- It does not contribute to the normal combo system.
- It is the Vault: a ring of bricks around a core brick ("Vault idea sounds good for 117.").
- The rest comes from 117's Feedback (the planner copies it here when 117 closes).

## Your call
- Whatever 117's Feedback leaves open, and the numbers.

## Pointers
- `plan/117-third-resource-mockup.md` and `plan/116-breaking-brick.md`: Feedback and Notes.
- `src/sim/round.gd` (`_make`), `src/sim/coins.gd`, `src/sim/combo.gd`, `src/sim/tally.gd`.
- `src/autoload/progress.gd`: the save, its version upgrades and `keys()`.
- `src/level/hud.gd`, `src/level/summary.gd`, `src/ui/top_bar.gd`, `src/ui/palette.gd`.

## Feedback

## Notes
