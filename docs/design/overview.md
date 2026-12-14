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
- **The end of the demo:** once, after the first Summary on a save that has cleared the last level (the Summary of that clear, unless the save was won before the screen existed), whichever way the player leaves it (Retry, Upgrades, back or Esc) opens a screen in its place: the demo is over, thank you, a wishlist link first and a feedback link second (each hidden while its link is empty), and that the save goes on. Keep Playing, back or Esc go to Upgrades. It counts as shown in the save's hint counts, so a reset brings it back.
- **Going back:** a back button, or Esc, goes one step back: from Settings to the main menu, from Upgrades to the main menu, and from a level's Summary to Upgrades. During Play, Esc pauses instead, as do the pause button at the top bar's left and the window losing focus: a panel offers Resume, Retry and Upgrades, and a round left that way pays nothing, which a line on the panel says. The pause panel's Upgrades is the way from a round to the hub. Nothing is lost by leaving, because purchases are saved as they happen.

## Save data

There is one save slot. It holds:

- the coin balance
- the rank of each upgrade, and which web nodes were bought (an owned node can be undone for a refund)
- the highest level unlocked. Clearing the last level counts one past it, which is how the save knows the game is won
- how many times each onboarding hint has shown (see [design.md](../design.md#onboarding)), so a hint shows only so often in a save's life, and whether the end of the demo has shown (`demo_end`, with them)

Nothing else about a level in progress is saved. The keys are not saved: they are counted from the levels cleared and the key upgrades owned. Settings are stored separately from the save slot. An older file's `layouts` (from when items were placed) is ignored on load and dropped at the next save.

**Saves across tweaks.** The numbers and the web will change after release, and a save from an older build still loads. The save has a version, and an older file is upgraded step by step; a file that cannot be read, or one from a newer build, is set aside (renamed `.bad`) and the game starts fresh. What a player bought that the game no longer has is dropped and refunded as coins, as the version 1 upgrade does:

- a web node renamed or removed: its name is dropped and its copy of the upgrade refunded at today's price. A key node refunds no coins: its keys come back by themselves, since keys are counted from the nodes owned;
- an upgrade removed: its copies are refunded at the prices it had, which the developer adds to a table in the code (`Progress.GONE`) when removing it;
- an upgrade's top rank lowered: the copies above it are refunded at today's prices.

A price that changes refunds nothing: what was bought stays bought. After a refund the player buys again where the web now has it.

## Level phases

```
     ┌──────────────────── Retry (new seed) ────────────────────┐
     ▼                                                          │
┌─────────┐  boss dies / a brick crosses the loss line /      ┌┴────────┐
│  PLAY   ├──────────────────────────────────────────────────►│ SUMMARY │──► Upgrades
└─────────┘  last ball lost                                   └─────────┘
```

| Phase | What happens |
|---|---|
| **Play** | The round is built (the level, its moat and boss, and its special bricks; see [levels.md](levels.md#building-a-level)) on a new seed and starts at once. The ball rests on the paddle's face, its aim swaying, and nothing but the paddle moves (mouse or keys) until a click or Space launches it; then the field advances. The round keeps a tally of the hits, the bricks broken by type and the combos. It ends as below. |
| **Summary** | Shows the tally (bricks broken by type, hits that broke nothing, the boss's lump sum as a Boss row, combos), the coins it pays and the balance they go into (the balance is the main figure and counts up by the round's gain), and whether the boss died: a short round shows the boss's HP left over a bar; a clear says "Boss defeated" or the level it unlocked. Two buttons: Retry starts a new round on the same level at once, on a new seed, and Upgrades returns to the hub. After a clear, Next takes Retry's place and opens the next level's round; the last level's clear keeps Retry. Whenever Retry would come first and a node of the web can be bought, Upgrades comes first instead and is the selected one, so Space or Enter goes to spend the coins. Until the save owns a bought node (one bought and undone no longer counts), a Summary that can buy a node offers only Upgrades, with no Retry or Next, so a player new to the genre learns the loop; back and Esc still go to Upgrades. For the same reason a level's first clear, which pays keys that only key nodes take, offers only Upgrades too, every time; the hub visit after it pulses the key nodes the keys can buy (once per first clear). |

- **Win:** the boss dies. That clears the level, unlocks the next one, and a level's first clear pays its keys (1, 3 and 5 for levels 1 to 3; see [upgrades.md](upgrades.md#rules)). A board with no boss (the bot's and the tests' own) clears when every level brick is broken.
- **Lose:** a level brick, the boss included, crosses the loss line ([levels.md](levels.md#the-advance)), or the last ball is lost.
- **Ball loss:** with several balls, only losing the last one ends the round. These keep it going: a ball waiting on the paddle, a ball caught (Catch), a ball held in a Black Hole, a special brick waiting to go off ([bricks.md](bricks.md#chains)), and a Multiball volley with balls still to come (see [physics.md](physics.md#ball)). A power in the queue, a drop still falling, a falling Cannon and a shot do not.
- **Spare Ball:** when the last ball is lost and a Spare Ball is left (one per copy of the upgrade), a new ball is held on the paddle as at the start of the round instead: the field, the clock and the combo wait for its launch, which brings Multiball's volley again.
- **The Valve:** while a Valve stands on the loss line, no ball moving left gets past it, so none can be lost (one already between the line and the paddle as it goes up still can).
- **Special bricks are placed again on every round**, including a retry.

## Coins

- Coins are calculated from the round's tally: the hits on bricks, the number and type of bricks broken, the combos and the boss's lump sum.
- Every round pays, won or lost: the tally pays out however the round ends.
- The HUD's coin counter is the balance: the save's as the round starts, rising during Play as the round's coins come in, and ending on the balance the round leaves. A round left from the pause panel pays nothing, and a Retry from there puts the counter back to the balance. With the Combo upgrade it leaves a running combo's coins out until the combo ends, then shows them arriving (the cash-out, [combo-effects.md](../combo-effects.md), G2), and it holds the boss's lump sum back until that has flown to it. This is display only: the round's coins and the Summary are as before. A combo still running when the round ends is cashed out too, and the Summary opens once its coins (and after a kill, the boss's keys and lump sum) have landed; the round is paid at its end all the same.
- The formula is not decided yet. Until then, every hit on a level brick scores 1 point (1 coin), whether or not it breaks it, and the hit that breaks a special brick scores its worth instead: a gold brick counts as 20. So a 1 HP brick scores 1 and a 2 HP brick 2. Every such hit grows the combo and restarts its window, as a break does. A combo multiplies every point scored while it runs by the multiplier the combo reached, so a hit that raises the multiplier raises it for the whole combo.
- **The boss's lump sum:** killing the boss pays its level's `boss_pay` in points (40, 1,600 and 18,000), once, flat: never multiplied by the combo. Its killing hit scores 1 point as a hit, as any.
- Besides the lump sum there are no end-of-round bonuses: the round pays its hits, its bricks, its combos and its boss, nothing more.

## Replaying levels

You can replay any level you have unlocked. Later levels hold more bricks and their bosses pay more, so they happen to pay more coins; there is no other payout curve.
