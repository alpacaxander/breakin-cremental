---
id: 048
title: Mockup of HP shown as a growing hole in bricks and the boss
status: running
kind: explore
parent: 046
---

## Original ask
> 4. Might want some rework to hp in general to a system where the HP is represented by a hole in the brick / boss that grows to the boundry as the entity loses hp.

(4 was about showing the boss's HP.)

## Intent
Today a brick's HP is its colour. The user is considering a new way to show HP for every brick and for the boss: a hole in the middle that grows outward as it loses HP, reaching the edge as it breaks. The mockup shows how that looks on plain bricks, special bricks and the boss, so the user can decide whether to adopt it.

## Done when
- A round in the mockups artifact shows bricks at full, part and near-zero HP with the hole, and the boss (a big square, 8 × 4 cells at the start) the same, on a slice of the arena at the game's look.
- It shows how the hole grows as hits land (animated or as steps), in a few variants.
- Notes say what colour then means, what each variant does, and the questions for the user.

## Decided
- HP shows as a hole in the brick or boss that grows to its boundary as it loses HP. This is for every brick and the boss.

## Your call
- The hole's shape and growth (by area or by width, smooth or stepped per HP), whether it shows the backdrop or a dark fill, and how it reads at a brick's size (16 × 64 cell drawn at 14 × 62).
- What colour shows once it no longer shows HP (kind, toughness, nothing), and how special bricks keep their look.
- What a hit looks like on it.

## Pointers
- `docs/design/redesign.md` — the boss and the special bricks.
- `docs/art.md` — "Level screen" (bricks, HP steps) and "Effects" (hits and breaks).
- `docs/palette.md` — the HP steps and special brick colours.
- `src/level/arena.gd`, `src/kinds/kind.gd` — how bricks and their HP are drawn now.
