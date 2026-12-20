extends RefCounted
## Trailer chapters 6 and 7 (plan/172), the base of every tb2_ch6_* and tb2_ch7_* clip: one round of `level` on the
## phase table's save at `save` (Phases.owned(save.x, save.y)), stripped of every proc and odd brick kind but those in
## `keep`, with the nodes in `add` maxed on top, so each mechanic shows alone. No pointer, no hints, the music off
## (the trailer's thread is the music). A clip extends this and sets its knobs in _init.
## THE ROUND IS STEPPED HERE (play), not by the level screen: the bot's player (tests/balance.gd, Player) gives its
## target straight to Round.step every tick, waiting out Fx's hit-stops as the screen does. So the round is the same
## as play() run headless, and a scout can find the seed whose moment comes early. It prints the clip time of every
## moment worth cutting on (`marks`).

const Bot := preload("res://tests/balance.gd")
const Hand := preload("res://tests/clips/hand.gd")

## The nodes that make a proc, an odd brick or a ball: none is owned unless a clip adds or keeps it.
const MECHANICS := [&"ChainLightning", &"Arcs", &"LightningDamage", &"Static", &"Capacitor", &"Explosion",
	&"ExplosionDamage", &"ExplosionSize", &"Cluster", &"Payload", &"Frag", &"Shards", &"Magazine", &"FragDamage",
	&"Burn", &"Kindling", &"BurnDamage", &"SplitterChance", &"SplitterHits", &"SplitterSplit", &"Booster",
	&"BoosterSpeed", &"BoosterCharges", &"OneWay", &"Shove", &"Vault", &"Guide", &"GuideBounces", &"Multiball"]

var seconds := 8.0
var size := Vector2i(1920, 1080)
var level := 1
var save := Vector2i(3, 3)  # the phase table's level and phase
var start := 7  # the round's seed
var hold := 0.0  # s the first ball waits on the paddle before the launch
var wait := 0.0  # s any other ball waits on the paddle (Multiball's come back) before it goes
var skip := 0.0  # s of the round played before the clip's first frame
var add: Array = []  # node names, each maxed
var keep: Array = []  # node names of MECHANICS the phase's save keeps
var marks: Array = [&"exploded", &"arced", &"shard_hit", &"caught", &"spread", &"thrown", &"ball_added", &"ball_lost", &"ended"]


## Owns the save: the phase table's at `at`, MECHANICS out but `keep`, every copy of `add` in.
static func own(at: Vector2i, add: Array, keep: Array) -> void:
	var names := Phases.owned(at.x, at.y).filter(func(n: StringName) -> bool: return n not in MECHANICS or n in keep)
	var web: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	for n: StringName in add:
		for i in (web.get_node(NodePath(n)) as HubNode).upgrade.max_rank:
			names.append(n)
	web.own(names)
	web.free()


## Plays `round` for `ticks` physics ticks at 120 a second, launching a ball on the paddle once `hold` s are played
## and it has waited `wait` s. `tick` is awaited before each tick and says whether it steps. The clip and a headless
## scout share this.
static func play(round: Round, hold: float, wait: float, ticks: int, tick: Callable) -> void:
	var player = Bot.Player.new(7)
	var played := 0
	var waited := 0
	for i in ticks:
		if round.over:
			return
		var steps: bool = await tick.call()
		if not steps:
			continue
		waited = waited + 1 if round.waiting else 0
		if played >= hold * 120.0 and waited > wait * 120.0:
			round.launch()
		round.step(1.0 / 120.0, player.steady(round))
		played += 1


## A staged clip changes the round here, built but not yet stepped or drawn (plan/188's booster wall).
func stage(_round: Round) -> void:
	pass


func record(main: Main) -> void:
	Hand.quiet()
	Settings.music_volume = 0.0
	Progress.unlocked = Levels.count() + 1
	own(save, add, keep)
	var screen := Main.show_level(level)
	screen.set_physics_process(false)
	screen.call("start", start)
	var round: Round = screen.get("round")
	stage(round)
	var fx: Fx = screen.get("fx")
	var arena: LevelArena = screen.get("_arena")
	# The HUD's launch line ("Click, or press Space...") while a ball waits: the trailer shows no control hints.
	(screen.get("_hud").get("_hint") as CanvasItem).self_modulate.a = 0.0
	var ticks := [-roundi(skip * 120)]
	for s: StringName in marks:
		round.connect(s, func(..._args: Array) -> void: print("%6.2f %s" % [ticks[0] / 120.0, s]))
	# The skip is played before the first frame with the round's signals blocked, so no effect, sound or slide
	# is left over from it; then the arena takes the round again, its old connections dropped.
	round.set_block_signals(ticks[0] < 0)
	await play(round, hold, wait, roundi((skip + seconds) * 120), func() -> bool:
		if ticks[0] < 0:
			ticks[0] += 1
			if ticks[0] == 0:
				round.set_block_signals(false)
				for s: Dictionary in round.get_signal_list():
					for c: Dictionary in round.get_signal_connection_list(s.name):
						var to: Object = (c.callable as Callable).get_object()
						if to == arena or (to is Node and arena.is_ancestor_of(to)):
							round.disconnect(s.name, c.callable)
				arena.show_round(round)
			return true
		await main.get_tree().physics_frame
		ticks[0] += 1
		arena.remember()
		return not fx.frozen)
	print("%6.2f round over: %s" % [ticks[0] / 120.0, round.over])
	await main.get_tree().create_timer(seconds).timeout  # the summary, until the harness stops
