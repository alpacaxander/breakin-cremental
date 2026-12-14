# Upgrades

See also: [bricks.md](bricks.md), [physics.md](physics.md), [overview.md](overview.md).

## Terms

From the broadest to the narrowest:

- **Category**: what kind of thing an upgrade is: Arena, Bricks or Powers (see [Categories](#categories)). It sets the node's colour.
- **Mechanic**: one thing in play that upgrades bring in or change: the Splitter, the Valve, Zap, the paddle. Every upgrade belongs to exactly one, and **its icon's primary glyph names it** (`UpgradeIcon.ICON`): Splitter, Splitter Health and Splitter Spread all draw the splitter glyph, and the badge says what each does to it (one more, more HP, spreads). A new mechanic gets a new glyph; an upgrade that changes an existing mechanic reuses that mechanic's glyph. A mechanic's upgrades share one category.
  - **Base mechanic**: one in play from the first round with nothing owned: the paddle, the ball and the level's bricks. Its upgrades all extend it.
  - **Unlock**: the upgrade that brings a mechanic into play, such as Splitter, Combo or Zap. A mechanic is **introduced** by its unlock's first copy.
  - **Extension**: every other purchase in a mechanic: the unlock's later copies (a second Splitter) and the upgrades that change it (Splitter Health, Splitter Spread).
- **Upgrade**: one resource file in `data/upgrades/`, with its name, effect and price ladder, such as Paddle Size.
- **Copy**: one purchase of an upgrade, on a node of its own in the web. Paddle Size has five. The copies share one price ladder. The code calls the copies owned a **rank** (`Progress.ranks`, `max_rank`).
- **Node**: a place in the web. Each holds one copy.
- **Price band**: the prices that one level's rounds pay for (see "The prices come in three bands" below).

## Rules

- Upgrades form a **web** that grows out from one seed node, **Paddle Speed** (the paddle starts slow). Each node unlocks once a connected node has been bought. Until then the upgrade screen shows it only as a dimmed preview, and only if it is next to a node on offer other than the unbought seed (a fresh save shows the seed alone), or up to 3 links behind a key node that is on offer or owned (a look at what the key opens); every other node is hidden, with its lines. Until the first key is paid the key nodes are hidden too, with what lies behind them, and the screen says nothing of keys.
- An upgrade can be bought **one or more times**, each more expensive than the last. Each purchase is its own node in the web, a copy of the upgrade, bought once. The copies share one price ladder: whichever copy is bought next costs the next step, so buying one raises the price of the others wherever they sit. (In the code a copy owned is a rank: `Progress.ranks`, `max_rank`.)
- **Keys.** Each level's first boss kill pays keys: 1 for level 1, 3 for level 2 and 5 for level 3, 9 in the demo. Each level from 2 on offers two **key options**, unlocks that cost keys and no coins: 1 key each on level 2 (Zap, Blast) and 2 each on level 3 (the Black Hole, the Valve). A level 4 would offer two at 4 keys each. Any key buys any key option. The intended path buys one option on arriving at each level and the other one later, but only the key count enforces that: a player may spend level 2's keys on the second level 2 option instead. So the keys must never lock the player out of a critical upgrade:
  - **The key rule:** the keys paid up to each level's first boss kill cover one option for every level up to the next one (1 ≥ 1, 4 ≥ 1 + 2, 9 ≥ 1 + 2 + 4). After level 2's kill the spare key buys the other level 2 option. `tests/cases/contracts.gd` checks it.
  - Every level can be won without its key option. The option makes the level faster to win, not possible.
  - Undo gives keys back, so a player who spent them the other way can take that back.
  - A key option with more than one copy costs its keys on its first copy only, the **key node**, the first of its nodes in the web's scene; its other copies cost coins, on a ladder that starts at the first price (the Valve's and the Black Hole's second copies cost 3,000), and hang off the key node, so it is always bought first. Level 2's key nodes hang off the second Power Brick, Zap's above it and Blast's below, so level 1's key buys either once the two Power Bricks before them are bought. Level 3's hang off the first Spare Ball, the Black Hole's above it and the Valve's below; Valve Duration and Valve Kick hang off the Valve's second copy.
- **Undo** gives back the last price paid for the upgrade (its copies fall one step down the ladder) or the key, and leaves the node available again. A node can be undone only while every other owned node still reaches the seed through owned nodes without it, so the web never has a bought node cut off; the seed only once it is the only node owned. In the upgrade screen a right click undoes, and so do Backspace and Delete on the selected node.
- **The web is a spine with groups hanging off it**, grouped by the level they open on, not by category. A short spine runs right from the seed along the middle row, through two junctions: the first Spare Ball for level 3's key options and the second Power Brick for level 2's. Each junction has one key node straight up and the other straight down, each the door of a big group; the seed hangs level 1's two groups the same way, Paddle Size up and the Booster down. Groups side by side share one bridge, so a key group can also be walked into from its neighbour. Each group mixes categories, so the player picks up a mix by buying the cheap end of each group first.
- **A node that needs another node branches off it.** Volley hangs off the first Power Brick, and Zap, Blast and Multiply off the second; Blast Size, Blast Damage and Shockwave hang off Blast. Every copy of a node that improves another sits behind a copy of what it improves (Booster Speed behind a Booster, Knockback Distance behind a Knockback Brick, Valve Kick behind a Valve, Combo Window behind Combo and so on; `tests/cases/contracts.gd` lists the pairs), and undo keeps it so, because what hangs off a node has to be undone first.
- **Editable in Godot:** the web is laid out in its own scene, which sets where each node sits and which nodes it connects to. Each upgrade is its own resource file (see [architecture.md](../architecture.md#stats)), which sets:
  - its category, cost and growth (and its keys, on a key option)
  - its maximum rank, which is how many copies the web holds
  - its effect: the stat it changes and how much each copy adds
- **Removed upgrades are refunded.** A save that owns copies of an upgrade whose file is gone gets their coins back at the old prices in `Progress.GONE`: Power Efficiency (6,000, 24,000), Valve Cooldown (3,000, 9,000), Valve Size (900, 2,700), and from earlier cuts Wall Segment, Growth, Growth Reach and Growth Pulses. A web node that no longer exists is dropped, and an upgrade left owning more copies than nodes is refunded the extra at today's prices; a key option's first copy refunds no coins, since its keys come back by themselves. Round Time, the three Hourglass upgrades and Splitter Respawn were renamed into Spare Ball, Knockback Brick, Knockback Distance, Knockback Freeze and Splitter Spread, which took their nodes and prices; their old ids are not in `GONE`, so an old save's copies of them are dropped with no refund.

## Categories

| Category | What it does | Nodes in the demo |
|---|---|---|
| **Arena** | Changes the arena's base stats and rules | Paddle Speed, Paddle Size, Combo, Combo Window, Combo Reach, Rear Paddle, Guide, Guide Bounces, Multiball, Spare Ball, Pierce, Catch |
| **Bricks** | Special bricks: when the level is built, some plain bricks become special bricks that do something when hit or broken (see [bricks.md](bricks.md#special-bricks)). Most upgrades here add one; the rest improve one | Booster, Booster Speed, Splitter, Splitter Health, Splitter Spread, Knockback Brick, Knockback Distance, Knockback Freeze, Cannon, Cannon Pierce, Booster Shot, Black Hole, Black Hole Speed, Wormhole, Gold Brick, Tough Brick |
| **Powers** | The power bricks, whose drops the paddle catches into the queue, and the upgrades that improve what the powers do (see [bricks.md](bricks.md#powers)) | Power Brick, Zap, Zap Range, Zap Damage, Blast, Blast Size, Blast Damage, Shockwave, Valve, Valve Duration, Valve Kick, Volley, Multiply |

Arena nodes are cyan, Bricks nodes the bricks' magenta and Powers nodes lemon.

## Counts come from ranks

Each special brick has a count and a chance, and each upgrade's `stat` names the one it adds to: a count places that many of the kind at random across the whole level, and a chance gives each plain brick left that chance to become one (see [bricks.md](bricks.md#placing-special-bricks)). They are picked again on every round, a retry included. A kind spread over a level's whole length gives 2 a copy, since a level is 1.5 to 2 screens of bricks; the strong ones give 1.

| Special brick | Per copy | Copies | Most |
|---|---|---|---|
| Splitter, Booster | count 2 | 5, 2 | 10, 4 |
| Cannon, Zap, Blast, Volley | count 2 | 1 each | 2 each |
| Knockback, Valve, Multiply | count 1 | 3, 2, 1 | 3, 2, 1 |
| Black Hole | one brick a level (2 holes a copy) | 3 | 1 brick, 6 holes |
| Power Brick | 1 more of each power owned | 4 | 4 more each |
| Gold, Tough | chance 5% | 3 each | 15% each |
| Splitter Spread | 10% a neighbour | 3 | 30% |

## Speed

The ball and the paddle both start slow, and upgrades speed them up. The ball's speed is constant during play, except for boosts from the Booster, Shockwave, the Black Hole, the Rear Paddle and Valve Kick; the Rear Paddle's and Valve Kick's are lost when the ball next touches the paddle (see [physics.md](physics.md#ball)). The advance has its own speed per level, and no upgrade changes it.

## Mechanics by level

**The goal.** Each level introduces a few mechanics on purpose, and holds few extensions of them. Later levels mix extensions of earlier mechanics in with their own new ones. Every level's mechanics are listed here explicitly.

- A mechanic belongs to the level whose price band holds its unlock's first copy. A key upgrade belongs to the level where the player can first buy it: the one after the level whose boss kill pays the key.
- Only prices put a mechanic on a level. A player who farms an earlier level can buy ahead. Where a mechanic needs a hard gate, a key provides it.
- Each level's key options are a choice of two (see Keys under [Rules](#rules)): the player buys one on arrival and can buy the other later.
- The Power Brick adds nothing until a power is owned. Its first two copies sit on the spine before level 2's key options, so they come with Zap or Blast; Volley hangs off the first.

**The plan.** *Italic* marks a base mechanic, which is in play from the first round. Extensions of a mechanic can land on any level from its own on, and their prices set which.

| Level | Mechanic (glyph) | Category | Upgrades |
|---|---|---|---|
| 1 | *Paddle* (`paddle`) | Arena | Paddle Speed (the seed), Paddle Size |
| 1 | *Ball* (`ball`) | Arena | Spare Ball; Multiball from level 2 |
| 1 | Combo (`combo`) | Arena | Combo, Combo Window, Combo Reach |
| 1 | Booster (`booster`) | Bricks | Booster, Booster Speed |
| 2 | Guide (`guide`) | Arena | Guide, Guide Bounces |
| 2 | Rear Paddle (`rear`) | Arena | Rear Paddle |
| 2 | Splitter (`splitter`) | Bricks | Splitter, Splitter Health, Splitter Spread |
| 2 | Knockback (`knockback`) | Bricks | Knockback Brick, Knockback Distance, Knockback Freeze |
| 2 | Power Brick (`power`) | Powers | Power Brick |
| 2 | Volley (`volley`) | Powers | Volley |
| 2, key | Zap (`zap`) | Powers | Zap (1 key), Zap Range, Zap Damage |
| 2, key | Blast (`blast`) | Powers | Blast (1 key), Blast Size, Blast Damage, Shockwave |
| 3 | Tough Brick (`tough`) | Bricks | Tough Brick (a chance) |
| 3 | Gold Brick (`gold`) | Bricks | Gold Brick (a chance) |
| 3 | Pierce (`pierce`) | Arena | Pierce |
| 3 | Catch (`catch`) | Arena | Catch |
| 3 | Cannon (`cannon`) | Bricks | Cannon, Cannon Pierce, Booster Shot |
| 3 | Multiply (`multiply`) | Powers | Multiply |
| 3, key | Black Hole (`black_hole`) | Bricks | Black Hole (2 keys), Black Hole Speed, Wormhole |
| 3, key | Valve (`valve`) | Powers | Valve (2 keys), Valve Duration, Valve Kick |

- **Level 1** introduces Combo and the Booster on top of the paddle and the ball.
- **Level 2** introduces six mechanics and one key option, Zap or Blast, and extends the ball. The key options' extensions are all in level 3's band.
- **Level 3** introduces six mechanics and one key option, the Black Hole or the Valve.
- **Cut:** Wall Segment, Growth (with Growth Reach and Growth Pulses) and Overgrowth; in the redesign Power Efficiency, Valve Cooldown and Valve Size. Round Time became Spare Ball, the Hourglass upgrades the Knockback ones and Splitter Respawn Splitter Spread.

**Phases.** Each level has three phases, the stages in [design.md](../design.md#progression) (almost unbeatable, beatable with skill, easy), each given as the nodes owned when it starts. A phase owns everything the phases before it own. `src/debug/phases.gd` (`Phases`) lists them; the Admin panel's presets and `bot phases` read it. They were picked by hand from the web, not measured.

| Phase | Adds | Nodes |
|---|---|---|
| 1.1 | Nothing: a fresh save | 0 |
| 1.2 | Paddle Speed, Combo, the Booster | 3 |
| 1.3 | Paddle Size, Spare Ball | 5 |
| 2.1 | The first two Power Bricks, Zap (level 1's key) and Combo Window | 9 |
| 2.2 | The second Booster, the Splitter, the Knockback Brick, the Guide, Multiball | 14 |
| 2.3 | The rest of level 2's band, less Combo Reach, Volley and Knockback Distance | 28 |
| 3.1 | The Black Hole (2 of level 2's keys) and Knockback Distance | 30 |
| 3.2 | The second Black Hole, the fourth Paddle Size, the third Power Brick, Zap Range, the second Multiball, Tough Brick, Pierce, Gold Brick, Wormhole, Splitter Spread, Catch | 41 |
| 3.3 | 22 more of level 3's band: all of it but the Valve's and Blast's nodes, Multiply, Combo Reach and 12 of the dearest later copies | 63 |

- Stage 1 is arrival: the band before, with the key option its boss kill paid for. Zap and the Black Hole are the defaults; Blast and the Valve are the alternatives (`bot phases key=blast,valve` swaps them in and drops the default's later nodes).
- Stage 2 adds some of the level's new mechanics, and stage 3 most of the rest of its band.
- Volley, Multiply and Combo Reach are in no phase.
- **Not measured since the redesign.** The bot's phase table (what a round pays and how often it clears), its campaign rounds and the old figures below were all measured on 2026-12-10, with 20 s rounds, placed items and coin targets. They are in this file's git history.

**The new upgrades of the redesign.** Every number is a first value.

| Upgrade | Each copy | Copies |
|---|---|---|
| Spare Ball | When the last ball is lost, a new one waits on the paddle, once per copy (Round Time's nodes and prices) | 3 |
| Splitter Spread | 10% that a broken Splitter turns a plain neighbour into a Splitter (Splitter Respawn's nodes and prices) | 3 |
| Knockback Brick, Distance, Freeze | The Hourglass's three upgrades, renamed and given the knockback (see [bricks.md](bricks.md#special-bricks)) | 3, 2, 2 |
| Valve Duration | A Valve stands 3 s longer (Valve Size's nodes and prices) | 2 |
| Valve Kick | A ball that bounces off a Valve gets 20% of base speed more boost (Valve Cooldown's nodes and prices) | 2 |
| Volley | Two Volley Bricks each round | 1 |
| Multiply | One Multiply Brick each round | 1 |

## The demo's web

One node per purchase: an upgrade with three ranks has three nodes, its copies, anywhere in the web. The copies share the upgrade's prices, so whichever copy is bought next costs the next rank's price. Rows run top to bottom, as on screen, each name is two letters (the legend is below), and each two characters across and each row down is one step of the grid. Related nodes sit in groups, 2 steps apart, with 3 steps or more between groups. The layout is option L, "Spine", of the [Upgrade web layouts](https://claude.ai/artifact/P5LZ8hn6HXkyZaDe4o2w4W) artifact, drawn there with the old upgrades; the older [Upgrade web layout](https://claude.ai/artifact/QFYy36HozenJ2MB2NZCSBW) mockup draws an earlier layout by category and price band.

```
            CR        GU----------------PB--PI
            |         |                 |   |
            CR    SZ--GO  WH--HS        PI--GO
            |     |   |   |   |         |
    GB--GU  CR    RP--GO  WH--HS        CA
        |   |     |   |   |   |         |
KB--SP--SZ--SZ----GU--BH--BH--BH--WH    PI  ZD--ZD
|   |   |   |         |                 |   |   |
RP--PS--GU--SZ        |                 ZA--ZR--ZR
            |     CW  |   BO        MU  |
            |     |   |   |           \ |
            P0----CO--SB--PB------------PB--SZ--MB
            |     |   |   |             |   |   |
            |     CW  |   VO            |   KB--MB
    BS--BS--BO        |       VD--VK    |
            |         |       |   |     |
KF--KF--KB--SP--SH    VA--VA--VD--VK    BL--BZ--BD--SW
|   |   |   |         |                 |       |   |
KD--KD  MB--SB--------SP--PB------------TO--TO  BZ--BD
                      |   |             |   |
                      SS--SP--SB    BT--CN--TO
                      |   |   |     |   |
                      SS--SH--SP    CP--CP
                          |
                          SS
span 27 x 25, seed at col 6 row 11
```

P0 Paddle Speed (the seed), PS Paddle Speed, SZ Paddle Size, CO Combo, CW Combo Window, CR Combo Reach, RP Rear Paddle, GU Guide, GB Guide Bounces, MB Multiball, SB Spare Ball, PI Pierce, CA Catch, BO Booster, BS Booster Speed, SP Splitter, SS Splitter Spread, SH Splitter Health, KB Knockback Brick, KD Knockback Distance, KF Knockback Freeze, CN Cannon, CP Cannon Pierce, BT Booster Shot, BH Black Hole, HS Black Hole Speed, WH Wormhole, TO Tough Brick, GO Gold Brick, PB Power Brick, ZA Zap, ZR Zap Range, ZD Zap Damage, BL Blast, BZ Blast Size, BD Blast Damage, SW Shockwave, VA Valve, VD Valve Duration, VK Valve Kick, VO Volley, MU Multiply.

- Only the drawn lines are connections. The scene `src/hub/web.tscn` is the source; this drawing follows it. Its 92 nodes sit on 27 × 25 steps, the seed's at (0, 0), 6 steps from the left and 11 from the top. Every link runs straight across or straight down but Multiply's, which runs diagonally to the second Power Brick. `tests/cases/contracts.gd` checks that no link runs over a node or across another.
- The spine runs right from the seed along the middle row: Combo, the first Spare Ball, the first Power Brick and, 7 steps on, the second Power Brick, then the fourth Paddle Size and the second Multiball. Eight groups hang off it, each named for what it holds, with the level it opens on:
  - **First moves** (level 1, the spine's first stretch): Combo, both Combo Windows (one up off Combo, one down), the first Spare Ball, the first Power Brick, the second Booster above it and Volley below it.
  - **Paddle craft** (level 1, up from the seed through Paddle Size): Paddle Size's first three copies, Paddle Speed's second, the first Rear Paddle, the first two Guides, Guide Bounces, the second Splitter and the second Knockback Brick, and up from the third Paddle Size the three Combo Reaches (in level 2's and level 3's bands).
  - **Tinker's bench** (level 1, down from the seed through the Booster): the first Booster, both Booster Speeds, the first Splitter and Splitter Health, the first Knockback Brick, both Knockback Freezes and Knockback Distances, the first Multiball and the second Spare Ball.
  - **Bent paths** (level 3, up from the first Spare Ball through the Black Hole's key node): the three Black Holes, the three Wormholes, both Black Hole Speeds, the first two Gold Bricks, the third and fourth Guides, the second Rear Paddle and the fifth Paddle Size.
  - **Pressure works** (level 3, down from the first Spare Ball through the Valve's key node): both Valves, both Valve Durations and Valve Kicks, the third to fifth Splitters, the three Splitter Spreads, the second Splitter Health, the third Power Brick and the third Spare Ball.
  - **Power line** (level 2, the spine's end): the second Power Brick, Multiply up and left of it, the fourth Paddle Size, the second and third Multiballs and the third Knockback Brick.
  - **Live wire** (level 2, up from the second Power Brick through Zap): Zap, both Zap Ranges and Zap Damages, the three Pierces, Catch, the fourth Power Brick and the third Gold Brick.
  - **Demolition** (level 2, down from the second Power Brick through Blast): Blast, both Blast Sizes and Blast Damages, Shockwave, the three Tough Bricks, the Cannon, both Cannon Pierces and Booster Shot.
- Each level's two key options fork off one spine node, one up and one down: Zap and Blast off the second Power Brick (1 key each), and the Black Hole and the Valve off the first Spare Ball (2 keys each). Four bridges join groups side by side, so the coin-priced nodes of a key group can also be reached from beside it: the third Paddle Size to the third Guide (Paddle craft to Bent paths), the second Spare Ball to the third Splitter (Tinker's bench to Pressure works), the fourth Guide to the fourth Power Brick (Bent paths to Live wire) and the third Power Brick to the first Tough Brick (Pressure works to Demolition).
- A node is bought once, and opens the nodes it links to. The view opens zoomed to fit what shows, between 0.5 and 1, and zooms from 0.45 (the whole web) to 1.5; the rest is reached by panning or zooming, or the view scrolls to a node when it is selected.

A price is the first price times the growth for every copy owned, rounded to a whole coin. A key option's first copy costs keys, and its coin ladder starts on its second. The copies and prices are first values.

| Node | Category | Each copy | Copies | Growth | Prices |
|---|---|---|---|---|---|
| Paddle Speed | Arena | +100% paddle speed | 2 | ×30 | 5, 150 |
| Paddle Size | Arena | +40% paddle length | 5 | ×3.8 | 20, 76, 289, 1,097, 4,170 |
| Combo | Arena | Turns combos on | 1 |  | 4 |
| Combo Window | Arena | The combo's window is 1 s longer | 2 | ×15 | 40, 600 |
| Combo Reach | Arena | While a combo runs, the paddle is 1% longer for each point of combo: 1% of its length with Paddle Size, not compounding, with no ceiling (see below) | 3 | ×5 | 300, 1,500, 7,500 |
| Rear Paddle | Arena | The back wall's stretch opposite the paddle boosts a ball by 20% of base speed, until it next touches the paddle | 2 | ×3.4 | 450, 1,530 |
| Guide | Arena | +250 units of guide line, and the launch sways to the steepest legal angle (see below) | 4 | ×2.2 | 250, 550, 1,210, 2,662 |
| Guide Bounces | Arena | The guide line bounces | 1 |  | 400 |
| Multiball | Arena | One more ball in the opening volley, right behind the first (see below) | 3 | ×2.5 | 450, 1,125, 2,813 |
| Spare Ball | Arena | When the last ball is lost, a new one waits on the paddle | 3 | ×10 | 40, 400, 4,000 |
| Pierce | Arena | A ball pierces 1 more HP of bricks until it next touches the paddle (see [physics.md](physics.md#ball)) | 3 | ×2.5 | 4,000, 10,000, 25,000 |
| Catch | Arena | Holding right click (or Shift) catches every ball that touches the paddle; a click sends them (see [physics.md](physics.md#paddle)) | 1 |  | 4,500 |
| Booster | Bricks | Two more Booster bricks, gates that balls pass through and leave faster | 2 | ×50 | 5, 250 |
| Booster Speed | Bricks | A Booster adds 20% of base speed more | 2 | ×3.3 | 550, 1,815 |
| Splitter | Bricks | Two more Splitters | 5 | ×1.8 | 250, 450, 810, 1,458, 2,624 |
| Splitter Health | Bricks | A Splitter takes one more hit, and splits the ball on each | 2 | ×3.3 | 550, 1,815 |
| Splitter Spread | Bricks | A broken Splitter has 10% more chance to turn a plain brick next to it into a Splitter | 3 | ×2.5 | 4,000, 10,000, 25,000 |
| Knockback Brick | Bricks | One more Knockback Brick, which pushes the field back 2 columns | 3 | ×4 | 225, 900, 3,600 |
| Knockback Distance | Bricks | A knockback pushes the field 1 column further | 2 | ×5 | 700, 3,500 |
| Knockback Freeze | Bricks | After a knockback the advance pauses 1 s more | 2 | ×3.6 | 700, 2,520 |
| Cannon | Bricks | Two Cannon Bricks, each setting up a Cannon at the loss line that fires a piercing shot when hit | 1 |  | 6,000 |
| Cannon Pierce | Bricks | A Cannon's shot pierces 2 more HP of bricks (4 with none) | 2 | ×3 | 7,500, 22,500 |
| Booster Shot | Bricks | A shot that has passed through a Booster blasts every brick it hits | 1 |  | 12,000 |
| Black Hole | Bricks | The Black Hole Brick, one a level, spawns 2 more Black Holes when it goes off | 3 | ×2.5 | 2 keys, 3,000, 7,500 |
| Black Hole Speed | Bricks | A Black Hole sends a ball out 10% of base speed faster (20% with none) | 2 | ×3 | 3,000, 9,000 |
| Wormhole | Bricks | A held ball leaves from a random other Black Hole; each copy after the first also sends one more copy of it, from a random Black Hole. Its first copy hangs behind Black Hole's second, where it starts to matter | 3 | ×3 | 4,000, 12,000, 36,000 |
| Gold Brick | Bricks | 5% more chance that a plain brick turns gold | 3 | ×2.5 | 4,000, 10,000, 25,000 |
| Tough Brick | Bricks | 5% more chance that a plain brick turns tough | 3 | ×2.5 | 3,000, 7,500, 18,750 |
| Power Brick | Powers | One more brick each round for every power owned (see below) | 4 | ×2 | 250, 500, 1,000, 2,000 |
| Zap | Powers | Two Zap Bricks: a caught Zap fires a ball that hits the rest of its brick's row | 1 |  | 1 key |
| Zap Range | Powers | A Zap reaches 2 more bricks each way (8 with none) | 2 | ×4 | 3,000, 12,000 |
| Zap Damage | Powers | A Zap hits each brick once more | 2 | ×4 | 4,500, 18,000 |
| Blast | Powers | Two Blast Bricks: a caught Blast fires a ball that sets off a blast at the brick it hits | 1 |  | 1 key |
| Blast Size | Powers | Blasts reach one square further | 2 | ×4 | 3,000, 12,000 |
| Blast Damage | Powers | Blasts hit each brick once more | 2 | ×4 | 4,500, 18,000 |
| Shockwave | Powers | Blasts throw balls | 1 |  | 7,500 |
| Valve | Powers | One more Valve Brick: a caught Valve walls off the loss line for a while | 2 |  | 2 keys, 3,000 |
| Valve Duration | Powers | A Valve stands 3 s longer (6 s with none) | 2 | ×3 | 3,000, 9,000 |
| Valve Kick | Powers | A ball that bounces off a Valve gets 20% of base speed more boost, until it next touches the paddle | 2 | ×3 | 3,000, 9,000 |
| Volley | Powers | Two Volley Bricks: a caught Volley fires three balls at once | 1 |  | 500 |
| Multiply | Powers | One Multiply Brick: a caught Multiply doubles every ball in play | 1 |  | 6,000 |

- That is 41 upgrades and 92 nodes, one per purchase, 447,353 coins and 6 keys in all: 6 nodes in level 1's band, 24 in level 2's, 58 in level 3's and the four key nodes. The Bumper and Refresh are still kinds in the code, with their stats (`refresh_count`, `refresh_size`), but no node unlocks them. Blast Damage's id is still `explosion_damage`.
- **Power Brick.** Each copy adds one more brick each round of every power owned: one more Zap Brick once Zap is owned, and the same for Blast, the Valve, Volley and Multiply (`power_bricks`, `src/kinds/power.gd`). With no power owned it adds nothing. What the power bricks and the queue do is in [bricks.md](bricks.md#powers).
- **Multiball.** The round's first launch is followed by one more ball for each copy owned, 0.15 s apart (`multiball_gap`), each from the point the first one left and the same way, so they go down one line and each can go through the gap the one before made. A Spare Ball's launch brings the volley again. Its first copy hangs off the first Knockback Brick and the second Spare Ball, and is in level 2's band.
- **Combo Reach.** While a combo runs the paddle grows with it: each copy adds 1% of the paddle's length with Paddle Size for every point of combo, counted on that length so it does not compound (`combo_reach`, `Round._reach`). At a combo of 50 one copy makes it 150% long and three 250%. It grows with every point, centred on the paddle, and snaps back to its length when the combo ends, each at the start of the next step with the paddle's move, so where a grown end lands on a ball the ball is let out as when the paddle moves onto one. The upgrade has no ceiling, but the arena does: the paddle stops at twice the board's height, where it covers the lane wherever its centre is. The grown length is drawn at both ends in the combo's colours (body `8a4836`, stripe in its fire), so it reads as the combo's and not Paddle Size's. Its three copies hang in a line above the third Paddle Size; it does nothing without Combo, which sits next to the seed at 4 coins.
- **Guide** shows, while a ball waits on the paddle, a dashed cyan line along the way it would go if launched now (see [physics.md](physics.md#ball) for the sway). Each copy makes the line 250 units longer (`guide` in the stats), counted along the whole way. Without **Guide Bounces** the line stops at the first thing the ball would touch; with it, it bounces off walls and bricks as the ball would and goes through a Booster, until its length runs out or it reaches the paddle or the open side, where the way depends on the player. It does not foresee blasts, Shockwaves, Splitters or pierces. Owning a rank of Guide also widens the launch's sway from 45° to the steepest legal angle (70°) and lets it pass through level instead of skipping the minimum angle, since the player can now see where a steep or flat launch goes. It hangs off the first Paddle Size, and its first copy and Guide Bounces belong to level 2's band. The bot does not use it: it launches at once.
- **The prices come in three bands, one per level**, because each level pays several times the one before. Up to 40 coins is what level 1 pays for: 6 nodes, the seed, Combo, the Booster, Paddle Size, Spare Ball and Combo Window, so the first trips to the hub bring the combo, Boosters and a spare ball. From 76 to 900 is level 2: 24 nodes, the first copies of the Guide, Splitter, Knockback Brick, Power Brick, Combo Reach, Rear Paddle, Multiball and Volley among them. From 1,000 to 36,000 is level 3: 58 nodes, most later copies, every coin copy of the four key options and the first Pierce, Catch, Cannon, Tough Brick, Gold Brick, Splitter Spread and Multiply. The four key nodes cost keys instead: Zap and Blast 1 each, the Black Hole and the Valve 2 each. The balance bot buys the cheapest node on offer, so the bands are the order it buys in.

  | Band | Upgrades: first price × growth (copies) |
  |---|---|
  | Level 1 | Combo 4; Paddle Speed 5 ×30 (2); Booster 5 ×50 (2); Paddle Size 20 ×3.8 (5); Spare Ball 40 ×10 (3); Combo Window 40 ×15 (2) |
  | Level 2 | Zap, Blast 1 key; Knockback Brick 225 ×4 (3); Guide 250 ×2.2 (4); Splitter 250 ×1.8 (5); Power Brick 250 ×2 (4); Combo Reach 300 ×5 (3); Guide Bounces 400; Multiball 450 ×2.5 (3); Rear Paddle 450 ×3.4 (2); Volley 500; Booster Speed 550 ×3.3 (2); Splitter Health 550 ×3.3 (2); Knockback Distance 700 ×5 (2); Knockback Freeze 700 ×3.6 (2) |
  | Level 3 | Valve 2 keys, then 3,000; Black Hole 2 keys, then 3,000 ×2.5; Valve Duration 3,000 ×3 (2); Valve Kick 3,000 ×3 (2); Black Hole Speed 3,000 ×3 (2); Zap Range, Blast Size 3,000 ×4 (2); Tough Brick 3,000 ×2.5 (3); Gold Brick 4,000 ×2.5 (3); Pierce 4,000 ×2.5 (3); Splitter Spread 4,000 ×2.5 (3); Wormhole 4,000 ×3 (3); Catch 4,500; Zap Damage, Blast Damage 4,500 ×4 (2); Cannon 6,000; Multiply 6,000; Shockwave 7,500; Cannon Pierce 7,500 ×3 (2); Booster Shot 12,000 |

- **The growth puts an upgrade's later copies in a later band.** Paddle Speed grows ×30, Combo Window ×15, the Booster ×50 and Spare Ball ×10 because their first copy belongs to level 1 and their later ones to level 2 (and Spare Ball's third, 4,000, to level 3); Knockback Brick grows ×4, so its third copy (3,600) is level 3's.
- **The prices are arithmetic, not measured.** The bands were set with the bot on 2026-12-02 and 10, for 20 s rounds; the redesign kept them, assuming a round pays about what the old rounds paid per second, so a longer round pays more but takes as long, and the old prices keep the old play time. No round was played to check it. The boss's lump sum (40, 1,600 and 18,000 points, the old coin targets) makes a win pay about double a loss (see [overview.md](overview.md#coins)).
- **The base values** are in `data/balance.tres`: the paddle moves 600 units a second and is 96 long, and the ball moves 500 units a second. A unit is a screen pixel on a 16-row level at zoom 1.
- **The text on the card** is the upgrade's `text`: what one copy does, then, on a node that brings in a brick or a power, a few words on what it does. It names no number that tuning may change beyond the copy's own amount.

## What the special bricks do

See [bricks.md](bricks.md#special-bricks). This file gives only what each upgrade changes.

## What the powers do

See [bricks.md](bricks.md#powers).

## Upgrade screen

The screen is mockup 049's round 6 (`plan/mockups/r/049-6-upgrade-web-back.html`). Sizes and colours are in [art.md](../art.md).

```
┌─────────────────────────────────────────────────┐
│ ◄                            ⚷ 1   ● 142  PLAY  │
├─────────────────────────────────────────────────┤
│                                                 │
│     [■]───[■]───[■] ┌─ Power Brick ──── 500 ● ┐ │
│      │           │  │ One more brick each     │ │
│     [■]         [■] │ round for every power   │ │
│      │              └─────────────────────────┘ │
│     [■]───[□]   (web view, pan/zoom)            │
│                                                 │
└─────────────────────────────────────────────────┘
```

- **The top bar** holds the back button (to the main menu, as Esc does), the keys and the coins, and PLAY at its right end.
- **The web view** takes the whole width under the top bar (1232 × 608 at (24, 88)). Its tiles are 72 px and icon-only, on a 104 px pitch (a 52 px grid step), with a key node's frame 9 px out. Nothing on the web is text: no labels, no KEY, no hints.
- **The card** shows the upgrade's name, the next copy's price at the end of its row (coins, or 1 KEY or 2 KEYS on a key node, none once owned; gold when it can be bought now) and its text, with its top edge in the category's colour. It shows while the pointer is on a node; after a key is pressed on the web (an arrow, Enter, Backspace) it follows the selection instead, until the pointer moves on a node again. It sits 12 px right of the node (past the key frame on a key node), flips to the left where the view's right edge is too near, and stays 4 px inside the view top to bottom. It takes no clicks, so the nodes under it can still be pointed at.
- **Buying.** A click on a node buys it and a right click undoes it, each counting only if the pointer stays within 4 px of the press (more is a pan); Enter or Space buys the selected node and Backspace or Delete undoes it. A click on an owned node does nothing, so a double click never undoes or buys twice; on a preview it plays the can't-afford cue. On touch a tap buys at once; a first tap that only shows the card waits for a touch build.
- **The level dialog**, opened by PLAY: one picture per level, then BACK and PLAY. A click picks a level and a double click plays it; PLAY plays the picked one, with the focus on it when the dialog opens; BACK, Esc and a click on the dim close it. The arrows and Tab stay in the dialog. A locked level's picture shows at 30% under a padlock and can't be picked or focused; a won one has a tick. The hub plays the bed of the level picked, and a newly unlocked level is picked.

## Open questions

- **The bot: the phase table, the boss HP and lump sums and the prices all need measuring again.** Every figure the bot measured (each phase's pay and clears, the rounds a campaign takes on each level, the demo's ~23 rounds against its goal of ~30) predates the redesign, and the prices and boss numbers since were set by arithmetic.
- **The coin formula.** How the round's tally of hits, breaks and combos turns into coins (see [overview.md](overview.md#coins)). The costs above move with it. For now: 1 coin per hit on a brick, broken or not, each combo's points times the multiplier that combo reached, a gold brick counting as 20, and the boss's lump sum on a kill, never multiplied.
- **Combo numbers.** The window length, how it shrinks, and the multiplier. The values now, in `data/balance.tres`: the window is 2.4 s, and Combo Window adds 1 s; the multiplier is 1 + ⌊count ÷ 5⌋, counting hits on level bricks (a break is one), so it steps at 5, 10, 15 and so on: ×2 at a combo of 5, ×7 at 30, ×33 at 160; each step of the multiplier cuts the window to 0.8 of what it was, down to 0.1 s. So a combo of 20 (×5) has a 1 s window at rank 1, and past about 80 only a blast, a Zap or several balls keep it alive. Before the redesign a maxed round's best combo was about 43 on level 1, 88 to 97 on level 2 and 190 to 225 on level 3; chains and longer rounds have not been measured.
- **Undo is one node at a time.** An owned node can be undone only once every owned node that hangs off it has been undone, leaf by leaf, so taking back an early choice costs a long walk back. Nobody has tried whether players want more than that.
- **Balls snowball.** Zap, Blast and Volley fire new balls that stay in play, Splitters add more and Multiply doubles them (up to 64), on top of Multiball's. That is accepted for now; nothing has measured how far it goes.
