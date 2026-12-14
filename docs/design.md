# BreakIn cremental

**Hook:** chain reactions. A breakout-style incremental game whose upgrades keep getting stronger, until one hit sets off a cascade that clears the screen. The logline is still to be written.

*Status: WIP. Every decision below is provisional. Details are in `docs/design/`: `overview.md` (flow, ending a round, coins, save), `levels.md` (grid, the advance, the boss, layouts), `physics.md` (ball and paddle), `bricks.md` (special bricks, chains and powers) and `upgrades.md` (web, categories). Sound is in `docs/audio.md` and the code structure is in `docs/architecture.md`.*

## Unique selling point

Breakout as a power fantasy. The field advances on the paddle, and a boss at its far end has to die before it reaches the loss line. Upgrades mix special bricks into the field (Splitters, Boosters, Black Holes, Cannons, Knockbacks, power bricks), and everything chains: a blast that catches a Black Hole brick spawns holes, a Zap through power bricks drops their powers. Paddle skill is the floor; the upgrades are what make the screen explode late.

## Core fantasy

Feel the build come together: a stubborn wall of bricks turns into a cascade of breaks, a dying boss and an ever-climbing coin counter. Paddle skill gets you by early; upgrades and their chains carry you late.

## Core loop

1. **Upgrades:** spend coins in the upgrade web, then pick an unlocked level.
2. **Play:** the round starts straight away, with the ball on the paddle. The field advances until the boss dies, a brick crosses the loss line or the last ball is lost. Hits, breaks and combos are tallied either way.
3. **Summary:** shows the tally, the coins it pays and whether the boss died. Retry the level (a new round on a new seed), or after a win go on to the next one, or go back to Upgrades (step 1).

## Key mechanics

- **Arena:** horizontal. The paddle sits on the left edge and moves up and down; the back wall is on the right; the paddle side is open. The board is a grid whose size is set per level: a level picks its row count (a multiple of 4), columns are rows × 3.75, and the view zooms to fit. The base size is 60 × 16.
- **Bricks:** a brick is 1 column × 2 rows and has HP, the number of hits needed to break it (default 1). Its HP shows as a hole that grows with every hit; its colour shows its kind.
- **Levels:** each level is a hand-painted pattern (one Godot scene each) that the round repeats up to an end distance, then a moat and the boss. Special bricks are mixed in at random as the round is built (see [levels.md](design/levels.md)).
- **The advance:** there is no timer. The whole field, the boss included, steps toward the paddle on a beat set per level, which no upgrade changes. Only Knockback bricks push it back or pause it. The loss line is 4 brick widths right of the paddle.
- **The boss:** a big brick with a lot of HP at the far end of the field. Every kind of damage hurts it, once per hit. Killing it wins the round and pays a lump sum.
- **Ball:** it moves at a constant speed and only changes direction when it bounces. The angle off the paddle depends on where the ball hits it, as in classic Breakout. The Rear Paddle and the Valve's kick boost a ball until it next touches the paddle; a Booster brick, a Shockwave blast or a Black Hole boosts it for the rest of the round. Multiball follows each launch with more balls down the same line.
- **Losing:** a round is lost when a level brick crosses the loss line, or when the last ball gets past the paddle with no Spare Ball left and nothing else keeping the round alive ([overview.md](design/overview.md)). Every round pays for what it broke, won or lost.
- **Chains:** a special brick goes off however it broke, by a ball, a pierce, a blast, a Zap or a cannon shot. One broken by another's effect goes off 0.15 s later, so a chain can be followed step by step ([bricks.md](design/bricks.md#chains)).
- **Powers:** each power (Zap, Blast, Valve, Volley, Multiply) has its own brick, which drops it when it breaks. The paddle catches the drop into a queue, and a click or Space fires the next one: Zap and Blast as a new ball that goes off on its first brick hit, the Valve as a wall on the loss line, Volley as three balls at once, Multiply by doubling every ball ([bricks.md](design/bricks.md#powers)).
- **Catch:** with the Catch upgrade, holding right click (or Shift) catches every ball that reaches the paddle. A click sends caught balls before it fires a power.
- **Pierce:** a ball with pierce goes through level bricks while its pierce covers their HP, scoring every hit; a Cannon's shot does the same and dies when its pierce runs out.
- **Coins:** the main currency; the other is keys (below). They are calculated from the round's tally of hits, bricks broken (by type) and combos, plus the boss's lump sum. The formula is an open question; until it is decided every hit on a level brick pays 1 coin, broken or not, multiplied by the combo.
- **Combos:** off at the start, then unlocked and upgraded through Arena upgrades. Each hit on a level brick within the combo window, whether it breaks the brick or not, extends the combo and raises its multiplier, which multiplies the coins of every hit in that combo. The window shrinks as the combo grows, so long combos need dense hits. If the window runs out, the combo resets. Combo Window widens it, and Combo Reach grows the paddle with it, by 1% for each point of combo per copy.
- **Upgrade web:** grows out from one seed node, paddle speed. Buying a node unlocks its neighbours. An upgrade can be bought one or more times, each more expensive than the last, and each purchase is a node of its own, a copy of the upgrade; the copies share one price ladder, so buying any of them raises the price of the rest. The first boss kill on levels 1, 2 and 3 pays 1, 3 and 5 keys, which buy each level's two key options (Zap or Blast on level 2 at 1 key, the Black Hole or the Valve on level 3 at 2) with no coins. A bought node can be undone for what it cost, as long as every other owned node still reaches the seed without it. The demo has 41 upgrades on a 92-node web, in three categories mixed across it so every path out picks up some of each. Each level introduces its own mechanics (see "Progression"):
  - **Bricks:** each special brick's count or chance, and the nodes that improve them: Splitter (and its Health and Spread), Booster (and its Speed), Knockback (and its Distance and Freeze), Black Hole (and its Speed and the Wormhole), Cannon (and its Pierce and the Booster Shot), Gold (worth 20 bricks) and Tough (3 HP).
  - **Powers:** each power's brick (Zap, Blast, Valve, Volley, Multiply), Power Brick (one more brick of every power owned), and Zap Range, Zap Damage, Blast Size, Blast Damage, Shockwave, Valve Duration and Valve Kick.
  - **Arena:** base stats and rules: paddle size, paddle speed, Spare Ball, combos and their window, the Rear Paddle, the Guide (a line showing where the ball will launch) and Guide Bounces, Multiball, Pierce and Catch.

## Progression

- Each level has a boss. The first round that kills it wins the level, unlocks the next one and pays the level's keys.
- A new level is usually too hard on the first try. Lost rounds still pay out, so upgrades make the retry easier.
- **Every level goes through three stages**, counted in rounds from the first time the player reaches it, with the upgrades they had then:
  1. **Almost unbeatable.** The first rounds pay but don't win. Losing still buys upgrades.
  2. **Beatable with skill.** A few upgrades in, good aim wins it; an average player doesn't yet.
  3. **Easy.** With the upgrades that are reasonable for this level, winning it takes little skill.
- **Each stage is longer on each later level.** The goals, in rounds from the level's first round:

  | Level | Stage 1 ends | Stage 2 ends |
  |---|---|---|
  | 1 | 2 | 6 |
  | 2 | 4 | 10 |
  | 3 | 6 | 16 |

  The whole demo comes to about 30 rounds. Level 1 is the tutorial, and its stage 1 is a round or two.
- **Rules that come with the stages:**
  - **The first round** pays a cheap first upgrade (the seed node, Paddle Speed) even when it is played badly, and with some skill it also pays for a more useful one.
  - **The first few purchases show the core of the game.** Aim and special bricks make combos, and combos make the round exciting. So they include Combo and the Booster.
  - **The stages overlap.** A level's stage 3 comes at about the same time as the next level's stage 1, and a lost round on the new level pays more than a round on the old one. Otherwise farming the old level beats trying the new one.
  - **Each level introduces its own mechanics.** A mechanic is one thing in play that upgrades bring in or change, such as the Splitter, and the primary glyph of an upgrade's icon names it. Each level brings in a few on purpose, with few extensions of them on the same level, and later levels mix extensions of earlier mechanics with their own new ones. Only prices put a mechanic on a level; a key is the hard gate where one is needed. The terms and the current mechanics of each level are in [upgrades.md](design/upgrades.md#mechanics-by-level).
  - **A round's length comes from the player.** Rounds last longer only because the player scores more and holds the field back, and end sooner when it's time to go back and upgrade. Each boss's HP is set so a level's late phase can kill it before it reaches the line and its early phase can't.
- **How it is measured:** the balance bot's campaign (`tests/run.sh bot campaign`) prints a stages table. Stage 1 ends on the first round its good player wins 10% of tries; stage 2 ends on the first round its clumsy player wins half. It also prints what a round pays on the new level and on the old one when the new level is reached. The goals above are `STAGE_GOALS` in `tests/balance.gd`; change them in both places. The bot's skills differ in their reaction time and aim. The bot is a stand-in, and playing the game by hand settles it.
- **Where it stands:** not measured since the redesign. Boss HP, the boss's lump sums, the advance's speeds and the prices were set by arithmetic in one pass (see [levels.md](design/levels.md) and [upgrades.md](design/upgrades.md#the-demos-web)), from what the old 20 s rounds paid a second and how long each boss stands on screen; then boss HP was raised a guessed quarter once the moat kept balls from going behind it. The bot's phase table, stage rounds and prices all need measuring again.
- Any unlocked level can be replayed. There is no deliberate payout curve, but later levels hold more bricks and pay a bigger lump sum, so they pay more.
- There is one save slot. It holds the coin balance, the upgrade ranks and the web nodes bought, the highest level unlocked and how many times each hint has shown.
- There is no prestige or reset layer; that is out of scope for the demo.

## Win / lose

Win the demo by killing the final level's boss. There is no loss state beyond the round: a lost round still pays for what it broke, and you retry with upgrades.

## Controls

- In a round: W/S or the up/down arrows move the paddle. With the mouse, the paddle chases the cursor's vertical position at paddle speed. A left click or Space launches the ball waiting on the paddle, sends caught balls, or fires the next power in the queue. With Catch, holding right click or Shift catches balls at the paddle. Esc, or the pause button, pauses.
- Between rounds: the mouse. Click a node to buy it, right click to undo it, drag to pan the web and scroll to zoom it; the arrows, Enter and Backspace do the same from the keyboard. Esc, or the back button, goes one step back (see `docs/design/overview.md`).

## Onboarding

There is no tutorial. A new player learns from hints: a line of text, or a control that swells, each shown at the moment it is about (the first round's launch, the first power caught, the first visit to the upgrades) and gone when the player does the thing it asks. A hint never pauses the round and never needs a click to dismiss, and each shows only a few times in a save's life. The list of hints, what each says and when, is the table at the top of `src/autoload/hints.gd`; how they are drawn is in `docs/art.md`.

## Target audience & platform

Steam players who like incremental games, especially bright, flashy, casual ones. Inspirations: Balatro, "Sir, We Have an Orc Problem".

## Art & audio

A modern take on arcade and Atari: everything on screen is as simple as a 2600 game, and the modern part is how it moves and lights up. Sizes, effects, type and UI rules for building real assets are in `docs/art.md`.

- **Shapes:** bricks, paddle and ball are flat, solid rectangles with no textures, outlines or bevels. A brick's hole shows its HP; its colour shows its kind.
- **Palette:** a subset of Endesga 64, with about 11 lit colours on a dark background and one hue per meaning. The ball is always the brightest, clearest object on screen, and effects never use its colour. The colours and their meanings are in `docs/palette.md`.
- **Type:** big, blocky numbers for the coins, keys and combo.
- **Glow:** bloom on the flat colours, so simple shapes still read as bright lights.
- **Effects:** particles on every break, light screen shake, a brief freeze on big hits, ball trails and pop-ups, a heavy shove on every boss hit and a slow-motion explosion when it dies. Effects scale with the combo: the board is quiet early and turns into a light show when a big combo lands.
- **Motion:** smooth 60 fps and eased animation, even though the art looks low-res.
- **CRT:** scanlines and screen curvature as a filter over the whole game. It's on by default and can be turned off in Settings.
- **Audio:** square-wave bleeps whose pitch climbs with each hit in a combo, given modern punch, over music: one piece per level in stems, which the combo heats and each cash-out answers. Every sound is synthesised by a script (see `docs/audio.md`).
- **Accessibility:** a "reduce flashing" toggle in Settings.

## Demo

The demo is the first build. It is the whole loop with its look and sound, on three levels:

- Levels 1–3 from `docs/design/levels.md`, each with its boss.
- Play → Summary, with Retry, Next and Upgrades on the Summary.
- The ball and paddle from `docs/design/physics.md`.
- The upgrade web, with its three categories: Arena, Bricks and Powers. The 41 upgrades and the 92-node web are in `docs/design/upgrades.md`.
- The special bricks, the chains and the five powers from `docs/design/bricks.md`.
- Coins, and keys for the first boss kill on each level.
- Art, effects and the CRT filter as described above and in `docs/art.md`. Sound effects and music from `docs/audio.md`.
- Main menu, Settings (CRT, reduce flashing, music and sound volume, mute in background) and one save slot.
- The onboarding hints (see "Onboarding").

Out of the demo: more levels, a prestige layer.

The demo exists to test whether chain reactions and combos are fun and whether the levels hit the difficulty target. It is judged by playing it. Where the docs don't give a number, the implementation makes its best guess and keeps the value easy to tune.

## Open questions

The demo gives the first two a first value, not yet set by a person. Playing the demo is what settles them:

1. **The coin formula.** How the tally of bricks and combos turns into coins. The upgrade costs move with it. First value: the placeholder, 1 coin per hit on a level brick, each combo's points times the multiplier that combo reached, with a gold brick counting as 20, and the boss's lump sum added flat (`docs/design/overview.md`, "Coins"). The formula is `Coins.total` in `src/sim/coins.gd`; its numbers are `coins_per_brick` and the combo numbers in `data/balance.tres`, each special brick's `worth` in `data/kinds/` and each level's `boss_pay`.
2. **Combo numbers.** The window, how it shrinks and how the multiplier steps. First values: the `combo_` numbers in `data/balance.tres`, and the copies and prices of Combo in `data/upgrades/combo.tres`. What they come to is in `docs/design/upgrades.md`, "Open questions".
3. **A ceiling on arena size.** Still open. Very big levels shrink the ball and bricks to a few pixels (see `docs/art.md`, "Arena zoom"). The demo's largest level is 20 rows (see `docs/design/levels.md`).
4. **The balance.** Boss HP, the lump sums, the advance and the prices were guessed, not measured (see "Where it stands").
5. **Screens with no mockup.** Answered by building them: the Summary, the main menu and Settings are described in `docs/art.md` as built. Nobody has judged their look yet.

## Risks

1. **Difficulty tuning.** Every level needs to be too hard on the first try but doable after upgrades, and its boss has to die in time only once the player has the upgrades for it. This is the biggest risk, and the demo is built to test it.
2. **Paddle feel.** Breakout lives or dies on ball physics and paddle response, so prototype it early. Because losing the last ball ends the round, a bad-feeling paddle makes every lost ball feel unfair.
3. **Effects feel.** Flat rectangles keep the art cheap, so the polish has to come from effects, sound and the CRT filter. Making them punchy without hiding the ball, while a chain clears the screen, is the part most likely to fall flat.
