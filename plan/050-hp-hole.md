---
id: 050
title: HP shows as a hole that grows in bricks and the boss
status: done
kind: build
parent: 027
blocked_by: [030, 053]
---

## Original ask
> 4. Might want some rework to hp in general to a system where the HP is represented by a hole in the brick / boss that grows to the boundry as the entity loses hp.

> HP as a hole option A looks good. Add a ticket to implement this system and mark it as ready.

## Intent
Every brick and the boss show their HP as a hole in the middle that grows outward as they lose HP, reaching the edge as they break. This replaces showing HP by colour. It is built as variant A of the mockup in ticket 048.

## Done when
- In play, a brick with more than 1 HP shows a hole that grows with each hit, as in variant A; a 1-HP brick shows none, since its first hit breaks it.
- The boss shows a square hole that grows the same way as it loses HP.
- A brick's colour shows its kind, not its HP.
- `tests/run.sh test`, `boot` and `bot check` pass; screenshots (`tests/run.sh shots`) show the holes.

## Decided
- Variant A of `plan/mockups/r/048-1-hp-hole.html` (described in `plan/048-hp-hole-mockup.md`, Notes): the hole is inset the same on every side and snaps to its new size on each hit; on a 14 × 62 brick it opens as a slit down the middle and widens to a 1 px frame; the backdrop shows through; colour is the kind; the boss is deep violet with a square hole.
- For every brick and the boss.

## Your call
- How a hit reads on the boss's big HP pool, where one hit moves the edge by under a pixel (048's question 4, unanswered).
- What becomes of the HP colour steps in code (`palette.md`'s steps); the docs wait for ticket 045.
- Whether the hit flash on the lost strip from the mockup comes along.
- The Summary's Boss row is coloured by the top HP step while the arena colours the boss by its HP (found in 030's simplify pass): make both follow the new rule.

## Pointers
- `plan/048-hp-hole-mockup.md` — the mockup's Notes: variant A, the colours by kind, the hit.
- `plan/mockups/r/048-1-hp-hole.html` — the mockup itself.
- `src/level/arena.gd`, `src/kinds/kind.gd`, `src/ui/palette.gd` — how bricks and their HP colours are drawn now.
- `docs/art.md` ("Level screen", "Effects"), `docs/palette.md` — the look.

## Feedback

## Notes
Built in `LevelArena.holed` (bricks, the boss, and the menu's bricks too); `Brick.max_hp` holds the HP a brick had whole, reset when it becomes a special brick. Shot `play_boss` (shots level) pulls level 3's boss into view at 40% HP; `play_tough` shows the tough bricks' holes.

My calls (also in redesign.md, "Decided by implementers"):
- Boss hits: the hole snaps to whole screen pixels like a brick's, so on 100+ HP it grows a pixel every few hits; each hit reads by the existing hit flash and chips and the footer's HP count. The boss's HP bar is gone: the hole replaces it.
- HP steps: `Palette.HP` and `Palette.hp()` are gone. `Palette.BRICK` (the old 1 HP magenta) is a plain brick, `Palette.TOUGH` (the old 4+ deep violet) the tough brick and the boss. Play's legend drops its HP entries and names the tough brick like any special. The level editor tints 2+ HP tiles deep violet so the painter still sees HP. docs/palette.md still lists the steps: left for 045.
- The flash on the lost strip is not built: Fx's hit flash already lights the whole brick.
- The Summary's Boss row uses `Palette.brick(round.boss)`, as the arena does.

Gaps: `tests/shots/contracts.gd` already failed to parse (it names `Palette.TIME`, which no longer exists); its HP line was updated but the list was not run.
