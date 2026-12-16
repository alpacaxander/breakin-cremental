class_name UiPrice
extends HBoxContainer
## A coin glyph and an amount: the coin counter in the HUD and the hub's top bar, the price on a web node's card.
## `style` is the label's type variation and sets the size; the glyph is sized to it (art.md: about a quarter of
## the number's height).
##     HudNumber   a big coin counter        Number   the hub's counters, a card's price
## The amount is lit gold, or secondary text and unlit when `dim` (a price you can't afford; never red).
## With `key` the glyph is the key instead, lit violet, and the amount primary text, since violet reads at about 3:1
## (the key counters, a key node's price); set `text` after `amount` to show a word in place of the number ("KEY",
## "2 KEYS").
## With `gold` the glyph is the Stack, lit gold, and the amount primary text too, since gold text beside the coins'
## amber would read as coins (the gold counter).

@export var amount := 0:
	set(v):
		amount = v
		_label.text = str(v)
@export var dim := false:
	set(v):
		if dim == v:
			return  # the HUD sets it every frame
		dim = v
		_paint()
@export var style := &"HudNumber":
	set(v):
		style = v
		_paint()
@export var key := false:
	set(v):
		key = v
		_coin.key = v
		_paint()
@export var gold := false:
	set(v):
		gold = v
		_coin.gold = v
		_paint()
## What the label shows: `amount`, unless set to something else after it.
var text: String:
	get:
		return _label.text
	set(v):
		_label.text = v

var _coin := UiCoin.new()
var _label := Label.new()


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	alignment = BoxContainer.ALIGNMENT_END
	add_child(_coin)
	add_child(_label)
	_coin.size_flags_vertical = SIZE_SHRINK_CENTER
	_label.text = "0"
	_paint()


## A count of keys in words: "1 KEY", "2 KEYS".
static func keys(n: int) -> String:
	return "%d KEY" % n if n == 1 else "%d KEYS" % n


func _paint() -> void:
	_label.theme_type_variation = style
	var px := UiTheme.build().get_font_size(&"font_size", style)
	_coin.side = maxf(6.0, roundf(px / 4.0))
	_coin.dim = dim
	add_theme_constant_override(&"separation", int(maxf(6.0, _coin.side * 0.8)))
	if dim or key or gold:
		_label.add_theme_color_override(&"font_color", Palette.TEXT_DIM if dim else Palette.TEXT)
	else:
		UiTheme.light(_label, Palette.COINS)
