# Overview

A horizontal Breakout game with roguelite progression. Each level is a short round against a field that advances toward the paddle, ending in a boss; every round earns coins. Coins buy permanent upgrades.

See also: [levels.md](levels.md), [physics.md](physics.md), [bricks.md](bricks.md), [upgrades.md](upgrades.md).

## Flow

```
┌──────────────┐        ┌──────────────────────────────────────────┐
│  MAIN MENU   │        │               PLAY SCENE                 │
│              │  Play  │                      latest unlocked     │
│  > Play  ────┼───────►├──────────────────────────────────┐       │
│    Settings  │◄───────┼───┬──────────┐  pick unlocked    │       │
│    Exit      │  back  │   │ UPGRADES ├──────────────┐    │       │
│              │        │   │  (hub)   │◄─────────┐   ▼    ▼       │
└──────────────┘        │   └──────────┘   ┌──────┴──────────────┐ │
                        │                  │ LEVEL               │ │
                        │                  │ play → summary      │ │
                        │                  │   ▲           retry │ │
                        │                  │   └───────────────┘ │ │
                        │                  └─────────────────────┘ │
                        └──────────────────────────────────────────┘
```

- **Main menu:** Play, Settings, Exit, and Wishlist and Feedback, each shown only once its link is set (`src/ui/links.gd`). Play opens the highest level unlocked (the last level once every level is cleared) straight into its round.
- **Settings:** the CRT filter toggle, the "reduce flashing" toggle, a fullscreen toggle (off by default; Alt+Enter on any screen does the same), volume sliders for music and sound, "Mute in background" (on by default: no sound while the window is out of focus), the credits, and Reset save, which asks first and leaves a fresh save.
- **Play scene:** you switch between two modes:
  - **Upgrades:** spend coins in the upgrade web, then choose an unlocked level to play.
  - **Level:** a round, made up of the two phases below. From the Summary you either retry the level or return to Upgrades.
- **The end of the demo:** once, after the first Summary on a save that has cleared the last level (the Summary of that clear, unless the save was won before the screen existed), whichever way the player leaves it (Retry, Upgrades, back or Esc) opens a screen in its place: the demo is over, thank you, a wishlist link first and a feedback link second (each hidden while its link is empty) and Keep Playing. Keep Playing, back or Esc go to Upgrades. It counts as shown in the save's hint counts, so a reset brings it back.
- **Going back:** a back button, or Esc, goes one step back: from Settings to the main menu, from Upgrades to the main menu, and from a level's Summary to Upgrades. During Play, Esc pauses instead, as do the pause button at the top bar's left and the window losing focus: a panel offers Resume, Retry and Upgrades, and a round left that way pays nothing, which a line on the panel says. The pause panel's Upgrades is the way from a round to the hub. Nothing is lost by leaving, because purchases are saved as they happen.

## Save data

There is one save slot. It holds:

- the coin balance, and the gold balance (the Vaults' cores', [bricks.md](bricks.md#vaults)); a save from before gold holds none
- the rank of each upgrade (each upgrade is one node of the web, which holds all its copies, so the ranks also say which nodes are owned; an owned copy can be undone for a refund)
- the highest level unlocked. Clearing the last level counts one past it, which is how the save knows the game is won
- how many times each onboarding hint has shown (see [design.md](../design.md#onboarding)), so a hint shows only so often in a save's life, and whether the end of the demo has shown (`demo_end`, with them)

Nothing else about a level in progress is saved. The keys are not saved: they are counted from the levels cleared and the key upgrades owned. Settings are stored separately from the save slot.

**Saves across tweaks.** The numbers and the web will change after release, and a save from an older build still loads. The save has a version, and an older file is upgraded step by step; a file that cannot be read, or one from a newer build, is set aside (renamed `.bad`) and the game starts fresh. What a player bought that the game no longer has is dropped and refunded as coins, as the version 1 upgrade does:

- a web node removed: its upgrade has every copy refunded at today's prices. A node renamed keeps its copies, since they are its upgrade's ranks. A key node refunds no coins: its keys come back by themselves, since keys are counted from the nodes owned;
- an upgrade removed: its copies are refunded at the prices it had, which the developer adds to a table in the code (`Progress.GONE`) when removing it. One that turned into another (the Booster into Ball Speed, say) counts as removed: its copies are refunded, not carried over;
- an upgrade's top rank lowered: the copies above it are refunded at today's prices.
- an upgrade moved from one resource to another (Arena Size from coins to gold in version 4, and back to coins with the pacing's list; Arcs, Splitter Split, Payload and Shards to gold; a key node's coin copies past its first): an older save's copies of it are dropped and refunded in what they were bought with, at the prices they had (`Progress.REGOLD` today; 142 extends it).

A gold upgrade's copies dropped or lowered by the rules above are refunded in gold.

A price that changes refunds nothing: what was bought stays bought. After a refund the player buys again where the web now has it.

## Level phases

```
     ┌──────────────────── Retry (new seed) ────────────────────┐
     ▼                                                          │
┌─────────┐  boss dies / the boss crosses the loss line /     ┌┴────────┐
│  PLAY   ├──────────────────────────────────────────────────►│ SUMMARY │──► Upgrades
└─────────┘  last ball lost                                   └─────────┘
```

| Phase | What happens |
|---|---|
| **Play** | The round is built (the level with each brick's HP, its moat and its boss; see [levels.md](levels.md#building-a-level)) on a new seed and starts at once. The ball rests on the paddle's face, its aim swaying, and nothing but the paddle moves (mouse or keys) until a click or Space launches it; then the field advances. The round keeps a tally of the bricks broken, the HP taken off level bricks and the combos. It ends as below. |
| **Summary** | Shows the tally (the bricks broken and what the HP taken paid, the gold the Vaults paid, the boss's lump sum as a Boss row, combos), the coins it pays and the balance they go into (the balance is the main figure and counts up by the round's gain), and whether the boss died: a short round shows the boss's HP left over a bar; a clear says LEVEL CLEARED. Two buttons: Retry starts a new round on the same level at once, on a new seed, and Upgrades returns to the hub. After a clear, Next takes Retry's place and opens the next level's round; the last level's clear keeps Retry. Whenever Retry would come first and a node of the web can be bought, Upgrades comes first instead and is the selected one, so Space or Enter goes to spend the coins. Until the save owns a bought node (one bought and undone no longer counts), a Summary that can buy a node offers only Upgrades, with no Retry or Next, so a player new to the genre learns the loop; back and Esc still go to Upgrades. For the same reason a level's first clear, which pays keys that only key nodes take, offers only Upgrades too, every time; the hub visit after it pulses the key nodes the keys can buy (once per first clear). |

- **Win:** the boss dies. That clears the level, unlocks the next one, and a level's first clear pays its key: 1 a level *(planned, 142; today 1, 3 and 5 for levels 1 to 3)*; see [upgrades.md](upgrades.md#rules). A board with no boss (the bot's and the tests' own) clears when every level brick is broken.
- **Lose:** the boss crosses the loss line ([levels.md](levels.md#the-advance)), or the last ball is lost. A level brick that crosses it does not end the round by itself: it breaks, paying nothing, and takes its share of the paddle, whose length is its HP, growing back after a pause ([physics.md](physics.md#paddle)). *(Planned, 135.)* The paddle can shrink to nothing: then it catches no ball, so the bricks win by taking the paddle, and the ball is lost unless the Shield sends it back. This is how a round ends early in a level's phase 1 ([design.md](../design.md#progression)).
- **Ball loss:** with several balls, only losing the last one ends the round. These keep it going: a ball waiting on the paddle, a chain still to land (an arc with jumps left, a shard in flight, a burning brick, a proc waiting its 0.15 s; [bricks.md](bricks.md#chains)), and a Multiball volley with balls still to come (see [physics.md](physics.md#ball)).
- **The Shield:** while a layer stands behind the paddle, a ball the paddle misses bounces off it instead of being lost ([physics.md](physics.md#the-shield)).

## Coins

- Coins are calculated from the round's tally: the HP taken off level bricks, the combos and the boss's lump sum.
- Every round pays, won or lost: the tally pays out however the round ends.
- The HUD's coin counter is the balance: the save's as the round starts, rising during Play as the round's coins come in, and ending on the balance the round leaves. A round left from the pause panel pays nothing, and a Retry from there puts the counter back to the balance. With the Combo upgrade it leaves a running combo's coins out until the combo ends, then shows them arriving (the cash-out, [art.md](../art.md#level-screen)), and it holds the boss's lump sum back until that has flown to it. This is display only: the round's coins and the Summary are as before. A combo still running when the round ends is cashed out too, and the Summary opens once its coins (and after a kill, the boss's keys and lump sum) have landed; the round is paid at its end all the same.
- **Coins follow HP.** Every point of HP a hit takes off a level brick, a proc's hit included, pays 1 coin, never more than the HP the brick had left, so a brick pays its HP once, however it broke. Fractions add up, and the round's coins are rounded down. Every hit grows the combo and restarts its window, as a break does. A combo multiplies every coin it pays by the multiplier the combo reached, so a hit that raises the multiplier raises it for the whole combo. HP taken off the boss pays nothing, nor HP taken off the bricks it throws ([levels.md](levels.md#the-boss)), though their hits grow the combo.
- **The boss's lump sum:** killing the boss pays its level's `boss_pay` in coins ([levels.md](levels.md#the-boss)), once, flat: never multiplied by the combo.
- Besides the lump sum there are no end-of-round bonuses: the round pays its HP taken, its combos and its boss, nothing more.
- **Gold** is the third resource, paid only by a Vault's core: 1 gold a core, never multiplied, outside the coins and the combo ([bricks.md](bricks.md#vaults)). Every round pays its gold too, however it ends, and a round left from the pause panel pays none.

## Replaying levels

You can replay any level you have unlocked. Later levels' bricks have more HP and their bosses pay more, so they happen to pay more coins; there is no other payout curve.
