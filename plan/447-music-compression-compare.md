---
id: 447
title: A page to hear the music as it is against compressed versions, with the sizes
status: running
kind: explore
---

## Original ask
> Create a mockup ticket to compare the compressed vs non compressed music if you were to compress it.

## Intent
- The music is 54 MB. Ogg Vorbis stems are at `-q 3` and payoffs at `-q 10`. The owner wants to hear what it would sound like made smaller before deciding whether to shrink it.
- A page that plays a few levels' music as the game mixes it, today's files against 2 or 3 smaller encodings, switchable while playing. Each setting shows the total size it would give.

## Done when
- A published Artifact, linked in Notes, with a player for each piece picked: play, pause, and a switch between today and each smaller setting that keeps the playhead.
- Each piece plays as the game's Play mix, with its stems summed at the manifest's volumes and the heat at a high combo, since that is what a player hears. Each payoff tier plays on its own too.
- For each setting: the whole music folder's size, and what is changed (quality, sample rate, anything else).
- Notes give the settings, the sizes, which one you would pick and why, and the questions.
- Nothing in `assets/` is changed or committed.

## Decided
- Nothing yet.

## Your call
- Which pieces to include, at least 3, spanning quiet and loud, and which settings to try. Lower Vorbis quality and a lower sample rate are the obvious ones; stay with formats Godot plays.
- How to fit the page under the Artifact limits (32 MiB a file, 64 MiB in all), for example by using clips of each piece, the same span at every setting.
- Whether payoffs can drop from `-q 10` without lifting their peaks; audio.md gives why they are at q10.

## Pointers
- `docs/audio.md` — "Music files" (encoding, sizes, the manifest, why payoffs are q10) and "Music playback".
- `assets/audio/music/gen.js`, `assets/audio/music/manifest.json` — the generator and the mix numbers.
- `assets/audio/demo.html` — the browser demo, which already plays the music and may be reused.
- `flake.nix` — `oggenc` is in the dev shell (`nix develop -c`).

## Feedback

## Notes
