---
id: 094
title: Cues for the procs, the Shield and the Return Lane
status: done
kind: build
parent: 078
blocked_by: [092]
---

## Original ask
> Upgrades giving a chance for hits to trigger stuff like explosions, lightning bolts, frag explosions

## Intent
Each new thing that happens in play (the five procs, Split, Shove, the Shield's bounce, break and recharge) gets its cue, synthesised as `docs/audio.md` describes, and procs firing often don't drown the combo's climbing bleeps *(assumed)*.

## Done when
- Each has a cue, listed in `docs/audio.md`'s cue list, played by the rules there.
- A full cascade stays listenable (a cap or thinning, as `docs/audio.md` has for streams of hits).
- The standing rules in 078 hold.

## Decided
- See 078.

## Your call
- Each cue's sound.

## Pointers
- `docs/audio.md`, `src/autoload/sfx.gd`.

## Feedback

## Notes
- Six new cues in `gen.mjs` (chain_lightning, frag, burn, crit, shield_bounce, shield_up), wired in `Sfx.connect_round` to arced, shard_hit, BURN hits, crit, SHIELD bounces and shield_grew; Split and Shove already had theirs (splitter, knockback brick). A proc's brick_hit now plays nothing (the boss's thud included); breaks keep brick break, so the combo climb stays the main voice.
- Sounds: lightning a high-passed noise crackle over a wobbling thin square; frag a light click-tick; burn a soft filtered hiss; crit the break's square lower over a sine thump, pitched by the combo on a break; shield bounce a falling glassy triangle chime; shield up a quiet rising sine.
- Cascade: gaps for explosion 100 ms, chain lightning 70 ms, frag 50 ms, burn 120 ms, each under CHAIN_DELAY so one chain's steps each sound; checked in `tests/cases/audio.gd` (120 proc plays in one frame give 4 sounds). Crit relies on the voice cap.
- The Return Lane gets no cue: docs/audio.md lists none, and its cap acts on every inbound ball. Nothing was heard: tests, boot and bot check pass, judge by ear on `assets/audio/demo.html`.
