class_name ComboFire
extends RefCounted
## The combo's fire (docs/art.md, "Combo fire"). From HOT (FROM) a fire burns up from the arena's floor, under
## the bricks, taller as the heat climbs: nothing but its bottom row as it lights, the whole field at COMBO_TOP
## (TALL). Every brick a ball breaks while it burns sends up a flame, and sparks fly up off the floor fire.
##
## Both are a spreading-fire automaton on a grid of square cells: each step, every cell takes the value of the
## cell under it (or, SWAY of the time, the one beside that) less a random cooling, so heat rises from the bottom
## row and dies on the way up. The floor fire's bottom row burns while the combo is at FROM; a flame is a block of
## cells set to FLAME, with nothing under it. Stepped STEP times a second on the CPU, a row at a time and only
## across the span of a row that burns; drawn as one texture per grid through assets/shaders/fire.gdshader,
## which colours each value from a table (a hot cell in the fire from gold at its core to the combo's fire at its
## tips, a cooler one in the dim COINS_DIM fading out) and draws it as a small square in its cell.
##
## Fx owns one: start() when it watches a round, stop() in clear(), process() every frame, ignite() on a ball's
## break. It draws `ground` and `flames` on two layers of its own at z 4 (under the stamp, the pools and the
## bricks), each with the material made here, and the sparks with its squares (draw_embers). Sizes are in units.

const FROM := 25  ## The combo count it lights at
const TALL := Vector2(0.0, 1.0)  ## Its height as a share of the field's: as it lights, and at COMBO_TOP
const CELL := 6.0
const SQUARE := 2.0  ## The square drawn in each cell
const SWAY := 0.5  ## The chance a cell takes the one under it to a side, not the one straight under it
const FLAME := 0.9  ## A break's flame starts at this, in a block FLAME_BLOCK cells across and down
const FLAME_BLOCK := Vector2i(3, 5)
const FLAME_STEPS := 48.0  ## and cools to nothing in about this many steps: 1.6 s, 192 units up
const FLAME_CELL := 4.0
const FLAME_SQUARE := 2.0
const MOST_HEIGHT := 640.0  ## A field taller than this, in units (20 rows; Arena Size), gets cells that grow with it, so a step costs no more
const STEP := 30.0  ## Steps a second
const HOT := 0.24  ## A cell at this or more is lit fire: gold at 1, the combo's fire at HOT
const FAINT := 0.05  ## Under HOT a cell is the dim COINS_DIM, fading to nothing at this
const BASE := Vector2(0.76, 0.24)  ## The burning bottom row: at least this, plus up to this at random
const EMBERS := 180.0  ## Sparks a second at full heat; a tenth of it at none
const EMBER_SIZE := Vector2(2, 4)  ## A small one and, EMBER_BIG of the time, a big one that rises faster
const EMBER_BIG := 0.3
const EMBER_RISE := Vector2(30, 60)  ## Units a second up, plus up to this times (0.5 + heat)
const EMBER_DRIFT := 15.0  ## Units a second to each side, at most
const EMBER_LIFE := Vector2(0.25, 0.6)
const EMBER_DRAG := 0.4
const EMBER_LOW := 0.7  ## A spark starts in the lower share of the fire's height

const _SHADER := preload("res://assets/shaders/fire.gdshader")


## One automaton: a value per cell, row by row from the top, and each row's span of burning cells.
class Grid:
	var cols := 0
	var rows := 0
	var cell := 0.0
	var rect: Rect2  ## Where its texture is drawn: its bottom on the field's
	var v := PackedFloat32Array()
	var lo := PackedInt32Array()  ## The first and last cell of each row over 0; lo > hi for a row that is out
	var hi := PackedInt32Array()
	var image: Image
	var texture: ImageTexture
	var empty := true  ## Nothing burns, as last uploaded

	func _init(field: Rect2, size: float) -> void:
		cell = size
		cols = ceili(field.size.x / size)
		rows = ceili(field.size.y / size)
		rect = Rect2(Vector2(field.position.x, field.end.y - rows * size), Vector2(cols, rows) * size)
		v.resize(cols * rows)
		lo.resize(rows)
		hi.resize(rows)
		lo.fill(cols)
		hi.fill(-1)
		image = Image.create_from_data(cols, rows, false, Image.FORMAT_RF, v.to_byte_array())
		texture = ImageTexture.create_from_image(image)

	## One step. `cool` is the most a cell loses on its way up a row (the mean is half). With `burning`, the
	## bottom row is lit again; without, it goes out.
	func step(cool: float, burning: bool, clock: float) -> void:
		# Taken out of the object while it is written, so the arrays are not copied on write.
		var g := v
		var l := lo
		var h := hi
		v = PackedFloat32Array()
		lo = PackedInt32Array()
		hi = PackedInt32Array()
		var sideways := int(SWAY * 256.0)
		var cooling := cool / 65535.0
		for y in range(1, rows):
			var dst := (y - 1) * cols
			for x in range(l[y - 1], h[y - 1] + 1):
				g[dst + x] = 0.0
			var first := cols
			var last := -1
			if h[y] >= l[y]:
				var src := y * cols
				# ponytail: the edge columns over the bottom row never burn, so a sideways step needs no clamp. The
				# loop costs ~2 ms a step at full height on level 3; a GPU automaton if that is ever too much.
				for x in range(maxi(l[y] - 1, 1), mini(h[y] + 1, cols - 2) + 1):
					var r := randi()
					var s := src + x
					if (r & 255) < sideways:
						s += ((r >> 7) & 2) - 1
					var e := g[s] - ((r >> 16) & 65535) * cooling
					if e > 0.0:
						g[dst + x] = e
						if last < 0:
							first = x
						last = x
			l[y - 1] = first
			h[y - 1] = last
		var bottom := (rows - 1) * cols
		for x in range(l[rows - 1], h[rows - 1] + 1):
			g[bottom + x] = 0.0
		l[rows - 1] = cols
		h[rows - 1] = -1
		if burning:
			for x in cols:
				g[bottom + x] = BASE.x + BASE.y * randf() * (0.6 + 0.4 * sin(x * 0.5 + clock))
			l[rows - 1] = 0
			h[rows - 1] = cols - 1
		v = g
		lo = l
		hi = h
		upload()

	## Sets the cells of the block centred at `at` (units) to at least `value`.
	func light(at: Vector2, block: Vector2i, value: float) -> void:
		var c := Vector2i(((at - rect.position) / cell).floor())
		for y in range(maxi(c.y - block.y / 2, 0), mini(c.y + block.y / 2, rows - 1) + 1):
			for x in range(maxi(c.x - block.x / 2, 0), mini(c.x + block.x / 2, cols - 1) + 1):
				v[y * cols + x] = maxf(v[y * cols + x], value)
				lo[y] = mini(lo[y], x)
				hi[y] = maxi(hi[y], x)
		upload()

	## Puts every cell out.
	func clear() -> void:
		v.fill(0.0)
		lo.fill(cols)
		hi.fill(-1)
		upload()

	func upload() -> void:
		var out := true
		for y in rows:
			if hi[y] >= lo[y]:
				out = false
				break
		if out and empty:
			return
		empty = out
		image.set_data(cols, rows, false, Image.FORMAT_RF, v.to_byte_array())
		texture.update(image)


class Ember:
	var pos: Vector2
	var vel: Vector2
	var size := 0.0
	var age := 0.0
	var life := 0.0
	var colour: Color


var ground: Grid  ## null until start()
var flames: Grid
var embers: Array[Ember] = []
var ground_material := _material(SQUARE / CELL)
var flame_material := _material(FLAME_SQUARE / FLAME_CELL)
var burning := false  ## The combo is at FROM or more

var _lut_image := Image.create_empty(256, 1, false, Image.FORMAT_RGBA8)
var _lut := ImageTexture.create_from_image(_lut_image)
var _heat := -1.0  ## The heat _lut was painted for
var _rows := 0.0  ## The floor fire's height now, in rows
var _clock := 0.0
var _lit := 0  ## Steps it has burned since it lit: the bottom row flickers on these, not the wall clock
var _owed := 0.0  ## Sparks owed, a fraction of one


func _init() -> void:
	ground_material.set_shader_parameter("lut", _lut)
	flame_material.set_shader_parameter("lut", _lut)


## Builds the grids over `field` (Board.field(), in units), with nothing burning.
func start(field: Rect2) -> void:
	var grow := maxf(1.0, field.size.y / MOST_HEIGHT)  # ponytail: coarser cells past 20 rows; a GPU automaton if bigger fields need its detail
	ground = Grid.new(field, CELL * grow)
	flames = Grid.new(field, FLAME_CELL * grow)
	stop()


## Puts it all out at once.
func stop() -> void:
	if ground:
		ground.clear()
		flames.clear()
	embers.clear()
	burning = false
	_clock = 0.0
	_owed = 0.0


## The floor fire's height at `heat`, as a share of the field's: TALL.x as it lights at FROM, TALL.y at the top.
static func height(heat: float) -> float:
	var from := Fx.heat_of(FROM)
	return lerpf(TALL.x, TALL.y, clampf((heat - from) / (1.0 - from), 0.0, 1.0))


## A frame: steps the fire as many times as `delta` holds (two at most), and moves and adds sparks.
func process(delta: float, heat: float) -> void:
	if ground == null:
		return
	if heat != _heat:
		_heat = heat
		_paint()
	burning = heat >= Fx.heat_of(FROM)  # and not after the round ends, which puts the heat to 0
	_rows = ground.rows * height(heat)
	_clock += delta
	var steps := 0
	while _clock >= 1.0 / STEP:
		_clock -= 1.0 / STEP
		steps += 1
		if steps <= 2:  # a long frame does not pile up steps
			var t := _lit / (STEP * 0.9)
			_lit = _lit + 1 if burning else 0
			ground.step(2.0 / maxf(_rows, 0.5), burning, t)
			flames.step(2.0 * FLAME / FLAME_STEPS, false, t)
	var keep := exp(-EMBER_DRAG * delta)
	for i in range(embers.size() - 1, -1, -1):
		var e := embers[i]
		e.age += delta
		if e.age >= e.life:
			embers.remove_at(i)
			continue
		e.vel *= keep
		e.pos += e.vel * delta
	if not burning:
		return
	_owed += EMBERS * (0.1 + 0.9 * heat) * delta
	while _owed >= 1.0:
		_owed -= 1.0
		var e := Ember.new()
		var big := randf() < EMBER_BIG
		var lift := randf_range(EMBER_BIG, 1.0) if big else randf_range(0.0, EMBER_BIG)  # a big one rises faster
		var rise := EMBER_RISE.x + lift * EMBER_RISE.y * (0.5 + heat)
		var x := randf_range(ground.rect.position.x, ground.rect.end.x)
		e.pos = Vector2(x, ground.rect.end.y - randf() * _rows * ground.cell * EMBER_LOW)
		e.vel = Vector2(randf_range(-EMBER_DRIFT, EMBER_DRIFT), -rise)
		e.size = EMBER_SIZE.y if big else EMBER_SIZE.x
		e.life = randf_range(EMBER_LIFE.x, EMBER_LIFE.y)
		e.colour = Palette.fire(heat * randf())
		embers.append(e)


## A ball broke a brick whose middle is `at` (units): a flame goes up from it while the fire burns.
func ignite(at: Vector2) -> void:
	if burning and flames:
		flames.light(at, FLAME_BLOCK, FLAME)


## Draws the sparks on `on`, lit and fading as Fx's squares do.
func draw_embers(on: CanvasItem) -> void:
	for e in embers:
		var side := Vector2.ONE * e.size
		on.draw_rect(Rect2(e.pos - side * 0.5, side), Fx._lit(e.colour, Palette.LIT * pow(1.0 - e.age / e.life, Fx.FADE)))


## Draws `grid` on `on`, a layer with the grid's material. Nothing while it is out.
static func draw(on: CanvasItem, grid: Grid) -> void:
	if grid and not grid.empty:
		on.draw_texture_rect(grid.texture, grid.rect, false)


## The colour table for the heat now: a value from HOT to 1 is the fire from the combo's (at HOT) to gold (at 1),
## so the tips take the heat and the core stays gold; under HOT the dim, drawn to show (v - FAINT) / (HOT - FAINT)
## of the way to it (see Fx.SCREEN_GAMMA).
func _paint() -> void:
	for i in 256:
		var v := i / 255.0
		var c := Palette.CLEAR
		if v >= HOT:
			c = Palette.fire(_heat * (1.0 - (v - HOT) / (1.0 - HOT)))
		elif v >= FAINT:
			c = Color(Palette.COINS_DIM, pow((v - FAINT) / (HOT - FAINT), Fx.SCREEN_GAMMA))
		_lut_image.set_pixel(i, 0, c)
	_lut.update(_lut_image)


static func _material(fill: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _SHADER
	m.set_shader_parameter("fill", fill)
	m.set_shader_parameter("hot", HOT)
	m.set_shader_parameter("boost", Palette.LIT)
	return m
