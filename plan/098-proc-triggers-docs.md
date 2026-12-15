---
id: 098
title: Write the procs' own triggers into the docs
status: running
kind: build
parent: 078
blocked_by: [087]
---

## Original ask
> To add some variability to these designs I want to organize:
> - explosions into explosive brick spawn chance
> - chain lightning into a low proc chance but with some upgrades that make it more common the longer the ball hasn't touched the paddle ie static charge.
> - Burn to trigger while the combo is past a certain level
> - Frag:
>   a. Rework to fire frags a split second after hitting the brick that triggers the proc
>   b. Trigger once after hitting the paddle.
>   c. Upgrades for shards. Upgrades for number of triggers after hitting paddle (so if there are 3 triggers then the proc will happen with the next 3 bricks after hitting the paddle.
>
> All of these should have their own seperate damage upgrades.

> Defaults are good, write the tickets and mark them as ready.

## Intent
Each proc gets its own trigger instead of the same chance on a hit, so builds play differently: Explosion comes from explosive bricks on the field, Chain Lightning from a static charge that builds while the ball is away from the paddle, Burn from a high combo, and Frag from charges the paddle refills. Each proc gets its own damage upgrade. This ticket writes that into `docs/`, the spec the build tickets after it follow.

## Done when
- `docs/design/bricks.md`, `docs/design/upgrades.md` (the list, costs and mechanics by level), `docs/design/levels.md`, `docs/design/physics.md` where it touches the paddle, `docs/design.md`, `docs/art.md`, `docs/palette.md` and CLAUDE.md describe the procs as 078's "Proc triggers" decides.
- Proc Damage and Cascade are gone from every doc, and the upgrade count is right everywhere it is stated.
- Each new upgrade has a cost, growth, max rank and effect, a best guess the user rebalances later.

## Decided
- See 078, "Proc triggers".

## Your call
- The numbers: spawn chance, static charge's base, growth and cap, the combo threshold, Frag's charges, and each damage upgrade.
- Whether Burn's threshold reads the combo's count or its multiplier, and whether a proc's hit sets a brick burning above it.
- How an explosive brick looks (a hue in `docs/palette.md` with its one meaning), and whether a ball's static charge or Frag's charges show on screen. List these under Notes as looks the user has not seen.

## Pointers
- `docs/design/bricks.md` ("Procs", "Chains"), `docs/design/upgrades.md`, `docs/palette.md`.
- `plan/mockups-ball/r/072-1-upgrade-list.html`: the model the numbers came from.

## Feedback

## Notes
