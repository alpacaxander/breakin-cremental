# 318's music brief: a piece for each of levels 4 to 10, three versions a level

Written by 319, for the music tickets 320 to 340 (one version each) and for 362, which gathers them into one mockup. Read all of "Shared" and then only your own level's concept. Don't look at the other versions' folders.

## Shared

### The game

BreakIn cremental (Steam name: Bust the Brick) is a horizontal breakout incremental game. The paddle is on the left edge and moves up and down. The field of bricks, with a boss at its far end, comes on toward the paddle the way its level's pattern moves. A round lasts until the boss dies, the boss reaches the loss line or the last ball is lost, from about 90 s on level 1 to about 135 s on level 10. Every brick a ball breaks pays coins, and the coins buy upgrades for the ball. There are ten levels, each on a pattern of its own. The look is a modern take on arcade and Atari: flat lit colours on near-black, with bloom and a CRT filter. Every sound is synthesised by script. Nothing is recorded.

While you play, the game's own sounds lead. Each brick break plays a bleep one note higher on a pentatonic scale as the combo grows (`Sfx.CLIMB`, up to two octaves). The combo is the round's main voice, and the music sits under it.

### How the demo's three pieces were made, and what yours keeps from them

The demo's levels 1 to 3 each have a piece: `assets/audio/music/kit/pieces/columns.js`, `pairs.js` (the piece is called March) and `checkerboard.js`. Read at least one of them whole before you write. `docs/audio.md` ("Music") says how the game plays them. In short:

- **One piece a level, tied to how its pattern moves.** Columns' bricks step on together, so its piece is a march: a bass that walks a note a beat, a plain backbeat, a tune in quarters and halves with whole bars of rest ("this is the level where a new player is still learning what the game's own sounds mean"). March's bricks come in pairs, so its piece is a duet: a calling voice and an answering one, a bass leaping in octaves, kicks, hats and stabs in pairs. Checkerboard's board is on and off, so its piece is gated: an octave bass on a 3+3+2 accent, pad and hats in blocks that swap every bar, terse riffs with gaps. Your concept below is already tied to your pattern's motion. Keep that tie audible.
- **Each its own key and tempo:** C major at 132 bpm, D dorian at 148, E phrygian at 164, rising with the level. Your key and tempo are in your concept, and the check rejects the demo's three.
- **Four stems that loop together,** in this order: **Bed** (a triangle bass and a soft chord pad), **Hat** (noise hi-hats), **Drums** (kick, snare, fills), **Lead** (a pulse-wave tune, with the stem's echo on). The screen picks which ones sound: on the Upgrades screen and the menu only the Bed; on Setup, pause and the Summary the Bed and the Hat (`calm`); in Play all four. So **the Bed alone must stand as music on the Upgrades screen**, and the drums come in over it when Play starts.
- **The heat on top.** As the combo grows the game layers the heat over Play: Kindling's two arps (from WARM, combo 5, and HOT, 25), built from your chart's chord of each bar, then Firestorm's fire, a rumble, a shush and a crackle on two layers (BLAZING at 60, MELTDOWN at 120). When a combo ends, the Jackpot payoff plays. The heat and the payoff are picked and shared by every level. You don't write them, but your piece must leave room for them. Keep the Lead out of the arps' register when the heat is up (the demo pieces mark the octave doublings `ghost: true` for that reason). Your chart drives the arps, so it must be the piece's real harmony.
- **Built on the game's synth,** `assets/audio/music/kit/engine.js`. Use `E.tone` events (square with a duty, triangle, sine; pitch glide `f1`, decay `k`, vibrato `vib`, lowpass `lp`), `E.noise` events (lowpass, highpass, glide) and a stem's `echo`. Nothing else: no samples, no other synth.
- **Sections of eight bars,** each named and each a change of texture (the demo's "March, Step, Shade, Parade, At ease, Home"), 48 to 64 bars in all, one loop of 87 to 104 s. One section is thin, a rest for the ear. The last bar leads back into the first, so the loop has no seam.
- **The balance.** The four stems are scaled together to peak at 0.5. In the demo the Bed holds 0.78 to 0.86 of the mix's loudness (rms) and the Lead 0.44 to 0.50. The check holds yours near that.

### The owner's feedback on the demo's music, quoted

The owner picked the three pieces, Firestorm and Jackpot by ear on 2026-12-01 and 12-02 in the "BreakIn Layered Music" artifact (https://claude.ai/artifact/UD4W8obizFwsFvuKrnkZ3L).

- On the three level pieces: "The different level music is good." Then, picking: "I like these level music, the jackpot, and the firestorm."
- On the first heat arp: "The ARP / combo heat does not sound intense enough". "Thick harp ... acts as a background but it is too loud at the start. It is a constant noise that would be better gradually increasing as the combo gets higher."
- On the tiers: "I like the idea of c, tiers where new (more intense) sound comes in as the combo gets higher. Combos are an important part so lets drill in more."
- On the fires: "A heavy fire will have a rumbling, a shush component, and a crackle." "these should be across 2 tracks at the high end to indicate intensity."
- On the method: "claude does better on tasks like this when it is isolated to very limited tasks instead of doing multiple versions in one session." That is why you make one version.

What follows from this for you. Intensity belongs to the combo, so your piece should not be busy or loud from bar 1. A constant drone or wash that never changes wears. Leave the top of the mix for the heat.

### Your level's pattern

Each concept below says how its pattern moves. For more, read your level's section in `docs/design/levels.md` ("Level n: ..."). To watch it, take frames from its clip in `plan/mockups-ball/r/304-3/` (recorded before 316 moved the levels, so the file numbers are the old order: Scatter `l8`, Stairs `l3`, Blocks `l10`, Teeth `l5`, Invaders `l1`, Jostle `l6`; Locks' `l4` shows the pattern before 315 rebuilt it, so for Locks use `plan/mockups-ball/r/311-2-airlock-sizes.html` and levels.md). For example: `nix develop -c ffmpeg -loglevel error -i plan/mockups-ball/r/304-3/l8.mp4 -vf fps=1,scale=640:-1 /tmp/<scratch>/f%02d.png`, then look at the frames.

## The concepts

One per version. Your ticket's title says which you are: "Music for <pattern> (level n), version k". Use the concept's key, tempo and idea. The sections, the tune, the chords and every detail are your call.

### Level 4, Scatter (320, 321, 322)

Clouds of bricks laid by a halftone dither over smooth noise, holes opening a square at a time. The whole field creeps on at one slow rate, with no steps, no glow and no landing.

1. **Drift (320).** A minor, 116 bpm. Nothing lands hard. The bass glides from note to note, the kick is soft and sparse, and the hats are a quiet steady wash that thins and thickens. The lead is patches: clusters of three or four quick notes, then long notes, then bars of rest, like the clouds and the holes between them.
2. **Halftone (321).** G mixolydian, 136 bpm. Pointillist. Each part plays on a sixteenth grid and sounds only the steps whose 8 × 8 Bayer threshold its section's density beats, as the pattern's dither paints squares. Sections fill the grid one step at a time and later thin out again. A soft, steady four-on-the-floor kick under it is the creep.
3. **Fog (322).** F lydian, 104 bpm, half-time feel (the snare on beat 3). Pad chords swell in and fade over a bar each. The bass plays steady, unaccented eighths, the creep that never stops. The lead is slow, far-apart notes with vibrato. The drums are brushed noise more than hits.

### Level 5, Stairs (323, 324, 325)

Diagonal bands at 45°, each brick row 4 columns right of the row above, with channels between them that a ball can run down. It comes on by rows: each cycle the shear rolls over the brick rows one after another, top to bottom, then bottom to top the next cycle, and never stops.

1. **Escalator (323).** B♭ major, 140 bpm. Everything climbs by step. The bass walks up the scale a note a beat. The lead's hook is a short rising scale figure repeated a step higher each bar, a sequence. The sections climb, and the last ones come back down: top to bottom, then bottom to top.
2. **Canon (324).** F♯ minor, 150 bpm. The lead is a two-voice canon: the second voice plays the first's line a bar behind and a third lower, as each row lies offset from the one above. The bass plays steady eighths. The drums are a plain backbeat, with a run of pitched toms falling down the steps every fourth bar.
3. **Shear (325).** D major, 156 bpm. A sixteenth-note ostinato shifts one step later against the bass each bar, so its accent rolls across the bar as the shear rolls over the rows. In the next section it rolls back. Keep the harmony simple, so the rolling is what you hear.

### Level 6, Blocks (326, 327, 328)

Big blocks 24 columns wide, tall and short by turns, with gaps at the walls. They move as a heavy shove: the boss steps first, then each block's lane back to front, 0.2 s apart, so each block lands as if knocked on by the one behind. The landing is drawn heavy: a pale warning, a big shake.

1. **Freight (326).** C minor, 100 bpm. Heavy and slow. A low square bass in long notes doubled at the octave. On each shove, a cascade of three or four hits a sixteenth apart lands back to front into the bar, then a big low thud. A sparse lead of heavy half notes.
2. **Piston (327).** E♭ major, 120 bpm. Half-time rock. Power-chord stabs (root, fifth, octave) alternate a long one and a short one, as the blocks are tall and short by turns. Eighth-note hats. A crash on every shove, every two bars.
3. **Stacks (328).** C♯ minor, 108 bpm. Low and dark. A bass ostinato of whole and half notes stepping down in fourths. The drums run a domino fill into every fourth bar, hits closing up as they fall. The lead is a stark two-note motif.

### Level 7, Teeth (329, 330, 331)

Combs of teeth from the floor and the ceiling by turns, their tips overlapping. On an 8 s cycle the ceiling's comb steps into the gap, biting onto the tooth in front, and the floor's follows 0.15 s after it. Half a cycle on, the combs trade walls, one after the other.

1. **Bite (329).** B minor, 144 bpm. A hocket. The lead (the ceiling, high) and the bass (the floor, low) interlock, the low answering each high note a sixteenth later. Every four bars they trade roles: the bass takes the riff and the lead the answers.
2. **Jaw (330).** A♭ major, 126 bpm. Open, then snap. A held pad and a held lead for a bar and a half, then a sharp staccato chord stab with kick and snare together on the bite, then silence after the snap.
3. **Zipper (331).** G minor, 160 bpm. Two lead voices in contrary motion, closing to a unison on the bar's last beat and opening again. Gated sixteenth hats. The kick doubles each closing.

### Level 8, Invaders (332, 333, 334)

Squadrons of aliens in files. Each squadron ticks a square up or down, neighbours sweeping opposite ways, and at a wall it steps 4 columns toward the paddle instead and sweeps back. A squadron ticks quicker as it thins.

1. **Descent (332).** E minor, 128 bpm. The arcade's four-note descending bass, a note a beat, each note a tick. The lead sweeps down and then up over four bars, a squadron's sweep, and at the wall it drops a fourth. Later sections double the bass to eighths, since the aliens tick quicker as they thin (the tempo itself stays).
2. **Formation (333).** D minor, 152 bpm. A military march, with snare rolls and unison stabs. Two lead voices move in opposite directions, as neighbouring squadrons sweep opposite ways, and meet on the stabs.
3. **Saucer (334).** F minor, 118 bpm. Eerie. A pulse lead with deep vibrato, a slow up-and-down arpeggio in the bed, and a high square blip on every beat, like a radar.

### Level 9, Locks (335, 336, 337)

Airlocks (315's C Airlock): frames and doors, each a block against each wall, with rooms behind them. The field moves in four equal beats, close, move, open, move. The doors shut one after another front to back, meeting in the middle and sealing the rooms (a ball can be locked in), then open back to front.

1. **Airlock (335).** B♭ minor, 132 bpm. A four-bar cycle. Bar 1 is a falling arpeggio, the doors shutting front to back, ending on a hard unison stab. Bar 2 is a heavy step hit. Bar 3 is the arpeggio rising, the doors opening back to front. Bar 4 is a step hit. The bed's lowpass closes in the shut bars.
2. **Vault (336).** E♭ minor, 112 bpm. Dark and mechanical. A clank (a noise burst over a low square) for each door, a pedal bass that holds while the rooms are sealed, and a sparse lead of tense held notes.
3. **Pressure (337).** E major, 146 bpm. A filtered noise swell rises into each shut, over half a bar. Eighth-note bursts seal it. A bright hook plays in the open bars.

### Level 10, Jostle (338, 339, 340)

The last level. Crates of 1, 2 or 3 bricks a side, racked on the grid in strips of small, medium, small, large, small and medium. The field creeps on steadily. A ball's hit knocks a crate loose: it slides and spins, slowed by friction, and knocks the crates it hits in turn.

1. **Rack (338).** G major, 168 bpm. A driving finale. Figures the size of the crates, of one beat (small), two (medium) and three (large), set out in the strips' order. Syncopated. The bass plays in octaves.
2. **Billiards (339).** F major, 150 bpm. Bouncy. Repeated notes that bounce like a crate slowing by friction: each repeat comes sooner and quieter. Knock percussion from short triangle thuds. A playful lead.
3. **Pileup (340).** G♯ minor, 176 bpm. Heavy and wild. Tumbling tom figures falling in pitch, a bass that lurches on offbeat accents, a lead of short stabs that collide, and a crash every eight bars.

## The contract

- **Folder:** `plan/mockups-ball/r/<your ticket>/`, for example `plan/mockups-ball/r/320/`. Write only there and in your ticket.
- **`piece.js`:** one `Engine.register("piece", E => { ... })` call, in the demo pieces' form. It must run unchanged both under Node (the check, and `assets/audio/music/gen.js` later) and as a plain `<script>` in a page after `engine.js`, so don't use `require`, `module` or `import`. It returns `{ ...E.time(bpm, bars), name, level, key, say, sections, chart, stems }`:
  - `name`: the pattern ("Scatter"); `level`: its number (4); `key`: as your concept gives it ("A minor").
  - `say`: one sentence on the piece, as the demo's (`"A march in C major at 132 bpm: ..."`). It is shown under the version's button.
  - `sections`: `[{ name, bars }]`, adding up to `bars`.
  - `chart`: one entry a bar, `{ name, root, tones }` in semitones from A4 (A4 = 0; `tones` are three or more chord tones around middle C), the chord the bar really plays. The heat's arps are built from it.
  - `stems`: exactly four, `{ name, what, events, echo? }`, named `Bed`, `Hat`, `Drums`, `Lead`, in that order. `what` is one short line. Mark octave doublings `ghost: true` and fill clicks `hide: true`, as the demo does.
- **Notes:** `E.n("C5")` reads white notes only. For sharps and flats, give semitones from A4 (`E.hz(-8)`) or write your own small reader in the piece.
- **Length:** 32 to 96 bars, a multiple of 8, 60 to 130 s; tempo 90 to 190 bpm (your concept's).
- **No other files** but `check.json`, which the check writes. No renders or audio files: the mockup renders the piece in the browser, as the demo's was.

## The check

```sh
nix develop -c node plan/briefs/318-music-check.js plan/mockups-ball/r/<your ticket>
```

It loads the game's synth and the picked heat, renders your piece as the game's generator does, and checks the contract: name and level, the four stems, the chart, the sections, the length and tempo, the demo's keys, no NaN and no silent stem, the Play mix's peak at full heat (at most 0.9, the game's limit), and the balance (the Bed at least 0.55 of the mix's rms, the Lead at most 0.65). It writes `check.json` and exits 1 on a failure, listing the problems. It must pass before you finish. A render takes about a second.

Nobody can hear your piece before the owner does, so check it by its notes as well. Read your piece back as a score. Do the bass's beat 1s land on their chords' roots? Does the last bar lead into the first? Does each section change something? Does it do what your concept says?

## Return format

Under `## Notes` in your ticket, at most 8 lines:

```
- Folder: plan/mockups-ball/r/<ticket>/ (piece.js, check.json). Check: ok (peak 0.xx at combo 160).
- <Name of the concept>: <key>, <bpm> bpm, <bars> bars, <seconds> s. Sections: <names>.
- Hook: <the tune's idea in one line>. Tie to the pattern: <what in it is the pattern's motion>.
- Bed alone (Upgrades screen): <what it sounds like with only the Bed>.
- Choices beyond the concept: <one or two lines>.
- Listen for: <the one thing the owner should judge>.
```

Then set `status: done`. Commit your folder and your ticket together, staging by explicit path.

## For 362: presenting them as the demo's were

The demo's pieces were judged in the "BreakIn Layered Music" artifact (https://claude.ai/artifact/UD4W8obizFwsFvuKrnkZ3L, slug dc55d3d3-2abe-42c7-9841-af620831e4af, a multi-file page: `index.html`, `engine.js`, `pieces/`, `heats/`, `payoffs/`). Present the versions the same way:

- **A mixing desk on one page,** in its look (the game's fonts, Jersey 10, Chakra Petch and Silkscreen, and the palette's dark). A transport (Start music; bar, section, time, tempo), a "Music, by level" switcher with the piece's `say` line under it, and the section timeline with the playhead.
- **The game beside it:** the screen switch (Upgrades, Setup, Play, Summary, picking the stems as `docs/audio.md` says), the stand-in rounds that drive the combo (its HUD, combo count, the "Each combo builds to" reach buttons and the hold slider), the heat layering on in Play, the payoff on each cash-out, and the game's ball, paddle and brick sounds on a toggle. The heat is Firestorm and the payoff Jackpot, fixed: they were picked. Drop the desk's heat and payoff switchers.
- **The stem lanes,** each with its name, its `what` and a mute, and the heat curves.
- **The switcher holds every version:** levels 1 to 3's picked pieces first (the game's, `assets/audio/music/kit/pieces/`), then for each of levels 4 to 10 its three versions, named by concept, so a level's three sit side by side and switch in place. The demo's switcher kept its earlier versions beside the new ones to compare ("First try"). Here the comparison is the demo's three.
- **The code:** load the game's kit (`assets/audio/music/kit/engine.js`, `heats/kindling.js`, `heats/firestorm.js`, `payoffs/jackpot.js`, the three demo pieces) and each version's `piece.js` from its folder, rendering in the browser as the desk does. The artifact's own `heats/firestorm.js` is an older build: use the repo's.
- **A failed version** (`check.json` `ok: false`) is shown marked, with its problems, not dropped. If it can't render, it is shown with no sound.
- **The foot says** that nothing on the page has been heard by anyone: every note was written by script and checked by its numbers only.
