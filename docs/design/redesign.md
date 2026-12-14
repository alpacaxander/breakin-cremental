# Redesign: chain reactions

*Decided in a design talk on 2026-12-13. Not built yet. Where this disagrees with the other docs, this wins: it replaces placeables, Setup and the timer, and changes parts of `design.md`, `overview.md`, `levels.md`, `placeables.md` and `upgrades.md`. Every value is provisional, and a value marked "starting value" was picked here, not in the talk.*

## Hook

**Chain reactions.** The fun is the breakout power fantasy of an incremental or roguelite game: upgrades keep getting stronger, until one hit sets off a cascade that clears the screen. The old hook, "set up the board you're about to break", is retired. The new logline is still to be written.

## Loop

1. **Upgrades:** spend coins in the upgrade web, then pick a level.
2. **Play:** the round starts straight away. There is no Setup phase and nothing is placed.
3. **Summary:** shows the tally, the coins and whether the boss died. Retry, Next (after a win) or Upgrades, as now.

Saved layouts leave the save, and the tray, drag and rotate controls go.

## The advance

- **There is no timer.** The whole field, the boss included, moves toward the paddle. Each level sets the speed, and no upgrade changes it. Only Knockback bricks move the field back or pause it (see "Special bricks").
- **The loss line** is 4 brick widths (64 units) right of the paddle. A glowing line shows there when bricks get close to it.
- Rounds last longer only because the player is scoring more, and end sooner when it's time to go back and upgrade. Bricks may start closer and move faster than in the old levels, to keep a round short until the player has the upgrades for it.

## Ending a round

- **Win:** the boss dies.
- **Lose:** any brick (the boss included) crosses the loss line, or the last ball is lost. A Spare Ball launches first if one is left. A queued power does not keep the round alive. While a Valve stands, no ball can be lost.
- Every round pays, won or lost.

## The boss

- A big square with a lot of HP. Starting value: 8 columns × 4 rows (128 × 128 units at base size).
- It joins the field like any other brick and advances with it. It can be hit as soon as a ball can reach it: nothing has to be cleared first.
- Every kind of damage hurts it as it hurts a brick: ball hits, pierce, Zap, Blast, cannon shots.
- For now it only advances. Later levels may give their boss something special to do.
- Its HP is each level's damage check, and the main number to balance.

## Levels

- Levels are no longer hand-painted, which changes the "Hand-made content" rule in CLAUDE.md. Each level is generated at the start from its patterns:
  - **Phase 1:** the level's current pattern (Columns, Pairs, Checkerboard), up to an end distance set per level.
  - **Phase 2:** a pattern that brings in the boss, maybe with other bricks.
- The whole level, phase 2 included, is generated when the round starts, so every brick is known up front.

## Pay and keys

- Coins: every hit and break pays as now, times the combo, plus a lump sum for killing the boss.
- Keys: the first boss kill on each level pays 1, 3 and 5, as first clears do now.
- The coin targets (40, 1,600, 18,000) go away.

## Chains

- **Everything chains.** A special brick goes off however it broke: a ball, a blast, a Zap, a cannon shot or a pierce. This replaces "Nothing chains" and "If a blast or a Zap breaks it, it just breaks" in `upgrades.md` and `placeables.md`. So a Blast that catches a Black Hole brick spawns holes, a Zap through power bricks drops their powers, and a shot through a Cannon brick drops a cannon.
- **Chained effects go off after a short delay**, so the player can follow the chain step by step. A special broken by a ball goes off at once. One broken by another special's effect goes off after the delay (starting value: 0.15 s), so each step of a chain lands that much after the step that set it off. A brick waiting to go off should show it, with a flash or a pulse.

## Placing special bricks

When the level is generated:

1. Each kind with a **count** places its N bricks at random across the level.
2. Each remaining plain brick then rolls each kind with a **chance**, to decide whether it becomes one.

Each upgrade's resource file says whether it adds to a count or a chance.

## Special bricks

| Brick | What it does | Upgrades |
|---|---|---|
| **Splitter** | Splits the ball when hit, as the placed Splitter does now. It's a level brick, so it pays like one. A charged ball spends its charge on it | Splitter (count), Splitter Health (as now), **Splitter Spread** (replaces Respawn): when a Splitter breaks, about 10% per copy to turn a neighbour into a Splitter. No cap: the chance is low enough that the chain ends |
| **Booster** | A gate brick. The ball passes through instead of bouncing, gets the Booster's boost, and the brick loses 1 HP | Booster (count), Booster Speed (as now) |
| **Black Hole** | When hit, spawns N black holes around the field, semi-randomly and not too close together. Each pulls, holds and sends balls out as the placed Black Hole does now, lasts a set number of seconds (starting value: 6 s), stays put and doesn't collide with bricks. The brick should be rare, with a strong effect when it appears | Black Hole (more holes per hit), Black Hole Speed (as now), Wormhole (as now, between the spawned holes) |
| **Cannon** | When broken, a small cannon falls toward the paddle side until it sits just right of the loss line, then sets itself up there. Nothing has to catch it, and it isn't a power. Each ball hit fires a piercing shot rightward along its row. It has HP (starting value: 5 hits) and is gone when they run out | Cannon (count), Cannon Pierce (as now), Booster Shot (a shot that passes through a Booster brick blasts the bricks it hits) |
| **Knockback** (was Hourglass) | When broken, pushes the whole field back 2 columns | Knockback Brick (count), **Knockback Distance** (was Hourglass Time): 1 more column per copy, **Knockback Freeze** (was Hourglass Freeze): after the push, the advance pauses for 1 s per copy (starting value) |
| **Gold** | As now: worth 20 bricks in the tally | Gold Brick (share) |
| **Tough** | As now: 3 HP | Tough Brick (share) |
| **Power bricks** | One kind per power (Zap, Blast, Valve, Volley, Multiply). When broken, drops that power (see below) | Each power's unlock adds to its brick's count |

## Powers

- **The Power Brick goes.** Each power has its own brick, which drops the power when it breaks. The drop moves toward the paddle side and has to be caught by the paddle, or it's lost.
- **The queue:** caught powers line up in the order they were caught, with no limit. A click (or Space) fires the next one; the player can't choose which. The queue does not keep the round alive.
- **Power Efficiency is removed.**

| Power | What it does | Upgrades |
|---|---|---|
| **Zap** | Fires a new ball that carries Zap, which goes off on its first level-brick hit, as now | Zap Range, Zap Damage (as now) |
| **Blast** | Fires a new ball that carries Blast, as now | Blast Size, Blast Damage, Shockwave (as now) |
| **Valve** | A wall the full height of the arena, standing on the loss line. Balls pass through it going right and bounce off it going left, so no ball can be lost while it stands. It lasts a set time | Valve Cooldown and Valve Size are removed. **Valve Duration**: it stands longer. **Valve Kick**: a ball that bounces off it gets a speed boost |
| **Volley** | Fires a multiball shot from the paddle | None yet (see 041 below) |
| **Multiply** | Every ball in the arena becomes N balls | None yet (see 042 below) |

The Arena upgrade Multiball (balls following the first launch) stays, under that name.

## Upgrades that change

- **Removed:** Round Time, Hourglass Time and Freeze in their old form, Power Brick, Power Efficiency, Splitter Respawn, Valve Cooldown, Valve Size.
- **New:** Spare Ball (replaces Round Time: when the last ball is lost, a new one launches from the paddle, once per copy), Splitter Spread, Knockback Distance, Knockback Freeze, Valve Duration, Valve Kick, Volley, Multiply.
- **Categories:** Placeables merges into Bricks. Abilities becomes Powers.

## Key options (defaults, to iterate)

Swapped from the old order:

- **Level 2 (1 key each):** Zap or Blast.
- **Level 3 (2 keys each):** the Black Hole brick or the Valve.
- **Volley:** a coin node in level 2's price band. **Multiply:** a coin node in level 3's.

## Open questions

- **The bot:** the phase table, targets and prices all need measuring again.

## Decided by implementers

- (028) The advance reuses the moving-level steps: each level has one group, the whole field, that steps one column (16 units) at a time on a fixed beat: Columns every 1.0 s, Pairs every 1.2 s, Checkerboard every 0.6 s. The step still waits while a ball is in its way, as before, and catches up after.
- (028) Each level's field starts where it was painted (Columns at column 30, Pairs at 24, Checkerboard at 48), so an untouched front reaches the line in about 27 s on every level.
- (028) The loss line counts level bricks only, and only a brick that moves there crosses it; placed bricks never do.
- (028) The line is danger red, 2 px wide, and fades in as the nearest level brick comes within 4 brick widths (64 units) of it.
- (028) Until the boss (030), the repeating pattern stops at a column set per level (Columns 96, Pairs 80, Checkerboard 160, counted as painted), so breaking every brick still clears the round.
- (028) Round Time and Hourglass Time do nothing until 029 and 036; Hourglass Freeze still holds the combo; the low-timer tick cue is gone.
- (029) Everything that kept the round alive still does until its own ticket changes it: a ball caught or held in a Black Hole, a falling drop, a held charge and a ball of the opening volley still to come.
- (029) A Spare Ball is held on the paddle as at the start of the round: the field, the clock and the combo wait for its launch, which brings Multiball's volley again.
- (029) Spare Ball takes Round Time's three nodes and price ladder (40 coins, x10 a copy, 3 copies); its icon is the ball with the loop badge.
- (030) The painted level scenes stay as the phase 1 patterns; each sets `boss_hp`, and its `length` (in painted columns) is now the end distance: Columns 72, Pairs 88, Checkerboard 120, so the boss comes into view about 20 to 25 s in on an untouched field.
- (030) Phase 2 is the boss, 8 × 2 brick cells from the end distance and centred in the rows, with phase 1's pattern going on above and below it to its far side. The round places it as it is built.
- (030) Boss HP: Columns 20, Pairs 150, Checkerboard 250, from a few test rounds: a maxed save kills each in about 26, 49 and 109 s. Damage is per hit, not per cell: a blast or a Zap over several of its cells hurts it once.
- (030) The boss is drawn as one square in the top HP step (deep violet) with its HP left as a magenta bar along its foot. The footer's SCORE becomes BOSS (HP left / full), and a short Summary shows the same over its bar; a clear says "Boss defeated" (or the level it unlocked).
- (030) Its lump sum is its HP again in points, flat: not multiplied by the combo. Its killing hit scores 1 point as a hit. The Summary lists it as a Boss row.
- (030) A board with no boss (the bot's and the tests' own) still clears when every level brick is broken; the bot counts a clear from `tally.cleared` as before.
- (031) Setup is gone: a level opens straight into Play with the ball on the paddle, and Retry (the Summary's or the pause panel's) starts a new round at once on a new seed. The main menu's Play still opens the highest level unlocked, now straight into its round; the way from a round to the hub is Esc, then the pause panel's Upgrades.
- (031) Saved layouts leave the save with no version bump: an older file's `layouts` is ignored on load and dropped at the next save.
- (031) The rules keep `Layout` (items, `fits`, `fitted`, `to_data`), `PlaceableKind` and every placed-item rule for tickets 034 to 040; a round is built with an empty layout. Only Layout's save reading (`from_data`) and Setup's picking (`item_at`, `remove`) are deleted, with `src/level/setup_ui.gd`, the arena's ghost and grid and the HUD's SETUP title.
- (031) The Placeables nodes stay in the web and can still be bought, but do nothing until their brick tickets: inert, not hidden, so the web and saves that own them stay as they are.
- (031) Hints: O1 ("Defeat the boss") shows as level 1's first round waits on its launch, ahead of the launch line, which then shows from the next round. The drag line, the tray-slot pulses and the Cannon's aim line go; the hub's Play pulse lasts until the next round starts.
- (031) The Admin presets and the phase table held no layouts, so they are unchanged. The bot plays every round with nothing placed; its `layout` key, its search and `tests/layouts/` are gone.
- (031) Pausing still plays the music's calm `setup` mix, and a level's piece that starts on Play starts at that mix, so its drums come in rather than jump in.
- (032) Every special brick has both a count (`<kind>_count`) and a chance (`<kind>_chance`); an upgrade's `stat` names which one it adds to. Gold Brick and Tough Brick add a chance (5% a copy, as their old share); every other special brick's upgrade adds to its count.
- (032) Counts are placed in kind order (Power, Gold, Hourglass, Tough), each at pure random among the bricks no earlier count took, with no spacing rule. Then each brick left rolls the chances in the same order and the first that lands wins, so one brick is never two kinds. The boss is never special, nor is a painted special changed.
- (032) The pick covers the whole level as the round is built: the bricks on the board, off screen included, and every copy the pattern will make before the end distance, phase 2 around the boss included. A copy not made yet keeps its kind in `Round.ahead` and takes it when it is made. A board whose pattern never ends (only the tests' own) picks among the bricks it was built with.
- (033) Only the effect waits: a special brick a blast or a Zap breaks pays, grows the combo and throws its debris at once, and goes off 0.15 s later (`Round.CHAIN_DELAY`). One a ball, a pierce or a cannon shot breaks goes off at once; a shot's flight already shows the step.
- (033) The delay runs on the round's clock and fires at the first step end past it, so it is a whole number of fixed steps and the same every run. A brick waiting to go off keeps the round alive and moves with the field. Kinds whose break does nothing (gold, tough) do not wait.
- (033) A waiting brick shows as a 2-unit frame in its colour where it stood, brightening from the normal lit glow to twice it as its time comes (steady under reduce flashing).
- (034) The Splitter is a special brick placed by a count (the Splitter upgrade, 1 a copy, as before), drawn in the placeable colour. Its HP is 1 plus Splitter Health; it pays and counts toward a clear like any level brick, and a charged ball spends its charge on it (then the ability goes off there, and the ball still splits).
- (034) A Splitter broken with no ball (a blast or a Zap, after the chain delay; a cannon shot, at once) lets one new ball out of its cell's centre, along the hit's direction. A blast, Zap or shot that only dents one splits nothing. A ball that pierces one goes on, and the new ball goes back the bounced way.
- (034) Splitter Spread takes Respawn's three nodes and price ladder (4,000 coins, x2.5 a copy). When a Splitter breaks, each copy gives 10% (the kind's `spread`) that one plain level brick of the 8 cells around it, picked at random, becomes a Splitter with the full Splitter HP. It never turns a special brick, a placed brick or the boss. No cap: a Splitter it makes spreads in turn when it breaks.
- (035) The Booster is a special gate brick placed by a count (the Booster upgrade, 1 a copy, as before), with 3 HP and no Booster Health. Each pass is one hit: it scores as a dent, grows the combo, and the third breaks it, paying and counting toward a clear like any level brick. Booster Speed adds to its boost as before. It rolls after the other special bricks (`order` 5).
- (035) A ball goes through without turning or spending its pierce, and gets the boost as it goes in. A charged ball spends its charge on it, as on any level brick, and goes on through. Broken with no ball (a blast, a Zap) it does nothing, so it never waits to go off.
- (035) A cannon shot goes through it too, taking 1 HP and getting no speed; with Booster Shot it is charged, as the placed Booster did (ticket 038 builds on that).
- (035) It is drawn in the placeable colour's dim shade with a lit dashed line down its middle, so it reads as passable and differs from the Splitter. The placed gate (`PlaceableKind.gate`) is gone: the Booster was its only kind.
- (036) A Knockback Brick (`columns` 2 in its kind file) pushes every moving group, the boss with it, back 2 columns plus 1 per Knockback Distance copy, at the end of the step it goes off in; a blast or Zap that breaks one sets it off after the chain delay, like any special. Knockback Freeze then puts the next advance step off 1 s per copy, counted from now if a step was already due.
- (036) Stacking: knockbacks in the same step add their columns, and every pause adds to the time left before the next step, so two freezes in a row pause twice as long. Nothing caps either.
- (036) A ball or cannon shot that the field's way back overlaps is carried back with it by the same distance (stopping short of the back wall), so it never ends up inside a brick; balls elsewhere stay put.
- (036) It keeps the old green, whose palette meaning is now `knockback` instead of `time`. Its icon is two chevrons pushing a bar away from the paddle; Distance takes the grow badge and Freeze the pause badge. Its cue is the old hourglass sound under the new name. The hourglass's hold on the combo window is gone.
- (037) The Black Hole Brick (`data/kinds/black_hole.tres`) comes one to a level once the Black Hole upgrade is owned (`most` 1 caps its count); copies raise what it does instead: it spawns 2 Black Holes per copy (2, 4, 6) when it goes off, so a blast or a Zap that breaks one spawns them after the chain delay. The hole itself is the `hole` placeable kind, which nothing places.
- (037) Each hole lasts 6 s, and longer while a ball it holds, or will send out by Wormhole, is still held. Holes spawn at random with their whole square inside the grid and right of the loss line, never on the paddle's side of it, and each centre at least 128 units from every hole there, the earlier brick's too; a hole with no such spot in 20 tries is left out.
- (037) Holes stay put: the advance and a knockback pass under them and never push them, and they ignore bricks. A ball sent out of a hole a brick has come over is let out of that brick, as any ball that starts inside something. Black Hole Speed and Wormhole work as before, across every hole standing.
- (037) The brick is drawn in the placeable colour with a small Black Hole at its centre; its break cue is the Black Hole capture sound.
- (038) The Cannon Brick (`data/kinds/cannon.tres`) is placed by a count (the Cannon upgrade, 1 a copy). When it goes off (a blast or a Zap after the chain delay, like any special) it lets out a half-size Cannon that moves left at the power drop's speed (`drop_speed`, 250 units/s) through everything, and sets itself up with its paddle-side end 4 units right of the loss line, on the brick's row, firing right. A falling Cannon doesn't keep the round alive. The Cannon itself is the `turret` placeable kind (64 × 12, as the placed one was), which nothing places.
- (038) A set-up Cannon has 5 hits (`hp` in `data/kinds/turret.tres`). Each ball hit fires a shot and takes one; it's gone with the last. A shot that touches a Cannon bounces off and fires nothing. A Cannon that would be set up on the line of one already standing adds its hits to that one instead.
- (038) A Cannon stays put, like a Black Hole: the advance and a knockback pass under it, so it never reaches the back wall or stops the field.
- (038) A charged shot (Booster Shot) also blasts at each Booster brick it goes through after the one that charged it. The brick is drawn in the placeable colour with a small Cannon at its centre; its break cue is the Cannon's fire sound.
- (039) Each power has its own brick kind, `zap_brick` and `blast_brick` (`src/kinds/power.gd`, naming its power), placed by a count: the Zap and Blast upgrades now raise `zap_brick_count` and `blast_brick_count`, one brick a copy. The power itself needs no unlock: whatever is caught can be fired.
- (039) Catch and the queue share the click: a click sends what is on the paddle's face first (the held ball, then caught balls); only with nothing there does it fire the next power. A power fires a new ball off the face along the launch sway, which now runs all the time, announced by `released`.
- (039) A falling drop no longer keeps the round alive either: what it brings could not, so waiting for it only delayed the end.
- (039) The Power Brick upgrade and its four nodes stay, as "one more brick each round for every power you have" (`power_bricks`): each copy adds one Zap Brick and one Blast Brick once that power is owned. Power Efficiency's two leaf nodes are gone, refunded at 6,000 and 24,000 coins (`Progress.GONE`).
- (039) The queue is drawn as the powers' web glyphs (16 units, 18 apart) in the strip behind the paddle, a column centred on it that rides with it; the next to fire lit lemon, the rest dim, as many as fit between the walls. O7's "CLICK TO FIRE ZAP" now names the queue's first power and sits above its icon, out from the paddle's face, the first three times a power is caught. The HUD's ability readout, the wheel and Q / E are gone.
- (039) The Valve and the Black Hole cost 2 keys now, so level 2's options are Zap and Blast and level 3's the Black Hole and the Valve (the key contract needs two per level). The phase table's level 2 arrival buys the Power Bricks and Zap, the Black Hole moves to level 3's arrival.
- (040) The Valve ends by time, not hits: it stands 6 s (`valve_duration`), and Valve Duration adds 3 s a copy (2 copies, Valve Size's nodes and prices). One fired while a Valve stands adds its time to that one. The Valve upgrade now raises `valve_brick_count` (one Valve Brick a copy, `data/kinds/valve_brick.tres`), and the three Valve upgrades move to the Powers category.
- (040) The wall (`valve_wall`, nothing places it) is 12 units wide and the board's height, with its face, its right side, on the loss line, so a brick reaches the line before it could overlap it; it stays put like the Black Hole and the Cannon. Valve Cooldown and Valve Size are gone, refunded at their old prices (`Progress.GONE`). A ball already between the line and the paddle, moving left, as it goes up can still be lost.
- (040) Valve Kick (Valve Cooldown's nodes and prices) adds 0.2 a copy to the boost of a ball that bounces off the wall, as the Rear Paddle's boost: it stacks per bounce up to the boost cap and lasts until the ball next touches the paddle. A shot gets no kick.
- (040) The wall is drawn in the power colour (lemon), in the old Valve's look: a lit face down its right side, chevrons pointing right. Its face shrinks toward its middle over its last `valve_duration` s, so a Valve about to go shows it. A bounce shows the item bounce's growing outline, here of the whole wall.
- (041) Volley (`data/kinds/volley.tres`) fires 3 plain balls off the paddle's face at once, fanned 20° apart around the launch line (`balls` and `spread` in its kind file), each kept to the minimum angles and announced by `released`, as a power's ball. It is not Multiball's line: the balls leave together and spread out.
- (041) The Volley upgrade is one coin node (500 coins, level 2's band) that adds a Volley Brick each round (`volley_brick_count`), so Power Brick adds Volley Bricks too once it is owned. It hangs off the first Power Brick, at cell (7, 2). No extension upgrade yet: a "Volley Size" adding balls would be a stat in place of `balls` and one more file.
- (041) Its glyph is a paddle bar with three balls fanning out from it, in the power colour; its brick and drop are drawn as the other power bricks are, and its brick's break cue is theirs.
- (042) Multiply (`data/kinds/multiply.tres`) makes every ball in play (`balls`: not one caught, held in a Black Hole or waiting, nor a shot) into 2: each copy leaves from where its ball is, with its boost, turned 30° off its way (a third would go 30° the other way, a fourth 60°, ...), kept to the minimum angles, as a plain ball; a charge stays with the original. No ball is added once the round holds 64 (`balls`, `spread` and `cap` in its kind file), since each Multiply doubles them. With no ball in play it does nothing.
- (042) The Multiply upgrade is one coin node (6,000 coins, level 3's band) that adds a Multiply Brick each round (`multiply_brick_count`), so Power Brick adds them too. It hangs off the second Power Brick, at cell (12, -2). No extension upgrade yet: a "Multiply Size" would be a stat in place of `balls` and one more file.
- (042) Its glyph is one ball branching into two along two stepped diagonals, in the power colour; its brick, drop and break cue are the other power bricks'.
- (043) The web has three categories, Arena, Bricks and Powers (`Upgrade.Category`): every Placeables upgrade and the old Bricks ones are Bricks, every Abilities one is Powers. Arena nodes stay cyan, Bricks nodes take the bricks' magenta (blue is too near Arena's cyan, and the category is named for the bricks), Powers nodes stay lemon.
- (043) The web keeps its shape and groups: the earlier tickets already gave every new upgrade its nodes (in its old upgrade's place where it replaced one), left no node for a removed one, and every node reaches the seed. The key options are Zap and Blast (1 key) and the Black Hole and the Valve (2 keys), each its upgrade's first node, as 039 set them; a contract now names them. The Admin panel's "Max abilities" is "Max powers".
- (044) The balance pass is arithmetic, not measurement: no round was played for it. Pay per second is assumed about what the old 20 s rounds paid (upgrades.md, "What the bot measured"), so a longer round pays more but takes as long, and the old prices keep the old play time. Boss HP is set from 030's maxed kill times against how long each boss stands on screen before it reaches the line (from coming into view at the grid's edge to the loss line, if the front is held), so a level's late phase can kill it in that window and its early phase can't.
- (044) The boss's lump sum is its own number (`boss_pay` in the level scene, `Board.boss_pay`), no longer its HP: the old coin targets (40, 1,600, 18,000), since a target was about what a winning round paid, so a win pays about double a loss. Points, flat, never multiplied.
- (044) Level 3 slows from a step every 0.6 s to 0.8 s: at 0.6 s even a maxed save outlived the boss's window only by knockbacks. Starts stay as painted. Valve, Black Hole and Valve Duration's coin copies move into level 3's band (3,000), now that both are level 3's key options. Every count a level spreads over its whole length (Splitter, Booster, Cannon, Zap, Blast, Volley) gives 2 a copy instead of 1, since a level is now 1.5 to 2 screens of bricks and the old item was placed in view; Knockback, Valve and Multiply stay at 1, being strong; the chances stay at 5% a copy.

  | What | Level 1 Columns | Level 2 Pairs | Level 3 Checkerboard |
  |---|---|---|---|
  | Step (one column) | 1.0 s | 1.2 s | 0.8 s |
  | Front starts at column (grid width) | 34 (48) | 24 (72) | 48 (80) |
  | Boss at column; in view, reaches line (untouched) | 72; 24 s, 68 s | 88; 19 s, 101 s | 120; 32 s, 93 s |
  | Boss HP | 20 | 100 | 120 |
  | Lump sum (points) | 40 | 1,600 | 18,000 |

  | Special brick | Per copy | Copies | Most |
  |---|---|---|---|
  | Splitter, Booster | count 2 | 5, 2 | 10, 4 |
  | Cannon, Zap, Blast, Volley | count 2 | 1 each | 2 each |
  | Knockback, Valve, Multiply | count 1 | 3, 2, 1 | 3, 2, 1 |
  | Black Hole | count 1 (2 holes a copy) | 3 | 1 brick, 6 holes |
  | Power Brick | 1 more of each power owned | 4 | 4 more each |
  | Gold, Tough | chance 5% | 3 each | 15% each |
  | Splitter Spread | 10% a neighbour | 3 | 30% |

  | Band | Upgrades: first price × growth (copies) |
  |---|---|
  | Level 1 | Combo 4; Paddle Speed 5 ×30 (2); Booster 5 ×50 (2); Paddle Size 20 ×3.8 (5); Spare Ball 40 ×10 (3); Combo Window 40 ×15 (2) |
  | Level 2 | Zap, Blast 1 key; Knockback Brick 225 ×4 (3); Guide 250 ×2.2 (4); Splitter 250 ×1.8 (5); Power Brick 250 ×2 (4); Combo Reach 300 ×5 (3); Guide Bounces 400; Multiball 450 ×2.5 (3); Rear Paddle 450 ×3.4 (2); Volley 500; Booster Speed 550 ×3.3 (2); Splitter Health 550 ×3.3 (2); Knockback Distance 700 ×5 (2); Knockback Freeze 700 ×3.6 (2) |
  | Level 3 | Valve 2 keys, then 3,000; Black Hole 2 keys, then 3,000 ×2.5; Valve Duration 3,000 ×3 (2); Valve Kick 3,000 ×3 (2); Black Hole Speed 3,000 ×3 (2); Zap Range, Blast Size 3,000 ×4 (2); Tough Brick 3,000 ×2.5 (3); Gold Brick 4,000 ×2.5 (3); Pierce 4,000 ×2.5 (3); Splitter Spread 4,000 ×2.5 (3); Wormhole 4,000 ×3 (3); Catch 4,500; Zap Damage, Blast Damage 4,500 ×4 (2); Cannon 6,000; Multiply 6,000; Shockwave 7,500; Cannon Pierce 7,500 ×3 (2); Booster Shot 12,000 |
- (050) HP shows as a hole, variant A of ticket 048: inset the same on every side, snapped to whole screen pixels on each hit, from a slit down a brick's middle to a 1 px rim, the backdrop showing through. The boss's square hole replaces its HP bar. Colour is the kind: a plain brick is magenta (`Palette.BRICK`, the old 1 HP step), the tough brick and the boss deep violet (`Palette.TOUGH`, the old 4+ step); the other HP steps are gone, and Play's legend names only special bricks, the tough brick among them. The Summary's Boss row takes the boss's colour as the arena draws it.
- (050) A hit on the boss reads by the effects every hit already has (the flash and the chips) and the footer's HP count; at its HP the hole grows a pixel every few hits. The mockup's flash on the strip just lost is not built, since the hit's flash already covers the brick.
- (055) A Cannon that would set up where a ball is waits there, still falling and not solid, until no ball overlaps it; then it sets up. A ball never starts inside a Cannon.
- (052) The play screen is mockup 047's round 4: an 84 px top bar (pause button left at the back button's spot, the combo's ×N centred at 56 px with its count at 19 px beside it and the window bar under both, coins as the balance at 37 px right-aligned at x 1256) over an arena 1215 × 620 at (41, 88), grid at (110, 94), 1140 × 608 on screen. No labels, tier word, boss readout, level name or footer: the boss's HP shows only as its hole.
- (052) Grid rule: columns = rows × 3.75 (60 on 16 rows), so rows are a multiple of 4; the zoom is 1.1875 × 16 / rows (`Board.SCALE`), whole-pixel 19 × 38 cells at 16 rows, and the paddle lane stays 58 units at 16 rows. Columns stays at 12 rows (45 columns), Checkerboard at 20 (75); Pairs goes from 18 rows to 16 (60 columns), dropping its last brick row (96 bricks, not 120), which also centres the boss. Painted columns, end distances and starts are unchanged, so the field reaches the line as before; only less of it shows, so each boss comes into view later (about 3 s on Columns, 14 s on Pairs, 4 s on Checkerboard) and 044's grid widths are now 45, 60 and 75.
- (052) The pause button toggles pause as Esc does, takes no focus, and a click on it never launches or fires. It hides in the Summary, whose back button sits in the same spot. The pause and Summary panels stay centred on the arena's frame. The launch and onboarding hint line moves into the bar's middle, in the combo's place while the ball waits. The cash-out still flies to the coin counter, now at the bar's right, and lands at its smaller size. The main menu's self-playing arena stays at zoom 1, centred (grid at (186, 110)).
- (054) The upgrade screen is mockup 049's round 6: the web view takes the whole width under the top bar (1232 × 608 at (24, 88)), with 72 px icon-only tiles on a 104 px pitch (a 52 px grid step), the key frame 9 px out, the opening fit between 0.5 and 1 and the zoom from 0.45 to 1.5. The top bar holds the keys and coins at the 37 px number size and PLAY at its right end. The detail and level panels are gone.
- (054) The card shows while the pointer is on a node; after a key is pressed on the web (an arrow, Enter, Backspace) it follows the selection instead, until the pointer moves on a node again. It sits 12 px right of the node (past the key frame on a key node), flips to the left where the view's right edge is too near, and stays 4 px inside the view top to bottom. It takes no clicks, so the nodes under it can still be pointed at.
- (054) A click on a node buys it and a right click undoes it, each counting only if the pointer stays within 4 px of the press (more is a pan); Enter or Space buys the selected node and Backspace or Delete undoes it. A click on an owned node does nothing, so a double click never undoes or buys twice; on a preview it plays can't afford. On touch a tap buys at once (Godot turns it into a click); a first tap that only shows the card waits for a touch build.
- (054) The level dialog: a click picks a level and a double click plays it; PLAY plays the picked one, with the focus on it when the dialog opens; BACK, Esc and a click on the dim close it (not the second press of a double click on the top bar's PLAY, which lands on the dim). The arrows and Tab stay in the dialog. A locked level's picture shows at 30% under the padlock and its card can't be pressed or focused. The hub plays the bed of the level picked, and a newly unlocked level is picked.
- (054) The hub shows no text hints: the undo line, "DRAG TO PAN · WHEEL TO ZOOM" (O12) and "BUYING A NODE OPENS THE ONES NEXT TO IT" are gone, with the PANNED moment. O3 pulses the seed alone, then PLAY after the first purchase. The Summary's key hint reads "Spend keys on a framed node in Upgrades", since nodes no longer say KEY.
- (054) The padlock and tick are `UpgradeIcon` glyphs on the 16-unit grid (the dialog cuts the padlock's keyhole); the unused zoom symbols (`Shape.PLUS`, `Shape.MINUS`) and `UiPrice.short` are gone.
- (061) The boss stands behind a 4-column moat (variant A of mockup 057, `Board.MOAT`): the pattern's copies stop 4 columns short of the boss's column (`length`) across the whole height, so nothing stands above, below or behind it. This replaces 030's phase 2 going on around it. The boss stays 8 × 2 on every level.
- (061) The back wall (`Round.back_wall`) stays at the grid's edge until the boss's back face is nearer, then rides on it, the knockback included; the top and bottom walls end at it and the screen's tint shows behind it. An advance that would move it over a ball waits for the ball, as for a brick; a cannon shot it moves over is gone at the wall; a Black Hole it moves over closes.
- (061) Boss HP is raised by a guessed quarter, since a ball no longer spends time behind the boss and every trip to it is shorter: Columns 25, Pairs 125, Checkerboard 150 (from 20, 100, 120). Not measured.
- (062) A hit on the boss is mockup 058's variant A: it is knocked 8 units back (the back wall with it) and squashed, springing home in 0.2 s, flashing as it swells 3 units; its hole punches 3 units wider and the strip the hit took off lights; a ball's hit throws 10 big chips; the shake rises to at least 0.3. At 10% of its HP or less it trembles a pixel at 30 Hz. No HP readout outside it. A stream of hits (Volley, Multiply) restarts the shove from where it stands, and each hit raises the shake to its floor rather than adding to it, so a burst holds a steady shake instead of pinning it at the top.
- (062) Its kill is variant C's: 0.7 s of slow motion (the effects at a fifth of their speed) as it swells and lights, then it explodes in two violet shockwaves and 40 squares with a flash and a full shake. It replaces the level-cleared rings; a board with no boss keeps them. The Summary waits 1.4 s after a kill (`Fx.KILL_END`), which 063's key drop can lengthen.
- (062) Sound reuses cues, pitched, as the moving level's thunk does: a hit on the boss plays the boosted shot's small blast from 0.55 up to 1.0 pitch as its HP falls, and the kill the explosion at 0.6 as it explodes. Reduce flashing draws the flash and the swell no brighter than a brick and drops the kill's screen flash; the shove, tremble and chips stay, as squares and shockwaves do.
- (063) The boss's drop is mockup 059 round 1's variant A. The play screen's top bar always shows the keys in hand left of the coins (dim at 0, as the hub's), 28 px apart. As the boss explodes, the keys its first kill pays pop out of it over 0.35 s into an arch above it, hang 0.4 s and fly one by one 0.15 s apart, 0.55 s each, to the key counter, which counts and swells as each lands with 6 violet squares. Its lump sum is slammed in gold where it stood at the same moment and flies to the coins at 1.7 s from the kill, after a cash-out (1.45 s) has landed, landing at 2.3 s; the coin counter holds it back until then. The Summary waits for the last landing plus 0.2 s (`LevelHud.boss_end`). Single hits' coins don't travel; nothing travels when coins or keys are spent.
- (063) Keys are violet (`Palette.KEYS`, the boss's deep violet): the key glyph is lit violet everywhere (the hub's counter, key prices, the Summary's key line) and a key count is primary text, since violet reads at about 3:1. The hub's key-node frames are unchanged. The Summary is otherwise unchanged.
- (064) A step of the advance waits for balls in its way at most 2 s (`Round.ADVANCE_WAIT`); then it goes and carries those balls (and shots) its step toward the paddle, as a knockback carries them back, so a round with hundreds of Splitter balls still ends. A normal round, where a ball clears the way in well under 2 s, plays as before.
