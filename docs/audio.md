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
- **Clicks:** `Sfx` plays the click for every button in the game by itself, so no screen and no widget plays one. A button whose press has a cue of its own (Buy, Start) is put in the group `Sfx.QUIET` and gets no click. The other UI cues are played by the screen they belong to: buy, can't afford and, for an undo, place item by the hub, place item and the tally tick by the level screen (see the header of `sfx.gd`).

## Sound cues

There are 32 cues: 32 files in `assets/audio/wav/`, each a constant in `Sfx`. The newest are the eleven for the mechanics by level (Valve, Black Hole, Cannon, Pierce, Catch).

| Group | Cues |
|---|---|
| Ball and paddle | paddle hit, wall bounce, ball lost. Pierce, a fast tearing zip, when a ball goes through a brick on its pierce, over the brick's own break cue (one pierce per brick, however much HP it dealt). Ball catch, a soft clamp, when the paddle catches a ball (Catch), in place of paddle hit. Catch release, a rising flick, for each caught ball fired, as it leaves the paddle: a volley plays it once per ball, 0.15 s apart, with the balls. A charge fired ahead of the caught balls plays it too |
| Bricks | brick hit, brick break, gold brick, hourglass brick |
| Abilities | catch, when the paddle catches a drop; zap, when a Zap goes off; explosion, when a Blast goes off. A Power Brick breaking plays splitter: both lead to a new ball. A drop that is missed and a charge going onto the paddle are silent |
| Placeables | bumper, booster, splitter. Valve bounce, a latch snapping shut, when a ball bounces off a Valve's closed side; valve pass, a quiet swish, when a ball goes through a Valve (either way while it cools down). Black hole capture, a sinking gulp, when a Black Hole takes a ball; black hole launch, a heavier booster sweep, when it sends the ball out of the hole it entered; wormhole, a warp, when the ball comes out of another Black Hole instead, and for each copy Wormhole sends out (a copy plays wormhole, not splitter). Cannon fire, a short pew, for every hit on a Cannon, a shot's too; it stands for the bounce, so the bar plays nothing else. Shot pierce, a light tick, when a Cannon's shot goes through a brick, over the brick's own cue. Booster shot blast, a small explosion, once for each blast of a boosted shot, over the cues of the bricks it hits. A shot that dies is silent: it dies on a brick, whose cue plays, or at a wall or the open side, away from the play. A Growth pulse plays booster, its rising sweep; bricks a Refresh block brings back play place item, the thunk of a brick put down. Bricks Overgrowth brings back are silent: hundreds come back in a few seconds on level 3, which would bury the break and combo cues under a steady patter, and it is the arena acting, not the player |
| Round | round start, low-timer tick, level cleared, summary tally tick |
| UI | click, buy, can't afford, place item |

## Playback rules

- **Combo pitch climb.** There is one brick break sample. Each combo step plays it one note higher on a pentatonic scale, up to two octaves above the start, so any run of hits sounds musical.
- **Punch.** Big cues (explosion, level cleared, ball lost) layer a low sine thump and a noise burst under the square wave. The master bus has a limiter.
- **Voice cap.** Many bricks can break in one frame, for example the dozens a big blast hits. Stagger those sounds by a few milliseconds and cap the voices per cue so the mix doesn't clip. `Sfx` gives each cue 4 voices and starts them 15 ms apart; a play beyond that in one burst is dropped.
- **Low timer.** `Sfx` ticks once for each whole second the timer crosses from the low-timer mark down to 1.
- **Gaps for the fast cues.** A Cannon chain, a shot piercing a row and a ball piercing a column can each fire a cue dozens of times a second, which the voice cap alone would let through as a buzz. `Sfx` plays each of these at most once per gap and drops the plays inside it, rather than queueing them: cannon fire 60 ms, shot pierce 40 ms, pierce 40 ms, booster shot blast 50 ms, valve pass 80 ms. Every other cue follows the voice cap only.
- **Volumes.** `Sfx` never sets a volume. Settings owns the two bus volumes, and the balance between music and sounds is in the files.
- **Effects follow the cause.** A sound is played because of a game event, such as a brick breaking. Game rules never depend on a sound.

## Music

Each level has its own piece (Columns, Pairs, Checkerboard) in four stems, a heat (Firestorm) that layers onto the Play mix as the combo grows, and a payoff (Jackpot) played when a combo ends. They were picked by ear on 2026-12-01 from the audio handoff's audition page.

### Music files

- **Generator:** `assets/audio/music/gen.js`, a Node script that renders everything with the synth in `assets/audio/music/kit/`: `engine.js` (voices, a seeded noise, the renderer, the tiers), `pieces/` (one file per level), `heats/firestorm.js` with `heats/kindling.js` (its two arp layers, which must load first) and `payoffs/jackpot.js`. Run it from the repo root with `nix develop -c node assets/audio/music/gen.js` (about 15 s). The same samples always make the same bytes, so a regen only changes what a recipe changed.
- **Files:** Ogg Vorbis, mono, 44.1 kHz, in `assets/audio/music/`. Per level eight files of one length, `music_<level>_<role>.ogg`: the stems `bed`, `hat`, `drums`, `lead` and the heat layers `arp`, `arp_high`, `fire_front`, `near_blaze`. Then four payoffs, `payoff_<tier>.ogg` (`warm`, `hot`, `blazing`, `meltdown`). Stems are encoded at `oggenc -q 3` and payoffs at `-q 10`, because at q3 Vorbis lifted a payoff's peaks by up to 0.15; 16.4 MB in all. `flake.nix` provides `oggenc` (vorbis-tools).
- **Loops:** a music file loops through its `.import` (`loop=true`, `loop_offset=0`); a payoff's has `loop=false`. The script leaves the `.import` files alone, so keep them when the files are made again. Vorbis keeps the exact sample count, so the eight files of a level loop together. Played as one `AudioStreamSynchronized`, Godot's mix of them matched the sum of the decoded files to within 1e-4 across the loop seam, through the real `AudioServer` too; that was checked at 44.1 kHz and over one seam, not by ear.
- **Manifest:** `assets/audio/music/manifest.json` holds every number the game needs to play them: which stems sound on each screen, each heat layer's volume at each combo count (0 to 160), its rise and fall, the payoff tiers and the cash-out timing, and each file's peak and RMS. `mix_peak_by_count` is the peak of a level's Play mix with the heat at each count, before encoding: 0.757, 0.813 and 0.808 at 160. The script stops if that is over 0.9.
- **Check:** `tests/cases/audio.gd` (`_music_files`) loads every file, checks the lengths and loop flags against the manifest, and mixes each level at full heat in Godot to check the peak.

### Music playback

`Sfx` plays the music from the manifest (`src/autoload/sfx.gd`, "THE MUSIC"); nothing else touches it.

- **One piece at a time.** `Sfx.music(level, screen)` plays a level's eight files locked together in one `AudioStreamSynchronized` on one player on the music bus. Calling it with the level already playing only changes the screen, so the piece never restarts while the level stays; another level starts from its top, with its volumes already at their targets. The level is kept between 1 and the last level.
- **Who calls it.** The main menu (`Main.show_menu`) plays the highest level unlocked; Settings changes nothing. The hub plays the level its level panel shows, or the highest unlocked while a locked one is on show. A level plays its own: Setup on `setup`, Play on `play`, the Summary on `summary` (`LevelSummary.open`). Pause plays the `setup` mix, and resume `play` again.
- **Base stems.** The screen picks the four stems' volumes from the manifest's `screens` (hub and menu: `upgrades`).
- **Heat.** Only on `play`: each heat layer's volume is its `gain_by_count` at the combo count, which `Sfx` takes from the round's `combo_changed` (wired in `connect_round`), held at 160 past the top. Off Play the heat is 0, so pause has none.
- **Follow.** Every volume follows its target exponentially, every frame (`Sfx` runs while paused): the base stems with a time constant of `stem_follow_seconds` (0.12 s), each heat layer with its `rise_seconds` going up and its `fall_seconds` going down. The volumes are set as dB inside the synchronized stream (`set_sync_stream_volume`); silence is -80 dB, and the player's own volume stays 0.
- **Payoff.** `Sfx.payoff(count)` plays the tier with the highest `from_count` at or under the count, and nothing under the lowest (5). It plays on the sound bus, as the cash-out's sound, through one player, so a new payoff cuts the one still sounding. The level screen connects `LevelHud.cashed` to it, so it starts with every cash-out, the round's last included.
- **Check.** `tests/cases/audio.gd` checks the targets and the follow as numbers (`_music_rules`), the payoff tiers (`_payoff`) and the hooks through the real `Main` (`_music`). Headless, so none of it was heard.

**Nobody has listened to the cues yet**, the mechanics' eleven included. They were checked by their numbers only (format, length, peak, loudness, silent ends). Judge them by ear on `assets/audio/demo.html`. Settings has a volume slider for music and one for sound.
