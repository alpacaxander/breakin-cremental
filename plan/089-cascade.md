---
id: 089
title: Cascade, procs that roll procs
status: cancelled
kind: build
parent: 078
blocked_by: [092]
---

## Original ask
> Ways to multiply damage with explosions and chain reactions of sorts

> 1. The cascade upgrades should look like: 
> - 1: Procs have a chance to trigger a single secondary proc. (secondary procs cannot trigger more procs)
> - 2. Procs have a chance to trigger more procs recursively.
>
> As a balance test we want proc chance to be low enough that the chaining is possible but doesn't go on forever. This should just be math checks. 

## Intent
Cascade, the late upgrade where procs set off more procs, each step 0.15 s after the last. Its first copy lets a proc's hit set off one more generation of procs, which set off nothing; its second makes it recursive, so a chain can run on. The proc chances should be low enough that chaining happens but a chain dies out, and that is checked by arithmetic, not by playing rounds.

## Done when
- With one copy, a proc's hit can roll procs, and the procs it sets off roll none.
- With two copies, every proc's hit can roll procs, however deep the chain.
- A test checks by arithmetic from the upgrade files, at every proc and Cascade maxed, that a recursive chain dies out: each proc sets off fewer than one proc on average *(assumed: that is the math check)*, and it fails if a rebalance pushes that to one or more.
- `docs/design/bricks.md` ("Chains") and `docs/design/upgrades.md` (Cascade's row) say this.
- Cascade is on the web, and the standing rules in 078 hold.

## Decided
- See 078.
- Copy 1: one secondary generation only. Copy 2: recursive.
- The balance check is arithmetic, not a measured run.

## Your call
- The chance a proc's hit rolls procs at each copy, within the arithmetic check.
- Any hard cap a runaway chain still needs, as a `# ponytail:` ceiling.

## Pointers
- `plan/mockups-ball/r/072-1-upgrade-list.html`: Cascade.
- `src/sim/round.gd`: the proc roll from 085.

## Feedback
> Defaults are good, write the tickets and mark them as ready.

Cancelled on 2026-12-15: the procs got their own triggers (078, "Proc triggers"), and the default the user accepted cuts Cascade. Its math check moved to 099.

## Notes
