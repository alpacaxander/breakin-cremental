@tool
class_name HubNode
extends Button
## One node of the upgrade web (docs/art.md, "Upgrade screen"): a 56 x 56 tile with its upgrade's icon
## (UpgradeIcon), its border in its category's colour. No name, pips or price on it: HubWeb's tooltip shows the
## name and price under the hovered node, and the detail panel the rest. web.tscn places one per purchase: an
## upgrade has max_rank nodes, its copies, which share its price ladder (buying any copy raises the others' price).
## See web.gd for how to add one. A key node (its upgrade's `key`) has a frame 7 px outside the tile, gold while it
## can be bought.
##
## It only shows what it is told: HubWeb works out its state from Progress and the web's links and calls show_state.
## In the editor (this is a @tool script so the web can be laid out by eye) it shows the available look in the text
## colour and its node name as a tooltip, and never reads Progress.

enum State { LOCKED, PREVIEW, AVAILABLE, OWNED }

const PITCH := Vector2(96, 96)  ## art.md: one grid step, centre to centre
const ORIGIN := Vector2(432, 304)  ## The centre of cell (0, 0), the seed's, in the web view: the view's centre
const SIZE := Vector2(56, 56)
const ICON := 48.0  ## The glyph's square, centred in the tile
const DASH := 6.0
const KEY_FRAME := 6.0  ## A key node's frame: a 2 px stroke centred this far out, so its outer edge is 7 px out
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
## Another copy of the selected node's upgrade: the selection outline, dashed.
var kin := false:
	set(v):
		kin = v
		queue_redraw()
## Whether it can be bought now (see show_state).
var affordable := false


func _ready() -> void:
	flat = true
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
			if Progress.rank(u) > _rank and Progress.owned and Progress.owned.back() == name:  # not when a copy is undone
				UiTheme.pulse(self, 0.5, UiTheme.PULSE, zoom)
			_rank = Progress.rank(u))


## Shows the node in `s`. `can` is whether it can be bought now (HubWeb.buyable): an available node's border
## pulses if so and is dim if not.
func show_state(s: State, can: bool) -> void:
	state = s
	affordable = can
	var u := upgrade
	accessibility_name = "%s, %s, %s" % [u.title, State.keys()[s].to_lower(), "costs one key" if u.key else "%d owned" % Progress.rank(u)]
	set_process(s == State.AVAILABLE and can)
	queue_redraw()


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


## The border's colour now: lit in the category's colour; slate on a preview; on offer, pulsing if it can be
## bought and dim if not.
func border() -> Color:
	if Engine.is_editor_hint() or upgrade == null:
		return Palette.TEXT
	if state == State.PREVIEW:
		return Palette.BORDER
	if state == State.AVAILABLE and not affordable:
		return Palette.dim(upgrade.meaning())
	var c := Palette.lit(Palette.of(upgrade.meaning()))
	if state == State.AVAILABLE:
		var k := lerpf(1.0, PULSE_TOP, 0.5 - 0.5 * cos(TAU * Time.get_ticks_msec() / 1000.0 / PULSE_TIME))
		c = Color(c.r * k, c.g * k, c.b * k)
	return c


func _draw() -> void:
	if state == State.LOCKED:
		return  # the web hides a locked node
	var editor := Engine.is_editor_hint() or upgrade == null
	var r := Rect2(Vector2.ZERO, size)
	var edge := r.grow(-1)  # a 2 px stroke centred 1 px in, so it stays inside the tile
	var fill := Palette.dim(upgrade.meaning()) if state == State.OWNED else Palette.BASE  # base, not clear: links run to centres
	draw_rect(r, fill)
	if state == State.AVAILABLE:
		_dashed(edge, border())
	else:
		draw_rect(edge, border(), false, 2)
	var ink := Palette.TEXT_DIM if state == State.PREVIEW else Palette.TEXT
	UpgradeIcon.draw(get_canvas_item(), &"" if editor else upgrade.id, Rect2((size - Vector2.ONE * ICON) / 2, Vector2.ONE * ICON), ink, fill)
	# The outlines, 2 px: their outer edge 6 px out, or 12 on a key node, outside its frame.
	var out := 5.0
	if not editor and upgrade.key:
		var gold := state == State.AVAILABLE and affordable
		draw_rect(r.grow(KEY_FRAME), Palette.lit(Palette.COINS) if gold else Palette.WALL, false, 2)
		out = 11.0
	var cyan := Palette.lit(Palette.PLAYER, Palette.LIT_TEXT)
	if selected:
		draw_rect(r.grow(out), cyan, false, 2)
	elif kin:
		_dashed(r.grow(out), cyan)
	elif is_hovered():
		draw_rect(r.grow(out), Palette.TEXT_DIM, false, 2)  # where the selection goes, unlit


func _dashed(r: Rect2, colour: Color) -> void:
	var p := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		draw_dashed_line(p[i], p[(i + 1) % 4], colour, 2, DASH)
