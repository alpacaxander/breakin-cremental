---
id: 079
title: The ball build in the design docs
status: done
kind: build
parent: 078
---

## Original ask
> /planner how would you plan the implementation of this?

## Intent
Write the ball build (078's Decided and the specs it names) into the docs, so every later child builds from them as the last redesign was built from `docs/`. Docs only, no code.

## Done when
- `docs/design.md`, `docs/design/*.md`, `docs/art.md`, `docs/palette.md` and `docs/audio.md` describe the ball build: damage and brick HP, coins from HP, the procs and how they chain, ball speed and the Return Lane, the Shield, the new upgrade list with its numbers, and what is cut.
- Nothing in them still describes a cut mechanic as current. A doc that only records history (`docs/design/redesign.md`) may point to the change instead.
- Where a look is still open (Chain Lightning, 073 round 2; the web's category colours, 077), the docs say so.
- CLAUDE.md's "What this is", "Current state" and "Design constraints" match.

## Decided
- See 078.

## Your call
- Whether the procs get their own doc or live in `bricks.md`, and whether `redesign.md` gets a sibling for this change.
- Where the 072 numbers need a gap filled, a sensible starting value, marked provisional.
- Which mechanics keys gate and at what price (072's option B: Chain Lightning and Frag), within "Progression" in `docs/design.md`: each level brings in its own mechanics, a key the hard gate where one is needed.

## Pointers
- `docs/design.md`, `docs/design/upgrades.md`, `docs/design/bricks.md`, `docs/design/physics.md`, `docs/design/levels.md`, `docs/design/overview.md`: what changes.
- `docs/art.md`, `docs/palette.md`, `docs/audio.md`, `docs/combo-effects.md`: looks, hues and cues.
- `CLAUDE.md`.
- `plan/060-palette-collapse-mockup.md`: round 1's B and round 2, for what blue taking the player's place changes in `docs/palette.md`.

## Feedback

## Notes
- Rewrote `bricks.md` (brick HP, damage, crit, the procs, Split, Shove, chains), `physics.md` (Ball Speed, Return Lane, Split, the Shield) and `upgrades.md` (the 25-upgrade list with prices from 072's model run on the final list, keys, mechanics by level, what is cut, the node-with-ranks screen); edited `design.md`, `overview.md`, `levels.md`, `art.md`, `palette.md`, `audio.md`, CLAUDE.md, and `redesign.md` (now "Redesigns", with a ball-build section). Code is untouched, so tests that embed the old tables (`play_hub_menu.gd`, `state.gd`) still describe the old build.
- My calls: procs live in `bricks.md` (no new doc; it keeps the links); no sibling for `redesign.md`, a second section instead. Keys: 072's B as drawn, Chain Lightning 1 key (level 2) and Frag 3 (level 3), one option a level (1 ≥ 1, 4 ≥ 1 + 3); level 3's 5 keys buy nothing in the demo.
- Gaps filled (marked first values): proc damage 50% of the ball hit ×(1 + 25% a Proc Damage copy), as 072's model, not its card text; Burn 3 ticks 0.5 s apart at half proc damage (the model's 1.5 proc hits); Explosion keeps today's Blast reach and hits the brick struck too; Frag fans 30° about the ball's way; no decay along a chain; a chain still to land keeps the round alive; Shield fits in the 18 units behind the paddle (nothing moves), layers recharge 10 s each, one at a time; Return Lane band ends 80 units from the left edge; Split's copy turns 30°; coins amber (060's round 1 default); an upgrade that "changed" (Booster to Ball Speed) is refunded, not carried over; the second click of a double click buys nothing.
- Chain Lightning's look was settled by 073's round 3, so the docs describe it; still open and said so: Damage's node colour (cyan goes; Speed lemon and Survival green provisional, 093), coins' amber, the cascade at full heat (074). `combo-effects.md` (an as-built record) and `architecture.md` were left for the children.
