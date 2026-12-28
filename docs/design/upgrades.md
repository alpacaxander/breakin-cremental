# Upgrades

Upgrades build the ball (its damage, its speed and the procs its hits set off) and what keeps it in play.

See also: [bricks.md](bricks.md), [physics.md](physics.md), [overview.md](overview.md).

*The incremental pacing design (133), written ahead of the code (134) and built by 142 to 141's layout. The ball build's list is `git show c3e443b:docs/design/upgrades.md`.*

## Terms

From the broadest to the narrowest:

- **Category**: what an upgrade grows: Damage, Hits, Procs, Income or Control (see [Categories](#categories)). It sets the node's colour: **the glyph names the mechanic, the colour names the effect**. Which resource it costs is apart from it (`Upgrade.in_gold`).
- **Mechanic**: one thing in play that upgrades bring in or change: Crit, Explosion, the Shield, the paddle. Every upgrade belongs to exactly one, and **its icon's primary glyph names it** (`UpgradeIcon.ICON`): Explosion, Explosion Size, Cluster and Payload all draw the explosion glyph, and the badge says what each does to it. A new mechanic gets a new glyph; an upgrade that changes an existing mechanic reuses that mechanic's glyph. A mechanic's upgrades usually share one category, but not always: Combo and Combo Window are Income, Combo Damage is Damage.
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
- **Keys.** Each level's first boss kill pays 1 key. Keys unlock the scaling upgrades (292, 230's node plan): nine **key nodes**, one for each key levels 1 to 9 pay, meant to be spent in this order, at phase 3 of the level that paid it: Chain Lightning, Arena Size, Splitter, Damage II, Explosion, Damage III, Shove, Brick Density and Paddle Size II. A key node's first copy costs 1 key and no coins, and its later copies coins (each purchase one resource): its price ladder starts at its second copy. Level 10's key comes after the last boss and buys nothing. Until 294 lays out the 10-level web, Damage II, Damage III and Paddle Size II have no node, and the demo's three keys buy three of the six on today's web.
  - **No hard lockouts.** No level locks a key node: it hangs off a gate priced for its phase, so a player usually meets it there: Chain Lightning and Splitter behind gates of level 2's band, where level 1's key is spent; Explosion behind a gate of level 3's band, meant for early phase 3 of level 3: Crit Damage (8,000; its way from Boss Damage about 14,000 coins). A key node may hang off another key node (Brick Density off Arena Size), whose later copies are coins. Which nodes are the gates is the web's layout (see "The web's layout" below).
  - Each key node's coin extensions hang off it: Static, Capacitor and Lightning Damage off Chain Lightning; Splitter Health off Splitter; Explosion Size, Explosion Damage and Cluster off Explosion. Frag (292) is a coin node, as Burn is, with Magazine and Frag Damage off it. Its gold upgrade hangs off it or its extensions (see "Gold").
  - No proc is meant to be worth more than another, so the pick is the player's; since procs set each other off, each new one multiplies the others.
  - Every level can be won without a key node. A key node makes it faster to win, not possible.
  - Undo gives keys back.
- **Gold.** A Vault's core pays 1 gold, more with Vault Core, and Gilded Bricks a broken brick now and then ([bricks.md](bricks.md#vaults)). The Vault comes in phase 2 of level 2, so gold helps beat level 2's boss. Gold buys, for each of the first four procs, its single most multiplicative upgrade: Arcs (Chain Lightning), Splitter Split (Splitter), Payload (Explosion) and Shards (Frag), and since 293 the gold sinks Overkill, Midas, Gilded Bricks and Second Wind (230's node plan), each in its mechanic's category, with the Stack on its node ([art.md](../art.md#upgrade-screen)). Every other upgrade, the Vault's own and Arena Size included, is priced in coins. A save that can't cover the next copy's gold can't buy it, and undo gives the gold back. The upgrade screen's top bar counts the gold left of the keys with the Stack once the Vault is owned or there is gold ([art.md](../art.md#upgrade-screen)).
- **Undo** takes back a node's last copy: it gives back the last price paid (or the key) and leaves the node one copy lower. A node's last copy can be undone only while every other owned node still reaches the seed through owned nodes without it, so the web never has a bought node cut off; the seed only once it is the only node owned.
- **The web's layout** is the pacing's: each upgrade sits where its level's price band reaches, key nodes behind their gates, an extension off its unlock (Burn off Combo; Kindling and Burn Damage off Burn; Crit Damage off Crit; Combo Window and Combo Damage off Combo; Booster Speed and Booster Charges off Booster, One-Way off Booster Charges; Payload off Cluster; Shards off Magazine; the key nodes' as above). It is a tree, with no loops. Its layout is 141's C, picked by the owner: each node one column past the one it hangs off, the arms packed tight round the seed, siblings dearest first (`plan/mockups-ball/r/141-1-pacing-web.html`). Combo and the Return Lane hang off Boss Damage, so level 2's cheap mechanics wait behind a late level 1 node; Multiball hangs off the Guide (152), so the aim comes before the second ball, and the Guide off Paddle Size (149), so neither waits on Ball Speed; the gates are Combo Window (Chain Lightning), Multiball (Splitter), Crit Damage (Explosion; 154, once Fault Lines) and Booster Speed (Frag's from 201 until 292 made Frag a coin node; once Combo Damage: chasing that gate bought Combo Damage, a strong damage multiplier, ahead of Frag); since 292 Bounty gates Arena Size, Arena Size Brick Density and Boss Slow Shove. Frag and its extensions sit above Bounty, between the Booster and the Vault. Bounty took Fracture's node (154), so Arena Size and the Vault still hang off it. Brick Density (177) hangs off Arena Size. `src/hub/web.tscn` is the source, and `tests/cases/contracts.gd` lists the pairs, which undo keeps, because what hangs off a node has to be undone first.
- **Editable in Godot:** the web is laid out in its own scene, which sets where each node sits and which nodes it connects to. Each upgrade is its own resource file (see [architecture.md](../architecture.md#stats)), which sets:
  - its category, cost and growth, and whether it is priced in gold (or its keys, on a key node)
  - its maximum rank, how many copies its node holds
  - its effect: the stat it changes and how much each copy adds
- **Removed upgrades are refunded** ([overview.md](overview.md#save-data), "Saves across tweaks").

## Categories

| Category | What it grows | Upgrades |
|---|---|---|
| **Damage** | What one hit does | Damage (the seed), Damage %, Boss Damage, Crit, Crit Damage, Execute, Opener, Deep Strike, Combo Damage, Overkill |
| **Hits** | How many hits land: ball speed and ball count | Ball Speed, Boss Rush, Booster, Booster Speed, Booster Charges, One-Way, Multiball, Splitter, Splitter Health, Splitter Split |
| **Procs** | Damage set off by hits | Explosion, Explosion Size, Explosion Damage, Cluster, Payload, Chain Lightning, Static, Capacitor, Lightning Damage, Arcs, Frag, Magazine, Frag Damage, Shards, Burn, Kindling, Burn Damage, Black Hole, Hair Trigger, Mass, Accretion, Rebirth, Cannon, Pierce, Cannon Frag |
| **Income** | Coins and gold a round | Combo, Combo Window, Bounty, Vault, Vault Rate, Vault Size, Vault Core, Gilded Bricks, Midas, Arena Size, Long Field, Brick Density |
| **Control** | The paddle and the field | Paddle Speed, Paddle Size, Regen, Recovery, Guide, Guide Bounces, Return Lane, Boss Slow, Shield, Shield Recharge, Second Wind, Shove, Shove Force |

A stat tier (Damage II and the rest, "The list") takes its base's category and icon. The glyph names the mechanic, the colour names the effect. Damage is coral, Hits lemon, Procs blue (as their effects are on the field), Income gold (the Vaults') and Control green ([palette.md](../palette.md#meanings)). The gold upgrades sit in their mechanic's category (192: Gold was a category until then); the Stack on the node, not its colour, says it costs gold.

## Speed

The ball and the paddle both start slow, and upgrades speed them up. Ball Speed sets every ball's speed for the round; on top of it two flat boosts, with no cap, add a fixed amount to one ball's speed for the rest of the round: Boss Rush for each of its hits on the boss, and a booster brick for each pass through it. The Return Lane still caps a ball on its way in (see [physics.md](physics.md#ball)). The advance has its own speed per level; Shove pushes it back and Boss Slow holds it ([levels.md](levels.md#the-advance)).

## Mechanics by level

**The goal.** Each level brings in its own kind of power, and only prices put a mechanic on a level:

- **Level 1: basic stats.** The paddle and the ball's damage, so the player feels stronger round by round: most basic stats have an upgrade here. Its damage target is in [design.md](../design.md#progression). Late in phase 2, Boss Damage and Boss Slow are the expensive buys that let a round do enough to the boss to kill it, and the Guide and then Multiball's first ball come at its end (161); measured (165), Multiball's ball comes at the end of phase 1 and is what reaches the boss.
- **Level 2: fun mechanics and the first choice.** Combo, Guide Bounces, Bounty (+1 coin a brick), Damage % (phase 2), Ball Speed (phase 3), Arena Size, Brick Density (phase 3), the Return Lane and Shove. Level 1's key picks Chain Lightning or Splitter, each with its own coin extensions behind it. The Vault comes in phase 2, and its gold buys Arcs or Splitter Split. Level 1's basic stats are still on sale, at prices that need a decent level 2 round.
- **Level 3: exponential growth.** Conditional damage (Crit and Crit Damage, Execute, Opener, Deep Strike), conditional speed (Boss Rush, the booster brick), the Shield, Burn off Combo, and late Combo Damage. Explosion is its key node, behind a gate priced for early phase 3, and Frag a coin node; gold buys their Payload and Shards.

A mechanic belongs to the level whose band its unlock's first price falls in, or for a key node, its gate's. A player who farms an earlier level can buy ahead.

**The bands** were best guesses and the prices were set from them: level 1's rounds pay up to about 600 coins, level 2's up to about 8,000 and level 3's up to about 100,000; the demo's three keys; gold from phase 2 of level 2, about one a round. Measured by 145 ([design.md](../design.md#progression), "Where it stands"): level 1's rounds pay up to about 1,100 and its clear about 5,600; level 2's pay about 5,000 to 9,000 until Combo, then 40,000 to 175,000; level 3's 300,000 to 3,700,000. So 145 raised the first prices of level 2's mechanics ×2.5 and level 3's ×4 from the bands' (the keyed mechanics' extensions with them). Since 148 a brick pays its size plus the level, not its HP, and 164 measured (the best-value path): level 1's rounds pay 60 to about 530, about 1,900 once Combo is bought while farming it; level 2's 2,300 to 14,000, a clear about 10,000; level 3's 10,000 to 29,000. So 164 cut level 2's mechanics to a third to a fifth of their 145 prices (Combo to 800, about two of level 1's rounds) and level 3's to an eighth, with Multiball at 700 (×4 a copy), Damage % at 3,500 and Ball Speed at 4,500; on the best-value path level 3's mechanics still come in during level 2's phases 2 and 3. After Brick Density made level 2 pay its way to level 3 faster, 185 doubled the first prices of Execute, Opener, Deep Strike, Crit Damage and the Booster's first three, and tripled Boss Rush's, so they come in on level 3 and its phase 1 lasts 6 rounds again.

| Level | Mechanic | Category | Upgrades (first price) |
|---|---|---|---|
| 1 | *Paddle* | Control | Paddle Speed (5), Paddle Size (30), Regen (60), Recovery (100) |
| 1 | *Damage* | Damage | Damage (the seed, 8); Execute (8,000), Opener (6,000) and Deep Strike (12,000) on level 3 |
| 2, phase 3 | *Ball speed* | Hits | Ball Speed (4,500) |
| 1, late | Guide | Control | Guide (400), Guide Bounces (1,200) on level 2 |
| 1, late phase 2 | Boss Damage | Damage | Boss Damage (250) |
| 1, late phase 2 | Boss Slow | Control | Boss Slow (400) |
| 1, end of phase 1 | Multiball | Hits | Multiball (350), off the Guide |
| 2 | Combo | Income; Combo Damage, Damage | Combo (800), Combo Window (1,000); Combo Damage (25,000) late on level 3 |
| 2 | Return Lane | Control | Return Lane (900) |
| 2 | Bounty | Income | Bounty (700) |
| 2 | Shove | Control | Shove (900) |
| 2 | Arena Size | Income | Arena Size (2,500) |
| 2, phase 3 | Brick Density | Income | Brick Density (3,000), off Arena Size; its second copy (9,000) on level 3 phase 1 |
| 2, key | Chain Lightning | Procs | Chain Lightning (1 key), Lightning Damage (1,200), Static (1,500), Capacitor (2,500); Arcs (3 gold) |
| 2, key | Splitter | Hits | Splitter (1 key), Splitter Health (1,500); Splitter Split (5 gold) |
| 2, phase 2 | Vault | Income | Vault (2,000) |
| 2, phase 2 | Damage % | Damage | Damage % (3,500) |
| 3 | Crit | Damage | Crit (2,500), Crit Damage (8,000) |
| 3 | Shield | Control | Shield (2,500) |
| 3 | Boss Rush | Hits | Boss Rush (12,000) |
| 3 | Booster | Hits | Booster (10,000), Booster Charges (12,000), Booster Speed (15,000), One-Way (10,000) |
| 3 | Burn | Procs | Burn (10,000), Kindling (12,000), Burn Damage (12,000) |
| 3, key | Explosion | Procs | Explosion (1 key), Explosion Size (8,000), Cluster (12,000), Explosion Damage (30,000); Payload (12 gold) |
| 3, key | Frag | Procs | Frag (1 key, off Booster Speed), Magazine (30,000), Frag Damage (30,000); Shards (6 gold, off Magazine) |

*Italic* marks a base mechanic, in play from the first round.

**Phases.** Each level has three phases, as [design.md](../design.md#progression) gives them. `src/debug/phases.gd` (`Phases`) lists what is owned as each starts, for the Admin panel's presets and `bot sample phase=N`: for each of the bot's strategies ([design.md](../design.md#progression), "How it is measured") with the keys in the order above (`KEY_ORDER` in `tests/balance.gd`; a proc personality takes its own first), cut from its path at its phase changes by `tests/run.sh bot presets` into `src/debug/phases.json` (run again after a balance pass). The default is best value.

## The list

A price is the first price times the growth for every copy owned, rounded to a whole coin (or gold). A key node's first copy costs 1 key, and its later copies the first price times the growth for every copy past the second. Where a key node's first copy adds more than the rest (`Upgrade.first_amount`), the table gives both. The copies and prices are first values, set by the bands above and moved by 145's measurements; the owner rebalances after playing.

- **Typical upgrades** grow ×1.35 to ×1.45 a copy and hold 30 to 50 copies: the damage stats and the procs' damage shares, which have no natural top (Lightning Damage grows ×1.6, as its copies add twice as much: 196).
- **Stat tiers** (292, from 230's node plan) are stronger copies of a stat upgrade, each its own upgrade with its own ladder and node, adding to the same stat: Damage II (+5) after Damage (+0.5), then III (+20) and IV (+80). Each takes its base's growth and category, 230's copies and effect, and a first price of its base's times 10 for each level between the base's offer and its own in 230's plan (the bands' ×10 a level). Placeholders: the balance pass (296) sets them.
- **293's new upgrades** (230's node plan, neither tiers nor the Black hole's or the Cannon's): the gold sinks Overkill, Midas, Gilded Bricks and Second Wind, and the coin nodes Vault Rate, Vault Size, Vault Core, Long Field, Shield Recharge and Shove Force. A coin node's first price is its parent's times 10 for each level between their offers in 230, as a tier's, growing ×8; a gold sink's starts at 10 to 30 gold, growing ×1.5 (Second Wind ×2). Placeholders: the balance pass (296) sets them.
- **Upgrades with a natural ceiling** grow ×5 to ×10 a copy and hold few: ball speed (at most ×3 its base), the chances (crit at most 50%, the brick kinds at most 40% together), the combo window, the Return Lane, the Shield and the like. They improve slowly, over the 10 to 20 levels the game is planned to have, so the demo may hold one or two copies of the later ones.

| Upgrade | Category | Each copy | Copies | Growth | Prices |
|---|---|---|---|---|---|
| Damage | Damage | +0.5 damage a hit | 50 | ×1.15 | 8, 9, 11, 12 … 7,538 |
| Damage % | Damage | +25% damage | 50 | ×1.35 | 3,500, 4,725, 6,379, 8,611 … 8,519,668,576 |
| Boss Damage | Damage | +25% damage to the boss | 40 | ×1.4 | 250, 350, 490, 686 … 125,006,732 |
| Crit | Damage | +5% chance a ball's hit crits, for double damage (50% with all ten) | 10 | ×8 | 2,500, 20,000, 160,000 … 335,544,320,000 |
| Crit Damage | Damage | A crit does +25% damage more | 40 | ×1.4 | 8,000, 11,200, 15,680 … 4,000,215,409 |
| Execute | Damage | +20% damage to a brick below half its HP | 40 | ×1.4 | 8,000, 11,200, 15,680 … 4,000,215,409 |
| Opener | Damage | +25% damage on the first hit on an undamaged brick | 40 | ×1.4 | 6,000, 8,400, 11,760 … 3,000,161,557 |
| Deep Strike | Damage | +1% damage for each column a brick stands from the pattern's front | 40 | ×1.4 | 12,000, 16,800, 23,520 … 6,000,323,114 |
| Combo | Income | Turns combos on | 1 |  | 800 |
| Combo Window | Income | The combo's window is 0.5 s longer | 6 | ×8 | 1,000, 8,000, 64,000 … 32,768,000 |
| Combo Damage | Damage | Damage grows by 10% of the combo's multiplier above ×1 | 30 | ×1.45 | 25,000, 36,250, 52,563 … 1,195,672,039 |
| Bounty | Income | +1 coin a brick broken | 5 | ×8 | 700, 5,600, 44,800 … 2,867,200 |
| Vault | Income | Now and then a ring of bricks round a core that pays gold | 1 |  | 2,000 |
| Arena Size | Income | +4 rows of arena: every column holds more bricks | 4 | ×8 | 1 key, 20,000, 160,000, 1,280,000 |
| Brick Density | Income | The level's pattern packs tighter: more bricks a round (a copy past the level's last density adds nothing) | 4 | ×3 | 1 key, 9,000, 27,000, 81,000 |
| Ball Speed | Hits | +10% ball speed | 20 | ×6 | 4,500, 27,000, 162,000, 972,000 … 2,742,118,830,047,232,000 |
| Guide | Control | +250 guide length. A line shows the launch, and the aim sways steeper | 4 | ×3 | 400, 1,200, 3,600, 10,800 |
| Guide Bounces | Control | The guide line bounces off walls and bricks | 1 |  | 1,200 |
| Multiball | Hits | One more ball in the opening volley, and a lost one comes back | 6 | ×4 | 350, 1,400, 5,600 … 358,400 |
| Splitter | Hits | 4% chance a brick is a splitter: a ball that hits it splits in two (8 balls at most); each later copy +1% | 4 | ×4 | 1 key, 25,000, 100,000, 400,000 |
| Splitter Health | Hits | A splitter takes 1 more hit to break | 4 | ×8 | 1,500, 12,000, 96,000, 768,000 |
| Return Lane | Control | A ball coming back by the paddle slows to ×1, ×0.75 or ×0.5 of base speed | 3 | ×10 | 900, 9,000, 90,000 |
| Boss Rush | Hits | Each of a ball's hits on the boss adds 10 units a second to its speed, for the round | 5 | ×8 | 12,000, 96,000, 768,000 … 49,152,000 |
| Booster | Hits | +1% chance a brick is a booster: a ball passes through it and speeds up | 5 | ×8 | 10,000, 80,000, 640,000 … 40,960,000 |
| Booster Speed | Hits | A pass through a booster adds 25 units a second more | 5 | ×8 | 15,000, 120,000, 960,000 … 61,440,000 |
| Booster Charges | Hits | A booster takes 1 more pass to break | 3 | ×8 | 12,000, 96,000, 768,000 |
| One-Way | Hits | Boosters are one-way: a ball coming back bounces off, then the booster opens both ways for a while (0.5 s less a rank after the first) | 3 | ×8 | 10,000, 80,000, 640,000 |
| Explosion | Procs | 10% chance a brick is explosive: it blasts the bricks around it when it breaks; each later copy +3% | 4 | ×4 | 1 key, 30,000, 120,000, 480,000 |
| Explosion Size | Procs | Blasts reach 2 grid squares further | 2 | ×8 | 8,000, 64,000 |
| Explosion Damage | Procs | Blasts do +25% of the hit's damage | 30 | ×1.4 | 30,000, 42,000, 58,800 … 518,602,122 |
| Cluster | Procs | Explosive bricks are 2 × 2, blast wider and throw 1 × 1 explosives | 1 |  | 12,000 |
| Chain Lightning | Procs | 6% chance a ball's hit arcs to 3 more bricks or grounds in the boss; away from the paddle, its static charge raises the chance; each later copy +1.5% | 5 | ×5 | 1 key, 2,000, 10,000, 50,000, 250,000 |
| Static | Procs | Static charge grows 2% a second faster | 5 | ×8 | 1,500, 12,000, 96,000 … 6,144,000 |
| Capacitor | Procs | Static charge holds 10% more | 4 | ×8 | 2,500, 20,000, 160,000, 1,280,000 |
| Lightning Damage | Procs | Lightning does +50% of the hit's damage | 30 | ×1.6 | 1,200, 1,920, 3,072 … 996,920,997 |
| Frag | Procs | The paddle loads the ball with a charge: its next brick hit throws 3 shards | 1 |  | 25,000 |
| Magazine | Procs | The paddle loads one charge more | 4 | ×8 | 30,000, 240,000, 1,920,000, 15,360,000 |
| Frag Damage | Procs | Shards do +25% of the hit's damage | 30 | ×1.4 | 30,000, 42,000, 58,800 … 518,602,122 |
| Burn | Procs | While the combo runs high, a ball's hit sets the brick burning; a burning brick that breaks spreads it | 1 |  | 10,000 |
| Kindling | Procs | Burn starts 1 combo step sooner | 5 | ×8 | 12,000, 96,000, 768,000 … 49,152,000 |
| Burn Damage | Procs | Burns do +25% of the hit's damage | 30 | ×1.4 | 12,000, 16,800, 23,520 … 207,440,849 |
| Arcs | Procs | Lightning jumps 2 bricks further | 4 | ×1.5 | 3, 5, 7, 10 gold |
| Splitter Split | Hits | A broken splitter leaves 2 small ones in its place | 1 |  | 5 gold |
| Payload | Procs | Explosive bricks are 4 × 4, blast wider still and throw 2 × 2 explosives | 1 |  | 12 gold |
| Shards | Procs | A frag throws 2 shards more | 3 | ×1.5 | 6, 9, 14 gold |
| Black Hole | Procs | 3 crits in a row open a black hole where the last landed: it eats balls and bricks, then spits the balls out at the back | 1 |  | 50,000 |
| Hair Trigger | Procs | 2 crits in a row open a black hole | 1 |  | 150,000 |
| Mass | Procs | A black hole grows twice as much for each ball it eats | 1 |  | 100,000 |
| Rebirth | Procs | Every 3rd brick a black hole breaks becomes a ball, spat out with the rest | 1 |  | 300,000 |
| Accretion | Procs | A black hole grows 3% for each brick it breaks | 3 | ×1.5 | 8, 12, 18 gold |
| Cannon | Procs | A cannon floats behind the paddle: a paddle hit fires it if it is behind the paddle, for half the ball's damage | 5 | ×3 | 40,000, 120,000, 360,000, 1,080,000, 3,240,000 |
| Pierce | Procs | A cannon's shot goes through 1 brick more | 3 | ×3 | 60,000, 180,000, 540,000 |
| Cannon Frag | Procs | The paddle loads a cannon's shot with Frag's charges, as it loads a ball | 1 |  | 200,000 |
| Paddle Speed | Control | +50% paddle speed | 10 | ×6 | 5, 30, 180, 1,080 … 50,388,480 |
| Paddle Size | Control | +20% paddle length | 10 | ×6 | 30, 180, 1,080, 6,480 … 302,330,880 |
| Regen | Control | A shrunk paddle grows back 2% of its length a second faster | 10 | ×5 | 60, 300, 1,500, 7,500 … 117,187,500 |
| Recovery | Control | A shrunk paddle starts growing back 0.5 s sooner | 5 | ×6 | 100, 600, 3,600, 21,600, 129,600 |
| Boss Slow | Control | A ball's hit on the boss holds the field's cycle 0.1 s longer, once a cycle | 5 | ×8 | 400, 3,200, 25,600 … 1,638,400 |
| Shield | Control | One more layer behind the paddle that sends back a ball it missed, then grows back | 3 | ×8 | 2,500, 20,000, 160,000 |
| Shove | Control | +2% chance a brick is a shove brick: it pushes the field back a column when it breaks | 4 | ×8 | 1 key, 7,200, 57,600, 460,800 |
| Damage II | Damage | +5 damage a hit | 40 | ×1.15 | 1 key, 8,000, 9,200 … 1,620,347 |
| Damage III | Damage | +20 damage a hit | 40 | ×1.15 | 1 key, 800,000, 920,000 … 162,034,659 |
| Damage IV | Damage | +80 damage a hit | 40 | ×1.15 | 800,000,000, 920,000,000, 1,058,000,000 … 186,339,858,250 |
| Damage % II | Damage | +100% damage | 40 | ×1.35 | 3,500,000, 4,725,000, 6,378,750 … 423,725,904,727 |
| Damage % III | Damage | +400% damage | 30 | ×1.35 | 3,500,000,000, 4,725,000,000, 6,378,750,000 … 21,074,017,225,804 |
| Boss Damage II | Damage | +100% damage to the boss | 30 | ×1.4 | 250,000, 350,000, 490,000 … 4,321,684,349 |
| Boss Damage III | Damage | +400% damage to the boss | 30 | ×1.4 | 250,000,000, 350,000,000, 490,000,000 … 4,321,684,349,194 |
| Boss Damage IV | Damage | +1,600% damage to the boss | 30 | ×1.4 | 250,000,000,000, 350,000,000,000, 490,000,000,000 … 4,321,684,349,193,670 |
| Crit Damage II | Damage | A crit does +100% damage more | 30 | ×1.4 | 800,000, 1,120,000, 1,568,000 … 13,829,389,917 |
| Execute II | Damage | +100% damage to a brick below half its HP | 30 | ×1.4 | 8,000,000, 11,200,000, 15,680,000 … 138,293,899,174 |
| Opener II | Damage | +100% damage on the first hit on an undamaged brick | 30 | ×1.4 | 60,000,000, 84,000,000, 117,600,000 … 1,037,204,243,806 |
| Deep Strike II | Damage | +4% damage for each column a brick stands from the pattern's front | 30 | ×1.4 | 1,200,000,000, 1,680,000,000, 2,352,000,000 … 20,744,084,876,130 |
| Combo Damage II | Damage | Damage grows by 40% of the combo's multiplier above x1 | 30 | ×1.45 | 250,000,000, 362,500,000, 525,625,000 … 11,956,720,394,833 |
| Boss Rush II | Hits | Each of a ball's hits on the boss adds 40 units a second to its speed, for the round | 5 | ×8 | 120,000,000, 960,000,000, 7,680,000,000, 61,440,000,000, 491,520,000,000 |
| Booster Speed II | Hits | A pass through a booster adds 100 units a second more | 5 | ×8 | 150,000,000, 1,200,000,000, 9,600,000,000, 76,800,000,000, 614,400,000,000 |
| Lightning Damage II | Procs | Lightning does +200% of the hit's damage | 30 | ×1.6 | 1,200,000, 1,920,000, 3,072,000 … 996,920,996,839 |
| Burn Damage II | Procs | Burns do +100% of the hit's damage | 30 | ×1.4 | 12,000,000, 16,800,000, 23,520,000 … 207,440,848,761 |
| Explosion Damage II | Procs | Blasts do +100% of the hit's damage | 30 | ×1.4 | 3,000,000, 4,200,000, 5,880,000 … 51,860,212,190 |
| Frag Damage II | Procs | Shards do +100% of the hit's damage | 30 | ×1.4 | 300,000, 420,000, 588,000 … 5,186,021,219 |
| Bounty II | Income | +5 coins a brick broken | 5 | ×8 | 700,000, 5,600,000, 44,800,000, 358,400,000, 2,867,200,000 |
| Bounty III | Income | +25 coins a brick broken | 5 | ×8 | 7,000,000,000, 56,000,000,000, 448,000,000,000, 3,584,000,000,000, 28,672,000,000,000 |
| Paddle Speed II | Control | +200% paddle speed | 10 | ×6 | 5,000, 30,000, 180,000 … 50,388,480,000 |
| Paddle Speed III | Control | +800% paddle speed | 10 | ×6 | 5,000,000,000, 30,000,000,000, 180,000,000,000 … 50,388,480,000,000,000 |
| Paddle Size II | Control | +100% paddle length | 10 | ×6 | 1 key, 3,000,000,000, 18,000,000,000 … 5,038,848,000,000,000 |
| Paddle Size III | Control | +400% paddle length | 10 | ×6 | 30,000,000,000, 180,000,000,000, 1,080,000,000,000 … 302,330,880,000,000,000 |
| Regen II | Control | A shrunk paddle grows back 10% of its length a second faster | 10 | ×5 | 6,000,000, 30,000,000, 150,000,000 … 11,718,750,000,000 |
| Boss Slow II | Control | A ball's hit on the boss holds the field's cycle 0.5 s longer, once a cycle | 5 | ×8 | 40,000,000,000, 320,000,000,000, 2,560,000,000,000, 20,480,000,000,000, 163,840,000,000,000 |
| Overkill | Damage | 25% of the damage past a broken brick's HP goes to the ball's next brick hit | 4 | ×1.5 | 20, 30, 45, 68 gold |
| Midas | Income | +10% coins a round | 10 | ×1.5 | 10, 15, 23, 34 … 384 gold |
| Gilded Bricks | Income | +1% chance a brick pays 1 gold when it breaks | 5 | ×1.5 | 30, 45, 68, 101, 152 gold |
| Second Wind | Control | Once more a round, the last ball lost comes back | 3 | ×2 | 25, 50, 100 gold |
| Vault Rate | Income | Vaults come 25% more often (+1% a brick) | 5 | ×8 | 20,000, 160,000, 1,280,000, 10,240,000, 81,920,000 |
| Vault Size | Income | A Vault's ring is a brick thicker | 3 | ×8 | 2,000,000, 16,000,000, 128,000,000 |
| Vault Core | Income | A Vault's core pays 1 gold more | 4 | ×8 | 20,000,000, 160,000,000, 1,280,000,000, 10,240,000,000 |
| Long Field | Income | The field runs 10% longer before the boss: more bricks a round | 5 | ×8 | 2,000,000, 16,000,000, 128,000,000, 1,024,000,000, 8,192,000,000 |
| Shield Recharge | Control | A Shield layer grows back 1 s sooner | 5 | ×8 | 25,000, 200,000, 1,600,000, 12,800,000, 102,400,000 |
| Shove Force | Control | A shove brick pushes the field back 1 column more | 3 | ×8 | 72,000, 576,000, 4,608,000 |

- That is 97 upgrades, 52 of them on 52 nodes (the Black hole's five, the Cannon's three, the 27 stat tiers and 293's ten, placeholders, are bought from the Admin panel until 294 puts them on the web, and refunded as a save loads, as any upgrade with no node is), 1,320 copies, 1,977 gold and 9 keys in all; about 250 coin copies cost 100,000 or less, and about 45 cost 600 or less, level 1's. What each does in play is in [bricks.md](bricks.md) (damage, the conditional damages, Overkill, procs, splitters, Shove and Shove Force, boosters, Vaults and their upgrades, Gilded Bricks, and the pay Bounty adds to; Midas multiplies a round's coins, `coins_per_brick`), [levels.md](levels.md#arena-size) (Arena Size, Brick Density, Boss Slow, Long Field) and [physics.md](physics.md) (Ball Speed, the Return Lane, the boosts, the Guide, Multiball and its lost balls coming back, the Shield, Shield Recharge, Second Wind, the paddle and its HP, which Regen and Recovery grow back faster).
- **The brick kinds' chances** add up to 39% with everything owned: Explosion 19% (divided by the explosive brick's area with Cluster and Payload, so the field's share of red stays the same), Splitter 7%, Shove 8%, Booster 5%.
- **Cluster's and Payload's fragments** land just past their thrower's blast, overlapping it by 15 to 35% of their own blast: a 2 × 2's 147 to 173 units out at the base reach, a 4 × 4's 294 to 346 ([bricks.md](bricks.md#explosive-bricks)).
- **The base values** are in `data/balance.tres`: the paddle moves 600 units a second and is 96 long, and a shrunk one grows back 2% of its full length a second from 3 s after its last crossing, the ball moves 500 units a second and deals 1 damage. A unit is a screen pixel on a 16-row level at zoom 1.
- **The text on the card** is the upgrade's `text`: what one copy does. It names no number that tuning may change beyond the copy's own amount. The card is in [art.md](../art.md#upgrade-screen).

## Open questions

The balance, the coin formula and the combo numbers are in [design.md](../design.md#open-questions).

- **Undo is one copy at a time.** Taking back an early choice costs a walk back, node by node. Nobody has tried whether players want more than that; with many more copies a node, it is a longer walk.
- **The bands past level 3** are a guess: prices that grow ×8 a copy assume each level pays about ten times the last.
