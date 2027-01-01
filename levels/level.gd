@tool
extends TileMapLayer
## The root of every pattern scene (levels/<name>.tscn) and level scene (levels/level_<n>.tscn, a place). A pattern is painted in the editor: one tile per brick,
## on bricks.tres, whose tiles are brick cells (16 x 64), so a brick can only land on a legal cell. Each tile
## shows its HP as a digit, and its custom data `hp` is what Levels.read() uses. Here the tiles are tinted with
## the game's HP colours (Palette.hp) and the grid's edge is outlined, so what you paint looks like the board.
## To add an HP step: add a tile to bricks.tres with its digit and set its `hp`. The tile with `hp` 0, hollow
## with a cross, is not a brick but a mark for the balance bot to aim at (see Levels), tinted cyan here.
## The game never shows this scene; Levels.read() turns it into a Board.

## A level that plays a pattern scene (levels/<name>.tscn, such as stairs) rather than its own tiles: the pattern
## gives its bricks, title, colours, advance, repeat and density; this scene gives the place, its HP, boss and `keys`,
## so a pattern moves between places with nothing to retune (Levels.read). Every level is Board.ROWS rows, at one pace
## and length for its size (Board.schedule), so a place has no rows, length or pace of its own.
@export var pattern: PackedScene
## The name in the hub and on the level screen.
@export var title := ""
## The boss's HP (Board.boss_hp): killing it clears the level. It comes in at its length (Board.schedule; Round, THE BOSS).
@export var boss_hp := 0
## Brick HP at the pattern's front column and at its last column, before the moat; a painted brick's HP is
## multiplied by its column's (Round, BRICK HP; docs/design/bricks.md "Brick HP"). Paint 1 HP bricks.
@export var front_hp := 1.0
@export var back_hp := 1.0
## The keys its first clear pays (Progress.keys).
@export var keys := 1
## A moving level's waves and their timing (Board.advance, LevelMove); none stands still. A moving level may paint
## bricks right of the outline, off screen, to come into view.
@export var advance: LevelMove
## On a moving level, the pattern's width in columns: the bricks painted in the last `repeat` columns are copied
## every `repeat` columns further right, for ever (Board.repeat). 0 repeats nothing.
@export var repeat := 0
## A pattern's own end distance, read by name (Levels.read_named: the tests' and the bot's) at its own rows: the column
## (as painted) where phase 1's pattern ends and the boss starts (Board.length, Round, THE BOSS). 0 repeats for ever. A
## level's length is its size's (Board.schedule), not this.
@export var length := 0
## The layouts its density packs the pattern to (Board.densify), index 0 the pattern as painted, as
## Vector4i(repeat, band, shift, size). The pattern is bands `band` square rows tall from the top, each band's bricks
## set every `repeat` columns (index 0 is `repeat` above), every other band `shift` columns further back. A layout
## lays each band out again on its own numbers from the pattern's front column, and adds bands down while they fit.
## `size` is the advance's `size` at the layout (LevelMove; index 0 is its own). A layout's fill is fills[0] times
## index 0's repeat x band over its own; a round takes the one nearest its density. Empty: density does nothing.
@export var density: Array[Vector4i] = []
## Its density, the share of the pattern that is bricks in percent, at each Brick Density rank: index 0 the pattern as
## painted, then one a rank (Board.fills).
@export var fills: Array[float] = []
## Stairs (Board.slope): the columns each brick row's diagonal bands stand right of the row above's, and its density
## widens the bands rather than taking a layout. 0 for a pattern of layouts.
@export var slope := 0
## Scatter (Board.noise): the noise its density follows over the whole pattern, by square, and its density rises on it
## rather than taking a layout (Board.densify). Paint its front column. None for a pattern of layouts.
@export var noise: FastNoiseLite
## Its colours (Palette.TINTS): the screen's background, the backdrop's light, the specks and the walls.
@export_enum("violet", "sea", "rust", "moss", "olive", "umber", "teal", "indigo", "sea_green", "drab") var tint := "violet"
## The faint pattern under the bricks that steps with them at half their distance (LevelArena, BACKDROP).
@export_enum("none", "columns", "pairs", "checker", "halftone", "stripes", "frames", "battlements", "tracks", "hazard", "braces") var motif := "none"
## Its look (436): the switches of Fx.looks it plays with, set as its level opens (Fx.use_look); the owner's pick of
## its presets in the preset picker (src/debug/looks.json). The default is today's look, the six beats on.
@export var look := PackedStringArray(["warn", "landShake", "landSquares", "arrive", "hitFlash", "breakFx"])
## A pattern's grid rows as painted: a multiple of 4; Levels.read cuts or tiles it to Board.ROWS. Columns are always
## rows x 3.75; the outline shows where the grid ends. A place's is not read.
@export_range(4, 32, 4) var rows := 16:
	set(value):
		rows = value
		queue_redraw()


func _draw() -> void:
	draw_rect(Board.new(rows).grid(), Palette.BORDER, false, 2.0)


func _use_tile_data_runtime_update(_coords: Vector2i) -> bool:
	return true


func _tile_data_runtime_update(_coords: Vector2i, tile_data: TileData) -> void:
	var hp: int = tile_data.get_custom_data(&"hp")
	tile_data.modulate = (Palette.BRICK if hp == 1 else Palette.TOUGH) if hp > 0 else Palette.PLAYER  # in the editor only, so 2 HP and up stand out; 0 is the bot's aim mark, see Levels
