# BreakIn cremental

**Hook:** chain reactions. A breakout-style incremental game whose upgrades keep getting stronger, until one hit sets off a cascade that clears the screen. The logline is still to be written.

*Status: WIP. Every decision below is provisional. Details are in `docs/design/`: `overview.md` (flow, ending a round, coins, save), `levels.md` (grid, the advance, the boss, layouts), `physics.md` (ball, paddle and the Shield), `bricks.md` (brick HP, damage, procs and chains) and `upgrades.md` (web, categories, the list). Sound is in `docs/audio.md` and the code structure is in `docs/architecture.md`. The ball build (2026-12-14) is written into these docs and is being built (tickets 080 to 097; see `docs/design/redesign.md`).*

## Unique selling point

Breakout as a power fantasy. The field advances on the paddle, its bricks tougher the deeper it goes, and a boss at its far end has to die before it reaches the loss line; every brick that gets there first breaks and shrinks the paddle. Upgrades build the ball, as in casual incremental roguelites: more damage, more speed, and procs (explosions, chain lightning, frag, burns), each with its own trigger, that set each other off. Paddle skill is the floor; the build is what makes the screen explode late.

## Core fantasy

Feel the build come together: a stubborn wall of bricks turns into a cascade of breaks, a dying boss and an ever-climbing coin counter. Paddle skill gets you by early; upgrades and their chains carry you late.

## Core loop

1. **Upgrades:** spend coins in the upgrade web, then pick an unlocked level.
2. **Play:** the round starts straight away, with the ball on the paddle. The field advances until the boss dies, the boss crosses the loss line or the last ball is lost. The HP taken, the breaks and the combos are tallied either way.
3. **Summary:** shows the tally, the coins it pays and whether the boss died. Retry the level (a new round on a new seed), or after a win go on to the next one, or go back to Upgrades (step 1).

## Key mechanics

- **Arena:** horizontal. The paddle sits on the left edge and moves up and down; the back wall is on the right; the paddle side is open. The board is a grid whose size is set per level: a level picks its row count (a multiple of 4), columns are rows × 3.75, and the view zooms to fit. The base size is 60 × 16.
- **Bricks:** a brick is 1 column × 2 rows and has HP, the damage needed to break it, which grows from the front of a level's field to its back and from one level to the next ([bricks.md](design/bricks.md#brick-hp)). Its HP shows only as a hole sized by the share it has lost; no number shows. Every level brick is plain.
- **Levels:** each level is a hand-painted pattern (one Godot scene each) that the round repeats up to an end distance, then a moat and the boss (see [levels.md](design/levels.md)).
- **The advance:** there is no timer. The whole field, the boss included, steps toward the paddle on a beat set per level, which no upgrade changes. Only Shove pushes it back. The loss line is 4 brick widths right of the paddle. A level brick that crosses it breaks, paying nothing, and the field goes on.
- **The boss:** a big brick with a lot of HP at the far end of the field. Every kind of damage hurts it, once per hit. Killing it wins the round and pays a lump sum.
- **Ball:** it moves at a constant speed, which Ball Speed raises, and only changes direction when it bounces. The angle off the paddle depends on where the ball hits it, as in classic Breakout. With the Return Lane a ball coming back by the paddle is slowed, so a fast ball stays returnable. With Boss Rush each hit on the boss speeds the ball up for the rest of the round. Each hit deals the ball's damage, which may crit. Multiball follows each launch with more balls down the same line, and a splitter brick splits a ball that hits it.
- **The paddle's HP:** its length. Each step that carries level bricks across the loss line takes a quarter of its full length (Paddle Size's), down to a brick's length at least; 3 s after the last crossing it grows back 2% of its full length a second. Regen and Recovery speed that up. It lasts only the round.
- **Losing:** a round is lost when the boss crosses the loss line, or when the last ball gets past the paddle and the Shield with nothing keeping the round alive ([overview.md](design/overview.md)). Every round pays for what it broke, won or lost.
- **Procs:** each has its own trigger and its own damage upgrade. Explosion: explosive bricks, made by chance as the field comes in, blast a square round them when they break. Chain Lightning: a ball's hit has a low chance to send an arc jumping brick to brick, raised by a static charge that builds while the ball is away from the paddle. Frag: the paddle loads the ball with charges, and each of its next brick hits throws shards a moment later. Burn: while the combo is high, a ball's hit sets the brick burning, damage over time that spreads when it breaks. Each deals a share of the hit's damage ([bricks.md](design/bricks.md#procs)).
- **Chains:** the triggers chain on their own: a blast that breaks an explosive brick sets it off, a burning brick spreads its fire as it breaks, and every proc's hit grows the combo that keeps Burn on, so one hit can set off a chain across the field. Each step lands 0.15 s after the one before, so a chain can be followed step by step ([bricks.md](design/bricks.md#chains)).
- **The Shield:** layers behind the paddle, each sending back one ball the paddle missed, then growing back ([physics.md](design/physics.md#the-shield)).
- **Coins:** the main currency; the other is keys (below). Every point of HP taken off a level brick pays 1 coin, multiplied by the combo, plus the boss's lump sum.
- **Combos:** off at the start, then unlocked and upgraded through Damage upgrades. Each hit on a level brick within the combo window, a proc's included, whether it breaks the brick or not, extends the combo and raises its multiplier, which multiplies the coins of every hit in that combo. The window shrinks as the combo grows, so long combos need dense hits. If the window runs out, the combo resets. Combo Window widens it, and Combo Damage, late, makes a running combo raise damage too.
- **Upgrade web:** grows out from one seed node, paddle speed. Buying a node unlocks its neighbours. Each node holds one upgrade, which can be bought one or more times, each copy more expensive than the last. The first boss kill on levels 1, 2 and 3 pays 1, 3 and 5 keys, which gate two mechanics with no coins: Chain Lightning on level 2 for 1 key and Frag on level 3 for 3. A copy can be undone for what it cost, as long as every other owned node still reaches the seed without it. The demo has 38 upgrades on a 38-node web, in four categories mixed across it so every path out picks up some of each. Each level introduces its own mechanics (see "Progression"):
  - **Damage:** what a hit does, and what there is to hit: Damage, Damage %, Crit, Crit Damage, Combo, Combo Window, Combo Damage, Fracture, Fault Lines, Arena Size.
  - **Speed:** how often it hits: Ball Speed, Multiball, Splitter, Splitter Health, Splitter Split, Return Lane, Boss Rush.
  - **Procs:** what sets off more damage: Explosion, Explosion Size, Explosion Damage, Chain Lightning, Static, Capacitor, Arcs, Lightning Damage, Frag, Magazine, Shards, Frag Damage, Burn, Kindling, Burn Damage.
  - **Survival:** holding the field: Paddle Speed, Paddle Size, Regen, Recovery, Shield, Shove.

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
  - **The first round** pays a cheap first upgrade (the seed node, Paddle Speed) even when it is played badly, and with some skill it also pays for a more useful one (Damage, at 8).
  - **The first few purchases show the core of the game.** Damage breaks bricks, combos make the round exciting and procs make it explode. So they include Damage, Combo and the first proc, Explosion.
  - **The stages overlap.** A level's stage 3 comes at about the same time as the next level's stage 1, and a lost round on the new level pays more than a round on the old one. Otherwise farming the old level beats trying the new one.
  - **Each level introduces its own mechanics.** A mechanic is one thing in play that upgrades bring in or change, such as Explosion, and the primary glyph of an upgrade's icon names it. Each level brings in a few on purpose, with few extensions of them on the same level, and later levels mix extensions of earlier mechanics with their own new ones. Only prices put a mechanic on a level; a key is the hard gate where one is needed: Chain Lightning on level 2 (1 key) and Frag on level 3 (3 keys). The terms and the mechanics of each level are in [upgrades.md](design/upgrades.md#mechanics-by-level).
  - **A round's length comes from the player.** Rounds last longer only because the player deals more damage and holds the field back, and end sooner when it's time to go back and upgrade. Each level's brick HP and its boss's HP are set so a level's late phase can clear the field and kill the boss before it reaches the line and its early phase can't.
- **How it is measured:** the balance bot's campaign (`tests/run.sh bot campaign`) prints a stages table. Stage 1 ends on the first round its good player wins 10% of tries; stage 2 ends on the first round its clumsy player wins half. It also prints what a round pays on the new level and on the old one when the new level is reached. The goals above are `STAGE_GOALS` in `tests/balance.gd`; change them in both places. The bot's skills differ in their reaction time and aim. The bot is a stand-in, and playing the game by hand settles it.
- **Where it stands:** set by arithmetic, not measured. The ball build's brick HP, boss HP, lump sums and prices come from the small model in 072's spec (`plan/mockups-ball/r/072-1-upgrade-list.html`), whose average player buys the cheapest copy after each round; it ends stage 1 late on levels 2 and 3, accepted for now ([upgrades.md](design/upgrades.md#the-list)). Ticket 096 measures them with the bot, and the owner rebalances after playing.
- Any unlocked level can be replayed. There is no deliberate payout curve, but later levels' bricks have more HP and their bosses pay a bigger lump sum, so they pay more.
- There is one save slot. It holds the coin balance, the upgrade ranks, the highest level unlocked and how many times each hint has shown.
- There is no prestige or reset layer; that is out of scope for the demo.

## Win / lose

Win the demo by killing the final level's boss. There is no loss state beyond the round: a lost round still pays for what it broke, and you retry with upgrades.

## Controls

- In a round: W/S or the up/down arrows move the paddle. With the mouse, the paddle chases the cursor's vertical position at paddle speed. A left click or Space launches the ball waiting on the paddle. Esc, or the pause button, pauses.
- Between rounds: the mouse. Click a node to buy its next copy, right click to undo its last, drag to pan the web and scroll to zoom it; the arrows, Enter and Backspace do the same from the keyboard. Esc, or the back button, goes one step back (see `docs/design/overview.md`).

## Onboarding

There is no tutorial. A new player learns from hints: a line of text, or a control that swells, each shown at the moment it is about (the first round's launch, the first visit to the upgrades) and gone when the player does the thing it asks. A hint never pauses the round and never needs a click to dismiss, and each shows only a few times in a save's life. The list of hints, what each says and when, is the table at the top of `src/autoload/hints.gd`; how they are drawn is in `docs/art.md`. The hints about powers and catching go with them.

## Target audience & platform

Steam players who like incremental games, especially bright, flashy, casual ones. Inspirations: Balatro, "Sir, We Have an Orc Problem".

## Art & audio

A modern take on arcade and Atari: everything on screen is as simple as a 2600 game, and the modern part is how it moves and lights up. Sizes, effects, type and UI rules for building real assets are in `docs/art.md`.

- **Shapes:** bricks, paddle and ball are flat, solid rectangles with no textures, outlines or bevels. A brick's hole shows its HP; its colour shows its kind.
- **Palette:** a subset of Endesga 64, with about 11 lit colours on a dark background and one hue per meaning. The ball is always the brightest, clearest object on screen, and effects never use its colour. The colours and their meanings are in `docs/palette.md`.
- **Type:** big, blocky numbers for the coins, keys and combo.
- **Glow:** bloom on the flat colours, so simple shapes still read as bright lights.
- **Effects:** particles on every break, light screen shake, a brief freeze on big hits and crits, ball trails, a look of its own for each proc, a heavy shove on every boss hit and a slow-motion explosion when it dies. No damage numbers pop up. Effects scale with the combo: the board is quiet early and turns into a light show when a big combo lands.
- **Motion:** smooth 60 fps and eased animation, even though the art looks low-res.
- **CRT:** scanlines and screen curvature as a filter over the whole game. It's on by default and can be turned off in Settings.
- **Audio:** square-wave bleeps whose pitch climbs with each hit in a combo, given modern punch, over music: one piece per level in stems, which the combo heats and each cash-out answers. Every sound is synthesised by a script (see `docs/audio.md`).
- **Accessibility:** a "reduce flashing" toggle in Settings.

## Demo

The demo is the first build. It is the whole loop with its look and sound, on three levels:

- Levels 1–3 from `docs/design/levels.md`, each with its boss.
- Play → Summary, with Retry, Next and Upgrades on the Summary.
- The ball and paddle from `docs/design/physics.md`.
- The upgrade web, with its four categories: Damage, Speed, Procs and Survival. The 38 upgrades are in `docs/design/upgrades.md`.
- Brick HP, damage, the procs and their chains from `docs/design/bricks.md`.
- Coins, and keys for the first boss kill on each level.
- Art, effects and the CRT filter as described above and in `docs/art.md`. Sound effects and music from `docs/audio.md`.
- Main menu, Settings (CRT, reduce flashing, music and sound volume, mute in background) and one save slot.
- The onboarding hints (see "Onboarding").

Out of the demo: more levels, a prestige layer.

The demo exists to test whether the ball build, its chain reactions and combos are fun and whether the levels hit the difficulty target. It is judged by playing it. Where the docs don't give a number, the implementation makes its best guess and keeps the value easy to tune.

## Open questions

The demo gives the first two a first value, not yet set by a person. Playing the demo is what settles them:

1. **The coin formula.** How the tally turns into coins. The upgrade costs move with it. First value: every point of HP taken off a level brick pays 1 coin, each combo's coins times the multiplier that combo reached, and the boss's lump sum added flat (`docs/design/overview.md`, "Coins"). The formula is `Coins.total` in `src/sim/coins.gd`; its numbers are in `data/balance.tres` and each level's `boss_pay`.
2. **Combo numbers.** The window, how it shrinks and how the multiplier steps. First values: the `combo_` numbers in `data/balance.tres`, and the copies and prices of Combo in `data/upgrades/combo.tres`. What they come to is in `docs/design/upgrades.md`, "Open questions".
3. **A ceiling on arena size.** First value: 32 rows. Very big levels shrink the ball and bricks to a few pixels (see `docs/art.md`, "Arena zoom"). The demo's largest level is 20 rows, and Arena Size's 3 copies of 4 rows take it to 32 (zoom 0.59: a brick 8.3 × 36.8 px, the ball 7.1 px; see `docs/design/levels.md`, "Arena size"). Whether that still reads is unseen.
4. **The balance.** Brick HP, boss HP, the lump sums and the prices were set by arithmetic, not measured (see "Where it stands").
5. **Screens with no mockup.** Answered by building them: the Summary, the main menu and Settings are described in `docs/art.md` as built. Nobody has judged their look yet.

## Risks

1. **Difficulty tuning.** Every level needs to be too hard on the first try but doable after upgrades, and its boss has to die in time only once the player has the upgrades for it. This is the biggest risk, and the demo is built to test it.
2. **Paddle feel.** Breakout lives or dies on ball physics and paddle response, so prototype it early. Because losing the last ball ends the round, a bad-feeling paddle makes every lost ball feel unfair.
3. **Effects feel.** Flat rectangles keep the art cheap, so the polish has to come from effects, sound and the CRT filter. Making them punchy without hiding the ball, while a chain clears the screen, is the part most likely to fall flat.
