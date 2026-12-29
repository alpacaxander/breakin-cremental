extends Node
## Autoload `Sfx`: every sound and the music (docs/audio.md).
##
## The wavs are made by assets/audio/gen.mjs (`nix develop -c node assets/audio/gen.mjs`); assets/audio/demo.html
## plays each one. tests/cases/audio.gd checks every file by its numbers (format, length, peak, RMS, the loop's
## seam), because nobody has listened to them yet: judge them by ear on demo.html.
##
## THE MUSIC (docs/audio.md, "Music playback") is in assets/audio/music/: manifest.json and the files it names.
## Each level has a piece of eight stems that start on one sample and loop, played as one AudioStreamSynchronized:
## four base stems, which the screen sets, and four heat layers, which the combo sets on Play. Screens call
## music(level, screen) as they open; connect_round feeds the combo count; _process moves every stem's volume toward
## its target (music_targets, music_step). payoff(count) plays a cash-out's sound.
##
## Each cue has up to VOICES players of its own, made on first use and kept as children of this node. Plays of one
## cue closer together than STAGGER are queued STAGGER apart; once VOICES are queued in one burst, the rest are
## dropped. ponytail: the queue is served from _process, so a stagger shorter than a frame lands on the next frame
## (about 16 ms at 60 fps); sample-accurate starts would need an AudioStreamGenerator mixer.
## A cue in GAP plays at most once per its gap instead, and a play inside the gap is dropped, not queued.
##
## A cue is a StringName and the name of its file: assets/audio/wav/<cue>.wav. Sounds play on the Settings.BUS_SOUND
## bus (the payoff too) and the music on Settings.BUS_MUSIC. This script sets no player's volume: Settings sets the
## two bus volumes, and the check that a volume setting reaches its bus is in the state lane's case, not the audio
## lane's. The one volume it does set is each stem's inside the music's AudioStreamSynchronized.
##
## Everything a round makes is wired by connect_round, so no scene holds audio glue for the rules. The audio case
## drives a round by hand (it emits the round's signals itself and sets round.combo.count);
## tests/cases/contracts.gd wires a real round on every level.
##
## UI CUES, and who plays each:
##   CLICK        this script, for every button in the game. It listens to the scene tree's node_added and
##                connects to `pressed` on each BaseButton that enters, so no screen and no widget plays a click.
##                A button in the group QUIET is skipped. The group is read at the press, so a screen may add
##                it in _ready.
##   BUY          the hub, when Progress.buy returns true.
##   CANT_AFFORD  the hub, when a node on offer is bought and the coins or keys do not cover it, or a preview is.
##                Also for an undo on an owned node that is in use, which can't be undone.
##   PLACE_ITEM   the hub, when Progress.undo returns true.
##   TALLY_TICK   the level screen, as the Summary counts up.
## A button whose press has a cue of its own goes in QUIET: a web node (BUY, PLACE_ITEM for an undo, or CANT_AFFORD).

## The group of buttons that play no CLICK.
const QUIET := &"quiet"

# Ball and paddle
const PADDLE_HIT := &"paddle_hit"
const WALL_BOUNCE := &"wall_bounce"
const BALL_LOST := &"ball_lost"
const BOOSTER_SHOT_BLAST := &"booster_shot_blast"
const SPLITTER := &"splitter"
# Bricks
const BRICK_HIT := &"brick_hit"
const BRICK_BREAK := &"brick_break"
const KNOCKBACK_BRICK := &"knockback_brick"
# Procs
const EXPLOSION := &"explosion"
const CHAIN_LIGHTNING := &"chain_lightning"
const FRAG := &"frag"
const FRAG_THROW := &"frag_throw"
const BURN := &"burn"
const CRIT := &"crit"
const HOLE_OPEN := &"hole_open"
const HOLE_TAKE := &"hole_take"
const HOLE_EXIT := &"hole_exit"
const HOLE_COLLAPSE := &"hole_collapse"
const CANNON := &"cannon"
# Shield
const SHIELD_BOUNCE := &"shield_bounce"
const SHIELD_UP := &"shield_up"
# Round
const ROUND_START := &"round_start"
const LEVEL_CLEARED := &"level_cleared"
const TALLY_TICK := &"tally_tick"
# UI
const CLICK := &"click"
const BUY := &"buy"
const CANT_AFFORD := &"cant_afford"
const PLACE_ITEM := &"place_item"

const DIR := "res://assets/audio/wav"
## The music, the heat and the payoff: manifest.json and the files it names.
const MUSIC_DIR := "res://assets/audio/music"

## Voices one cue may sound at once.
const VOICES := 4
## Seconds between the voices of one cue that are played together.
const STAGGER := 0.015
## Cue -> seconds: it plays at most once per this gap, and a play inside it is dropped (a stream of hits on the boss,
## or a cascade's procs, is one sound, not a stutter or a buzz over the combo's climb). A chain's steps are
## Round.CHAIN_DELAY (0.15 s) apart, so one chain's steps each sound; what lands together sounds once.
const GAP: Dictionary[StringName, float] = {BOOSTER_SHOT_BLAST: 0.05, EXPLOSION: 0.1, CHAIN_LIGHTNING: 0.07,
		FRAG: 0.05, FRAG_THROW: 0.05, BURN: 0.12, HOLE_TAKE: 0.05}
const SHIFT_PITCH := 0.7  ## A moving level's thunk: place item, this much lower
## A hit on the boss: the boosted shot's small blast, a low thud, pitched from this at full HP up to this at none.
## ponytail: reused cues, pitched (docs/audio.md); a boss cue of its own in gen.mjs if they read as something else.
const BOSS_PITCH := Vector2(0.55, 1.0)
const KILL_PITCH := 0.6  ## Its kill: the explosion this much lower, as it explodes (Fx.KILL_SLOW after the kill)
## The combo climb in semitones: the major pentatonic scale over two octaves. Combo step n plays CLIMB[n - 1].
const CLIMB: Array[int] = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]

## A voice started: `player` is sounding `cue` now, at its pitch_scale, on its bus. For tests, and for anything
## that wants to know what was heard.
signal played(cue: StringName, player: AudioStreamPlayer)

var _streams: Dictionary[StringName, AudioStream] = {}
## Each cue's players, the one started longest ago first.
var _voices: Dictionary[StringName, Array] = {}
## When each cue's next voice may start, in seconds of _now().
var _next: Dictionary[StringName, float] = {}
## Voices waiting for their stagger: [at, cue, pitch].
var _queue: Array[Array] = []
## A crit was announced: the brick_hit or brick_broken right after it (its ball's hit, Round.crit) plays CRIT.
var _crit := false

## The level whose piece is playing, 0 before any.
var music_level := 0
## The row of manifest.screens the piece's four base stems follow: &"upgrades", &"calm" (the pause), &"play" or &"summary".
var music_screen := &"upgrades"
## The combo count of the round connect_round last wired; the heat follows it on Play.
var combo := 0
## Each stem's volume now, 0 to 1: the four base stems, then the four heat layers (the order of a manifest level's
## `stems` then `heat`).
var gains: Array[float] = []
var _manifest: Dictionary
var _piece: AudioStreamPlayer
var _payoff: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # music and clicks go on while the tree is paused
	get_tree().node_added.connect(_on_node_added)
	_manifest = (load(MUSIC_DIR.path_join("manifest.json")) as JSON).data


## An autoload leaves the tree only when the game quits. A sound still playing then is never released by the
## AudioServer and Godot logs it as a leak (an ERROR, which fails tests/run.sh boot), so stop them all and give the
## audio thread a few mix steps to drop them. ponytail: a blind 150 ms wait at quit (60 ms leaked now and then
## under the headless driver, 100 ms never did); a script cannot see when the server lets go of a playback.
func _exit_tree() -> void:
	for player: AudioStreamPlayer in find_children("*", "AudioStreamPlayer", false, false):
		player.stop()
	OS.delay_msec(150)


func _process(delta: float) -> void:
	var now := _now()
	var due := _queue.filter(func(q: Array) -> bool: return q[0] <= now)
	_queue = _queue.filter(func(q: Array) -> bool: return q[0] > now)
	for q: Array in due:
		_start(q[1], q[2])
	if _piece:
		gains = music_step(gains, music_targets(music_screen, combo), delta)
		_set_gains()


## Plays a cue once. `pitch` is a pitch scale: 1 is as recorded, 2 is an octave up. An empty cue or one with no
## file does nothing. This is where the voice cap and the stagger live: many plays of one cue in one frame are
## spread a few milliseconds apart and capped.
func play(cue: StringName, pitch := 1.0) -> void:
	if _stream(cue) == null:
		return
	var now := _now()
	if GAP.has(cue):
		if now < _next.get(cue, 0.0):
			return
		_next[cue] = now + GAP[cue]
		_start(cue, pitch)
		return
	var at := maxf(now, _next.get(cue, 0.0))
	if at - now > (VOICES - 0.5) * STAGGER:
		return  # this burst already holds every voice (half a stagger of slack: `now` creeps during a burst)
	_next[cue] = at + STAGGER
	if at == now:
		_start(cue, pitch)
	else:
		_queue.append([at, cue, pitch])


## Sets the music for a screen: level `level`'s piece (kept between 1 and the last piece), its base stems following
## `screen`'s row of manifest.screens. Each screen calls it as it opens (see docs/audio.md, "Music playback").
## Another level starts its piece from the top, with every stem at its target (on Play, at the calm mix's, so the
## drums come in rather than jump in: a level opens straight into Play); the same level carries on, and its volumes
## move toward the new targets in _process.
func music(level: int, screen: StringName) -> void:
	var levels: Array = _manifest.levels
	level = clampi(level, 1, levels.size())
	music_screen = screen
	if level == music_level:
		return
	music_level = level
	if _piece == null:
		_piece = AudioStreamPlayer.new()
		_piece.bus = Settings.BUS_MUSIC
		add_child(_piece)
	var files: Array = levels[level - 1].stems + levels[level - 1].heat
	var sync := AudioStreamSynchronized.new()
	sync.stream_count = files.size()
	for i in files.size():
		sync.set_sync_stream(i, load(MUSIC_DIR.path_join(files[i].file)))
	_piece.stream = sync
	gains = music_targets(&"calm" if screen == &"play" else screen, combo)
	_set_gains()
	_piece.play()


## The volume, 0 to 1, each of a piece's eight stems heads for on `screen` at combo count `count`: the screen's row
## of manifest.screens for the four base stems, then each heat layer's gain_by_count at the count (its last value
## past the end) on Play, and 0 on any other screen.
func music_targets(screen: StringName, count: int) -> Array[float]:
	var out: Array[float] = []
	out.assign(_manifest.screens[screen])
	for layer: Dictionary in _manifest.heat.layers:
		var by: Array = layer.gain_by_count
		out.append(by[mini(count, by.size() - 1)] if screen == &"play" else 0.0)
	return out


## Every volume in `now` after `dt` seconds of moving toward its target in `want`, exponentially: a base stem with
## a time constant of stem_follow_seconds, a heat layer with its rise_seconds going up and fall_seconds going down.
func music_step(now: Array[float], want: Array[float], dt: float) -> Array[float]:
	var layers: Array = _manifest.heat.layers
	var out: Array[float] = []
	for i in now.size():
		var heat := i - (now.size() - layers.size())
		var tau: float = _manifest.stem_follow_seconds if heat < 0 \
				else layers[heat].rise_seconds if want[i] > now[i] else layers[heat].fall_seconds
		out.append(want[i] + (now[i] - want[i]) * exp(-dt / tau))
	return out


## Plays the payoff of a cash-out whose combo ended at `count`: the tier whose from_count is the highest at or under
## it, and nothing under the lowest. It plays on the sound bus, as a cue does. One at a time: a new one stops the one
## still sounding. ponytail: a hard stop (a new stream on the one player), where the demo faded it over 20 ms; if
## the cut clicks, a second player and a short fade, which needs the "Sfx sets no volume" rule bent for it.
func payoff(count: int) -> void:
	var file := ""
	for tier: Dictionary in _manifest.payoff.tiers:
		if count >= tier.from_count:
			file = tier.file
	if file.is_empty():
		return
	if _payoff == null:
		_payoff = AudioStreamPlayer.new()
		_payoff.bus = Settings.BUS_SOUND
		add_child(_payoff)
	_payoff.stream = load(MUSIC_DIR.path_join(file))
	_payoff.play()
	played.emit(StringName(file.get_basename()), _payoff)


## Each stem's volume inside the piece's stream, in dB. The player's own volume_db stays 0.
func _set_gains() -> void:
	var sync := _piece.stream as AudioStreamSynchronized
	for i in gains.size():
		sync.set_sync_stream_volume(i, linear_to_db(maxf(gains[i], 0.0001)))  # -80 dB for silence, not -inf


## The pitch scale of the brick break at this combo count: one pentatonic step per combo step, from 1 at a count
## of 0 or 1 up to 4 (two octaves) and no higher.
static func combo_pitch(count: int) -> float:
	return pow(2.0, CLIMB[clampi(count - 1, 0, CLIMB.size() - 1)] / 12.0)


## Wires a round to its sounds and plays ROUND_START. The level screen calls it once, on the round it is about
## to step, when Play starts. Connections end with the round; a new round needs a new call.
##   ball_bounced   WALL: WALL_BOUNCE. PADDLE: PADDLE_HIT. SHIELD: SHIELD_BOUNCE (the layer breaks)
##   brick_hit      a ball's: BRICK_HIT, or CRIT after a crit; on the boss BOOSTER_SHOT_BLAST, pitched up by
##                  BOSS_PITCH as its HP falls. A proc's plays nothing (its own cue stands for it), but a BURN tick
##                  plays BURN
##   brick_broken   BRICK_BREAK (CRIT after a crit), one pentatonic step higher per combo step (round.combo.count),
##                  up to two octaves, whatever broke it; a BURN tick plays BURN too.
##                  The boss: EXPLOSION at KILL_PITCH, Fx.KILL_SLOW later
##   crit           marks the hit right after it as a crit
##   ball_added     SPLITTER: a new ball in play, the Multiball volley's or Split's. The first ball is not added, so
##                  its launch is silent
##   exploded       EXPLOSION
##   arced          CHAIN_LIGHTNING
##   frag_thrown    FRAG_THROW
##   hole_opened    HOLE_OPEN, the entry and the exit
##   hole_took      HOLE_TAKE
##   hole_fired     HOLE_EXIT
##   hole_closed    HOLE_COLLAPSE, the entry and the exit
##   cannon_fired   CANNON
##   shard_hit      FRAG
##   shield_grew    SHIELD_UP
##   ball_lost      BALL_LOST
##   crossed        BALL_LOST: the paddle shrank
##   ended         CLEARED: LEVEL_CLEARED
## No handler holds the round itself (a lambda or bind that did would keep it alive through its own signals).
func connect_round(p_round: Round) -> void:
	p_round.ball_bounced.connect(_on_ball_bounced)
	var boss := p_round.boss
	p_round.brick_hit.connect(func(brick: Brick, hp_left: float, cause: Round.Cause) -> void:
		if cause == Round.Cause.BURN:
			play(BURN)
		if cause != Round.Cause.BALL:
			return
		if boss and brick == boss:
			play(BOOSTER_SHOT_BLAST, lerpf(BOSS_PITCH.x, BOSS_PITCH.y, clampf(1.0 - hp_left / boss.max_hp, 0.0, 1.0)))
		else:
			play(CRIT if _crit else BRICK_HIT)
		_crit = false)
	p_round.crit.connect(func(_ball: Ball, _brick: Brick) -> void: _crit = true)
	p_round.arced.connect(func(_from: Vector2, _to: Vector2, _first: bool) -> void: play(CHAIN_LIGHTNING))
	p_round.frag_thrown.connect(func(_ball: Ball) -> void: play(FRAG_THROW))
	p_round.hole_opened.connect(func(_hole: Round.Hole) -> void: play(HOLE_OPEN))
	p_round.hole_took.connect(func(_ball: Ball) -> void: play(HOLE_TAKE))
	p_round.hole_fired.connect(func(_ball: Ball) -> void: play(HOLE_EXIT))
	p_round.hole_closed.connect(func(_hole: Round.Hole) -> void: play(HOLE_COLLAPSE))
	p_round.cannon_fired.connect(func(_cannon: Round.Cannon, _way: PackedVector2Array) -> void: play(CANNON))
	p_round.shard_hit.connect(func(_brick: Brick, _pos: Vector2, _dir: Vector2) -> void: play(FRAG))
	p_round.shield_grew.connect(play.bind(SHIELD_UP))
	p_round.brick_broken.connect(_on_brick_broken.bind(p_round.combo))
	p_round.ball_added.connect(func(_ball: Ball) -> void: play(SPLITTER))
	p_round.exploded.connect(func(_pos: Vector2, _reach: float, _bricks: Array[Brick]) -> void: play(EXPLOSION))
	p_round.ball_lost.connect(func(_ball: Ball) -> void: play(BALL_LOST))
	p_round.crossed.connect(func(_bricks: Array[Brick]) -> void: play(BALL_LOST))
	# A moving level lands with a lower thunk when its slide ends (Round, SLIDES), one that creeps never; a Shove sounds
	# as it starts.
	# ponytail: place item, pitched down; its own cue in gen.mjs if it reads as a placement.
	var creeps := p_round.board.advance != null and p_round.board.advance.creeps()
	p_round.shifted.connect(func(bricks: Array[Brick], columns: int) -> void:
		if columns < 0:
			play(KNOCKBACK_BRICK)
		if not creeps and _stream(PLACE_ITEM):  # loaded here: _process starts it without play()
			_queue.append([_now() + bricks[0].slid_for, PLACE_ITEM, SHIFT_PITCH]))
	p_round.ended.connect(_on_ended)
	p_round.combo_changed.connect(func(count: int, _multiplier: int) -> void: combo = count)
	combo = p_round.combo.count
	play(ROUND_START)


func _on_ended(reason: Round.End) -> void:
	if reason == Round.End.CLEARED:
		play(LEVEL_CLEARED)


func _on_ball_bounced(_ball: Ball, hit: Hit) -> void:
	match hit.surface:
		Hit.Surface.PADDLE: play(PADDLE_HIT)
		Hit.Surface.SHIELD: play(SHIELD_BOUNCE)
		_: play(WALL_BOUNCE)


func _on_brick_broken(brick: Brick, cause: Round.Cause, _dir: Vector2, _coins: int,
		combo: Combo) -> void:
	if cause == Round.Cause.BURN:
		play(BURN)
	play(CRIT if _crit else BRICK_BREAK, combo_pitch(combo.count))
	_crit = false
	if brick.boss and _stream(EXPLOSION):  # loaded here: _process starts it without play()
		_queue.append([_now() + Fx.KILL_SLOW, EXPLOSION, KILL_PITCH])


## Every button clicks when pressed. node_added fires again when a button re-enters the tree, hence the check.
func _on_node_added(node: Node) -> void:
	var button := node as BaseButton
	if button and not button.pressed.is_connected(_click.bind(button)):
		button.pressed.connect(_click.bind(button))


func _click(button: BaseButton) -> void:
	if not button.is_in_group(QUIET):
		play(CLICK)


func _start(cue: StringName, pitch: float) -> void:
	var pool: Array = _voices.get_or_add(cue, [])
	var player: AudioStreamPlayer
	if pool.size() < VOICES:
		player = AudioStreamPlayer.new()
		player.stream = _streams[cue]
		player.bus = Settings.BUS_SOUND
		add_child(player)
	else:
		player = pool.pop_front()  # the voice started longest ago
	pool.append(player)
	player.pitch_scale = pitch
	player.play()
	played.emit(cue, player)


## The cue's stream, loaded once; null for &"" and for a cue with no file.
func _stream(cue: StringName) -> AudioStream:
	if not _streams.has(cue):
		var path := DIR.path_join("%s.wav" % cue)
		_streams[cue] = load(path) if cue and ResourceLoader.exists(path) else null
	return _streams[cue]


func _now() -> float:
	return Time.get_ticks_usec() / 1e6
