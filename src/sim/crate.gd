class_name Crate
extends RefCounted
## One of Jostle's squares of bricks (Board._jostle, Round, JOSTLE): a rigid body made of the bodies in `bricks`.
## Racked, it stands on the grid exactly, still, and its bodies are on the board's squares like any; it moves with the
## field. Loose (Board.loosen), it slides and spins on its own, off the grid: its bodies leave the squares and keep
## the squares they had (Brick.at, Brick.box) as its own frame, which xform() takes onto the board.
##
## Its box is the bounding box of its bodies in its own frame, `half` its half size about `home`, its centre there;
## `pos` is where that centre stands on the board and `angle` how far it is turned. A racked crate's frame is the
## board's: pos is home and angle 0. Contacts are 223's: separating axes on the boxes, an impulse with spin at the
## corners inside the other box, and the overlap pushed most of the way out.

const FRICTION := 1.0  ## Its speed falls to 1/e each second
const SPIN_FRICTION := 1.6  ## And its spin
const BOUNCE := 0.5  ## Restitution of a contact, with another crate or a wall
const SLEEP := 2.0  ## Units/s below which, with spin below SLEEP / 100 rad/s, it stops
const SLOP := 0.5  ## Units of overlap a contact leaves; it pushes out PUSH of the rest
const PUSH := 0.8

var bricks: Array[Brick] = []
var loose := false
var pos := Vector2.ZERO
var home := Vector2.ZERO
var half := Vector2.ZERO
var angle := 0.0
var vel := Vector2.ZERO  ## Units/s
var spin := 0.0  ## Radians/s, clockwise on the board (y grows downward)
var mass := 1.0  ## A painted brick's worth a unit: a quarter of its squares
var bins: Array[Vector2i] = []  ## Where Board.file last filed it
var _to := Transform2D()  # xform() as last taken, at these
var _pos := Vector2(NAN, NAN)
var _angle := NAN
var _home := Vector2.ZERO


## Its own frame onto the board.
func xform() -> Transform2D:
	if pos != _pos or angle != _angle or home != _home:
		_pos = pos
		_angle = angle
		_home = home
		_to = Transform2D(angle, pos) * Transform2D(0.0, -home)
	return _to


## Its box in its own frame.
func box() -> Rect2:
	return Rect2(home - half, half * 2.0)


## Its box's bounding rectangle on the board.
func rect() -> Rect2:
	return xform() * box()


## The box and mass taken again from its bodies (Board.put, Board.take), its centre kept where it stands.
func hull() -> void:
	if bricks.is_empty():
		return
	var box := bricks[0].box()
	var squares := 0
	for b in bricks:
		box = box.merge(b.box())
		squares += b.squares().size()
	var c := box.get_center()
	pos += (c - home).rotated(angle)
	home = c
	half = box.size * 0.5
	mass = squares / 4.0


## A blow of `impulse` at the board's `point`: it moves off and spins.
func knock(point: Vector2, impulse: Vector2) -> void:
	vel += impulse / mass
	spin += (point - pos).cross(impulse) / _inertia()


func still() -> bool:
	return vel.length_squared() < SLEEP * SLEEP and absf(spin) < SLEEP / 100.0


## `dt` s of sliding and spinning, slowed by friction; stopped once still.
func integrate(dt: float) -> void:
	vel *= exp(-FRICTION * dt)
	spin *= exp(-SPIN_FRICTION * dt)
	if still():
		vel = Vector2.ZERO
		spin = 0.0
		return
	pos += vel * dt
	angle += spin * dt


## Meets the top and bottom walls, a grid `height` tall, and a wall at x `back`.
func walls(height: float, back: float) -> void:
	var at := _corners()
	_wall(at, Vector2.ZERO, Vector2.DOWN)
	_wall(at, Vector2(0.0, height), Vector2.UP)
	_wall(at, Vector2(back, 0.0), Vector2.LEFT)


## The contact of two boxes, [normal from `a` to `b`, depth, point], or empty if they do not overlap.
static func touch(a: Crate, b: Crate) -> Array:
	var d := b.pos - a.pos
	if d.length() >= a.half.length() + b.half.length():
		return []
	var depth := INF
	var n := Vector2.ZERO
	for u: Vector2 in [Vector2.RIGHT.rotated(a.angle), Vector2.DOWN.rotated(a.angle), Vector2.RIGHT.rotated(b.angle), Vector2.DOWN.rotated(b.angle)]:
		var o := a._reach(u) + b._reach(u) - absf(d.dot(u))
		if o <= 0.0:
			return []
		if o < depth:
			depth = o
			n = -u if d.dot(u) < 0.0 else u
	var sum := Vector2.ZERO
	var k := 0
	for pair in [[a, b], [b, a]]:  # each one's corners inside the other's box
		var of: Crate = pair[0]
		var other: Crate = pair[1]
		var back := other.xform().affine_inverse()
		var box := other.box().grow(0.01)
		for p in of._corners():
			if box.has_point(back * p):
				sum += p
				k += 1
	return [n, depth, sum / k if k else (a.pos + b.pos) * 0.5]


## Resolves a contact `touch` found: an impulse with spin, and the overlap pushed out. `a` null is a wall.
static func resolve(a: Crate, b: Crate, n: Vector2, depth: float, p: Vector2) -> void:
	var ra := p - a.pos if a else Vector2.ZERO
	var rb := p - b.pos
	var va := a.vel + a.spin * Vector2(-ra.y, ra.x) if a else Vector2.ZERO
	var vb := b.vel + b.spin * Vector2(-rb.y, rb.x)
	var ia := 1.0 / a.mass if a else 0.0
	var ib := 1.0 / b.mass
	var ca := ra.cross(n)
	var cb := rb.cross(n)
	var vn := (vb - va).dot(n)
	if vn < 0.0:
		var j := -(1.0 + BOUNCE) * vn / (ia + ib + (ca * ca / a._inertia() if a else 0.0) + cb * cb / b._inertia())
		if a:
			a.vel -= n * j * ia
			a.spin -= j * ca / a._inertia()
		b.vel += n * j * ib
		b.spin += j * cb / b._inertia()
	var c := maxf(0.0, depth - SLOP) * PUSH / (ia + ib)
	if a:
		a.pos -= n * c * ia
	b.pos += n * c * ib


func _inertia() -> float:
	return mass * half.length_squared() / 3.0


# Its box's half width along the unit `u`.
func _reach(u: Vector2) -> float:
	var l := u.rotated(-angle)  # in its own frame
	return half.x * absf(l.x) + half.y * absf(l.y)


func _corners() -> PackedVector2Array:
	var to := xform()
	var r := box()
	return PackedVector2Array([to * r.position, to * Vector2(r.end.x, r.position.y), to * r.end, to * Vector2(r.position.x, r.end.y)])


# The wall through `on` whose normal `n` points into the field: the corners past it push it back.
func _wall(at: PackedVector2Array, on: Vector2, n: Vector2) -> void:
	var depth := 0.0
	var sum := Vector2.ZERO
	var k := 0
	for p in at:
		var past := (on - p).dot(n)
		if past > 0.0:
			depth = maxf(depth, past)
			sum += p
			k += 1
	if k:
		resolve(null, self, n, depth, sum / k)
