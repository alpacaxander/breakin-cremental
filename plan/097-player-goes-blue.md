---
id: 097
title: The player goes blue
status: done
kind: build
parent: 078
blocked_by: [082]
---

## Original ask
> 60: Player goes blue; bricks stay magenta;

## Intent
Ticket 060's palette collapse, as far as it still applies after the cuts: the player's cyan becomes blue, so blue is both the player and "a positive effect for the player", and plain bricks stay magenta. Gold, lemon power bricks and the tough brick are gone with the cuts, so most of 060's other questions fall away.

## Done when
- Everything that was the player's cyan (the paddle, buttons, selection, the focus cursor and the rest `docs/palette.md` lists) is blue, in the game and in `docs/palette.md` and `docs/art.md`.
- Plain bricks are still magenta.
- No colour left in `src/ui/palette.gd` has a meaning that was cut.
- The standing rules in 078 hold, and `tests/run.sh shots` shows nothing still cyan that should be blue.

## Decided
- The player goes blue; bricks stay magenta (060).

## Your call
- Which of 060's blues the player takes, and how the player's things stay apart from the procs' blue (060 round 1 raised cyan `0cf1ff` and lit blue `00b1ff` running together under bloom).
- What colour coins take now that gold is gone (060 round 1 defaulted to amber).

## Pointers
- `plan/060-palette-collapse-mockup.md`: round 1's B and its Notes.
- `docs/palette.md`, `src/ui/palette.gd`, `src/ui/theme.gd`.

## Feedback

## Notes
- `Palette.PLAYER` is blue `0098dc` (dim `00396d`) and absorbs PLACEABLE; ABILITY (lemon) and BRICKS go (the bricks meaning is BRICK with a new BRICK_DIM); coins and the heat's cool end are amber `ffa214`, so HEAT has three stops. The blast and a new ball's ring are blue. Upgrade.meaning() maps the now-empty Bricks and Powers categories to magenta and blue (ponytail note; 093 recolours the categories). palette.md (a Logo row, coins kept amber) and art.md (the numbers' stop, the logo) updated.
- Which blue: the docs' `0098dc`. Apart from the procs' blue: not at all, by design; with the player and good-for-the-player one meaning, one hue, the cyan/blue bloom clash 060 raised can't occur. Only the logo keeps cyan, as `Palette.LOGO`, unused in play.
- Coins: amber (060 round 1's default). The numbers' fire keeps its old top colour (HEAT_TEXT 0.16 of three stops = 0.44 of four), now reached at a combo of about 22 instead of 66.
- `tests/run.sh test` passes (the first run right after the import failed one check; two reruns were clean). `tests/run.sh shots` ran clean; menu, hub and level shots show blue paddle, buttons and nodes, magenta bricks, amber coins, and cyan only in the logo.
