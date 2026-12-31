extends Control
## The level screen: one level, from Play to the Summary, and into a new round on Retry
## (docs/design/overview.md). Play (src/play.gd) makes one for every visit and frees it on the
## way back to the hub.
##
## It owns the clock and the phase and nothing of the rules: it builds a Round, steps it on the physics tick,
## and hands it to the nodes that show it.
##   Arena     arena.gd      the board, the paddle, the balls; and Fx, last
##   Hud       hud.gd        the top bar: combo, coins (and this screen's pause button, left)
##   Summary   summary.gd    the result, Retry or Next, Upgrades
##
## PLAY opens at once (start()): a new round on a new seed, stepped from the first tick, with the ball on the
## paddle until a click or Space launches it (Round.hold, Round.launch); until then only the paddle moves. A ball
## come back (Round, RESPAWN) waits and goes the same way while play goes on. Esc, the pause button at the top
## bar's left, or the window losing focus, pauses it
## (pause()): Resume, Retry or Upgrades, and leaving that way pays nothing. The paddle goes where the last thing
## the player used says: a held key (W/S, the arrows) moves it, the mouse's height draws it, both at paddle speed.
## A key takes over at once, and the mouse takes it back only by moving, so a key player's paddle stays where it
## was left and a resting mouse never pulls it away.
## SUMMARY pays the round, once, as it ends, and shows the result: at once, or once the cash-out of a combo still
## running at the end has landed (LevelHud.CASH_END). Once the game is won, the first way out of a Summary opens
## the end of the game instead, once (_ending).

enum Phase { PLAY, SUMMARY }

## How far the mouse has to move up or down, in screen pixels, to take the paddle back from the keys.
const MOUSE_WAKES := 4.0
## Seconds of play a ball come back waits unfired before the hint to fire it (Hints.UNFIRED).
const UNFIRED := 5.0

## Play sets this before the scene enters the tree (see play.gd for these four members).
var level := 1
## The round on screen: the one Play steps, then the one the Summary reports.
var round: Round
var fx: Fx
var phase := Phase.PLAY
## True while Play is paused: the round does not step and the arena holds still under the pause panel.
var paused := false

var _data: LevelData
var _stats: Balance
var _by_mouse := false
var _mouse_y := 0.0
## The mouse's height when the keys last had the paddle.
var _mouse_rest := 0.0
var _pause_panel: Control
var _pause_button := Button.new()
## The ball come back waiting on the paddle (Round, RESPAWN), and the seconds of play it has waited.
var _back: Ball
var _back_for := 0.0

@onready var _arena: LevelArena = $Arena
@onready var _hud: LevelHud = $Hud
@onready var _summary: LevelSummary = $Summary


func _ready() -> void:
	fx = _arena.fx
	_hud.smashed.connect(fx.kick)  # the HUD's cash-out asks Fx for its bloom and shake
	_hud.cashed.connect(Sfx.payoff)  # and its sound (Jackpot) starts with it, the hit and coins baked in at CASH_NUMBER, CASH_LAND
	_data = Levels.read(level)
	Fx.use_look(_data.look)  # the level's look, from its pattern; Retry keeps one changed by hand (src/debug/looks.gd)
	_arena.level = _data
	_stats = Progress.snapshot()
	_summary.retry_pressed.connect(_on_retry)
	_summary.next_pressed.connect(_next)
	_summary.back_pressed.connect(_leave)
	_build_pause()
	start()


## The whole screen in the level's tint (Palette.tint), behind everything (LevelArena, BACKDROP).
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.tint(_data.tint)[0])


## Starts a new round on `with_seed`, or on a new one (-1), and puts it on screen, all before it returns: the
## level opens with this, Retry calls it, and a test may call it again to play a seed of its own (see play.gd).
func start(with_seed := -1) -> void:
	fx.clear()
	_summary.close()
	phase = Phase.PLAY
	Sfx.music(level, &"play")
	round = Round.new(_data.board, _stats, randi() if with_seed == -1 else with_seed)
	round.hold()
	_arena.show_round(round)
	_hud.show_round(round)
	_pause_button.show()
	round.ended.connect(_on_ended)
	fx.watch(round)
	Sfx.connect_round(round)
	Hints.moment(Hints.WAITING, _hint_ctx())
	_by_mouse = false
	_mouse_rest = _mouse_y


func _physics_process(delta: float) -> void:
	_arena.remember()
	if phase == Phase.PLAY and not fx.frozen and not paused:
		round.step(delta, _paddle_target())
		_come_back(delta)


## Tells the hints when a ball has come back to the paddle mid-round, and once it has waited UNFIRED s unfired.
func _come_back(delta: float) -> void:
	if round.waiting == null or round.held:
		_back = null
	elif round.waiting != _back:
		_back = round.waiting
		_back_for = 0.0
		Hints.moment(Hints.RESPAWNED, _hint_ctx())
	elif _back_for < UNFIRED:
		_back_for += delta
		if _back_for >= UNFIRED:
			Hints.moment(Hints.UNFIRED, _hint_ctx())


func _input(event: InputEvent) -> void:
	# Main clears hover with a motion to Main.AWAY when the pointer leaves the window. That is not the player's
	# aim: the paddle keeps the last height the pointer had inside. Every other motion steers, also one outside
	# the frame: a wide screen's bars, or the left edge, which the CRT's curve puts a few pixels outside.
	if event is InputEventMouseMotion and event.position != Main.AWAY:
		_mouse_y = (make_input_local(event) as InputEventMouseMotion).position.y
		if absf(_mouse_y - _mouse_rest) >= MOUSE_WAKES:
			_by_mouse = true
	# Here, not in _unhandled_input: the screen's Controls take clicks before that sees them.
	var b := event as InputEventMouseButton
	if b and b.pressed and b.button_index == MOUSE_BUTTON_LEFT and phase == Phase.PLAY and round.waiting and not paused \
			and get_viewport().gui_get_hovered_control() != _pause_button:
		get_viewport().set_input_as_handled()
		round.launch()
		Hints.moment(Hints.CLICKED)
		Hints.moment(Hints.FIRED)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and phase == Phase.PLAY:
		get_viewport().set_input_as_handled()
		pause(not paused)
	elif event.is_action_pressed(&"ui_cancel"):
		_leave()
	elif event.is_action_pressed(&"ui_accept") and phase == Phase.PLAY and round.waiting and not paused:
		get_viewport().set_input_as_handled()
		round.launch()
		Hints.moment(Hints.FIRED)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pause(true)


## Pauses Play, or resumes it. Paused, the round does not step, the arena and its effects (Fx is in it) hold
## still, and a panel over the arena offers Resume, Retry and Upgrades. Retry and Upgrades drop the round
## unpaid. Pausing does nothing outside Play.
func pause(on: bool) -> void:
	if on == paused or (on and phase != Phase.PLAY):
		return
	paused = on
	Sfx.music(level, &"calm" if on else &"play")  # paused: the calm mix, so the heat falls away
	_arena.process_mode = PROCESS_MODE_DISABLED if on else PROCESS_MODE_INHERIT
	_pause_panel.visible = on
	if on:
		(_pause_panel.find_child("Resume", true, false) as Button).grab_focus()  # so Enter or Space resumes
	else:
		_by_mouse = false  # the paddle waits for the mouse to move, not for where it went to click Resume
		_mouse_rest = _mouse_y


## The pause button, and the pause panel, hidden. Built once: pause() can come from a notification the tree is
## still handing out, and a node can take no new children then.
func _build_pause() -> void:
	# Where the other screens have their back button (UiTopBar.BACK), and like it takes no focus. It toggles, as Esc does.
	_pause_button.name = "PauseButton"
	_pause_button.theme_type_variation = &"IconButton"
	_pause_button.icon = UiTheme.icon(UiGlyph.Shape.PAUSE, 22)
	_pause_button.accessibility_name = "Pause"
	_pause_button.focus_mode = FOCUS_NONE
	_pause_button.position = UiTopBar.BACK
	_pause_button.z_index = 100
	_pause_button.pressed.connect(func() -> void: pause(not paused))
	add_child(_pause_button)
	_pause_panel = CenterContainer.new()
	_pause_panel.name = "Pause"
	_pause_panel.visible = false
	_pause_panel.z_index = 100
	_pause_panel.position = LevelArena.FRAME.position
	_pause_panel.size = LevelArena.FRAME.size
	add_child(_pause_panel)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 480
	_pause_panel.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 10)
	panel.add_child(box)
	var title := Label.new()
	title.theme_type_variation = &"Title"
	title.text = "PAUSED"
	box.add_child(title)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 12)
	box.add_child(buttons)
	for b: Array in [["Resume", pause.bind(false)], ["Retry", _retry], ["Upgrades", _quit]]:
		var button := Button.new()
		button.name = b[0]
		button.text = (b[0] as String).to_upper()
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.pressed.connect(b[1])
		buttons.add_child(button)
	UiTheme.selection(buttons.get_children())


## The pause panel's Retry: the round is dropped, unpaid, and a new one starts.
func _retry() -> void:
	PlayLog.add(level, round)  # left: the round is dropped
	pause(false)
	start()


## The pause panel's Upgrades: the round is dropped, not ended: nothing is paid.
func _quit() -> void:
	PlayLog.add(level, round)
	pause(false)
	_leave()


## The Summary's Retry: a new round.
func _on_retry() -> void:
	if not _ending():
		start()


func _on_ended(_reason: Round.End) -> void:
	phase = Phase.SUMMARY
	var before := Progress.unlocked
	Progress.finish_round(level, round.coins, round.tally.cleared, round.tally.gold)
	_hud.show_round(round)
	_pause_button.hide()  # the Summary's back button takes its place
	# The last level's first clear raises `unlocked` too (it is how the win is saved), but opens no level.
	var ctx := _hint_ctx()
	ctx.cleared = round.tally.cleared
	ctx.first_clear = Progress.unlocked > before
	ctx.reason = round.reason
	PlayLog.add(level, round, ctx.first_clear)
	# A combo still running is paid with its cash-out (docs/art.md, "HUD numbers"), and the Summary's panel waits
	# for it to land: it shows LevelHud.CASH_END after the end, not LevelSummary.DELAY. The round is paid already,
	# so leaving meanwhile (Esc) loses nothing. The tween is this screen's: it goes when the screen does.
	# A boss's kill plays out first: its explosion and its drop (LevelHud.boss_end).
	var wait := LevelHud.CASH_END if _hud.cashes_at_end() else 0.0
	if round.boss and round.boss.hp <= 0:
		wait = maxf(wait, _hud.boss_end())
	if wait > LevelSummary.DELAY:
		create_tween().tween_callback(_open_summary.bind(ctx)).set_delay(wait - LevelSummary.DELAY)
	else:
		_open_summary(ctx)


func _open_summary(ctx: Dictionary) -> void:
	Hints.moment(Hints.SUMMARY, ctx)  # first, so the Summary reads its hint as it opens
	_summary.open(round, _data, ctx.first_clear)


## Back to the hub: from the Summary, or from the pause panel's Upgrades during Play.
func _leave() -> void:
	if _ending():
		return
	get_viewport().set_input_as_handled()  # or the hub gets the same Esc and goes on to the main menu
	fx.clear()
	Main.show_hub()


## The Summary's Next, after a clear: the next level, in a new level screen.
func _next() -> void:
	if _ending():
		return
	fx.clear()
	Main.show_level(level + 1)


## The end of the game (EndScreen): once it is won, the first way out of a Summary (Retry, Next, Upgrades, the
## back button or Esc) opens it in place of where that was going, once. True if it did.
func _ending() -> bool:
	if phase != Phase.SUMMARY or not EndScreen.take():
		return false
	get_viewport().set_input_as_handled()  # or the end screen gets the same Esc and goes on to the hub
	fx.clear()
	Main.show_end()
	return true


## Where the paddle's centre should go, in units (Round.step).
func _paddle_target() -> float:
	var keys := Input.get_axis(&"paddle_up", &"paddle_down")
	if keys != 0.0:
		_by_mouse = false
		_mouse_rest = _mouse_y
		return signf(keys) * INF
	# The mouse is read in this screen's own pixels, not the Arena's, so a screen shake does not move the target.
	return _arena.to_units(Vector2(0.0, _mouse_y)).y if _by_mouse else round.paddle.y


## What a moment tells the hints (Hints, MOMENTS): the level and the round's stats. The stats, not the round: a
## place keeps its ctx while its hint shows, after the player has left the level.
func _hint_ctx() -> Dictionary:
	return {level = level, stats = _stats}
