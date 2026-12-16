# Upgrades

The ball build: upgrades build the ball (its damage, its speed and the procs its hits set off) and what keeps it in play. The list is the 072 spec's (`plan/mockups-ball/r/072-1-upgrade-list.html`, gallery #m072-1; keep it for later iteration) as 075, 076 and 077 changed it, and 098 gave each proc its own trigger and damage upgrade (078, "Proc triggers").

See also: [bricks.md](bricks.md), [physics.md](physics.md), [overview.md](overview.md).

## Terms

From the broadest to the narrowest:

- **Category**: what kind of thing an upgrade is: Damage, Speed, Procs or Survival (see [Categories](#categories)). It sets the node's colour.
- **Mechanic**: one thing in play that upgrades bring in or change: Crit, Explosion, the Shield, the paddle. Every upgrade belongs to exactly one, and **its icon's primary glyph names it** (`UpgradeIcon.ICON`): Explosion and Explosion Size both draw the explosion glyph, and the badge says what each does to it. A new mechanic gets a new glyph; an upgrade that changes an existing mechanic reuses that mechanic's glyph. A mechanic's upgrades share one category.
  - **Base mechanic**: one in play from the first round with nothing owned: the paddle, the ball (its damage and speed) and the level's bricks. Its upgrades all extend it.
  - **Unlock**: the upgrade that brings a mechanic into play, such as Combo, Explosion or the Shield. A mechanic is **introduced** by its unlock's first copy.
  - **Extension**: every other purchase in a mechanic: the unlock's later copies (a second Explosion) and the upgrades that change it (Explosion Size).
- **Upgrade**: one resource file in `data/upgrades/`, with its name, effect and price ladder, such as Paddle Size.
- **Copy**: one purchase of an upgrade. Paddle Size has five. The code calls the copies owned a **rank** (`Progress.ranks`, `max_rank`).
- **Node**: a place in the web. Each holds one upgrade and all its copies.
- **Price band**: the prices that one level's rounds pay for (see "Mechanics by level").

## Rules

- Upgrades form a **web** that grows out from one seed node, **Paddle Speed** (the paddle starts slow). A node unlocks once a connected node owns a copy. Until then the upgrade screen shows it only as a dimmed preview, and only if it is next to a node on offer other than the unbought seed (a fresh save shows the seed alone), or up to 3 links behind a key node that is on offer or owned; every other node is hidden, with its lines. Until the first key is paid the key nodes are hidden too, with what lies behind them, and the screen says nothing of keys.
- **One node per upgrade** (077's option B). A node holds every copy of its upgrade; a click buys the next one, at the next price on its ladder. It opens its neighbours at its first copy.
- **Keys.** Each level's first boss kill pays keys: 1 for level 1, 3 for level 2 and 5 for level 3, 9 in the demo. They gate two mechanics (072's option B): **Chain Lightning**, level 2's, costs 1 key, and **Frag**, level 3's, costs 3. A key option's first copy costs its keys and no coins, and its later copies cost coins on a ladder that starts at its first price. Level 3's 5 keys buy nothing in the demo; they are a level 4's.
  - **The key rule:** the keys paid up to each level's first boss kill cover the key option of every level up to the next one (1 ≥ 1, 4 ≥ 1 + 3). `tests/cases/contracts.gd` checks it.
  - Every level can be won without its key option. The option makes the level faster to win, not possible.
  - Undo gives keys back.
- **Undo** takes back a node's last copy: it gives back the last price paid (or the key) and leaves the node one copy lower. A node's last copy can be undone only while every other owned node still reaches the seed through owned nodes without it, so the web never has a bought node cut off; the seed only once it is the only node owned. In the upgrade screen a right click undoes, and so do Backspace and Delete on the selected node.
- **The web's layout** is ticket 093's, a best guess from 077's mockup that the owner will rebalance: one node per upgrade, the categories mixed across the web, so every path out picks up some of each. Four arms leave the seed, each a chain of groups, an upgrade and what hangs off it, in rising price: right Damage, the Return Lane and Chain Lightning; up Paddle Size, Explosion, Damage % (with Fracture to its left), Multiball and the Splitter, with Arena Size to the right of Paddle Size; left Ball Speed, Crit, Regen (with Recovery), the Shield and Frag; down Combo, Boss Rush, Shove and Burn. It is a tree, with no loops. An extension hangs off its unlock (Explosion Size and Explosion Damage off Explosion; Arcs, Static, Capacitor and Lightning Damage off Chain Lightning; Shards, Magazine and Frag Damage off Frag; Kindling and Burn Damage off Burn; Crit Damage off Crit; Combo Window and Combo Damage off Combo; Splitter Health and Splitter Split off Splitter; Fault Lines off Fracture). `tests/cases/contracts.gd` lists the pairs, and undo keeps them so, because what hangs off a node has to be undone first. `src/hub/web.tscn` is the source.
- **Editable in Godot:** the web is laid out in its own scene, which sets where each node sits and which nodes it connects to. Each upgrade is its own resource file (see [architecture.md](../architecture.md#stats)), which sets:
  - its category, cost and growth (and its keys, on a key option)
  - its maximum rank, how many copies its node holds
  - its effect: the stat it changes and how much each copy adds
- **Removed upgrades are refunded.** A save that owns copies of an upgrade whose file is gone gets their coins back at the old prices in `Progress.GONE`; the ball build adds every one of the 35 it cuts (see "What is cut"), and Proc Damage, built and then cut by 098, each with its old prices. An upgrade that turned into another (the Booster into Ball Speed, say) counts as removed: its copies are refunded, not carried over. A web node that no longer exists is dropped, and an upgrade left owning more copies than its node holds is refunded the extra at today's prices; a key option's first copy refunds no coins, since its keys come back by themselves.

## Categories

| Category | What it does | Upgrades |
|---|---|---|
| **Damage** | What a hit does, and what there is to hit | Damage, Damage %, Crit, Crit Damage, Combo, Combo Window, Combo Damage, Fracture, Fault Lines, Arena Size |
| **Speed** | How often it hits | Ball Speed, Multiball, Splitter, Splitter Health, Splitter Split, Return Lane, Boss Rush |
| **Procs** | What sets off more damage | Explosion, Explosion Size, Explosion Damage, Chain Lightning, Static, Capacitor, Arcs, Lightning Damage, Frag, Magazine, Shards, Frag Damage, Burn, Kindling, Burn Damage |
| **Survival** | Holding the field | Paddle Speed (the seed), Paddle Size, Regen, Recovery, Shield, Shove |

Procs nodes are blue, as their effects are on the field. Speed is lemon and Survival green, as 077's mockup drew them; Damage, which it drew in the player's old cyan, is coral (093; [palette.md](../palette.md#meanings)).

## Speed

The ball and the paddle both start slow, and upgrades speed them up. The ball's speed is constant during play, the same for every ball, except that the Return Lane caps it on its way in and Boss Rush raises a ball's with each of its hits on the boss, for the rest of the round (see [physics.md](physics.md#ball)). The advance has its own speed per level, and only Shove pushes it back.

## Mechanics by level

**The goal.** Each level introduces a few mechanics on purpose, and holds few extensions of them. Later levels mix extensions of earlier mechanics in with their own new ones. Every level's mechanics are listed here explicitly.

- A mechanic belongs to the level whose rounds pay for its unlock's first copy. A key option belongs to the level where the player can first buy it: the one after the level whose boss kill pays the key.
- Only prices put a mechanic on a level. A player who farms an earlier level can buy ahead. Where a mechanic needs a hard gate, a key provides it.

**The plan.** *Italic* marks a base mechanic, in play from the first round. The level is where 072's model of an average player (it buys the cheapest copy on offer after each round, and moves on at its first win) buys the first copy. Extensions of a mechanic can land on any level from its own on, and their prices set which.

| Level | Mechanic | Category | Upgrades (first price) |
|---|---|---|---|
| 1 | *Paddle* | Survival | Paddle Speed (the seed, 5), Paddle Size (30); Regen (300) and Recovery (800) from level 2 |
| 1 | *Damage* | Damage | Damage (8); Damage % (400) from level 2 |
| 1 | Combo | Damage | Combo (15); Combo Window (600) from level 2, Combo Damage (100,000) on level 3 |
| 1 | *Ball speed* | Speed | Ball Speed (20) |
| 1 | Crit | Damage | Crit (60); Crit Damage (2,500) from level 2 |
| 1 | Explosion | Procs | Explosion (80); Explosion Damage (500) from level 2, Explosion Size (30,000) on level 3 |
| 2 | Return Lane | Speed | Return Lane (500) |
| 2 | Boss Rush | Speed | Boss Rush (1,500) |
| 2 | Multiball | Speed | Multiball (800) |
| 2, key | Chain Lightning | Procs | Chain Lightning (1 key); Static (2,000), Lightning Damage (2,000), Capacitor (3,000) from level 2, Arcs (40,000) on level 3 |
| 2 | Shove | Survival | Shove (2,000) |
| 2 | Fracture | Damage | Fracture (1,500); Fault Lines (20,000) on level 3 |
| 2 | Arena Size | Damage | Arena Size (1,000) |
| 3 | Shield | Survival | Shield (3,000) |
| 3, key | Frag | Procs | Frag (3 keys), Frag Damage (20,000), Magazine (30,000), Shards (40,000) |
| 3 | Splitter | Speed | Splitter (25,000), Splitter Health (30,000), Splitter Split (60,000) |
| 3 | Burn | Procs | Burn (60,000), Burn Damage (40,000), Kindling (50,000) |

- **Level 1** introduces Combo, Crit and Explosion on top of the paddle and the ball's damage and speed: more than the goal's few, accepted for now, since each is one cheap node and the first proc comes early.
- **Level 2** introduces six mechanics, Fracture and Arena Size among them, and its key option, Chain Lightning, with its static, and extends damage, the combo, Crit and Explosion.
- **Level 3** introduces three mechanics and its key option, Frag, and holds the late extensions: Explosion Size, Arcs, Combo Damage, and Frag's and Burn's own. Burn Damage (40,000) is cheaper than Burn (60,000) but hangs off it, so it comes after.

**Phases.** Each level has three phases, the stages in [design.md](../design.md#progression) (almost unbeatable, beatable with skill, easy), each given as what is owned when it starts. `src/debug/phases.gd` (`Phases`) lists them; the Admin panel's presets and `bot phases` read it. Its table is the bot's campaign's purchases (cheapest first, as 072's model buys), cut where its stages table ends each stage: stage 1 is what its average player owns on a level's first round, stage 2 what it owns when its good player first clears 10% of tries, stage 3 when its clumsy one first clears half. In the campaign of ticket 095, level 3's stages never end (even maxed, its good player clears 5%), so its stages 2 and 3 there are picked by hand from its first rounds' purchases. Fracture and Fault Lines (116) and Arena Size (114) came after that campaign and are in no phase yet; the next cut places them.

## The list

A price is the first price times the growth for every copy owned, rounded to a whole coin. A key option's first copy costs keys, and its coin ladder starts on its second. The copies and prices are first values from 072's model; the owner rebalances them after playing.

| Upgrade | Category | Each copy | Copies | Growth | Prices |
|---|---|---|---|---|---|
| Damage | Damage | +1 damage a hit | 10 | ×2.2 | 8, 18, 39, 85, 187, 412, 907, 1,995, 4,390, 9,658 |
| Damage % | Damage | +25% damage | 7 | ×2.8 | 400, 1,120, 3,136, 8,781, 24,586, 68,841, 192,756 |
| Crit | Damage | +5% chance a hit crits, for double damage | 6 | ×3 | 60, 180, 540, 1,620, 4,860, 14,580 |
| Crit Damage | Damage | A crit does +50% damage more | 4 | ×4 | 2,500, 10,000, 40,000, 160,000 |
| Combo | Damage | Turns combos on | 1 |  | 15 |
| Combo Window | Damage | The combo's window is 1 s longer | 2 | ×20 | 600, 12,000 |
| Combo Damage | Damage | Damage grows by 10% of the combo's multiplier above ×1 | 2 | ×3 | 100,000, 300,000 |
| Fracture | Damage | +4% chance a brick is a Fracture brick: it breaks into two halves that pay again | 4 | ×3 | 1,500, 4,500, 13,500, 40,500 |
| Fault Lines | Damage | A Fracture brick's halves break in two again | 1 |  | 20,000 |
| Arena Size | Damage | +4 rows of arena: every column holds more bricks | 3 | ×5 | 1,000, 5,000, 25,000 |
| Ball Speed | Speed | +10% ball speed | 8 | ×2.4 | 20, 48, 115, 276, 664, 1,593, 3,822, 9,173 |
| Multiball | Speed | One more ball in the opening volley | 3 | ×5.5 | 800, 4,400, 24,200 |
| Splitter | Speed | +2% chance a brick is a splitter: a ball that hits it splits in two (8 balls at most) | 3 | ×4 | 25,000, 100,000, 400,000 |
| Splitter Health | Speed | A splitter takes 1 more hit to break | 2 | ×4 | 30,000, 120,000 |
| Splitter Split | Speed | A broken splitter leaves 2 small ones in its place | 1 |  | 60,000 |
| Return Lane | Speed | A ball coming back by the paddle slows to ×1, ×0.75 or ×0.5 of base speed | 3 | ×8 | 500, 4,000, 32,000 |
| Boss Rush | Speed | Each boss hit speeds the ball up 2% for the round, to ×1.5 | 3 | ×4 | 1,500, 6,000, 24,000 |
| Explosion | Procs | +0.75% chance a brick is explosive: it blasts the bricks around it when it breaks | 3 | ×3.4 | 80, 272, 925 |
| Explosion Size | Procs | Blasts reach 2 grid squares further | 2 | ×5 | 30,000, 150,000 |
| Explosion Damage | Procs | Blasts do +25% of the hit's damage | 4 | ×4 | 500, 2,000, 8,000, 32,000 |
| Chain Lightning | Procs | +2% chance a ball's hit arcs to 3 more bricks; away from the paddle, its static charge raises the chance | 3 | ×3.2 | 1 key, 1,000, 3,200 |
| Static | Procs | Static charge grows 2% a second faster | 3 | ×4 | 2,000, 8,000, 32,000 |
| Capacitor | Procs | Static charge holds 10% more | 3 | ×4 | 3,000, 12,000, 48,000 |
| Arcs | Procs | Lightning jumps 2 bricks further | 2 | ×5 | 40,000, 200,000 |
| Lightning Damage | Procs | Lightning does +25% of the hit's damage | 4 | ×4 | 2,000, 8,000, 32,000, 128,000 |
| Frag | Procs | The paddle loads the ball with a charge: its next brick hit throws 3 shards | 1 |  | 3 keys |
| Magazine | Procs | The paddle loads one charge more | 3 | ×3 | 30,000, 90,000, 270,000 |
| Shards | Procs | A frag throws 2 shards more | 2 | ×4 | 40,000, 160,000 |
| Frag Damage | Procs | Shards do +25% of the hit's damage | 3 | ×4 | 20,000, 80,000, 320,000 |
| Burn | Procs | While the combo runs high, a ball's hit sets the brick burning; a burning brick that breaks spreads it | 1 |  | 60,000 |
| Kindling | Procs | Burn starts 2 combo steps sooner | 2 | ×3 | 50,000, 150,000 |
| Burn Damage | Procs | Burns do +25% of the hit's damage | 3 | ×3 | 40,000, 120,000, 360,000 |
| Paddle Speed | Survival | +100% paddle speed | 2 | ×20 | 5, 100 |
| Paddle Size | Survival | +40% paddle length | 5 | ×4 | 30, 120, 480, 1,920, 7,680 |
| Regen | Survival | A shrunk paddle grows back 2% of its length a second faster | 2 | ×4 | 300, 1,200 |
| Recovery | Survival | A shrunk paddle starts growing back 1 s sooner | 2 | ×5 | 800, 4,000 |
| Shield | Survival | One more layer behind the paddle that sends back a ball it missed, then grows back | 3 | ×5 | 3,000, 15,000, 75,000 |
| Shove | Survival | +2% chance a brick is a shove brick: it pushes the field back a column when it breaks | 3 | ×5 | 2,000, 10,000, 50,000 |

- That is 38 upgrades on 38 nodes, 119 copies, 4,627,997 coins and 4 keys in all. What each does in play is in [bricks.md](bricks.md) (damage, procs, splitters, Shove, Fracture), [levels.md](levels.md#arena-size) (Arena Size) and [physics.md](physics.md) (Ball Speed, the Return Lane, Boss Rush, Multiball, the Shield, the paddle and its HP, which Regen and Recovery grow back faster).
- **What 072's model gives** (arithmetic, not measured): its page, drawn with Overkill and Echo still in, ends stage 1 at 2, 7 and 9 rounds from each level's first (goals 2, 4 and 6) and stage 2 at 5, 10 and 14 (goals 6, 10 and 16), so stage 1 runs long on levels 2 and 3, accepted for now. Run on the list before 098's triggers (25 upgrades, Proc Damage and Cascade in), its average player first wins level 1 on round 3, level 2 on round 11 and level 3 on round 21, and the first round of a new level pays more than a win on the old one (569 against 328, and 11,457 against 6,486).
- **The base values** are in `data/balance.tres`: the paddle moves 600 units a second and is 96 long, and a shrunk one grows back 2% of its full length a second from 3 s after its last crossing, the ball moves 500 units a second and deals 1 damage. A unit is a screen pixel on a 16-row level at zoom 1.
- **The text on the card** is the upgrade's `text`: what one copy does. It names no number that tuning may change beyond the copy's own amount. Under it, the card shows the upgrade's total now and with the next copy (see "Upgrade screen").

## What is cut

Of the 41 upgrades before the ball build, 6 stay (Paddle Speed, Paddle Size, Combo, Combo Window, Spare Ball, Multiball), and 35 go with the mechanics they belong to:

- **The special bricks and their placement:** Booster, Booster Speed, Splitter, Splitter Health, Splitter Spread, Knockback Brick, Knockback Distance, Knockback Freeze, Cannon, Cannon Pierce, Booster Shot, Black Hole, Black Hole Speed, Wormhole, Gold Brick and Tough Brick, with the Bumper and the Refresh block left in the code and the placeable kinds.
- **The powers, their drops and the queue:** Power Brick, Zap, Zap Range, Zap Damage, Blast, Blast Size, Blast Damage, Shockwave, Valve, Valve Duration, Valve Kick, Volley and Multiply.
- **The skill tools:** Combo Reach, Rear Paddle, Guide, Guide Bounces, Catch and Pierce.
- **Spare Ball,** one of the 6 that stayed, was cut later (111): losing the last ball ends the round.

Eleven of them live on as ten new upgrades with new rules: the Booster as Ball Speed, the Splitter as Split (which 104 replaced with the Splitter again, as a brick a plain one has a chance to be), the Knockback as Shove, Zap, Zap Range and Zap Damage as Chain Lightning, Arcs and Lightning Damage, Blast, Blast Size and Blast Damage as Explosion, Explosion Size and Explosion Damage, the Valve and Valve Duration as the Shield. Overkill (from Pierce) and Echo were drawn in 072 and scrapped; Proc Damage (built) and Cascade (not) were cut by 098, when each proc got its own trigger and damage upgrade. Storm, an arc that splits at each jump, could be a later upgrade.

## Upgrade screen

The screen is mockup 049's round 6 (`plan/mockups/r/049-6-upgrade-web-back.html`), with 077's nodes and card (`plan/mockups-ball/r/077-1-upgrade-web.html`, gallery #m077-1). Sizes and colours are in [art.md](../art.md#upgrade-screen).

```
┌─────────────────────────────────────────────────┐
│ ◄                            ⚷ 1   ● 142  PLAY  │
├─────────────────────────────────────────────────┤
│                                                 │
│     [■]───[■]───[■] ┌─ Explosion ────── 272 ● ┐ │
│      │           │  │ 1%  ►  2%               │ │
│     [■]         [▤] │ +1% chance a brick is   │ │
│      │              │ explosive: it blasts …  │ │
│     [■]───[□]       └─────────────────────────┘ │
│                 (web view, pan/zoom)            │
└─────────────────────────────────────────────────┘
```

- **The top bar** holds the back button (to the main menu, as Esc does), the keys and the coins, and PLAY at its right end.
- **The web view** takes the whole width under the top bar (1232 × 608 at (24, 88)). Its tiles are 72 px and icon-only, on a 104 px pitch (a 52 px grid step), with a key node's frame 9 px out. Nothing on the web is text: no labels, no KEY, no hints, no count of copies.
- **A node with copies** fills from the bottom with its category's dim by the share of its copies owned; full, it has the owned look.
- **The card** shows the upgrade's name, the next copy's price at the end of its row (coins, or the keys on a key option's first copy, none once maxed; amber when it can be bought now), then a value row: the upgrade's total now in secondary text, a pixel arrow in the category's colour and the total with the next copy in primary text (Damage 5 → 6, Explosion 0.75% → 1.5%, Return Lane ×1 → ×0.75, Shield 0 → 1). Maxed, it shows only the total; Combo, Frag and Burn, on switches, have no value row. It shows no count of copies. Then the upgrade's text. Its top edge is in the category's colour. It shows while the pointer is on a node; after a key is pressed on the web (an arrow, Enter, Backspace) it follows the selection instead, until the pointer moves on a node again. It sits 12 px right of the node (past the key frame on a key node), flips to the left where the view's right edge is too near, and stays 4 px inside the view top to bottom. It takes no clicks, so the nodes under it can still be pointed at.
- **Buying.** A click on a node buys its next copy and a right click undoes its last, each counting only if the pointer stays within 4 px of the press (more is a pan); Enter or Space buys on the selected node and Backspace or Delete undoes. A click on a maxed node does nothing; on a preview, or one the coins or keys don't cover, it plays the can't-afford cue. On touch a tap buys at once; a first tap that only shows the card waits for a touch build.
- **The level dialog**, opened by PLAY: one picture per level, then BACK and PLAY. A click picks a level and a double click plays it; PLAY plays the picked one, with the focus on it when the dialog opens; BACK, Esc and a click on the dim close it. The arrows and Tab stay in the dialog. A locked level's picture shows at 30% under a padlock and can't be picked or focused; a won one has a tick. The hub plays the bed of the level picked, and a newly unlocked level is picked.

## Open questions

- **The balance.** Every price, the brick HP, the boss numbers and the stages are 072's arithmetic, not measured. Ticket 096 measures them with the bot, and the owner rebalances after playing.
- **The coin formula.** Each point of HP taken off a level brick pays 1 coin, times the combo's multiplier, plus the boss's lump sum, flat (see [overview.md](overview.md#coins)). The costs above move with it.
- **Combo numbers.** The window length, how it shrinks, and the multiplier. The values now, in `data/balance.tres`: the window is 2.4 s, and Combo Window adds 1 s; the multiplier is 1 + ⌊count ÷ 5⌋, counting hits on level bricks (a break is one, and a proc's hit is one), so it steps at 5, 10, 15 and so on; each step of the multiplier cuts the window to 0.8 of what it was, down to 0.1 s. Procs make long combos easy; nothing has measured how long.
- **Undo is one copy at a time.** Taking back an early choice costs a walk back, node by node. Nobody has tried whether players want more than that.
