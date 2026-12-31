---
id: 441
title: Build 439's upgrade changes
status: done
kind: build
parent: 439
---

## Original ask
> I have a few upgrade changes:
> - Before arena size, an upgrade which increases ball damage by a percentage value for every N bricks destroyed. Not sure what the exact balance is.
> - Replace boss damage 2 with boss damage (flat) per N bricks destroyed.
> - Replace boss damage 4 with a percent damage increase per second in round.
> - Shift boss damage 2 to boss damage 3 and remove boss damage 3 & 4
> - Add an upgrade one possition above shield which increases damage by a percent for each shield currently active.

> Update the new boss damage 2 to increase by %1000 each rank.
>
> The rest is correct, Mark as ready and get it started.

## Intent
- 439's Intent, built in the game: two new upgrades (brick-count damage as Arena Size's gate; Shield damage above the Shield) and the Boss Damage tiers reshuffled (II: +1,000% boss damage a rank for every N bricks destroyed; III: today's Boss Damage II; IV: a percentage damage increase each second of the round; today's III and IV gone).

## Done when
- The web has the two new nodes where 439 places them, and the Boss Damage II to IV nodes do what 439 says; today's Boss Damage III and IV effects are gone from the game.
- Each new effect shows in play and in the damage-by-source numbers where the others do, and has a check in the tests.
- A save that owned ranks of a removed or changed upgrade loads with no error (refunded or carried over, as the save's refund rules do for a changed upgrade).
- docs/design/upgrades.md (the list, the counts, "The web's layout"), bricks.md where damage is described, and CLAUDE.md's upgrade count are updated.
- `tests/run.sh test` passes; `tests/run.sh bot check` passes.

## Decided
- 439's, the owner's numbers included: the new Boss Damage II is +1,000% a rank.

## Your call
- Every other number: the percentages, N, max ranks, prices and resource, as placeholders that sit sensibly beside their neighbours' (296's prices); list them in Notes for the owner's balance pass ("Not sure what the exact balance is").
- Whether the per-second and per-N-bricks damages count every hit (procs included); they reset each round.
- The new upgrades' names, icons (each mechanic's glyph, per upgrades.md) and categories.
- The slots: the new gate between Bounty and Arena Size, and the Shield node in the slot above the Shield, moving neighbours only if they must.

## Pointers
- `plan/439-upgrade-changes.md` — the group.
- `data/upgrades/*.tres`, `src/content/upgrade.gd` — the upgrades' resource files.
- `src/hub/web.tscn` — the web.
- `src/sim/` — where damage is worked out (Boss Damage, Combo Damage and the conditional damages are the nearest models).
- `docs/design/upgrades.md`, `docs/design/bricks.md`, `docs/design/overview.md` (the save's refund rules).

## Feedback

## Notes
- Built: Rampage (`rampage`, new gate at (0,-8) between Bounty and Arena Size), Bulwark (`bulwark`, at (-14,-2) off the Shield), Boss Damage II's node now `boss_rampage` (+1,000% boss damage a rank per 100 bricks broken), III's node the old `boss_damage_2` (+100%, retitled Boss Damage III, copies carried over, price raised to III's 2,100,000), IV's node (renamed Overtime) `overtime`. Old Boss Damage III/IV files removed and added to `Progress.GONE` at their prices, so a save's copies are refunded. 99 upgrades on 99 nodes. `phases.json`: Rampage inserted before each path's first Arena Size (cuts shifted), so the presets still buy through the web; a `bot presets` rerun should recut them.
- Placeholders for the owner's pass (all coins, Damage category, ×1.4): Rampage +1% damage a rank per 10 bricks (`rampage_bricks`), 40 ranks, 3,000; Boss Damage II +1,000% per 100 bricks (`boss_rampage_bricks`), 30 ranks, 210,000 (the slot's old price); Overtime +2% a second, 30 ranks, 44,000,000 (IV's price); Bulwark +10% a layer up, 30 ranks, 40,000.
- Decided: Rampage, Overtime and Bulwark are conditional extras of a ball's hit (as Execute/Opener/Deep Strike), so procs carry them through their base and each is tallied apart (EXTRAS); the cannon's shot, from ball_damage(), does not get them, as it gets no Execute. Boss Damage II applies to any hit on the boss, procs included, like Boss Damage, tallied as `boss_rampage`. Bricks counted are Tally.broken (level bricks), seconds are the round's clock; both start at 0 each round. Overtime hits every brick, not just the boss (the owner's "a percent damage increase per second").
- Icons: Rampage combo+hit, Bulwark shield+hit, Overtime damage+clock, Boss Damage II damage+hp.
- Verified: `tests/run.sh test` passes (new checks in rules.gd for the four effects and their tallies, state.gd for the GONE refund and carried copies), `bot check` passes. Not seen in a real round by eye; the bot reports them by source through Round.EXTRAS.
