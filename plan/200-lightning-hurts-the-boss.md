---
id: 200
title: Chain Lightning that hurts the boss
status: running
kind: build
blocked_by: [198]
---

## Original ask
> Use suggested, mark as ready

The suggestion, from 196's finding: Explosion and Chain Lightning are brick-clearers while Frag and Burn also hurt the boss, so every proc personality is slower than cheapest and best value. "Closing that gap would take a rule change, such as lightning that arcs to the boss, not a number." The planner suggested a ticket for "lightning that can hurt the boss".

## Intent
Chain Lightning gets a rule change that lets it do real damage to the boss, so a lightning build doesn't stall on a level's boss phases while farming bricks well. Today an arc jumps to a random brick in reach, the boss only if one of its cells is within reach, and strikes each target once.

## Done when
- A rule change makes lightning hurt the boss meaningfully; `docs/design/bricks.md` ("Procs", Chain Lightning) and `docs/design/upgrades.md` describe it.
- In `tests/run.sh bot procs`, chain lightning first's boss phases (phase 2 to clear) on levels 2 and 3 are shorter than they are since 198 (phase 2 to clear: L2 rounds 37 to 48, L3 55 to 60), lightning's share of boss damage is in the Notes before and after, and the four proc personalities stay within 196's band (clears ±20% of their mean; since 198 last clears run 54 to 61) or the Notes say how far out.
- `tests/run.sh test` passes.

## Decided
- A rule change to Chain Lightning, not only numbers.

## Your call
- The rule: e.g. arcs prefer the boss when it is in reach, an arc can strike the boss more than once, a jump's reach to the boss is longer, or an arc that reaches the boss ends on it with a bigger hit.
- Any number retuned alongside it to stay in the band.

## Pointers
- `docs/design/bricks.md` ("Procs": Chain Lightning, proc damage), `src/sim/round.gd` (the arc), `data/upgrades/chain_lightning.tres`, `arcs.tres`, `lightning_damage.tres`.
- `plan/195-proc-personalities-run.md`, `plan/196-procs-roughly-equal.md` (Notes: the band and the numbers), `plan/198-bot-personalities-band-and-gates.md`.

## Feedback

## Notes
