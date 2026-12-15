---
id: 097
title: The player goes blue
status: running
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
