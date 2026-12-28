extends Control
## The upgrade screen (plan/mockups/r/049-6-upgrade-web-back.html; docs/design/upgrades.md): the top bar (the gold and the keys
## held, the coins and PLAY), the web, a node's card and the level dialog PLAY opens.
##
## Everything on it is drawn from Progress: it redraws on coins_changed, rank_changed and level_unlocked, and
## whenever it is shown again. Play hides it with processing off while a level is open, so nothing here runs
## from _process. Esc and the back button go to the main menu; with the level dialog open, Esc closes it.
##
## A node's card shows while the pointer is on the node, or, once a key has been pressed on the web, for the selected
## node, so it follows the arrows. A click on a node buys its next copy and a right click undoes its last, each
## selecting it; Enter or Space and Backspace or Delete do the same for the selected node. A press that moves more
## than DRAG is a pan, and the second press of a double click counts for nothing.
##
## Hints (src/autoload/hints.gd): it reports Hints.HUB each time it comes on screen. The hints' pulses go on web
## nodes and PLAY; _still() keeps a node's on what can be bought now.

const DRAG := 4.0  ## px a press may move and still be a click, not a pan

var selected: HubNode
var _hovered: HubNode
var _keyboard := false  # a key was pressed on the web since the pointer last moved on a node: the card follows the selection
var _press_at := Vector2.INF  # where a button went down on a node; INF once it has moved off as a drag

@onready var _web: HubWeb = $Web
@onready var _card: HubCard = $Card
@onready var _levels: LevelDialog = $Levels
@onready var _play: Button = $Bar/PlayLevel


func _ready() -> void:
	($Bar as UiTopBar).back.pressed.connect(Main.show_menu)
	for n in _web.nodes():
		n.focus_entered.connect(select.bind(n))
		n.pressed.connect(buy.bind(n))  # Enter or Space; the mouse never presses a node
		n.gui_input.connect(_node_input.bind(n))
		n.mouse_entered.connect(_hover.bind(n, true))
		n.mouse_exited.connect(_hover.bind(n, false))
		n.focus_next = n.get_path_to(_play)  # Tab from a node goes to PLAY, not the next node
	_play.focus_previous = _play.get_path_to(_web.seed_node())
	_play.pressed.connect(_levels.open)
	_levels.visibility_changed.connect(_on_levels)
	_web.laid_out.connect(_place_card)
	_card.resized.connect(_place_card)
	selected = _web.seed_node()
	Progress.coins_changed.connect(_refresh.unbind(1))
	Progress.rank_changed.connect(_refresh.unbind(1))
	Progress.level_unlocked.connect(_levels.pick)
	visibility_changed.connect(_shown)
	_web.fit()  # the opening view; Play keeps this screen, so after this the pan and zoom are the player's
	_shown()


## Selects `node`, and gives it the focus so the focus ring never sits on another node.
func select(node: HubNode) -> void:
	selected = node
	_refresh()
	if is_visible_in_tree():
		node.grab_focus()  # from focus_entered, it has it already and this does nothing


## Selects `node` and buys its next copy if it is on offer or owned: BUY, or CANT_AFFORD when the coins or keys are
## short, as on a preview. A maxed node does nothing, so a click or Enter never undoes what one bought.
func buy(node: HubNode) -> void:
	select(node)
	if _web.on_offer(node):
		Sfx.play(Sfx.BUY if Progress.buy(node.upgrade) else Sfx.CANT_AFFORD)
	elif _web.state(node) == HubNode.State.PREVIEW:
		Sfx.play(Sfx.CANT_AFFORD)


## Selects `node` and undoes its last copy if it is owned: PLACE_ITEM, or CANT_AFFORD when that is its only one and
## others hang off it (HubWeb.can_undo). A node not owned does nothing.
func undo(node: HubNode) -> void:
	select(node)
	if _web.owns(node):
		Sfx.play(Sfx.PLACE_ITEM if _web.can_undo(node) and Progress.undo(node.upgrade) else Sfx.CANT_AFFORD)


## Redraws, and gives the selected node the keyboard focus: a keyboard player arrives here by Esc in the Summary or
## Enter on an Upgrades button (the Summary's, the pause panel's), and Godot moves focus only from a control that
## has it.
func _shown() -> void:
	if _web.state(selected) == HubNode.State.LOCKED:  # hidden: the save was reset under it
		selected = _web.seed_node()
	_levels.hide()
	select(selected)
	_report.call_deferred()


## Reports Hints.HUB if the hub is on screen. Deferred, because Play makes the hub on its way to a level too and
## hides it at once: that is no visit.
func _report() -> void:
	if not is_visible_in_tree():
		return
	var keys := _web.nodes().any(func(n: HubNode) -> bool: return n.upgrade.key_cost(Progress.rank(n.upgrade)) > 0 and _web.buyable(n))
	Hints.moment(Hints.HUB, {seed = _web.buyable(_web.seed_node()), keys = keys})
	_still()


## A hint's pulse stays only on what can be bought now: a web node on offer that the coins or the keys cover, and
## no key node once owned (O9 pulses it for its key, and its later copies are coins).
func _still() -> void:
	for n in _web.nodes():
		if n.has_meta(&"swell") and (not _web.buyable(n) or n.keyed and _web.owns(n)):
			UiTheme.unswell(n)


## Clicks on a node: a left click buys it, a right click undoes it. A drag with any button pans the web, so a click
## counts on the release, and only if the pointer has stayed within DRAG of the press all along (the press goes to
## this node, and so do the moves and the release after it). A key pressed on a node puts the card on the selection.
func _node_input(event: InputEvent, node: HubNode) -> void:
	var b := event as InputEventMouseButton
	var k := event as InputEventKey
	if k:
		_keyboard = true
		_hovered = null  # until the pointer moves on a node again
		if k.pressed and not k.echo and k.keycode in [KEY_BACKSPACE, KEY_DELETE]:
			undo(node)
			node.accept_event()
	elif event is InputEventMouseMotion:
		if _keyboard or _hovered != node:
			_keyboard = false
			_hovered = node
			_show_card()
		if event.global_position.distance_to(_press_at) > DRAG:
			_press_at = Vector2.INF
	elif b and b.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		if b.pressed:
			_press_at = Vector2.INF if b.double_click else b.global_position  # a double click buys one copy, not two
		elif b.global_position.distance_to(_press_at) <= DRAG:
			_press_at = Vector2.INF
			if b.button_index == MOUSE_BUTTON_LEFT:
				buy(node)
			else:
				undo(node)


func _hover(node: HubNode, on: bool) -> void:
	if on:
		_hovered = node
	elif _hovered == node:
		_hovered = null
	_show_card()


## The card: for the node under the pointer, or after a key press for the selected one; none while the dialog shows.
func _show_card() -> void:
	var n := _card_node()
	_card.visible = n != null and not _levels.visible
	if _card.visible:
		_card.show_node(n)
		_place_card()


func _card_node() -> HubNode:
	return _hovered if _hovered and _hovered.visible else selected if _keyboard else null


## Moves the card with its node, on a pan or zoom, or as its text changes its size; what it shows stays.
func _place_card() -> void:
	var n := _card_node()
	if _card.visible and n:  # n is null for a moment while _refresh hides the node under the pointer
		_card.place(n, _web.get_global_rect())


## The dialog closed: the focus goes back to the selected node.
func _on_levels() -> void:
	_show_card()
	if not _levels.visible and is_visible_in_tree():
		selected.grab_focus()


func _refresh() -> void:
	($Bar/Coins as UiPrice).amount = Progress.coins
	var gold: UiPrice = $Bar/Gold
	gold.amount = Progress.gold
	gold.dim = gold.amount <= 0
	gold.visible = Progress.stat(&"vault") > 0.0 or gold.amount > 0  # as the HUD's
	var keys: UiPrice = $Bar/Keys
	keys.amount = Progress.keys()
	keys.dim = keys.amount <= 0
	keys.visible = Progress.keys_unlocked()
	_web.refresh(selected)
	_levels.refresh()
	_still()
	_show_card()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):  # the level dialog, a child, takes Esc first while it shows
		get_viewport().set_input_as_handled()
		Main.show_menu()
