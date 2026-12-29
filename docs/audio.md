# Audio

How the game's sound is made and played. The look it has to match is in [design.md](design.md#art--audio). Every value is provisional.

## How it is made

Every sound is synthesised by one script. Nothing is recorded or downloaded.

- **Generator:** `assets/audio/gen.mjs`, a Node script with no dependencies, taken over from the purged build. It has a tone voice (square, triangle, saw or sine, with pitch glide, decay, vibrato and duty cycle), a filtered noise voice, and a function that layers them.
- **Cues:** each sound is one recipe in the script, for the list below.
- **Output:** 44.1 kHz mono 16-bit WAV files, committed to the repo. The noise is seeded, so running the script again only changes the cues whose recipe changed.
- **Audition page:** the script also writes a `demo.html` with a play button for every cue. Sounds are judged by ear on that page.
- **Dev shell:** `flake.nix` provides Node, so the script runs under `nix develop`. The music has a generator of its own (see [Music files](#music-files)).
- **In the game:** a cue's name is its file name, `assets/audio/wav/<cue>.wav`. `Sfx` (`src/autoload/sfx.gd`) has a constant for each cue below, and `Sfx.connect_round(round)` wires a round's signals to them.
- **Clicks:** `Sfx` plays the click for every button in the game by itself, so no screen and no widget plays one. A button whose press has a cue of its own (a web node) is put in the group `Sfx.QUIET` and gets no click. The other UI cues are played by the screen they belong to: buy, can't afford and, for an undo, place item by the hub, and the tally tick by the level screen (see the header of `sfx.gd`).

## Sound cues

The cues are below. The boss has no cue of its own: its hit and kill reuse booster shot blast and the explosion, pitched (see "Playback rules").

| Group | Cues |
|---|---|
| Ball and paddle | paddle hit, wall bounce, ball lost |
| Bricks | brick hit, brick break. Every brick is plain, so a break always plays brick break |
| Procs | explosion, when an Explosion goes off (today's Blast cue, made lighter if it tires as a proc that fires often). Chain lightning, a crackle (high-passed noise over a wobbling thin square) for each jump. Frag throw, a short low thump (a falling sine over a breath of noise) when a ball throws Frag's shards; frag, a heavier click with a low tail (a click, a thin falling square and a falling sine) when a shard lands (225 D). Burn, a soft hiss at each tick, a tick that breaks its brick included. Crit, a heavier brick hit (the break's square, lower, over a sine thump), in place of brick hit or brick break; on a break it climbs with the combo as brick break would. The Black hole: hole open, a deep falling whoosh (a falling sine over noise) as an entry or its exit opens; hole take, a short falling gulp as it takes a ball in; hole exit, a short rising pop as the exit fires one out; hole collapse, a falling-in thump with a punch under it as an entry closes or its exit collapses. Cannon: a sharp falling zap over a low kick as each cannon fires its Rail. A proc's hit on a brick plays nothing more, the boss included: the proc's cue stands for it, and a Black hole's pulse has none. A break plays brick break whatever caused it |
| Ball, field and Shield | splitter, for every new ball in play (Multiball's volley, a splitter's ball). Knockback brick, the old hourglass sound, when a Shove pushes the field back. Ball lost, too, when level bricks cross the loss line and the paddle shrinks. Shield bounce, a glassy falling chime, when a ball bounces off a layer and breaks it (in place of wall bounce); shield up, a quiet rising sine, when a layer grows back. The Return Lane has no cue: its cap acts on every inbound ball and would be a constant sound |
| Round | round start, level cleared (the boss killed), summary tally tick. Each step of the advance, and a Shove, lands with place item pitched down (0.7) as its slide ends |
| UI | click, buy, can't afford, place item (an undo in the hub) |

## Playback rules

- **Combo pitch climb.** There is one brick break sample. Each combo step plays it one note higher on a pentatonic scale, up to two octaves above the start, so any run of hits sounds musical.
- **The boss.** A hit on it plays booster shot blast, a low thud, pitched from 0.55 at full HP up to 1.0 as its HP falls (`BOSS_PITCH`), in place of brick hit. Its kill plays the explosion at 0.6 (`KILL_PITCH`) as it explodes, after its slow motion (`Fx.KILL_SLOW`), with level cleared at the round's end. If they read as something else, the boss gets cues of its own in `gen.mjs`.
- **Punch.** Big cues (explosion, level cleared, ball lost) layer a low sine thump and a noise burst under the square wave. The master bus has a limiter.
- **Voice cap.** Many bricks can break in one frame, for example the dozens a big explosion hits. Stagger those sounds by a few milliseconds and cap the voices per cue so the mix doesn't clip. `Sfx` gives each cue 4 voices and starts them 15 ms apart; a play beyond that in one burst is dropped.
- **Gaps for the fast cues.** A cascade can fire a proc's cue dozens of times a second, which the voice cap alone would let through as a buzz. `Sfx` plays each of these at most once per gap and drops the plays inside it, rather than queueing them: booster shot blast (the boss's hit) 50 ms, explosion 100 ms, chain lightning 70 ms, frag, frag throw and hole take 50 ms each, and burn 120 ms. Each is under a chain's step (0.15 s), so one chain's steps each sound and what lands together sounds once. Crit plays only on a ball's hit, so the voice cap is enough for it. The procs must never drown the combo's climbing bleeps, which stay the round's main voice. Every other cue follows the voice cap only.
- **Volumes.** `Sfx` never sets a volume. Settings owns the two bus volumes, and the balance between music and sounds is in the files.
- **Effects follow the cause.** A sound is played because of a game event, such as a brick breaking. Game rules never depend on a sound.

## Music

Each level has its own piece in four stems, a heat (Firestorm) that layers onto the Play mix as the combo grows, and a payoff (Jackpot) played when a combo ends; every level shares the one heat and the one payoff. A piece follows its pattern, not its level's number: it is written for the pattern's motion, so a pattern that moves to another place takes its piece with it (its `level` in `kit/pieces/` and its place in gen.js's list). Levels 1 to 3's pieces, the heat and the payoff were picked by ear on 2026-12-01 from the audio handoff's audition page, and levels 4 to 10's from 362's mockup (318's versions, 380):

| Level | Pattern | Piece | Version | Key, tempo, bars |
|---|---|---|---|---|
| 1 | Columns | a march | the demo's | C major, 132 bpm, 48 |
| 2 | March | a duet | the demo's | D dorian, 148 bpm, 64 |
| 3 | Checkerboard | Machine | the demo's | E phrygian, 164 bpm, 64 |
| 4 | Scatter | Drift | 320 | A minor, 116 bpm, 48 |
| 5 | Stairs | Escalator | 323 | B flat major, 140 bpm, 56 |
| 6 | Jostle | Pileup | 340 | G# minor, 176 bpm, 64 |
| 7 | Teeth | Jaw | 330 | A flat major, 126 bpm, 48 |
| 8 | Invaders | Saucer | 334 | F minor, 118 bpm, 48 |
| 9 | Locks | Vault | 336 | E flat minor, 112 bpm, 48 |
| 10 | Blocks | Freight | 326 | C minor, 100 bpm, 40 |

### Music files

- **Generator:** `assets/audio/music/gen.js`, a Node script that renders everything with the synth in `assets/audio/music/kit/`: `engine.js` (voices, a seeded noise, the renderer, the tiers), `pieces/` (one file per level), `heats/firestorm.js` with `heats/kindling.js` (its two arp layers, which must load first) and `payoffs/jackpot.js`. Run it from the repo root with `nix develop -c node assets/audio/music/gen.js` (about 35 s). The same samples always make the same bytes, so a regen only changes what a recipe changed.
- **Files:** Ogg Vorbis, mono, 44.1 kHz, in `assets/audio/music/`. Per level eight files of one length, `music_<level>_<role>.ogg`: the stems `bed`, `hat`, `drums`, `lead` and the heat layers `arp`, `arp_high`, `fire_front`, `near_blaze`. Then four payoffs, `payoff_<tier>.ogg` (`warm`, `hot`, `blazing`, `meltdown`). Stems are encoded at `oggenc -q 3` and payoffs at `-q 10`, because at q3 Vorbis lifted a payoff's peaks by up to 0.15; 54 MB in all. `flake.nix` provides `oggenc` (vorbis-tools).
- **Loops:** a music file loops through its `.import` (`loop=true`, `loop_offset=0`); a payoff's has `loop=false`. The script leaves the `.import` files alone, so keep them when the files are made again. Vorbis keeps the exact sample count, so the eight files of a level loop together. Played as one `AudioStreamSynchronized`, Godot's mix of them matched the sum of the decoded files to within 1e-4 across the loop seam, through the real `AudioServer` too; that was checked at 44.1 kHz and over one seam, not by ear.
- **Manifest:** `assets/audio/music/manifest.json` holds every number the game needs to play them: which stems sound on each screen, each heat layer's volume at each combo count (0 to 160), its rise and fall, the payoff tiers and the cash-out timing, and each file's peak and RMS. `mix_peak_by_count` is the peak of a level's Play mix with the heat at each count, before encoding: from 0.687 (Teeth) to 0.833 (Locks) at 160. The script stops if that is over 0.9.
- **Check:** `tests/cases/audio.gd` (`_music_files`) loads every file, checks the lengths and loop flags against the manifest, and mixes each level at full heat in Godot to check the peak.

### Music playback

`Sfx` plays the music from the manifest (`src/autoload/sfx.gd`, "THE MUSIC"); nothing else touches it.

- **One piece at a time.** `Sfx.music(level, screen)` plays a level's eight files locked together in one `AudioStreamSynchronized` on one player on the music bus. Calling it with the level already playing only changes the screen, so the piece never restarts while the level stays; another level starts from its top, with its volumes already at their targets. The level is kept between 1 and the last level.
- **Who calls it.** The main menu (`Main.show_menu`) plays the highest level unlocked; Settings changes nothing. The hub plays the bed of the level picked in its level dialog. A level plays its own: Play on `play`, the Summary on `summary` (`LevelSummary.open`). A level opens straight into Play, so a piece that starts there starts at the `calm` mix (the old Setup mix: bed and hat) and its drums come in rather than jump in. Pause plays the `calm` mix, and resume `play` again.
- **Base stems.** The screen picks the four stems' volumes from the manifest's `screens` (hub and menu: `upgrades`).
- **Heat.** Only on `play`: each heat layer's volume is its `gain_by_count` at the combo count, which `Sfx` takes from the round's `combo_changed` (wired in `connect_round`), held at 160 past the top. Off Play the heat is 0, so pause has none.
- **Follow.** Every volume follows its target exponentially, every frame (`Sfx` runs while paused): the base stems with a time constant of `stem_follow_seconds` (0.12 s), each heat layer with its `rise_seconds` going up and its `fall_seconds` going down. The volumes are set as dB inside the synchronized stream (`set_sync_stream_volume`); silence is -80 dB, and the player's own volume stays 0.
- **Payoff.** `Sfx.payoff(count)` plays the tier with the highest `from_count` at or under the count, and nothing under the lowest (5). It plays on the sound bus, as the cash-out's sound, through one player, so a new payoff cuts the one still sounding. The level screen connects `LevelHud.cashed` to it, so it starts with every cash-out, the round's last included.
- **Check.** `tests/cases/audio.gd` checks the targets and the follow as numbers (`_music_rules`), the payoff tiers (`_payoff`) and the hooks through the real `Main` (`_music`). Headless, so none of it was heard.

**Nobody has listened to the cues yet.** They were checked by their numbers only (format, length, peak, loudness, silent ends). Judge them by ear on `assets/audio/demo.html`. Settings has a volume slider for music and one for sound.
