# Overview

A horizontal Breakout game with roguelite progression. Each level is a short timed run that earns coins. Coins buy permanent upgrades.

See also: [levels.md](levels.md), [physics.md](physics.md), [placeables.md](placeables.md), [upgrades.md](upgrades.md).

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
                        │                  │ setup → play → summ.│ │
                        │                  │   ▲           retry │ │
                        │                  │   └───────────────┘ │ │
                        │                  └─────────────────────┘ │
                        └──────────────────────────────────────────┘
```

- **Main menu:** Play, Settings, Exit, and Wishlist and Feedback, each shown only once its link is set (`src/ui/links.gd`). Play opens the Setup of the highest level unlocked (the last level once every level is cleared); going back from there reaches Upgrades.
- **Settings:** the CRT filter toggle, the "reduce flashing" toggle, a fullscreen toggle (off by default; Alt+Enter on any screen does the same), volume sliders for music and sound, "Mute in background" (on by default: no sound while the window is out of focus), the credits, and Reset save, which asks first and leaves a fresh save.
- **Play scene:** you switch between two modes:
  - **Upgrades:** spend coins in the upgrade web, then choose an unlocked level to play.
  - **Level:** a single run, made up of the three phases below. From the Summary you either retry the level or return to Upgrades.
- **The end of the demo:** once, after the first Summary on a save that has cleared the last level (the Summary of that clear, unless the save was won before the screen existed), whichever way the player leaves it (Retry, Upgrades, back or Esc) opens a screen in its place: the demo is over, thank you, a wishlist link first and a feedback link second (each hidden while its link is empty), and that the save goes on. Keep Playing, back or Esc go to Upgrades. It counts as shown in the save's hint counts, so a reset brings it back.
- **Going back:** a back button, or Esc, goes one step back: from Settings to the main menu, from Upgrades to the main menu, and from a level's Setup or Summary to Upgrades. During Play, Esc pauses instead, as does the window losing focus: a panel offers Resume, Retry and Upgrades, and a round left that way pays nothing, which a line on the panel says. Nothing is lost by leaving, because purchases and layouts are saved as they happen.

## Save data

There is one save slot. It holds:

- the coin balance
- the rank of each upgrade, and which web nodes were bought (an owned node can be undone for a refund)
- the highest level unlocked. Clearing the last level counts one past it, which is how the save knows the game is won
- each level's placed layout (see [placeables.md](placeables.md#rules))
- how many times each onboarding hint has shown (see [design.md](../design.md#onboarding)), so a hint shows only so often in a save's life, and whether the end of the demo has shown (`demo_end`, with them)

Nothing else about a level in progress is saved. The keys are not saved: they are counted from the levels cleared and the key upgrades owned. Settings are stored separately from the save slot.

**Saves across tweaks.** The numbers and the web will change after release, and a save from an older build still loads. The save has a version, and an older file is upgraded step by step; a file that cannot be read, or one from a newer build, is set aside (renamed `.bad`) and the game starts fresh. What a player bought that the game no longer has is dropped and refunded as coins, as the version 1 upgrade does:

- a web node renamed or removed: its name is dropped and its copy of the upgrade refunded at today's price. A key node refunds no coins: its keys come back by themselves, since keys are counted from the nodes owned;
- an upgrade removed: its copies are refunded at the prices it had, which the developer adds to a table in the code (`Progress.GONE`) when removing it;
- an upgrade's top rank lowered: the copies above it are refunded at today's prices.

A price that changes refunds nothing: what was bought stays bought. After a refund the player buys again where the web now has it.

## Level phases

```
     ┌───────────────────────── Retry ──────────────────────────┐
     ▼                                                          │
┌─────────┐  start   ┌──────────────┐  timer ends / last ball   ┌┴────────┐
│  SETUP  ├─────────►│  PLAY (20 s) ├──────────────────────────►│ SUMMARY │──► Upgrades
└─────────┘          └──────────────┘  lost / all bricks broken └─────────┘
```

| Phase | What happens |
|---|---|
| **Setup** | The timer is stopped. The level's saved layout is already on the board, and you place, move or remove any unlocked placeables. Brick upgrades have already swapped some bricks for special bricks. The ball waits 8 bricks to the right of the paddle, at the arena's vertical centre, and stays there until Start; the keys move the paddle. Press Start to begin. |
| **Play** | The timer runs: 20 s base, extended by Arena upgrades and hourglass bricks. The round keeps a tally of the bricks broken, by type, and of the combos reached. The run ends when the timer reaches 0, when the last ball is lost with no charge held, no drop still falling and none of the opening volley still to come, or when every brick is broken. |
| **Summary** | Shows the tally (bricks broken by type, hits that broke nothing, combos), the coins it pays and the balance they go into (the balance is the main figure and counts up by the round's gain), and whether the level was cleared. Two buttons: Retry goes back to Setup on the same level, and Upgrades returns to the hub. After a clear, Next takes Retry's place and opens the next level's Setup; the last level's clear keeps Retry. Whenever Retry would come first and a node of the web can be bought, Upgrades comes first instead and is the selected one, so Space or Enter goes to spend the coins. Until the save owns a bought node (one bought and undone no longer counts), a Summary that can buy a node offers only Upgrades, with no Retry or Next, so a player new to the genre learns the loop; back and Esc still go to Upgrades. For the same reason a level's first clear, which pays keys that only key nodes take, offers only Upgrades too, every time; the hub visit after it pulses the key nodes the keys can buy (once per first clear). |

- **Ball loss** ends the run immediately and goes to Summary. With several balls, only losing the last one ends the run. A held charge counts as a ball: it waits on the paddle, so losing the last ball in play leaves the charge to fire and the run goes on. So does a Power Brick's drop still on its way to the paddle, since it may yet be caught, and a Multiball volley with balls still to come (see [physics.md](physics.md#ball)).
- **A clear** is a round whose score reaches the level's target (set per level, in [levels.md](levels.md)), however the round ends. It unlocks the next level, and a level's first clear pays its keys (1, 2 and 5 for levels 1 to 3; see [upgrades.md](upgrades.md#rules)). The score is the coins' points (see "Coins"): the hits and bricks and the combos. Reaching the target does not end the round. The HUD shows the score against the target.
- **Breaking every level brick** ends the round. It is not a clear by itself unless the score has reached the target. Bricks the player placed don't count.
- **Special bricks are rolled again on every attempt**, including a retry.

## Coins

- Coins are calculated from the round's tally: the hits on bricks, the number and type of bricks broken, and the combos.
- The tally pays out however the run ends, so a lost ball or a timeout still pays for everything broken so far.
- The HUD's coin counter is the balance: the save's in Setup, rising during Play as the round's coins come in, and ending on the balance the round leaves. A round left from the pause panel pays nothing, and a Retry puts the counter back to the balance. With the Combo upgrade it leaves a running combo's coins out until the combo ends, then shows them arriving (the cash-out, [combo-effects.md](../combo-effects.md), G2). This is display only: the round's coins, the Summary and the score are as before. A combo still running when the round ends is cashed out too, and the Summary opens once its coins have landed, about 1.65 s after the end; the round is paid at its end all the same.
- Bricks the player placed pay nothing. The Summary leaves them and the other placeables out: it lists only what paid.
- The formula is not decided yet. Until then, every hit on a level brick scores 1 point (1 coin), whether or not it breaks it, and the hit that breaks a special brick scores its worth instead: a gold brick counts as 20. So a 1 HP brick scores 1 and a 2 HP brick 2. Every such hit grows the combo and restarts its window, as a break does; a hit on a placed brick grows it only when it breaks it, and a hit on a block that never breaks (Refresh) never does. A combo multiplies every point scored while it runs by the multiplier the combo reached, so a hit that raises the multiplier raises it for the whole combo.
- There are no end-of-round bonuses: the round pays its hits, its bricks and its combos, nothing more.

## Replaying levels

You can replay any level you have unlocked. Later levels hold more bricks, so they happen to pay more coins; there is no other payout curve.
