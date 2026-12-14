---
id: 056
title: Every shot list runs again
status: running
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
