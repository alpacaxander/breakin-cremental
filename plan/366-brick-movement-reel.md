---
id: 366
title: Every brick movement in the game, with close-ups and sound
status: done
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

> 366 - Mark as done

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m366-1 (gallery round 366-1, `plan/mockups-ball/r/366-1-brick-movement.html` with 37 clips in `r/366-1/`, 45 MB; gallery version `1798581566-cfa5`). The page, its clips and the gallery's new `M` line are in this agent's worktree (`.claude/worktrees/agent-aba510f512f6db42c/plan/mockups-ball/`), not in the main checkout and not committed: the worktree's guard refused writes to the main checkout. Copy `index.html`, the page and `r/366-1/` across before committing the page; the main checkout's `index.html` was the live one plus nothing, so the copy is the live one plus the 366 line.

- **Recorded:** at 8d87e71 in this worktree, with clip scripts `tests/clips/m366_*.gd` (not committed) on `tests/clips/tb2_ch6_kit.gd` (the bot at the paddle, procs and odd bricks stripped unless added) with the music turned back on. Every clip is 1920 x 1080 from the game, bloom and CRT on, its music and sounds in it, re-encoded to 960 x 540. As in 304, the Godot and ffmpeg commands ran without `tests/run.sh clip`'s error check (it trips on the allocator error at exit).
- **Close-ups:** a second recording of the same round (same seed, save and knobs) with `main.view.canvas_transform` zoomed 2.2 to 2.5 times about a fixed spot, so the shapes are drawn sharp at the zoom rather than cropped. The page plays each pair side by side. The rounds are deterministic, so the pairs match.
- **Motions shown:**
  - **The ten advances,** in 316's order, each the level's first 14 s on its phase-1 save with a close-up. Columns' lanes, March's bands, Checkerboard's pairs, Scatter's creep, Stairs' rows, Blocks' heavy shove, Teeth's combs and wall trade, Invaders' squadrons, Locks' Airlock doors and Jostle's creep. On Jostle, the ball knocks crates loose, and they slide, spin and collide.
  - **The decoration on each step,** seen in the close-ups: the glow before a step, the squares off the front faces as a slide lands, the swell as a brick comes into view, and the chips and debris of hits and breaks.
  - **Shove bricks** pushing the field back 4 columns (level 3, at 8 s).
  - **Splitter halves** (level 2).
  - **Explosive fragments** from Cluster's 2 x 2 bricks (level 3).
  - **The boss throwing bricks,** its knock-back on hits and its kill (level 1).
  - **Jostle's boss flinging a crate** (level 10, no ball, from 76 s in).
  - **The Black hole eating bricks** (level 3).
  - **Bricks breaking at the loss line** and the paddle shrinking (level 1, no ball).
  - **A slide pushing a ball,** staged.
  - **Jostle with a build:** Explosion and Multiball on its phase-2 save, many crates loose at once.
- **Left out:**
  - **Invaders' boss throwing a squadron:** tried 56 s in with no ball, and no throw landed in 10 s.
  - **Explosions knocking Jostle's crates:** no explosive brick broke in the Jostle clip.
  - **Burn's cinders, Frag's shard hits and the Cannon's rail:** they throw only the usual debris and swells, and move no brick.
  - **The boss's tremble below 10% HP:** the boss died at the first hits in reach.

My calls:
- **Saves:** each advance on the level's own phase-1 save, the one a player has while its bricks are too tough. The field's own motion then shows with few breaks, and the ball is in play, so the sounds and Jostle's crates come with it.
- **The push is staged:** at the ball's real speed a slide's push is a few units inside one frame and does not read on film. The ball is slowed to 12 units a second so Checkerboard's 4 s slides catch it and carry it.
- **No ball in play for the loss line and Jostle's throw:** the level's own pace brings the field to the line, and the boss into view, without a ball to break them first (`round.held = false`, as in 304).
- **Where the clips live:** in the gallery and out of git, as 304-3's were.

Questions:
1. Is anything missing that you expected to see move?
2. Are the close-ups the right spots and zoom, or should any motion get a different one?
