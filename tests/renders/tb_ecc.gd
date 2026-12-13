extends RefCounted
## The trailer's end card, "the break-in" (trailer version ecc): a sting timed to level 3's 164 bpm. The ball comes in
## along the K's upper arm and strikes its stem on beat 1; the break's square shockwave sweeps out and each letter of
## "BUST THE BRIC" lights as the wave reaches it, the ball runs down the lower arm and stops where the logo keeps it,
## and the logo's own motion (src/menu/logo.gd) fades in. FREE DEMO lands on beat 4, the WISHLIST ON STEAM button on
## beat 6, and the button pulses on every bar after. At rest it is the logo exactly, on the backdrop grid.
## tests/media/beats/ecc.sh renders it, makes it 60 fps and adds the sound: $MEDIA/raw/tb_ecc_card.mp4.
##
## ponytail: render.gd records at 30 fps; this renders twice the length at half speed, and ecc.sh plays it back at
## 60. Give render.gd an fps key if a second piece needs 60.

const SECONDS := 8.0  ## the card's length; the trailer cuts it at 16 beats (5.85 s), the rest is idle for a longer hold


func renders() -> Array[Dictionary]:
	return [{"name": "card", "make": _card, "opaque": true, "scales": [1.5], "seconds": SECONDS * 2, "frame": _at}]


func _card() -> Control:
	var card := Card.new()
	card.size = Main.FRAME
	return card


func _at(card: Card, t: float) -> void:
	card.time = t / 2
	card.queue_redraw()


class Card extends Control:
	const BEAT := 60.0 / 164
	const HIT := BEAT  ## s: the ball strikes the stem
	const MID := 248.0  ## the y of the middle of the logo's capitals (the menu's Logo.LOGO_MID is 216)
	const SPEED := 60.0  ## u/s, the ball's, constant as in play; it starts SPEED * HIT u up the arm, off the frame
	const STOP := 0.05  ## s the ball holds at the stem: the hit-stop
	const OUT := 2.715  ## u from the stem's face down the lower arm to where the logo keeps the ball
	## The trail's gaps back along the path from the ball, u: the logo's PATH spacing.
	const GAP_FIRST := 0.594
	const GAP := 0.7071
	## The reveal: a square shockwave of fire from the stem's face, its half-side easing out to WAVE_REACH px over
	## WAVE_TIME s. A letter lights when the wave reaches its near edge, flashing at FLASH times its glow.
	const WAVE_TIME := 2.2
	const WAVE_REACH := 1400.0
	const FLASH := 3.0
	const SETTLE := 1.2  ## s after the hit for the logo's own waves and squares to fade fully in
	## The burst: the break's pink back up the arm and fire all round, as Logo.THROWS but more, faster, once.
	const BURST: Array[Array] = [[8, -0.4 * PI, 1.3, Vector2(4, 10), Vector2(0.5, 0.85)],
			[20, 0.0, 6.28, Vector2(5, 14), Vector2(0.4, 0.75)]]
	const BURST_LIFE := Vector2(0.9, 1.6)
	const SHAKE := 8.0  ## px, the hit's kick, along the ball's way in
	const GRID := 32.0  ## px, the backdrop grid; the wave front lights it as it passes
	const DEMO_AT := 4 * BEAT
	const DEMO_Y := 410.0
	const DEMO_SIZE := 93  ## ComboNumber's size
	const BUTTON_AT := 6 * BEAT
	const BUTTON := Rect2(320, 488, 640, 96)
	const BUTTON_SIZE := 75
	const PULSE_EVERY := 4 * BEAT  ## the button pulses on every bar from its landing
	const LAND := 0.14  ## s: a piece slams in over this, landing on its beat

	var time := 0.0

	func _draw() -> void:
		var font := UiTheme.numbers()
		var px := UiTheme.number_size(Logo.LOGO_SIZE)
		var u := 2 * px / UiTheme.JERSEY_PIXEL
		var first := "BUST THE "
		var first_wide := font.get_string_size(first, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var wide := font.get_string_size(first + "BRIC", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		var left := roundf((size.x - wide - Logo.K_WIDE * u) / 2)
		var lean := Transform2D(Vector2.RIGHT, Vector2(-tan(deg_to_rad(Logo.ITALIC)), 1), Vector2(0, MID))
		var k := Vector2(left + wide, -2.5 * u)
		var face := lean * (k + Vector2(u, 2.5 * u))
		var tau := time - HIT  # s since the hit
		var wave := _wave(tau)

		# The hit's kick and FREE DEMO's smaller one: the whole frame jolts and settles.
		var way := (lean.basis_xform(Vector2(-1, 1))).normalized()
		var kick := Vector2.ZERO
		if tau > 0:
			kick += way * SHAKE * exp(-tau / 0.09) * cos(tau * TAU * 14)
		if time > DEMO_AT:
			kick += Vector2.DOWN * 3 * exp(-(time - DEMO_AT) / 0.07) * cos((time - DEMO_AT) * TAU * 14)
		var camera := Transform2D(0, kick)

		# The backdrop grid, lit (in slate, never glowing) where the wave front passes.
		draw_set_transform_matrix(camera)
		var front := Palette.BORDER if tau > 0 else Palette.PANEL
		for i in int(size.x / GRID) + 1:
			for j in int(size.y / GRID):
				var at := Vector2(i * GRID, (j + 0.5) * GRID)
				draw_rect(Rect2(at.x - 0.67, j * GRID, 1.33, GRID), _grid(at, face, wave, front))
		for j in int(size.y / GRID) + 1:
			for i in int(size.x / GRID):
				var at := Vector2((i + 0.5) * GRID, j * GRID)
				draw_rect(Rect2(i * GRID, at.y - 0.67, GRID, 1.33), _grid(at, face, wave, front))

		var m := Logo.motion(maxf(tau, 0))
		var breath: float = m[0]
		var pulse := camera * Transform2D(0, Vector2.ONE * breath, 0, Vector2(size.x / 2, MID) * (1 - breath))
		var settle := smoothstep(0.2, SETTLE, tau)

		# Shockwaves: the logo's own (one born at the hit, the older ones fading in), then the break's two.
		draw_set_transform_matrix(pulse)
		if tau > 0:
			for i in (m[1] as Array).size():
				var p: float = m[1][i]
				var born := tau - p * Logo.WAVE_LIFE
				var side := lerpf(Logo.WAVE_SIDE.x, Logo.WAVE_SIDE.y, 1 - (1 - p) * (1 - p)) * u
				draw_rect(Rect2(face - Vector2.ONE * side / 2, Vector2.ONE * side),
						Logo._faded(Palette.HEAT[1].lerp(Palette.HEAT[2], p),
						Palette.LIT * (1 - p) * (1.0 if born > -0.01 else settle)), false,
						lerpf(Logo.WAVE_LINE.x, Logo.WAVE_LINE.y, p) * u)
			var q := clampf(tau / WAVE_TIME, 0, 1)
			if q < 1:
				draw_rect(Rect2(face - Vector2.ONE * wave, Vector2.ONE * wave * 2),
						Logo._faded(Palette.HEAT[1].lerp(Palette.HEAT[3], q), 2 * Palette.LIT * (1 - q) * (1 - q)), false,
						lerpf(0.6, 0.2, q) * u)
			var b := clampf(tau / 0.3, 0, 1)
			if b < 1:
				var side := lerpf(1.5, 16, 1 - (1 - b) * (1 - b)) * u
				draw_rect(Rect2(face - Vector2.ONE * side / 2, Vector2.ONE * side),
						Logo._faded(Palette.hp(1), 3 * Palette.LIT * (1 - b)), false, lerpf(0.8, 0.2, b) * u)
				var flash := lerpf(3, 1, b) * u
				draw_rect(Rect2(face - Vector2.ONE * flash / 2, Vector2.ONE * flash),
						Logo._faded(Palette.hp(1), 4 * Palette.LIT * (1 - b) * (1 - b)))

		# The words, a letter at a time as the wave reaches it, each flashing as it lights.
		draw_set_transform_matrix(pulse * lean)
		var line := first + "BRIC"
		for i in line.length():
			var ch := line[i]
			if ch == " ":
				continue
			var x := left + font.get_string_size(line.left(i), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			var w := font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			var lit_at := _reach(absf((lean * Vector2(x + w, 0)).x - face.x))
			if tau < lit_at:
				continue
			var colour := Palette.PLAYER if i < first.length() else Palette.hp(1)
			var boost := Palette.LIT * (1 + (FLASH - 1) * exp(-(tau - lit_at) / 0.12))
			draw_string(font, Vector2(x, 2.5 * u), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Palette.lit(colour, boost))
		# The stem: a 1 HP brick before the hit, the break's flare after, flashing as it's struck.
		var stem := Palette.LIT if tau < 0 else Logo.FLARE * (1 + 2 * exp(-tau / 0.1))
		draw_rect(Rect2(k, Vector2(1, 5) * u), Palette.lit(Palette.hp(1), stem))

		# Thrown squares: the burst, then the logo's own (those whose flight began before the hit fading in).
		draw_set_transform_matrix(pulse)
		var squares: Array = []
		if tau > 0:
			var rng := RandomNumberGenerator.new()
			for j in BURST.size():
				var kind: Array = BURST[j]
				for i in kind[0]:
					rng.seed = hash(["ecc", j, i])
					var life := lerpf(BURST_LIFE.x, BURST_LIFE.y, rng.randf())
					var p := tau / life
					if p >= 1:
						continue
					var angle: float = kind[1] + (rng.randf() - 0.5) * kind[2]
					var far: float = lerpf(kind[3].x, kind[3].y, rng.randf()) * (1 - pow(1 - p, 3))
					var colour: Color = Palette.hp(1) if j == 0 else Palette.HEAT[i % Palette.HEAT.size()]
					squares.append([Vector2.from_angle(angle) * far, lerpf(kind[4].x, kind[4].y, rng.randf()), colour,
							2 * Palette.LIT * (1 - p)])
			for square: Array in m[2]:
				var p: float = 1 - square[3] / Palette.LIT
				if tau - p * Logo.THROW_LIFE < -0.01:
					square[3] *= settle
				squares.append(square)
		for square: Array in squares:
			var side: Vector2 = Vector2.ONE * square[1] * u
			var rect := Rect2(face + square[0] * u - side / 2, side)
			draw_rect(rect.grow(Fx.RIM), Logo._faded(Palette.BASE, minf(square[3], 1)))
			draw_rect(rect, Logo._faded(square[2], square[3]))

		# The ball and its trail, along the path the logo keeps: in down the upper arm, out down the lower.
		draw_set_transform_matrix(pulse * lean)
		var s := _travel(time)
		for i in range(Logo.PATH.size() - 1, -1, -1):
			var back := 0.0 if i == 0 else GAP_FIRST + (i - 1) * GAP
			if s - back < 0:
				continue
			var t := i / float(Logo.PATH.size() - 1)
			var side := (Logo.BALL_SIDE if i == 0 else lerpf(Logo.PATH_SIDE.x, Logo.PATH_SIDE.y, t)) * u
			var colour := Palette.lit(Palette.BALL, Palette.LIT_BALL) if i == 0 \
					else Color(Palette.BALL, pow(lerpf(Logo.PATH_SHOW.x, Logo.PATH_SHOW.y, t), Fx.SCREEN_GAMMA))
			draw_rect(Rect2(k + _on_path(s - back) * u - Vector2.ONE * side / 2, Vector2.ONE * side), colour)

		# FREE DEMO, slammed in on its beat; then the button, landing on its beat and pulsing every bar.
		var demo := _land(time - DEMO_AT)
		if demo[0] > 0:
			var dpx := UiTheme.number_size(DEMO_SIZE)
			var dw := font.get_string_size("FREE DEMO", HORIZONTAL_ALIGNMENT_LEFT, -1, dpx).x
			var centre := Vector2(size.x / 2, DEMO_Y)
			draw_set_transform_matrix(camera * Transform2D(0, Vector2.ONE * demo[1], 0, centre * (1 - demo[1])))
			draw_string(font, Vector2(centre.x - dw / 2, DEMO_Y + 5 * dpx / UiTheme.JERSEY_PIXEL), "FREE DEMO",
					HORIZONTAL_ALIGNMENT_LEFT, -1, dpx, Logo._faded(Palette.COINS, demo[0] * Palette.LIT * demo[2]))
		var button := _land(time - BUTTON_AT)
		if button[0] > 0:
			var since := time - BUTTON_AT
			var beat_pulse := exp(-fposmod(since, PULSE_EVERY) / 0.1) if since >= PULSE_EVERY else 0.0
			var grow: float = button[1] + 0.05 * beat_pulse
			var centre := BUTTON.get_center()
			draw_set_transform_matrix(camera * Transform2D(0, Vector2.ONE * grow, 0, centre * (1 - grow)))
			# Its own shockwave, in the button's cyan, as it lands and on each pulse.
			var ring_age := since if since < PULSE_EVERY else fposmod(since, PULSE_EVERY)
			var r := clampf(ring_age / 0.6, 0, 1)
			if since > 0 and r < 1:
				var grow_by := lerpf(0, 60, 1 - (1 - r) * (1 - r))
				var reach := 1.0 if since < PULSE_EVERY else 0.5
				draw_rect(BUTTON.grow(grow_by), Logo._faded(Palette.PLAYER, reach * Palette.LIT * (1 - r)), false,
						lerpf(6, 2, r))
			var fill: float = Palette.LIT_FILL * button[2] * (1 + beat_pulse)
			draw_rect(BUTTON, Logo._faded(Palette.PLAYER, button[0] * fill))
			var bpx := UiTheme.number_size(BUTTON_SIZE)
			var bw := font.get_string_size("WISHLIST ON STEAM", HORIZONTAL_ALIGNMENT_LEFT, -1, bpx).x
			draw_string(font, Vector2(centre.x - bw / 2, centre.y + 5 * bpx / UiTheme.JERSEY_PIXEL),
					"WISHLIST ON STEAM", HORIZONTAL_ALIGNMENT_LEFT, -1, bpx, Color(Palette.BASE, button[0]))
		draw_set_transform_matrix(Transform2D.IDENTITY)

	## The reveal wave's half-side in px, `tau` s after the hit: fast out of the stem, slowing as it goes.
	func _wave(tau: float) -> float:
		return WAVE_REACH * (1 - pow(1 - clampf(tau / WAVE_TIME, 0, 1), 2)) if tau > 0 else 0.0

	## When, after the hit, the wave's half-side reaches `d` px: _wave's inverse.
	func _reach(d: float) -> float:
		return WAVE_TIME * (1 - sqrt(1 - minf(d / WAVE_REACH, 1)))

	## A grid line's colour at `at`: the panel's, brighter in a band at the wave front that fades as it goes.
	func _grid(at: Vector2, face: Vector2, wave: float, front: Color) -> Color:
		var d := maxf(absf(at.x - face.x), absf(at.y - face.y))
		var near := exp(-pow((d - wave) / 40, 2)) * (1 - wave / WAVE_REACH)
		return Palette.PANEL.lerp(front, near)

	## How far the ball has come along its path at `t`, in u: in at SPEED to the stem on the hit, held for STOP,
	## out at SPEED and slowing into the logo's place.
	func _travel(t: float) -> float:
		var into := SPEED * HIT
		if t < HIT:
			return SPEED * t
		var out := clampf((t - HIT - STOP) / (OUT * 2 / SPEED), 0, 1)
		return into + OUT * (1 - (1 - out) * (1 - out))

	## The point `s` u along the ball's path, from the K's top left: up the arm's line far off the frame, down to
	## the stem's face, then down the lower arm.
	func _on_path(s: float) -> Vector2:
		var into := SPEED * HIT
		var face := Logo.PATH[4]
		if s <= into:
			return face + Vector2(1, -1).normalized() * (into - s)
		return face + Vector2(1, 1).normalized() * (s - into)

	## A piece landing `since` s from its beat: [how much of it shows, its scale, its glow multiplier]. It slams
	## in from big over LAND s, arriving on the beat with a flash that settles.
	func _land(since: float) -> Array:
		if since < -LAND:
			return [0.0, 1.0, 1.0]
		if since < 0:
			var p := (since + LAND) / LAND
			return [p, lerpf(1.5, 1, p * p), 1.0]
		return [1.0, 1.0, 1 + 1.5 * exp(-since / 0.15)]
