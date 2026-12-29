---
id: 362
title: Levels 4 to 10's music and backdrops in one mockup
status: done
kind: explore
parent: 318
blocked_by: [320, 321, 322, 323, 324, 325, 326, 327, 328, 329, 330, 331, 332, 333, 334, 335, 336, 337, 338, 339, 340, 341, 342, 343, 344, 345, 346, 347, 348, 349, 350, 351, 352, 353, 354, 355, 356, 357, 358, 359, 360, 361]
---

## Original ask
> An agent that organizes the work into a mockup.

## Intent
One mockup gathering 320 to 361's versions, so the owner can compare each level's three music and three backdrop versions and pick one of each, presented as the demo's three levels' were.

## Done when
- One live page in the ball build gallery (its `M` line in `plan/mockups-ball/index.html`, read the live version first and keep every line), where for each of the seven levels the owner can hear its three music versions and see its three backdrops, behind the level's pattern, and switch between them.
- The demo's three levels are there too, for comparison.
- Presented as `plan/briefs/` says the originals were.
- The link and the questions under `## Notes`.

## Decided
- 318's Decided; `plan/briefs/318-music.md` and `318-backdrops.md` (what to present and how).
- Every version shown; a version that failed its check is shown marked, not dropped.

## Your call
- The layout, and how music and backdrop are paired on screen.

## Pointers
- `plan/briefs/`; 320 to 361's Notes and folders; `plan/317-gallery-better-pattern.md` (the gallery's form).

## Feedback

> Scatter Halftone
> Stairs Stripes
> Blocks Frames
> Teeth Battlements
> Invaders Tracks
> Locks Hazard
> Jostle Braces
>
> Lock these decisions in for these levels and set up the implementation tickets.

(Backdrop picks: Scatter 341 Halftone, Stairs 344 Stripes, Blocks 347 Frames, Teeth 352 Battlements, Invaders 355 Tracks, Locks 358 Hazard, Jostle 360 Braces; "Halftone" read as the backdrop, since the other six are backdrop names. Built as 378. The music is still to pick.)

> Allow me to jump to different sections in the music player for 362.

(Round 2: section jumps in the music player. The backdrops are picked and being built as 378, so the round is about the music; the picks still to make are the seven pieces.)

> Scatter Drift
> Stairs Escalator
> Blocks Freight
> Teeth Jaw
> Invaders Saucer
> Locks Vault
> Jostle Pileup.
>
> Lock in these choices.

(Music picks: Scatter 320 Drift, Stairs 323 Escalator, Blocks 326 Freight, Teeth 330 Jaw, Invaders 334 Saucer, Locks 336 Vault, Jostle 340 Pileup. Built as 380. With both picks made, 362 is done.)

## Notes
Page in the gallery (no separate artifact): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m362-1 (gallery version 1798579317-a01c; page `r/362-1-level-art.html`, its files under `r/362-1/`).

- **Layout (my call):** the Backdrop Mixer on top, the Layered Music desk under it, one level at a time. Level tabs 1 to 10; a level brings its field, its backdrop and its music together, and the backdrop (Today and its three versions, with the three `still.png` side by side as thumbnails) and the music (its three concepts) switch independently in place. Beside each version: its `say`, the tint's swatches and share, and its ticket's Listen for / Look for line. Levels 1 to 3 show the demo's picks only.
- **Desk:** the demo's, with Firestorm and Jackpot fixed (no heat or payoff switchers), a Summary screen button added (bed and hat, as Setup), "Hear the payoff" kept. Music renders in the browser from the repo's kit (`engine.js`, Kindling, Firestorm, Jackpot, the three demo pieces) and each `piece.js`; the desk's `layout` and `cues` helpers, which the repo's engine lacks, are defined in the page.
- **Screen:** each level's `318-field` recording (12 s loop) through `Backdrop.frame`, a CSS bloom (a blurred copy of the lit rects) and CRT; layer toggles, pause, restart. Picks are kept in the browser and shown as a line to copy.
- **Checks:** all 42 passed (`ok: true`), so nothing is marked; a failed one would show underlined in red with its problems.
- **Not seen:** no browser here could open the live page; the same files were loaded in headless Chrome from a local server (level 4 draws over Halftone, the desk builds its lanes). Nothing has been heard.
- **Uncommitted, as the brief says:** `plan/mockups-ball/r/362-1-level-art.html` and the gallery `index.html` (synced to the live version, with the 362 line) are in the working tree; the page's other files are copies of committed ones.

Questions for the owner:
- Which music and which backdrop for each of levels 4 to 10? (Copy the picks line from the page.)
- Does the screen over the desk work for picking, or do you want the three backdrop stills larger, side by side?
- 320 Scatter (4) music Drift: whether the glides read as drift or as out-of-tune wobble?
- 321 Scatter (4) music Halftone: whether the dotted lead reads as a tune emerging (Screen to Solid) or as random blips?
- 322 Scatter (4) music Fog: whether the swelling pad and the never-changing bass eighths read as fog creeping or as a drone that wears?
- 323 Stairs (5) music Escalator: whether the bass's reset at each bar line (up four, back two) reads as a moving staircase or as a drill?
- 324 Stairs (5) music Canon: whether the second voice reads as a canon (the same line a bar late) rather than a muddy harmony, at a lead level the demo's balance forced down to about 0.7 of a single voice?
- 325 Stairs (5) music Shear: whether the rolling accent reads as motion against the beat or just blurs into a busy bed?
- 326 Blocks (6) music Freight: whether the cascade-then-thud reads as one heavy shove landing, heavy without crowding the combo's bleeps?
- 327 Blocks (6) music Piston: whether the long-short stabs read as heavy blocks shoving, or just as a rock riff?
- 328 Blocks (6) music Stacks: whether the domino fill and thud read as a heavy shove without wearing over 12 landings a loop?
- 329 Teeth (7) music Bite: whether the interlock reads as two jaws at 144 bpm, or blurs (the lead's echo, three sixteenths, falls into the gaps too)?
- 330 Teeth (7) music Jaw: whether the silence after each snap reads as the jaw shut or as dropouts (the lead's echo tails lightly into it)?
- 331 Teeth (7) music Zipper: whether the sevenths and wider intervals at the start of each bar read as an open jaw biting shut, or just as clashes?
- 332 Invaders (8) music Descent: whether the four-note falling tick reads as the arcade's march without wearing over 90 s?
- 333 Invaders (8) music Formation: whether the meeting on the stab reads as one hit, or the two voices blur into a scale exercise at the march's quarter ticks?
- 334 Invaders (8) music Saucer: whether the deep vibrato reads as eerie or just out of tune?
- 335 Locks (9) music Airlock: whether the step hit every other bar reads as heavy and mechanical or just as a thud that wears over 100 s?
- 336 Locks (9) music Vault: whether the clanks and the held pedal read as doors shutting and a room sealed, or just as sparse percussion over a drone?
- 337 Locks (9) music Pressure: whether the swell-and-seal every four bars reads as pressure building and releasing, or wears as a repeated whoosh over 92 s?
- 338 Jostle (10) music Rack: whether the 10-beat rack against the bar reads as driving syncopation or as the lead losing the beat?
- 339 Jostle (10) music Billiards: whether the off-grid bounces read as playful or as sloppy timing against the grid drums?
- 340 Jostle (10) music Pileup: whether the colliding stabs read as knocks or as clutter over the tumbling toms at 176 bpm?
- 341 Scatter (4) backdrop Halftone: whether the dot lattice reads as a mild texture or as too busy a grid at full screen?
- 342 Scatter (4) backdrop Contours: whether the lines are visible enough at this mildness, or want a brighter light or a faint fill on the top plateau?
- 343 Scatter (4) backdrop Grain: whether the grain shows enough in a screenshot to set level 4 apart, or wants a higher share?
- 344 Stairs (5) backdrop Stripes: whether the diagonal reads at a glance in a screenshot or needs a slightly higher share?
- 345 Stairs (5) backdrop Treads: whether the staircase lines read as stairs or as a busy fine mesh at screenshot size?
- 346 Stairs (5) backdrop Terraces: whether the zigzag's broad 8-column steps read as terraces, or too close to a checker at a glance?
- 347 Blocks (6) backdrop Frames: whether the frames show enough through the CRT and bloom, or need a heavier line or a higher share?
- 348 Blocks (6) backdrop Masonry: whether the wide head joints still read as a wall rather than spaced bricks?
- 349 Blocks (6) backdrop Slats: whether two stacks of pallets read as a backdrop or as too busy beside the big blocks?
- 350 Teeth (7) backdrop Comb: whether the two stacked combs read as teeth at a glance, or only as staggered dashes?
- 351 Teeth (7) backdrop Saw: whether one line at mid-height is enough to tell level 7 apart in a screenshot, or wants echoes above and below?
- 352 Teeth (7) backdrop Battlements: whether a motif only at the edges gives level 7 enough of its own look in a screenshot, or reads as a decorated wall?
- 353 Invaders (8) backdrop Formation: whether the 2 px sprites read as aliens or as a row of small glyphs (they can look like "$$$$" at 1x); the fallback is a plain 1 x 2 block an alien?
- 354 Invaders (8) backdrop Sprites: whether the crabs read as invaders at the game's zoom (about 21 px wide on screen) or as noise once the CRT blurs them; PX 5 would make them bigger?
- 355 Invaders (8) backdrop Tracks: whether it reads apart from level 1's violet at a glance, since both are dark blue-purple?
- 356 Locks (9) backdrop Bulkheads: whether graphite is distinct enough from the other near-blacks in a screenshot, or reads as no tint at all?
- 357 Locks (9) backdrop Plates: whether copper reads apart from the demo's rust (level 3) at a glance; its hue is 30° to rust's 355°?
- 358 Locks (9) backdrop Hazard: whether the 25%-deep bands, which line up with the bricks' blocks, read as depth behind the doors or as too busy at the walls?
- 359 Jostle (10) backdrop Rack: whether the outlines are visible enough at level 10's zoom, or too faint to count as a motif?
- 360 Jostle (10) backdrop Braces: whether the small strips' dense crosses read as crate braces or as a generic X texture?
- 361 Jostle (10) backdrop Shelving: whether it reads as a warehouse rack or still too near a grid?

### Round 2
Page in the gallery: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m362-2 (gallery version 1798581028-120e; page `r/362-2-level-art.html`, round 1's page with one change, reusing round 1's files under `r/362-1/`).

- **Section jumps (my call):** the timeline under Start music, which showed the piece's sections, is now a row of buttons. Clicking one plays the level's piece from that section's first bar, starting the music if it is stopped; all stems and the heat layers jump together, so the mix and the combo heat carry on as before. The playhead, Bar and Section readouts follow. No bar-level scrubbing: sections are the unit asked for.
- **Not seen:** the inline script passes a syntax check; the page was not opened in a browser here, and nothing has been heard.
- **Uncommitted, as the brief says:** `plan/mockups-ball/r/362-2-level-art.html` and the gallery `index.html` (the new 362 r:2 line, otherwise the live version) are in the working tree.

Questions for the owner:
- Which music for each of levels 4 to 10? (Copy the picks line from the page; the backdrops are already picked.)
- Do the section jumps do what you wanted, or do you want to jump to any bar (click anywhere on the timeline)?
