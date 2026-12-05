# Art

How to build real assets that match the mockups. Colours and what they mean are in [palette.md](palette.md). This file covers size, shape, glow, effects, type and UI. Every value is provisional.

Mockups: [BreakIn cremental look](https://claude.ai/artifact/6Kpd6EhDk1VkAwn1KGsMgk), a canvas with a level (Setup and Play, levels 1–3) and the upgrade screen, [Upgrade map with keys](https://claude.ai/artifact/XetVZauZWvffj7YuEMVCef), the redesigned web (copies, keys, previews, undo) and the upgrade screen at five moments in a save, and [Arena items](https://claude.ai/artifact/Tc24YrZLWS5PihCK51WXMb), the Valve, the Black Hole and Wormhole, the Cannon and its shots, Booster Shot, Pierce, Catch and their ghosts, animated in slices of the arena at base zoom, and [Upgrade web layout](https://claude.ai/artifact/QFYy36HozenJ2MB2NZCSBW), the 89-node web by category region and price band. If this file and the mockups disagree, fix whichever one is wrong so they match again.

The main menu, Settings, the Summary and the end of the demo have no mockup. They are described below as they were built.

**The mockups are behind the docs in these places.** Until they are redrawn, the docs are right:

- Neither screen has a back button. Every screen with a way back gets one, in the same place: the top bar's, which the level screen copies in Setup and the Summary (see [UI pieces](#ui-pieces)).
- The ball in Setup rests against the paddle. It should sit 8 bricks (128 px on level 1) to the right of it.
- The levels are drawn as old layouts. They are now Columns (48 × 12), Pairs (72 × 18) and Checkerboard (80 × 20), each zoomed to fit (see [levels.md](design/levels.md#arena-size)).
- The bumper ghost snaps to a grid cell. The bumper is free-form and doesn't snap.
- Special bricks are a share of the level's bricks, and the mockups' web has "Explosive Chance" and "Bumper Count" nodes, which the game does not have. Counts now come from the copies of the unlock upgrade owned (see [upgrades.md](design/upgrades.md#counts-come-from-ranks)).
- The look canvas's web is grouped by category, with a label over each group and a junction square under the seed. The demo's web has one node per copy of an upgrade, groups by level hanging off a spine through the seed, and no labels (see [upgrades.md](design/upgrades.md#the-demos-web)); option L of the Upgrade web layouts artifact draws it.
- The Booster, the Splitter and the Refresh block are not drawn.
- The Upgrade web layout mockup packs the web onto one grid, every node 40 px from the next. The web now sits in groups, a group's nodes 40 px apart and 108 px or more between groups, laid out as option L of the [Upgrade web layouts](https://claude.ai/artifact/P5LZ8hn6HXkyZaDe4o2w4W) artifact (see [Spacing](#upgrade-screen) and [upgrades.md](design/upgrades.md#the-demos-web)).
- The mockups have none of the ability system. The game draws all of it as this file describes: the Power Brick, drops, the charges in reserve, a charged ball's orange rim and the HUD's ability readout (see [Level screen](#level-screen)), and the catch effect and the Zap's bolt (see [Effects](#effects)). The upgrade screen has three categories; it now has four, Abilities in orange (see [Upgrade screen](#upgrade-screen)). The explosive bricks the mockups show are gone.
- The web shows locked nodes in grey. Only the nodes next to an open one, and a few behind an open key node, now show, dimmed as previews; the rest, and their lines, are hidden (see [Upgrade screen](#upgrade-screen)).
- Nodes and the detail panel show a pip for every rank, and the panel reads "RANK 2/4". Nodes now show a pip per copy owned, and never the max rank; the panel shows no pips and says how many are owned in a note (see [Upgrade screen](#upgrade-screen)).
- The detail panel has no undo. On an owned node it now shows what an undo gives back and an Undo button, and a right click on a node undoes it (see [Upgrade screen](#upgrade-screen)).
- A tray slot reads "1 OF 2 LEFT", and locked placeables are in the tray. A slot now shows pips, and only unlocked placeables are listed (see [Setup](#setup)).
- The combo is one number, its count, drawn as "×12". It is now the multiplier, big, with the count small beside it, and the label names the tier (see [HUD numbers](#level-screen)).
- The legend lists every brick type. It now lists only what is on the board.
- The web view has a legend of the node states, zoom buttons and a "drag to pan" hint. The web has none of them: it pans and zooms by drag, wheel and touchpad only, and an onboarding hint on the top bar says so while the web is too big for the view, until the first pan or zoom (see [Upgrade screen](#upgrade-screen)).
- The mockups have none of the onboarding hints: the HUD's hint line, the swell, the arena hint, the pause line, and the Summary's score, key and hint line (see [Level screen](#level-screen), [UI pieces](#ui-pieces) and [Effects](#effects)). The Summary and the pause panel have no mockup anyway.
- The web's nodes are drawn larger, with the seed larger still, and the top bar has no hint. Nodes are now 96 × 96 tiles on a 136 × 136 pitch, the seed too, with the icon, the name under it and a price strip and no pips (the owner picked variation A of the "Upgrade Square" design canvas; the icons come from the owner's `upgrade-web-v2.html`, which no mockup link holds yet); the screen opens zoomed to fit what shows; and a hint beside the title says how to undo (see [Upgrade screen](#upgrade-screen)).
- A Buy the player can't afford reads "CAN'T AFFORD" in a small font. It reads BUY in the can't-afford look.
- A locked level's button reads "CLEAR LEVEL N TO UNLOCK". It reads "CLEAR LEVEL N FIRST", which fits in the button font.
- Coin pop-ups show over every break, and the coin counter climbs as the hits come. With the Combo upgrade a combo's coins now arrive in the HUD's cash-out when it ends, with no pop-ups (see [HUD numbers](#level-screen)). The combo mockups draw the cash-out at half scale, with the flight arcing up and the counter swelling to 1.35. The game's flight dips toward the arena and the counter swells by the usual 1.15.
- Older coin pop-ups shrink to 30 px and 26 px. They keep their size and dim (see [Effects](#effects)).
- The strong bricks are pale pink. The top HP step is deep violet (see [palette.md](palette.md#brick-hp)).

## Rules

- **Reference frame: 1280 × 720.** Every size here is in whole pixels at that frame. The game scales the frame to the window and keeps the aspect ratio (in Godot: stretch mode `canvas_items`, aspect `keep`).
- **Arena sizes are for a 16-row level.** Things inside the arena shrink or grow with the level's size (see [Arena zoom](#arena-zoom)).
- **Draw shapes, don't paint them.** Bricks, the paddle, the ball, placeables, bars, panels and upgrade nodes are flat rectangles drawn in the engine (`ColorRect`, `Polygon2D` or `draw_rect`). They have no textures, outlines, bevels, gradients or rounded corners. If something does need a texture, make it white and tint it with a palette colour, so every colour is defined only in `palette.md`.
- **Bake no glow.** Halos, shadows and flashes all come from bloom. Lit colours bloom and slate never does: set the bloom threshold above the slate neutrals and push lit colours over it (in Godot: WorldEnvironment glow with HDR 2D on).
- **Squares, never circles.** The ball, particles and the coin glyph are squares. The coin glyph and the bumper are squares turned 45°. The light pool under a blast is round too, because it is light and not an object: as a square it showed edges and diagonal creases.
- **Snap to the grid.** Bricks sit on the level's grid from [levels.md](design/levels.md). Placeable bricks snap to it too. Free-form placeables, such as the Booster and the Cannon, don't snap (see [placeables.md](design/placeables.md)).
- **Bloom target.** The mockups fake bloom with CSS shadows: a tight halo of about 6 px and a soft one of about 15 px around bricks, with a stronger one around the ball. Tune bloom to that at ×1 and let the combo push it higher.

## Level screen

| Element | Size and place | Look |
|---|---|---|
| HUD | x 96–1184, y 10–96 | Three columns: time on the left, combo (Play) or SETUP (Setup) in the centre, coins on the right |
| Arena | 1088 × 524 at (96, 104) | Walls 6 px thick in the level tint's speck colour (`2a2f4e` on violet) on the top, bottom and back. The paddle side is open |
| Grid | 1024 × 512, starting 58 px in from the arena's left edge | Cell 16 × 32 on a 16-row level. The 58 px in front of it is the paddle lane |
| Backdrop | The whole screen, and the grid | Faint and in the level's tint ([palette.md](palette.md#level-tints)), further away the further back, picked in the backdrop mixer (https://claude.ai/artifact/TEPQ6dyrfEcuH9bB5NyPrF). From the back: the tint's background over the whole screen; a stepped vignette, four rings a square in at the sides and half one at top and bottom, each 9% further toward the tint's light; the level's motif (level 1 a band 1 column wide every 4, level 2 two 1-unit lines in dashes 2 columns long every 4 in each empty brick row, level 3 a checker of 64 × 64 squares in strips 8 columns wide), its bricks' pattern at half size, showing 20%, 49% and 14% of the way to the light, that steps half the columns its bricks' group steps and eases in with their slide, and in Setup and the Summary, where the bricks stand still, goes on stepping on the level's own rhythm; dust, 260 specks in the speck colour, half 3 units at 60% drifting 8 units a second toward the paddle a unit at a time, half 2 units at 35% at 4; and seven clusters of 3 to 5 squares of 4 units at 52%, crawling toward the paddle along the square lines 4 steps a second, sometimes turning up or down a square at a crossing. Dust and clusters fade out over the 128 units by the paddle side. All of it moves in every phase; only the pause panel holds it still. Play has no grid. Setup: 2 px lines every 64 units (one square) in the speck colour, with 1 px lines on every cell in the tint's line colour. All of it zooms with the level |
| Brick | A 16 × 64 cell, drawn at 14 × 62 | 1 px gap on every side, so 2 px between bricks. The colour comes from HP or kind |
| Paddle | 12 × 96, 18 units in from the arena's left edge | Body `657392`, with a 4 px cyan stripe on the side facing the board |
| Ball | 12 × 12 | White. In Setup it sits 8 bricks to the right of the paddle's stripe (128 units, so 128 px on level 1 and less on the zoomed levels), at the arena's vertical centre |
| Bumper | 30 × 30, turned 45° | Blue. Free-form |
| Booster | A gate 16 × 96: a 6 px lit cap across each end, the span between in dim blue (`00396d`, unlit), and down its middle a 2 px lit line in 8 px dashes that stops 4 px short of each cap, the line the ball crosses | Blue. Free-form, and it can be rotated. Dashed and dim because the ball goes through it, so it never reads as a wall. Its tray icon is the same gate at 6 × 24 |
| Valve | 12 × 64, or 96 and 128 units long with Valve Size: a 4 px lit face down the side that bounces, and the other 8 px in dim blue (`00396d`, unlit) with lit chevrons on it, 2 px lines 10 units tall and 6 deep, one centred in each 16 units of length, pointing the way a ball may pass | Blue. Free-form, and it can be rotated. The solid face is the wall and the chevrons the way through, so which side bounces reads at a glance at any angle. While it cools after a bounce the face and chevrons are dim blue, and the face fills back in lit from its middle toward both ends over the cooldown, so the lit share is the time gone. Its tray icon is the same at 6 × 24 with one chevron |
| Black Hole | 24 × 24: a 3 px lit frame round a base-colour inside, with a 4 × 4 lit square at its centre. Its pull reaches 160 units from its centre | Blue. Free-form. Hollow, so a ball held in it shows. The pull is drawn as three 1 px square rings of dim blue (`00396d`, unlit) under the bricks, each falling in from the edge of the reach (320 units across) to the frame over 1.5 s, faster as it goes (its size drops with the square of the time), one every 0.5 s. Each shows half the pull's strength where it is, 50% × (1 − its half-size ÷ 160) on screen (see "Fading"), so a ring comes in from nothing and the reach has no hard edge. In Setup too. Its tray icon is the frame and its centre square |
| Cannon | 64 × 12, lit, with a 4 px base-colour bore down the middle of the 24 units at its firing end, open at that end | Blue. Free-form, and it can be rotated. The solid end is the breech and the two lit rails beside the bore the barrel, so the open end shows which way it fires (right, unturned). Its tray icon is the same at 24 × 6 |
| Cannon shot | 6 × 6, half the ball's side | Lit blue: a placed item's product, never white, so it is never taken for a ball. 3 trail squares behind it, 8 units apart, from 5 to 3 units and 40% to 10%. Over the bricks and under the balls. A shot that passed a Booster with Booster Shot owned is charged: a 1 px lit blue frame a unit out from it (10 units across), the base colour in the gap, and 5 trail squares |
| Placeable brick (Splitter) | A brick cell, drawn like a brick | Blue, so it can't be mistaken for a brick that pays |
| Block that never breaks, acting when hit (Refresh) | A brick cell, drawn as a 3 px blue rim round two base-colour panes stacked 3 px apart | Hollow so it can't be mistaken for a Splitter. While it cools it is drawn in dim blue (`00396d`) instead of lit. Its tray icon has the two panes too |
| Power Brick | A brick cell, drawn like a brick | Orange, the Abilities colour, as every special brick but the tough one is drawn in its kind's colour |
| Drop | A 16 × 16 square, moving toward the paddle side | Lit orange. Drawn over the bricks and items it passes through and under the balls |
| Charges in reserve | Ball-sized white squares in one column up the strip behind the paddle, from the bottom wall, 1.5 ball sizes apart. About 25 fit on a 16-row board; past that the column runs out of room and only the HUD's count shows them | Lit, without the ball's extra boost, so none passes for a ball in play. The charge on the paddle is drawn as the ball |
| Caught balls (Catch) | The first on the paddle's face, at its centre, where a waiting ball sits; the rest in one column up the strip behind the paddle from the top wall, 1.5 ball sizes apart. A charge waiting on the paddle keeps the face, and then every caught ball is in the strip | White, as balls. The one on the face is drawn as the ball, with the Guide line from it; the ones in the strip are lit without the ball's extra boost, as charges are. Charges stack from the bottom wall and caught balls from the top, so the two never mix. While the catch is held (right click or Shift) the paddle has a 2 px lit cyan lip at each end of its face, standing 8 units out, so it reads as a cup |
| Charged ball | The ball, with a 2 px rim round it | The ball stays white and the rim is lit orange. A fired ball has it until its charge is spent; the charge waiting on the paddle has it once an ability is selected, and a plain ball (no ability unlocked) has none |
| Placement ghost | Same as the item | Where it fits: fill `00396d`, a 2 px dashed blue border and no glow. For an item that snaps, the cell under it gets a cyan fill at 12% and a 1 px cyan border at 50%. Where it does not fit: fill `891e2b`, a dashed `ff0040` border, and the cell in red instead of cyan. A snapping item whose cell is off the board is drawn at the cursor. The ghost keeps what tells the item apart, in its border's colour: the Valve's face and chevrons, so the way through shows while it turns; the Black Hole's centre square, with its reach as a 1 px dashed square 320 units across at 35%; and the Cannon's bore, in the base colour. The held item is drawn from the press on and above everything else on the screen; outside the arena frame (over the tray and the footer) it is in the look of one that fits, because nothing has refused it yet |
| Footer | x 96–1184, y 644–700 | Play: level number and name, a legend with 6 × 22 swatches of every HP step up to this board's toughest brick and of its coloured special bricks (a tough brick shows as its HP step), SCORE as "<score> / <target>". Setup: the placeable tray, a count of this run's special bricks, Start (see [Setup](#setup)). Summary: empty. The back button of both is top left, where the top bar has it |

**HUD numbers:** a 12 px Silkscreen label in secondary text with 2 px letter spacing. Below it a 68 px Jersey 10 number (the combo's ×N is 84 px), and below that a 6 px bar. Each bar is lit over the dim shade of its meaning: the timer is 220 px of green over `1e6f50`, and the combo window is 160 px of the combo's fire over `8a4836`.

- **Combo.** The big number is the multiplier, "×3", centred: it is what the player chases, and it changes every few hits. The count, which changes on every hit on a level brick and every break, is a 36 px number 10 px to its right (y 36–76). Both are lit in the numbers' fire (palette.md, "Combo heat"), which runs behind the ramp and stops short of orange: gold to a combo of about 7, amber by 46, and from 66 held at `f99414`, between amber and orange. The window bar runs the whole ramp to red: gold as a combo starts, amber by a combo of 19, orange by 72, red from 160. With no combo running the big number is "×1" in `8a4836`, unlit, and the count is hidden. The whole column is hidden until combos are bought. The numbers punch (`LevelHud`'s constants):
  - **Kick.** Every hit swells the count to 1.3 times its size from its left end, settling back in 1/7 s.
  - **Slam.** A multiplier step swells the ×N to 1.7 times from its centre, settling over 0.25 s with an ease out, so it holds big and drops at the end. The count moves right with it, 10 px clear of its edge; for that moment the ×N covers the label and the bar.
  - **Tremble.** Above heat 0.45 (a combo of 34) the count shakes by up to (heat − 0.45) × 8 px each frame, 4.4 at the top; half that under reduce flashing.
  - **Tier.** The label reads "COMBO · HOT", the tier word in 16 px Silkscreen lit in the numbers' fire and the rest in secondary text, centred together: WARM from a combo of 5, HOT from 25, BLAZING from 60, MELTDOWN from 120. Under 5 it reads COMBO.
  - **Running out.** With less than 30% of the window left the bar's fill is off for half of every 0.16 s, the dim track still showing. Reduce flashing keeps it steady.
  - At ×200 and a count of 999 the two together are about 200 px wide (x 565–770 at rest), well inside the centre column.
- **Low timer.** At the low-timer mark the bar turns red. The number stays green: red is never a number.
- **Coins** are the coins of the round on screen, so 0 in Setup. The balance is on the upgrade screen. With the Combo upgrade the counter leaves out the running combo's coins: they arrive when it ends, in the cash-out (combo-effects.md, G2; `LevelHud`'s `CASH_*` and the constants after them). Times are from the combo's end:
  - **Grow, 0–0.3 s.** Copies of the ×N and the count swell to 1.3 and 2.6 times, easing out, and tremble by up to 3 px.
  - **Smash, 0.3–0.45 s.** They rush together, easing in, to the point midway between them. As they meet, the bloom kicks to at least 0.7 and the shake rises to at least 0.3. A square ring of the combo's fire grows from 40 to 220 px with a 4 px line over 0.3 s, and 20 fire squares burst out.
  - **The number, 0.45–0.85 s.** One 68 px Jersey number takes their place: the combo's coins, its points × its multiplier, gold and placed bricks counted at their worth. It is slammed in at 2.2 times and settles to 1.5, trembling by up to 6 px and steadying. It is in the numbers' fire.
  - **Fly, 0.85–1.45 s.** It flies to the coin counter's digits, sagging 36 px toward the arena on the way, shrinking to 1 and cooling to gold. On landing the counter takes it and swells, and 14 gold squares burst there.
  - **No sum.** No "+", "=" or total preview is shown.
  - **Small combos.** A combo that never reached ×2 lands at once.
  - **A new combo.** One that starts during a cash-out shows its ×N, count and bar 21% of the way to their unlit colour, and comes back to lit as the number flies.
  - **A second end.** A combo that ends mid-cash-out lands the earlier one at once.
  - **The round's end.** A combo still running is cashed out (one under way lands at once), and the Summary's panel waits for it: 1.65 s after the end instead of half a second.
  - **Reduce flashing** drops the bloom kick and halves the shake and trembles.
  - **Where it draws.** The ring and squares are on the HUD's own layer, over everything in it. That layer is not clipped to the arena and not shaken.
  - **Without the Combo upgrade** the counter shows the round's coins as they come.
- **In Setup** the centre column is SETUP in lit cyan over two hint lines in secondary text: how to place and remove once a placeable is unlocked, and how to turn once one that turns is (the Booster, the Valve or the Cannon); otherwise how to start and how to move the paddle. The time label reads "TIME", as in Play.
- **Waiting to launch.** In Play, while the ball sits on the paddle, the combo column gives way to two hint lines: how to launch (a click or Space) and how to move the paddle. They go when the ball leaves. Once an ability is unlocked the first line reads "Click or Space launches · Q / E or the wheel picks the ability".
- **A hint on the HUD.** While an onboarding hint (see [design.md](design.md#onboarding)) has the HUD's line, the centre column shows it in the Lead style (16 px Chakra Petch semibold, primary text), centred in 528 px at y 50, and the screen's own text moves down to y 72 and keeps one line. When the hint is the screen's own first line made primary (the drag and launch hints), the second line follows under it, so nothing is said twice. In Setup the column then reads SETUP over the hint and one line.
- **Guide line.** With the Guide upgrade, while the ball sits on the paddle, a dashed line runs from the ball along the way it would launch, bounces included with Guide Bounces: player cyan at half opacity, 2 units thick in dashes 6 long (`LevelArena.GUIDE_*`), drawn under the ball. It moves with the sway every frame and goes when the ball leaves. A charge waiting on the paddle has it too.
- **Ability.** In Play, a readout of the selected ability and the charges held, the one waiting on the paddle included, such as "ZAP ×2": an ABILITY tag at y 3 over a 36 px number at y 36–76, both right-aligned to x 376, the inner end of the time column. The number is lit orange while a charge is held, dim orange (`c64524`) at none, and swells when the count goes up. It shows only once an ability is unlocked or a charge is held; with charges and no ability it gives the count alone.

### Setup

- **Tray slot:** 56 px tall, panel fill, a 2 px blue border. It shows the item's shape (24 px, lit), its name in 14 px Chakra Petch semibold, and one 8 px pip for each one allowed, lit while it is still to place. With all of them placed the border goes grey and the shape dim. Under the cursor the fill turns `00396d`. Only unlocked placeables have a slot; with none, the tray is empty. The tray takes the room the footer's other pieces leave, and scrolls when its slots need more: back and forward icon buttons (`PREV` and `NEXT` glyphs) appear at its ends only then, each disabled at its end, and step it so the next slot cut off on that side comes fully into view. The wheel over the tray does the same while nothing is held. Slots cut off at an edge are clipped there. A tray that fits clips nothing, so a slot can swell (see [UI pieces](#ui-pieces)) past its edge while a hint points at it: the first Setup with an item to place, until one is placed.
- **This run:** a "THIS RUN" tag over the count of each special brick rolled for this attempt, each with a 6 × 18 swatch (a tough brick's is the 3 HP step), in as many columns as keep it to two rows, 12 px apart.
- **Start:** the primary button with a triangle, at the right end. Space and Enter do the same.
- **Backdrop:** the cell lines of the table above, so a snapping item's cell can be seen.

### Summary

A panel 880 px wide, centred over the arena, which stays as the round left it. It appears half a second after the round ends, so the last hit is seen, or 1.65 s after when the round ends on a combo of ×2 or more, so its cash-out lands first (HUD, "The round's end"). From the top:

- a tag with the level's number and name
- how the round ended in 56 px Jersey 10: LEVEL CLEARED in lit cyan when the score reached the target, otherwise TIME UP, BALL LOST or BOARD EMPTY in primary text
- on a clear, a hint line: the level that was just unlocked, or "Every brick broken" for a clear that broke them all. On a round that fell short, the line is an onboarding hint in the Lead style (16 px Chakra Petch semibold, primary text) when one is due, and otherwise there is none
- at the right of the head, beside the title: on a round that fell short, a SCORE tag over "<score> / <target>" in the 36 px number style, as Play's footer has it, over a 240 × 6 bar filled to the score's share of the target. The bar is primary text over the walls' slate (`2a2f4e`), not a hue: the palette gives the score no meaning of its own, and cyan is the player's and the clear's. On a level's first clear, "+1 KEY" in the 36 px number style with the key glyph, gold, and the first time an onboarding hint under it, right-aligned in the Lead style
- the tally, in two columns 32 px apart. The left column has one row for each kind of brick broken: a 6 × 18 swatch, the name, the count, and what the row paid as a small gold price. Then, if any hit left a level brick standing, a "Hits" row with the 2 HP swatch, their count and the points they scored. Placed bricks and placeables are not listed. The right column starts with one row per combo that reached ×2 or more, in order: "Combo ×<multiplier>", the bricks in it, and the bonus it added on top of the brick and hit rows as a small gold price. At most 3 such rows: past 3, the two with the biggest bonus keep their rows and the rest share an "<n> more combos" row with no count. There are no other rows, and none without a price: the round pays only its hits, bricks and combos (see [overview.md](design/overview.md#coins)). The prices add up to the total. Rows appear one by one, each with a tally tick
- COINS and the round's total in 68 px gold, counting up
- Retry and Upgrades, as a selection (see "UI pieces"): the selected one is primary, the other secondary. After a clear with a level after it, Next stands in Retry's place. Where Retry would come first and a node of the web can be bought, Upgrades comes first instead. The selection starts on the first, so Space or Enter takes it

The back button sits where Setup and the top bar have it and does what Upgrades does.

### Pause

During Play, Esc or the window losing focus pauses the round. The arena and its effects hold still under a panel 480 px wide, centred over the arena: PAUSED in the title style, then Resume, Retry and Upgrades as a selection that starts on Resume. Esc resumes too. Retry and Upgrades drop the round and pay nothing, and a line under the buttons says so: "Retry or Upgrades ends the round with nothing paid", centred, in 14 px Chakra Petch, secondary text. There is no mockup.

## Arena zoom

Levels have different grid sizes (see [levels.md](design/levels.md#arena-size)). The sizes in the table above are for a 16-row level.

- **Fixed on screen:** the arena frame and its 6 px walls, the 1024 × 512 grid area, the 58 px paddle lane, the HUD and the footer. They are the same at every level size.
- **Zoomed:** everything inside the walls is drawn at zoom = 16 ÷ rows. That covers bricks and their gaps, the backdrop grid, the paddle and its distance from the edge, the ball and its trail, placeables, ghosts, and every effect: particles, shockwaves and the combo's mark, step flare and chain line. By the owner's rule an effect scales with the level, zoomed out on a level that is zoomed out and zoomed in on one that is zoomed in. On an 18-row level a cell is about 14.2 × 28.4 px. The combo mockup showed only 16 rows, so on level 1 (zoom 133%) the combo's effects are a third bigger on screen than the mockup's, and on level 3 (80%) a fifth smaller.
- **Not zoomed:** text. Coin pop-ups, the arena hint and the milestone stamp keep their size so the pixel fonts stay sharp. Nor is the shake, which is in screen pixels.
- **Whole pixels only hold at 16 rows.** At other sizes the zoomed shapes land on fractional pixels, and that is accepted.
- **Small sizes.** As the row count grows, the 1 px gaps between bricks and the bloom halos fade out first. A ceiling on level size is an open question in [design.md](design.md#open-questions).

## Effects

Effects take the colour of whatever made them. Sizes below are at their peak, in pixels on a 16-row level. Ease effects in and fade them out. Every number here is a named constant at the top of `src/level/fx/fx.gd`, and all of them are first values, not yet tuned by play.

- **Fading.** A lit colour shows at the full brightness of its hue however far it is pushed, so lowering its alpha shows nothing until the last frame. An effect fades by brightness first: it glows less and less, and only then turns see-through. Alpha is not what shows either: 2D is blended in linear light (HDR), so over the dark backdrop an alpha a shows about √a of the way to the colour (15% shows 40%). Where a share on screen matters (the chain line, the milestone stamp, a faint combo in the HUD) the share below is what shows, and the code draws at its square (`Fx.SCREEN_GAMMA`).
- **The combo.** Effects grow with the combo. `heat` is how far the combo is up its curve, from 0 to 1: ((count − 1) ÷ 159) to the power 0.5, which is 0.26 at a combo of 12, 0.41 at level 1's 28, 0.75 at level 2's 90 (each level's usual best with every upgrade) and 1 from a combo of 160 on. Level 3's best with every upgrade is 100 to 250 and reaches 640, since a hit that breaks nothing grows the combo too, so its big rounds spend much of their time at full heat. At full heat a burst has twice the squares, shockwaves are 1.3 times as big, squares fly 30% further, and a blast's or a Zap's shake is twice as strong. The bloom follows the heat up to 70% of its range and the rest is left to flashes, so a blast still lights the screen at the top of a combo. The bloom falls back in half a second when the combo or the round ends. The mockup shows a combo of 12.
- **Layers.** The light pool is under the bricks. The combo's chain line is over them, and squares and shockwaves are over that. Pop-ups are over those, and the trail and the ball are on top of everything, so no effect covers a ball. Everything is clipped to the inside of the walls. The cash-out's ring and squares (see [HUD numbers](#level-screen)) are the HUD's, drawn over it, unclipped and not shaken.

| Effect | Look |
|---|---|
| Brick break | 8 squares of 3–5 px in the brick's colour, each with a 1 px base-colour rim so it shows over bricks of its own colour. A ball's break throws them back the way the ball came, into the open; a blast's fly away from the blast and a Zap's along the row. A special or placed brick throws twice as many. A brick a ball broke is also filled once more for 0.08 s, swelling by 8 px |
| Combo mark | In a combo, a ball's hit adds the combo's mark, in the combo's fire (gold to red, palette.md): a ring and squares, 0.35 s. On a break it is a 40 px ring with a 2 px line as the combo starts, 120 px with a 5 px line at the top, and up to 10 squares thrown 1.6 times as far as the brick's own. A hit the brick holds has it at 0.6 of that (ring, line and squares), the squares thrown off the face that was hit; not on a placed brick, whose hits don't grow the combo |
| Doublings | From a combo of 40 the mark has one more ring for each doubling of the count (40, 80, 160, 320, 640): ring i is 24 px further out than the mark's, with a 2 px line, and lasts 0.35 + 0.06 × i s. They share the marks' list of 48, so in a burst at a combo of 640 the oldest go first |
| Chain line | A line of the combo's fire joins the combo's ball hits in order, from brick centre to brick centre, so the path that built it shows. It is 2 px wide as the combo starts and 6 px at the top, unlit, a new link showing its full colour and each fading on screen in a straight line to nothing 1.2 s after the hit at its newer end, with an 8 px square on each joint that makes its caps and joins square. It keeps the newest 64 points, and it is gone the moment the combo ends. A blast's or a Zap's bricks add no point (they burst round the ball's hit that set them off), nor does a hit a placed brick holds. A Booster or a Valve that feeds the combo shows as a tight knot of short links |
| Milestone stamp | When a combo reaches 10, 25, 50, 100, 150 and every 100 after 150 (not 200), the game freezes for 0.08 s (unless a freeze ended under 0.4 s ago), the bloom is kicked to the top, and the shake is raised to at least 0.7 (past the breaks' cap). Every milestone count is a multiple of 5, the hits a multiplier step takes, so it is also a step: the step's plus and the HUD's slam come on the same hit. The count is stamped behind the bricks, centred in the arena: 360 px Jersey digits with "COMBO" over them (32 px Silkscreen, 8 px spacing), in the fire's text colour, unlit: full on screen through the freeze, then receding fast and easing out. It is meant to show √(1 − u) ÷ (1 + 2.25u) of its colour, u the share of the rest of 1 s gone (the formula gives 0.54 at 0.32 s and 0.22 at 0.72 s), and is drawn at the square of that (see "Fading"); measured on screen it shows 0.56 and 0.21 at those times. It shrinks from 1.5 times its size over the first 0.12 s. The stamp is not zoomed, like every text. The inside of the arena flashes fire at 12% for 0.25 s, and a 2 unit square shockwave of fire grows from the ball from 16 to 2200 units over 0.75 s. Reduce flashing drops the flash and the bloom kick and halves the shake |
| Brick hit that holds | By a ball: the brick is filled once more for 0.15 s, swelling by 6 px, and 6 chips fly 14–60 px off the face that was hit. By a blast or a Zap: 3 chips, every way |
| Explosion (a Blast going off) | Two square shockwaves: 96 px with a lit 3 px `ff5000` border, and 160 px with an unlit 2 px `c64524` border at 40%. Under them, an orange light pool 360 px wide, round: 24% at the centre, fading to nothing at 68% of the radius. 24 squares of 3–6 px spread 24–120 px out, fading with distance; two thirds are orange and a third take the colour of the bricks it hit. All of it grows with the blast's reach. An explosion also shakes the screen, freezes the game for 0.05 s and flashes |
| Zap going off | An orange bolt along the stretch of row the Zap reaches, 10 px thick, thinning out over 0.3 s, with a shake and a 0.035 s freeze |
| Catch | Where the paddle caught a drop: a 48 px orange ring with a 2 px line and 6 orange squares thrown into the open. No pop-up, no freeze and no shake. A missed drop has no effect |
| Moving level | A moving level's step (a group of its bricks, every few seconds; all three levels move, see levels.md) in three beats. Groups that step on the same tick of the rules slide and land together. Warning: for 0.4 s before it, a 3 unit strip down the paddle-side face of every brick of the group about to step goes toward the primary text colour (60% at the step) and gains bloom (lit at 4 + 8, up from 4), holding while the step waits (for a ball, or a placed brick it would push onto a brick). Slide: the rules move it at once, and everything that moved is drawn from as many columns back as it stepped (16 units each), easing out to its place over 0.12 s; a brick coming into view is cut at the back wall. The picture lags the rules, so a ball may meet a face drawn up to a step behind but never passes through a drawn brick. Land, as the slide ends: the shake raised to at least 0.5 (about 2 px; the heat does not grow it), 3 squares off each moved brick's paddle-side face in its colour, thrown toward the paddle as a hit's are, a brick just come into view filled once more in its colour for 0.5 s, swelling by 6 px, and place item at 0.7 pitch. The constants are Fx's SHIFT_ |
| Valve | Passing: its chevrons flash, glowing twice as wide for 0.15 s; no squares. Bounce: the item's outline growing by 18 px over 0.25 s and 4 blue squares off the face. It then cools (see [Level screen](#level-screen)), and as it closes again the face flashes once, swelling by 6 px over 0.15 s. No pop-up, freeze or shake |
| Black Hole | Capture: a 2 px blue ring closing from 72 to 24 px onto the frame over 0.15 s. Hold (0.5 s): the ball sits at the centre, over the frame; the frame glows twice as wide; and a dashed blue line in the Guide line's look (2 units thick in dashes 6 long, half opacity) grows from the frame to 64 units along the way the ball will leave. Launch: the item's outline growing by 18 px over 0.25 s and 8 blue squares thrown along the ball's way. The speed it gains shows as the longer trail of a boosted ball. No pop-up, freeze or shake |
| Wormhole | While the ball is held, every Black Hole that will send it or a copy of it out is lit as the one holding it and grows the dashed line too, so the exits show before the balls do. As it leaves, the entry swallows it: a 2 px blue ring closing from 24 px to nothing over 0.15 s (not on an entry that is also an exit). Each exit has the launch, and a copy also has the Splitter's 72 px blue ring at the new ball |
| Cannon firing | A 2 px blue ring growing from 8 to 32 px at the muzzle over 0.15 s, 3 blue squares thrown down range, and the bar kicked 3 units back along its length, easing home over 0.12 s. The hit that fired it has the item's outline and squares, as on any item. No shake |
| Cannon shot ending | In a brick or at the back wall: a 2 px blue ring growing from 8 to 24 px over 0.2 s and 3 blue squares thrown back the way it came. At the open side it just goes. The bricks it pierces break as a ball's pierce does, and the one it stops in takes its hits as from a ball |
| Booster Shot blast | On every brick a charged shot hits: a 32-unit square, its 2 px lit blue border growing from 16 to 32 units over 0.08 s, filled blue at 25%, gone by 0.25 s. Each level brick it covers shows a blast's hit or break. A break's shake; no light pool, freeze or flash, since one goes off on every brick a charged shot touches. Blue, not orange: it is the Booster's and the Cannon's, not an ability's |
| Pierce | A brick a ball goes through breaks as a ball's break does, swelling included, but its squares are thrown on along the ball's way, out of the far face, in half a break's spread, so it reads as a punch through. One combo mark and one point on the chain line for each brick pierced, however much HP it had. Pierce left is not drawn: it is at most 3, it fills again at the paddle, and a ball that has run out shows it by bouncing |
| Ball caught (Catch) | A 2 px cyan ring closing from 34 to 12 px onto the ball over 0.15 s, in place of the paddle hit. The ball slides to the face's centre over 0.1 s, or into the strip when the face is taken. Release: the ball on the face leaves with the paddle hit; the next caught one takes the face at once and leaves 0.15 s later down the same line, until none is left. A charge fired with caught balls (Power Efficiency) leads them, each with the charged rim |
| Bricks brought back (Refresh) | The block flashes blue, swelling by 6 px, and on each brick that came back a 2 px blue outline closes in from 6 px out over 0.5 s while the brick flashes in its colour. No pop-up |
| Gold brick, hourglass brick, Splitter | A 72 px ring with a 2 px line, in gold, green or blue. The hourglass adds a green "+5s" pop-up under its brick, and at least a text height under its coins: a top-row brick's coin pop-up has no room above it and sits lower. The Splitter's ring is at the new ball |
| Multiplier step | A plus of the combo's fire at the brick over 0.35 s: arms from 16 to 300 px across (the vertical arm 0.6 of that), their line thinning from 6 to 2 px, round a 24 px square that shrinks to nothing; and a small flash. Nothing else draws a plus |
| Bumper, Booster | The item's own outline, growing by 18 px over 0.25 s, and 4 blue squares (more off a boosted ball). The Booster's outline only widens, by 18 px a side, as the ball goes through, and its squares fly on the way the ball goes |
| Paddle hit | A 34 px cyan ring and 5 cyan squares |
| Ball lost | On the edge it left through: a red 72 px ring and 12 red squares. A red bar 10 px wide runs down the open side for 0.4 s. A shake |
| Time up | A green 72 px ring and 12 green squares at every ball |
| Level cleared | Three cyan rings (300, 600 and 900 px) from the last brick, 40 cyan squares, a shake and a flash |
| Coin pop-up | 36 px gold Jersey 10 with a 3 px base-colour rim, so it reads on a brick of any colour. Only outside a combo: a combo's coins arrive in the HUD's cash-out instead, so with the Combo upgrade they are rare. One pop-up carries everything a frame pays, above the first brick that broke. It rises 40 px over 0.9 s and fades. Older pop-ups keep their size and dim to 60%, then 35%, unlit. Coins from a brick within 60 px of a pop-up under 0.3 s old are added to it, so numbers don't pile up |
| Arena hint | An onboarding hint in the arena ("CATCH IT", "CLICK TO FIRE ZAP"): a pop-up's text, 36 px Jersey 10 with the 3 px base-colour rim, in lit ability orange, that holds still, stays lit and never fades or blinks. "CATCH IT" rides centred 10 px above the drop as it falls; the fire hint starts 10 px right of the charge waiting on the paddle, 10 px above it. Either goes 10 px under its thing when there is no room above, and stays inside the walls. Its size is in screen pixels, as the pop-ups' is, so it reads at every zoom |
| Ball trail | 7 squares behind the ball, 13 px apart, shrinking from 11 to 5 px and fading from 44% to 8%, along the path the ball took. It's white because it's part of the ball. A boosted ball's trail is longer by its boost |
| Shake | Up to 8 px, in whole pixels. Strengths add up and the offset goes with the square of the total, so one break isn't felt and a Blast is. A break adds the same at any heat, and breaks alone stop at a strength of 0.3 (under 1 px), so a stream of them hums rather than pins the shake at its top; blasts, Zaps and a lost ball still add past it |
| Freeze | Only an explosion and a Zap freeze the game, and never twice within 0.4 s |
| Flash | A kick on top of the bloom that dies away at once. It has no colour of its own |
| Reduce flashing | Drops the light pool, every flash and the lost ball's red bar, caps bloom and halves the shake. The Zap's bolt is unlit, and a hit brick's flash is no brighter than the brick. A hint's swell goes half as far. A Valve's flashes and a holding Black Hole's frame are no brighter than the item. Shockwaves, squares, pop-ups and the trail stay |

No effect yet: a wall bounce, and the Shockwave upgrade (the ball it throws leaves with a longer trail). The HUD's numbers swell for a moment when they go up, and an upgrade node swells when it is bought.

At most 600 squares are alive at once, and one frame's breaks share 240 new ones evenly, so a Zap sparkles along its whole stretch of row.

## Type

| Font | Use | Sizes (px) |
|---|---|---|
| Jersey 10 | Numbers, titles, big buttons, pop-ups | 84 combo ×N, 68 HUD numbers, 56 screen title, 46 panel title, 36 buttons and pop-ups |
| Silkscreen | Labels, tags, prices on nodes. All caps | 11–16, letter spacing 1–2 |
| Chakra Petch | Names and body text | 14–18 semibold for names (12 on an upgrade node), 16 on a 22 line for descriptions |

- All three come from Google Fonts under the SIL Open Font License. Commit each font file together with its licence.
- Jersey 10 and Silkscreen are pixel fonts. Turn antialiasing off for them and round each size above to the nearest one where every stem renders at the same width.
- **The sizes that exist.** Jersey 10 has even stems at 19, 37, 56, 75 and 93 px (multiples of 56 ÷ 3), so the sizes above come out as 93 combo, 75 HUD numbers, 56 screen title and 37 for panel titles, buttons and pop-ups. Any Jersey size in this file rounds the same way through `UiTheme.number_size`: 40 and 46 give 37. Silkscreen has even stems at 8, 16 and 24 px; 8 can't be read through the CRT, so every Silkscreen label is 16 and the two tag styles differ only in letter spacing.
- Lit numbers (time, combo, coins, prices) bloom like lit shapes. Labels and body text use the text neutrals and don't bloom.

## UI pieces

| Piece | Look |
|---|---|
| Panel | Fill `1a1932`, a 2 px `424c6e` border, square corners, about 20 px of padding |
| Primary button | Cyan fill, base-colour text in 36 px Jersey 10, 56 px tall |
| Secondary button | A menu button that isn't selected: base fill, a 2 px cyan border, primary text, the same size and font. No mockup |
| Button states | Hover is a brighter lit fill on a primary button and a dim cyan fill on a secondary or icon button. Pressed is a plain, unlit cyan fill with base-colour text and icon on every button: primary, secondary, icon and option. Keyboard focus is a 2 px `92a1b9` outline 4 px outside the button, except in a selection. Toggles and sliders have no hover look. No mockup |
| Selection | The menus' (main menu, Settings, Summary, the end of the demo) one selection: the arrows or the mouse (hover takes the focus) move it, and it is the focus. No focus outline and no separate hover look. The selected button is drawn primary and the others secondary; on Settings the focus cursor shows it |
| Disabled button | Fill `2a2f4e`, text `92a1b9` |
| Can't afford | No fill, a 2 px danger outline, primary text. It can still be pressed: it plays the "can't afford" sound and buys nothing |
| Icon button | 44 × 44 with a base fill and a 2 px border: cyan when it can be used, `424c6e` when it can't |
| Back button | An icon button with a left-pointing arrow, for the mouse. Esc does the same, so it takes no keyboard focus. It has no tooltip. It is at the same spot on every screen that has one: x 24, centred in the top 84 px (`UiTopBar.BACK`). The level screen has no top bar and puts its own there in Setup and the Summary, over the empty corner left of TIME; Play has none |
| Top bar | 84 px tall, x 24–1256: the back button, then the screen's title in 56 px Jersey 10. The upgrade screen and Settings share it |
| Focus cursor | On Settings, a lit cyan triangle 12 px to the left of the focused control, or of its row. It is the only sign of the selection there, since a toggle's fill means "on" |
| Toggle | A 44 × 44 square with a 2 px cyan border: base fill when off, lit cyan fill when on. Its label sits to the right in primary text |
| Slider | A 6 px track in `2a2f4e`, lit cyan from the left end to the grabber. The grabber is a 16 × 28 cyan rectangle. The row is 44 px tall, so it meets the hit target |
| Dropdown | The secondary button's look at 44 px tall, in 18 px Chakra Petch semibold, with a chevron. Its list is a panel with 44 px rows and a cyan dot beside the chosen one. No mockup |
| Tooltip | A small panel with 14 px Chakra Petch text |
| Icons | Flat filled shapes or 2.5 px strokes in the text colour. No emoji or font glyphs for arrows |
| Coin glyph | A gold square turned 45°, about a quarter of the number's height |
| Key glyph | A gold square ring with a shaft and one tooth to its right, 14 × 8 units, drawn from squares like the coin. Dim (secondary text) where no key can be spent |
| Hint swell | A control an onboarding hint points at (a tray slot, a web node, Buy, Play Level) swells to 1.15 × its size from its centre and back over 0.36 s, once every 1.4 s, until the hint goes. Under reduce flashing it swells to 1.075 ×. It stays a working control while it swells |
| Hit target | At least 44 × 44 |

## Upgrade screen

**Layout:** a top bar 84 px tall with a back button (to the main menu), the title and, beside it, one hint line ("RIGHT CLICK AN OWNED NODE TO UNDO IT" in 16 px Silkscreen, secondary text, 1 px letter spacing; while an onboarding hint has it, the hint in its place in primary text, such as "DRAG TO PAN · WHEEL TO ZOOM") on the left, and the keys and coins on the right (the key glyph and the keys held, gold above 0 and secondary text at 0, then the coins; the keys only once a level has been cleared). Below it, the web view at (24, 88), 864 × 608. On the right, the detail panel at (904, 88), 352 × 284, and the level panel at (904, 388), 352 × 308.

**Web view:**
- **Frame:** a 2 px `2a2f4e` border over a dot grid of 3 px dots every 24 px, also in `2a2f4e`.
- **Spacing:** the grid's step is 68 × 68 px, half a node's pitch. Within a group (an upgrade's copies and what hangs off them, such as the Valve, Valve Cooldown and Valve Size) nodes sit 2 steps apart, so 40 px apart across and down; groups sit 3 steps or more apart, so 108 px or more of space shows the clusters. The demo's web is 27 × 25 steps, about 1864 × 1728 px at zoom 1, with the seed left of the middle on the spine's row. At zoom 1 the view shows about six nodes across and four and a half down; the rest is reached by panning or zooming out. At 0.35 the whole web (about 652 × 605) just fits the view.
- **Pan and zoom:** a drag with any mouse button, on a node or between them, pans; so does a two-finger swipe. The wheel or a pinch zooms about the pointer, by 1.1 a notch, from 0.35 to 1.5. Everything in the view scales with the zoom (nodes, their icons, lines and the dot grid, which also moves with the pan) except the frame, which is drawn over the nodes. The view's centre can't leave the box around the shown nodes, so the web is never lost. When the selection changes (an arrow key, a click), the view moves just enough to show the selected node whole, 12 px clear of the frame.
- **Opening view:** when the screen is made, the view centres on the box around the shown nodes and zooms to fit it 12 px clear of the frame, at most 1 and at least 0.75 (where a name is about 9 px, the smallest that reads; below it is an overview only, and the pan covers the rest): a fresh save opens at 1 on the seed alone, a half-bought web at 0.75. After that the pan and zoom are the player's. The view is not saved: it lasts while you go into a level and back, and the fit runs again when the screen is opened from the main menu.
- **Node:** a 96 × 96 px tile, the seed too, with a 2 px border in its category's colour. Inside, from the top: the upgrade's icon (`UpgradeIcon`, 32 × 32 at 2 px a unit, at (30, 8) so the glyph and its badge are centred across); the name in capitals, `NodeName` (12 px Chakra Petch semibold), centred in up to two lines between y 40 and 76; and a price strip, a 1 px `2a2f4e` line at y 76 (base at 50% on an owned node) over the next copy's price, centred, in `SmallTag` with the coin, in short form (12.5K from 10,000), gold when it can be bought now and secondary text otherwise, or "OWNED" in secondary text once bought. Icon and name are in primary text, or secondary text on a preview. No pips and no tooltip: the detail panel gives the rest. A node is one copy of its upgrade, bought once. Whether it can be bought shows on the tile: an available node the coins (or a key) cover has a border that swells in brightness, to 1.6 times and back every 1.6 s; one they don't cover has its border in the category's dim colour. The reference is the owner's `upgrade-web-v2.html` in its default state mode (no price plate).
- **Connections:** 3 px lines between node centres. They run straight across or straight down, within a group and between groups. No line runs over a node or crosses another. A line is lit in its outer node's category colour once either end is owned; otherwise it's `424c6e`. A line is drawn only when both its ends are shown.
- **What shows:** an available node (the seed, or one linked to an owned node), an owned node and a preview. A preview is a node linked to an available one other than the unbought seed, or one behind a key node that is available or owned: up to 3 links past it, further from the seed, on a part of the web only that key node opens (the walk from it stops at other key nodes and at nodes coins can reach). Every other node is locked and hidden with its lines. A fresh save shows the seed alone; its three neighbours, Paddle Size, Combo and the Booster, appear, on offer, once it is bought. Until a level has been cleared, so the first key paid, every key node is locked, and so hidden with what lies behind it.
- **Key nodes** (the first copies of the Valve and the Black Hole, 1 key each, and Zap and Blast, 2 keys each, which cost keys and no coins) have a frame 2 px wide whose outer edge is 7 px outside the tile, in `2a2f4e`, lit gold when a key is held and the node is available. Their price strip shows the key glyph and "KEY" in place of a coin price.
- **Categories:** a node's colour is the only thing that shows its category. The web mixes the categories, so there are no group labels. There are four: Arena in cyan, Placeables in blue, Bricks in magenta (the 1 HP brick's `ca52c9`) and Abilities in orange (see [palette.md](palette.md#meanings)).

| Node state | Fill | Border | Icon |
|---|---|---|---|
| Owned | Dim | Lit, solid | Primary |
| Available, can buy | Base | Lit, dashed, pulsing | Primary |
| Available, can't buy | Base | Dim, dashed | Primary |
| Preview | Base | `424c6e`, solid | Secondary |

No fill is lit: a lit fill blooms over the icon and washes it out. The icon is unlit text colour and the lit border carries the glow.

The selected node keeps its state's look and adds a 2 px cyan outline 4 px outside the tile (10 px on a key node, outside its frame), lit, so it glows. The other copies of the selected node's upgrade (its kin) get the same outline dashed. A node under the pointer that is neither gets the same outline in unlit secondary text (`92a1b9`), with no glow.

**Tooltip:** the node under the pointer shows its name and, while it is on offer, its price, in a box 10 px under the tile: a 1 px `424c6e` border on the panel fill, 2 px × 6 px padding, the name in 12 px Chakra Petch semibold, then 8 px on the coin and the price in short form (as it is under 10,000, then 12.5K, 107K) in 16 px Silkscreen, or the key glyph and KEY. The price is gold when it can be bought now and secondary text when not, never red. The box is drawn over everything in the view and kept 4 px inside it across. The full price is in the detail panel.

**Mouse:** a click on a node selects it; a double click selects it and buys it, as Buy does (on an owned node or a preview it buys nothing). A right click selects it and undoes it, as Undo does: on a node in use it undoes nothing and plays the can't-afford cue, and on a node not owned it only selects. A right click counts on the release, and only if the pointer stayed within 4 px of the press; a right press that moves further is a drag, which pans and undoes nothing.

**Keyboard:** whenever the upgrade screen is shown, the selected node takes the keyboard focus, and focusing a node selects it, so a focused node is always the selected one. Tab from a node goes to Buy, and Shift+Tab from Buy back to the node. Enter on Buy buys the node, or undoes an owned one (the keyboard's way to undo). Any press of Buy or Undo, by click or by key, hands the focus straight back to the node: the button has just turned from BUY to UNDO or back, so a second Enter or Space would undo what the first bought. Tab reaches it again. A clicked level arrow keeps it too, so Space steps the level again. An arrow key moves to the nearest node that way, within 45° of it, a step off the line counting as two along it, so it crosses the gaps between groups; where there is none in that direction, it goes wherever Godot's own search finds a control, which is how Right from the last column reaches the panels.

**Detail panel:** from the top:
- the category in its colour, with the state on the right: AVAILABLE, OWNED or PREVIEW
- the name in 46 px Jersey 10
- the effect text
- a note in 14 px Chakra Petch, secondary text: "YOU OWN 2. EACH ONE RAISES THE REST" (or "NONE OWNED YET") on an available node, "COSTS 1 KEY, NO COINS" on an unowned key node, "BUY A NODE NEXT TO IT FIRST" on any other preview. On an owned node: "UNDO REFUNDS THE LAST PRICE PAID", "UNDO GIVES THE KEY BACK" on a key node, or "UNDO WHAT HANGS OFF IT FIRST" when it is in use (see [upgrades.md](design/upgrades.md#rules))
- the next copy's price in 40 px Jersey 10 under a PRICE tag (on a key node the key glyph and "1 KEY"), beside the Buy button. Buy reads BUY on an available node: the primary button if the coins (or a key) cover it, the can't-afford look and a grey price if not. On a preview it is disabled and reads LOCKED, with the price grey. On an owned node the tag reads REFUND over what an undo gives back, in gold: the last price paid for the upgrade (one step down its ladder), or the key glyph and "1 KEY". The button reads UNDO in the secondary look (base fill, cyan border) when the node can be undone, and is disabled and reads IN USE when it can't. An undo plays the place-item cue, a falling thunk where buying rises

**Level panel:**
- The status on the right of the panel's tag reads CLEARED, NOT CLEARED YET or LOCKED. The last level reads CLEARED once it is cleared; that is the only mark of having won.
- Under it, on the right, the key line in 16 px Silkscreen with the key glyph: "FIRST CLEAR PAYS 1 KEY" in gold until the level is cleared, then "KEY PAID" in secondary text. A locked level reads it in gold too, though no key can be had there yet. Until a level has been cleared the line is hidden, as is every mention of keys on the screen. The keys mock-up centres the line just above Play.
- ◄ ► icon buttons around the level number (46 px Jersey 10, the panel title size, drawn at 37) and the level's name.
- A 256 × 104 thumbnail of the layout, scaled so the whole grid fits. On a 16-row level that is 3.25 px per column and 6.5 px per row, with bricks drawn 1 px short each way in their HP colours. A locked level's thumbnail is at 35% opacity.
- Then Play Level, or a disabled "CLEAR LEVEL N FIRST".
- The rows of the panel are 5 px apart, which is what fits its 308 px.
- The panel opens on the highest level unlocked and jumps to a level when it unlocks. Thumbnail bricks are unlit.

## Main menu

No mockup. The menu is an empty arena, drawn flat like the game's and not moving:

- **Walls:** 6 px `2a2f4e` walls 24 px in from the top and the bottom, and a back wall at x 1250.
- **Paddle and ball:** a 12 × 96 paddle at x 40, level with Play, with the ball resting 48 px from its stripe.
- **Bricks:** three columns of lit bricks in front of the back wall: 1, 2 and 3 HP from the front, with three of the front bricks already broken.
- **Title:** "BREAKIN" spelled in lit 18 px square bricks on a 20 px pitch, five rows from y 124, each row in a brick HP colour from 4 HP at the top to 1 HP at the bottom. Under it "CREMENTAL" in 68 px Jersey 10, lit gold.
- **Buttons:** Play, Settings and Exit in a column 360 px wide from y 384, 16 px apart. Under them at y 600, in the same 360 px, Wishlist and Feedback side by side, 16 px apart, each shown only once its link is set (`src/ui/links.gd`), so a build with no links shows neither. They are a selection (see "UI pieces"): the selected one is primary, the others secondary, and there is no cursor. Focus starts on Play. Esc does nothing here.
- **Version:** the version (`application/config/version`, "v0.1.0") in `Hint` text at the bottom left, x 64, y 656.

## Icon

`icon.svg` at the project root, the project's and the window's icon, drawn on a 16 × 16 unit grid in flat squares with no anti-aliasing: a base-colour (`0e071b`) field, the paddle in lit cyan at the left, the white ball, and two columns of bricks at the right, the front one (`ca52c9`) with its middle brick broken and the back one (`db3ffd`) whole. It reads at 16 and 32 px. The boot splash shows `icon.png`, a 256 px render of it (the splash takes PNG only), on the default background; render it again when the SVG changes.

## Settings

No mockup. The top bar with the title SETTINGS, and a panel 640 px wide centred from y 104 with 24 px of extra padding at the sides for the focus cursor:

- a DISPLAY tag over three toggles, "CRT filter", "Reduce flashing" and "Fullscreen", each with a hint at the right end of its row. Fullscreen is off by default; Alt+Enter turns it over on any screen, and the toggle follows
- a VOLUME tag over two sliders, Music and Sound, each with its name on the left and its percentage in 36 px Jersey 10, unlit, on the right. A slider moves in steps of 5%, and under them a "Mute in background" toggle (on by default) with its hint, which mutes Master while the window is out of focus
- 12 px lower, CREDITS and RESET SAVE sharing one row, 16 px apart

The eight controls are a selection (see "UI pieces"), shown by the focus cursor. Every control applies and saves as it changes; only Reset save asks first. The back button and Esc go to the main menu.

- **Reset save:** the button row gives way to a question in its place: "Erase coins, upgrades and levels?" in `Name` text, then ERASE and KEEP, with the focus on KEEP. KEEP or Esc puts the row back; ERASE writes a fresh save (the hints too) and goes to the main menu. No OS dialog.
- **Credits:** the panel gives way to one 960 px wide, from y 104 to 680, and the title reads CREDITS. Inside is a scrolling text in 16 px Chakra Petch on 22 px lines, each section under a `Tag` heading: Made by, the three fonts and their OFL notice, the Endesga 64 palette, then Godot's version and licence, each third-party component in Godot with its copyright, and the full text of each licence they use (all read from the engine, so they match the build). It takes the focus, so the arrows and the wheel scroll it. The scroll bar is a 6 px `2a2f4e` track with a cyan grabber. The back button and Esc go back to Settings.

## End of the demo

No mockup. Shown once, when the player leaves the Summary that won the demo (see [overview.md](design/overview.md#flow)). The back button where the top bar has it, and on the plain backdrop a panel 640 px wide centred on the screen, rows 12 px apart:

- a DEMO COMPLETE tag over THANK YOU FOR PLAYING in the 56 px title style, lit cyan as a clear is
- "That was every level in the demo." in body text, then a line in 14 px secondary text saying the save is kept and the web can still be finished
- the buttons, full width and 12 px apart, as a selection: WISHLIST THE GAME, SEND FEEDBACK and KEEP PLAYING. The two links are hidden while their URLs are empty (`src/ui/links.gd`). The selection starts on the first one shown, so the wishlist is the filled button when there is one

Keep Playing, the back button and Esc go to the upgrade screen.

## CRT

The CRT is one full-screen pass over everything, UI included. It's on by default and can be turned off in Settings.

- **Scanlines:** every 3 px, one row darkened by 26%.
- **Vignette:** clear out to 58% of the radius, then darkening by 30% at the corners. It is that weak because the counters sit in the corners: the coin balance, the HUD's coins and the timer.
- **Curvature:** real barrel distortion, which moves the corners in by about 12 px. The mockups only fake it with 28 px rounded corners and an inner shadow.

## Checking an asset

1. Screenshot the game at 1280 × 720 and compare it side by side with the mockup artboard.
2. Every unlit colour is a `palette.md` value before the CRT. A lit colour shows as the full-brightness version of its hue, which for some is brighter than its hex (see [architecture.md](architecture.md#rendering)).
3. Only lit things glow, and nothing outshines the ball. `tests/run.sh shots contracts` measures the bricks of every level against the ball (see [palette.md](palette.md#rules)).
4. Text stays readable with the CRT on and off.
5. Turn on reduce flashing and check that nothing strobes.
