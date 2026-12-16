---
id: 128
title: The explosive brick at 1×1, 2×2 and 4×4, and its cluster blast
status: done
kind: build
blocked_by: [125]
cleanup: simplify
---

## Original ask
> Create another mockup for making the explosive brick 1x1 with upgrades to make it 2x2 and another to 4x4. Also an upgrade which breaks it into sub bricks that spread out through other bricks then explode (smaller explosion).

(The mockup is 125; its Feedback holds the answers quoted below.)

## Intent
Build what 125's mockup settled: the explosive brick becomes a 1×1 square, two upgrades grow it to 2×2 and then 4×4, and a bigger one throws smaller explosive fragments that blast where they land.

## Done when
- An explosive brick is 1×1 squares; one upgrade makes them 2×2 and a second 4×4, and its red is unchanged.
- It sits in the plain bricks by cutting its squares out of them, leaving the rest as shorter plain bricks.
- A 1×1 blasts small with no fragments; a 2×2 blasts medium and throws 4 explosive 1×1 fragments that each blast small where they land; a 4×4 blasts large and throws 4 explosive 2×2 fragments, each of which goes off as a 2×2 does, 1×1 fragments and all.
- Fragments fly 0.5 s through the other bricks to a semi-random spot nearby, anywhere, then go off.
- A fragment's blast sets off explosive bricks it reaches, and fragments that land on the boss hurt it once each.
- An explosive brick's HP scales with its size.
- Explosion Size still makes every blast reach further, as its own upgrade.
- A rules test covers each size's blasts and fragments, the HP and the cut; `tests/run.sh shots level` shows the sizes; the docs say it (`docs/design/bricks.md`, `docs/design/upgrades.md`, `docs/art.md`); `tests/run.sh test`, `boot` and `bot check` pass.

## Decided
From 125's Feedback:
- 1×1 "a small explosion with no fragments"; 2×2 "a medium explosion with 4 1x1 explosive brick spreading out like the existing fragments but sized 1x1 with 1x1 explosions on landing"; 4×4 "explode into 4 2x2 bricks to do a 2x2 explosion (including 1x1 fragments from the 2x2 explosion)".
- Reach: "Highest reach", round 2's highest set: 64, 128 and 256 units from the centre for 1×1, 2×2 and 4×4 (so a 1×1 has today's reach).
- The 4×4 blasts itself as well ("2. Yes.").
- Fragments: "semi random for distance / location. Land anywhere. 0.5s fly."
- Two upgrades, 2×2 then 4×4, each growing the brick and adding a level of fragments ("4. yes"); no separate fragment upgrade.
- "Cut bricks".
- Fragments set off other explosive bricks, and fragments landing on the boss hurt it once each ("5. Yes yes").
- "HP scale with size."
- Explosion Size: "This is a separate upgrade that makes all the explosions bigger."

## Your call
- The two upgrades' names, prices and places on the web; how the 2×2 and 4×4 sit where they don't fit (the pattern's edge, a gap); how HP scales (by area is the mockup's suggestion); how far "nearby" is for fragments.
- What happens to explosive bricks' existing roll chance and to the explosion contract in `tests/cases/contracts.gd`.

## Pointers
- `plan/125-explosive-brick-sizes-mockup.md` (Feedback and Notes), `plan/mockups-ball/r/125-2-explosive-cascade.html`.
- `plan/099-explosive-bricks.md`, `plan/116-breaking-brick.md` (Notes: how bricks were cut into pieces).
- `src/sim/round.gd`, `src/sim/brick.gd`, `src/sim/board.gd`; `data/upgrades/`; `src/level/fx/fx.gd`.
- `docs/design/bricks.md` ("Procs", "Chains"), `docs/palette.md`.

## Feedback

## Notes
- Built: a rolled explosive brick is cut (`Round._cuts`/`_cut`) out of its brick and the plain bricks of its row toward the paddle: one `Brick` (`size` 1, 2, 4 from `stats.explosive_grow`), the first piece of each cell it covers, the rest of each cell shorter plain pieces; HP by area (a quarter of a brick's a square), so the field's HP is unchanged. Going off (`_detonate`) is `explode()` at its centre reaching 64, 128, 256 (`Round.reach_of`: +64 a size step, plus Explosion Size's +32s), then `Round.fragments` of half its size that land 0.5 s later through the chain. Arena draws it whole, Fx draws fragments in flight (red square, 1 unit background rim, no trail). Rules test `_explosives`; shots `play_explosives` and `play_explosives_go` (level 3); docs bricks.md ("Explosive bricks"), upgrades.md, art.md, architecture.md, design.md, CLAUDE.md (41 upgrades, 122 copies).
- My calls: Cluster (6,000, level 2) and Payload (60,000, level 3, off Cluster), Procs, right of Explosion at (2, -6) and (4, -6), icons the blast with a pair and three-bar badge. Where a 2 × 2 or 4 × 4 does not fit on plain bricks (gap, edge, special or already cut) it shrinks to the biggest that does. Fragments land 36 to 64 units out times half the thrower's size, 90° apart with 20° jitter, clamped to the grid, so a cascade stays inside its thrower's blast. The roll chance is divided by the size squared, so the red share of the field stays the same and the blasts-die-out contract holds at every size (now checked per size, and that fragments land inside: worst 0.95, 0.49, 0.19 on Checkerboard).
- Side effects: a proc's hit on a cell takes its explosive piece first (as a Vault's core), so a blast over a 4 × 4 hits it once per cell (4 hits, for 4 bricks' HP). Painted `explosive` bricks (tests) stay whole 1 × 4 and blast as before. Not seen by the user: the sizes, fragments and icons in the game. Skipped: a 4 × 4's break debris is magenta (its cells' colour), and hits on an explosive piece flash magenta; Phases do not include Cluster or Payload yet.
