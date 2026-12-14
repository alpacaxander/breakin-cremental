---
id: 056
title: Every shot list runs again
status: done
kind: build
parent: 027
---

## Original ask
> Start the runner and do all this work in main.

(052 and 054 check their work with screenshots; the redesign's tickets broke some shot lists.)

## Intent
Every shot list in `tests/shots/` loads and runs again after the redesign removed APIs it used, so later tickets can check their screens with `tests/run.sh shots` *(assumed: raised by the runner from 043 and 050's reports, not by the user)*.

## Done when
- `tests/run.sh shots` runs every list with no parse or runtime errors (the store lists may be skipped if they need assets that aren't there; say so in Notes).
- A shot that shows something the redesign removed (the timer, Setup, placing items) is removed or changed to show what replaced it; each such change is listed in Notes.
- `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
- Never run the full bot.
- tests/clips/ stays out of scope while the trailer is paused.

## Your call
- What each broken shot should show now.

## Pointers
- Known breaks: `tests/shots/contracts.gd` and `tests/shots/ui.gd` name `Palette.TIME` (gone) and contracts.gd names `Palette.HP` (gone since 050). Others may call APIs that 031 and 039 removed.
- `tests/shots.gd` describes the shot list format; `src/ui/palette.gd` is the palette.

## Feedback

## Notes
- `tests/run.sh shots` now runs every list clean (680 pictures). Before, `contracts.gd` failed to parse and stopped the whole run, so the lists after it never ran; once it parsed, `fx` and `hub` failed too.
- My calls, shot by shot:
  - `contracts` `bloom`/`bloom_crt`: the chart's timer colour (`Palette.TIME`, gone) is now Knockback green, a lit colour the chart didn't show. The white check's error now points at `Palette.BRICK` instead of `Palette.HP`.
  - `ui` sheet: the timer's "0:20" HudNumber is now a coin count ("1,234", gold), the counter that type is used for now, and the timer bar is gone, leaving the coins bar.
  - `fx` `specials`: level 1's specials are now rolled each round and seed 7 rolls no Gold Brick, so the shot turns two plain bricks into a Gold and a Knockback Brick and breaks them. `hot_vs_orange_red`: level 1 now starts with only 7 plain 1 HP bricks, so it hits bricks 0, 2 and 4 and blasts the last.
  - `hub` `maxed_widest`: Splitter Respawn's node is gone, so it scrolls to and hovers Splitter Spread 3, the undone node (25K now, not 12.5K). The header's key text says 1 KEY each.
- Nothing left in a list showed the timer, Setup or placing; 031 had already removed those shots. Old PNGs of removed shots (`level/drag_*`, `level/play_low_time`...) stay in `tests/out/shots/` from older runs; that folder is ignored.
- Gap: `brand` runs only when named, on a 4K display (`tests/media/brand.sh`); not run here.
