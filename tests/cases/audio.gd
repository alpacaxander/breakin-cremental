extends RefCounted
## The audio lane: the files by their numbers, and Sfx's wiring. Nobody has listened to these sounds; the numbers
## below are what stands in for an ear (assets/audio/demo.html is where to judge them).

## Cues fired many times a second in play or in menus: short, so a run of them does not smear.
const RAPID := [&"paddle_hit", &"wall_bounce", &"brick_hit", &"brick_break", &"bumper", &"booster", &"splitter",
		&"zap", &"low_timer_tick", &"tally_tick", &"click", &"place_item", &"valve_bounce", &"valve_pass", &"cannon_fire",
		&"shot_pierce", &"booster_shot_blast", &"pierce", &"ball_catch", &"catch_release"]
## The big cues, with the sine thump and the noise burst under them.
const BIG := [&"explosion", &"level_cleared", &"ball_lost"]

## What Sfx.played reported: [cue, pitch_scale, bus, usec, player].
var heard: Array[Array] = []


func run(t: Node) -> void:
	Sfx.played.connect(_on_played)
	_files(t)
	await _round(t)
	await _splitter(t)
	await _abilities(t)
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
	Kinds.reset()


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
	t.check(files.size() == 32, "there are the thirty-two cue files of audio.md (has %d)" % files.size())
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
	var r := Round.new(Board.new(), null, load("res://data/balance.tres"), 1)
	t.check(await _hear(t, func() -> void: Sfx.connect_round(r)) == [Sfx.ROUND_START], "connect_round plays ROUND_START")

	for want: Array in [[Hit.Surface.WALL, Sfx.WALL_BOUNCE], [Hit.Surface.PADDLE, Sfx.PADDLE_HIT], [Hit.Surface.ITEM, Sfx.BUMPER]]:
		var hit := Hit.new()
		hit.surface = want[0]
		hit.item = Layout.Item.new()
		hit.item.kind = PlaceableKind.new()
		hit.item.kind.cue = Sfx.BUMPER
		t.check(await _hear(t, func() -> void: r.ball_bounced.emit(Ball.new(), hit)) == [want[1]],
				"a bounce off %s plays %s" % [Hit.Surface.find_key(want[0]), want[1]])

	t.check(await _hear(t, func() -> void: r.brick_hit.emit(Vector2i.ZERO, 1, Round.Cause.BALL)) == [Sfx.BRICK_HIT],
			"brick_hit plays BRICK_HIT")

	var brick := Brick.new(0)
	r.combo.count = 3
	t.check(await _hear(t, func() -> void: r.brick_broken.emit(Vector2i.ZERO, brick, Round.Cause.BALL, Vector2.RIGHT, 1)) \
			== [Sfx.BRICK_BREAK], "a plain brick breaking plays BRICK_BREAK alone")
	t.check(is_equal_approx(heard[0][1], Sfx.combo_pitch(3)), "the break is pitched by round.combo.count")

	var gold := BrickKind.new()
	gold.id = &"test_gold"
	gold.cue = Sfx.GOLD_BRICK
	Kinds.add(gold)
	brick.kind = gold.id
	t.check(await _hear(t, func() -> void: r.brick_broken.emit(Vector2i.ZERO, brick, Round.Cause.ZAP, Vector2.LEFT, 5)) \
			== [Sfx.BRICK_BREAK, Sfx.GOLD_BRICK], "a break plays BRICK_BREAK, then its kind's cue")
	Kinds.reset()

	var cells: Array[Vector2i] = [Vector2i.ZERO]
	t.check(await _hear(t, func() -> void: r.exploded.emit(Vector2.ZERO, 64.0, cells)) == [Sfx.EXPLOSION], "exploded plays EXPLOSION")
	t.check(await _hear(t, func() -> void: r.zapped.emit(Vector2i.ZERO, cells)) == [Sfx.ZAP], "zapped plays ZAP")
	t.check(await _hear(t, func() -> void: r.caught.emit(Drop.new())) == [Sfx.CATCH], "caught plays CATCH")
	t.check(await _hear(t, func() -> void: r.dropped.emit(Drop.new())) == [], "a drop being made plays nothing")
	t.check(await _hear(t, func() -> void: r.ball_lost.emit(Ball.new())) == [Sfx.BALL_LOST], "ball_lost plays BALL_LOST")
	t.check(await _hear(t, func() -> void: r.ended.emit(Round.End.TIME)) == [], "running out of time plays nothing")
	t.check(await _hear(t, func() -> void: r.ended.emit(Round.End.CLEARED)) == [Sfx.LEVEL_CLEARED], "a clear plays LEVEL_CLEARED")

	# The low timer: stats.low_time is 5, so crossing 5, 4, ... ticks and crossing 7 does not.
	var ticks := []
	for left: float in [7.5, 6.2, 4.9, 4.5, 3.9, 3.1, 0.5, 0.0]:
		ticks.append((await _hear(t, func() -> void: r.time_left = left)).size())
	t.check(ticks == [0, 0, 1, 0, 1, 0, 1, 0], "LOW_TIMER_TICK sounds once per whole second crossed at or under low_time (%s)" % [ticks])

	# Black Holes: a capture, a launch out of the hole it went into, and a Wormhole's (another hole, and a copy).
	var hole := Layout.Item.new()
	hole.kind = Kinds.of(&"black_hole")
	var other := Layout.Item.new()
	other.kind = hole.kind
	var got := await _hear(t, func() -> void: r.hole_captured.emit(hole, Ball.new()))
	t.check(got == [Sfx.BLACK_HOLE_CAPTURE], "a capture plays BLACK_HOLE_CAPTURE (heard %s)" % [got])
	got = await _hear(t, func() -> void: r.hole_launched.emit(Ball.new(), hole, hole, false))
	t.check(got == [Sfx.BLACK_HOLE_LAUNCH], "a ball out of the hole it went into plays BLACK_HOLE_LAUNCH (heard %s)" % [got])
	got = await _hear(t, func() -> void: r.hole_launched.emit(Ball.new(), hole, other, false))
	t.check(got == [Sfx.WORMHOLE], "a ball out of another hole plays WORMHOLE (heard %s)" % [got])
	got = await _hear(t, func() -> void: r.hole_launched.emit(Ball.new(), hole, hole, true))
	t.check(got == [Sfx.WORMHOLE], "a Wormhole copy plays WORMHOLE, not SPLITTER (heard %s)" % [got])
	r.over = true
	await t.tree().process_frame


## The Splitter's cue is the sound of a ball splitting, so it follows ball_added and not the break: a real round
## with the real kind, one Splitter broken by a blast and one by a ball.
func _splitter(t: Node) -> void:
	var stats: Balance = (load("res://data/balance.tres") as Balance).copy()
	stats.put(&"splitter_count", 2)
	var layout := Layout.new()
	for cell: Vector2i in [Vector2i(20, 2), Vector2i(30, 2)]:
		var item := Layout.Item.new()
		item.kind = Kinds.of(&"splitter")
		item.cell = cell
		layout.add(item)
	var r := Round.new(Board.new(), layout, stats, 1)
	await _hear(t, func() -> void: Sfx.connect_round(r))
	var got := await _hear(t, func() -> void: r.hit_brick(Vector2i(20, 2), Round.Cause.BLAST, Vector2.RIGHT))
	t.check(got == [Sfx.BRICK_BREAK] and r.balls.size() == 1, "a Splitter broken by a blast splits no ball and plays no SPLITTER (heard %s)" % [got])
	var into := Vector2(1, 1).normalized()  # the way the ball was moving when it hit
	got = await _hear(t, func() -> void: r.hit_brick(Vector2i(30, 2), Round.Cause.BALL, into, r.balls[0]))
	t.check(got == [Sfx.BRICK_BREAK, Sfx.SPLITTER] and r.balls.size() == 2, "a Splitter broken by a ball splits it and plays SPLITTER once (heard %s)" % [got])
	t.check(r.balls[1].dir.is_equal_approx(into) and r.balls[1].pos == r.balls[0].pos, "the new ball starts at the first and carries on the way it came in")
	r.over = true
	await t.tree().process_frame


## The ability system in a real round on level 1: a Power Brick's break plays its kind's cue (SPLITTER), its
## drop is caught with CATCH, and a whole-row Zap and a blast each play their cue once over a burst of breaks
## that the voice cap holds to VOICES.
func _abilities(t: Node) -> void:
	var stats: Balance = (load("res://data/balance.tres") as Balance).copy()
	stats.put(&"power_count", 1)
	stats.put(&"zap_count", 1)
	stats.zap_range = 64.0
	var r := Round.new(Levels.read(1).board, null, stats, 1)
	await _hear(t, func() -> void: Sfx.connect_round(r))
	var power: Vector2i = r.board.bricks.keys().filter(func(c: Vector2i) -> bool: return r.board.brick(c).kind == &"power")[0]
	var got := await _hear(t, func() -> void: r.hit_brick(power, Round.Cause.BALL, Vector2.RIGHT))
	t.check(got == [Sfx.BRICK_BREAK, Sfx.SPLITTER] and r.drops.size() == 1, "a Power Brick breaking plays its kind's cue, SPLITTER, and drops (heard %s)" % [got])
	r.drops[0].pos = r.paddle.rect(r.board.size().y).get_center()
	got = await _hear(t, func() -> void: r.step(1.0 / 120.0, r.paddle.y))
	t.check(got.count(Sfx.CATCH) == 1 and r.drops.is_empty(), "the paddle catching it plays CATCH once (heard %s)" % [got])
	got = await _hear(t, func() -> void: r.zap(power))
	t.check(got.count(Sfx.ZAP) == 1 and got.count(Sfx.BRICK_BREAK) >= 1 and got.count(Sfx.BRICK_BREAK) <= Sfx.VOICES, "a whole-row Zap plays ZAP once, and its breaks at most %d voices (heard %s)" % [Sfx.VOICES, got])
	got = await _hear(t, func() -> void: r.blast(power, 128.0))
	t.check(got.count(Sfx.EXPLOSION) == 1 and got.count(Sfx.BRICK_BREAK) <= Sfx.VOICES, "a blast plays EXPLOSION once (heard %s)" % [got])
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
	var r := Round.new(Board.new(), null, load("res://data/balance.tres"), 1)
	Sfx.connect_round(r)
	await t.tree().create_timer(0.12).timeout
	var got := await _hear(t, func() -> void:
		for i in 64:
			r.brick_broken.emit(Vector2i(i, 0), Brick.new(0), Round.Cause.ZAP, Vector2.RIGHT, 1)
		t.check(heard.size() == 1, "the first of a burst sounds at once, the rest wait"))
	t.check(got.size() == Sfx.VOICES, "64 breaks in one frame give %d voices, not %d" % [Sfx.VOICES, got.size()])
	for i in range(1, heard.size()):
		t.check(heard[i][3] - heard[0][3] >= i * Sfx.STAGGER * 1e6, "voice %d of a burst starts at least %d staggers after the first (%s)" % [i, i, heard.map(func(h: Array) -> int: return h[3])])
	var players := Sfx.find_children("*", "AudioStreamPlayer", false, false).filter(func(p: AudioStreamPlayer) -> bool:
		return p.stream.resource_path.ends_with("brick_break.wav"))
	t.check(players.size() <= Sfx.VOICES, "one cue never has more than %d players" % Sfx.VOICES)
	# A cue with a GAP: a pierce through eight bricks in one frame is one sound, and the next after the gap sounds.
	for n in 2:
		got = await _hear(t, func() -> void:
			for i in 8:
				r.pierced.emit(Ball.new(), Vector2i(i, 0)))
		t.check(got == [Sfx.PIERCE], "eight pierces in one frame play PIERCE once, and again after its gap (heard %s)" % [got])
	got = await _hear(t, func() -> void: r.ball_caught.emit(Ball.new()))
	t.check(got == [Sfx.BALL_CATCH], "a ball caught plays BALL_CATCH (heard %s)" % [got])
	got = await _hear(t, func() -> void: r.released.emit(Ball.new()))
	t.check(got == [Sfx.CATCH_RELEASE], "a ball released plays CATCH_RELEASE (heard %s)" % [got])
	# The Valve: its bounce plays VALVE_BOUNCE, a shot's too, and not the item's cue (it has none); a pass has a GAP.
	var valve := Layout.Item.new()
	valve.kind = Kinds.of(&"valve")
	var off := Hit.new()
	off.surface = Hit.Surface.ITEM
	off.item = valve
	got = await _hear(t, func() -> void:
		r.ball_bounced.emit(Ball.new(), off)
		r.valve_bounced.emit(valve, Shot.new(), off))
	t.check(got == [Sfx.VALVE_BOUNCE], "a bounce off a Valve plays VALVE_BOUNCE once, from valve_bounced (heard %s)" % [got])
	for n in 2:
		got = await _hear(t, func() -> void:
			for i in 4:
				r.valve_passed.emit(valve, Ball.new()))
		t.check(got == [Sfx.VALVE_PASS], "four passes in one frame play VALVE_PASS once, and again after its gap (heard %s)" % [got])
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
	t.check(Sfx.music_targets(&"setup", 0) == [1.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "Setup: the bed and the hat")
	t.check(Sfx.music_targets(&"summary", 0) == Sfx.music_targets(&"setup", 0), "the Summary: as Setup")
	t.check(Sfx.music_targets(&"play", 0) == [1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0], "Play with no combo: the four base stems, no heat")
	var warm := Sfx.music_targets(&"play", 5)
	t.check(is_equal_approx(warm[4], 0.18) and warm.slice(5) == [0.0, 0.0, 0.0], "a combo of 5 brings in the arp alone (%s)" % [warm])
	t.check(Sfx.music_targets(&"play", 160) == [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0], "a combo of 160: every layer at full")
	t.check(Sfx.music_targets(&"play", 999) == Sfx.music_targets(&"play", 160), "past 160 the heat stays at its top")
	for screen: StringName in [&"upgrades", &"setup", &"summary"]:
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
	Progress.unlocked = 4
	Main.show_settings()
	Main.show_menu()
	t.check(Sfx.music_level == 3, "once the last level is cleared, the last level's")

	Progress.unlocked = 2
	Main.show_hub()
	await t.tree().process_frame  # the level panel sets the music deferred
	var levels: Control = main.find_child("Levels", true, false)
	t.check(Sfx.music_level == 2 and Sfx.music_screen == &"upgrades", "the hub plays the bed of the level on show")
	(levels.get_node("%Prev") as Button).pressed.emit()
	await t.tree().process_frame
	t.check(Sfx.music_level == 1, "picking another level plays its bed")
	(levels.get_node("%Next") as Button).pressed.emit()
	(levels.get_node("%Next") as Button).pressed.emit()
	await t.tree().process_frame
	t.check(levels.level == 3 and Sfx.music_level == 2, "a locked level on show plays the highest unlocked")
	stream = _piece().stream

	var level := Main.show_level(1)
	t.check(Sfx.music_level == 1 and Sfx.music_screen == &"setup", "Setup: its level, the setup mix")
	t.check(_piece().stream != stream, "a level other than the one playing starts from its top")
	stream = _piece().stream
	level.start(1)
	t.check(Sfx.music_screen == &"play" and Sfx.combo == 0, "Play: the play mix, no combo yet")
	t.check(Sfx.gains[2] < 0.5, "the drums do not jump in")
	level.round.combo_changed.emit(30, 7)
	t.check(Sfx.combo == 30 and Sfx.music_targets(Sfx.music_screen, Sfx.combo)[5] > 0.0, "the combo heats the music")
	level.pause(true)
	t.check(Sfx.music_screen == &"setup", "pause: the setup mix, and so no heat")
	level.pause(false)
	t.check(Sfx.music_screen == &"play", "resume: the play mix again")
	level.round.combo_changed.emit(0, 1)
	t.check(Sfx.combo == 0, "a combo's end is a count of 0 at once")
	(level.find_child("Summary", true, false) as LevelSummary).open(level.round, Levels.read(1), false)
	t.check(Sfx.music_screen == &"summary", "the Summary: the summary mix")
	t.check(_piece().stream == stream, "through Setup, Play, pause and the Summary of one level the piece carries on")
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
	t.check(m.levels.size() == 3 and m.payoff.tiers.size() == 4, "the manifest has three levels and four payoffs")
	for level: Dictionary in m.levels:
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
		t.check(peak < want + 0.03 and peak < 0.9, "level %d's Play mix at full heat peaks at %.3f (the manifest says %.3f)" % [level.level, peak, want])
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
