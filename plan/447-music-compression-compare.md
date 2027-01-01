---
id: 447
title: A page to hear the music as it is against compressed versions, with the sizes
status: done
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
- The owner asked whether 50 MB is big for this kind of game; told it is small for a Steam download (Linux build 127 MB, 73 MB of it the engine) and matters only for a browser build, they agreed to close 447 as "keep today's files" for now. q−1 is the pick to revisit if a web demo ships.

## Notes
Page: https://claude.ai/artifact/72qXfpcrawMLXWV9xm8cvw

- **Pieces:** level 1 Columns (the march), 4 Scatter (Drift, the sparest), 6 Jostle (Pileup, the fastest) and 9 Locks (Vault, the loudest mix). Each is the same 24 s from bar 16, mixed as Play mixes it (stems at 1, every heat layer at its gain at 160, which is 1), plus the source before encoding for reference. The clips are WAV, so the page adds no loss (45 MB in all). The four payoffs have a switch of their own: q10, q6, q3 and the source.
- **How:** gen.js's samples were rendered again into a scratch folder (today's q3 re-encode comes to 53,801,556 bytes, the same as `assets/`), each setting was encoded from them, and the files were decoded with ffmpeg and summed. Nothing in `assets/` was changed.
- **Sizes of the whole folder** (80 stems, with the payoffs at q10 in every one): today q3 53.8 MB; **q1 41.9 MB** (−22%); **q−1 23.9 MB** (−56%); **q1 at 22.05 kHz 22.5 MB** (−58%). Also measured, not on the page: q2 47.5, q0 33.5, q3 at 22.05 kHz 29.2, q0 at 22.05 kHz 20.6, q−1 at 22.05 kHz 17.0.
- **Peaks:** every setting's Play mix at full heat stays within audio.gd's limits (manifest + 0.06, under 0.9). The biggest lift is +0.045, Blocks at q1 with 22.05 kHz.
- **Treble:** above 14 kHz the source mix is at −39 dB; q3 gives −42, q1 −45, q−1 −50, and 22.05 kHz has none (−71). Above 11 kHz, 22.05 kHz is 20 dB down. The hats and the fire's hiss and crackle live up there, so I put q−1 and 22.05 kHz at about the same size to set less quality against less bandwidth.
- **Payoffs stay at q10.** At q6 Meltdown peaks at 0.931 and Blazing at 0.859 (their source is 0.8). Both are over audio.gd's +0.03, and Meltdown is over 0.9. The four total 252 KB at q10, so dropping them would save under 0.15 MB.
- **My pick, from the numbers (I can't listen):** q−1 at 44.1 kHz, if it passes your ear on the hats and the fire. It halves the folder, keeps the top octave that 22.05 kHz loses, and only needs gen.js's `QUALITY` changed (22.05 kHz would also change every `samples` count in the manifest and audio.gd's length check). If q−1 sounds dull or swirly, take q1: it's safe but saves only 12 MB.
- **Questions:**
  1. Which setting, if any? Or keep q3.
  2. What is the size for? If it's the web build's download or a store cap, that decides how far to go. For the Steam depot, 54 MB hardly matters.
