# 318's backdrop brief: a tint and a motif for each of levels 4 to 10, three versions a level

Written by 319, for the backdrop tickets 341 to 361 (one version each) and for 362, which gathers them into one mockup. Read all of "Shared" and then only your own level's concept. Don't look at the other versions' folders.

## Shared

### The game

BreakIn cremental (Steam name: Bust the Brick) is a horizontal breakout incremental game. The paddle is on the left edge and moves up and down. The field of bricks, with a boss at its far end, comes on toward the paddle the way its level's pattern moves. There are ten levels, each on a pattern of its own. The look is a modern take on arcade and Atari: flat lit colours on a near-black base, squares and never circles, glow only from bloom, and a CRT filter. Every brick is lit magenta (`ca52c9`), the ball is the only white thing, and sky (`00cdf9`) is the player's colour. The rules for all of it are in `docs/art.md` and `docs/palette.md`.

### How the demo's three backdrops were made, and what yours keeps from them

The backdrop is drawn behind everything (`docs/art.md`, the Backdrop row; `src/level/arena.gd`, BACKDROP). From the back:

1. **The level's tint** over the whole screen. A tint is three dark colours: a **background**, a **light** (the vignette and the motif are drawn in it) and a **speck** (the dust, the clusters and the walls). The demo has violet (`0e071b`, `2a2f4e`, `2a2f4e`, level 1), sea (`050f1c`, `0c2e44`, `123448`, level 2) and rust (`120909`, `391f21`, `44261f`, level 3), in `docs/palette.md`, "Level tints". They are darks outside the game's palette, and like the neutrals they never glow.
2. **A stepped vignette:** four rings, each a square (64 units) in at the sides and half one at top and bottom, each 9% further toward the light.
3. **The level's motif:** **its bricks' pattern at half size**, in the light at a set share. Level 1 Columns has a band 1.5 columns wide every 6, at a share of 20%. Level 2 March has, in each empty brick row, two 1-unit lines in dashes 3 columns long every 6, at 49%. Level 3 Checkerboard has a checker of 64 × 64 squares, at 14%. **It steps half the columns the field steps, as the field steps, and slides as the field slides**, so it reads as further away. In the Summary, where the bricks stand still, it goes on stepping on the level's own rhythm.
4. **Dust,** 260 specks drifting toward the paddle at two depths, and **seven clusters** of small squares crawling toward the paddle along the grid's lines. Both thin out by the paddle side.

Levels 4 to 10 today have a demo tint (Scatter, Blocks and Jostle sea; Invaders and Locks rust; Stairs and Teeth violet) and no motif. Each version gives its level **both a new tint and a motif.** The vignette, the dust, the clusters and how the motif moves stay as they are, shared by every level. The harness draws them.

### The owner's feedback on the demo's backdrops, quoted

They were picked on 2026-12-02 in two artifacts. "Level backdrop textures" (https://claude.ai/artifact/7mWmtHGKQ3J1K9GV3jPfBE) showed each idea alone as stills, then the combination. "Backdrop Mixer" (https://claude.ai/artifact/TEPQ6dyrfEcuH9bB5NyPrF) showed the levels moving, with a toggle for each layer.

- The aim: "I need backgrounds for levels that fit with a theme. The background and the theme are very minor to the game." "What I am really looking for is making the background different per level to give screenshots of the game some kind of varience."
- The rule: "All the background is meant to give depth and be fairly mild."
- On depth: "I am trying to get a layerd effect with these. Should we make the motif thinner so it appears further away?"
- On motion: "Have the motif move half the distance as the main content." "The background should be moving even durring setup."
- On scope: "Can you make tint effect the entire game screen, not just the play area?"
- The pick: "I like the look of depth scaling, stepped vignette, motif + Moves, speckle + Moves, clusters + moves, and The relevant tints." Cell noise, dithering, rivets, a drifting band and a drawn grid were offered and left out.

What follows from this for you. Your level must look different from the other nine at a glance, in a screenshot. It must stay mild: far behind the bricks, never competing with them, never glowing. The motif is the pattern's own shape, smaller and slower.

### Your level's pattern

Each concept below says what the pattern looks like and how it moves. For more, read your level's section in `docs/design/levels.md` ("Level n: ..."). Your check draws your backdrop under your level's real field, recorded from the game's rules (`plan/briefs/318-field/<level>.json`, made by `318-field.gd`). Look at its pictures to see the pattern. The clips in `plan/mockups-ball/r/304-3/` show the motion too (in the old order: Scatter `l8`, Stairs `l3`, Blocks `l10`, Teeth `l5`, Invaders `l1`, Jostle `l6`; Locks' `l4` is from before 315 rebuilt it, so the field recording is the one to trust there). For example: `nix develop -c ffmpeg -loglevel error -i plan/mockups-ball/r/304-3/l8.mp4 -vf fps=1,scale=640:-1 /tmp/<scratch>/f%02d.png`.

## The concepts

One per version. Your ticket's title says which you are: "Backdrop for <pattern> (level n), version k". Each concept gives a hue family for the tint and an idea for the motif. The exact colours, sizes, spacing and share are your call. The hue families are spread so that the seven levels' picks can differ from each other and from the demo's three. Keep to yours.

### Level 4, Scatter (341, 342, 343)

Clouds of bricks laid by a halftone dither (an 8 × 8 Bayer matrix) over smooth noise, holes opening a square at a time. The whole field creeps on with no steps.

1. **Halftone (341).** Moss green. A halftone of small squares (a quarter square or less) whose density follows a large, slow field of your own making: faint clouds behind the bricks' clouds.
2. **Contours (342).** Ochre. The same idea as a map. The smooth field drawn as stepped contour lines, a unit or two thick, where it crosses two or three levels.
3. **Grain (343).** Ink indigo, leaning to purple to stay 20° from violet. A sparse, even scatter of single small squares on a fixed lattice, thinned by a Bayer threshold, so the halftone itself shows without clouds.

### Level 5, Stairs (344, 345, 346)

Diagonal bands at 45°, each brick row's band 4 columns right of the row above's, with channels 8 columns wide between them. It comes on by rows, the shear rolling over the rows top to bottom, then bottom to top, never stopping.

1. **Stripes (344).** Olive. The stairs at half size: stepped diagonal bands, each brick row's 2 columns right of the one above.
2. **Treads (345).** Teal green. Only the steps' edges: a thin line along each tread and riser, a staircase drawn in outline.
3. **Terraces (346).** Wine. Broad steps: a band of several brick rows, each band offset from the next, a big zigzag far behind.

### Level 6, Blocks (347, 348, 349)

Big blocks 24 columns wide, tall and short by turns, with a gap at each wall. They move as a heavy shove, landing back to front as if each is knocked on by the one behind.

1. **Frames (347).** Umber. Tall and short blocks at half size as hollow frames, a unit or two thick.
2. **Masonry (348).** Pine. A running-bond wall of big blocks, their faces faintly filled, with a square's mortar between them.
3. **Slats (349).** Graphite, a near-neutral. Horizontal slats, short bars stacked in pairs, a pallet behind each block.

### Level 7, Teeth (350, 351, 352)

Combs of teeth from the floor and the ceiling by turns, each tooth 7/12 of the height long, so the tips overlap. The combs bite and trade walls every half cycle.

1. **Comb (350).** Wine. Thin teeth at half size, from floor and ceiling by turns.
2. **Saw (351).** Lime moss. A sawtooth (a stepped triangle wave) a square thick, running the length of the field at mid-height, the bite line.
3. **Battlements (352).** Steel teal. A crenellated band along the top and bottom walls, notched at half the teeth's pitch.

### Level 8, Invaders (353, 354, 355)

Squadrons of aliens 2 columns wide in files every 3 columns, an alien every 6 squares down a file, a squadron every 15 columns. Each squadron sweeps up and down a square at a time and steps 4 columns toward the paddle at a wall.

1. **Formation (353).** Phosphor green, the arcade's screen. The squadrons at half size: tiny aliens in files, a faint grid of them.
2. **Sprites (354).** Amber. A pixel-art alien built of squares, sparse and repeated, one to each gap between squadrons.
3. **Tracks (355).** Deep indigo, leaning to purple to stay 20° from violet. Dashed horizontal lines at the aliens' row pitch, a dash to each squadron, so the sweeps read as rails.

### Level 9, Locks (356, 357, 358)

Airlocks (315's C Airlock): an A frame and a B door, 6 columns wide each, with a block against each wall, and an empty room behind. The doors shut one after another front to back, meeting in the middle and sealing the rooms, then open back to front, while the field steps.

1. **Bulkheads (356).** Graphite. Pairs of vertical bands at half size, a frame and a door, broken at mid-height by the lane, open.
2. **Plates (357).** Copper. Riveted plates: rows of small squares along vertical seams at the slabs' pitch.
3. **Hazard (358).** Sea green. Hazard stripes in stepped squares along the top and bottom walls, in blocks the frames' 25% of the height, as at an airlock door.

### Level 10, Jostle (359, 360, 361)

Crates of 4, 8 or 12 columns a side, racked on the grid in strips (small, medium, small, large, small, medium), each strip's crates one size. The field creeps on. A hit knocks a crate loose and it slides and spins.

1. **Rack (359).** Wood brown. Hollow squares of 2, 4 and 6 columns a side, in the strips' order, racked.
2. **Braces (360).** Olive. Each crate's face as a cross brace, the X of a wooden crate, built of stepped squares.
3. **Shelving (361).** Ink indigo, leaning to purple to stay 20° from violet. A warehouse rack at half size: horizontal shelf lines, with uprights between the strips.

## The contract

- **Folder:** `plan/mockups-ball/r/<your ticket>/`, for example `plan/mockups-ball/r/341/`. Write only there and in your ticket.
- **`backdrop.js`:** one call, in plain script with no `require`, `module` or `import`, so it runs under Node (the check) and as a `<script>` in a page after `plan/briefs/318-backdrop.js`:

```js
Backdrop.version({
	ticket: 341, name: "Halftone", say: "One sentence on the backdrop, shown under its button.",
	tint: { name: "moss", background: "#rrggbb", light: "#rrggbb", speck: "#rrggbb" },
	share: 0.3, // how far toward the light the motif shows (the demo's: 0.2, 0.49, 0.14)
	motif(fill, v) {
		// v: { cols, rows, size: [w, h], col: 16, row: 32, sq: 64, off }, in the game's units: the grid is
		// cols columns 16 wide and rows rows 32 tall; a brick cell is a column by sq (2 rows). off is how many
		// columns the motif has moved toward the paddle: draw everything shifted left by off * col.
		// fill(x, y, w, h, share?) draws one rectangle in the light; the harness cuts it to the grid.
	},
});
```

- **The tint:** a `name` of its own and three colours, all dark. The background is no brighter than the panel fill `1a1932` and never pure black. The light and the speck are dimmer than the slate `424c6e`, so nothing glows. The light's hue is at least 20° from each demo tint's. The light must show against the background, or the vignette and the motif vanish.
- **The motif:** squares and rectangles only (it can only `fill`). It is the same every time for the same `off` (no randomness: for noise, hash the coordinates). It covers 2% to 55% of the grid at any offset, tiles on as it moves, and moves only by `off`. Draw a little past both ends so no edge shows as it moves. It is drawn at half the bricks' size and under them, so keep it a texture behind the field, not a second field. A `share` per `fill` (at most 0.6) can make a nearer and a further layer.
- **No other files** but the pictures and `check.json`, which the check writes.

## The check

```sh
nix develop -c node plan/briefs/318-backdrop-check.js plan/mockups-ball/r/<your ticket>
```

It loads your version into `plan/briefs/318-backdrop.js`, the backdrop as `arena.gd` draws it, and checks the contract: the tint's brightness and hue, the share, the motif's cover at six offsets, that it moves and that it is the same twice. It writes into your folder:

- `still.png`: the frame at 6 s, the field and the paddle over your backdrop, as Play shows it (with no bloom, CRT, hole or HUD).
- `backdrop.png`: the same frame without the field.
- `strip.png`: four frames, 1.5, 4.5, 7.5 and 10.5 s into the round, each at half size, to see it move with the field.
- `check.json`: the numbers and the problems.

It exits 1 on a failure. It must pass before you finish. **Then look at the three pictures** (Read them). Does your level read as its own place, unlike the demo's violet, sea and rust? Do the bricks stay clearly in front? Is the motif the pattern at half size, and mild? Change it and run the check again until you'd show it to the owner.

## Return format

Under `## Notes` in your ticket, at most 8 lines:

```
- Folder: plan/mockups-ball/r/<ticket>/ (backdrop.js, still.png, backdrop.png, strip.png, check.json). Check: ok.
- <Name of the concept>: tint <name> (background <hex>, light <hex>, speck <hex>), share <n>, cover <lo> to <hi>.
- Motif: <what it draws, in one line>. Tie to the pattern: <how it is the pattern at half size>.
- In the still: <one line on how it reads behind the bricks>.
- Choices beyond the concept: <one or two lines>.
- Look for: <the one thing the owner should judge>.
```

Then set `status: done`. Commit your folder and your ticket together, staging by explicit path.

## For 362: presenting them as the demo's were

The demo's backdrops were picked in the "Backdrop Mixer" (https://claude.ai/artifact/TEPQ6dyrfEcuH9bB5NyPrF, slug d46c13db-7d92-4b05-973c-623f833d5150), after stills in "Level backdrop textures". Present the versions as the mixer did, on the game's real fields:

- **Level tabs** across the top, 1 to 10. For levels 4 to 10, a switch between the level's three versions (and "today", its demo tint with no motif), so they swap in place behind the same field. Levels 1 to 3 show their own, the comparison.
- **The 1280 × 720 screen,** scaled to fit, playing the level's recorded field (`plan/briefs/318-field/<level>.json`, a 12 s loop) over the backdrop. Draw each frame with `Backdrop.frame(Backdrop.canvas(ctx), field, look, t, show)` from `plan/briefs/318-backdrop.js`, where `look` is `Backdrop.versions[ticket]` or `Backdrop.demo(field)`. Imitate the bloom (a blurred copy of the bricks, paddle and ball, screen-blended) and the CRT (scanlines, dark corners) in CSS, as the mixer did, and say so.
- **Toggles** for each layer: vignette, motif, dust, clusters, field, and the paddle and ball (the `show` keys), plus pause and restart.
- **Beside the screen:** each version's `name`, `say`, its tint's three swatches with their hex, and its share. A "your picks" line to copy, as the mixer's.
- **A failed version** (`check.json` `ok: false`) is shown marked, with its problems, not dropped.
- The pictures each version wrote (`still.png`, `strip.png`) can serve as thumbnails or a still view to compare the three side by side.
- **The foot says** that the bricks are drawn flat (no hole, glow or shake), the back wall stands at the grid's edge, and the bloom and the CRT are imitations.
