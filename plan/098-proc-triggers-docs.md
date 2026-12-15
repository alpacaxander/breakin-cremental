---
id: 098
title: Write the procs' own triggers into the docs
status: done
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
- Wrote 078's "Proc triggers" into bricks.md ("Procs", "Chains"), upgrades.md (list, costs, mechanics by level, web pairs, what is cut), levels.md, physics.md (the paddle charges the ball), design.md, art.md, palette.md, redesign.md, architecture.md's procs paragraph and CLAUDE.md. Proc Damage and Cascade are gone (named only as cut); 31 upgrades, 103 copies, 4,002,047 coins. Docs only, so no tests run.
- Numbers: Explosion +1% a brick (3 copies), Explosion Size now one column (16 units) a copy, not a square (code has 64: 099 changes it), so with both maxed a blast reaches ~27 bricks on Checkerboard × 3% = 0.8 < 1 (the check 099 inherits, counted on each level's pattern; at a square a copy it would force under 1.4%). Chain Lightning +2% (3), static 2%/s to 10%, Static +2%/s (3), Capacitor +10% (3). Frag 1 copy, 1 charge, Magazine +1 (3), Shards 2 copies. Burn on from ×7, Kindling −2 steps (2). Each damage upgrade +25% of the hit (base 50%).
- Calls: Burn reads the multiplier (the big HUD number), and only a ball's hit sets a brick burning, as only a ball's hit rolls lightning or spends a Frag charge. A Split copy starts with no static and no Frag charge; a Shield bounce neither resets nor loads.
- Looks the user has not seen: an explosive brick is a lit blue brick (blue: good for the player, its blast's colour; no new hue); a charged ball sheds small blue squares, faster as it charges; Frag's charges don't show.
- Balance worry: at 1% a brick level 1 (60 bricks) sees about one explosive brick in two rounds with one copy, so the first proc may feel absent; 096 or the owner should look.
