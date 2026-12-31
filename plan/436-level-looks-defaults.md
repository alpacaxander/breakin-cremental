---
id: 436
title: Each level's picked look becomes its default movement
status: done
kind: build
parent: 425
---

## Original ask
> Columns: Drill
> March: left, right
> Checkerboard: Built at the back
> Scatter: Ripple
> Stairs: Escalator
> Jostle: Ripple
> Teeth: Snap
> Invaders: Plain sight
> Locks: Bulkhead
> Blocks: Freight
>
> Keep the looks debug menu But implement these as the default / set movement

## Intent
- Each level plays with the preset the owner picked for its pattern, as the game's own look, with no picker open and in an export:
  - Columns: Drill
  - March: Left, right
  - Checkerboard: Built at the back (069's)
  - Scatter: Ripple (069's)
  - Stairs: Escalator
  - Jostle: Ripple (069's)
  - Teeth: Snap
  - Invaders: Plain sight
  - Locks: Bulkhead
  - Blocks: Freight
- The F1 Looks picker stays in debug builds, and opens on the open level's picked look, so it can still be changed by hand.

## Done when
- Each level, run without the picker, moves with its picked preset's switches (beats and ideas); checked headless for all ten.
- An export has the same looks, though it leaves `src/debug/` out.
- The F1 picker still works and shows the open level's default lit.
- docs/devtools.md (the picker: every run no longer starts on today's look) and docs/art.md's motion lines say each level's look.
- `tests/run.sh test` passes. Tests, shots and clips that rely on today's look are updated or pinned to it.

## Decided
- The ten picks above (the owner). "Ripple" and "Built at the back" are 069's shared presets; the rest are the pattern's own in `src/debug/looks.json`.
- The looks debug menu stays (the owner).

## Your call
- Where the defaults live so an export reads them (outside `src/debug/`, for example on each pattern's or level's scene, or a data file the game owns).
- Whether the shots and clips film the new defaults or pin today's look.

## Pointers
- `src/debug/looks.gd` and `src/debug/looks.json` — the picker and the presets' switches.
- `docs/devtools.md` — the picker's paragraph.
- `docs/art.md` — "Moving level" and "Shape ideas".
- `plan/425-animation-presets-in-game.md` — the parent's Intent.

## Feedback

## Notes
- Each pattern scene now has a `look` (levels/level.gd export, the switch ids; default today's six beats), copied into LevelData by Levels.read; the level screen sets `Fx.looks` from it as it opens (`Fx.use_look`), so an export (which drops `src/debug/`) has the looks; `tests/export.gd` checks Columns' look survives, and `tests/run.sh export linux` passes. Retry keeps a look changed by hand; opening a level resets it.
- The picker lost `_picked` and `apply`: it lights the first preset the switches match, so it opens on the level's look. `tests/cases/fx.gd` opens all ten levels and checks each matches its pick, and that F1 lights Freight on Blocks.
- Shots and clips film the new defaults (nothing pinned to today's look): they are the game's look now.
- Unfold in now on by default exposed `Fx.look`/`Fx.smear` reading a cleared round (a frame drawn after `fx.clear()`); both now return the rule's rect / nothing with no round.
- Docs: devtools.md's picker paragraph and art.md's "Moving level" (each level's look listed) and "Shape ideas". `tests/run.sh test` passes.
