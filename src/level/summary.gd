class_name LevelSummary
extends Control
## The Summary (docs/design/overview.md, "Level phases"): how the round ended, whether the boss died,
## the tally by brick type, the hits that broke nothing, the boss's lump sum, each combo's bonus, the coins it paid and the balance they went into, and Retry (Next after a clear that has a level after it) and Upgrades. There is no mockup; it is a panel
## over the arena in the language of the other screens, with the back button where the top bar has it.
##
## It appears a beat (DELAY) after it is opened, so the last hit is seen; the level screen opens it as the round
## ends, or later when the round's last combo is cashing out (LevelHud.CASH_END from the end in all). It then lists its rows one by one and counts
## the balance up by the round's coins, with a tally tick for each. The buttons work from the moment the panel shows.
##
## A round that falls short shows the boss's HP left at the head's right, over a bar, and the Summary's
## hint (Hints, place &"summary") in primary text under the title. A first clear shows the key it paid there, with
## the hint under it. While a node can be bought, Upgrades comes before Retry, so Space or Enter goes there; until
## the save has bought a node, and on every first clear (it pays keys), it is the only button.

signal retry_pressed
signal next_pressed
signal back_pressed

const DELAY := 0.5  ## Seconds from the end of the round to the panel
const ROW := 0.09  ## Seconds between rows
const COUNT := 0.5  ## Seconds the coins take to count up
const TICK := 0.05  ## The least time between two tally ticks while they count
const WIDTH := 880.0
const COMBO_ROWS := 3  ## The most rows the combos take
const BAR := 240.0  ## The boss bar's width

var _tween: Tween
var _coins: UiPrice
var _ticked := 0.0


## Shows the result of `round`, which is over. `first_clear` is true if it was the level's first clear: it paid a
## key, and unlocked the next level if there is one.
func open(round: Round, data: LevelData, first_clear: bool) -> void:
	var unlocked := first_clear and data.number < Progress.level_count
	Sfx.music(data.number, &"summary")
	close()
	show()
	var back := UiBackButton.new()
	back.name = "Back"
	back.position = UiTopBar.BACK
	back.pressed.connect(back_pressed.emit)
	add_child(back)
	var centre := CenterContainer.new()
	centre.position = LevelArena.FRAME.position
	centre.size = LevelArena.FRAME.size
	centre.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(centre)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = WIDTH
	centre.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 10)
	panel.add_child(box)

	var cleared := round.tally.cleared
	# Read once: the Summary's hint is decided on the moment before this opens, and nothing changes it while it shows.
	var hint := Hints.text(&"summary")
	var heading := HBoxContainer.new()
	box.add_child(heading)
	var head := VBoxContainer.new()
	head.add_theme_constant_override(&"separation", -4)
	head.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.add_child(head)
	_text(head, &"Tag", "LEVEL %d - %s" % [data.number, data.title.to_upper()])
	var title := _text(head, &"Title", "LEVEL CLEARED" if cleared else "LINE CROSSED" if round.reason == Round.End.LINE else "BALL LOST")
	if cleared:
		UiTheme.light(title, Palette.PLAYER)
		_text(head, &"Hint", "Level %d unlocked" % (data.number + 1) if unlocked else "Boss defeated")
	elif hint:
		_text(head, &"Lead", hint).name = "Line"
	var side := VBoxContainer.new()
	side.alignment = BoxContainer.ALIGNMENT_END
	side.add_theme_constant_override(&"separation", -4)
	heading.add_child(side)
	if not cleared and round.boss:  # the boss's HP left, over a bar
		_text(side, &"Tag", "BOSS").horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_text(side, &"Number", "%d / %d" % [round.boss.hp, round.board.boss_hp]).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		side.add_child(_bar(float(round.boss.hp) / round.board.boss_hp))
	elif first_clear:  # O9: the key it paid, and on the first one where to spend it
		var key := UiPrice.new()
		key.name = "Key"
		key.style = &"Number"
		key.key = true
		key.text = "+" + UiPrice.keys(data.keys)
		side.add_child(key)
		if hint:
			var line := _text(side, &"Lead", hint)
			line.name = "Line"
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# Two columns of rows: what broke on the left, the combos on the right.
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override(&"separation", 32)
	box.add_child(columns)
	var grids: Array[GridContainer] = []
	for i in 2:
		var g := GridContainer.new()
		g.columns = 4
		g.size_flags_horizontal = SIZE_EXPAND_FILL
		g.add_theme_constant_override(&"h_separation", 12)
		g.add_theme_constant_override(&"v_separation", 2)
		columns.add_child(g)
		grids.append(g)
	var grid := grids[0]
	var right := grids[1]
	# One row for each kind of brick broken, standard bricks first, in the order the kinds are listed in.
	var rows: Array[Array] = []
	var ids: Array[StringName] = [&""]
	for kind in Kinds.bricks():
		ids.append(kind.id)
	for id in ids:
		if round.tally.broken.get(id, 0) > 0:
			var kind := Kinds.of(id)
			# ponytail: each row's coins are rounded on their own, so with a coins_per_brick that is not whole the
			# rows can add up to a little less than the total. Show the points instead if so.
			rows.append(_row(grid, Palette.kind(kind) if kind else Palette.BRICK, kind.title if kind else "Bricks", str(round.tally.broken[id]),
					_price(Coins.pay(round.tally.broken[id] * Coins.worth(id), round.stats))))
	# The hits that left a level brick standing, 1 point each, in the plain brick's colour.
	if round.tally.dents:
		rows.append(_row(grid, Palette.BRICK, "Hits", str(round.tally.dents), _price(Coins.pay(round.tally.dents, round.stats))))
	# The boss's lump sum, in its body's colour, as the arena draws it.
	if round.tally.boss:
		rows.append(_row(grid, Palette.brick(round.boss), "Boss", "1", _price(Coins.pay(round.tally.boss, round.stats))))
	# Each combo that reached a multiplier, in order, with the bricks in it and the bonus it added. Past
	# COMBO_ROWS, the ones with the smallest bonus share one last row.
	var runs := round.tally.combos.filter(func(r: Tally.Run) -> bool: return r.multiplier > 1)
	var top := runs.duplicate()
	top.sort_custom(func(a: Tally.Run, b: Tally.Run) -> bool: return Coins.bonus(a) > Coins.bonus(b))
	top.resize(mini(top.size(), COMBO_ROWS if runs.size() <= COMBO_ROWS else COMBO_ROWS - 1))
	var rest := 0
	for run: Tally.Run in runs:
		if run in top:
			rows.append(_row(right, Palette.COINS, "Combo ×%d" % run.multiplier, str(run.count), _price(Coins.pay(Coins.bonus(run), round.stats))))
		else:
			rest += Coins.bonus(run)
	if runs.size() > top.size():
		rows.append(_row(right, Palette.COINS, "%d more combos" % (runs.size() - top.size()), "", _price(Coins.pay(rest, round.stats))))

	var total := HBoxContainer.new()
	total.add_theme_constant_override(&"separation", 16)
	box.add_child(total)
	var tag := _text(total, &"Tag", "COINS")
	tag.size_flags_horizontal = SIZE_EXPAND_FILL
	# What the round gained, small, then the balance it was paid into, which counts up by it. The round is paid as it
	# ends, before this opens.
	var gain := _price(round.coins)
	gain.name = "Gain"
	gain.style = &"Number"
	gain.text = "+%d" % round.coins
	gain.size_flags_vertical = SIZE_SHRINK_CENTER
	total.add_child(gain)
	_coins = UiPrice.new()
	_coins.amount = Progress.coins - round.coins
	total.add_child(_coins)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 12)
	box.add_child(buttons)
	# A clear with a level after it offers Next in Retry's place; the last level's clear keeps Retry. O2: while a
	# node can be bought, Upgrades comes before Retry, so it is the filled, focused one.
	var order: Array[Array] = [["Next", next_pressed] if cleared and data.number < Progress.level_count else ["Retry", retry_pressed],
			["Upgrades", back_pressed]]
	# A first clear pays keys, which only key nodes take, so it offers only Upgrades; so does a Summary that can buy
	# a node until the save owns a bought one (an undone one no longer counts). So a new player learns the loop.
	# Back and Esc still go there.
	if first_clear:
		order = [["Upgrades", back_pressed]]
	elif _can_buy():
		if Progress.owned.is_empty():
			order = [["Upgrades", back_pressed]]
		elif order[0][0] == "Retry":
			order.reverse()
	for b: Array in order:
		var button := Button.new()
		button.name = b[0]
		button.text = (b[0] as String).to_upper()
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.pressed.connect((b[1] as Signal).emit)
		buttons.add_child(button)
	UiTheme.selection(buttons.get_children())  # the focused one is filled

	back.hide()
	panel.hide()
	_tween = create_tween()
	_tween.tween_interval(DELAY)
	_tween.tween_callback(back.show)
	_tween.tween_callback(panel.show)
	_tween.tween_callback((buttons.get_child(0) as Button).grab_focus)  # so Space or Enter takes the first button
	for i in rows.size():
		for cell: Control in rows[i]:
			cell.modulate.a = 0.0
		_tween.tween_interval(ROW)
		_tween.tween_callback(_reveal.bind(rows[i], i))
	_tween.tween_interval(ROW)
	_tween.tween_method(_count, float(_coins.amount), float(Progress.coins), COUNT if round.coins else 0.0)


## Takes the Summary off the screen.
func close() -> void:
	if _tween:
		_tween.kill()
	for child in get_children():
		remove_child(child)
		child.queue_free()  # not free(): Retry is one of them, and it is still emitting `pressed`
	hide()


## True if a node of the web can be bought now: on offer, and the coins or a key cover it.
# ponytail: instances the web scene (65 nodes) once per Summary to ask it; keep one if a Summary ever stutters.
static func _can_buy() -> bool:
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	var any := web.nodes().any(web.buyable)
	web.free()
	return any


## The boss's HP bar: neutral, since the palette gives HP left no hue of its own. Primary text over the walls' slate.
static func _bar(value: float) -> ColorRect:
	var bar := ColorRect.new()
	bar.name = "Bar"
	bar.color = Palette.WALL
	bar.custom_minimum_size = Vector2(BAR, UiBar.HEIGHT)
	bar.size_flags_horizontal = SIZE_SHRINK_END
	var fill := ColorRect.new()
	fill.color = Palette.TEXT
	fill.anchor_right = clampf(value, 0.0, 1.0)
	fill.anchor_bottom = 1.0
	bar.add_child(fill)
	return bar


func _price(amount: int) -> UiPrice:
	var paid := UiPrice.new()
	paid.style = &"SmallTag"
	paid.amount = amount
	return paid


func _text(parent: Control, variation: StringName, text: String) -> Label:
	var label := Label.new()
	label.theme_type_variation = variation
	label.text = text
	parent.add_child(label)
	return label


# One line of the tally: a swatch, a name, a count and whatever stands in the last column. Returns its cells.
func _row(grid: GridContainer, colour: Color, title: String, count: String, last: Control) -> Array:
	var name_label := Label.new()
	name_label.text = title
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	var number := Label.new()
	number.theme_type_variation = &"Name"
	number.text = count
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	last.size_flags_horizontal = SIZE_SHRINK_END
	last.custom_minimum_size.x = 96
	if last is Label:
		(last as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var swatch := ColorRect.new()  # lit: the kit has none, so this is a ColorRect in a Palette colour
	swatch.color = Palette.lit(colour)
	swatch.custom_minimum_size = Vector2(6, 18)
	swatch.size_flags_vertical = SIZE_SHRINK_CENTER
	swatch.mouse_filter = MOUSE_FILTER_IGNORE
	var cells := [swatch, name_label, number, last]
	for cell: Control in cells:
		grid.add_child(cell)
	return cells


func _reveal(cells: Array, index: int) -> void:
	for cell: Control in cells:
		cell.modulate.a = 1.0
	Sfx.play(Sfx.TALLY_TICK, 1.0 + index * 0.06)


func _count(value: float) -> void:
	if int(value) == _coins.amount:
		return
	_coins.amount = int(value)
	var now := Time.get_ticks_msec() / 1000.0
	if now - _ticked >= TICK:
		_ticked = now
		Sfx.play(Sfx.TALLY_TICK, 1.5)
