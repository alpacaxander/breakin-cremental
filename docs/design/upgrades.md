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

- Upgrades form a **web** that grows out from one seed node, **Damage** (149), with the four branches' heads off it (294: "The web's layout" below). A node unlocks once a connected node owns a copy. Until then the upgrade screen hides it, with its links: nothing is previewed (363), and until the first key is paid the key nodes are hidden too, with what lies behind them ([art.md](../art.md#upgrade-screen), "What shows").
- **One node per upgrade.** A node holds every copy of its upgrade; a click buys the next one, at the next price on its ladder. It opens its neighbours at its first copy.
- **One resource per upgrade** (a hard rule). Every copy of an upgrade is priced in the same one of coins, gold or keys, never a mix.
- **Keys.** Each level's first boss kill pays 1 key. Keys unlock the scaling upgrades (292, 230's node plan): nine **key nodes**, one for each key levels 1 to 9 pay, meant to be spent in this order, at phase 3 of the level that paid it: Chain Lightning, Arena Size, Splitter, Damage II, Explosion, Damage III, Shove, Brick Density and Paddle Size II. A key node's first copy costs 1 key and no coins, and its later copies coins (each purchase one resource): its price ladder starts at its second copy. Level 10's key comes after the last boss and buys nothing.
  - **No hard lockouts.** No level locks a key node: it hangs off a gate priced for its phase, so a player usually meets it there (232's offers): Chain Lightning off Frag, Arena Size off Rampage (off Bounty), Splitter off the Cannon, Damage II off Boss Damage II, Explosion off the Black Hole, Damage III off Execute II, Shove off the Shield, Brick Density off Arena Size and Paddle Size II off Shove. A key node may hang off another key node (Brick Density off Arena Size, Paddle Size II off Shove), whose later copies are coins. Which nodes are the gates is the web's layout (see "The web's layout" below).
  - Each key node's coin extensions hang off it: Static and Lightning Damage off Chain Lightning (Capacitor off Static, Arcs off Lightning Damage); Splitter Health off Splitter; Explosion Size and Explosion Damage off Explosion (Cluster off Explosion Size). Frag (292) is a coin node, as Burn, the Cannon and the Black Hole are, with Frag Damage off it (Magazine and Shards off Frag Damage). Its gold upgrade hangs off it or its extensions (see "Gold").
  - No proc is meant to be worth more than another, so the pick is the player's; since procs set each other off, each new one multiplies the others.
  - Every level can be won without a key node. A key node makes it faster to win, not possible.
  - Undo gives keys back.
- **Gold.** A Vault's core pays 1 gold, more with Vault Core, and Gilded Bricks a broken brick now and then ([bricks.md](bricks.md#vaults)). The Vault comes in phase 2 of level 2, so gold helps beat level 2's boss. Gold buys, for each of the first four procs, its single most multiplicative upgrade: Arcs (Chain Lightning), Splitter Split (Splitter), Payload (Explosion) and Shards (Frag), and since 293 the gold sinks Overkill, Midas, Gilded Bricks and Second Wind (230's node plan), each in its mechanic's category, with a gold frame round its node ([art.md](../art.md#upgrade-screen)). Every other upgrade, the Vault's own and Arena Size included, is priced in coins. A save that can't cover the next copy's gold can't buy it, and undo gives the gold back. The upgrade screen's top bar counts the gold left of the keys with the Stack once the Vault is owned or there is gold ([art.md](../art.md#upgrade-screen)).
- **Undo** takes back a node's last copy: it gives back the last price paid (or the key) and leaves the node one copy lower. A node's last copy can be undone only while every other owned node still reaches the seed through owned nodes without it, so the web never has a bought node cut off; the seed only once it is the only node owned.
- **The web's layout** is 232's round 7 (294, `plan/mockups-ball/r/232-7-cannon-black-hole.html`, with the owner's round 6 edits, `232-6-owner-edits.json`): a compass of four branches off the seed, each a wedge, **Damage** east (232's Braid), **Procs** south (the Procs line), **Health** west (the Fun line) and **Arena** north (Generations). A branch is the mockup's, not a category: Combo, Burn and the Booster sit in Arena, Ball Speed and Boss Rush in Damage, Multiball in Health. Each node sits where its level's offer in 230's node plan reaches, an extension off its unlock, key nodes behind their gates (above). The Procs line runs down from the seed, Frag, the Cannon, the Black Hole, each with its own upgrades on one side and a keyed proc on the other (Chain Lightning off Frag, Splitter off the Cannon, Explosion off the Black Hole). It is a tree, with no loops. Arena Size II (442) hangs off Arena Size (cell (2, -6) off (2, -8)), its last 4 rows, to 32. 441 (439) set Rampage between Bounty and Arena Size as Arena Size's gate and Bulwark off the Shield in the slot above it, and gave Boss Damage II's node a boss damage that grows with the bricks broken, III's the old Boss Damage II's +100% (its copies kept) and IV's Overtime; their numbers are placeholders for the owner's balance pass. Crit Damage hangs off Crit, with Execute in its place off Ball Speed (297 swapped the two, which share a level and a price, as Crit Damage was a waypoint to Damage II that did nothing without Crit); Combo Damage hangs off Damage II, not off Combo, which every player owns by then (Combo is 800, on level 1). `src/hub/web.tscn` is the source; `tests/cases/contracts.gd` checks what needs what first, which undo keeps, because what hangs off a node has to be undone first.
- **Editable in Godot:** the web is laid out in its own scene, which sets where each node sits and which nodes it connects to. Each upgrade is its own resource file (see [architecture.md](../architecture.md#stats)), which sets:
  - its category, cost and growth, and whether it is priced in gold (or its keys, on a key node)
  - its maximum rank, how many copies its node holds
  - its effect: the stat it changes and how much each copy adds
- **Removed upgrades are refunded** ([overview.md](overview.md#save-data), "Saves across tweaks").

## Categories

| Category | What it grows | Upgrades |
|---|---|---|
| **Damage** | What one hit does | Damage (the seed), Damage %, Boss Damage, Crit, Crit Damage, Execute, Opener, Deep Strike, Rampage, Overtime, Bulwark, Combo Damage, Overkill |
| **Hits** | How many hits land: ball speed and ball count | Ball Speed, Boss Rush, Booster, Booster Speed, Booster Charges, One-Way, Multiball, Splitter, Splitter Health, Splitter Split |
| **Procs** | Damage set off by hits | Explosion, Explosion Size, Explosion Damage, Cluster, Payload, Chain Lightning, Static, Capacitor, Lightning Damage, Arcs, Frag, Magazine, Frag Damage, Shards, Burn, Kindling, Burn Damage, Black Hole, Hair Trigger, Mass, Accretion, Rebirth, Cannon, Pierce, Cannon Frag |
| **Income** | Coins and gold a round | Combo, Combo Window, Bounty, Vault, Vault Rate, Vault Size, Vault Core, Gilded Bricks, Midas, Arena Size, Arena Size II, Long Field, Brick Density |
| **Control** | The paddle and the field | Paddle Speed, Paddle Size, Regen, Recovery, Guide, Guide Bounces, Return Lane, Boss Slow, Shield, Shield Recharge, Second Wind, Shove, Shove Force |

A stat tier (Damage II and the rest, "The list") takes its base's category and icon. The glyph names the mechanic, the colour names the effect. Damage is coral, Hits lemon, Procs blue (as their effects are on the field), Income gold (the Vaults') and Control green ([palette.md](../palette.md#meanings)). The gold upgrades sit in their mechanic's category (192: Gold was a category until then); the frame round the node (446), not its colour, says what it costs.

## Speed

The ball and the paddle both start slow, and upgrades speed them up. Ball Speed sets every ball's speed for the round; on top of it two flat boosts, with no cap, add a fixed amount to one ball's speed for the rest of the round: Boss Rush for each of its hits on the boss, and a booster brick for each pass through it. The Return Lane still caps a ball on its way in (see [physics.md](physics.md#ball)). The advance has its own speed per level; Shove pushes it back and Boss Slow holds it ([levels.md](levels.md#the-advance)).

## Mechanics by level

**The goal.** Each level brings in its own kind of power, and prices put a mechanic on a level. The 10-level web (294) offers each upgrade at the level and phase of 230's node plan, as 232's round 7 lays it out, and the balance pass (296) priced each from its offer (see "296's prices" below):

- **Level 1: basic stats.** The paddle and the ball's damage, so the player feels stronger round by round, and Multiball's first ball, which is what reaches the boss. Late in phase 2, Boss Damage and Boss Slow let a round kill the boss.
- **Levels 2 and 3: fun mechanics and the first choices.** Combo, Bounty, the Vault and its gold, Damage %, Chain Lightning's and Splitter's ladders, Crit, the Booster and the Cannon, with Arena Size and Splitter as keys.
- **Levels 4 to 6: exponential growth.** The stat tiers start (Damage II, Boss Damage II), the conditional damages and Burn, the Shield, the Black Hole and Explosion.
- **Levels 7 to 10: the late tiers and gold sinks.** Damage III and IV and the other II to IV tiers, Shove and Brick Density as keys, Paddle Size II as the last, and Rebirth, Overkill and Payload.

**The bands** were best guesses and the prices were set from them: level 1's rounds pay up to about 600 coins, level 2's up to about 8,000 and level 3's up to about 100,000; the demo's three keys; gold from phase 2 of level 2, about one a round. Measured by 145 ([design.md](../design.md#progression), "Where it stands"): level 1's rounds pay up to about 1,100 and its clear about 5,600; level 2's pay about 5,000 to 9,000 until Combo, then 40,000 to 175,000; level 3's 300,000 to 3,700,000. So 145 raised the first prices of level 2's mechanics ×2.5 and level 3's ×4 from the bands' (the keyed mechanics' extensions with them). Since 148 a brick pays its size plus the level, not its HP, and 164 measured (the best-value path): level 1's rounds pay 60 to about 530, about 1,900 once Combo is bought while farming it; level 2's 2,300 to 14,000, a clear about 10,000; level 3's 10,000 to 29,000. So 164 cut level 2's mechanics to a third to a fifth of their 145 prices (Combo to 800, about two of level 1's rounds) and level 3's to an eighth, with Multiball at 700 (×4 a copy), Damage % at 3,500 and Ball Speed at 4,500; on the best-value path level 3's mechanics still come in during level 2's phases 2 and 3. After Brick Density made level 2 pay its way to level 3 faster, 185 doubled the first prices of Execute, Opener, Deep Strike, Crit Damage and the Booster's first three, and tripled Boss Rush's, so they come in on level 3 and its phase 1 lasts 6 rounds again.

| Level | Damage (east) | Procs (south) | Health (west) | Arena (north) |
|---|---|---|---|---|
| 1 | Damage (the seed), Boss Damage | Frag; Chain Lightning (key 1) | Multiball, Paddle Speed, Paddle Size, Guide, Regen, Recovery, Boss Slow | Combo |
| 2 | Damage %, Ball Speed, Opener | Frag Damage, Magazine, Static, Lightning Damage, Capacitor; Arcs (gold) | Guide Bounces | Combo Window, Bounty, Rampage, Vault; Arena Size (key 2) |
| 3 | Crit, Crit Damage, Execute, Boss Rush | Cannon; Shards (gold); Splitter (key 3) | | Booster, Booster Speed, Booster Charges, Vault Rate |
| 4 | Deep Strike, Boss Damage II; Damage II (key 4) | Pierce, Splitter Health, Frag Damage II | Shield, Bulwark, Paddle Speed II | Burn, Kindling, Burn Damage, Long Field; Midas (gold) |
| 5 | Damage % II, Crit Damage II, Combo Damage | Black Hole, Mass; Splitter Split, Cannon Frag (gold); Explosion (key 5) | Return Lane, Shield Recharge | Bounty II, Vault Size |
| 6 | Execute II; Damage III (key 6) | Explosion Size, Explosion Damage, Cluster, Hair Trigger; Accretion (gold) | Regen II | Vault Core |
| 7 | Boss Damage III, Opener II, Boss Rush II | Lightning Damage II | Shove (key 7); Second Wind (gold) | Burn Damage II, Booster Speed II |
| 8 | Damage % III, Combo Damage II | Explosion Damage II | Shove Force | One-Way; Gilded Bricks (gold); Brick Density (key 8) |
| 9 | Damage IV, Deep Strike II | Rebirth | Boss Slow II; Paddle Size II (key 9) | Bounty III |
| 10 | Overtime; Overkill (gold) | Payload (gold) | Paddle Speed III, Paddle Size III | |

A node is offered once what it hangs off is owned; a player who farms an earlier level can buy ahead.

**Phases.** Each level has three phases, as [design.md](../design.md#progression) gives them. `src/debug/phases.gd` (`Phases`) lists what is owned as each starts, for the Admin panel's presets and `bot sample phase=N`: for each of the bot's strategies ([design.md](../design.md#progression), "How it is measured") with the keys in the order above (`KEY_ORDER` in `tests/balance.gd`; a proc personality takes its own first), cut from its path at its phase changes by `tests/run.sh bot presets` into `src/debug/phases.json` (run again after a balance pass). The default is best value.

## The list

A price is the first price times the growth for every copy owned, rounded to a whole coin (or gold). A key node's first copy costs 1 key, and its later copies the first price times the growth for every copy past the second. Where a key node's first copy adds more than the rest (`Upgrade.first_amount`), the table gives both. The copies and prices are first values, set by the bands above and moved by 145's measurements; the owner rebalances after playing.

**296's prices.** A coin node offered on level 4 or later is priced from P, about one round's pay at its offer: 107,000, 375,000, 540,000, 1,050,000, 2,600,000, 5,000,000 and 21,600,000 on levels 4 to 10, ×1.3 at phase 2 and ×1.6 at phase 3 (a key node at its phase 3). Its offer is 230's, or later where what it hangs off on the built web comes later (Combo Damage after Damage II, Overkill after Deep Strike II). A one-copy node costs 2 P; a short ladder P, growing ×3 at most (×8 and ×6 ladders were out of reach of a pay that grows ×2 to ×4 a level); a long ladder 0.25 P. A multiplier tier then costs about half its step over the last tier's times P (Boss Damage II 210,000, Damage % II 750,000, Lightning Damage II 750,000), so it is a strong pick but not a free one, and the flat damage tiers twice to three times that rule (Damage II 86,000, III 660,000, IV 3,800,000). Levels 1 to 3 keep 164's and 185's prices, but for Multiball (450 in 296, 300 in 228, 225 since 297: within one of level 1's rounds once more Damage stops raising their pay, about 190 coins on average, so the paddle's branch behind it opens without a stretch of useless Damage copies), Frag (2,000: on the built web it heads the Procs branch off the seed, so it gates Chain Lightning, the first key) and the Shield (2,500, gating the Return Lane).

- **Typical upgrades** grow ×1.35 to ×1.45 a copy and hold 30 to 50 copies: the damage stats and the procs' damage shares, which have no natural top (Lightning Damage grows ×1.6, as its copies add twice as much: 196).
- **Stat tiers** (292, from 230's node plan) are stronger copies of a stat upgrade, each its own upgrade with its own ladder and node, adding to the same stat: Damage II (+5) after Damage (+0.5), then III (+20) and IV (+80). Each takes its base's growth and category, 230's copies and effect, and a first price from its offer's pay (296's prices, below).
- **293's new upgrades** (230's node plan, neither tiers nor the Black hole's or the Cannon's): the gold sinks Overkill, Midas, Gilded Bricks and Second Wind, and the coin nodes Vault Rate, Vault Size, Vault Core, Long Field, Shield Recharge and Shove Force. A coin node is priced from its offer's pay (296's prices, below); a gold sink's starts at 10 to 30 gold, growing ×1.5 (Second Wind ×2), as 293 set them.
- **Upgrades with a natural ceiling** grow ×5 to ×10 a copy and hold few: ball speed (at most ×3 its base), the chances (crit at most 50%, the brick kinds at most 40% together), the combo window, the Return Lane, the Shield and the like. They improve slowly, over the 10 to 20 levels the game is planned to have, so the demo may hold one or two copies of the later ones.

| Upgrade | Category | Each copy | Copies | Growth | Prices |
|---|---|---|---|---|---|
| Damage | Damage | +0.5 damage a hit | 50 | ×1.15 | 8, 9, 11, 12 … 7,538 |
| Damage % | Damage | +25% damage | 50 | ×1.35 | 3,500, 4,725, 6,379, 8,611 … 8,519,668,576 |
| Boss Damage | Damage | +25% damage to the boss | 40 | ×1.4 | 250, 350, 490, 686 … 125,006,732 |
| Crit | Damage | +5% chance a ball's hit crits, for double damage (50% with all ten) | 10 | ×8 | 2,500, 20,000, 160,000, 1,280,000 … 335,544,320,000 |
| Crit Damage | Damage | A crit does +25% damage more | 40 | ×1.4 | 8,000, 11,200, 15,680, 21,952 … 4,000,215,409 |
| Execute | Damage | +20% damage to a brick below half its HP | 40 | ×1.4 | 8,000, 11,200, 15,680, 21,952 … 4,000,215,409 |
| Opener | Damage | +25% damage on the first hit on an undamaged brick | 40 | ×1.4 | 6,000, 8,400, 11,760, 16,464 … 3,000,161,557 |
| Deep Strike | Damage | +1% damage for each column a brick stands from the pattern's front | 40 | ×1.4 | 12,000, 16,800, 23,520, 32,928 … 6,000,323,114 |
| Rampage | Damage | +1% damage for every 10 bricks broken in the round | 40 | ×1.4 | 3,000, 4,200, 5,880, 8,232 … 1,500,080,778 |
| Bulwark | Damage | +10% damage for each Shield layer up | 30 | ×1.4 | 40,000, 56,000, 78,400, 109,760 … 691,469,496 |
| Combo | Income | Turns combos on | 1 |  | 800 |
| Combo Window | Income | The combo's window is 0.5 s longer | 6 | ×8 | 1,000, 8,000, 64,000, 512,000 … 32,768,000 |
| Combo Damage | Damage | Damage grows by 10% of the combo's multiplier above ×1 | 30 | ×1.45 | 44,000, 63,800, 92,510, 134,140 … 2,104,382,789 |
| Bounty | Income | +1 coin a brick broken | 5 | ×8 | 700, 5,600, 44,800, 358,400, 2,867,200 |
| Vault | Income | Now and then a ring of bricks round a core that pays gold | 1 |  | 2,000 |
| Arena Size | Income | +4 rows of arena: every column holds more bricks | 4 | ×8 | 1 key, 20,000, 160,000, 1,280,000 |
| Arena Size II | Income | +4 rows of arena: every column holds more bricks | 1 |  | 10,000,000 (a placeholder) |
| Brick Density | Income | The level's pattern packs tighter: more bricks a round (25, 33, 42, 50 and 67% at ranks 0 to 4, each pattern as near as it can lay: [levels.md](levels.md#arena-size)) | 4 | ×3 | 1 key, 4,000,000, 12,000,000, 36,000,000 |
| Ball Speed | Hits | +10% ball speed | 20 | ×6 | 4,500, 27,000, 162,000, 972,000 … 2,742,118,830,047,232,000 |
| Guide | Control | +250 guide length. A line shows the launch, and the aim sways steeper | 4 | ×3 | 400, 1,200, 3,600, 10,800 |
| Guide Bounces | Control | The guide line bounces off walls and bricks | 1 |  | 1,200 |
| Multiball | Hits | One more ball in the opening volley, and a lost one comes back | 6 | ×4 | 225, 900, 3,600, 14,400 … 230,400 |
| Splitter | Hits | 4% chance a brick is a splitter: a ball that hits it splits in two (8 balls at most); each later copy +1% | 4 | ×4 | 1 key, 25,000, 100,000, 400,000 |
| Splitter Health | Hits | A splitter takes 1 more hit to break | 4 | ×3 | 110,000, 330,000, 990,000, 2,970,000 |
| Return Lane | Control | A ball coming back by the paddle slows to ×1, ×0.75 or ×0.5 of base speed | 3 | ×10 | 900, 9,000, 90,000 |
| Boss Rush | Hits | Each of a ball's hits on the boss adds 10 units a second to its speed, for the round | 5 | ×8 | 12,000, 96,000, 768,000, 6,144,000, 49,152,000 |
| Booster | Hits | +1% chance a brick is a booster: a ball passes through it and speeds up | 5 | ×8 | 10,000, 80,000, 640,000, 5,120,000, 40,960,000 |
| Booster Speed | Hits | A pass through a booster adds 25 units a second more | 5 | ×8 | 15,000, 120,000, 960,000, 7,680,000, 61,440,000 |
| Booster Charges | Hits | A booster takes 1 more pass to break | 3 | ×8 | 12,000, 96,000, 768,000 |
| One-Way | Hits | Boosters are one-way: a ball coming back bounces off, then the booster opens both ways for a while (0.5 s less a rank after the first) | 3 | ×3 | 2,600,000, 7,800,000, 23,400,000 |
| Explosion | Procs | 10% chance a brick is explosive: it blasts the bricks around it when it breaks; each later copy +3% | 4 | ×3 | 1 key, 600,000, 1,800,000, 5,400,000 |
| Explosion Size | Procs | Blasts reach 2 grid squares further | 2 | ×3 | 540,000, 1,620,000 |
| Explosion Damage | Procs | Blasts do +25% of the hit's damage | 30 | ×1.4 | 140,000, 196,000, 274,400, 384,160 … 2,420,143,236 |
| Cluster | Procs | Explosive bricks are 2 × 2, blast wider and throw 1 × 1 explosives | 1 |  | 1,400,000 |
| Chain Lightning | Procs | 6% chance a ball's hit arcs to 3 more bricks or grounds in the boss; away from the paddle, its static charge raises the chance; each later copy +1.5% | 5 | ×5 | 1 key, 2,000, 10,000, 50,000, 250,000 |
| Static | Procs | Static charge grows 2% a second faster | 5 | ×8 | 1,500, 12,000, 96,000, 768,000, 6,144,000 |
| Capacitor | Procs | Static charge holds 10% more | 4 | ×8 | 2,500, 20,000, 160,000, 1,280,000 |
| Lightning Damage | Procs | Lightning does +50% of the hit's damage | 30 | ×1.6 | 1,200, 1,920, 3,072, 4,915 … 996,920,997 |
| Frag | Procs | The paddle loads the ball with a charge: its next brick hit throws 3 shards | 1 |  | 2,000 |
| Magazine | Procs | The paddle loads one charge more | 4 | ×8 | 8,000, 64,000, 512,000, 4,096,000 |
| Frag Damage | Procs | Shards do +25% of the hit's damage | 30 | ×1.4 | 1,500, 2,100, 2,940, 4,116 … 25,930,106 |
| Burn | Procs | While the combo runs high, a ball's hit sets the brick burning; a burning brick that breaks spreads it | 1 |  | 270,000 |
| Kindling | Procs | Burn starts 1 combo step sooner | 5 | ×3 | 170,000, 510,000, 1,530,000, 4,590,000, 13,770,000 |
| Burn Damage | Procs | Burns do +25% of the hit's damage | 30 | ×1.4 | 44,000, 61,600, 86,240, 120,736 … 760,616,445 |
| Arcs | Procs | Lightning jumps 2 bricks further | 4 | ×1.5 | 3, 5, 7, 10 gold |
| Splitter Split | Hits | A broken splitter leaves 2 small ones in its place | 1 |  | 5 gold |
| Payload | Procs | Explosive bricks are 4 × 4, blast wider still and throw 2 × 2 explosives | 1 |  | 12 gold |
| Shards | Procs | A frag throws 2 shards more | 3 | ×1.5 | 6, 9, 14 gold |
| Black Hole | Procs | 3 crits in a row open a black hole where the last landed: it eats balls and bricks, then spits the balls out at the back | 1 |  | 750,000 |
| Hair Trigger | Procs | 2 crits in a row open a black hole | 1 |  | 1,100,000 |
| Mass | Procs | A black hole grows twice as much for each ball it eats | 1 |  | 980,000 |
| Rebirth | Procs | Every 3rd brick a black hole breaks becomes a ball, spat out with the rest | 1 |  | 10,000,000 |
| Accretion | Procs | A black hole grows 3% for each brick it breaks | 3 | ×1.5 | 8, 12, 18 gold |
| Cannon | Procs | A cannon floats behind the paddle: a paddle hit fires it if it is behind the paddle, for half the ball's damage | 5 | ×3 | 40,000, 120,000, 360,000, 1,080,000, 3,240,000 |
| Pierce | Procs | A cannon's shot goes through 1 brick more | 3 | ×3 | 110,000, 330,000, 990,000 |
| Cannon Frag | Procs | The paddle loads a cannon's shot with Frag's charges, as it loads a ball | 1 |  | 980,000 |
| Paddle Speed | Control | +50% paddle speed | 10 | ×6 | 5, 30, 180, 1,080 … 50,388,480 |
| Paddle Size | Control | +20% paddle length | 10 | ×6 | 30, 180, 1,080, 6,480 … 302,330,880 |
| Regen | Control | A shrunk paddle grows back 2% of its length a second faster | 10 | ×5 | 60, 300, 1,500, 7,500 … 117,187,500 |
| Recovery | Control | A shrunk paddle starts growing back 0.5 s sooner | 5 | ×6 | 100, 600, 3,600, 21,600, 129,600 |
| Boss Slow | Control | A ball's hit on the boss holds the field's cycle 0.1 s longer, once a cycle | 5 | ×8 | 400, 3,200, 25,600, 204,800, 1,638,400 |
| Shield | Control | One more layer behind the paddle that sends back a ball it missed, then grows back | 3 | ×8 | 2,500, 20,000, 160,000 |
| Shove | Control | +2% chance a brick is a shove brick: it pushes the field back a column when it breaks | 4 | ×3 | 1 key, 1,700,000, 5,100,000, 15,300,000 |
| Damage II | Damage | +5 damage a hit | 40 | ×1.15 | 1 key, 86,000, 98,900 … 17,418,726 |
| Damage III | Damage | +20 damage a hit | 40 | ×1.15 | 1 key, 660,000, 759,000 … 133,678,594 |
| Damage IV | Damage | +80 damage a hit | 40 | ×1.15 | 3,800,000, 4,370,000, 5,025,500, 5,779,325 … 885,114,327 |
| Damage % II | Damage | +100% damage | 40 | ×1.35 | 750,000, 1,012,500, 1,366,875, 1,845,281 … 90,798,408,156 |
| Damage % III | Damage | +400% damage | 30 | ×1.35 | 5,200,000, 7,020,000, 9,477,000, 12,793,950 … 31,309,968,450 |
| Boss Damage II | Damage | +1,000% damage to the boss for every 100 bricks broken in the round (any hit on the boss, a proc's too) | 30 | ×1.4 | 210,000, 294,000, 411,600, 576,240 … 3,630,214,853 |
| Boss Damage III | Damage | +100% damage to the boss (Boss Damage II until 441, its copies kept: `boss_damage_2`) | 30 | ×1.4 | 2,100,000, 2,940,000, 4,116,000, 5,762,400 … 36,302,148,533 |
| Overtime | Damage | +2% damage for every second of the round | 30 | ×1.4 | 44,000,000, 61,600,000, 86,240,000, 120,736,000 … 760,616,445,458 |
| Crit Damage II | Damage | A crit does +100% damage more | 30 | ×1.4 | 980,000, 1,372,000, 1,920,800, 2,689,120 … 16,941,002,649 |
| Execute II | Damage | +100% damage to a brick below half its HP | 30 | ×1.4 | 1,400,000, 1,960,000, 2,744,000, 3,841,600 … 24,201,432,355 |
| Opener II | Damage | +100% damage on the first hit on an undamaged brick | 30 | ×1.4 | 2,700,000, 3,780,000, 5,292,000, 7,408,800 … 46,674,190,971 |
| Deep Strike II | Damage | +4% damage for each column a brick stands from the pattern's front | 30 | ×1.4 | 6,800,000, 9,520,000, 13,328,000, 18,659,200 … 117,549,814,298 |
| Combo Damage II | Damage | Damage grows by 40% of the combo's multiplier above x1 | 30 | ×1.45 | 2,700,000, 3,915,000, 5,676,750, 8,231,288 … 129,132,580,264 |
| Boss Rush II | Hits | Each of a ball's hits on the boss adds 40 units a second to its speed, for the round | 5 | ×3 | 1,100,000, 3,300,000, 9,900,000, 29,700,000, 89,100,000 |
| Booster Speed II | Hits | A pass through a booster adds 100 units a second more | 5 | ×3 | 1,100,000, 3,300,000, 9,900,000, 29,700,000, 89,100,000 |
| Lightning Damage II | Procs | Lightning does +200% of the hit's damage | 30 | ×1.6 | 2,100,000, 3,360,000, 5,376,000, 8,601,600 … 1,744,611,744,468 |
| Burn Damage II | Procs | Burns do +100% of the hit's damage | 30 | ×1.4 | 2,100,000, 2,940,000, 4,116,000, 5,762,400 … 36,302,148,533 |
| Explosion Damage II | Procs | Blasts do +100% of the hit's damage | 30 | ×1.4 | 5,200,000, 7,280,000, 10,192,000, 14,268,800 … 89,891,034,463 |
| Frag Damage II | Procs | Shards do +100% of the hit's damage | 30 | ×1.4 | 210,000, 294,000, 411,600, 576,240 … 3,630,214,853 |
| Bounty II | Income | +5 coins a brick broken | 5 | ×3 | 380,000, 1,140,000, 3,420,000, 10,260,000, 30,780,000 |
| Bounty III | Income | +25 coins a brick broken | 5 | ×3 | 5,000,000, 15,000,000, 45,000,000, 135,000,000, 405,000,000 |
| Paddle Speed II | Control | +200% paddle speed | 10 | ×3 | 110,000, 330,000, 990,000, 2,970,000 … 2,165,130,000 |
| Paddle Speed III | Control | +800% paddle speed | 10 | ×3 | 22,000,000, 66,000,000, 198,000,000, 594,000,000 … 433,026,000,000 |
| Paddle Size II | Control | +100% paddle length | 10 | ×3 | 1 key, 8,000,000, 24,000,000 … 52,488,000,000 |
| Paddle Size III | Control | +400% paddle length | 10 | ×3 | 28,000,000, 84,000,000, 252,000,000, 756,000,000 … 551,124,000,000 |
| Regen II | Control | A shrunk paddle grows back 10% of its length a second faster | 10 | ×3 | 540,000, 1,620,000, 4,860,000, 14,580,000 … 10,628,820,000 |
| Boss Slow II | Control | A ball's hit on the boss holds the field's cycle 0.5 s longer, once a cycle | 5 | ×3 | 5,000,000, 15,000,000, 45,000,000, 135,000,000, 405,000,000 |
| Overkill | Damage | 25% of the damage past a broken brick's HP goes to the ball's next brick hit | 4 | ×1.5 | 20, 30, 45, 68 gold |
| Midas | Income | +10% coins a round | 10 | ×1.5 | 10, 15, 23, 34 … 384 gold |
| Gilded Bricks | Income | +1% chance a brick pays 1 gold when it breaks | 5 | ×1.5 | 30, 45, 68, 101, 152 gold |
| Second Wind | Control | Once more a round, the last ball lost comes back | 3 | ×2 | 25, 50, 100 gold |
| Vault Rate | Income | Vaults come 25% more often (+1% a brick) | 5 | ×8 | 20,000, 160,000, 1,280,000, 10,240,000, 81,920,000 |
| Vault Size | Income | A Vault's ring is a brick thicker | 3 | ×3 | 500,000, 1,500,000, 4,500,000 |
| Vault Core | Income | A Vault's core pays 1 gold more | 4 | ×3 | 540,000, 1,620,000, 4,860,000, 14,580,000 |
| Long Field | Income | The field runs 10% longer before the boss: more bricks a round | 5 | ×3 | 110,000, 330,000, 990,000, 2,970,000, 8,910,000 |
| Shield Recharge | Control | A Shield layer grows back 1 s sooner | 5 | ×3 | 380,000, 1,140,000, 3,420,000, 10,260,000, 30,780,000 |
| Shove Force | Control | A shove brick pushes the field back 1 column more | 3 | ×3 | 2,600,000, 7,800,000, 23,400,000 |

- That is 100 upgrades on 100 nodes, 1,391 copies, 1,977 gold and 9 keys in all; about 230 coin copies cost 100,000 or less, and about 45 cost 600 or less, level 1's. What each does in play is in [bricks.md](bricks.md) (damage, the conditional damages, Overkill, procs, splitters, Shove and Shove Force, boosters, Vaults and their upgrades, Gilded Bricks, and the pay Bounty adds to; Midas multiplies a round's coins, `coins_per_brick`), [levels.md](levels.md#arena-size) (Arena Size and Arena Size II, Brick Density, Boss Slow, Long Field) and [physics.md](physics.md) (Ball Speed, the Return Lane, the boosts, the Guide, Multiball and its lost balls coming back, the Shield, Shield Recharge, Second Wind, the paddle and its HP, which Regen and Recovery grow back faster).
- **The brick kinds' chances** add up to 39% with everything owned: Explosion 19% (divided by the explosive brick's area with Cluster and Payload, so the field's share of red stays the same), Splitter 7%, Shove 8%, Booster 5%.
- **Cluster's and Payload's fragments** land just past their thrower's blast, overlapping it by 15 to 35% of their own blast: a 2 × 2's 147 to 173 units out at the base reach, a 4 × 4's 294 to 346 ([bricks.md](bricks.md#explosive-bricks)).
- **The base values** are in `data/balance.tres`: the paddle moves 600 units a second and is 96 long, and a shrunk one grows back 2% of its full length a second from 3 s after its last crossing, the ball moves 500 units a second and deals 1 damage. A unit is a screen pixel on a 16-row level at zoom 1.
- **The text on the card** is the upgrade's `text`: what one copy does. It names no number that tuning may change beyond the copy's own amount. The card is in [art.md](../art.md#upgrade-screen).

## Open questions

The balance, the coin formula and the combo numbers are in [design.md](../design.md#open-questions).

- **Undo is one copy at a time.** Taking back an early choice costs a walk back, node by node. Nobody has tried whether players want more than that; with many more copies a node, it is a longer walk.
- **The bands past level 3** are a guess: prices that grow ×8 a copy assume each level pays about ten times the last.
