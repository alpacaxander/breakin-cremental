class_name LevelDialog
extends Control
## The level dialog that the top bar's PLAY opens (plan/mockups/r/049-6-upgrade-web-back.html, X): over the dimmed
## screen, a panel with one picture per level, left to right in rows of ROW, then BACK and PLAY. A locked level is
## dimmed under a padlock and can't be picked; a cleared one has a tick on its corner; a playable one has no mark.
## The picked level has the lit border. A click picks a level and a double click plays it; PLAY plays the picked one.
## BACK, a click on the dim and Esc close it. While it shows, the arrows and Tab stay on its buttons.
##
## It keeps the picked level while closed: the hub plays that level's bed, and a newly unlocked level is picked.

const THUMB := Vector2(176, 88)  ## A level's picture: the whole grid scaled to fit
const CARD := Vector2(208, 120)
const ROW := 5  ## Cards a row: 10 levels in two
const LOCKED_ALPHA := 0.3  ## How much of a locked level's picture shows over the base colour
const DIM := 0.82  ## How much of the base colour covers the screen behind
const BADGE := 32.0  ## The tick's square, reaching 12 px past the card's corner
const UNIT := 3.0  ## The padlock's pixel (48 px on the icons' 16-unit grid); the tick's is half that

## The level picked, counted from 1. Always one that is unlocked.
var level := 1

var _cards: Array[Button] = []
var _data: Dictionary[int, LevelData] = {}  # Levels.read builds a scene each call, so each level is read once
var _back := Button.new()
var _go := Button.new()


func _ready() -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 920
	panel.set_anchors_preset(PRESET_CENTER)
	panel.grow_horizontal = GROW_DIRECTION_BOTH
	panel.grow_vertical = GROW_DIRECTION_BOTH
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 20)
	panel.add_child(box)
	var row := GridContainer.new()
	row.columns = ROW
	row.add_theme_constant_override(&"h_separation", 20)
	row.add_theme_constant_override(&"v_separation", 20)
	box.add_child(row)
	for n in range(1, Progress.level_count + 1):
		var card := Button.new()
		card.name = "Level%d" % n
		card.custom_minimum_size = CARD
		card.size_flags_horizontal = SIZE_EXPAND_FILL
		card.flat = true
		card.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())  # focus follows the pick, which draws its own border
		card.accessibility_name = "Level %d" % n
		card.pressed.connect(pick.bind(n))
		card.focus_entered.connect(pick.bind(n))
		card.gui_input.connect(_card_input.bind(n))
		card.draw.connect(_draw_card.bind(card, n))
		row.add_child(card)
		_cards.append(card)
	var foot := HBoxContainer.new()
	box.add_child(foot)
	_back.name = "Back"
	_back.text = "BACK"
	_back.theme_type_variation = &"SecondaryButton"
	_back.icon = UiTheme.icon(UiGlyph.Shape.BACK)
	_back.pressed.connect(hide)
	foot.add_child(_back)
	var spacer := Control.new()
	spacer.size_flags_horizontal = SIZE_EXPAND_FILL
	spacer.mouse_filter = MOUSE_FILTER_IGNORE
	foot.add_child(spacer)
	_go.name = "Go"
	_go.text = "PLAY"
	_go.pressed.connect(_play)
	foot.add_child(_go)
	# The arrows and Tab stay in the dialog: the web's nodes are behind it.
	for i in _cards.size():
		var c := _cards[i]
		c.focus_neighbor_left = c.get_path_to(_cards[maxi(i - 1, 0)])
		c.focus_neighbor_right = c.get_path_to(_cards[mini(i + 1, _cards.size() - 1)])
		c.focus_neighbor_top = c.get_path_to(_cards[i - ROW] if i >= ROW else c)
		c.focus_neighbor_bottom = c.get_path_to(_cards[i + ROW] if i + ROW < _cards.size() else _go)
		c.focus_next = c.get_path_to(_back)
		c.focus_previous = c.get_path_to(_go)
	for b: Button in [_back, _go]:
		var other := _go if b == _back else _back
		b.focus_neighbor_bottom = b.get_path_to(b)
		b.focus_next = b.get_path_to(other)
		b.focus_previous = b.get_path_to(other)
		b.focus_neighbor_left = b.get_path_to(_back)
		b.focus_neighbor_right = b.get_path_to(_go)
	level = mini(Progress.unlocked, Progress.level_count)  # `unlocked` is one past the last level once that is cleared
	refresh()


## Shows the dialog, with the focus on PLAY.
func open() -> void:
	refresh()
	show()
	_go.grab_focus()


## Picks level `n`; a locked one is not picked. Past the last level (Progress.level_unlocked after the last clear)
## picks the last.
func pick(n: int) -> void:
	if Progress.is_unlocked(n):
		level = n
	refresh()


func refresh() -> void:
	level = clampi(level, 1, maxi(1, mini(Progress.unlocked, Progress.level_count)))
	for i in _cards.size():
		var open := Progress.is_unlocked(i + 1)
		_cards[i].disabled = not open
		_cards[i].focus_mode = FOCUS_ALL if open else FOCUS_NONE
		_cards[i].mouse_default_cursor_shape = CURSOR_POINTING_HAND if open else CURSOR_ARROW
		_cards[i].queue_redraw()
	for b: Button in [_back, _go]:
		b.focus_neighbor_top = b.get_path_to(_cards[level - 1])
	_music.call_deferred()


## The bed of the level picked, only while the hub is on screen: Progress's signals refresh this under a level too,
## and Play makes the hub on its way into a level and hides it at once. Deferred, as hub.gd's _report is, for that.
func _music() -> void:
	if (get_parent() as Control).is_visible_in_tree():
		Sfx.music(level, &"upgrades")


func _play() -> void:
	hide()
	Main.show_level(level)


## A click on the dim closes the dialog; the second press of a double click on PLAY in the top bar, under it, does not.
func _gui_input(event: InputEvent) -> void:
	var b := event as InputEventMouseButton
	if b and b.pressed and b.button_index == MOUSE_BUTTON_LEFT and not b.double_click:
		hide()
	accept_event()  # nothing behind the dim takes the pointer: no pan, no zoom


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		hide()


func _card_input(event: InputEvent, n: int) -> void:
	var b := event as InputEventMouseButton
	if b and b.pressed and b.double_click and b.button_index == MOUSE_BUTTON_LEFT and Progress.is_unlocked(n):
		level = n
		_play()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.BASE, DIM))


func _draw_card(card: Button, n: int) -> void:
	var open := Progress.is_unlocked(n)
	var r := Rect2(Vector2.ZERO, card.size)
	card.draw_rect(r, Palette.BASE)
	var edge := Palette.lit(Palette.PLAYER) if n == level else Palette.TEXT_DIM if open and card.is_hovered() else Palette.BORDER
	card.draw_rect(r.grow(-1), edge, false, 2)
	var at := ((card.size - THUMB) / 2).round()
	_draw_thumb(card, n, at, 1.0 if open else LOCKED_ALPHA)
	if not open:
		var lock := Rect2((card.size / 2 - Vector2.ONE * 8 * UNIT).round(), Vector2.ONE * 16 * UNIT)
		UpgradeIcon.draw(card, &"lock", lock, Palette.TEXT_DIM, Palette.BASE)
		card.draw_rect(Rect2(lock.position + Vector2(7, 10) * UNIT, Vector2(2, 3) * UNIT), Palette.BASE)  # the keyhole
	elif Progress.is_cleared(n):
		var badge := Rect2(card.size.x + 12 - BADGE, -12, BADGE, BADGE)
		card.draw_rect(badge, Palette.PLAYER_DIM)
		card.draw_rect(badge.grow(-1), Palette.lit(Palette.PLAYER), false, 2)
		UpgradeIcon.draw(card, &"tick", Rect2(badge.position + Vector2(4, 4), Vector2.ONE * 8 * UNIT), Palette.lit(Palette.PLAYER), Palette.PLAYER_DIM)


## Level n's whole grid scaled to fit THUMB at `at`, each brick 1 px short each way, 1 px at least. `shown` fades the
## bricks toward the base colour, unlit, as a locked level's are.
func _draw_thumb(ci: CanvasItem, n: int, at: Vector2, shown: float) -> void:
	ci.draw_rect(Rect2(at, THUMB), Palette.BASE)
	ci.draw_rect(Rect2(at - Vector2(0.5, 0.5), THUMB + Vector2.ONE), Palette.WALL, false, 1)
	if not _data.has(n):
		_data[n] = Levels.read(n)
		if _data[n] and _data[n].board.fills:
			_data[n].board.densify(_data[n].board.fill)  # laid out as a round lays it: a generated pattern paints one column
	if _data[n] == null:
		return
	var board := _data[n].board
	var k := minf(THUMB.x / board.size().x, THUMB.y / board.size().y)
	var from := at + (THUMB - board.size() * k) / 2
	for brick in board.bricks:
		if not board.in_view(brick):
			continue  # waiting off screen on a moving level
		var b := brick.rect()
		var c := Palette.brick(brick)
		ci.draw_rect(Rect2(from + b.position * k, (b.size * k - Vector2.ONE).max(Vector2.ONE)), c if shown == 1.0 else Palette.BASE.lerp(c.clamp(), shown))
