---
id: 442
title: Every level 12 rows at one pace and length, grown to 32 by Arena Size and Arena Size II
status: done
kind: build
parent: 438
---

## Original ask
> Lets remove the scaling per level and add another level size upgrade to compensate. Set the max size to 32 rows.

> The speed (average) should be 1 column a second on the lowest arena size and scale up with the arena size as well as the length to match.

> Add the 75s as a constant level boss time to midline to the 438 plan.

> HP, boss, and patter are the only difficulty changes in later levels.
>
> Write out all the tickets and mark them as ready.

Asked, the owner picked: every level starts at 12 rows; Arena Size keeps its 4 ranks of +4, then a new tier (Arena Size II, like the other stat tiers) adds the rest.

## Intent
- Every level is 12 rows (45 columns), as level 1 is today. Levels differ only by HP, boss and pattern.
- Size comes only from upgrades: Arena Size's 4 ranks of +4 rows (to 28), then a new Arena Size II tier of +4 (to 32). 32 rows is the cap.
- The pace is rows ÷ 12 columns a second: 1 at 12 rows, scaling with the size.
- The length to the boss scales the same way, so on every level, at every size and every Brick Density rank, the boss's front reaches the arena's middle at 75 s.

## Done when
- Every `levels/level_<n>.tscn` plays at 12 rows on a fresh save. With Arena Size and Arena Size II owned, a level plays at 16 to 32 rows, never more.
- On every level, at 12 to 32 rows and every Brick Density rank, the field's average pace is rows ÷ 12 columns a second, and the boss's front reaches the middle at 75 s. This holds for every pattern but Blocks, which 444 rebuilds. `tests/cases/middle.gd` checks it in place of today's per-level times, and `tests/middle.json` goes or is rewritten to match.
- Arena Size II is in the web, after Arena Size, and adds +4 rows. Owning both gives 32 rows.
- Every level's boss still lays some of its level as it comes on at 12 rows, Checkerboard included. Today, at 12 rows, Checkerboard's whole level stands at the start.
- The docs say the same: levels.md's tables and rules, upgrades.md (the list, counts, layout), design.md and CLAUDE.md (rows, cap, upgrade count).
- `tests/run.sh test` and `tests/run.sh bot check` pass.

## Decided
- 12 rows for every level; Arena Size 4 ranks × +4; Arena Size II, one rank of +4, to 32; `Board.MAX_ROWS` is 32 (the owner, 438).
- Pace = rows ÷ 12 columns a second. The length scales with it, so the middle comes at 75 s on every level, size and density (the owner).
- HP, boss and pattern are the only things that change from level to level. Add no other per-level knob (the owner).
- Teeth, Locks and Blocks' new rules are 443 and 444, not this ticket.

## Your call
- Arena Size II's price, resource, key or not, and node in the web. Use placeholders that sit sensibly beside Arena Size and the other tiers, and list them in Notes for the owner's balance pass.
- How pace and length are set: derived in code from the rows, with the place's own fields removed, or kept per place but all equal. Also how 75 s is met exactly, whether by the length, a wait before the first cycle as 437's recorder did, or the boss's speed.
- Patterns painted taller than 12 rows: cut them, repaint them, or tile them. Keep each pattern reading as itself at 12 rows. Say what you did for each.
- Numbers that hang on size, such as Invaders' slowdowns at some sizes, the density cuts at 12 rows (Stairs is 19% at 12 against 33% from 20), and Checkerboard's laying. Make each pattern sensible from 12 to 32 rows and list what changed.
- Saves with Arena Size ranks: anything above the new cap clamps; keep the save loading cleanly.

## Pointers
- `plan/438-one-level-size.md` — the group, with every decision.
- `plan/437-levels-overview-page.md` — Notes, rounds 2 to 4: what changes at 12 rows, the flagged numbers, and how the times were measured.
- `levels/level_*.tscn`, `levels/level.gd`, `src/content/levels.gd` (`Levels.read`) — the places and how they are read.
- `src/sim/board.gd` (`MAX_ROWS`, `grow`, `pace`), `src/sim/laying/*.gd` — size, pace and the bosses' laying.
- `tests/cases/middle.gd`, `tests/middle.json` — the middle-time check.
- `data/upgrades/arena_size.tres`, `src/hub/web.tscn` — Arena Size and the web.
- `docs/design/levels.md`, `docs/design/upgrades.md`, `docs/design.md`, `CLAUDE.md`.

## Feedback

## Notes

- Places keep only pattern, HP, boss and keys; `Board.schedule` derives pace (each scene's cycle scaled to rows/12 cps) and length (the longest whose `Laying.reaches` fits 75 s), and `Round` puts the first cycle off by the rest, so the middle is 75.000 s at every size and rank (`tests/cases/middle.gd`; `tests/middle.json` gone). Taller patterns are cut to 12 rows by `Board.grow`, not repainted; saves need no migration, as `Board.grow` clamps at `MAX_ROWS` 32.
- Arena Size II: 1 rank, 10,000,000 coins (placeholder), Income, no key, node (2, -6) off Arena Size; 100 upgrades.
- Size-dependent fixes: a cycle is sorted min(0.4 s, half a cycle) ahead (`Round.notice`); Checkerboard's boss steps last with the frontmost pair (LevelMove PAIRS) and its rule picks its start, cuts moves to the cycle, and at 12 rows rank 0 withholds the last painted copy to lay; Stairs lays one period up front and faces each section at its real rearmost step; March and Scatter take a negative `first` / an owed step; Blocks' frames motif skips frames with no room.
- Teeth, Locks and Blocks' lays tests run at 28, 20 and 32 rows until 443/444 rebuild them (Teeth at 12 rows rank 4 lays nothing; Blocks at 32 rows comes on at 0.42, tolerance 0.1). Invaders' density at 12 rows is capped near 36% at ranks 2 to 4; docs still quote some 64-row figures.
