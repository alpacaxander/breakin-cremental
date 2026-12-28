class_name Admin
extends Node
## A testing panel: ` (backtick) opens and closes it. Main adds it in debug builds only, so an exported release
## has none. It is a Window embedded in the root viewport, outside View: it is drawn over the CRT with Godot's
## default theme, and an embedded window takes the input under it before Main pushes anything into View.
##
## Every change goes straight to Progress and is saved, and Progress's signals tell the screens: coins_changed for
## coins, gold and keys (Progress.key_bonus, which is not saved), rank_changed for each upgrade, level_unlocked for
## the levels (the hub redraws on all three).
## The panel is rebuilt from Progress every time it opens.
##
## Upgrades are owned as web nodes (HubWeb.own), so the hub shows what the rules use: a count of r for an upgrade
## owns r copies on its node, and 0 drops the node. A debug tool, so they need not hang together
## from the seed; the hub's undo ("still joined to the seed") may then refuse. Nor are keys checked: owning a key
## node with no level cleared shows a negative key count.
##
## The presets come from the phase table (Phases) of the personality (a bot strategy) and key order picked, best
## value in today's order by default; a phase the picked path never reaches has its button disabled.

const KEY := KEY_QUOTELEFT
## Preset name -> {unlocked, owned}: "Level N.P", each level's phases as the default phase table has them (Phases), and
## "Cleared", the last level cleared with every phase's nodes. Applying one replaces every owned node and leaves the
## coins alone; the keys come out at 0 or more. The panel's buttons make theirs with preset(), for the path picked.
static var presets := _presets()
## The resources the panel adds to: name -> the amounts of its buttons.
const ADD := {"Coins": [100, 1000, 10000, 100000], "Gold": [10, 100, 1000], "Keys": [1, 4]}


static func _presets() -> Dictionary:
	var out := {}
	for level in range(1, Levels.count() + 1):
		for phase in 3:
			out["Level %d.%d" % [level, phase + 1]] = preset(level, phase + 1)
	out["Cleared"] = preset(Levels.count() + 1, 1)
	return out


## A level's phase (1 to 3) on a path of the phase table (Phases.owned): level count + 1 is Cleared.
static func preset(level: int, phase: int, strategy := "", keys := "") -> Dictionary:
	return {"unlocked": level, "owned": Phases.owned(level, phase, strategy, keys)}

var _win := Window.new()
var _counts := {}  # resource name -> its Label, made by _build
## The path the presets come from: a strategy and a key order, each a key of Phases.table. The first of each by default.
var _strategy: String = Phases.table.keys().front()
var _keys: String = Phases.table[_strategy].keys().front()
var _web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()  # never in the tree: asked for its nodes


func _exit_tree() -> void:
	_web.free()


func _ready() -> void:
	_win.title = "Admin"
	_win.position = Vector2i(16, 40)
	_win.size = Vector2i(440, 640)
	_win.visible = false
	_win.close_requested.connect(_win.hide)
	_win.window_input.connect(_toggle)  # while it has the focus, keys go to it and never reach _input
	add_child(_win)
	for s: Signal in [Progress.coins_changed, Progress.rank_changed, Progress.level_unlocked]:
		s.connect(_show_counts.unbind(1))


func _show_counts() -> void:
	for r: String in _counts:
		if is_instance_valid(_counts[r]):
			_counts[r].text = "%s: %d" % [r, _amount(r)]


func _input(event: InputEvent) -> void:
	_toggle(event)


func _toggle(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.physical_keycode == KEY:
		_win.visible = not _win.visible
		if _win.visible:
			_build()
		get_viewport().set_input_as_handled()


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

	# Resources
	for r: String in ADD:
		var row := HBoxContainer.new()
		box.add_child(row)
		_counts[r] = Label.new()
		_counts[r].size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(_counts[r])
		for n: int in ADD[r]:
			row.add_child(_button("+%d" % n, _add.bind(r, n)))
		row.add_child(_button("Zero", func() -> void: _add(r, -_amount(r))))
	_show_counts()

	# Levels
	box.add_child(HSeparator.new())
	var levels := HBoxContainer.new()
	box.add_child(levels)
	var label := Label.new()
	label.text = "Unlocked up to level (%d = all cleared)" % (Progress.level_count + 1)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	levels.add_child(label)
	levels.add_child(_spin(Progress.unlocked, 1, Progress.level_count + 1, _set_unlocked))

	# Screens that show only under a condition, opened on demand. The save stays as it is.
	box.add_child(HSeparator.new())
	var screens := HBoxContainer.new()
	box.add_child(screens)
	var screens_label := Label.new()
	screens_label.text = "Open screen"
	screens_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screens.add_child(screens_label)
	screens.add_child(_button("End of demo", _jump.bind(Main.show_end)))

	# Presets: pick a personality and a key order, then a level's phase
	box.add_child(HSeparator.new())
	var strategies := OptionButton.new()
	for s: String in Phases.table:
		strategies.add_item(s)
	strategies.select(Phases.table.keys().find(_strategy))
	strategies.item_selected.connect(_pick)
	box.add_child(strategies)
	box.add_child(_order_row())
	var cuts: Array = Phases.table[_strategy][_keys].cuts
	var phases := GridContainer.new()
	phases.columns = 4
	box.add_child(phases)
	for level in range(1, Levels.count() + 1):
		var level_label := Label.new()
		level_label.text = "Level %d phase" % level
		phases.add_child(level_label)
		for phase in 3:
			phases.add_child(_preset_button(str(phase + 1), level, phase + 1, cuts[level - 1][phase] != null))
	var presets_row := HBoxContainer.new()
	box.add_child(presets_row)
	presets_row.add_child(_preset_button("Cleared", cuts.size(), 1, cuts.back()[0] != null))
	var reveal := CheckButton.new()
	reveal.text = "Show all nodes"
	reveal.button_pressed = HubWeb.reveal
	reveal.toggled.connect(func(on: bool) -> void:
		HubWeb.reveal = on
		Progress.coins_changed.emit(Progress.coins))  # the hub redraws on it
	presets_row.add_child(reveal)

	# Upgrades
	box.add_child(HSeparator.new())
	var all := HBoxContainer.new()
	box.add_child(all)
	all.add_child(_button("Max all", func() -> void: _own(HubWeb.every_copy(_web.nodes()))))
	all.add_child(_button("Clear all", func() -> void: _own([])))
	var grid := GridContainer.new()
	grid.columns = 3
	box.add_child(grid)
	for u in Progress.upgrades():
		var title := Label.new()
		title.text = u.title
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(title)
		grid.add_child(_spin(Progress.rank(u), 0, u.max_rank, _set_rank.bind(u)))
		var top := Label.new()
		top.text = "/ %d" % u.max_rank
		grid.add_child(top)


func _amount(r: String) -> int:
	return {"Coins": Progress.coins, "Gold": Progress.gold, "Keys": Progress.keys()}[r]


## Adds n of a resource (ADD) to the save, and redraws.
func _add(r: String, n: int) -> void:
	match r:
		"Coins": Progress.coins += n
		"Gold": Progress.gold += n
		"Keys": Progress.key_bonus += n
	Progress.save()
	Progress.coins_changed.emit(Progress.coins)  # the hub redraws on it, and so does the panel's count


## Picks the i-th strategy, keeping the key order where it has one, and redraws the panel.
func _pick(i: int) -> void:
	_strategy = Phases.table.keys()[i]
	if _keys not in Phases.table[_strategy]:
		_keys = Phases.table[_strategy].keys().front()
	_build.call_deferred()


## The key nodes in the picked order, each between arrows that move it one place up (<) or down (>) and pick that
## order. An arrow whose order the table lacks is disabled; a personality with one order has none.
func _order_row() -> GridContainer:
	var ids := _keys.split(",")
	var grid := GridContainer.new()
	grid.columns = 3 if Phases.table[_strategy].size() > 1 else 1
	for i in ids.size():
		if grid.columns > 1:
			grid.add_child(_move_button("<", ids, i, i - 1))
		var title := Label.new()
		title.text = Progress.upgrade(ids[i]).title
		grid.add_child(title)
		if grid.columns > 1:
			grid.add_child(_move_button(">", ids, i, i + 1))
	return grid


## A button that swaps the key nodes at i and j and picks that order; disabled where the table has no such order.
func _move_button(text: String, ids: PackedStringArray, i: int, j: int) -> Button:
	var order := ids.duplicate()
	if j >= 0 and j < ids.size():
		order[i] = ids[j]
		order[j] = ids[i]
	var keys := ",".join(order)
	var b := _button(text, func() -> void:
		_keys = keys
		_build.call_deferred())
	b.disabled = keys == _keys or keys not in Phases.table[_strategy]
	return b


## A button that applies a level's phase (preset) on the path picked; disabled where the path never gets there.
func _preset_button(text: String, level: int, phase: int, reached: bool) -> Button:
	var b := _button(text, func() -> void: _apply(preset(level, phase, _strategy, _keys)))
	b.disabled = not reached
	return b


func _set_unlocked(n: int) -> void:
	Progress.unlocked = n
	Progress.save()
	# The hub's level dialog picks the level it is given; a lowered `unlocked` needs the same redraw.
	Progress.level_unlocked.emit(mini(n, Progress.level_count))


## Owns r copies of u on its node; every other node stays as it is. An upgrade with no node yet is ranked as it is.
## ponytail: off the web till 294 (contracts.gd's OFF_WEB), and a save keeps no rank without a node, so the next
## load refunds those ranks; this goes once every upgrade has its node.
func _set_rank(r: int, u: Upgrade) -> void:
	if r == Progress.rank(u):
		return
	var sold := Progress.web_nodes().values()
	var off: Dictionary[StringName, int] = {}
	for id in Progress.ranks:
		if id not in sold:
			off[id] = Progress.ranks[id]
	var others := Progress.copies()
	if u.id in sold:
		var node: StringName = _web.nodes().filter(func(n: HubNode) -> bool: return n.upgrade == u).front().name
		others = others.filter(func(n: StringName) -> bool: return n != node)
		for i in r:
			others.append(node)
	else:
		off[u.id] = r
	_own(others, off)


## Owns exactly the purchases named (HubWeb.own), and the ranks in `off` of upgrades with no node, saves, tells the
## screens, and redraws the panel so its spin boxes match: not now, as the button pressed may be one of the children
## _build frees.
func _own(names: Array, off: Dictionary[StringName, int] = {}) -> void:
	_web.own(names)
	Progress.ranks.merge(off)
	Progress.save()
	for u in Progress.upgrades():
		Progress.rank_changed.emit(u)
	if _win.visible:
		_build.call_deferred()


## Replaces every owned node and `unlocked` with a preset's.
func _apply(preset: Dictionary) -> void:
	Progress.unlocked = preset.unlocked  # first, so the keys shown on rank_changed count the levels cleared
	_own(preset.owned)
	_set_unlocked(preset.unlocked)


## Hides the panel, which takes the keys while it shows, so the screen's Esc reaches it, and opens the screen.
func _jump(open: Callable) -> void:
	_win.hide()
	open.call()


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(on_press)
	return b


func _spin(value: int, lo: int, hi: int, on_change: Callable) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = lo
	s.max_value = hi
	s.value = value
	s.value_changed.connect(func(v: float) -> void: on_change.call(int(v)))
	return s
