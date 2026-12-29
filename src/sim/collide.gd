class_name Collide
## Swept collision for a ball (docs/design/physics.md, "Collision"), and the overlap test a moving level uses.
## Only Round calls it; nothing outside the rules depends on its shape.
##
## HOW THE SWEEP WORKS. The ball is a square that never turns, so it is treated as its centre point and every
## solid is grown by half the ball: a wall, a brick and the paddle by a plain margin. The ball's line is then
## a ray against those shapes and the nearest entry wins. Nothing is tested by overlap after a move, so no speed
## and no step size passes through anything.
##
## The ray starts at Ball.from, where the ball last changed direction, not at Ball.pos. A contact is the same
## number whether the ball got there in one step or in ten, so a round bounces in the same places at any tick
## rate (with one ball and a paddle that is not moving as the ball lands; see Round).
##
## WHAT IT DECIDES:
##   - A brick is hit on the face the ray enters through: one of LEFT, RIGHT, UP, DOWN. An exact corner takes
##     the side face. When the ball lands across two bricks at once, the one more of the ball is on takes the
##     hit, so a seam inside a wall of bricks is never an edge.
##   - The paddle meets only a ball not moving right, on its face and its ends, so its ends save a ball too and
##     a ball moving right, such as one the Shield sent back, passes through it from behind. If the paddle moves
##     onto a ball that is heading out, the ball bounces where it is and is then let out of the paddle.
##   - The Shield's face (Round, THE SHIELD) is a wall for a ball moving left that is not already past it.
##   - A body of a loose crate (Jostle, Crate) is met in the crate's frame, on the face the ray enters through
##     there, so its normal is that face's, turned with the crate (crates()).
##   - A booster is met as any brick; Round lets the ball through it (BOOSTERS), and the bricks in Ball.through are not met.
##   - A ball that is already inside something by more than SKIN is let out of it, never pushed.

## How deep, in units, a ball may be inside something and still bounce off it. It only has to cover rounding;
## anything deeper means the thing moved onto the ball. Also the least overlap that counts for overlap().
const SKIN := 0.01

# What the last _slab that found a hit also found: the surface normal, and for a face that
# lies along an axis the coordinate the ball's centre has on it (else NAN). Kept here so a miss allocates nothing.
static var _normal: Vector2
static var _plane: float
static var _met: Brick  # what the last crates() met


## The first thing `ball` touches while moving `distance` units along its dir, or null if nothing is in the way.
## hit.point is where the ball's centre is then, and hit.travel how far that is from where it is now.
static func sweep(round: Round, ball: Ball, distance: float) -> Hit:
	var a := ball.from
	var d := ball.dir
	var gone := ball.gone
	var limit := gone + distance
	var h := ball.size * 0.5
	var size := round.board.size()
	# The best so far. `t` is a distance along the ray from `a`.
	var t := INF
	var normal := Vector2.ZERO
	var plane := NAN
	var surface := Hit.Surface.WALL

	# The walls are lines, so a ball that is somehow past one is brought back to it.
	if d.y < 0.0:
		t = maxf((h - a.y) / d.y, gone)
		normal = Vector2.DOWN
		plane = h
	elif d.y > 0.0:
		t = maxf((size.y - h - a.y) / d.y, gone)
		normal = Vector2.UP
		plane = size.y - h
	if d.x > 0.0:
		var wall := round.back_wall()
		var back := maxf((wall - h - a.x) / d.x, gone)
		if back < t:
			t = back
			normal = Vector2.LEFT
			plane = wall - h
	elif d.x < 0.0 and round.shield > 0:
		var face := round.shield_face(round.shield - 1) + h
		if a.x + d.x * gone >= face - SKIN:  # one already past it is behind the Shield and goes on out
			var at := maxf((face - a.x) / d.x, gone)
			if at < t:
				t = at
				normal = Vector2.RIGHT
				plane = face
				surface = Hit.Surface.SHIELD

	var far := minf(limit, t)
	var p := a + d * gone
	var q := a + d * far

	var pad := round.paddle.rect(round.board.size().y).grow(h)
	var e := _slab(pad.position.x, pad.position.y, pad.end.x, pad.end.y, a, d, gone) if d.x <= 0.0 and round.paddle.length > 0.0 else INF  # at 0 it catches nothing
	if e == INF and d.x < 0.0 and round.paddle.length > 0.0 and pad.grow(-SKIN).has_point(p):
		e = gone  # the paddle moved onto a ball that is heading out
		_plane = NAN
		_normal = Vector2.RIGHT if p.x >= round.paddle.x else (Vector2.UP if p.y < pad.get_center().y else Vector2.DOWN)
	if e < t:
		t = e
		normal = _normal
		plane = _plane
		surface = Hit.Surface.PADDLE

	# Bricks: the bodies on the squares the ball's square can reach in this move, each by the rects of its shape where
	# it stands as it slides (Brick.slide): its squares are at most the board's reach from there.
	var squares := round.board.squares
	var sq := Board.SQUARE
	var share := -INF  # how much of the ball is on the best rect, along the face it hit
	var brick: Brick = null
	var last: Brick = null  # the body just swept: a column's squares of one body come together
	var reach := round.board.reach(round.clock) + Vector2.ONE * (h + 1.0)
	var x0 := floori((minf(p.x, q.x) - reach.x) / sq)  # past the paddle-side edge too (Board.bricks_in)
	var x1 := mini(floori((maxf(p.x, q.x) + reach.x) / sq), round.board.cols - 1)
	var y0 := maxi(floori((minf(p.y, q.y) - reach.y) / sq), 0)
	var y1 := mini(floori((maxf(p.y, q.y) + reach.y) / sq), round.board.rows * 2 - 1)
	for cx in range(x0, x1 + 1):
		for cy in range(y0, y1 + 1):
			var b: Brick = squares.get(Vector2i(cx, cy))
			if b == null or b == last or b in ball.through:  # a booster it is going through (Round, BOOSTERS)
				continue
			last = b
			var off := b.slide(round.clock)
			for s in b.shape:  # a body met again in the next column gives the same contacts, so changes nothing
				var r := Rect2(Vector2(b.at + s.position) * sq + off, Vector2(s.size) * sq)
				e = _slab(r.position.x - h, r.position.y - h, r.end.x + h, r.end.y + h, a, d, gone)
				if e == INF or e > t:
					continue
				var at := a + d * e
				var on := (minf(at.y + h, r.end.y) - maxf(at.y - h, r.position.y)) if _normal.x != 0.0 \
						else (minf(at.x + h, r.end.x) - maxf(at.x - h, r.position.x))
				if e < t or (surface == Hit.Surface.BRICK and on > share):
					t = e
					share = on
					normal = _normal
					plane = _plane
					surface = Hit.Surface.BRICK
					brick = b

	e = crates(round.board, a, d, gone, far, h, func(b: Brick) -> bool: return b in ball.through) if round.board.loose else INF
	if e < t:
		t = e
		normal = _normal
		plane = NAN
		surface = Hit.Surface.BRICK
		brick = _met

	if t > limit:
		return null
	var hit := Hit.new()
	hit.surface = surface
	hit.normal = normal
	hit.travel = t - gone
	hit.point = a + d * t
	if not is_nan(plane):  # exactly on the face, so the ball is never a rounding error inside it
		if normal.x != 0.0:
			hit.point.x = plane
		else:
			hit.point.y = plane
	if surface == Hit.Surface.BRICK:
		hit.brick = brick
	return hit


## Where the ray from `a` along `d` first enters a body of a loose crate (Board.loose, Jostle), each grown by `h` in
## the crate's frame, as a distance from `a` past `gone` and up to `far` or a little past: the ray is taken into each
## crate's frame and met as _slab meets an upright brick, so it is exact for a point and, for a ball, as if the ball
## turned with the crate. INF for none. Bodies `skip` (Brick -> bool) is true for are not met. _met is the body met,
## and _normal its face's normal turned onto the board. ponytail: a crate is met where it stands as the move starts,
## as a step of the field is; one moving onto a ball lets it out, as any body.
static func crates(board: Board, a: Vector2, d: Vector2, gone: float, far: float, h: float, skip: Callable) -> float:
	var t := INF
	var best := Vector2.ZERO
	var path := Rect2(a + d * gone, Vector2.ZERO).expand(a + d * far).grow(h + 1.0)
	for c in board.crates_in(path):
		var to := c.xform()
		var back := to.affine_inverse()
		var la := back * a
		var ld := back.basis_xform(d)
		for b in c.bricks:
			if skip.call(b):
				continue
			for s in b.shape:
				var r := Rect2(Vector2(b.at + s.position) * Board.SQUARE, Vector2(s.size) * Board.SQUARE).grow(h)
				var e := _slab(r.position.x, r.position.y, r.end.x, r.end.y, la, ld, gone)
				if e < t:
					t = e
					best = to.basis_xform(_normal)
					_met = b
	_normal = best
	return t


## Where the ray from `a` along `d` enters the rectangle (l, t, r, b), as a distance from `a`. INF if it misses,
## if it is past it at `gone`, or if at `gone` it is already more than SKIN inside.
static func _slab(l: float, t: float, r: float, b: float, a: Vector2, d: Vector2, gone: float) -> float:
	var in_x := -INF
	var out_x := INF
	if d.x > 0.0:
		in_x = (l - a.x) / d.x
		out_x = (r - a.x) / d.x
	elif d.x < 0.0:
		in_x = (r - a.x) / d.x
		out_x = (l - a.x) / d.x
	elif a.x <= l or a.x >= r:
		return INF
	var in_y := -INF
	var out_y := INF
	if d.y > 0.0:
		in_y = (t - a.y) / d.y
		out_y = (b - a.y) / d.y
	elif d.y < 0.0:
		in_y = (b - a.y) / d.y
		out_y = (t - a.y) / d.y
	elif a.y <= t or a.y >= b:
		return INF
	var enter := maxf(in_x, in_y)
	var leave := minf(out_x, out_y)
	if enter >= leave or leave <= gone:
		return INF
	if in_x >= in_y:  # a corner takes the side face
		if (gone - enter) * absf(d.x) > SKIN:
			return INF
		_normal = Vector2.LEFT if d.x > 0.0 else Vector2.RIGHT
		_plane = l if d.x > 0.0 else r
	else:
		if (gone - enter) * absf(d.y) > SKIN:
			return INF
		_normal = Vector2.UP if d.y > 0.0 else Vector2.DOWN
		_plane = t if d.y > 0.0 else b
	return maxf(enter, gone)


## True if two rectangles share area. Touching does not count, and neither does an overlap under SKIN.
static func overlap(a: Rect2, b: Rect2) -> bool:
	return minf(a.end.x, b.end.x) - maxf(a.position.x, b.position.x) >= SKIN \
			and minf(a.end.y, b.end.y) - maxf(a.position.y, b.position.y) >= SKIN
