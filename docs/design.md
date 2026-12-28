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
- **The boss:** a big brick at the field's far end; killing it wins the round; its first kill pays the level's key, and no coins ([levels.md](design/levels.md#the-boss)).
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
  1. **The bricks are too tough.** From the level's first round. Rounds end early, because the bricks are scaled to be hard to break: they reach the line and shrink the paddle to nothing ([overview.md](design/overview.md#level-phases)). Each round gets further because of the upgrades bought between. On level 1 the first round, with nothing owned, clears about one or two walls (a wall of Columns is 2 columns wide): a check of the starting state, not a strict number. The field's starting distance and level 1's front HP are tuned to it.
  2. **The boss is reached.** From the first round that takes at least 25% of the boss's HP, to the first kill. The player keeps buying until a round does enough to it: late in level 1's, the boss's own upgrades ([upgrades.md](design/upgrades.md#mechanics-by-level)). It lasts about half as many rounds as phase 1. A level with open lanes (a ball down an empty row of March) may start it early; that is accepted, and the bot's report shows the distance reached beside it.
  3. **The boss is beaten and farmed.** From the first kill to the round on which one round of level N+1 pays more than one clear of level N. Until then a player for whom level N+1's phase 1 is too hard comes back to clear level N for coins, so it overlaps level N+1's phase 1 moderately: level N+1 overtakes N about halfway through its phase 1.
- **The pace.** Phase 1 of level 1 lasts 10 to 20 rounds; the rounds a phase shrink by about the same factor each level (×0.77) to 1 or 2 at level 10, and level out from there. Guidance, not a hard requirement: levels 4 to 10 are level 1's pattern for now (295; [levels.md](design/levels.md#the-boss)).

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
- **How it is measured** *(the player, the round sampler and the paths built, 136 and 137; the report planned, 138)*: the balance bot, one player that plays well (today's good skill) but moves the paddle at 80% of its upgraded speed, so it drops balls when the paddle has shrunk, the ball is fast or several are in play. A round sampler plays one level with one set of upgrades over many seeds, in many processes at once, and tallies what each round paid, how far it got, how much of the boss's HP it took and whether it killed it, and the damage by source. Paths chain it from a fresh save: sample, take the median pay, spend it by a strategy, repeat, on whichever unlocked level pays more a round. The strategies: cheapest first, best value (power per coin), save up for the next unlock, one category first, and each order of key choices. The report is an HTML page in the ball build gallery: per strategy over rounds, the coins and gold a round, the distance reached, the damage by source, the rounds between purchases and the phase boundaries; the upgrade web at each phase change, with what is owned, on offer and affordable; and flags where a phase is too long or short for its band, more than 2 rounds in a row buy nothing, a level is overtaken too early or too late, or a stat hits its ceiling early. The bot is a stand-in; playing the game by hand settles it.
- **Where it stands** *(165, measured by `bot paths` on all 30 strategies, 11 seeds a step; the [report](../plan/mockups-ball/r/165-1-bot-report.html) is in the ball build gallery)*: since 148 a brick pays its size plus the level, so a round pays by the bricks it breaks, and the HP sets only how many hits each takes. Bricks 2 to 25, 25 to 50 and 50 to 150 HP; bosses 1,400, 9,000 and 100,000 HP; the levels' shapes and advance are 145's (a column a second; the boss at the line at about 93, 95 and 101 s). Multiball's first copy costs 350 and the rest of the prices are 164's ([upgrades.md](design/upgrades.md#mechanics-by-level)). On the best-value path (48 rounds): round 1 breaks 17 bricks and pays 62; level 1's phases last 15, 3 and 3 rounds, its rounds paying 60 to about 460 until Multiball's first copy (round 15) reaches the boss and Combo (round 17) lifts them to about 2,000, and at its first clear the ball deals about 16; level 2's last 8, 8 and 4, its rounds paying 2,200 to 12,000, Multiball's second copy reaching its boss (round 25), Damage % in its phase 2 and Ball Speed in its phase 3; level 3's phase 1 lasts 7 rounds and phase 2 4, its rounds paying 14,000 to 29,000. Every round buys something. The cheapest paths run 16, 11 and 1 to 6 on level 1, 3 to 10, 7 to 9 and 3 to 8 on level 2 and 4 to 17 and 5 to 9 on level 3, by the order of their keys. Flags fell from 255 to 143. Still off: level 1's phases 2 and 3 run short on best value (it buys Combo at once) and phase 2 a round long on the cheapest paths (they buy Combo late), so level 2 overtakes level 1 soon after its first clear; the one-sided paths (save up, each category first) run long phases, and damage first never reaches level 1's boss in 150 rounds, as it buys only Damage and the player's slow paddle loses the ball; a round's median pay grows about ×12 and ×5 a level. Brick Density (178, measured on best value alone) came after: its first copy (3,000) is bought on level 2's first phase 3 round, as soon as Arena Size opens it, and its second (9,000) in level 3's phase 2; a phase 3 round pays about ×1.5 with the first on levels 2 and 3 and ×1.5 again with the second on level 3, so the path ran 45 rounds, level 2's phase 3 lasting 3 and level 3's phases 5 and 3. 185 then doubled the first prices of Execute, Opener, Deep Strike, Crit Damage and the Booster's first three, and tripled Boss Rush's (to 12,000), so they come in on level 3 rather than level 2: the path runs 46 rounds, level 1's phases 15, 3 and 3, level 2's 8, 8 and 4, level 3's 6 and 3, with Brick Density's second copy in level 3's phase 1. 196 then evened out the procs ([bricks.md](design/bricks.md#procs)): explosive bricks 10% and blasts 150% of the hit to start, Explosion Size and Cluster cheaper and Explosion Damage dearer, Lightning Damage +50% a copy at ×1.6; the path runs 46 rounds, level 1's phases 15, 3 and 3, level 2's 6, 9 and 4, level 3's 5 and 5. 198 then loosened the bot's other strategies: each spends a key through the gates on the way to its next key node, and save up and the "first" ones buy their kind unless a copy of another costs under a fifth as much, within 3 rounds of their best pay; every strategy now clears level 3 in every key order (save up at 41 rounds, income first 42, hits first 57, control first 85, damage and procs first 91 in today's order; the proc four 54 to 61), and best value and cheapest barely move (47 and 53). 200 then let the boss ground Chain Lightning (an arc in its reach ends on it for every jump left; [bricks.md](design/bricks.md#procs)): lightning goes from 6 to 9% of the boss's damage to 28 to 29% on chain lightning first, whose last clear comes at 52 (was 60), burn first's at 48 (54); the proc four run 48 to 61. The owner rebalances after playing.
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
- **Tips on the Summary or between rounds**, and any hint that repeats after it has been acted on.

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
4. **The balance.** Brick HP, boss HP and the prices were set by arithmetic, then tuned with the bot's paths (143, 145, 164, 165; see "Where it stands"); nobody has played them by hand.
5. **Screens with no mockup.** Answered by building them: the Summary, the main menu and Settings are described in `docs/art.md` as built. Nobody has judged their look yet.

## Risks

1. **Difficulty tuning.** Every level needs to be too hard on the first try but doable after upgrades, and its boss has to die in time only once the player has the upgrades for it. This is the biggest risk, and the demo is built to test it.
2. **Paddle feel.** Breakout lives or dies on ball physics and paddle response, so prototype it early. Because losing the last ball ends the round, a bad-feeling paddle makes every lost ball feel unfair.
3. **Effects feel.** Flat rectangles keep the art cheap, so the polish has to come from effects, sound and the CRT filter. Making them punchy without hiding the ball, while a chain clears the screen, is the part most likely to fall flat.
