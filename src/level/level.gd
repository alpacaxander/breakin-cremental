extends Control
## The level screen: one level, from Setup through Play to the Summary, and back to Setup on Retry
## (docs/design/overview.md, "Level phases"). Play (src/play.gd) makes one for every visit and frees it on the
## way back to the hub.
##
## It owns the clock and the phase and nothing of the rules: it builds a Round, steps it on the physics tick,
## and hands it to the nodes that show it.
##   Arena     arena.gd      the board, the paddle, the balls, the placed items, the ghost; and Fx, last
##   Hud       hud.gd        time, the ability readout, combo, coins; Play's footer
##   SetupUi   setup_ui.gd   the tray, the placing, Start
##   Summary   summary.gd    the result, Retry or Next, Upgrades
##
## SETUP shows a round that never steps, built from the saved layout and this attempt's seed, so the special
## bricks are already where Play will have them. Every edit saves the layout and builds that round again.
## The keys (not the mouse, which places items) move its paddle, and the ball rides on it (Round.hold).
## PLAY builds it once more and steps it, with the ball still on the paddle until a click or Space launches it
## (Round.launch); until then only the paddle moves and the timer waits. Each charge that comes onto the paddle
## later is fired the same way, carrying the selected ability (Round, CHARGES and ABILITIES). The wheel, Q and E
## (rotate_ccw, rotate_cw) cycle that selection (Round.cycle); this screen keeps it from one round to the next,
## and nothing saves it. Setup reads the same actions to turn items, so each phase reads them only while it is
## the one open. Esc, or the window losing focus, pauses it (pause()):
## Resume, Retry or Upgrades, and leaving that way pays nothing. The paddle goes where the last thing the player
## used says: a held key (W/S, the arrows) moves it, the mouse's height draws it, both at paddle speed. A key
## takes over at once, and the mouse takes it back only by moving, so a key player's paddle stays where it was
## left and a resting mouse never pulls it away.
## SUMMARY pays the round, once, as it ends, and shows the result: at once, or once the cash-out of a combo still
## running at the end has landed (LevelHud.CASH_END). Once the demo is won, the first way out of a Summary opens
## the end of the demo instead, once (_ending).

enum Phase { SETUP, PLAY, SUMMARY }

## How far the mouse has to move up or down, in screen pixels, to take the paddle back from the keys.
const MOUSE_WAKES := 4.0
## The pause panel's line under its buttons, always (O11).
const UNPAID := "Retry or Upgrades ends the round with nothing paid"

## Play sets this before the scene enters the tree (see play.gd for these four members).
var level := 1
## The round on screen: Setup's, then the one Play steps, then the one the Summary reports.
var round: Round
var fx: Fx
var phase := Phase.SETUP
## True while Play is paused: the round does not step and the arena holds still under the pause panel.
var paused := false

var _data: LevelData
var _stats: Balance
## The level's layout as it is being edited. The round is built from it; it is saved on every change.
var _layout: Layout
var _seed := 0
## The ability Play last had selected, &"" before any: every round built here starts on it.
var _ability: StringName = &""
var _by_mouse := false
var _mouse_y := 0.0
## The mouse's height when the keys last had the paddle.
var _mouse_rest := 0.0
var _pause_panel: Control

@onready var _arena: LevelArena = $Arena
@onready var _hud: LevelHud = $Hud
@onready var _setup_ui: LevelSetupUi = $SetupUi
@onready var _summary: LevelSummary = $Summary


func _ready() -> void:
	fx = _arena.fx
	_hud.smashed.connect(fx.kick)  # the HUD's cash-out (G2) asks Fx for its bloom and shake
	_hud.cashed.connect(Sfx.payoff)  # and its sound (Jackpot) starts with it, the hit and coins baked in at CASH_NUMBER, CASH_LAND
	_data = Levels.read(level)
	_arena.level = _data
	_stats = Progress.snapshot()
	_layout = Progress.layout(level).fitted(_data.board, _stats)
	_setup_ui.open(_layout, _data.board, _stats, _arena)
	_setup_ui.edited.connect(_on_edited)
	_setup_ui.start_pressed.connect(start)
	_setup_ui.back_pressed.connect(_leave)
	_summary.retry_pressed.connect(_setup)
	_summary.next_pressed.connect(_next)
	_summary.back_pressed.connect(_leave)
	_build_pause()
	_setup()


## The whole screen in the level's tint (Palette.tint), behind everything (LevelArena, BACKDROP).
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Palette.tint(_data.tint)[0])


## What the Start button does (see play.gd): builds the round from the layout as it is and goes from Setup to
## Play, all before it returns. -1 keeps the seed Setup is showing.
func start(with_seed := -1) -> void:
	if phase != Phase.SETUP:
		return
	_setup_ui.cancel()
	if with_seed != -1:
		_seed = with_seed
	phase = Phase.PLAY
	Sfx.music(level, &"play")
	_setup_ui.hide()
	_build()
	round.ended.connect(_on_ended)
	fx.watch(round)
	Sfx.connect_round(round)
	Hints.connect_round(round)
	Hints.moment(Hints.WAITING, _hint_ctx())
	_by_mouse = false
	_mouse_rest = _mouse_y


func _physics_process(delta: float) -> void:
	_arena.remember()
	if phase == Phase.PLAY and not fx.frozen and not paused:
		round.catching = Input.is_action_pressed(&"catch")
		round.step(delta, _paddle_target())
	elif phase == Phase.SETUP:
		# Keys only: in Setup the mouse places items, and it would drag the paddle to Start's height on a click.
		var keys := Input.get_axis(&"paddle_up", &"paddle_down")
		if keys != 0.0:
			round.move_paddle(delta, signf(keys) * INF)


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
	if b and b.pressed and b.button_index == MOUSE_BUTTON_LEFT and phase == Phase.PLAY and round.face() and not paused:
		get_viewport().set_input_as_handled()
		round.launch()
		Hints.moment(Hints.LAUNCHED)
		Hints.moment(Hints.CLICKED)
	# From the event: a wheel notch is pressed and released within one frame. Setup's tray is hidden in Play, so
	# only this reads them then.
	var steps := int(event.is_action_pressed(&"rotate_cw")) - int(event.is_action_pressed(&"rotate_ccw"))
	if steps != 0 and phase == Phase.PLAY and not paused:
		get_viewport().set_input_as_handled()
		round.cycle(steps)
		_ability = round.ability


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and phase == Phase.PLAY:
		get_viewport().set_input_as_handled()
		pause(not paused)
	elif event.is_action_pressed(&"ui_cancel"):
		_leave()
	elif event.is_action_pressed(&"ui_accept") and phase == Phase.SETUP:
		get_viewport().set_input_as_handled()
		start()
	elif event.is_action_pressed(&"ui_accept") and phase == Phase.PLAY and round.face() and not paused:
		get_viewport().set_input_as_handled()
		round.launch()
		Hints.moment(Hints.LAUNCHED)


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
	Sfx.music(level, &"setup" if on else &"play")  # paused: Setup's mix, so the heat falls away
	_arena.process_mode = PROCESS_MODE_DISABLED if on else PROCESS_MODE_INHERIT
	_pause_panel.visible = on
	if on:
		(_pause_panel.find_child("Resume", true, false) as Button).grab_focus()  # so Enter or Space resumes
	else:
		_by_mouse = false  # the paddle waits for the mouse to move, not for where it went to click Resume
		_mouse_rest = _mouse_y


## The pause panel, hidden. Built once: pause() can come from a notification the tree is still handing out,
## and a node can take no new children then.
func _build_pause() -> void:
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
	var unpaid := Label.new()  # O11: the one rule here that costs coins if it is learned late
	unpaid.name = "Unpaid"
	unpaid.theme_type_variation = &"Hint"
	unpaid.text = UNPAID
	unpaid.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(unpaid)


func _retry() -> void:
	if phase == Phase.PLAY:
		PlayLog.add(level, round)  # left: the round is dropped
	pause(false)
	_setup()


func _quit() -> void:
	if phase == Phase.PLAY:
		PlayLog.add(level, round)
	pause(false)
	phase = Phase.SETUP  # the round is dropped, not ended: nothing is paid
	_leave()


## Setup: a new attempt, with the special bricks rolled again.
func _setup() -> void:
	if _ending():
		return
	fx.clear()
	_summary.close()
	phase = Phase.SETUP
	Sfx.music(level, &"setup")
	# ponytail: a new seed, not a check that the special bricks moved. With one special brick among level 1's 20
	# bricks, 1 retry in 20 shows it where it was; compare and roll again if anyone notices.
	_seed = randi()
	_setup_ui.show()
	round = null  # a new attempt starts with the paddle centred
	_build()
	Hints.moment(Hints.SETUP, _hint_ctx())


## Builds the round from the layout and the seed and puts it on screen. The paddle stays where Setup moved it,
## and the selected ability stays what Play last had (the stats are this screen's, so it is still unlocked).
func _build() -> void:
	var paddle_y := round.paddle.y if round else NAN
	round = Round.new(_data.board, _layout, _stats, _seed)
	if not is_nan(paddle_y):
		round.paddle.y = paddle_y
	if _ability:
		round.ability = _ability
	round.hold()
	round.target = _data.target
	_arena.show_round(round, phase == Phase.SETUP)
	_hud.show_round(round, _data, phase == Phase.SETUP, phase == Phase.PLAY)
	_setup_ui.refresh(round)


func _on_edited(save: bool) -> void:
	var placed := _layout.items.size() > round.layout.items.size()
	if save:
		Progress.set_layout(level, _layout)
	_build()
	if placed:
		Hints.moment(Hints.PLACED)
		Hints.moment(Hints.placed(_layout.items.back().kind.id))


func _on_ended(_reason: Round.End) -> void:
	phase = Phase.SUMMARY
	var before := Progress.unlocked
	Progress.finish_round(level, round.coins, round.tally.cleared)
	_hud.show_round(round, _data, false, false)
	# The last level's first clear raises `unlocked` too (it is how the win is saved), but opens no level.
	var ctx := _hint_ctx()
	ctx.cleared = round.tally.cleared
	ctx.first_clear = Progress.unlocked > before
	ctx.reason = round.reason
	PlayLog.add(level, round, ctx.first_clear)
	# A combo still running is paid with its cash-out (docs/combo-effects.md, G2), and the Summary's panel waits
	# for it to land: it shows LevelHud.CASH_END after the end, not LevelSummary.DELAY. The round is paid already,
	# so leaving meanwhile (Esc) loses nothing. The tween is this screen's: it goes when the screen does.
	if _hud.cashes_at_end():
		create_tween().tween_callback(_open_summary.bind(ctx)).set_delay(LevelHud.CASH_END - LevelSummary.DELAY)
	else:
		_open_summary(ctx)


func _open_summary(ctx: Dictionary) -> void:
	Hints.moment(Hints.SUMMARY, ctx)  # first, so the Summary reads its hint as it opens
	_summary.open(round, _data, ctx.first_clear)


## Back to the hub, from Setup or the Summary. During Play the way out is the pause panel's Upgrades.
func _leave() -> void:
	if phase == Phase.PLAY or _ending():
		return
	get_viewport().set_input_as_handled()  # or the hub gets the same Esc and goes on to the main menu
	fx.clear()
	Main.show_hub()


## The Summary's Next, after a clear: the next level's Setup, in a new level screen.
func _next() -> void:
	if _ending():
		return
	fx.clear()
	Main.show_level(level + 1)


## The demo's end (EndScreen): once the demo is won, the first way out of a Summary (Retry, Next, Upgrades, the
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


## What a moment tells the hints (Hints, MOMENTS): the level, its target, the round's stats and the items left in the tray.
## The stats, not the round: a place keeps its ctx while its hint shows, after the player has left the level.
func _hint_ctx() -> Dictionary:
	var tray := 0
	var left := {}
	for k in Kinds.placeables():
		left[k.id] = maxi(0, _stats.count(k.id) - _layout.count(k.id))
		tray += left[k.id]
	return {level = level, target = _data.target, stats = _stats, tray = tray, left = left}
