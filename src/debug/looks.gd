class_name Looks
extends Node
## The animation preset picker (425, 426; docs/devtools.md says how to use it): F1 opens and closes it. Main adds it
## in debug builds only, beside the Admin panel, and it is a Window embedded the same way (admin.gd). It flips
## Fx.looks at once, mid-round too; an id a preset names that Fx.looks does not have (an idea not yet in the game:
## 427's) is ignored. Nothing is saved.
##
## FILE holds 069 round 3's presets under "069" and each level's, from plan/mockups-ball/r/382/<level>-<n>.json, under
## its pattern's name (levels/<name>.tscn, its title in lower case), copied, as the game reads nothing under plan/.

const KEY := KEY_F1
const FILE := "res://src/debug/looks.json"
## Each switch's name in the panel, by its id in Fx.looks.
const NAMES := {warn = "Warning glow", landShake = "Landing shake", landSquares = "Landing squares",
		arrive = "Arrival swell", hitFlash = "Hit flash", breakFx = "Break pop", stretch = "Stretch and squash", smear = "Smear",
		unfold = "Unfold in", wave = "Column wave", rows = "Row cascade", windup = "Wind-up", overshoot = "Overshoot",
		stepped = "Stepped slide", shiver = "Shiver", bob = "Idle bob", recoil = "Hit recoil", elastic = "Elastic shove"}

static var presets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE))

var _win := Window.new()
var _picked: Dictionary = presets["069"][0]  # the preset picked last, lit while the switches match it; Today to start
var _pattern := ""  # the pattern of the level open, whose presets the panel shows, or ""


func _ready() -> void:
	_win.title = "Looks"
	_win.size = Vector2i(360, 340)
	_win.position = Vector2i(1280 - 16 - _win.size.x, 40)
	_win.visible = false
	_win.close_requested.connect(_win.hide)
	_win.window_input.connect(_toggle)  # while it has the focus, keys go to it and never reach _input
	add_child(_win)
	get_tree().node_added.connect(_on_node)


## The level screen as it opens (once its Arena has the level) and closes: the second row follows it.
func _on_node(n: Node) -> void:
	if n.scene_file_path == Play.LEVEL:
		n.ready.connect(func() -> void: _show((n.get_node("Arena") as LevelArena).level.title.to_lower()))
		n.tree_exiting.connect(_show.bind(""))


func _show(pattern: String) -> void:
	_pattern = pattern
	if _win.visible:
		_build()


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
	return Fx.looks.keys().all(func(id: String) -> bool: return Fx.looks[id] == (id in preset.on))


func _pick(preset: Dictionary) -> void:
	_picked = preset
	apply(preset)
	_build.call_deferred()  # not now: the button pressed is one of the children _build frees


func _flip(on: bool, id: String) -> void:
	Fx.looks[id] = on
	_build.call_deferred()


func _build() -> void:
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
