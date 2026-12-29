extends RefCounted
## The audio lane: the files by their numbers, and Sfx's wiring. Nobody has listened to these sounds; the numbers
## below are what stands in for an ear (assets/audio/demo.html is where to judge them).

## Cues fired many times a second in play or in menus: short, so a run of them does not smear.
const RAPID := [&"paddle_hit", &"wall_bounce", &"brick_hit", &"brick_break", &"splitter",
		&"tally_tick", &"click", &"place_item", &"booster_shot_blast", &"chain_lightning", &"frag", &"frag_throw", &"burn",
		&"crit", &"shield_bounce", &"shield_up", &"hole_take", &"hole_exit"]
## The big cues, with the sine thump and the noise burst under them.
const BIG := [&"explosion", &"level_cleared", &"ball_lost"]

## What Sfx.played reported: [cue, pitch_scale, bus, usec, player].
var heard: Array[Array] = []


func run(t: Node) -> void:
	Sfx.played.connect(_on_played)
	_files(t)
	await _round(t)
	await _blast(t)
	_climb(t)
	await _burst(t)
	await _buttons(t)
	_music_rules(t)
	await _payoff(t)
	await _music(t)
	_music_files(t)
	for h: Array in heard:
		t.check(h[2] == Settings.BUS_SOUND, "%s plays on the sound bus" % h[0])
	for p: AudioStreamPlayer in Sfx.find_children("*", "AudioStreamPlayer", false, false):
		t.check(p.volume_db == 0.0, "Sfx sets no volume (%s)" % p.stream.resource_path)
	Sfx.played.disconnect(_on_played)


func _on_played(cue: StringName, player: AudioStreamPlayer) -> void:
	heard.append([cue, player.pitch_scale, player.bus, Time.get_ticks_usec(), player])


## Runs `f`, waits for staggered voices to land, and returns the cues heard meanwhile.
func _hear(t: Node, f: Callable) -> Array:
	heard.clear()
	f.call()
	await t.tree().create_timer(0.12).timeout
	var out := []
	for h: Array in heard:
		out.append(h[0])
	return out


func _cues() -> Array[StringName]:
	var out: Array[StringName] = []
	var map: Dictionary = Sfx.get_script().get_script_constant_map()
	for name: String in map:
		if map[name] is StringName and name != "QUIET":
			out.append(map[name])
	return out


func _files(t: Node) -> void:
	var files: Array[StringName] = []
	for file in DirAccess.get_files_at(Sfx.DIR):
		if file.get_extension() == "wav":
			files.append(StringName(file.get_basename()))
	t.check(files.size() == 28, "there are the twenty-eight cue files (has %d)" % files.size())
	var cues := _cues()
	for cue in cues:
		t.check(cue in files, "cue %s has a file" % cue)
	for cue in files:
		t.check(cue in cues, "file %s.wav is named after a cue constant in Sfx" % cue)
		var path := Sfx.DIR.path_join("%s.wav" % cue)
		var stream := load(path) as AudioStreamWAV
		t.check(stream != null, "%s loads as a wav" % path)
		if stream == null:
			continue
		t.check(stream.loop_mode == AudioStreamWAV.LOOP_DISABLED, "%s does not loop" % cue)
		var n := _numbers(t, path)
		if n.is_empty():
			continue
		var limit := 0.8 if cue in BIG else 0.15 if cue in RAPID else 0.35
		t.check(n.seconds >= 0.005 and n.seconds <= limit,
				"%s lasts at most %.2f s (%.3f s)" % [cue, limit, n.seconds])
		t.check(n.peak < 0.9, "%s does not clip (peak %.2f)" % [cue, n.peak])
		t.check(n.peak > 0.3 and n.rms > 0.03, "%s is not silent (peak %.2f, rms %.3f)" % [cue, n.peak, n.rms])
		t.check(absf(n.last) < 0.01, "%s ends on silence, so it stops without a click" % cue)


## The format, length, peak, RMS, first and last sample of a wav as gen.mjs writes it, in full scale (1 = 32767).
## Empty if the header is not 44.1 kHz mono 16-bit PCM with its data at byte 44.
func _numbers(t: Node, path: String) -> Dictionary:
	var b := FileAccess.get_file_as_bytes(path)
	var ok := b.slice(0, 4).get_string_from_ascii() == "RIFF" and b.slice(8, 12).get_string_from_ascii() == "WAVE" \
			and b.decode_u16(20) == 1 and b.decode_u16(22) == 1 and b.decode_u32(24) == 44100 \
			and b.decode_u16(34) == 16 and b.slice(36, 40).get_string_from_ascii() == "data"
	t.check(ok, "%s is 44.1 kHz mono 16-bit PCM" % path)
	if not ok:
		return {}
	var count := b.decode_u32(40) / 2
	var peak := 0
	var sum := 0.0
	for i in count:
		var s := b.decode_s16(44 + i * 2)
		peak = maxi(peak, absi(s))
		sum += s * s
	return {seconds = count / 44100.0, peak = peak / 32767.0, rms = sqrt(sum / count) / 32767.0,
			first = b.decode_s16(44) / 32767.0, last = b.decode_s16(44 + (count - 1) * 2) / 32767.0}


func _round(t: Node) -> void:
	var r := Round.new(Board.new(), load("res://data/balance.tres"), 1)
	t.check(await _hear(t, func() -> void: Sfx.connect_round(r)) == [Sfx.ROUND_START], "connect_round plays ROUND_START")

	for want: Array in [[Hit.Surface.WALL, Sfx.WALL_BOUNCE], [Hit.Surface.PADDLE, Sfx.PADDLE_HIT],
			[Hit.Surface.SHIELD, Sfx.SHIELD_BOUNCE], [Hit.Surface.BRICK, Sfx.WALL_BOUNCE]]:
		var hit := Hit.new()
		hit.surface = want[0]
		t.check(await _hear(t, func() -> void: r.ball_bounced.emit(Ball.new(), hit)) == [want[1]],
				"a bounce off %s plays %s" % [Hit.Surface.find_key(want[0]), want[1]])

	t.check(await _hear(t, func() -> void: r.brick_hit.emit(Brick.new(), 1, Round.Cause.BALL)) == [Sfx.BRICK_HIT],
			"brick_hit plays BRICK_HIT")
	t.check(await _hear(t, func() -> void: r.brick_hit.emit(Brick.new(), 1, Round.Cause.ARC)) == [],
			"a proc's brick_hit plays nothing: its own cue stands for it")
	t.check(await _hear(t, func() -> void: r.brick_hit.emit(Brick.new(), 1, Round.Cause.BURN)) == [Sfx.BURN],
			"a Burn tick plays BURN")
	t.check(await _hear(t, func() -> void:
		r.crit.emit(Ball.new(), Brick.new())
		r.brick_hit.emit(Brick.new(), 1, Round.Cause.BALL)
		r.brick_hit.emit(Brick.new(), 1, Round.Cause.BALL)) == [Sfx.CRIT, Sfx.BRICK_HIT],
			"a crit plays CRIT in place of BRICK_HIT, for that hit alone")
	t.check(await _hear(t, func() -> void: r.arced.emit(Vector2.ZERO, Vector2.ONE, true)) == [Sfx.CHAIN_LIGHTNING],
			"arced plays CHAIN_LIGHTNING")
	t.check(await _hear(t, func() -> void: r.shard_hit.emit(Brick.new(), Vector2.ZERO, Vector2.RIGHT)) == [Sfx.FRAG],
			"shard_hit plays FRAG")
	t.check(await _hear(t, func() -> void: r.frag_thrown.emit(Ball.new())) == [Sfx.FRAG_THROW],
			"frag_thrown plays FRAG_THROW")
	var h := Round.Hole.new()
	t.check(await _hear(t, func() -> void: r.hole_opened.emit(h)) == [Sfx.HOLE_OPEN], "hole_opened plays HOLE_OPEN")
	t.check(await _hear(t, func() -> void: r.hole_took.emit(Ball.new())) == [Sfx.HOLE_TAKE], "hole_took plays HOLE_TAKE")
	t.check(await _hear(t, func() -> void: r.hole_fired.emit(Ball.new())) == [Sfx.HOLE_EXIT], "hole_fired plays HOLE_EXIT")
	t.check(await _hear(t, func() -> void: r.hole_closed.emit(h)) == [Sfx.HOLE_COLLAPSE], "hole_closed plays HOLE_COLLAPSE")
	t.check(await _hear(t, func() -> void: r.cannon_fired.emit(Round.Cannon.new(), PackedVector2Array())) == [Sfx.CANNON], "cannon_fired plays CANNON")
	t.check(await _hear(t, func() -> void: r.shield_grew.emit()) == [Sfx.SHIELD_UP], "shield_grew plays SHIELD_UP")

	var brick := Brick.new(0)
	r.combo.count = 3
	t.check(await _hear(t, func() -> void: r.brick_broken.emit(brick, Round.Cause.BALL, Vector2.RIGHT, 1)) \
			== [Sfx.BRICK_BREAK], "a plain brick breaking plays BRICK_BREAK alone")
	t.check(is_equal_approx(heard[0][1], Sfx.combo_pitch(3)), "the break is pitched by round.combo.count")
	t.check(await _hear(t, func() -> void:
		r.crit.emit(Ball.new(), Brick.new())
		r.brick_broken.emit(brick, Round.Cause.BALL, Vector2.RIGHT, 1)) == [Sfx.CRIT],
			"a crit's break plays CRIT in place of BRICK_BREAK")
	t.check(is_equal_approx(heard[0][1], Sfx.combo_pitch(3)), "a crit's break is pitched by the combo too")

	var cells: Array[Brick] = [Brick.new()]
	t.check(await _hear(t, func() -> void: r.exploded.emit(Vector2.ZERO, 64.0, cells)) == [Sfx.EXPLOSION], "exploded plays EXPLOSION")
	t.check(await _hear(t, func() -> void: r.ball_lost.emit(Ball.new())) == [Sfx.BALL_LOST], "ball_lost plays BALL_LOST")
	t.check(await _hear(t, func() -> void: r.crossed.emit(cells)) == [Sfx.BALL_LOST], "bricks crossing the loss line play BALL_LOST: the paddle shrank")
	t.check(await _hear(t, func() -> void: r.ended.emit(Round.End.LINE)) == [], "the boss crossing the loss line plays nothing more")
	t.check(await _hear(t, func() -> void: r.ended.emit(Round.End.CLEARED)) == [Sfx.LEVEL_CLEARED], "a clear plays LEVEL_CLEARED")
	# The Splitter's cue went on as the sound of a ball added (Multiball, the volley).
	t.check(await _hear(t, func() -> void: r.ball_added.emit(Ball.new())) == [Sfx.SPLITTER], "ball_added plays SPLITTER")
	r.over = true
	await t.tree().process_frame


## A blast in a real round on level 1 plays its cue once over a burst of breaks that the voice cap holds to VOICES.
func _blast(t: Node) -> void:
	var stats: Balance = (load("res://data/balance.tres") as Balance).copy()
	var r := Round.new(Levels.read(1).board, stats, 1)
	await _hear(t, func() -> void: Sfx.connect_round(r))
	var first: Brick = r.board.bricks.filter(r.board.in_view)[0]
	var cell := Vector2i(first.at.x, first.at.y >> 2)
	var got := await _hear(t, func() -> void: r.blast(cell, 128.0, 5.0))  # enough to break level 1's front bricks
	t.check(got.count(Sfx.EXPLOSION) == 1 and got.count(Sfx.BRICK_BREAK) >= 1 and got.count(Sfx.BRICK_BREAK) <= Sfx.VOICES, "a blast plays EXPLOSION once, and its breaks at most %d voices (heard %s)" % [Sfx.VOICES, got])
	r.over = true
	await t.tree().process_frame


func _climb(t: Node) -> void:
	t.check(Sfx.combo_pitch(0) == 1.0 and Sfx.combo_pitch(1) == 1.0, "the climb starts at the recorded pitch")
	for count in range(2, 12):
		var steps := 12.0 * log(Sfx.combo_pitch(count) / Sfx.combo_pitch(count - 1)) / log(2.0)
		var note := roundi(12.0 * log(Sfx.combo_pitch(count)) / log(2.0)) % 12
		t.check(roundi(steps) in [2, 3] and note in [0, 2, 4, 7, 9], "combo %d is the next note of the pentatonic scale" % count)
	t.check(is_equal_approx(Sfx.combo_pitch(11), 4.0) and Sfx.combo_pitch(40) == Sfx.combo_pitch(11), "the climb stops two octaves up")


func _burst(t: Node) -> void:
	var r := Round.new(Board.new(), load("res://data/balance.tres"), 1)
	Sfx.connect_round(r)
	await t.tree().create_timer(0.12).timeout
	var got := await _hear(t, func() -> void:
		for i in 64:
			r.brick_broken.emit(Brick.new(0), Round.Cause.BLAST, Vector2.RIGHT, 1)
		t.check(heard.size() == 1, "the first of a burst sounds at once, the rest wait"))
	t.check(got.size() == Sfx.VOICES, "64 breaks in one frame give %d voices, not %d" % [Sfx.VOICES, got.size()])
	for i in range(1, heard.size()):
		t.check(heard[i][3] - heard[0][3] >= i * Sfx.STAGGER * 1e6, "voice %d of a burst starts at least %d staggers after the first (%s)" % [i, i, heard.map(func(h: Array) -> int: return h[3])])
	var players := Sfx.find_children("*", "AudioStreamPlayer", false, false).filter(func(p: AudioStreamPlayer) -> bool:
		return p.stream.resource_path.ends_with("brick_break.wav"))
	t.check(players.size() <= Sfx.VOICES, "one cue never has more than %d players" % Sfx.VOICES)
	# A cue with a GAP: eight hits on the boss in one frame are one sound, and the next after the gap sounds.
	for n in 2:
		got = await _hear(t, func() -> void:
			for i in 8:
				Sfx.play(Sfx.BOOSTER_SHOT_BLAST))
		t.check(got == [Sfx.BOOSTER_SHOT_BLAST], "eight boss hits in one frame play BOOSTER_SHOT_BLAST once, and again after its gap (heard %s)" % [got])
	# A cascade: every proc's cue has a gap, so 30 of each in one frame are one sound each, and the climb is untouched.
	for cue: StringName in [Sfx.EXPLOSION, Sfx.CHAIN_LIGHTNING, Sfx.FRAG, Sfx.BURN]:
		t.check(Sfx.GAP.has(cue) and Sfx.GAP[cue] < Round.CHAIN_DELAY, "%s has a gap, shorter than a chain's step" % cue)
	got = await _hear(t, func() -> void:
		for i in 30:
			for cue: StringName in [Sfx.EXPLOSION, Sfx.CHAIN_LIGHTNING, Sfx.FRAG, Sfx.BURN]:
				Sfx.play(cue))
	t.check(got.size() == 4, "a cascade of 120 proc plays in one frame sounds 4 times (heard %s)" % [got])
	r.over = true
	await t.tree().process_frame


func _buttons(t: Node) -> void:
	var b := Button.new()
	t.add_child(b)
	t.check(await _hear(t, func() -> void: b.pressed.emit()) == [Sfx.CLICK], "a button clicks when pressed")
	t.remove_child(b)
	t.add_child(b)
	t.check(await _hear(t, func() -> void: b.pressed.emit()) == [Sfx.CLICK], "a button that left and re-entered the tree clicks once")
	b.add_to_group(Sfx.QUIET)
	t.check(await _hear(t, func() -> void: b.pressed.emit()) == [], "a button put in QUIET after it entered the tree does not click")
	b.free()


## The music's rules as pure functions: the eight volumes a screen and a combo count ask for, and one step of the
## follow toward them.
func _music_rules(t: Node) -> void:
	t.check(Sfx.music_targets(&"upgrades", 0) == [1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "Upgrades: the bed alone")
	t.check(Sfx.music_targets(&"calm", 0) == [1.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "calm: the bed and the hat")
	t.check(Sfx.music_targets(&"summary", 0) == Sfx.music_targets(&"calm", 0), "the Summary: calm")
	t.check(Sfx.music_targets(&"play", 0) == [1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0], "Play with no combo: the four base stems, no heat")
	var warm := Sfx.music_targets(&"play", 5)
	t.check(is_equal_approx(warm[4], 0.18) and warm.slice(5) == [0.0, 0.0, 0.0], "a combo of 5 brings in the arp alone (%s)" % [warm])
	t.check(Sfx.music_targets(&"play", 160) == [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0], "a combo of 160: every layer at full")
	t.check(Sfx.music_targets(&"play", 999) == Sfx.music_targets(&"play", 160), "past 160 the heat stays at its top")
	for screen: StringName in [&"upgrades", &"calm", &"summary"]:
		t.check(Sfx.music_targets(screen, 160).slice(4) == [0.0, 0.0, 0.0, 0.0], "no heat on %s, whatever the combo" % screen)

	var zero: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	var full: Array[float] = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]
	var up := Sfx.music_step(zero, full, 0.12)
	t.check(is_equal_approx(up[0], 1.0 - exp(-1.0)), "a base stem rises with a time constant of 0.12 s (%.3f)" % up[0])
	t.check(is_equal_approx(up[4], 1.0 - exp(-0.12 / 0.08)), "the arp rises over its rise_seconds (%.3f)" % up[4])
	var down := Sfx.music_step(full, zero, 0.4)
	t.check(is_equal_approx(down[4], exp(-1.0)), "the arp falls over its fall_seconds, 0.4 s (%.3f)" % down[4])
	t.check(is_equal_approx(down[0], exp(-0.4 / 0.12)), "a base stem falls as it rises")
	var frame := Sfx.music_step(zero, full, 1.0 / 60.0)
	t.check(frame.all(func(v: float) -> bool: return v > 0.0 and v < 0.5), "one frame moves every volume part of the way, never all of it (%s)" % [frame])


## The payoff: the tier whose from_count is the highest at or under the count, nothing under the lowest; one at a time.
func _payoff(t: Node) -> void:
	var tiers: Array = (load(Sfx.MUSIC_DIR.path_join("manifest.json")) as JSON).data.payoff.tiers
	var cue := func(i: int) -> Array: return [StringName((tiers[i].file as String).get_basename())]
	for want: Array in [[4, []], [5, cue.call(0)], [24, cue.call(0)], [25, cue.call(1)], [59, cue.call(1)],
			[60, cue.call(2)], [120, cue.call(3)], [999, cue.call(3)]]:
		var got := await _hear(t, func() -> void: Sfx.payoff(want[0]))
		t.check(got == want[1], "a combo ending at %d pays %s (heard %s)" % [want[0], want[1], got])
	heard.clear()
	Sfx.payoff(30)
	Sfx.payoff(130)
	var player: AudioStreamPlayer = heard[1][4] if heard.size() == 2 else null
	t.check(player != null and heard[0][4] == player and player.stream.resource_path.get_file() == tiers[3].file,
			"a new payoff stops the one still sounding: one player, now on the newest")
	player.stop()


## The hooks, through the real Main: which level's piece plays and which screen its base stems follow.
func _music(t: Node) -> void:
	var main := (load("res://src/main.tscn") as PackedScene).instantiate()
	t.add_child(main)
	await t.tree().process_frame
	t.check(Sfx.music_level == 1 and Sfx.music_screen == &"upgrades", "a fresh save's menu plays level 1's bed")
	var piece := _piece()
	t.check(piece != null and piece.bus == Settings.BUS_MUSIC and piece.playing, "the piece plays on the music bus")
	t.check(piece != null and (piece.stream as AudioStreamSynchronized).stream_count == 8, "the piece is eight stems locked together")
	await t.tree().create_timer(0.6).timeout
	t.check(_near(Sfx.music_targets(&"upgrades", 0)), "the volumes follow their targets (%s)" % [Sfx.gains])
	var stream := piece.stream

	Progress.unlocked = 2
	Main.show_settings()
	t.check(Sfx.music_level == 1 and Sfx.music_screen == &"upgrades", "Settings changes nothing")
	Main.show_menu()
	t.check(Sfx.music_level == 2 and _piece().stream != stream, "the menu plays the highest level unlocked, from its top")
	Progress.unlocked = 11
	Main.show_settings()
	Main.show_menu()
	t.check(Sfx.music_level == 10, "once the last level is cleared, the last level's")

	Progress.unlocked = 2
	Main.show_hub()
	await t.tree().process_frame  # the level dialog sets the music deferred
	var levels: LevelDialog = main.find_child("Levels", true, false)
	t.check(Sfx.music_level == 2 and Sfx.music_screen == &"upgrades", "the hub plays the bed of the level picked")
	levels.pick(1)
	await t.tree().process_frame
	t.check(Sfx.music_level == 1, "picking another level plays its bed")
	levels.pick(3)
	await t.tree().process_frame
	t.check(levels.level == 1 and Sfx.music_level == 1, "a locked level can't be picked")
	levels.pick(2)
	await t.tree().process_frame
	stream = _piece().stream

	var level := Main.show_level(1)
	t.check(Sfx.music_level == 1 and Sfx.music_screen == &"play" and Sfx.combo == 0, "a level opens on its own piece, the play mix, no combo yet")
	t.check(_piece().stream != stream, "a level other than the one playing starts from its top")
	stream = _piece().stream
	level.start(1)
	t.check(Sfx.gains[2] < 0.5, "the drums do not jump in")
	level.round.combo_changed.emit(30, 7)
	t.check(Sfx.combo == 30 and Sfx.music_targets(Sfx.music_screen, Sfx.combo)[5] > 0.0, "the combo heats the music")
	level.pause(true)
	t.check(Sfx.music_screen == &"calm", "pause: the calm mix, and so no heat")
	level.pause(false)
	t.check(Sfx.music_screen == &"play", "resume: the play mix again")
	level.round.combo_changed.emit(0, 1)
	t.check(Sfx.combo == 0, "a combo's end is a count of 0 at once")
	(level.find_child("Summary", true, false) as LevelSummary).open(level.round, Levels.read(1), false)
	t.check(Sfx.music_screen == &"summary", "the Summary: the summary mix")
	t.check(_piece().stream == stream, "through Play, pause, Retry and the Summary of one level the piece carries on")
	level.round.over = true
	Main.show_hub()
	await t.tree().process_frame
	t.check(Sfx.music_level == 2 and Sfx.music_screen == &"upgrades", "back to the hub: the bed of the level it shows")
	main.free()


## The player of the level's piece.
func _piece() -> AudioStreamPlayer:
	for p: AudioStreamPlayer in Sfx.find_children("*", "AudioStreamPlayer", false, false):
		if p.stream is AudioStreamSynchronized:
			return p
	return null


func _near(want: Array[float]) -> bool:
	for i in want.size():
		if absf(Sfx.gains[i] - want[i]) > 0.02:
			return false
	return true


## The music files (assets/audio/music/gen.js) against their manifest: a level's eight stems are one length and
## loop from 0, the payoffs do not loop, and each level's Play mix at full heat, decoded by Godot in one
## AudioStreamSynchronized as the game plays it, peaks where the manifest says (Vorbis moves a peak a little).
func _music_files(t: Node) -> void:
	const DIR := "res://assets/audio/music"
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR.path_join("manifest.json")))
	var rate: float = m.sample_rate
	var full: Array = m.heat.layers.map(func(l: Dictionary) -> float: return l.gain_by_count[-1])
	t.check(m.levels.size() == 10 and m.payoff.tiers.size() == 4, "the manifest has ten levels and four payoffs")
	for level: Dictionary in m.levels:
		var title := Levels.read(int(level.level)).title
		t.check(level.name == title, "level %d plays its pattern's piece (%s, not %s)" % [level.level, title, level.name])
		var sync := AudioStreamSynchronized.new()
		var parts: Array = level.stems + level.heat
		sync.stream_count = parts.size()
		t.check(parts.size() == 8, "level %d has eight files" % level.level)
		for i in parts.size():
			var s := load(DIR.path_join(parts[i].file)) as AudioStreamOggVorbis
			t.check(s != null, "%s loads as an Ogg" % parts[i].file)
			if s == null:
				return
			t.check(absf(s.get_length() * rate - level.samples) < 1.0, "%s is %d samples long (%.1f)" % [parts[i].file, level.samples, s.get_length() * rate])
			t.check(s.has_loop() and s.get_loop_offset() == 0.0, "%s loops from its start" % parts[i].file)
			sync.set_sync_stream(i, s)
			sync.set_sync_stream_volume(i, 0.0 if i < 4 else linear_to_db(full[i - 4]))
		var peak := _peak(sync, int(level.samples))
		var want: float = level.mix_peak_by_count["160"]
		# Vorbis at q3 lifts a mix's peak a little; most in Teeth's (0.687 to 0.741), whose stabs stand in silence.
		t.check(peak < want + 0.06 and peak < 0.9, "level %d's Play mix at full heat peaks at %.3f (the manifest says %.3f)" % [level.level, peak, want])
	for tier: Dictionary in m.payoff.tiers:
		var s := load(DIR.path_join(tier.file)) as AudioStreamOggVorbis
		t.check(s != null and not s.has_loop() and absf(s.get_length() - tier.seconds) < 0.001, "%s loads, lasts %.1f s and does not loop" % [tier.file, tier.seconds])
		if s != null:
			var peak := _peak(s, int(tier.seconds * rate))
			t.check(peak < tier.peak + 0.03 and peak < 0.9, "%s peaks at %.3f (the manifest says %.3f)" % [tier.file, peak, tier.peak])


## The loudest sample of `stream`'s first `frames` frames, as Godot decodes and mixes it.
func _peak(stream: AudioStream, frames: int) -> float:
	var pb := stream.instantiate_playback()
	pb.start()
	var peak := 0.0
	while frames > 0:
		var f := pb.mix_audio(1.0, mini(frames, 65536)).to_byte_array().to_float32_array()
		if f.is_empty():
			break
		frames -= f.size() / 2
		f.sort()
		peak = maxf(peak, maxf(-f[0], f[-1]))
	pb.stop()
	return peak
