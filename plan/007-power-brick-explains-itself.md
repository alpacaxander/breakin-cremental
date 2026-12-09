---
id: 007
title: The Power Brick's text says what it does on its own
status: ready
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
