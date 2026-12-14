extends Control
## The upgrade screen (docs/art.md, "Upgrade screen"; docs/design/upgrades.md): the top bar (the keys held and
## the coins), the web, the detail panel and the level panel.
##
## Everything on it is drawn from Progress: it redraws on coins_changed, rank_changed and level_unlocked, and
## whenever it is shown again. Play hides it with processing off while a level is open, so nothing here runs
## from _process. Esc and the back button go to the main menu.
##
## Hints (src/autoload/hints.gd): it reports Hints.HUB each time it comes on screen, and the place &"hub" is the
## bar's hint, which shows a hint in primary text in place of its own line. The hints' pulses go on web nodes, Buy
## and Play Level; _still() keeps them on what can be bought now.

const DRAG := 4.0  ## px a right press may move and still be a right click, not a pan

var selected: HubNode
var _right_at := Vector2.INF  # where the right button went down on a node; INF once it has moved off as a drag

@onready var _web: HubWeb = $Web
@onready var _detail: PanelContainer = $Detail
@onready var _levels: PanelContainer = $Levels
@onready var _hint: Label = $Bar/Hint
@onready var _own_hint := _hint.text  # the bar's own line, how to undo


func _ready() -> void:
	($Bar as UiTopBar).back.pressed.connect(Main.show_menu)
	Hints.changed.connect(_on_hints)
	for n in _web.nodes():
		n.pressed.connect(select.bind(n))
		n.focus_entered.connect(select.bind(n))
		n.gui_input.connect(_node_input.bind(n))
		n.focus_next = n.get_path_to(_detail.get_node("%Buy"))  # Tab from a node goes to its Buy, not the next node
	selected = _web.seed_node()
	Progress.coins_changed.connect(_refresh.unbind(1))
	Progress.rank_changed.connect(_refresh.unbind(1))
	Progress.level_unlocked.connect(_levels.pick)
	for arrow in ["%Prev", "%Next"]:  # after the panel's own pick, connected in its _ready
		_levels.get_node(arrow).pressed.connect(_still)
	visibility_changed.connect(_shown)
	_web.fit()  # the opening view; Play keeps this screen, so after this the pan and zoom are the player's
	_shown()


## Shows `node` in the detail panel, and gives it the focus so the focus ring never sits on another node.
func select(node: HubNode) -> void:
	selected = node
	_refresh()
	if is_visible_in_tree():
		node.grab_focus()  # from focus_entered, it has it already and this does nothing


## Redraws, and gives the selected node the keyboard focus: a keyboard player arrives here by Esc in the Summary or
## Enter on an Upgrades button (the Summary's, the pause panel's), and Godot moves focus only from a control that
## has it.
func _shown() -> void:
	if _web.state(selected) == HubNode.State.LOCKED:  # hidden: the save was reset under it
		selected = _web.seed_node()
	select(selected)
	_report.call_deferred()


## Reports Hints.HUB if the hub is on screen. Deferred, because Play makes the hub on its way to a level too and
## hides it at once: that is no visit.
func _report() -> void:
	if not is_visible_in_tree():
		return
	var keys := _web.nodes().any(func(n: HubNode) -> bool: return n.keyed and _web.buyable(n))
	Hints.moment(Hints.HUB, {fits = _web.shows_all(), seed = _web.buyable(_web.seed_node()), keys = keys})
	_still()


func _on_hints(place: StringName) -> void:
	if place == &"hub":
		var text := Hints.text(&"hub")
		_hint.text = text if text else _own_hint
		if text:
			_hint.add_theme_color_override(&"font_color", Palette.TEXT)  # primary, where the bar's own line is secondary
		else:
			_hint.remove_theme_color_override(&"font_color")


## A hint's pulse stays only on what can be bought now: a web node on offer that the coins or the keys cover, and
## Buy while it is the seed's and the seed's hint shows. Buy swells again when the seed is selected again. Play
## Level's pulse stays only while it can be pressed: browsing to a locked level stills it, and back swells it.
func _still() -> void:
	for n in _web.nodes():
		if n.has_meta(&"swell") and not _web.buyable(n):
			UiTheme.unswell(n)
	var buy: Control = _detail.get_node("%Buy")
	var seed_buy := Hints.showing(&"hub_seed") != &"" and selected.is_seed
	if seed_buy and not buy.has_meta(&"swell"):
		UiTheme.swell(buy)
	elif not seed_buy:
		UiTheme.unswell(buy)
	var play: Button = _levels.get_node("%PlayLevel")
	var play_on := Hints.showing(&"hub_play") != &"" and not play.disabled
	if play_on and not play.has_meta(&"swell"):
		UiTheme.swell(play)
	elif not play_on:
		UiTheme.unswell(play)


## A double click on a node buys it, as Buy would. A right click selects it and undoes it, as Undo would. A drag
## with any button pans the web, so a right click counts on the release, and only if the pointer has stayed
## within DRAG of the press all along (the press goes to this node, and so do the moves and the release after it).
func _node_input(event: InputEvent, node: HubNode) -> void:
	var b := event as InputEventMouseButton
	if event is InputEventMouseMotion and event.global_position.distance_to(_right_at) > DRAG:
		_right_at = Vector2.INF
	elif b and b.pressed and b.double_click and b.button_index == MOUSE_BUTTON_LEFT:
		select(node)
		_detail.buy()
	elif b and b.button_index == MOUSE_BUTTON_RIGHT:
		if b.pressed:
			_right_at = b.global_position
		elif b.global_position.distance_to(_right_at) <= DRAG:
			select(node)
			_detail.undo()


func _refresh() -> void:
	($Bar/Coins as UiPrice).amount = Progress.coins
	var keys: UiPrice = $Bar/Keys
	keys.amount = Progress.keys()
	keys.dim = keys.amount <= 0
	keys.visible = Progress.keys_unlocked()
	_web.refresh(selected)
	_detail.show_node(selected, _web.state(selected), _web.can_undo(selected))
	_levels.refresh()
	_still()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		Main.show_menu()
