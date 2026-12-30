class_name Looks
extends Node
## The animation preset picker (425, 426): F1 opens and closes it. Main adds it in debug builds only, beside the Admin
## panel, and it is a Window embedded the same way (admin.gd). It flips Fx.looks, the look's switches, at once, in
## the middle of a round too: a row of 069 round 3's seven presets (less the slide), a row of the level's own three
## (384 to 413) while a level is open, the picked one's note, and a switch for each look. A preset is lit while the
## switches match it, and goes dark once one is flipped by hand; an id a preset names that Fx.looks does not have (an
## idea not yet in the game: 427, 428) is ignored. Nothing is saved: every run starts on today's look, all on.
##
## FILE holds 069 round 3's presets under "069" and each level's, from plan/mockups-ball/r/382/<level>-<n>.json, under
## its pattern's name (levels/<name>.tscn, its title in lower case), copied, as the game reads nothing under plan/.

const KEY := KEY_F1
const FILE := "res://src/debug/looks.json"
## Each switch's name in the panel, by its id in Fx.looks.
const NAMES := {warn = "Warning glow", landShake = "Landing shake", landSquares = "Landing squares",
		arrive = "Arrival swell", hitFlash = "Hit flash", breakFx = "Break pop"}

static var presets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))

var _win := Window.new()
var _picked := {}  # the preset picked last, lit while the switches match it
var _pattern := ""  # the pattern whose presets the panel shows: the level open as it was built, or ""


func _ready() -> void:
	_win.title = "Looks"
	_win.size = Vector2i(360, 340)
	_win.position = Vector2i(1280 - 16 - _win.size.x, 40)
	_win.visible = false
	_win.close_requested.connect(_win.hide)
	_win.window_input.connect(_toggle)  # while it has the focus, keys go to it and never reach _input
	_win.mouse_entered.connect(func() -> void:  # the level may have changed while it showed
		if _playing() != _pattern:
			_build())
	add_child(_win)


func _input(event: InputEvent) -> void:
	_toggle(event)


func _toggle(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.physical_keycode == KEY:
		_win.visible = not _win.visible
		if _win.visible:
			_build()
		get_viewport().set_input_as_handled()


## Sets every switch to `preset`'s: on if it names it, off if not.
static func apply(preset: Dictionary) -> void:
	for id in Fx.looks:
		Fx.looks[id] = id in preset.on


## Whether the switches are as `preset` sets them.
static func matches(preset: Dictionary) -> bool:
	return not preset.is_empty() and Fx.looks.keys().all(func(id: String) -> bool: return Fx.looks[id] == (id in preset.on))


## The pattern of the level open, by its file's name as FILE has it, or "" with none.
func _playing() -> String:
	var arena := get_tree().root.find_child("Arena", true, false) as LevelArena
	return arena.level.title.to_lower() if arena and arena.level else ""


func _pick(preset: Dictionary) -> void:
	_picked = preset
	apply(preset)
	_build.call_deferred()  # not now: the button pressed is one of the children _build frees


func _flip(on: bool, id: String) -> void:
	Fx.looks[id] = on
	_build.call_deferred()


func _build() -> void:
	_pattern = _playing()
	for child in _win.get_children():
		_win.remove_child(child)
		child.queue_free()
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_win.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	var lit := _picked if matches(_picked) else {}
	for row: Array in [presets["069"], presets.get(_pattern, [])]:
		if box.get_child_count():
			box.add_child(HSeparator.new())
		var flow := HFlowContainer.new()
		box.add_child(flow)
		for preset: Dictionary in row:
			var b := Button.new()
			b.text = preset.name
			b.toggle_mode = true
			b.button_pressed = preset == lit
			b.pressed.connect(_pick.bind(preset))
			flow.add_child(b)
	var note := Label.new()
	note.text = lit.get("note", "")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(note)
	box.add_child(HSeparator.new())
	var grid := GridContainer.new()
	grid.columns = 2
	box.add_child(grid)
	for id: String in Fx.looks:
		var c := CheckButton.new()
		c.text = NAMES.get(id, id)
		c.button_pressed = Fx.looks[id]
		c.toggled.connect(_flip.bind(id))
		grid.add_child(c)
