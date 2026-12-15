---
id: 089
title: Cascade, procs that roll procs
status: ready
kind: build
parent: 078
blocked_by: [092]
---

## Original ask
> Ways to multiply damage with explosions and chain reactions of sorts

## Intent
Cascade, 072's late upgrade where one proc's hits can roll the other procs, so one hit can set off a screen-clearing chain, each step 0.15 s after the last.

## Done when
- Cascade works as `docs/` says and is on the web.
- A round with every proc and Cascade owned runs without a runaway (a chain ends, and the round's speed holds).
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- Any cap a runaway chain needs, as a `# ponytail:` ceiling.

## Pointers
- `plan/mockups-ball/r/072-1-upgrade-list.html`: Cascade.
- `src/sim/round.gd`: the proc roll from 085.

## Feedback

## Notes
