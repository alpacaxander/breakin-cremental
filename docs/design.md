# BreakIn cremental

**Hook:** chain reactions. A breakout-style incremental game whose upgrades keep getting stronger, until one hit sets off a cascade that clears the screen. The logline is still to be written.

*Every decision below is provisional. Details are in `docs/design/`: `overview.md` (flow, ending a round, coins, save), `levels.md` (grid, the advance, the boss, layouts), `physics.md` (ball, paddle and the Shield), `bricks.md` (brick HP, damage, procs and chains) and `upgrades.md` (web, categories, the list). Sound is in `docs/audio.md` and the code structure is in `docs/architecture.md`.*

## Unique selling point

Breakout as a power fantasy. The field advances on the paddle, its bricks tougher the deeper it goes, and a boss at its far end has to die before it reaches the loss line; every brick that gets there first breaks and shrinks the paddle. Upgrades build the ball, as in casual incremental roguelites: more damage, more speed, and procs (explosions, chain lightning, frag, burns), each with its own trigger, that set each other off. Paddle skill is the floor; the build is what makes the screen explode late.

## Core fantasy

Feel the build come together: a stubborn wall of bricks turns into a cascade of breaks, a dying boss and an ever-climbing coin counter. Paddle skill gets you by early; upgrades and their chains carry you late.

## Core loop

1. **Upgrades:** spend coins in the upgrade web, then pick an unlocked level.
2. **Play:** the round starts straight away, with the ball on the paddle. The field advances until the boss dies, the boss crosses the loss line or the last ball is lost. The breaks and the combos are tallied either way.
3. **Summary:** shows the tally, the coins it pays and whether the boss died. Retry the level (a new round on a new seed), or after a win go on to the next one, or go back to Upgrades (step 1).

## Key mechanics

Each in one line; the rules and numbers are in the doc it links.

- **Arena:** horizontal. The paddle sits on the left edge and moves up and down, the back wall is on the right and the paddle side is open; each level sets the grid's size, and the view zooms to fit ([levels.md](design/levels.md#rules)).
- **Bricks:** each has HP, which grows deeper into the field and from level to level, shown only as a hole sized by the share lost ([bricks.md](design/bricks.md#brick-hp)).
- **Levels:** each is a hand-painted pattern that the round repeats up to an end distance, then a moat and the boss ([levels.md](design/levels.md#building-a-level)); Brick Density packs it tighter, each level its own way ([levels.md](design/levels.md#arena-size)).
- **The advance:** there is no timer. The whole field steps toward the paddle on a beat set per level, and a level brick that crosses the loss line breaks and shrinks the paddle ([levels.md](design/levels.md#the-advance)).
- **The boss:** a big brick at the field's far end, which lays the rest of its level as it comes on (414), at half the field's speed on average, each brick a ghost until it lands, and lays nothing more once it reaches the arena's middle, which it reaches when it did before 414; killing it wins the round; its first kill pays the level's key, and no coins ([levels.md](design/levels.md#the-boss)).
- **Ball:** its speed set by Ball Speed plus flat boosts from Boss Rush and booster bricks, with no cap, a new direction only on a bounce, and its damage on every hit, which may crit or be raised by a conditional damage ([physics.md](design/physics.md#ball)).
- **The paddle's HP:** its length, which each crossing brick shrinks, down to nothing, and which grows back after a pause ([physics.md](design/physics.md#paddle)).
- **Losing:** the boss crosses the loss line, or the last ball is lost with nothing keeping the round alive, as it is once the bricks have shrunk the paddle to nothing; every round pays, won or lost ([overview.md](design/overview.md#level-phases)).
- **Procs:** Explosion, Chain Lightning, Frag and Burn, each with its own trigger and its own damage upgrade ([bricks.md](design/bricks.md#procs)).
- **Chains:** the procs set each other off, a step at a time, so one hit can set off a chain across the field ([bricks.md](design/bricks.md#chains)).
- **The Shield:** layers behind the paddle, each sending back one ball the paddle missed, then growing back ([physics.md](design/physics.md#the-shield)).
- **Coins:** the main currency: each level brick broken pays its size (4 squares for a whole brick) plus the level, times the combo, whatever its HP ([overview.md](design/overview.md#coins)).
- **Combos:** hits close together build a multiplier on their coins, with a window that shrinks as the combo grows and ends the combo when it runs out ("Open questions", 2).
- **Upgrade web:** grows out from one seed node. Buying a node unlocks its neighbours, each node holds one upgrade's copies, and each first boss kill pays a key for one of four procs, the player's pick. Every upgrade costs one resource. Five categories: Damage, Speed, Procs, Survival and Gold, whose upgrades (each key node's most multiplicative one) cost gold ([upgrades.md](design/upgrades.md)).

## Progression

*Planned (133): this section is the incremental pacing design, written ahead of the code (ticket 134; tickets 135 to 143 build it). The ball build's stages and their bot are in `git show c3e443b:docs/design.md`. A doc line marked "planned (13x)" is not in the code yet; that ticket builds it.*

- **Number go up.** The game is an incremental roguelite: the player gets ever stronger, earns ever more and buys ever more upgrades because they can afford them.
- Each level has a boss. The first round that kills it wins the level, unlocks the next one and pays 1 key.
- **Every level goes through three phases**, counted in rounds:
  1. **The bricks are too tough.** From the level's first round. Rounds end early, because the bricks are scaled to be hard to break: they reach the line and shrink the paddle to nothing ([overview.md](design/overview.md#level-phases)). Each round gets further because of the upgrades bought between. On level 1 the first round, with nothing owned, clears a little of the front: a check of the starting state, not a strict number (set for Columns, which level 1 plays again since 316; 301 checked it on Invaders, level 1 under 300's order). The field's starting distance and level 1's front HP are tuned to it.
  2. **The boss is reached.** From the first round that takes at least 25% of the boss's HP, to the first kill. The player keeps buying until a round does enough to it: late in level 1's, the boss's own upgrades ([upgrades.md](design/upgrades.md#mechanics-by-level)). It lasts about half as many rounds as phase 1. A level with open lanes (a ball down an empty row of March) may start it early; that is accepted, and the bot's report shows the distance reached beside it.
  3. **The boss is beaten and farmed.** From the first kill to the round on which one round of level N+1 pays more than one clear of level N. Until then a player for whom level N+1's phase 1 is too hard comes back to clear level N for coins, so it overlaps level N+1's phase 1 moderately: level N+1 overtakes N about halfway through its phase 1.
- **The pace.** Phase 1 of level 1 lasts 10 to 20 rounds; the rounds a phase shrink by about the same factor each level (×0.77) to 1 or 2 at level 10, and level out from there. Guidance, not a hard requirement.
- **The order of the levels** (316, then 379 swapping Blocks and Jostle): the ten patterns in the owner's order by how interesting they are, least interesting first: Columns, March, Checkerboard, Scatter, Stairs, Jostle, Teeth, Invaders, Locks, Blocks, so the most interesting come late and the demo, the first 3 levels, is Columns, March and Checkerboard. It replaced 300's order by upgrade factor (299, lowest first: Invaders, March, Stairs, Locks, Teeth, Jostle, Checkerboard, Scatter, Columns, Blocks). Each level keeps its place's HP, arena size and pace whatever it plays ([levels.md](design/levels.md#the-boss)).

  | Level | Phase 1 | Phase 2 | Phase 3 (to the overtake) |
  |---|---|---|---|
  | 1 | 10–20 | 5–10 | 4–8 |
  | 2 | 8–15 | 4–8 | 3–6 |
  | 3 | 6–12 | 3–6 | 2–5 |
  | 10 and on | 1–2 | 1 | 1 |

  The demo's old goal of about 30 rounds is set aside for this experiment on the pace.
- **Rules that come with the phases:**
  - **A purchase at least every 2 rounds.** Prices grow gently (×1.15 to ×1.5 a copy for a typical upgrade, with many copies), so every round or two buys something.
  - **The first round** pays for the seed node (Damage) even when played badly, and with some skill for Paddle Speed off it too.
  - **Level 1's ball** does little to the bricks at first and by the level's end breaks its front bricks in one hit and its back ones in two.
  - **Each level brings in its own kind of power**: level 1 the basic stats, level 2 the fun mechanics and the first key's choice, level 3 the ways to grow exponentially (gold's multipliers, conditional damage and speed). Only prices put a mechanic on a level, and the key nodes sit behind gates priced for their phase; keys give the player a choice, never a hard lockout ([upgrades.md](design/upgrades.md#mechanics-by-level)).
  - **A round's length comes from the player.** Rounds last longer only because the player deals more damage and holds the field back. Each level's brick HP and its boss's HP are set so phase 1 can't reach the boss and phase 3 kills it with ease.
- **How it is measured** *(the player, the round sampler and the paths built, 136 and 137; the report planned, 138)*: the balance bot, one player that plays well (today's good skill) but moves the paddle at 80% of its upgraded speed, so it drops balls when the paddle has shrunk, the ball is fast or several are in play. A round sampler plays one level with one set of upgrades over many seeds, in many processes at once, and tallies what each round paid, how far it got, how much of the boss's HP it took and whether it killed it, and the damage by source. Paths chain it from a fresh save: sample, bank the mean pay (what a player replaying the level earns a round; the median until 297), spend it by a strategy, repeat, on whichever unlocked level pays more a round on average. The strategies: cheapest first, best value (power per coin), save up for the next unlock, one category first, and each order of key choices. The report is an HTML page in the ball build gallery: per strategy over rounds, the coins and gold a round, the distance reached, the damage by source, the rounds between purchases and the phase boundaries; the upgrade web at each phase change, with what is owned, on offer and affordable; and flags where a phase is too long or short for its band, more than 2 rounds in a row buy nothing, a level is overtaken too early or too late, or a stat hits its ceiling early. The bot is a stand-in; playing the game by hand settles it.
- **Where it stands** *(296, measured by `bot presets` on all 11 strategies, 11 seeds a step, on the 10-level web and the 10 levels, 4 to 10 on Columns; the [report](../plan/mockups-ball/r/296-1-bot-report.html) is in the ball build gallery, with [229](../plan/229-ten-level-web.md)'s pacing table beside each level; 165's 3-level pass and the passes between are in its [report](../plan/mockups-ball/r/165-1-bot-report.html) and `git log`)*: a brick pays its size plus the level, so a round pays by the bricks it breaks, and the HP sets only how many hits each takes. Bricks 2 to 25, 60 to 120 and 120 to 360 HP on levels 1 to 3, then each front ×6, ×8, ×6, ×3, ×6, ×6 and ×6 the last level's (720 at level 4 to 22.4M at 10), each back 3 × its front; bosses 1,400, 25,000 and 450,000, then 8,000 × the back HP (17.3M at level 4 to 537B at 10) ([levels.md](design/levels.md#the-boss)). Prices: levels 1 to 3 as 164 and 185 left them but Multiball 450 and Frag 2,000 (it heads the Procs branch, so it gates Chain Lightning); from level 4 each node priced from the pay of its offer ([upgrades.md](design/upgrades.md#the-list), "296's prices"); Frag's shards 75% of the hit to start. 7 of 11 strategies clear level 10, in 71 (income first) to 118 rounds (hits first); best value takes 77 rounds and 438 copies, round 1 breaking 14 bricks for 50 coins: level 1's phases 14, 8 and 8 rounds (229: 15, 7, 6), level 2's 10, 5 and 7 (12, 6, 5), level 3's 6, 3 and 2 (9, 4, 4), level 4's 3, 2 and 1 (7, 3, 3), then 1 to 4 rounds a level, phase 2 mostly 0, to level 10 from round 73 and its clear at 77; copies a round 2.3, 2.7 and 3.5 on levels 1 to 3 (229: 2, 2.4, 2.9), then 6 to 19 (3.5 to 10); median pay about 50 to 2,900, 3,400 to 18,000 and 22,000 to 31,000 on levels 1 to 3, then ×2 to ×4 a level to about 49M at level 10. Save up runs 81 rounds, cheapest 95, control first 117. Still off: levels 4 to 6 fall in 1 to 6 rounds, as the web's multipliers (Boss Damage, Lightning Damage with the boss grounding the arcs, Damage %, the conditional damages) stack faster than the HP grows and the pay jumps ×4 to ×10 a level; the boss dies on the round it is reached from level 5 on, so phase 2 is 0; from level 6 a round is a coin flip, the opening either clearing the front or the field taking the paddle in about 20 s (pay ~1% of a clear), so one copy flips a median; Brick Density (key 8) can make every level collapse that way; damage and procs first never clears level 3 and the explosion, frag and burn personalities stop at levels 4 to 6 in 150 rounds, buying their proc's upgrades priced for later levels. 297 weighs what tuning cannot fix. 228 then cut Multiball to 300 (from 450): from about 14 Damage copies a level 1 round loses its ball at the same point and pays 227 however hard it hits, and Multiball, the gate to the paddle's branch, cost two of those rounds, so the paths bought a useless Damage copy a round for 7 to 14 rounds. Now best value has no dead stretch and clears level 10 in 71 rounds, level 1's phases 7, 11 and 6, levels 2 and 3's 9, 8 and 5 and 4, 5 and 2; save up 70, cheapest 89 ([report](../plan/mockups-ball/r/228-1-dead-stretches.html)). 297 then resolved the tree's major issues ([page](../plan/mockups-ball/r/297-1-tree-issues.html)): the bot banks a sample's mean pay, as a late round is all or nothing and a median flipped with one copy (Multiball 225 to match); Crit Damage and Execute swapped places; a shove never pushes the field past where it began. Best value now clears level 10 in 74 rounds (level 1 8, 12 and 5; level 2 8, 7 and 6; level 3 6, 2 and 2), save up 79, cheapest 93, chain lightning first 106 (132). 301 then retuned the HP on the ordered levels (300), with only best-value paths and no presets before the owner stopped the bot, so these are the last numbers measured: level 1 boss 900; level 2 45 to 100; level 4 1,440 to 4,320, boss 12M; then 34,560 to 103,680 (5B), 138,240 to 414,720 (4.98B), 1.66M to 4.98M (120B), 19.9M to 59.7M (960B), 119M to 358M (8.6T) and 717M to 2.15B (52T) on levels 5 to 10 ([levels.md](design/levels.md#the-boss)); prices unchanged. On the ordered levels at 296's HP best value took 87 rounds, levels 5, 7 and 9 falling in 1 or 2 rounds each (Teeth and Checkerboard open to a cascade, as Boss Damage makes 70 to 80% of the damage). The second pass (92 rounds, the last full one) gave levels 1 to 10 10/7/12, 20/5/5, 6/6/1, 0/6/1, 1/4/1, 1/7/1, 0/8/1, then 1 round each for 8 and 9 and 2 for 10 (229: 15/7/6, 12/6/5, 9/4/4, 7/3/3, 5/3/2, 4/2/2, 3/2/1, 2.5/1/1, 2/1/1, 1.5/1/1); the third, cut at round 68, reached levels 2 to 5 at rounds 30, 49, 57 and 64. Levels 6 to 10's last numbers and the other 10 strategies are unmeasured, and copies a round from level 5 run 8 to 50 (229: 4 to 10). The owner rebalances after playing.
- Any unlocked level can be replayed. There is no deliberate payout curve, but a later level's bricks pay 1 more each, so it pays more.
- There is one save slot ([overview.md](design/overview.md#save-data)).
- There is no prestige or reset layer; that is out of scope for the demo.

## Win / lose

Win the demo by killing the final level's boss. There is no loss state beyond the round: a lost round still pays for what it broke, and you retry with upgrades.

## Controls

- In a round: W/S or the up/down arrows move the paddle. With the mouse, the paddle chases the cursor's vertical position at paddle speed. A left click or Space launches the ball waiting on the paddle. Esc, or the pause button, pauses.
- Between rounds: the mouse. Click a node to buy its next copy, right click to undo its last, drag to pan the web and scroll to zoom it; the arrows, Enter and Backspace do the same from the keyboard. Esc, or the back button, goes one step back (see `docs/design/overview.md`).

## Onboarding

There is no tutorial. A new player learns from hints: a line of text, or a control that swells, each shown at the moment it is about and gone when the player does the thing it asks. A hint never pauses the round and never needs a click to dismiss, and each shows only a few times in a save's life (the save counts them, so a reset brings them back). It goes in a place that exists: the hint line in the top bar, a line on the Summary, a pulse on a control; no new panels. One shows at a place at a time: if two are due, the later one waits. What each says and when is the table at the top of `src/autoload/hints.gd`; how they are drawn is in `docs/art.md`. The ids below are fixed: a cut one stays retired.

### What the game already says

Always on, in small secondary text:

- **Waiting to launch:** in the top bar's middle, "Click, or press Space, to launch the ball" and how to move the paddle.
- **Play:** no labels. The top bar holds the combo, the keys and the coins; the boss's HP shows only as the hole in it.
- **Summary:** why the round ended (LEVEL CLEARED, LINE CROSSED or BALL LOST) and the boss's HP left on a loss.
- **Upgrade screen:** no text hints. A node's card, while the pointer is on it, says what the upgrade does and costs; a key node is framed, and a locked level shows a padlock in the level dialog.

So the controls are covered. What is missing is the goal, the loop, and a few mechanics that do nothing unless the player knows to act.

### Priority 1: without these a new player is stuck or misreads the game

- **O1. The goal.** Nothing says before the first round what clearing a level takes, and a Breakout player assumes it is breaking every brick. As level 1's first round waits on its launch, the hint line says "Defeat the boss to clear the level", ahead of the launch line.
- **O2. Losing is the plan.** After the first round that doesn't clear: "You keep the coins. Spend them in Upgrades", and make Upgrades the first button rather than Retry while the player can afford a node. A player who retries six times with nothing bought has not found the game.
- **O3. The first purchase.** The first time the upgrade screen can buy the seed node, pulse it. After the first purchase, pulse PLAY until the next purchase or round, since nothing else points back to the level. (The line "Buying a node opens the ones next to it" went with the hub's text hints.)
- **O5. Hints that can be read.** The hint lines are 14 px secondary text under the CRT. For the first three rounds, or until the action has been done once, show the line that matters in primary text.

### Priority 2: once each, at the moment a mechanic first appears

- **O8. The combo.** The first round after Combo is bought: "Keep hitting bricks to hold the combo. It multiplies every point." The counter and the multiplier are on the HUD, but nothing says the window closes.
- **O9. The key.** A first clear pays keys. Its Summary says "Spend keys on a framed node in Upgrades", and the next visit to the upgrade screen that can buy one pulses the key nodes.
- **O10. A lost ball still pays.** The first "BALL LOST" Summary: "Everything you hit still pays". It can share O2's line when both fall on the same round.
- **O16. A ball come back waits.** A ball that comes back to the paddle mid-round (Multiball's respawn, Second Wind) waits for a launch while the other balls play on, and nothing else says so. The first one says "Click to launch the ball" at once; every later one says it once it has waited 5 s unfired. It goes as the ball is fired, and takes the combo's place in the bar while it shows. The one hint that repeats after it has been acted on (see the cut line), at the owner's ask: an unfired ball is lost play.

### Priority 3: quiet, and only on request

- **O13. A controls list.** A static page in Settings and on the pause panel. Nobody sees it who doesn't ask.
- **O14. A nudge when stuck.** Three rounds in a row on one level with nothing bought and a node affordable: repeat O2's line once.
- **O15. How long it is.** On the main menu or the store page: three levels, about 35 minutes.

### The cut line

Below this, a hint costs more attention than it returns. A round moves fast and the field keeps coming; anything that takes reading during one is lost, and anything that stops one breaks the thing the demo is testing.

- **A scripted tutorial level**, or steps that lock input until the player does as told. Level 1 is the tutorial.
- **Pop-ups that pause the round** to explain what just happened.
- **A tour of the HUD.** The top bar holds only the combo, the keys and the coins.
- **An explainer for each special brick** as it first appears. An upgrade's card says what it does at the moment it is bought.
- **The coin and combo arithmetic.** The Summary's rows show what paid; the formula is still an open question.
- **Physics notes**: bounce angles off the paddle, what ends a boost. They are felt in a few rounds.
- **Animated previews** of each upgrade in its card. Good, and a lot of work for 52 upgrades; a later build.
- **A codex or help screen** listing every brick and proc.
- **Tips on the Summary or between rounds**, and any hint that repeats after it has been acted on, but O16's, which costs nothing while the player fires.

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

- Levels 1–3 from `docs/design/levels.md` (Columns, March and Checkerboard), each with its boss.
- Play → Summary, with Retry, Next and Upgrades on the Summary.
- The ball and paddle from `docs/design/physics.md`.
- The upgrade web, with its five categories by what an upgrade grows: Damage, Hits, Procs, Income and Control. The 52 upgrades are in `docs/design/upgrades.md` (all built).
- Brick HP, damage, the procs and their chains from `docs/design/bricks.md`.
- Coins, gold from Vaults, and a key for the first boss kill on each level.
- Art, effects and the CRT filter as described above and in `docs/art.md`. Sound effects and music from `docs/audio.md`.
- Main menu, Settings (CRT, reduce flashing, music and sound volume, mute in background) and one save slot.
- The onboarding hints (see "Onboarding").

Out of the demo: more levels, a prestige layer.

The demo exists to test whether the ball build, its chain reactions and combos are fun and whether the levels hit the difficulty target. It is judged by playing it. Where the docs don't give a number, the implementation makes its best guess and keeps the value easy to tune.

## Open questions

The demo gives the first two a first value, not yet set by a person. Playing the demo is what settles them:

1. **The coin formula.** How the tally turns into coins. The upgrade costs move with it. First value (148): each level brick broken pays its size in squares (at most 4) plus the level, whatever its HP, and each combo's coins are times the multiplier that combo reached; the boss pays no coins (`docs/design/overview.md`, "Coins"). The formula is `Coins.total` in `src/sim/coins.gd`; its number is in `data/balance.tres`.
2. **Combo numbers.** The window, how it shrinks and how the multiplier steps. First values, the `combo_` numbers in `data/balance.tres`: the window is 2.4 s, and each Combo Window copy adds 0.5 s; the multiplier is 1 + ⌊count ÷ 12⌋, counting hits on level bricks (a break is one, and a proc's hit is one), so it steps at 12, 24, 36 and so on; each step cuts the window to 0.7 of what it was, down to 0.1 s. Procs make long combos easy; nothing has measured how long.
3. **A ceiling on arena size.** 64 rows, a hard cap (`Board.MAX_ROWS`, 211; zoom 0.30: a brick 4.2 × 18.4 px, the ball 3.6 px). Very big levels shrink the ball and bricks to a few pixels (see `docs/art.md`, "Arena zoom"). The demo's largest level is 20 rows, and Arena Size's 3 copies of 4 rows take it to 32 (zoom 0.59: a brick 8.3 × 36.8 px, the ball 7.1 px; see `docs/design/levels.md`, "Arena size"). Whether that still reads is unseen.
4. **The balance.** Brick HP, boss HP and the prices were set by arithmetic, then tuned with the bot's paths (143, 145, 164, 165, then 296 for 10 levels; see "Where it stands"); nobody has played them by hand.
5. **Screens with no mockup.** Answered by building them: the Summary, the main menu and Settings are described in `docs/art.md` as built. Nobody has judged their look yet.

## Risks

1. **Difficulty tuning.** Every level needs to be too hard on the first try but doable after upgrades, and its boss has to die in time only once the player has the upgrades for it. This is the biggest risk, and the demo is built to test it.
2. **Paddle feel.** Breakout lives or dies on ball physics and paddle response, so prototype it early. Because losing the last ball ends the round, a bad-feeling paddle makes every lost ball feel unfair.
3. **Effects feel.** Flat rectangles keep the art cheap, so the polish has to come from effects, sound and the CRT filter. Making them punchy without hiding the ball, while a chain clears the screen, is the part most likely to fall flat.
