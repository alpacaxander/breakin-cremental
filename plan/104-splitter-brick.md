---
id: 104
title: The splitter brick replaces Split
status: running
kind: build
parent: 078
blocked_by: [091]
cleanup: simplify
---

## Original ask
> Lets revive the splitter brick as a percent chance to replace a standard brick with a blue splitter brick. Replace 'split' with this splitter brick. List some possible upgrades to the splitter brick.

> Splitter, Splitter Health (this needs a special health mechanic where it only takes 1 damage per hit regardless of upgrades / damage), splitter split (splitter brick when broken breaks into 2 small splitter bricks).
>
> Make the ticket and mark as ready.

## Intent
Split, a chance on any hit to split the ball, goes. In its place the splitter brick comes back: a blue brick that a plain brick has a chance to be, which splits a ball that hits it. Three upgrades: Splitter (the chance), Splitter Health (more hits before it breaks, so one splitter splits more balls) and Splitter Split (a broken splitter breaks into 2 small splitter bricks).

## Done when
- Plain bricks have a chance per Splitter copy to be a blue splitter brick, and a ball that hits one splits, as `docs/` says.
- A splitter takes exactly 1 damage per hit, whatever the hit's damage, crit, Combo Damage or upgrades; Splitter Health adds to the hits it takes to break.
- With Splitter Split, a broken splitter leaves 2 small splitter bricks in its place.
- Split is gone from the docs and the code (its file and node, if any), and the three upgrades are on the web.
- `docs/design/bricks.md`, `docs/design/upgrades.md`, `docs/design/physics.md` ("Split"), `docs/palette.md` and `docs/art.md` say this, with the upgrade count right everywhere it is stated.
- The standing rules in 078 hold.

## Decided
- See 078.
- The splitter brick is blue, and replaces Split.
- Its upgrades are Splitter, Splitter Health and Splitter Split.
- A splitter takes 1 damage per hit, regardless of upgrades or damage.
- Splitter Split: a broken splitter breaks into 2 small splitter bricks.

## Your call
- How a splitter spawns. Suggested: as explosive bricks do (099), rolled as each brick is made, and never both explosive and a splitter.
- How the split goes. Suggested: the cut Splitter's rule (the new ball carries on the way the ball came in, out of the far side; the near side, mirrored, if the far side is blocked); a splitter a proc breaks lets one ball out of its centre; the copy starts with no static charge and no Frag charges; 8 balls at most.
- Whether a proc's hit splits or only dents it, and what a splitter pays in coins, given its HP counts hits.
- A small splitter's size and its hits (suggested: half height, 1 × 2 grid squares, 1 hit), and whether it splits again when broken (suggested: no, so the chain ends).
- The numbers: chance, hits per Splitter Health copy, costs, as a best guess the user rebalances later.
- How it looks, within `docs/art.md`'s rules and blue's meaning in `docs/palette.md`. List it under Notes as a look the user has not seen.

## Pointers
- `git show 2108f51:docs/design/bricks.md`: the cut Splitter's rules (the "Splitter" row).
- `src/sim/round.gd`: the explosive brick from 099, a model for a brick kind rolled by chance.
- `docs/design/bricks.md` ("Other chances"), `docs/design/physics.md` ("Split").

## Feedback

## Notes
