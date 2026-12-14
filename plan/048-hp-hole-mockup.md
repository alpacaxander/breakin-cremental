---
id: 048
title: Mockup of HP shown as a growing hole in bricks and the boss
status: done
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

## Feedback
> HP as a hole option A looks good. Add a ticket to implement this system and mark it as ready.

Closed: ticket 050 builds variant A.

## Notes
Round 1 is in the mockups artifact: https://claude.ai/artifact/Cbgr6La6cFUgXMAs7rRxaR#m048-1 (file `plan/mockups/r/048-1-hp-hole.html`). The top is a live slice of a 16-row arena per variant (a ball on autopilot, broken bricks back after 3 s, a 48-HP boss back after 2 s; Pause, Speed ×3, Reset); below it, every HP step of a 4-HP plain, a tough, a 2-HP Splitter, 1-HP gold and power bricks, and the boss at 100/75/50/25/5%.

What I chose (Your call):
- **Variants:**
  - **A, even rim:** the hole is inset the same on every side and snaps to its new size per hit. On a 14 × 62 brick it opens as a slit down the middle and widens to a 1 px frame. The backdrop shows through. Colour is the kind.
  - **B, by area:** the hole keeps the brick's shape, its area is the share of HP lost, and it eases to each new size over 0.12 s. It is filled with the base colour `0e071b`. Colour is the brick's starting HP step (palette.md's steps, frozen at max HP), so toughness still shows; specials keep their kind's hue.
  - **C, a slot:** 2 px rails stay down both long sides and the hole lengthens from the middle toward both ends, so the two lit caps read like a bar. It snaps per hit and is filled with the kind's dim colour, so the brick keeps its whole shape. Colour is the kind.
- **The boss** follows its variant's rule (A a square hole, B a square hole by area, C a band between 2 px rails). It is deep violet `7d09ff` in all three.
- **Colour by kind (A, C):** plain magenta `ff6afe`, tough deep violet `7d09ff`, gold, Knockback green, power lemon and Splitter blue as now. For C's core I picked `3b1443` as the dim of deep violet; palette.md has none.
- **A hit:** the strip just lost lights toward the primary text colour (60%) and fades over 0.2 s, the brick still swells by 6 px for 0.15 s, and 6 chips fly off the hit face. Breaks are as now.
- 1-HP bricks never show a hole, because the first hit breaks them.

Questions:
1. Which variant, A, B or C, or a mix? For example, A's shape with C's dim core.
2. Colour by kind means a fresh 1-HP and a fresh 4-HP plain brick look the same until hit. Is that fine, or should colour show toughness (as in B)?
3. The boss's colour: deep violet like the tough brick, or a hue of its own (palette.md would need a meaning for it)?
4. For the boss, which matters more: smooth growth (B) or a hit you can see on a big HP pool? At hundreds of HP, one hit moves A's and C's edges by under a pixel.
