---
id: 378
title: Levels 4 to 10's picked backdrops in the game
status: done
kind: build
parent: 318
blocked_by: []
cleanup: simplify
---

## Original ask
> Scatter Halftone
> Stairs Stripes
> Blocks Frames
> Teeth Battlements
> Invaders Tracks
> Locks Hazard
> Jostle Braces
>
> Lock these decisions in for these levels and set up the implementation tickets.

(The owner's backdrop picks from 362's mockup.)

## Intent
Each of the seven patterns plays with its picked backdrop, tint and motif, as its version drew it in 362's mockup.

## Done when
- Each pattern scene names its picked tint and motif, and the game draws them as the version's `backdrop.js` does (its shapes, share and cover), moving only with the field as the demo's motifs do:

  | Pattern (level) | Pick | Version |
  |---|---|---|
  | Scatter (4) | Halftone | 341, `plan/mockups-ball/r/341/` |
  | Stairs (5) | Stripes | 344, `r/344/` |
  | Blocks (6) | Frames | 347, `r/347/` |
  | Teeth (7) | Battlements | 352, `r/352/` |
  | Invaders (8) | Tracks | 355, `r/355/` |
  | Locks (9) | Hazard | 358, `r/358/` |
  | Jostle (10) | Braces | 360, `r/360/` |
- The seven tints are in `docs/palette.md` (Level tints) and `Palette.TINTS`, each named.
- `tests/run.sh test` and `boot` pass; `tests/run.sh shots` shows each of the seven levels' backdrop, looked at beside its version's `still.png`.
- `docs/art.md` (the Backdrop row) and `docs/design/levels.md` say what each level shows.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- The seven picks above (the owner).
- Tint and motif are the pattern's, set in its scene, as the demo's three are (`levels/<pattern>.tscn`'s `tint` and `motif`).
- The motif moves only with the field, at half its columns (the owner's rule for the demo's motifs, 319's brief).

## Your call
- How the seven motifs are drawn in the engine (beside the demo's in `LevelArena._draw_motif`, or a file each), and whatever the versions left rough at real zoom (several agents raised a motif's share so it shows at level 10's zoom).

## Pointers
- The versions: `plan/mockups-ball/r/<id>/backdrop.js` and their tickets' Notes (`plan/341-*.md` to `plan/360-*.md`); the drawer they share, `plan/briefs/318-backdrop.js`; the brief, `plan/briefs/318-backdrops.md`.
- `src/level/arena.gd` (`_draw_motif`, `MOTIF_SHARE`, the backdrop), `src/ui/palette.gd` (`TINTS`), `src/content/level_data.gd`, `levels/*.tscn`; `docs/palette.md`, `docs/art.md`; `tests/shots/`.

## Feedback

## Notes
- The seven pattern scenes name their tint and motif (`level.gd`'s enums grew to match); `Palette.TINTS` and palette.md's Level tints have the seven; `LevelArena._draw_motif` draws each as its version's `backdrop.js`, with the same shares (MOTIF_SHARE) and the same `off`, so it steps only with the field at half its columns. Halftone ports 341's hash and value noise exactly and works each lattice column out once a round (`_dots`).
- `tests/shots/level.gd` adds `play_backdrop_4` to `_10` (Play, early, CRT off); each looked at beside its version's `still.png`: same shapes and cover, Stripes as faint as its still (pixels within a level or two of it). `test` and `boot` pass.
- Your call: the seven as match arms beside the demo's three in `_draw_motif` (the existing ponytail's upgrade path), not a file each; no share or size changed, as at real zoom every one shows as its still does (the versions were drawn on the real levels' recordings, at their zoom).
- Not measured: the frame cost of Braces on level 10 (some 9,000 squares a frame; marked `# ponytail:`).

### For review
- Tint names, as two versions were both "olive": Stairs keeps olive; Jostle's darker one is drab (olive drab); Teeth's steel teal is teal; Locks' is sea_green. Others: renaming both olives, or one shared olive (they are a few points apart), rejected as the pick is each version's own tint.
- Stripes kept at its share of 0.14, though 344 asked whether it needed more: it reads as faintly in the game as in the still the owner picked. Other: raise it (to Frames' 0.5 cover-adjusted, say) if it should read at a glance.
