@tool
extends TileMapLayer
## The root of every level scene (levels/level_<n>.tscn). A level is painted in the editor: one tile per brick,
## on bricks.tres, whose tiles are brick cells (16 x 64), so a brick can only land on a legal cell. Each tile
## shows its HP as a digit, and its custom data `hp` is what Levels.read() uses. Here the tiles are tinted with
## the game's HP colours (Palette.hp) and the grid's edge is outlined, so what you paint looks like the board.
## To add an HP step: add a tile to bricks.tres with its digit and set its `hp`. The tile with `hp` 0, hollow
## with a cross, is not a brick but a mark for the balance bot to aim at (see Levels), tinted cyan here.
## The game never shows this scene; Levels.read() turns it into a Board.

## The name in the hub and on the level screen.
@export var title := ""
## The boss's HP (Board.boss_hp): killing it clears the level. It comes in at `length` (Round, THE BOSS).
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
## On a repeating level, the end distance: the column (as painted) where phase 1's pattern ends. The boss starts
## there, and phase 2 is the pattern going on around it to its far side (Board.length, Round, THE BOSS).
## 0 repeats for ever.
@export var length := 0
## Brick Density (Board.densify): what each rank does to the pattern, index 0 the pattern as painted and 1 on each
## rank. The pattern is bands `density_band` square rows tall from the top, each band's bricks set every
## `density_repeat` columns (index 0 is `repeat`), every other band `density_shift` columns further back. A rank
## lays each band out again on its own numbers from the pattern's front column, and adds bands down while they fit.
## `density_size` is the advance's `size` at each rank (LevelMove; index 0 is its own). Empty: density does nothing.
@export var density_repeat := PackedInt32Array()
@export var density_band := PackedInt32Array()
@export var density_shift := PackedInt32Array()
@export var density_size := PackedInt32Array()
## Its colours (Palette.TINTS): the screen's background, the backdrop's light, the specks and the walls.
@export_enum("violet", "sea", "rust") var tint := "violet"
## The faint pattern under the bricks that steps with them at half their distance (LevelArena, BACKDROP).
@export_enum("none", "columns", "pairs", "checker") var motif := "none"
## Grid rows: a multiple of 4. Columns are always rows x 3.75; the outline shows where the grid ends.
@export_range(4, 64, 4) var rows := 16:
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
