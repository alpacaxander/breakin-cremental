@tool
class_name HubNode
extends Button
## One node of the upgrade web (plan/mockups/r/049-6-upgrade-web-back.html): a 72 x 72 tile, its border in its
## category's colour, with its upgrade's icon (UpgradeIcon) and no text. The hub's card gives the name, price and
## effect. web.tscn places one per upgrade, holding all its copies (077's option B): a click buys the next. See web.gd
## for how to add one. Part-owned, it fills from the bottom with its category's dim by the share of copies owned. A
## key node (keyed: a key upgrade's, whose first copy costs keys) has a frame 9 px outside the tile, amber while it
## can be bought. A gold node (Upgrade.in_gold) has the Stack in its top left corner: the colour is the category's.
##
## It only shows what it is told: HubWeb works out its state from Progress and the web's links and calls show_state.
## In the editor (this is a @tool script so the web can be laid out by eye) it shows the available look in the text
## colour and its node name as a tooltip, and never reads Progress.
##
## The mouse never presses it (button_mask 0): the hub reads clicks from gui_input, so a drag that ends on the node
## it began on pans and buys nothing. Enter or Space presses it.

enum State { LOCKED, PREVIEW, AVAILABLE, OWNED }  # OWNED: one copy or more

const PITCH := Vector2(52, 52)  ## One grid step, centre to centre: half a node's pitch (104), so groups can sit apart by a step and a half
const ORIGIN := Vector2(616, 304)  ## The centre of cell (0, 0), the seed's, in the web view: the view's centre
const SIZE := Vector2(72, 72)
const ICON := Vector2(12, 12)  ## The glyph's 48 px square (3 px a unit), centred; its badge reaches 6 px past it
const DASH := 6.0
const KEY_FRAME := 8.0  ## A key node's frame: a 2 px stroke centred this far out, so its outer edge is 9 px out
const GOLD_MARK := Vector2(4, 3)  ## A gold-priced node's Stack, 1.5 px a step (19.5 x 9), top left between the border and the glyph
const GOLD_UNIT := 1.5
const PULSE_TIME := 1.6  ## s: one swell of an affordable node's border
const PULSE_TOP := 1.6  ## Its brightest, times the lit colour

## The upgrade this node sells: a .tres from data/upgrades/.
@export var upgrade: Upgrade:
	set(v):
		upgrade = v
		_place()
## Where it sits on the web's grid: column, row. (0, 0) is the seed's, at the centre of the view.
@export var cell := Vector2i.ZERO:
	set(v):
		cell = v
		_place()
## The seed is open from the start. The web has one, drawn like any other node.
@export var is_seed := false:
	set(v):
		is_seed = v
		_place()
## The nodes this one is connected to. A link is listed on either end, once; the web draws each as a line.
@export var links: Array[NodePath] = []

var state := State.AVAILABLE
var _rank := 0  # the copies of the upgrade owned at the last rank_changed: a pulse only when it rises
## The web view's zoom, which HubWeb also sets as this node's scale: a pulse swells from it and settles back to it.
var zoom := 1.0
## Drawn with the selection outline.
var selected := false:
	set(v):
		selected = v
		queue_redraw()
## A key upgrade's node (Upgrade.keys): its first copy costs keys, its later copies coins.
var keyed: bool:
	get:
		return upgrade != null and upgrade.keys > 0


## Whether it can be bought now (see show_state).
var affordable := false


func _ready() -> void:
	flat = true
	button_mask = 0
	if not Engine.is_editor_hint():
		add_to_group(Sfx.QUIET)  # what a press does has its own cue
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_filter = MOUSE_FILTER_PASS  # the wheel and drags over a node go on to the web, which pans and zooms
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	set_process(false)
	add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())  # the focused node is the selected one, which draws its own ring
	_place()
	if not Engine.is_editor_hint():  # this node was just bought: it swells for a moment
		_rank = Progress.rank(upgrade)
		Progress.rank_changed.connect(func(u: Upgrade) -> void:
			if u != upgrade:
				return
			if Progress.rank(u) > _rank:  # not when a copy is undone
				UiTheme.pulse(self, 0.5, UiTheme.PULSE, zoom)
			_rank = Progress.rank(u))


## Shows the node in `s`. `can` is whether its next copy can be bought now (HubWeb.buyable): an available or
## part-owned node's border pulses if so and is dim if not.
func show_state(s: State, can: bool) -> void:
	state = s
	affordable = can
	var u := upgrade
	accessibility_name = "%s, %s, %s" % [u.title, State.keys()[s].to_lower(), "costs %s" % UiPrice.keys(u.keys).to_lower() if u.key_cost(Progress.rank(u)) else "%d owned" % Progress.rank(u)]
	set_process(_open() and can)
	queue_redraw()


## On offer: available, or owned with copies left to buy.
func _open() -> bool:
	return state == State.AVAILABLE or (state == State.OWNED and not Progress.maxed(upgrade))


func _process(_delta: float) -> void:
	queue_redraw()  # the pulse


## Where the node sits in web.tscn's layout: at zoom 1 with no pan.
func home() -> Rect2:
	return Rect2(ORIGIN + Vector2(cell) * PITCH - size / 2, size)


func _place() -> void:
	size = SIZE
	pivot_offset = size / 2
	position = home().position
	if Engine.is_editor_hint():
		tooltip_text = String(name)


## The border's colour now: lit in the category's colour; slate on a preview; on offer (available or part-owned),
## pulsing if it can be bought and dim if not.
func border() -> Color:
	if Engine.is_editor_hint() or upgrade == null:
		return Palette.TEXT
	if state == State.PREVIEW:
		return Palette.BORDER
	if _open() and not affordable:
		return Palette.dim(upgrade.meaning())
	var c := Palette.lit(Palette.of(upgrade.meaning()))
	if _open():
		var k := lerpf(1.0, PULSE_TOP, 0.5 - 0.5 * cos(TAU * Time.get_ticks_msec() / 1000.0 / PULSE_TIME))
		c = Color(c.r * k, c.g * k, c.b * k)
	return c


func _draw() -> void:
	if state == State.LOCKED:
		return  # the web hides a locked node
	var editor := Engine.is_editor_hint() or upgrade == null
	var r := Rect2(Vector2.ZERO, size)
	var edge := r.grow(-1)  # a 2 px stroke centred 1 px in, so it stays inside the tile
	draw_rect(r, Palette.BASE)  # base, not clear: links run to centres
	var top := size.y  # owned, the dim fill rises from the bottom by the share of copies owned
	if state == State.OWNED:
		top = size.y * (1.0 - float(Progress.rank(upgrade)) / upgrade.max_rank)
		draw_rect(Rect2(0, top, size.x, size.y - top), Palette.dim(upgrade.meaning()))
	# ponytail: the badge's cut-out takes the fill under its centre; on a part-owned node the line may cross it.
	var fill := Palette.dim(upgrade.meaning()) if top <= ICON.y + 14.5 * 3 else Palette.BASE
	if _open():
		_dashed(edge, border())
	else:
		draw_rect(edge, border(), false, 2)
	var ink := Palette.TEXT_DIM if state == State.PREVIEW else Palette.TEXT
	UpgradeIcon.draw(self, &"" if editor else upgrade.id, Rect2(ICON, Vector2.ONE * 48), ink, fill)
	if not editor and upgrade.in_gold:  # priced in gold: the Stack top left, as on its card
		draw_rect(Rect2(Vector2(2, 2), GOLD_MARK - Vector2(2, 2) + UiCoin.STACK_GRID * GOLD_UNIT + Vector2.ONE), Palette.BASE)  # cut out of the fill
		UiCoin.draw_stack(self, GOLD_MARK, GOLD_UNIT, Palette.TEXT_DIM if state == State.PREVIEW else Palette.lit(Palette.GOLD))
	# The outlines, 2 px: their outer edge 6 px out, or 12 on a key node, outside its frame.
	var out := 5.0
	if not editor and keyed:
		var gold := state == State.AVAILABLE and affordable
		draw_rect(r.grow(KEY_FRAME), Palette.lit(Palette.COINS) if gold else Palette.WALL, false, 2)
		out = 11.0
	var blue := Palette.lit(Palette.PLAYER, Palette.LIT_TEXT)
	if selected:
		draw_rect(r.grow(out), blue, false, 2)
	elif is_hovered():
		draw_rect(r.grow(out), Palette.TEXT_DIM, false, 2)  # where the selection goes, unlit


func _dashed(r: Rect2, colour: Color) -> void:
	var p := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		draw_dashed_line(p[i], p[(i + 1) % 4], colour, 2, DASH)
