---
id: 007
title: The Power Brick's text says what it does on its own
status: done
kind: build
---

## Original ask
> The power brick doesn't really explain what it does. It should explain what it does without refering to the power upgrades.

## Intent
The Power Brick's description doesn't tell the player what it does. Its upgrade text is "One more Power Brick each round. Break it and catch its drop for a charge." What a "charge" means is only explained by the ability upgrades (Zap: "a charged ball hits the rest of its brick's row", Blast: "a charged ball sets off a blast"), so the Power Brick only makes sense once you know those *(assumed: "the power upgrades" means these ability upgrades)*. The Power Brick's text should describe its effect on its own, without leaning on those upgrades.

## Done when
- Wherever the game describes the Power Brick to the player, the text says what breaking it gets you in plain terms (in the rules, a drop that, caught, puts a ball in reserve on the paddle), with no mention of Zap, Blast or other upgrades.
- The text fits wherever it is shown, with nothing cut off (check a screenshot).
- The docs that quote the old text match the new text.

## Decided
- The Power Brick's text must not refer to the ability upgrades.

## Your call
- The wording.
- Whether "charge" stays as a word anywhere the player reads it, or is replaced or defined there.

## Pointers
- `data/upgrades/power_brick.tres` — the upgrade's `text`.
- `data/kinds/power.tres` — the brick kind (title only today).
- `src/sim/round.gd` — the CHARGES comment: what a caught drop actually does.
- `data/upgrades/` — the Zap and Blast upgrades whose text defines a "charged ball".
- `src/hub/detail_panel.gd` — where an upgrade's text is shown.
- `docs/design/upgrades.md` — lists each upgrade's effect and what each special brick does.

## Feedback

## Notes
- `data/upgrades/power_brick.tres` now reads "One more Power Brick each round. Catch its drop for a spare ball to fire." The upgrade's detail panel is the only place the player reads it (the brick kind has a title only, no hint names it). The panel holds two lines (`play_hub_menu` checks it; a longer wording took three and failed), and the new hub shot `mid_power_brick` shows it fits. `tests/run.sh test` otherwise passes.
- "Charge" is gone from the Power Brick's text, replaced by "spare ball"; the HUD's readout (`×N`) never says it. Zap's and Blast's own texts keep "a charged ball", which now reads as the spare ball fired with the ability; left as is, out of scope.
- No doc quoted the old text in full: upgrades.md's mockup quotes only "One more Power Brick each round", which still matches, and its table describes the effect in design terms (charge, defined right below it), so no doc changed.
