---
id: 113
title: More bricks a round, the field upgrades
status: draft
kind: group
---

## Original ask
> I want to theory craft some new upgrades relating to pacing. This game has shifted more toward the incremental roguelite path which typically has upgrades that produce more opportunities to get resources in a round. In this game that would look like more bricks on the screen to destroy. This genre is capable of doing this because while you are scaling how many enemies there are you are also scaling how capable you are at destroying them.

> I have two ideas for this:
> - Upgrades that increase the size of the play area which in turn will mean more enemies spawn in that area. We can call it arena size.
> - New enemy type that is unlocked with upgrades and increased spawn chance with upgrades. I am not sure what it would be called or what it would look like. It should have the same color as the normal brick but be visualy identifyable. But it would break apart when hit into smaller bricks and sub bricks would also pay when broken. Thus increasing the density of bricks.
>
> A third mostly unrelated idea:
> - Another upgrade for a new enemy type which give a third resource matching the color with this type when destroyed and does not contribute to the normal combo system. This enemy would be a different color and could be the 'idea 2' above which breaks apart in which case it would have the same color but the shape of the 'idea 2' bricks.

> Create implementation tickets for all of these and mockup tickets for 2 & 3 which the implementation depends on.

## Intent
Upgrades that give a round more to break, so income grows as the build does, as in incremental roguelites: the field gets bigger and denser while the ball gets better at clearing it. Three pieces: Arena Size (a bigger play area, so more bricks), a magenta brick that breaks into smaller bricks that pay too (more density), and a brick of its own colour that pays a third resource outside the combo. The second and third get a mockup first; their builds follow the user's picks.

## Done when
- Every child is done.

## Decided
- Arena Size, the breaking brick and the third-resource brick are each brought in by upgrades.
- The breaking brick and the third-resource brick are mocked up before they are built.

## Standing rules for every child
- **Docs are the spec.** Write the mechanic into `docs/` (design/levels.md, design/bricks.md, design/upgrades.md, palette.md, art.md as it touches them) in the same commit as the code, with the upgrade count right everywhere it is stated (CLAUDE.md too).
- **Leave it working.** Each commit keeps `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` passing, the Admin panel working and the upgrade web connected.
- Numbers (chances, copies, prices) are best guesses the user rebalances after playing; keep them in the upgrade files and `data/balance.tres`.
- Follow `docs/architecture.md` (rules in `src/sim/`, no nodes) and CLAUDE.md's conventions.
- In Notes, list any look the user has not seen in the game.

## Pointers
- The chat's suggestions (not decided by the user, offered to the implementers as options): a fifth web category for these upgrades; Sweep, Deep Field and Rush were also floated and are not part of this group.
