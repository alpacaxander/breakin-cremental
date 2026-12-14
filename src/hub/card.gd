class_name HubCard
extends PanelContainer
## A web node's card (plan/mockups/r/049-6-upgrade-web-back.html, A): the upgrade's name with the price at the end
## of its row (the next copy's coins, or 1 KEY, 2 KEYS on a key node; none once owned), gold when it can be bought
## now and secondary text otherwise, and what a copy does under it. Its top edge is in the node's category colour.
## It takes no clicks, so the nodes under it can still be pointed at. The hub says when it shows and where.

const GAP := 12.0  ## px from the node's edge, or its key frame, to the card
const INSET := 4.0  ## px the card keeps inside the web view
const TOP := 4.0  ## the coloured top edge

var _top := Palette.BORDER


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
	minimum_size_changed.connect(reset_size)  # shrink to a shorter text too; a Control only grows by itself


## Shows `node` in the state HubWeb last gave it: no price once owned, a lit one when it can be bought now.
func show_node(node: HubNode) -> void:
	var u := node.upgrade
	(%Name as Label).text = u.title
	(%Text as Label).text = u.text
	var price: UiPrice = %Price
	price.visible = node.state != HubNode.State.OWNED
	price.key = node.keyed
	price.amount = node.cost()
	if node.keyed:
		price.text = UiPrice.keys(u.keys)
	price.dim = not node.affordable
	_top = Palette.lit(Palette.of(u.meaning()))
	queue_redraw()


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
