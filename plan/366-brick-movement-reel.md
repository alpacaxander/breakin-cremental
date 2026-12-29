---
id: 366
title: Every brick movement in the game, with close-ups and sound
status: running
kind: explore
blocked_by: [316]
---

## Original ask
> Give me a mockup which shows all the ingame movement of bricks. Add some zoomed in shots as well. Include audio.

## Intent
One mockup of every way bricks move in the game as built, recorded from the real game with its sound, with close-up shots beside the full views, so the owner can see and hear each motion.

## Done when
- A live page in the ball build gallery (its `M` line in `plan/mockups-ball/index.html`; read the live version first and keep every line) showing, recorded from the game, every kind of brick movement the game has: at least each of the ten levels' advance in 316's order, and every other motion the code makes, such as Jostle's knocked crates, Blocks' heavy shove, Locks' Airlock doors, shove bricks, splitter halves, explosive fragments, the boss's thrown bricks, the Black hole eating bricks, a brick breaking at the loss line, and a slide pushing a ball.
- Close-ups (zoomed-in shots) of the motions where detail matters, beside or after their full views.
- The clips have the game's audio, music and sounds, as it plays.
- The link, the list of motions shown and anything left out (and why) under `## Notes`.

## Decided
- Recorded from the real game (the owner: "ingame"), with audio.

## Your call
- How each motion is set up and filmed (`tests/run.sh clip`, new clip scripts kept out of the commit), how close-ups are made (a zoomed camera or a crop of a high-resolution recording), the clips' lengths and the page's layout.
- Where the video lives: 304 round 3's 24 MB of clips were kept in the gallery and out of git; do the same unless there is reason not to.

## Pointers
- `tests/clips.gd` (the clip harness: movie maker, 60 fps, H.264 with AAC), `tests/clips/`, `tests/run.sh clip`.
- `plan/304-levels-vs-mockups.md` Notes and `plan/mockups-ball/r/304-3-movement.html` (round 3's movement clips: how they were set up).
- `src/sim/level_move.gd`, `src/sim/board.gd`, `src/sim/round.gd`; `docs/design/levels.md` ("The advance", each "Level n"), `docs/design/bricks.md` (shove, splitter, explosive, the boss's throw, the Black hole).
- The gallery: `plan/317-gallery-better-pattern.md`, `plan/mockups-ball/index.html`.

## Feedback

## Notes
