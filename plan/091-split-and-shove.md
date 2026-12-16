---
id: 091
title: Shove
status: done
kind: build
parent: 078
blocked_by: [090]
---

## Original ask
> 72: This is a great mockup which will be useful later as a reference to build off of. Use this default

> Lets revive the splitter brick as a percent chance to replace a standard brick with a blue splitter brick. Replace 'split' with this splitter brick.

## Intent
Shove, a cut special brick 072 keeps as a chance: a break has a chance to push the field back a column. 072's numbers. Split, which this ticket also built, is replaced by the splitter brick in 104.

## Done when
- Shove works as `docs/` says and is on the web.
- The standing rules in 078 hold.

## Decided
- See 078.
- Split is not built here; 104 replaces it.

## Your call
- Its look, within today's knockback effects.

## Pointers
- `plan/mockups-ball/r/072-1-upgrade-list.html`: Shove.
- `src/sim/round.gd` (KNOCKBACK, whatever 081 kept), `src/level/fx/fx.gd`.

## Feedback

## Notes
- Shove built: `data/upgrades/shove.tres` (072's numbers: +2%, 3 copies, 2,000 ×5) on stat `shove`; `Round.hit_brick` rolls it on each level brick's break (not the boss's) and queues a column of knockback for the step's end. Three web nodes off SpareBall3 at (9..13, -3); the hub's arrow test now goes SpareBall3 → Shove.
- `knock_back(columns, pause)` is gone: docs give Shove no pause (the beat keeps its time), so the roll adds to `_knock` directly; the rules test now drives it through Shove.
- Look (my call): the advance's own slide and land, as art.md says, plus the old Knockback Brick cue (`Sfx.KNOCKBACK_BRICK`) on a `shifted` with negative columns, per audio.md. Icon: the Knockback's chevrons-into-a-wall glyph with a plus badge.
- Checked: `tests/run.sh test`, `boot` and `bot check` pass. Not seen in motion.
