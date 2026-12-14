---
id: 058
title: Mockup of heavy hits on the boss
status: ready
kind: explore
parent: 046
---

## Original ask
> 'Make hits on it feel heavy.' I definitely need some kind of more heavy feedback.

("Make hits on it feel heavy" was Claude's suggestion: today the boss's hole grows "a pixel every few hits" (050), which is too quiet; a big HP bar, a damage number per hit and a small flinch were offered as examples.)

## Intent
A hit on the boss barely reads today. The mockup shows variants of much heavier feedback for a ball hitting the boss, so each hit feels like it lands and the player can tell the boss is going down.

## Done when
- A round in the mockups artifact shows ball hits on the boss, animated and repeatable, in a few variants labelled A, B, C.
- It shows hits early in the fight and near the kill, and the kill itself.
- Notes say what each variant does and the questions for the user.

## Decided
- The boss needs much heavier hit feedback than today.
- The boss is violet. HP shows as a hole that grows (ticket 050).

## Your call
- What makes a hit heavy: flinch, knockback of the boss, screen shake, flash, chips, damage numbers, hit-stop, a bar, sound cues described in Notes, or a mix.
- Whether the boss's HP also shows anywhere outside the boss (052's top bar has no boss readout).
- What the kill looks like. The key it drops is ticket 059's; leave room for it.

## Pointers
- `docs/art.md`: "Effects" (today's hits and breaks).
- `docs/combo-effects.md`: the combo's effects, as built.
- `src/level/fx/fx.gd`: today's hit and break effects.
- `docs/design/redesign.md`: Decided entries 050 (the hole) and 030 (how damage reaches the boss).
- `plan/mockups/r/047-4-play-screen-pause.html`: the settled play screen to draw on.

## Feedback

## Notes
