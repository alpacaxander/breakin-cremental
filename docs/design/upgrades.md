# Upgrades

See also: [placeables.md](placeables.md), [physics.md](physics.md), [overview.md](overview.md).

## Terms

From the broadest to the narrowest:

- **Category**: what kind of thing an upgrade is: Arena, Placeables, Bricks or Abilities (see [Categories](#categories)). It sets the node's colour.
- **Mechanic**: one thing in play that upgrades bring in or change: the Splitter, the Valve, Zap, the paddle. Every upgrade belongs to exactly one, and **its icon's primary glyph names it** (`UpgradeIcon.ICON`): Splitter, Splitter Health and Splitter Respawn all draw the splitter glyph, and the badge says what each does to it (one more, faster, more HP, comes back). A new mechanic gets a new glyph; an upgrade that changes an existing mechanic reuses that mechanic's glyph. A mechanic's upgrades share one category.
  - **Base mechanic**: one in play from the first round with nothing owned: the paddle, the ball, the timer and the level's bricks. Its upgrades all extend it.
  - **Unlock**: the upgrade that brings a mechanic into play, such as Splitter, Combo or Zap. A mechanic is **introduced** by its unlock's first copy.
  - **Extension**: every other purchase in a mechanic: the unlock's later copies (a second Splitter) and the upgrades that change it (Splitter Health, Splitter Respawn).
- **Upgrade**: one resource file in `data/upgrades/`, with its name, effect and price ladder, such as Paddle Size.
- **Copy**: one purchase of an upgrade, on a node of its own in the web. Paddle Size has five. The copies share one price ladder. The code calls the copies owned a **rank** (`Progress.ranks`, `max_rank`).
- **Node**: a place in the web. Each holds one copy.
- **Price band**: the prices that one level's rounds pay for (see "The prices come in three bands" below).

## Rules

- Upgrades form a **web** that grows out from one seed node, **Paddle Speed** (the paddle starts slow). Each node unlocks once a connected node has been bought. Until then the upgrade screen shows it only as a dimmed preview, and only if it is next to a node on offer other than the unbought seed (a fresh save shows the seed alone), or a few links behind a key node that is on offer or owned (a look at what the key opens); every other node is hidden, with its lines. Until the first key is paid the key nodes are hidden too, with what lies behind them, and the screen says nothing of keys.
- An upgrade can be bought **one or more times**, each more expensive than the last. Each purchase is its own node in the web, a copy of the upgrade, bought once. The copies share one price ladder: whichever copy is bought next costs the next step, so buying one raises the price of the others wherever they sit. (In the code a copy owned is a rank: `Progress.ranks`, `max_rank`.)
- **Keys.** Each level's first clear pays keys: 1 for level 1, 3 for level 2 and 5 for level 3, 9 in the demo. Each level from 2 on offers two **key options**, unlocks that cost keys and no coins: 1 key each on level 2 (Valve, Black Hole) and 2 each on level 3 (Zap, Blast). A level 4 would offer two at 4 keys each. Any key buys any key option. The intended path buys one option on arriving at each level and the other one later, but only the key count enforces that: a player may spend level 2's keys on the second level 2 option instead. So the keys must never lock the player out of a critical upgrade:
  - **The key rule:** the keys paid up to each level's clear cover one option for every level up to the next one (1 ≥ 1, 4 ≥ 1 + 2, 9 ≥ 1 + 2 + 4). After level 2's clear the spare key buys the other level 2 option.
  - Every level can be cleared without its key option. The option makes the level faster to clear, not possible.
  - Undo gives keys back, so a player who spent them the other way can take that back.
  - A key option with more than one copy costs its keys on its first copy only, the **key node**, the first of its nodes in the web's scene; its other copies cost coins, on a ladder that starts at the first price (the Valve's second copy costs 600), and hang off the key node, so it is always bought first. Both of level 2's key nodes hang off the first Round Time, the Black Hole's above it and the Valve's below, so level 1's key can buy either on reaching level 2; Valve Size and Valve Cooldown hang off the Valve's second copy.
- **Undo** gives back the last price paid for the upgrade (its copies fall one step down the ladder) or the key, and leaves the node available again. A node can be undone only while every other owned node still reaches the seed through owned nodes without it, so the web never has a bought node cut off; the seed only once it is the only node owned. In the upgrade screen a right click undoes, and so does Undo in the detail panel.
- **The web is a spine with groups hanging off it**, grouped by the level they open on, not by category. A short spine runs right from the seed along the middle row, through two junctions: Round Time for level 2 and the second Power Brick for level 3. Each junction has one key node straight up and the other straight down, each the door of a big group; the seed hangs level 1's two groups the same way, Paddle Size up and the Booster down. Groups side by side share one bridge, so a key group can also be walked into from its neighbour. Each group mixes categories, so the player picks up a mix by buying the cheap end of each group first.
- **A node that needs another node branches off it.** Zap and Blast only do something once there are charges to fire, so both connect directly to the second Power Brick, and Blast Size, Blast Damage and Shockwave only once there are blasts, so they hang off Blast. Every copy of a node that improves another sits behind a copy of what it improves (Booster Speed behind a Booster, Hourglass Time behind an Hourglass Brick, Combo Window behind Combo and so on; `tests/cases/contracts.gd` lists the pairs), and undo keeps it so, because what hangs off a node has to be undone first.
- **Editable in Godot:** the web is laid out in its own scene, which sets where each node sits and which nodes it connects to. Each upgrade is its own resource file (see [architecture.md](../architecture.md#stats)), which sets:
  - its cost and growth
  - its maximum rank, which is how many copies the web holds
  - its effect

## Categories

| Category | What it does | Nodes in the demo |
|---|---|---|
| **Placeables** | Items you unlock and then place in the arena during the Setup phase to help yourself. The two kinds and their rules are in [placeables.md](placeables.md) | Booster, Booster Speed, Splitter, Splitter Respawn, Splitter Health, Valve, Valve Cooldown, Valve Size, Black Hole, Black Hole Speed, Wormhole, Cannon, Cannon Pierce, Booster Shot |
| **Bricks** | When a level starts, some standard bricks are randomly replaced by special bricks that do something when broken. Some nodes improve a special brick instead | Gold Brick, Tough Brick, Hourglass Brick, Hourglass Time, Hourglass Freeze |
| **Abilities** | The Power Brick, a special brick whose drop the paddle catches as a charge, and the abilities a charge fires a ball with, with the nodes that improve them (see "Charges and abilities" below). The Power Brick follows the special-brick rules | Power Brick, Zap, Zap Range, Zap Damage, Blast, Blast Size, Blast Damage, Shockwave |
| **Arena** | Changes the arena's base stats and rules | Paddle Speed, Paddle Size, Combo, Combo Window, Rear Paddle, Guide, Guide Bounces, Multiball, Round Time, Pierce, Catch, Power Efficiency |

## Counts come from ranks

Placeables and special bricks share one rule: the upgrade that unlocks the item has copies on the web, and each copy owned (a rank, in the code) adds one.

- **Placeables:** N copies let you place N of that item.
- **Special bricks:** when the level starts, some random standard bricks are replaced with special bricks. They are picked again on every attempt, including a retry. The Power Brick is one, though its node is in Abilities.
  - **Gold and Tough are a share:** each copy replaces 5% of the level's standard bricks (rounded, at least 1), so they matter as much on a big level as on a small one.
  - **Hourglass and Power Brick are a count:** N copies replace N bricks. A count is the same on every level, so it matters more among few bricks than among many. A Power Brick's count also caps the charges a round can hold, and an hourglass's time does not grow with the level.

## Speed

The ball and the paddle both start slow, and upgrades speed them up. The ball's speed is constant during play, except for boosts from the Booster, Shockwave, the Black Hole and the Rear Paddle; only the Rear Paddle's is lost when the ball next touches the paddle (see [physics.md](physics.md#ball)).

## Mechanics by level

**The goal.** Each level introduces a few mechanics on purpose, and holds few extensions of them. Later levels mix extensions of earlier mechanics in with their own new ones. Every level's mechanics are listed here explicitly.

- A mechanic belongs to the level whose price band holds its unlock's first copy. A key upgrade belongs to the level where the player can first buy it: the one after the level whose clear pays the key.
- Only prices put a mechanic on a level. A player who farms an earlier level can buy ahead. Where a mechanic needs a hard gate, a key provides it.
- Each level's key options are a choice of two (see Keys under [Rules](#rules)): the player buys one on arrival and can buy the other later.
- Power Brick comes a level before the abilities. Until one is owned, a charge fires a plain ball, a spare the player launches. Once Zap or Blast is owned, a charge fires with the selected ability, and the plain ball is no longer one of the choices.

**The plan.** *Italic* marks a base mechanic, which is in play from the first round. Extensions of a mechanic can land on any level from its own on, and their prices set which.

| Level | Mechanic (glyph) | Category | Upgrades |
|---|---|---|---|
| 1 | *Paddle* (`paddle`) | Arena | Paddle Speed (the seed), Paddle Size |
| 1 | *Timer* (`timer`) | Arena | Round Time |
| 1 | Combo (`combo`) | Arena | Combo, Combo Window |
| 1 | Booster (`booster`) | Placeables | Booster, Booster Speed |
| 2 | Guide (`guide`) | Arena | Guide, Guide Bounces |
| 2 | Rear Paddle (`rear`) | Arena | Rear Paddle |
| 2 | Splitter (`splitter`) | Placeables | Splitter, Splitter Health, Splitter Respawn |
| 2 | Power Brick (`power`) | Abilities | Power Brick |
| 2 | Hourglass (`hourglass`) | Bricks | Hourglass Brick, Hourglass Time, Hourglass Freeze |
| 2 | *Ball* (`ball`) | Arena | Multiball, its first copy (more on level 3) |
| 2, key | Valve (new glyph) | Placeables | Valve (1 key), Valve Cooldown, Valve Size |
| 2, key | Black Hole (new glyph) | Placeables | Black Hole (1 key), Black Hole Speed, Wormhole |
| 3 | Tough Brick (`tough`) | Bricks | Tough Brick (a share) |
| 3 | Gold Brick (`gold`) | Bricks | Gold Brick (a share) |
| 3 | Pierce (new glyph) | Arena | Pierce |
| 3 | Cannon (new glyph) | Placeables | Cannon, Cannon Pierce, Booster Shot |
| 3 | Catch (new glyph) | Arena | Catch, Power Efficiency |
| 3, key | Zap (`zap`) | Abilities | Zap (2 keys), Zap Range, Zap Damage |
| 3, key | Blast (`blast`) | Abilities | Blast (2 keys), Blast Size, Blast Damage, Shockwave |

- **Level 1** introduces Combo and the Booster on top of the paddle and the timer.
- **Level 2** introduces five mechanics and one key option, and extends the ball.
- **Level 3** introduces five mechanics and one key option, and extends the ball again.
- **Cut:** Wall Segment, Growth (with Growth Reach and Growth Pulses) and Overgrowth.

**Phases.** Each level has three phases, the stages in [design.md](../design.md#progression) (almost unbeatable, beatable with skill, easy), each given as the nodes owned when it starts. A phase owns everything the phases before it own. `src/debug/phases.gd` (`Phases`) lists them; the Admin panel's presets and `bot phases` read it.

| Phase | Adds | Nodes |
|---|---|---|
| 1.1 | Nothing: a fresh save | 0 |
| 1.2 | Paddle Speed, Combo, the Booster | 3 |
| 1.3 | Paddle Size, Round Time | 5 |
| 2.1 | The Black Hole (level 1's key) and Combo Window: level 1's band | 7 |
| 2.2 | The Power Brick, the second Booster, the Splitter, the Hourglass Brick, the Guide, Multiball | 13 |
| 2.3 | The rest of level 2's band, less Hourglass Time and the Valve's nodes | 29 |
| 3.1 | Zap (level 2's keys) and Hourglass Time: level 2's band | 31 |
| 3.2 | Paddle Size, Power Brick, Multiball, Zap Range, Tough Brick, Pierce, Gold Brick, Wormhole, Splitter Respawn, Catch | 41 |
| 3.3 | Level 3's band up to 6,000 coins at its prices before 2026-12-10, less the Valve's and Blast's nodes and the fourth Power Brick | 64 |

- Stage 1 is arrival: the band before, with the key option its clear paid for. The Black Hole and Zap are the defaults; the Valve and Blast are the alternatives (`bot phases key=valve,blast` swaps them in and drops the default's later nodes).
- **Measured** (`bot phases level=N skill=all seeds=20`, the layout search, the default key options, level 3 on its 4 s steps with its 25 painted Gold Bricks; level 1 on 2026-12-02 and 03, levels 2 and 3 on 2026-12-10, after Level 3 kept bringing in new bricks and the Black Hole's boost was kept at the paddle): what a round pays (mean) and how often it clears at the targets 40, 1,600 and 18,000, clumsy / average / good. The phases do not depend on prices, so this holds for any prices.

  | Phase | Pays | Clears |
  |---|---|---|
  | 1.1 | 5 / 11 / 12 | 0 / 0 / 0% |
  | 1.2 | 11 / 44 / 49 | 10 / 40 / 60% |
  | 1.3 | 39 / 65 / 77 | 45 / 80 / 95% |
  | 2.1 | 385 / 357 / 431 | 0 / 0 / 0% |
  | 2.2 | 800 / 921 / 974 | 10 / 0 / 5% |
  | 2.3 | 1,974 / 1,956 / 1,869 | 95 / 90 / 85% |
  | 3.1 | 2,050 / 4,407 / 4,352 | 0 / 0 / 0% |
  | 3.2 | 11,712 / 11,676 / 12,337 | 5 / 0 / 0% |
  | 3.3 | 23,366 / 22,197 / 22,174 | 70 / 95 / 85% |

  So each level's phase 1 does not clear and its phase 3 does nearly always. On levels 1 and 2 the bot's skills barely differ beyond level 1's first phases, since no level marks cells for its good player. Phases 2.2 and 3.2 clear almost never for any of them, so on levels 2 and 3 "beatable with skill" is between phase 2 and phase 3. Level 3's target was set by its campaigns, not by its phase 3.2: at 12,000, once level 3 kept bringing in new bricks, phase 3.2 cleared 25 to 50% and 12 average campaigns took 5.6 rounds on level 3 (4 to 7), under its goal of 7 to 16; 18,000, with level 3's first prices tripled, sits between phases 3.2 and 3.3 (see "What the bot measured"). A level 3 round on arrival (3.1) pays more than a level 2 round at 2.3 (see "Level 3 on arrival").
- Stage 2 adds some of the level's new mechanics, and stage 3 most of the rest of its band.

**The new upgrades.** Every number is a first value.

| Upgrade | Each copy | Copies |
|---|---|---|
| Valve | One Valve (see [placeables.md](placeables.md#items)) | 2 |
| Valve Cooldown | The Valve's bounce cooldown is 0.5 s shorter (2 s with none) | 2 |
| Valve Size | The Valve is 32 units longer (64 with none) | 2 |
| Black Hole | One Black Hole | 3 |
| Black Hole Speed | A Black Hole sends the ball out 10% of base speed faster | 2 |
| Wormhole | The first copy sends a ball held in a Black Hole out of a random other Black Hole; each further copy also sends out one more copy of the ball, from a random Black Hole (the one it entered included). It hangs behind Black Hole's second copy in the web, which is where it starts to matter; nothing else gates it | 3 |
| Cannon | One Cannon. The demo has at most one | 1 |
| Cannon Pierce | A Cannon's shot pierces 2 more (4 with none) | 2 |
| Booster Shot | A Cannon's shot that has passed through a Booster sets off a small blast on every brick it hits, the pierced ones too | 1 |
| Pierce | A ball pierces 1 more HP of bricks (see [physics.md](physics.md#ball)) | 3 |
| Catch | Holding right click (or Shift) catches every ball that touches the paddle (see [physics.md](physics.md#paddle)) | 1 |
| Power Efficiency | A fired charge also fires one caught ball, carrying the same ability | 2 |
| Tough Brick, Gold Brick | 5% of the level's standard bricks, at least 1 | 3 |

## The demo's web

One node per purchase: an upgrade with three ranks has three nodes, its copies, anywhere in the web. The copies share the upgrade's prices, so whichever copy is bought next costs the next rank's price. Rows run top to bottom, as on screen, each name is two letters (the legend is below), and each two characters across and each row down is one step of the grid. Related nodes sit in groups, 2 steps apart, with 3 steps or more between groups. The layout is option L, "Spine", of the [Upgrade web layouts](https://claude.ai/artifact/P5LZ8hn6HXkyZaDe4o2w4W) artifact, which draws it with each node's group and the phase it is bought in; the older [Upgrade web layout](https://claude.ai/artifact/QFYy36HozenJ2MB2NZCSBW) mockup draws an earlier layout by category and price band.

```
            CR        GU----------------PB--PI
            |         |                 |   |
            CR    SZ--GO  WH--HS        PI--GO
            |     |   |   |   |         |
    GB--GU  CR    RP--GO  WH--HS        CA--PE--PE
        |   |     |   |   |   |         |
HG--SP--SZ--SZ----GU--BH--BH--BH--WH    PI  ZD--ZD
|   |   |   |         |                 |   |   |
RP--PS--GU--SZ        |                 ZA--ZR--ZR
            |     CW  |   BO            |
            |     |   |   |             |
            P0----CO--RT--PB------------PB--SZ--MB
            |     |   |                 |   |   |
            |     CW  |                 |   HG--MB
    BS--BS--BO        |       VS--VC    |
            |         |       |   |     |
HF--HF--HG--SP--SH    VA--VA--VS--VC    BL--BZ--BD--SW
|   |   |   |         |                 |       |   |
HT--HT  MB--RT--------SP--PB------------TO--TO  BZ--BD
                      |   |             |   |
                      SR--SP--RT    BT--CN--TO
                      |   |   |     |   |
                      SR--SH--SP    CP--CP
                          |
                          SR
span 27 x 25, seed at col 6 row 11
```

P0 Paddle Speed (the seed), PS Paddle Speed, SZ Paddle Size, CO Combo, CW Combo Window, CR Combo Reach, RP Rear Paddle, GU Guide, GB Guide Bounces, MB Multiball, RT Round Time, PI Pierce, CA Catch, PE Power Efficiency, BO Booster, BS Booster Speed, SP Splitter, SR Splitter Respawn, SH Splitter Health, VA Valve, VC Valve Cooldown, VS Valve Size, BH Black Hole, HS Black Hole Speed, WH Wormhole, CN Cannon, CP Cannon Pierce, BT Booster Shot, HG Hourglass Brick, HT Hourglass Time, HF Hourglass Freeze, TO Tough Brick, GO Gold Brick, PB Power Brick, ZA Zap, ZR Zap Range, ZD Zap Damage, BL Blast, BZ Blast Size, BD Blast Damage, SW Shockwave.

- Only the drawn lines are connections. The scene `src/hub/web.tscn` is the source; this drawing follows it. Its 92 nodes sit on 27 × 25 steps, the seed's at (0, 0), 6 steps from the left and 11 from the top. Every link runs straight across or straight down. tests/cases/contracts.gd checks that no link runs over a node or across another.
- The spine runs right from the seed along the middle row: Combo, Round Time, the first Power Brick and, 7 steps on, the second Power Brick, then the fourth Paddle Size and the second Multiball. Eight groups hang off it, each named for what it holds, with the level it opens on:
  - **First moves** (level 1, the spine's first stretch): Combo, both Combo Windows (one up off Combo, one down), the first Round Time, the first Power Brick and the second Booster, above it.
  - **Paddle craft** (level 1, up from the seed through Paddle Size): Paddle Size's first three copies, Paddle Speed's second, the first Rear Paddle, the first two Guides, Guide Bounces, the second Splitter and the second Hourglass Brick, and up from the third Paddle Size the three Combo Reaches (in level 2's and level 3's bands).
  - **Tinker's bench** (level 1, down from the seed through the Booster): the first Booster, both Booster Speeds, the first Splitter and Splitter Health, the first Hourglass Brick, both Hourglass Freezes and Hourglass Times, the first Multiball and the second Round Time.
  - **Bent paths** (level 2, up from Round Time through the Black Hole's key node): the three Black Holes, the three Wormholes, both Black Hole Speeds, the first two Gold Bricks, the third and fourth Guides, the second Rear Paddle and the fifth Paddle Size.
  - **Pressure works** (level 2, down from Round Time through the Valve's key node): both Valves, both Valve Sizes and Valve Cooldowns, the third to fifth Splitters, the three Splitter Respawns, the second Splitter Health, the third Power Brick and the third Round Time.
  - **Power line** (level 2, the spine's end): the second Power Brick, the fourth Paddle Size, the second and third Multiballs and the third Hourglass Brick.
  - **Live wire** (level 3, up from the second Power Brick through Zap): Zap, both Zap Ranges and Zap Damages, the three Pierces, Catch, both Power Efficiencies, the fourth Power Brick and the third Gold Brick.
  - **Demolition** (level 3, down from the second Power Brick through Blast): Blast, both Blast Sizes and Blast Damages, Shockwave, the three Tough Bricks, the Cannon, both Cannon Pierces and Booster Shot.
- Each level's two key options fork off one spine node, one up and one down: the Black Hole and the Valve off Round Time (1 key each), and Zap and Blast off the second Power Brick (2 keys each). Four bridges join groups side by side, so the coin-priced nodes of a key group can also be reached from beside it: the third Paddle Size to the third Guide (Paddle craft to Bent paths), the second Round Time to the third Splitter (Tinker's bench to Pressure works), the fourth Guide to the fourth Power Brick (Bent paths to Live wire) and the third Power Brick to the first Tough Brick (Pressure works to Demolition).
- A node is bought once, and opens the nodes it links to. The view shows about a third of it at zoom 1 and opens zoomed to fit what shows: the rest is reached by panning or zooming out, or the view scrolls to a node when it is selected.

A price is the first price times the growth for every copy owned, rounded to a whole coin. The copies and prices are first values.

| Node | Category | Each copy | Copies | Growth | Prices |
|---|---|---|---|---|---|
| Paddle Speed | Arena | +100% paddle speed | 2 | ×30 | 5, 150 |
| Paddle Size | Arena | +40% paddle length | 5 | ×3.8 | 20, 76, 289, 1,097, 4,170 |
| Combo | Arena | Turns combos on | 1 |  | 4 |
| Combo Window | Arena | The combo's window is 1 s longer | 2 | ×15 | 40, 600 |
| Combo Reach | Arena | While a combo runs, the paddle is 1% longer for each point of combo: 1% of its length with Paddle Size, not compounding, with no ceiling (see below) | 3 | ×5 | 300, 1,500, 7,500 |
| Rear Paddle | Arena | The back wall's stretch opposite the paddle boosts a ball by 20% of base speed | 2 | ×3.4 | 450, 1,530 |
| Guide | Arena | +250 units of guide line, and the launch sways to the steepest legal angle (see below) | 4 | ×2.2 | 250, 550, 1,210, 2,662 |
| Guide Bounces | Arena | The guide line bounces | 1 |  | 400 |
| Multiball | Arena | One more ball in the opening volley, right behind the first (see below) | 3 | ×2.5 | 450, 1,125, 2,813 |
| Round Time | Arena | +10 s on the timer when Play starts (20 s with none) | 3 | ×10 | 40, 400, 4,000 |
| Pierce | Arena | A ball pierces 1 more HP of bricks (see [physics.md](physics.md#ball)) | 3 | ×2.5 | 4,000, 10,000, 25,000 |
| Catch | Arena | Holding right click (or Shift) catches every ball that touches the paddle (see [physics.md](physics.md#paddle)) | 1 |  | 4,500 |
| Power Efficiency | Arena | A fired charge also fires one caught ball, carrying the same ability | 2 | ×4 | 6,000, 24,000 |
| Booster | Placeables | One Booster | 2 | ×50 | 5, 250 |
| Booster Speed | Placeables | A Booster adds 20% of base speed more | 2 | ×3.3 | 550, 1,815 |
| Splitter | Placeables | One Splitter | 5 | ×1.8 | 250, 450, 810, 1,458, 2,624 |
| Splitter Respawn | Placeables | A broken Splitter comes back 6 s of play later; each copy after the first takes 2 s off | 3 | ×2.5 | 4,000, 10,000, 25,000 |
| Splitter Health | Placeables | A Splitter takes one more hit, and splits the ball on each | 2 | ×3.3 | 550, 1,815 |
| Cannon | Placeables | One Cannon: a turnable bar that fires a piercing shot along itself each time it is hit (see [physics.md](physics.md#ball)) | 1 |  | 6,000 |
| Cannon Pierce | Placeables | A Cannon's shot pierces 2 more HP of bricks (4 with none) | 2 | ×3 | 7,500, 22,500 |
| Booster Shot | Placeables | A shot that has passed through a Booster blasts every brick it hits | 1 |  | 12,000 |
| Valve | Placeables | One Valve: a turnable one-way wall (see [physics.md](physics.md#ball)) | 2 |  | 1 key, 600 |
| Valve Cooldown | Placeables | After a bounce a Valve lets balls through for 0.5 s less (2 s with none) | 2 | ×3 | 3,000, 9,000 |
| Valve Size | Placeables | A Valve is 32 units longer (64 with none) | 2 | ×3 | 900, 2,700 |
| Black Hole | Placeables | One Black Hole: it pulls balls in, holds them and sends them out faster (see [physics.md](physics.md#ball)) | 3 | ×2.5 | 1 key, 600, 1,500 |
| Black Hole Speed | Placeables | A Black Hole sends a ball out 10% of base speed faster (20% with none) | 2 | ×3 | 3,000, 9,000 |
| Wormhole | Placeables | A held ball leaves from a random other Black Hole; each copy after the first also sends one more copy of it, from a random Black Hole | 3 | ×3 | 4,000, 12,000, 36,000 |
| Gold Brick | Bricks | 5% of the level's standard bricks turn gold, at least 1 | 3 | ×2.5 | 4,000, 10,000, 25,000 |
| Tough Brick | Bricks | 5% of the level's standard bricks turn tough, at least 1 | 3 | ×2.5 | 3,000, 7,500, 18,750 |
| Hourglass Brick | Bricks | One hourglass brick | 3 | ×4 | 225, 900, 3,600 |
| Hourglass Time | Bricks | An hourglass brick adds 5 s more | 2 | ×5 | 700, 3,500 |
| Hourglass Freeze | Bricks | Breaking an hourglass brick holds the combo's window for 1 s | 2 | ×3.6 | 700, 2,520 |
| Power Brick | Abilities | One Power Brick, whose drop the paddle catches as a charge (see below) | 4 | ×2 | 250, 500, 1,000, 2,000 |
| Zap | Abilities | Unlocks Zap: a charged ball hits the rest of its brick's row | 1 |  | 2 keys |
| Zap Range | Abilities | A Zap reaches 2 more bricks each way (8 by default) | 2 | ×4 | 3,000, 12,000 |
| Zap Damage | Abilities | A Zap hits each brick once more | 2 | ×4 | 4,500, 18,000 |
| Blast | Abilities | Unlocks Blast: a charged ball sets off a blast at the brick it hits | 1 |  | 2 keys |
| Blast Size | Abilities | Blasts reach one square further | 2 | ×4 | 3,000, 12,000 |
| Blast Damage | Abilities | Blasts hit each brick once more | 2 | ×4 | 4,500, 18,000 |
| Shockwave | Abilities | Blasts throw balls | 1 |  | 7,500 |

- That is 40 upgrades and 92 nodes, one per purchase, 451,653 coins and 6 keys in all: 6 nodes in level 1's band, 26 in level 2's, 56 in level 3's and the four key nodes. The Bumper and Refresh are still kinds in the code, with their stats (`refresh_count`, `refresh_size`), but no node unlocks them. Refresh and Refresh Size were taken out of the web (3 ranks from 150 ×4.5, and 2 from 400 ×10). Blast Damage's id is still `explosion_damage`.
- **Charges and abilities.** A Power Brick makes a **drop** when it breaks, however it broke (a ball, a blast or a Zap). The drop moves straight toward the paddle side at 250 units/s (`drop_speed`), through bricks, placed items and balls: nothing stops it. If it touches the solid part of the paddle it is caught and the paddle gains a **charge**; if it passes the open side it is gone. A charge is a ball in reserve (see [physics.md](physics.md#ball)): it goes onto the paddle's face at once when no ball waits there, and a click or Space fires it as a new ball carrying the selected ability. On that ball's first hit on a level brick the brick takes the hit as usual, then the charge is spent and the ability goes off at the brick's cell (see [What the abilities do](#what-the-abilities-do)); after that it plays on as an ordinary ball. A hit on a placed brick, such as a Splitter, does not spend it. Zap and Blast are each unlocked by their node; with neither, a charge fires a plain ball. During Play the wheel, or Q and E, cycles the selection through the unlocked abilities, Zap first. The level screen keeps the selection from one round to the next while it is open, and the save does not. A round starts with no charges and keeps every one it catches, so it can hold at most one per rank of Power Brick. **A held charge keeps the round alive:** when the last ball in play is lost the charge on the paddle is next, and the round also waits for a drop still falling. Power Brick's first copy is in level 2's band, and Zap and Blast cost 2 keys each.
- **Multiball.** The round's first launch is followed by one more ball for each copy owned, 0.15 s apart (`multiball_gap`), each from the point the first one left and the same way, so they go down one line and each can go through the gap the one before made. Its first copy hangs off Combo Window, and is in level 2's band.
- **Combo Reach.** While a combo runs the paddle grows with it: each copy adds 1% of the paddle's length with Paddle Size for every point of combo, counted on that length so it does not compound (`combo_reach`, `Round._reach`). At a combo of 50 one copy makes it 150% long and three 250%. It grows with every point, centred on the paddle, and snaps back to its length when the combo ends, each at the start of the next step with the paddle's move, so where a grown end lands on a ball the ball is let out as when the paddle moves onto one. The upgrade has no ceiling, but the arena does: the paddle stops at twice the board's height, where it covers the lane wherever its centre is. The grown length is drawn at both ends in the combo's colours (body `8a4836`, stripe in its fire), so it reads as the combo's and not Paddle Size's. Its three copies hang in a line above the third Paddle Size; it does nothing without Combo, which sits next to the seed at 4 coins. It was added on 2026-12-10, after the bot's figures here were measured; the bot buys the cheapest node on offer, so it now buys Combo Reach too.
- **Guide** shows, while a ball waits on the paddle, a dashed cyan line along the way it would go if launched now (see [physics.md](physics.md#ball) for the sway). Each copy makes the line 250 units longer (`guide` in the stats), counted along the whole way. Without **Guide Bounces** the line stops at the first thing the ball would touch; with it, it bounces off walls, bricks and placed items as the ball would, until its length runs out or it reaches the paddle or the open side, where the way depends on the player. It does not foresee blasts, Shockwaves, Splitters, pierces or bricks brought back. Owning a rank of Guide also widens the launch's sway from 45° to the steepest legal angle (70°) and lets it pass through level instead of skipping the minimum angle, since the player can now see where a steep or flat launch goes. It hangs off Combo Window, and its first copy and Guide Bounces belong to level 2's band. The bot does not use it: it launches at once.
- **The prices come in three bands, one per level**, because each level pays several times the one before. Up to 40 coins is what level 1 pays for: 6 nodes, the seed, Combo, the Booster, Paddle Size, Round Time and Combo Window, so the first trips to the hub bring the combo, a placed item and a longer round. From 76 to 900 is level 2: 26 nodes, the first copies of the Guide, Splitter, Hourglass Brick, Power Brick, Rear Paddle and Multiball among them. From 1,000 to 36,000 is level 3: 56 nodes, most later copies and the first Pierce, Catch, Cannon, Tough Brick and Gold Brick. The bands were set with the bot on 2026-12-02 (see "Measured" under the phase table), and on 2026-12-10 every upgrade whose first copy is in level 3's band had its first price tripled (Wormhole's from 1,250 to 4,000, say), since level 3 now pays more: level 2's band costs 12,150 coins, about 6 rounds at phase 2.3's pay, and level 3's 439,389, about 19 at phase 3.3's; a campaign first clears level 3 owning about 58 of the 89 nodes there were before Combo Reach. The four key nodes cost keys instead: the Valve and the Black Hole 1 each, Zap and Blast 2 each. The balance bot buys the cheapest node on offer, so the bands are the order it buys in.
- **The growth puts an upgrade's later copies in a later band.** Paddle Speed grows ×30, Combo Window ×15, the Booster ×50 and Round Time ×10 because their first copy belongs to level 1 and their later ones to level 2 (and Round Time's third, 4,000, to level 3); Hourglass Brick grows ×4, so its third copy (3,600) is level 3's.
- **The first round.** A fresh round on level 1 with no items (`bot batch level=1 ranks=fresh layout=empty seeds=20`) pays the bot's average and good players 10.7 and 12.2 coins on average, 9 to 20, so always the seed (5) and Combo (4) (measured 2026-12-02 on Columns). Its clumsy player gets 5.0 (1 to 13) and loses the ball in 90% of rounds.
- **What the bot measured** on 2026-12-10, on Columns, Pairs and Checkerboard with Checkerboard on its 4 s steps, its 25 painted Gold Bricks and its new bricks brought in as it steps, the prices above, the targets 40, 1,600 and 18,000 and the layout search. The phases are in the table under "Phases" above. The clears come from 12 average campaigns, one per seed offset (`bot campaign skill=average bases=1 base=N` for N = 0, 100 ... 1,100, merged with `bot merge`), with no stage probes; each figure is the mean, then the median and the range in brackets, against the goals of `bot`'s table. The average player first clears level 1 on round 3.2 (3, 2 to 6; goal 3 to 6), level 2 on 11.2 (11, 7 to 17; goal 8 to 16), 8 rounds after it first plays it (8, 4 to 11; goal 5 to 10), and level 3 on 22.8 (22, 20 to 29; goal 15 to 32), 11.6 rounds after it first plays it (11.5, 10 to 13; goal 7 to 16). So each level takes about as long as its goal asks, but the demo takes about 23 rounds, not the 30 it aims at. By level 3's clear a campaign has bought 58.5 of the 89 nodes (56 to 64) and earned 100,746 coins (86,187 to 129,876), about 7,400 of them on levels 1 and 2. Before this retune (2026-12-10, once level 2 paid 3 keys, the Black Hole's and the Shockwave's boosts were kept at the paddle and level 3 kept bringing in new bricks, at the target 12,000 and the old prices) the same 12 campaigns cleared level 3 on round 16.8 (16.5, 14 to 22), only 5.6 rounds after first playing it (6, 4 to 7), with 46.3 nodes; levels 1 and 2 were as now. Level 3's prices move its length less than its target: on 8 of the campaigns (N = 0 to 700) it took 9.1 rounds at 20,000 with the old prices, and at 16,000 it took 8.8, 9.4 and 11.1 with level 3's first prices ×1.5, ×2 and ×3, since its pay climbs steeply with each node. Level 2's target at 1,750 took 8.5 rounds on level 2 against 7.9 at 1,600, so it stayed. The good and clumsy players were not run as campaigns: their phases differ from the average player's on levels 1 and 3 only. A campaign with no probes took 30 to 75 minutes, 12 at once on a 16-core machine. Earlier figures are in the git history of this file.
- **Level 3 on arrival.** A round of level 3 with level 2's band owned and Zap (phase 3.1) pays 2,050, 4,407 and 4,352 (clumsy, average, good), against about 1,950 for a level 2 round with most of its band (phase 2.3), so a player who has just cleared level 2 earns more on level 3, as the rule in [design.md](../design.md#progression) asks. The 25 Gold Bricks Checkerboard paints do that (see [levels.md](levels.md#level-3-checkerboard-of-squares)): without them phase 3.1 paid 241, 433 and 1,223, a quarter of a level 2 round, since Checkerboard held its 200 bricks back from the paddle and had no repeat then; with 15 it paid 1,154 to 2,661. Faster steps (every 4 s in place of every 11 s) had already about doubled it; steps every 2 s, every brick at 2 HP or the board 16 columns nearer did not lift it.
- **Level 3's later phases.** Phase 3.2 pays 11,676 to 12,337 and phase 3.3 about 22,200 (average), about twice as much; before level 3 kept bringing in new bricks they paid 7,231 to 8,235 and about 24,700, three times, and before the painted gold about 2,900 and 17,000, six times. No single node makes that jump. Taken out of phase 3.3 (average, before the painted gold), the second Wormhole leaves 8,264 of the 17,034; the fourth Splitter, the second Splitter Health and the second Splitter Respawn together 7,508, and the fourth Splitter alone 10,551 and the second Splitter Health alone 12,977 and the second Splitter Respawn alone 14,619; the second Gold Brick and Hourglass Freeze together 7,418; the Cannon's nodes 13,227, the second Pierce 14,346 and the third Black Hole 13,922. So the Wormhole, the Splitter and the Gold Brick each about halve it, and the jump comes from their later copies together.
- **The base values** are in `data/balance.tres`: the paddle moves 600 units a second and is 96 long, the ball moves 500 units a second, and a round lasts 20 s. A unit is a screen pixel on a 16-row level.

- **The text in the detail panel** is the "Each copy" wording, then, on a node that unlocks an item or changes one, a sentence on what it does. That sentence names no number that tuning may change, and the whole text has to fit the panel's two lines, about 80 characters.

## What the special bricks do

A special brick has 1 HP, a tough brick 3, whatever the brick it replaced had. What the placeables do is in [placeables.md](placeables.md#items).

| Brick | When it breaks |
|---|---|
| **Gold** | It counts as 20 bricks in the round's tally |
| **Hourglass** | It adds 5 s to the timer, plus Hourglass Time. With Hourglass Freeze it holds a running combo's window |
| **Tough** | Nothing more. It takes 3 hits, and each scores a point (see [overview.md](overview.md#coins)). It looks like any 3 HP brick, its colour stepping down the HP colours as it is hit |
| **Power** | It makes a drop at its cell, however it broke (a ball, a blast or a Zap), for the paddle to catch as a charge (see "Charges and abilities" above). It is drawn in the Abilities colour and scores 1, like a plain brick |

## What the abilities do

An ability goes off once, at the cell of the first level brick a charged ball hits, after that brick has taken the ball's hit.

| Ability | What it does |
|---|---|
| **Zap** | Every other brick in that brick row within 8 columns of the cell, on both sides, takes 1 hit. Each copy of Zap Range reaches 2 columns further each way, and each copy of Zap Damage adds 1 hit to every brick |
| **Blast** | Every brick within the blast takes 1 hit, and 1 more per copy of Blast Damage. The blast reaches 1 square (4 columns, or 1 brick height) out from the cell's edges in every direction, and each copy of Blast Size adds one more square, so it covers 26 brick cells around the cell, then 84, then 174. The brick that was hit is in it too, if it still stands. Nothing chains: a brick a blast breaks sets off no blast of its own |

**Shockwave** changes the blast: every ball inside it is thrown straight away from its centre, with its speed raised by a quarter as a boost that lasts the round (see [physics.md](physics.md#ball)). A ball still waiting on the paddle is not thrown.

## Upgrade screen

```
┌─ UPGRADES ──────────────────────── ⚷ 1   ● 142 ─┐
│                                                 │
│        (web view, pan/zoom)                     │
│                                                 │
├─────────────────────────────────────────────────┤
│ Power Brick                        AVAILABLE    │
│ One more Power Brick each round                 │
│ You own 2. Each one raises the rest             │
│ Price: 400 ●                    [ BUY ]         │
├─────────────────────────────────────────────────┤
│ Level: [◄ 2 ►]  (3 locked)    [ PLAY LEVEL ▶ ]  │
│ First clear pays 1 key ⚷                        │
└─────────────────────────────────────────────────┘
```

## Open questions

- **The coin formula.** How the round's tally of bricks and combos turns into coins (see [overview.md](overview.md#coins)). The costs above move with it. For now it is the placeholder: 1 coin per hit on a brick, broken or not, each combo's points times the multiplier that combo reached, a gold brick counting as 20. Most of the prices above were set when only a break scored; the six the retune changed were set with hits scoring.
- **Combo numbers.** The window length, how it shrinks, and the multiplier. The values now, in `data/balance.tres`: the window is 2.4 s, about as long as the ball's trip to the back of level 1 and home, and Combo Window adds 1 s; the multiplier is 1 + ⌊count ÷ 5⌋, counting hits on level bricks (a break is one), so it steps at 5, 10, 15 and so on: ×2 at a combo of 5, ×7 at 30, ×33 at 160; each step of the multiplier cuts the window to 0.8 of what it was, down to 0.1 s. So a combo of 20 (×5) has a 1 s window at rank 1, and past about 80 only a blast, a Zap or several balls keep it alive. With every upgrade (`bot batch ranks=max skill=all seeds=20` on `tests/layouts/found.json`, measured when the multiplier stepped at 6, 11, 16 ..., before it took this formula) a round's best combo is about 43 on level 1, 88 to 97 on level 2 and 190 to 225 on level 3, where the best rounds reach 344; the effects are at their biggest from 160 (see [art.md](../art.md#effects)), so most maxed rounds on level 3 sit past the top. Before the ability system the same batch gave about 28, 75 to 90 and 100 to 250, with 640 at most, on the 64-column wall.
- **The numbers were set with the balance bot and nobody has played them.** `tests/run.sh bot` plays the rules with a paddle that stands in for a person. Its average player first clears level 3 on round 22.8 (12 campaigns, 20 to 29), with 56 to 64 of the 89 nodes bought, and takes 11.6 rounds on level 3 against a goal of 7 to 16, so the demo lasts about 23 rounds against the 30 it aims at (see "What the bot measured" and "Level 3 on arrival" above). Its three skills barely differ on level 2, since no level marks aim cells for its good player, so the bot cannot tell "beatable with skill" from luck there. Level 3 is where the bot is the weakest stand-in: where the items are decides it as much as aim, and the bot cannot aim at the last few bricks. Three more limits on what its figures mean: the layout search is chaotic, so a small change to any number can move where it puts items and with it a payout, and two rank sets are compared on fixed layouts (`layout=res://tests/layouts/found.json`); a campaign's layouts depend on the path it took, what it owned on each round, so two campaigns differ in their layouts as well as their purchases; and the bot never uses the Guide, it launches at once.
- **Undo is one node at a time.** A node in use (the detail panel's IN USE) can be undone only once every owned node that hangs off it has been undone, leaf by leaf, so taking back an early choice costs a long walk back. Nobody has tried whether players want more than that.
- **Charges snowball.** A charge fires a new ball that stays in play once its ability is spent, so a round that breaks many Power Bricks ends with many balls, on top of Multiball's. That is accepted for now; nothing has measured how far it goes.
