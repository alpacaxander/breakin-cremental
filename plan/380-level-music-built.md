---
id: 380
title: Levels 4 to 10's picked music in the game
status: running
kind: build
parent: 318
blocked_by: [379]
cleanup: simplify
---

## Original ask
> Scatter Drift
> Stairs Escalator
> Blocks Freight
> Teeth Jaw
> Invaders Saucer
> Locks Vault
> Jostle Pileup.
>
> Lock in these choices.

(The owner's music picks from 362's mockup.)

## Intent
Each of the seven patterns plays its picked piece, made and played the way the demo's three are.

## Done when
- Each pattern's level plays its picked piece, in four stems, with its own heat layers from the shared Firestorm generator and the shared Jackpot payoffs, as levels 1 to 3 do:

  | Pattern | Pick | Version |
  |---|---|---|
  | Scatter | Drift | 320, `plan/mockups-ball/r/320/piece.js` |
  | Stairs | Escalator | 323, `r/323/` |
  | Blocks | Freight | 326, `r/326/` |
  | Teeth | Jaw | 330, `r/330/` |
  | Invaders | Saucer | 334, `r/334/` |
  | Locks | Vault | 336, `r/336/` |
  | Jostle | Pileup | 340, `r/340/` |
- Levels 1 to 3's music is unchanged.
- `assets/audio/music/` holds the rendered files and `manifest.json` their numbers; `tests/run.sh test` passes, `tests/cases/audio.gd` (lengths, loops, the peak at full heat) included, and `boot` passes.
- `docs/audio.md` says which piece each level plays, and the "levels 4 to 10 play the third piece" lines (CLAUDE.md, design.md, audio.md) are gone.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- The seven picks above (the owner).
- One heat (Firestorm) and one payoff (Jackpot) for every level (the owner's picks of 2026-12-01; 319's brief).
- The order is the one 379 leaves (Jostle on level 6, Blocks on level 10).

## Your call
- Whether a level's piece follows its pattern or its number, and anything a version left rough (its tickets' Notes list each one's open points).

## Pointers
- The versions: `plan/mockups-ball/r/<id>/piece.js` and `check.json`, their tickets `plan/320-*.md` to `plan/340-*.md`; the brief and its check, `plan/briefs/318-music.md`, `plan/briefs/318-music-check.js`.
- `assets/audio/music/gen.js`, `assets/audio/music/kit/` (`pieces/`, `heats/`), `assets/audio/music/manifest.json`; `src/autoload/sfx.gd` (`music`); `tests/cases/audio.gd`; `docs/audio.md`.

## Feedback

## Notes
