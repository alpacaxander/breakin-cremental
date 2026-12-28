class_name HubCard
extends PanelContainer
## A web node's card (plan/mockups/r/049-6-upgrade-web-back.html, A, with 077's value row): the upgrade's name with
## the price at the end of its row (the next copy's coins, its gold beside the Stack on a gold node, or 1 KEY on a key node; none once
## maxed), amber when it can be bought now and secondary text otherwise; then the upgrade's total now, an arrow and
## the total with the next copy (only the total once maxed, no row on an on switch: Upgrade.shows); then what a copy
## does. No count of copies. Its top edge is in the node's category colour. It takes no clicks, so the nodes under
## it can still be pointed at. The hub says when it shows and where.

const GAP := 12.0  ## px from the node's edge, or its key frame, to the card
const INSET := 4.0  ## px the card keeps inside the web view
const TOP := 4.0  ## the coloured top edge

var _top := Palette.BORDER
var _arrow := Palette.BORDER


func _ready() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Palette.PANEL
	box.border_color = Palette.BORDER
	box.set_border_width_all(2)
	box.border_width_top = int(TOP)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 12
	add_theme_stylebox_override(&"panel", box)
	var arrow: Control = %Arrow
	arrow.draw.connect(func() -> void: UpgradeIcon.draw(arrow, &"arrow", Rect2(Vector2.ZERO, arrow.size), _arrow, Palette.PANEL))
	minimum_size_changed.connect(reset_size)  # shrink to a shorter text too; a Control only grows by itself


## Shows `node` in the state HubWeb last gave it: no price once maxed, a lit one when it can be bought now.
func show_node(node: HubNode) -> void:
	var u := node.upgrade
	var r := Progress.rank(u)
	var maxed := Progress.maxed(u)
	(%Name as Label).text = u.title
	(%Text as Label).text = u.text
	var price: UiPrice = %Price
	price.visible = not maxed
	price.key = u.key_cost(r) > 0
	price.gold = u.in_gold
	price.amount = Progress.cost(u)
	if price.key:
		price.text = UiPrice.keys(u.keys)
	price.dim = not node.affordable
	(%Value as Control).visible = u.shows != Upgrade.Shows.NONE
	var now: Label = %Now
	now.text = value(u, r)
	now.add_theme_color_override(&"font_color", Palette.TEXT if maxed else Palette.TEXT_DIM)
	(%Arrow as Control).visible = not maxed
	(%Next as Control).visible = not maxed
	if not maxed:
		(%Next as Label).text = value(u, r + 1)
	_top = Palette.lit(Palette.of(u.meaning()))
	_arrow = Palette.lit(Palette.of(u.meaning()), Palette.LIT_TEXT)
	queue_redraw()
	(%Arrow as Control).queue_redraw()


## The upgrade's total with `r` copies, as the card's value row reads it (Upgrade.shows): its stat as Progress.stat
## gives it with `r` copies in place of those owned, a percent upgrade's as a share of the base.
static func value(u: Upgrade, r: int) -> String:
	var b := Progress.balance
	var base := b.base(u.stat)
	var v := Progress.stat(u.stat) + u.total(r, base) - u.total(Progress.rank(u), base)
	# ponytail: the stats a rule reads through something else, read the same way here. A new one adds a line.
	match u.stat:
		&"combo_rank":  # Combo Window: the window at the combo's start, combos on
			v = Combo.start_window(b, r + 1)
		&"return_lane":  # the cap on an inbound ball, none with no copy
			var share := Round.return_share(r)
			return "–" if share == INF else "×%s" % _num(share)
		&"booster_one_way":  # the cooldown after a bounce, none with no copy
			var cool := Round.booster_cooldown(r)
			return "–" if cool == INF else "%s s" % _num(cool)
		&"explosion_reach":  # in grid squares
			v /= Board.CELL.x
		&"explosive_grow":  # the explosive brick's size
			var side := Round.explosive_size(v)
			return "%d × %d" % [side, side]
	if u.percent:
		v /= base
	match u.shows:
		Upgrade.Shows.PERCENT:
			return "%s%%" % _num(v * 100)
		Upgrade.Shows.TIMES:
			return "×%s" % _num(v)
		Upgrade.Shows.SECONDS:
			return "%s s" % _num(v)
	return _num(v)


## A number with at most two decimals and no trailing zeros: 5, 0.75, 2.4.
static func _num(v: float) -> String:
	return ("%.2f" % v).rstrip("0").rstrip(".")


## Puts the card beside `node`: to its right, or to its left where the right edge of `view` is too near, and inside
## `view` top to bottom. Both in global coordinates.
func place(node: HubNode, view: Rect2) -> void:
	var r := node.get_global_rect()
	var gap := GAP + (HubNode.KEY_FRAME + 1) * node.zoom if node.keyed else GAP
	var x := r.end.x + gap
	if x + size.x > view.end.x - INSET:
		x = r.position.x - gap - size.x
	global_position = Vector2(maxf(view.position.x + INSET, x), clampf(r.position.y, view.position.y + INSET, view.end.y - size.y - INSET))


func _draw() -> void:
	draw_rect(Rect2(0, 0, size.x, TOP), _top)
