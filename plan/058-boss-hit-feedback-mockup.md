---
id: 058
title: Mockup of heavy hits on the boss
status: done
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
> 58: Option A but I like the kill animation from C.

> Create implementation tickets for the first 3 decisions and mark as ready.

Closed: ticket 062 builds A's hits with C's kill.

## Notes
Round 1 (`plan/mockups/r/058-1-boss-hits.html`, #m058-1): four arenas run side by side on a loop (7 hits from full, cut to 10 HP left, the kill, 2.4 s on the empty spot left for 059's key). Buttons jump to Early, Near kill or Kill, switch to 4 balls (a stream of hits, as with Volley or Multiply) and slow time to ¼. Boss: level 2's, 100 HP, 8 × 4 cells, with the hole from 048 A in every arena.
- **T, today:** the flash, 6 chips and the hole's pixel every few hits. The kill is a special brick's break plus the level-cleared rings.
- **A, shove:** knocked 8 px back and squashed, springing back in 0.2 s; the hole punches 3 px wider and its newly lost strip lights (048's strip, not built in 050); 10 chips at 4–7 px thrown 40–120 px; shake 0.3. At 10 HP or less it trembles 1 px at 30 Hz. Kill: a 0.12 s freeze, then the frame shatters into 32 pieces with two violet rings.
- **B, count:** a 0.045 s hit-stop on each hit (none within 0.12 s of the last), shake 0.4, and the HP left in 48 px Jersey on its face, punching to 1.5× on each hit. At 10 HP or less the number beats. Kill: a 0.2 s hold, then it collapses to a point and bursts (3 rings, 48 squares).
- **C, bar:** a boss bar under the arena's top wall. The chunk just lost lights up, holds 0.3 s and drains, so a burst of hits reads as one bite; the bar jolts 2 px; a 3 px shove. At 10 HP or less the bar blinks. Kill: 0.7 s of slow motion as the frame swells and lights, then it explodes.

To decide:
- Which variant, or which parts mixed (for example "A's shove with C's bar").
- Should HP show outside the boss? Only C has it outside, in the arena. It could go in the top bar instead (052 left no readout there), or the footer's BOSS count could stay.
- A hit-stop on every hit (B) reads as heavy, but the game today freezes only for blasts, Zaps and milestones. Should the boss get one too?
- The kill: A shatters, B collapses and bursts, C slow motion. Does it replace today's level-cleared rings or add to them?
- Sound isn't in the mockup. Suggested: a low thud per hit, pitched up as HP falls, and a bass drop under the kill.
