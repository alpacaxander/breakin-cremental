# Upgrades

Upgrades build the ball (its damage, its speed and the procs its hits set off) and what keeps it in play.

See also: [bricks.md](bricks.md), [physics.md](physics.md), [overview.md](overview.md).

*The incremental pacing design (133), written ahead of the code (134) and built by 142 to 141's layout. The ball build's list is `git show c3e443b:docs/design/upgrades.md`.*

## Terms

From the broadest to the narrowest:

- **Category**: what kind of thing an upgrade is: Damage, Speed, Procs, Survival or Gold (see [Categories](#categories)). It sets the node's colour, and Gold's are priced in gold.
- **Mechanic**: one thing in play that upgrades bring in or change: Crit, Explosion, the Shield, the paddle. Every upgrade belongs to exactly one, and **its icon's primary glyph names it** (`UpgradeIcon.ICON`): Explosion, Explosion Size, Cluster and Payload all draw the explosion glyph, and the badge says what each does to it. A new mechanic gets a new glyph; an upgrade that changes an existing mechanic reuses that mechanic's glyph. A mechanic's upgrades share one category, but for its gold upgrade, which is Gold.
  - **Base mechanic**: one in play from the first round with nothing owned: the paddle, the ball (its damage and speed) and the level's bricks. Its upgrades all extend it.
  - **Unlock**: the upgrade that brings a mechanic into play, such as Combo, Explosion or the Shield. A mechanic is **introduced** by its unlock's first copy.
  - **Extension**: every other purchase in a mechanic: the unlock's later copies (a second Booster) and the upgrades that change it (Explosion Size).
- **Upgrade**: one resource file in `data/upgrades/`, with its name, effect and price ladder, such as Paddle Size.
- **Copy**: one purchase of an upgrade. Paddle Size has ten. The code calls the copies owned a **rank** (`Progress.ranks`, `max_rank`).
- **Node**: a place in the web. Each holds one upgrade and all its copies.
- **Price band**: the prices that one level's rounds pay for (see "Mechanics by level").
- **Gate**: the coin-priced node a key node hangs off. Its price sets when the key node comes on offer.

## Rules

- Upgrades form a **web** that grows out from one seed node, **Damage** (149), with Paddle Speed off it. A node unlocks once a connected node owns a copy. Until then the upgrade screen shows it at most as a dimmed preview, and until the first key is paid the key nodes are hidden, with what lies behind them ([art.md](../art.md#upgrade-screen), "What shows").
- **One node per upgrade.** A node holds every copy of its upgrade; a click buys the next one, at the next price on its ladder. It opens its neighbours at its first copy.
- **One resource per upgrade** (a hard rule). Every copy of an upgrade is priced in the same one of coins, gold or keys, never a mix.
- **Keys.** Each level's first boss kill pays 1 key. Keys bring in new procs, the player's choice: four **key nodes**, Chain Lightning, Splitter, Explosion and Frag, each one copy for 1 key, so the demo's three keys buy three of the four.
  - **No hard lockouts.** No level locks a key node: it hangs off a gate priced for its phase, so a player usually meets it there: Chain Lightning and Splitter behind gates of level 2's band, where level 1's key is spent; Explosion and Frag behind gates priced for early phase 3 of level 3 (about 30,000 to 50,000 coins). Which nodes are the gates is the web's layout (see "The web's layout" below).
  - Each key node's coin extensions hang off it: Static, Capacitor and Lightning Damage off Chain Lightning; Splitter Health off Splitter; Explosion Size, Explosion Damage and Cluster off Explosion; Magazine and Frag Damage off Frag. Its gold upgrade hangs off it or its extensions (see "Gold").
  - No proc is meant to be worth more than another, so the pick is the player's; since procs set each other off, each new one multiplies the others.
  - Every level can be won without a key node. A key node makes it faster to win, not possible.
  - Undo gives keys back.
- **Gold.** A Vault's core pays 1 gold ([bricks.md](bricks.md#vaults)). The Vault comes in phase 2 of level 2, so gold helps beat level 2's boss. Gold buys the Gold category: for each key node, its single most multiplicative upgrade: Arcs (Chain Lightning), Splitter Split (Splitter), Payload (Explosion) and Shards (Frag). Every other upgrade, the Vault's own and Arena Size included, is priced in coins. A save that can't cover the next copy's gold can't buy it, and undo gives the gold back. The upgrade screen's top bar counts the gold left of the keys with the Stack once the Vault is owned or there is gold ([art.md](../art.md#upgrade-screen)).
- **Undo** takes back a node's last copy: it gives back the last price paid (or the key) and leaves the node one copy lower. A node's last copy can be undone only while every other owned node still reaches the seed through owned nodes without it, so the web never has a bought node cut off; the seed only once it is the only node owned.
- **The web's layout** is the pacing's: each upgrade sits where its level's price band reaches, key nodes behind their gates, an extension off its unlock (Burn off Combo; Kindling and Burn Damage off Burn; Crit Damage off Crit; Combo Window and Combo Damage off Combo; Booster Speed and Booster Charges off Booster, One-Way off Booster Charges; Payload off Cluster; the key nodes' as above). It is a tree, with no loops. Its layout is 141's C, picked by the owner: each node one column past the one it hangs off, the arms packed tight round the seed, siblings dearest first (`plan/mockups-ball/r/141-1-pacing-web.html`). Combo and the Return Lane hang off Boss Damage, so level 2's cheap mechanics wait behind a late level 1 node; Multiball hangs off the Guide (152), so the aim comes before the second ball, and the Guide off Paddle Size (149), so neither waits on Ball Speed; the gates are Combo Window (Chain Lightning), Multiball (Splitter), Crit Damage (Explosion; 154, once Fault Lines) and Combo Damage (Frag). Bounty took Fracture's node (154), so Arena Size and the Vault still hang off it. `src/hub/web.tscn` is the source, and `tests/cases/contracts.gd` lists the pairs, which undo keeps, because what hangs off a node has to be undone first.
- **Editable in Godot:** the web is laid out in its own scene, which sets where each node sits and which nodes it connects to. Each upgrade is its own resource file (see [architecture.md](../architecture.md#stats)), which sets:
  - its category, cost and growth (or its keys, on a key node)
  - its maximum rank, how many copies its node holds
  - its effect: the stat it changes and how much each copy adds
- **Removed upgrades are refunded** ([overview.md](overview.md#save-data), "Saves across tweaks").

## Categories

| Category | What it does | Upgrades |
|---|---|---|
| **Damage** | What a hit does, and what there is to hit | Damage (the seed), Damage %, Boss Damage, Crit, Crit Damage, Execute, Opener, Deep Strike, Combo, Combo Window, Combo Damage, Bounty, Vault, Arena Size |
| **Speed** | How often it hits | Ball Speed, the Guide, Guide Bounces, Multiball, Splitter, Splitter Health, Return Lane, Boss Rush, Booster, Booster Speed, Booster Charges, One-Way |
| **Procs** | What sets off more damage | Explosion, Explosion Size, Explosion Damage, Cluster, Chain Lightning, Static, Capacitor, Lightning Damage, Frag, Magazine, Frag Damage, Burn, Kindling, Burn Damage |
| **Survival** | Holding the field | Paddle Speed, Paddle Size, Regen, Recovery, Boss Slow, Shield, Shove |
| **Gold** | Priced in gold: each key node's most multiplicative upgrade | Arcs, Splitter Split, Payload, Shards |

Procs nodes are blue, as their effects are on the field. Speed is lemon, Survival green, Damage coral and Gold gold ([palette.md](../palette.md#meanings)).

## Speed

The ball and the paddle both start slow, and upgrades speed them up. Ball Speed sets every ball's speed for the round; on top of it two flat boosts, with no cap, add a fixed amount to one ball's speed for the rest of the round: Boss Rush for each of its hits on the boss, and a booster brick for each pass through it. The Return Lane still caps a ball on its way in (see [physics.md](physics.md#ball)). The advance has its own speed per level; Shove pushes it back and Boss Slow holds it ([levels.md](levels.md#the-advance)).

## Mechanics by level

**The goal.** Each level brings in its own kind of power, and only prices put a mechanic on a level:

- **Level 1: basic stats.** The paddle and the ball's damage, so the player feels stronger round by round: most basic stats have an upgrade here. Its damage target is in [design.md](../design.md#progression). Late in phase 2, Boss Damage and Boss Slow are the expensive buys that let a round do enough to the boss to kill it, and the Guide and then Multiball's first ball come at its end (161).
- **Level 2: fun mechanics and the first choice.** Combo, Guide Bounces, Bounty (+1 coin a brick), Damage % (phase 2), Ball Speed (phase 3), Arena Size, the Return Lane and Shove. Level 1's key picks Chain Lightning or Splitter, each with its own coin extensions behind it. The Vault comes in phase 2, and its gold buys Arcs or Splitter Split. Level 1's basic stats are still on sale, at prices that need a decent level 2 round.
- **Level 3: exponential growth.** Conditional damage (Crit and Crit Damage, Execute, Opener, Deep Strike), conditional speed (Boss Rush, the booster brick), the Shield, Burn off Combo, and late Combo Damage. Explosion and Frag are its key nodes, behind gates priced for early phase 3; gold buys their Payload and Shards.

A mechanic belongs to the level whose band its unlock's first price falls in, or for a key node, its gate's. A player who farms an earlier level can buy ahead.

**The bands** were best guesses and the prices were set from them: level 1's rounds pay up to about 600 coins, level 2's up to about 8,000 and level 3's up to about 100,000; the demo's three keys; gold from phase 2 of level 2, about one a round. Measured by 145 ([design.md](../design.md#progression), "Where it stands"): level 1's rounds pay up to about 1,100 and its clear about 5,600; level 2's pay about 5,000 to 9,000 until Combo, then 40,000 to 175,000; level 3's 300,000 to 3,700,000. So 145 raised the first prices of level 2's mechanics ×2.5 and level 3's ×4 from the bands' (the keyed mechanics' extensions with them); on the best-value path level 3's mechanics still come in during level 2's phase 3, the farming before level 3 overtakes it.

| Level | Mechanic | Category | Upgrades (first price) |
|---|---|---|---|
| 1 | *Paddle* | Survival | Paddle Speed (5), Paddle Size (30), Regen (60), Recovery (100) |
| 1 | *Damage* | Damage | Damage (the seed, 8); Execute (32,000), Opener (24,000) and Deep Strike (47,000) on level 3 |
| 2, phase 3 | *Ball speed* | Speed | Ball Speed (4,000) |
| 1, late | Guide | Speed | Guide (400), Guide Bounces (1,500) on level 2 |
| 1, late phase 2 | Boss Damage | Damage | Boss Damage (250) |
| 1, late phase 2 | Boss Slow | Survival | Boss Slow (400) |
| 1, late phase 2 | Multiball | Speed | Multiball (1,000), off the Guide |
| 2 | Combo | Damage | Combo (7,500), Combo Window (2,000); Combo Damage (200,000) late on level 3 |
| 2 | Return Lane | Speed | Return Lane (1,500) |
| 2 | Bounty | Damage | Bounty (3,800) |
| 2 | Shove | Survival | Shove (3,800) |
| 2 | Arena Size | Damage | Arena Size (7,500) |
| 2, key | Chain Lightning | Procs | Chain Lightning (1 key), Lightning Damage (3,800), Static (5,000), Capacitor (7,500); Arcs (3 gold) |
| 2, key | Splitter | Speed | Splitter (1 key), Splitter Health (5,000); Splitter Split (5 gold) |
| 2, phase 2 | Vault | Damage | Vault (7,500) |
| 2, phase 2 | Damage % | Damage | Damage % (1,200) |
| 3 | Crit | Damage | Crit (20,000), Crit Damage (32,000) |
| 3 | Shield | Survival | Shield (20,000) |
| 3 | Boss Rush | Speed | Boss Rush (32,000) |
| 3 | Booster | Speed | Booster (40,000), Booster Charges (50,000), Booster Speed (60,000), One-Way (80,000) |
| 3 | Burn | Procs | Burn (80,000), Kindling (100,000), Burn Damage (100,000) |
| 3, key | Explosion | Procs | Explosion (1 key), Explosion Damage (120,000), Explosion Size (160,000), Cluster (200,000); Payload (12 gold) |
| 3, key | Frag | Procs | Frag (1 key), Magazine (240,000), Frag Damage (240,000); Shards (6 gold) |

*Italic* marks a base mechanic, in play from the first round.

**Phases.** Each level has three phases, as [design.md](../design.md#progression) gives them. `src/debug/phases.gd` (`Phases`) lists what is owned as each starts, for the Admin panel's presets. It is cut from the path of the bot's default strategy, best value ([design.md](../design.md#progression), "How it is measured"), at its phase changes in 145's final run, with level 1's Ball Speed and Damage % taken out by hand when 149 priced them for level 2 and the Guide and Multiball's first copy moved by hand to the end of level 1's phase 2 by 161 (to be cut again after the next balance pass).

## The list

A price is the first price times the growth for every copy owned, rounded to a whole coin (or gold). A key node is one copy for 1 key. The copies and prices are first values, set by the bands above and moved by 145's measurements; the owner rebalances after playing.

- **Typical upgrades** grow ×1.35 to ×1.45 a copy and hold 30 to 50 copies: the damage stats and the procs' damage shares, which have no natural top.
- **Upgrades with a natural ceiling** grow ×5 to ×10 a copy and hold few: ball speed (at most ×3 its base), the chances (crit at most 50%, the brick kinds at most 40% together), the combo window, the Return Lane, the Shield and the like. They improve slowly, over the 10 to 20 levels the game is planned to have, so the demo may hold one or two copies of the later ones.

| Upgrade | Category | Each copy | Copies | Growth | Prices |
|---|---|---|---|---|---|
| Damage | Damage | +0.5 damage a hit | 50 | ×1.3 | 8, 10, 14, 18 … 3,064,180 |
| Damage % | Damage | +25% damage | 50 | ×1.35 | 1,200, 1,620, 2,187, 2,952 … 2,921,029,226 |
| Boss Damage | Damage | +25% damage to the boss | 40 | ×1.4 | 250, 350, 490, 686 … 125,006,732 |
| Crit | Damage | +5% chance a ball's hit crits, for double damage (50% with all ten) | 10 | ×8 | 20,000, 160,000, 1,280,000 … 2,684,354,560,000 |
| Crit Damage | Damage | A crit does +25% damage more | 40 | ×1.4 | 32,000, 44,800, 62,720 … 16,000,861,636 |
| Execute | Damage | +20% damage to a brick below half its HP | 40 | ×1.4 | 32,000, 44,800, 62,720 … 16,000,861,636 |
| Opener | Damage | +25% damage on the first hit on an undamaged brick | 40 | ×1.4 | 24,000, 33,600, 47,040 … 12,000,646,227 |
| Deep Strike | Damage | +1% damage for each column a brick stands from the pattern's front | 40 | ×1.4 | 47,000, 65,800, 92,120 … 23,501,265,528 |
| Combo | Damage | Turns combos on | 1 |  | 7,500 |
| Combo Window | Damage | The combo's window is 0.5 s longer | 6 | ×8 | 2,000, 16,000, 128,000 … 65,536,000 |
| Combo Damage | Damage | Damage grows by 10% of the combo's multiplier above ×1 | 30 | ×1.45 | 200,000, 290,000, 420,500 … 9,565,376,316 |
| Bounty | Damage | +1 coin a brick broken | 5 | ×8 | 3,800, 30,400, 243,200 … 15,564,800 |
| Vault | Damage | Now and then a ring of bricks round a core that pays gold | 1 |  | 7,500 |
| Arena Size | Damage | +4 rows of arena: every column holds more bricks | 3 | ×8 | 7,500, 60,000, 480,000 |
| Ball Speed | Speed | +10% ball speed | 20 | ×6 | 4,000, 24,000, 144,000, 864,000 … 2,437,438,960,041,984,000 |
| Guide | Speed | +250 guide length. A line shows the launch, and the aim sways steeper | 4 | ×3 | 400, 1,200, 3,600, 10,800 |
| Guide Bounces | Speed | The guide line bounces off walls and bricks | 1 |  | 1,500 |
| Multiball | Speed | One more ball in the opening volley, and a lost one comes back | 6 | ×8 | 1,000, 8,000, 64,000 … 32,768,000 |
| Splitter | Speed | 4% chance a brick is a splitter: a ball that hits it splits in two (8 balls at most) | 1 |  | 1 key |
| Splitter Health | Speed | A splitter takes 1 more hit to break | 4 | ×8 | 5,000, 40,000, 320,000, 2,560,000 |
| Return Lane | Speed | A ball coming back by the paddle slows to ×1, ×0.75 or ×0.5 of base speed | 3 | ×10 | 1,500, 15,000, 150,000 |
| Boss Rush | Speed | Each of a ball's hits on the boss adds 10 units a second to its speed, for the round | 5 | ×8 | 32,000, 256,000, 2,048,000 … 131,072,000 |
| Booster | Speed | +1% chance a brick is a booster: a ball passes through it and speeds up | 5 | ×8 | 40,000, 320,000, 2,560,000 … 163,840,000 |
| Booster Speed | Speed | A pass through a booster adds 25 units a second more | 5 | ×8 | 60,000, 480,000, 3,840,000 … 245,760,000 |
| Booster Charges | Speed | A booster takes 1 more pass to break | 3 | ×8 | 50,000, 400,000, 3,200,000 |
| One-Way | Speed | Boosters are one-way: a ball coming back bounces off, then the booster opens both ways for a while (0.5 s less a rank after the first) | 3 | ×8 | 80,000, 640,000, 5,120,000 |
| Explosion | Procs | 2.25% chance a brick is explosive: it blasts the bricks around it when it breaks | 1 |  | 1 key |
| Explosion Size | Procs | Blasts reach 2 grid squares further | 2 | ×8 | 160,000, 1,280,000 |
| Explosion Damage | Procs | Blasts do +25% of the hit's damage | 30 | ×1.4 | 120,000, 168,000, 235,200 … 2,074,408,488 |
| Cluster | Procs | Explosive bricks are 2 × 2, blast wider and throw 1 × 1 explosives | 1 |  | 200,000 |
| Chain Lightning | Procs | 6% chance a ball's hit arcs to 3 more bricks; away from the paddle, its static charge raises the chance | 1 |  | 1 key |
| Static | Procs | Static charge grows 2% a second faster | 5 | ×8 | 5,000, 40,000, 320,000 … 20,480,000 |
| Capacitor | Procs | Static charge holds 10% more | 4 | ×8 | 7,500, 60,000, 480,000, 3,840,000 |
| Lightning Damage | Procs | Lightning does +25% of the hit's damage | 30 | ×1.4 | 3,800, 5,320, 7,448 … 65,689,602 |
| Frag | Procs | The paddle loads the ball with a charge: its next brick hit throws 3 shards | 1 |  | 1 key |
| Magazine | Procs | The paddle loads one charge more | 4 | ×8 | 240,000, 1,920,000, 15,360,000, 122,880,000 |
| Frag Damage | Procs | Shards do +25% of the hit's damage | 30 | ×1.4 | 240,000, 336,000, 470,400 … 4,148,816,975 |
| Burn | Procs | While the combo runs high, a ball's hit sets the brick burning; a burning brick that breaks spreads it | 1 |  | 80,000 |
| Kindling | Procs | Burn starts 1 combo step sooner | 5 | ×8 | 100,000, 800,000, 6,400,000 … 409,600,000 |
| Burn Damage | Procs | Burns do +25% of the hit's damage | 30 | ×1.4 | 100,000, 140,000, 196,000 … 1,728,673,740 |
| Arcs | Gold | Lightning jumps 2 bricks further | 4 | ×1.5 | 3, 5, 7, 10 gold |
| Splitter Split | Gold | A broken splitter leaves 2 small ones in its place | 1 |  | 5 gold |
| Payload | Gold | Explosive bricks are 4 × 4, blast wider still and throw 2 × 2 explosives | 1 |  | 12 gold |
| Shards | Gold | A frag throws 2 shards more | 3 | ×1.5 | 6, 9, 14 gold |
| Paddle Speed | Survival | +50% paddle speed | 10 | ×6 | 5, 30, 180, 1,080 … 50,388,480 |
| Paddle Size | Survival | +20% paddle length | 10 | ×6 | 30, 180, 1,080, 6,480 … 302,330,880 |
| Regen | Survival | A shrunk paddle grows back 2% of its length a second faster | 10 | ×5 | 60, 300, 1,500, 7,500 … 117,187,500 |
| Recovery | Survival | A shrunk paddle starts growing back 0.5 s sooner | 5 | ×6 | 100, 600, 3,600, 21,600, 129,600 |
| Boss Slow | Survival | A ball's hit on the boss holds the field's cycle 0.1 s longer, once a cycle | 5 | ×8 | 400, 3,200, 25,600 … 1,638,400 |
| Shield | Survival | One more layer behind the paddle that sends back a ball it missed, then grows back | 3 | ×8 | 20,000, 160,000, 1,280,000 |
| Shove | Survival | +2% chance a brick is a shove brick: it pushes the field back a column when it breaks | 4 | ×8 | 3,800, 30,400, 243,200, 1,945,600 |

- That is 51 upgrades on 51 nodes, 617 copies, 71 gold and 4 keys in all; about 150 coin copies cost 100,000 or less, and about 30 cost 600 or less, level 1's. What each does in play is in [bricks.md](bricks.md) (damage, the conditional damages, procs, splitters, Shove, boosters, Vaults, and the pay Bounty adds to), [levels.md](levels.md#arena-size) (Arena Size, Boss Slow) and [physics.md](physics.md) (Ball Speed, the Return Lane, the boosts, the Guide, Multiball and its lost balls coming back, the Shield, the paddle and its HP, which Regen and Recovery grow back faster).
- **The brick kinds' chances** add up to 19.25% with everything owned: Explosion 2.25%, Splitter 4%, Shove 8%, Booster 5%.
- **The base values** are in `data/balance.tres`: the paddle moves 600 units a second and is 96 long, and a shrunk one grows back 2% of its full length a second from 3 s after its last crossing, the ball moves 500 units a second and deals 1 damage. A unit is a screen pixel on a 16-row level at zoom 1.
- **The text on the card** is the upgrade's `text`: what one copy does. It names no number that tuning may change beyond the copy's own amount. The card is in [art.md](../art.md#upgrade-screen).

## Open questions

The balance, the coin formula and the combo numbers are in [design.md](../design.md#open-questions).

- **Undo is one copy at a time.** Taking back an early choice costs a walk back, node by node. Nobody has tried whether players want more than that; with many more copies a node, it is a longer walk.
- **The bands past level 3** are a guess: prices that grow ×8 a copy assume each level pays about ten times the last.
