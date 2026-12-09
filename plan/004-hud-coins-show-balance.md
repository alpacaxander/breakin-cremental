---
id: 004
title: The level HUD's and the Summary's main coin counters show the balance
status: done
kind: build
---

## Original ask
> Next item is that coins are only really showing the coins of the current level which is inconsistent with this genre. Each round you are adding to your total and it should show as such. The summary should show how much you made this round but the primary coin totals should be your total total, not the round total.

> The summary should show the balance as well. It can show the total gained this round but the primary coin indicator on the summary should show the total balance as well.

## Intent
In the level screen, the HUD's COINS counter shows only the round's coins (0 in Setup), and the balance is only shown on the upgrade screen. In this genre the main counter is your running total, and each round adds to it. The HUD's counter should show the balance, rising during Play as the round's coins come in. The Summary's main coin figure should also be the balance, while it can still show what this round made.

## Done when
- In Setup, the HUD's coin counter shows the save's balance, not 0.
- During Play it shows the balance plus the round's coins so far, rising as they come. With the Combo upgrade, the cash-out still holds back a running combo's coins and lands them on this counter.
- After the round, the balance the HUD reached matches the upgrade screen's balance.
- The Summary's main coin figure is the balance after the round's pay. It can still show what this round gained, as a secondary figure.
- `docs/art.md` (the HUD's **Coins** line) and `docs/design/overview.md` (the HUD line under Coins, and the Summary row) describe the new counters.

## Decided
- The HUD's main coin counter is the player's total.
- The Summary's main coin figure is also the total balance. The round's gain may show there too, but not as the main figure.

## Your call
- How a round left from the pause panel (which pays nothing) looks on the counter, so it never shows coins the save didn't get.
- How the Summary shows the round's gain beside the balance (for example the balance counting up by the round's coins).
- Whether the counters' label changes from COINS.

## Pointers
- `src/level/hud.gd` — the coin counter (`_coins`, set from `round.coins`) and the cash-out.
- `src/level/summary.gd` — the Summary's COINS total (`_coins`), which counts up the round's coins today.
- `src/level/level.gd` — where the round is paid as it ends.
- `src/autoload/progress.gd` — the balance and `coins_changed`.
- `docs/art.md` — the HUD's **Coins** line under "Level screen".
- `docs/design/overview.md` — "The HUD shows the round's coins during Play", and the Summary row of the phase table.
- `tests/shots/` — the HUD and Summary screenshots; re-take any that show the counters.

## Feedback

## Notes
- `LevelHud` keeps `_base`, the balance read when a new round is shown, and its counter is `_base + round.coins - held()`: Setup shows the balance, Play adds the round's coins (the cash-out still holds a running combo's), and the end lands on the balance the hub shows, since the pay at the end doesn't move `_base`.
- Pause panel: a dropped round's coins showed during Play, but its Retry builds a new round, so the counter falls straight back to the balance (no pulse); its Upgrades leaves the screen. Nothing unpaid is ever shown after the round.
- Summary: COINS tag, then "+<round's coins>" in the 36 px Number style (`Gain`), then the balance in 68 px gold counting up from the pre-round balance by the gain. Label stays COINS on both.
- Tests: level.gd checks Setup, the end, the Summary and the pause Retry against the balance; play_level.gd checks the rows sum to the gain and the main figure is the balance. Full suite ran before the last play_level fix (only that check failed); level and play_level re-run green. Shots `level` and `hud` re-taken and looked at.
