class_name UiCoin
extends Control
## The coin glyph (art.md, "UI pieces"): a gold square turned 45°, lit. Its box is the turned square's
## diagonal, centred. With `key`, the key glyph instead: a violet key lying flat, as tall as the coin's box. With
## `gold`, the Stack instead (117's round 6): three gold bars, two under one, as tall as the key. Beside a number,
## use UiPrice, which sizes it to the number.

## The key glyph on its 14 x 8 grid: an 8 x 8 head round a 3 x 3 hole, a 6 x 2 shaft and a 2 x 2 tooth.
const KEY_RECTS: Array[Rect2] = [Rect2(0, 0, 8, 2.5), Rect2(0, 5.5, 8, 2.5), Rect2(0, 2.5, 2.5, 3), Rect2(5.5, 2.5, 2.5, 3),
		Rect2(8, 3, 6, 2), Rect2(11, 5, 2, 2)]
const KEY_UNIT_MIN := 1.25  ## px per grid step at the smallest: below it the hole closes up
## The Stack on its 13 x 6 grid: a bar on top, its top row narrower, and two side by side under it.
const STACK_RECTS: Array[Rect2] = [Rect2(4, 0, 5, 1), Rect2(3, 1, 7, 1), Rect2(1, 3, 5, 1), Rect2(7, 3, 5, 1),
		Rect2(0, 4, 6, 2), Rect2(7, 4, 6, 2)]
const STACK_GRID := Vector2(13, 6)

## The square's side in pixels: about a quarter of the number's font size.
@export var side := 16.0:
	set(v):
		side = v
		_fit()
## A price you can't afford: secondary text, unlit. art.md: never red.
@export var dim := false:
	set(v):
		dim = v
		queue_redraw()
## Draws the key glyph: a price in keys, or the keys held.
@export var key := false:
	set(v):
		key = v
		_fit()
## Draws the Stack: gold held (Round, VAULTS).
@export var gold := false:
	set(v):
		gold = v
		_fit()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_fit()


## px per step of the key glyph's grid.
func unit() -> float:
	return maxf(KEY_UNIT_MIN, side * sqrt(2.0) / 8)


## px per step of the Stack's grid: as tall as the key's 8 steps.
func _stack_unit() -> float:
	return unit() * 8 / STACK_GRID.y


func _fit() -> void:
	var box := STACK_GRID * _stack_unit() if gold else Vector2(14, 8) * unit() if key else Vector2.ONE * side * sqrt(2.0)
	custom_minimum_size = box.ceil()
	queue_redraw()


func _draw() -> void:
	var colour := Palette.TEXT_DIM if dim else Palette.lit(Palette.GOLD if gold else Palette.KEYS if key else Palette.COINS)
	var c := size / 2
	if gold:
		var u := _stack_unit()
		_rects(self, STACK_RECTS, c - STACK_GRID / 2 * u, u, colour)
		return
	if key:
		draw_key(self, c, unit(), colour)
		return
	var h := side * sqrt(2.0) / 2
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -h), c + Vector2(h, 0), c + Vector2(0, h), c + Vector2(-h, 0)]), colour)


## The key glyph on `on`, centred on `centre`, `u` px per grid step: the HUD's flying keys draw it too.
static func draw_key(on: CanvasItem, centre: Vector2, u: float, colour: Color) -> void:
	_rects(on, KEY_RECTS, centre - Vector2(7, 4) * u, u, colour)


## The Stack on `on`, its top left at `at`, `u` px per grid step: a gold node's mark on the web (HubNode) draws it too.
static func draw_stack(on: CanvasItem, at: Vector2, u: float, colour: Color) -> void:
	_rects(on, STACK_RECTS, at, u, colour)


static func _rects(on: CanvasItem, rects: Array[Rect2], at: Vector2, u: float, colour: Color) -> void:
	for r in rects:
		on.draw_rect(Rect2(at + r.position * u, r.size * u), colour)
