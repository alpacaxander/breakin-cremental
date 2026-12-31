---
id: 439
title: Upgrade changes: brick-count damage, new Boss Damage tiers, Shield damage
status: ready
kind: group
---

## Original ask
> I have a few upgrade changes:
> - Before arena size, an upgrade which increases ball damage by a percentage value for every N bricks destroyed. Not sure what the exact balance is.
> - Replace boss damage 2 with boss damage (flat) per N bricks destroyed.
> - Replace boss damage 4 with a percent damage increase per second in round.
> - Shift boss damage 2 to boss damage 3 and remove boss damage 3 & 4
> - Add an upgrade one possition above shield which increases damage by a percent for each shield currently active.
>
> Give me a mockup of the upgrade tree with a few different ways to denote what resource unlocks the upgrade.

## Intent
- A new upgrade, before Arena Size in the web: the ball's damage grows by a percentage for every N bricks destroyed in the round. *(assumed: it becomes Arena Size's gate, between Bounty and Arena Size.)* Its numbers are to be found.
- The Boss Damage tiers change *(assumed reading of the three lines together)*:
  - Boss Damage II's node: boss damage, flat, for every N bricks destroyed, +1,000% a rank *(the owner: "Update the new boss damage 2 to increase by %1000 each rank"; assumed: each rank adds +1,000% boss damage for every N bricks, added, not multiplied)*.
  - Boss Damage III's node: today's Boss Damage II (+100% damage to the boss), moved there.
  - Boss Damage IV's node: a percentage damage increase for every second of the round.
  - Today's Boss Damage III and IV are gone.
- A new upgrade one slot above the Shield in the web: damage grows by a percentage for each Shield layer currently up. *(assumed: it hangs off the Shield.)*
- Built by 441 (the upgrades) once the owner said "The rest is correct, Mark as ready and get it started"; 440 is a separate look at how a node shows its resource.

## Decided
- The five changes above (the owner), with the readings marked assumed confirmed: "The rest is correct". The new Boss Damage II: +1,000% a rank.

## Still to settle (before any build ticket)
- Every new upgrade's numbers: the percentage, N, max rank, price and resource ("Not sure what the exact balance is").
- Whether the per-second and per-N-bricks damages apply to every hit (procs included) and reset each round.
- How a node shows which resource buys it (440).

## Feedback

## Notes
