class_name Balance
extends Resource
## Every number the rules use. The values are in data/balance.tres; the defaults here are 0 on purpose, so a
## number can only come from that file and tuning never has to touch code.
##
## This class is also the stats snapshot a round is built from. Progress.snapshot() returns a copy of
## balance.tres with every owned upgrade applied, so inside the rules `stats.ball_speed` is already the upgraded
## value. Rules code reads numbers from the snapshot it was given and from nowhere else.
##
## Units: lengths are round units (see Board), speeds are units per second, times are seconds, angles are degrees.
##
## A lane that finds a number missing adds the property here with its value as the default and says so in its
## report; the value then moves to balance.tres.

@export_group("Stats")
# Each of these is changed by one upgrade (docs/design/upgrades.md). An Upgrade names one in its `stat` field.
@export var paddle_speed: float  ## How fast the paddle moves toward its target
@export var paddle_size: float  ## The paddle's length
@export var ball_speed: float  ## A ball's speed with no boost
@export var spare_ball: float  ## Balls that launch from the paddle, one at a time, as the last ball is lost (Round, ONE STEP 6)
@export var combo_rank: float  ## 0: combos are off. 1: on. Each rank above 1 widens the window
@export var combo_reach: float  ## The share of paddle_size the paddle grows by for each point of a running combo (Round._reach)
@export var blast_size: float  ## How far an explosion reaches out from the brick's edges, in squares (1 square = 64 units)
@export var shockwave: float  ## 0: off. 1 or more: an explosion throws the balls inside it
@export var explosion_damage: float  ## Hits an explosion gives each brick in it
@export var knockback_distance: float  ## Columns a Knockback Brick pushes the field back on top of its kind's own
@export var knockback_freeze: float  ## Seconds the advance pauses after a knockback (Round, KNOCKBACK)
@export var zap_range: float  ## Bricks a Zap reaches on each side of its brick
@export var zap_damage: float  ## Hits a Zap gives each brick it reaches
@export var booster_speed: float  ## Added to every Booster's boost
@export var splitter_health: float  ## HP a Splitter has on top of its kind's own (Round.special_hp)
@export var splitter_spread: float  ## Each copy gives a broken Splitter its kind's `spread` chance to turn a neighbour into one
@export var rear_paddle: float  ## 0: off. Above 0: a paddle on the back wall adds this to Ball.boost on a hit
@export var refresh_size: float  ## How many broken level bricks a Refresh block brings back
@export var guide: float  ## 0: off. Above 0: a line this many units long shows where the held ball would go (Round.guide)
@export var guide_bounces: float  ## 0: the Guide's line ends at the first thing the ball would touch. 1: it bounces on
@export var multiball: float  ## Balls that follow the first one off the paddle at launch, multiball_gap s apart (Round.launch)
@export var pierce: float  ## Level-brick HP a ball goes through before it next touches the paddle (Round, PIERCE)
@export var catch: float  ## 1 or more: a ball that touches the paddle while Round.catching is caught (Round, CATCH)
@export var power_efficiency: float  ## Caught balls that follow a fired charge off the paddle, carrying its ability (Round, CATCH)
@export var shot_pierce: float  ## Level-brick HP a Cannon's shot goes through before it is spent (Round, SHOTS)
@export var booster_shot: float  ## 1 or more: a shot that has passed through a Booster blasts every brick it hits (Round, SHOTS)
@export var valve_cooldown: float  ## Seconds a Valve lets everything through after a bounce (Round, VALVES)
@export var valve_size: float  ## Units added to a Valve's length (PlaceableKind.grow_stat)
@export var black_hole_boost: float  ## Added to Ball.boost of a ball a Black Hole sends out (Round, BLACK HOLES)
@export var wormhole: float  ## 1 or more: a held ball leaves from another Black Hole, and each above 1 sends a copy (Round, BLACK HOLES)
## Stats that have no property of their own, by name. The per-kind counts live here: `<kind id>_count` is how many
## of that kind the player may place (a placeable) or how many are put on the board (a special brick), and a special
## brick's `<kind id>_chance` is how likely each standard brick left after the counts is to become one. A name
## that is missing is 0, so the shipped file leaves this empty. An entry here is a free item before any upgrade.
@export var extra: Dictionary[StringName, float] = {}

@export_group("Ball")
@export var ball_size: float  ## The side of the ball's square
@export var launch_gap: float  ## At rest, the gap between the paddle's face and the ball's near edge
@export var min_angle_vertical: float  ## After a bounce or a throw, the direction is at least this far from straight up or down
@export var min_angle_horizontal: float  ## ...and at least this far from straight left or right. A launch with the Guide is exempt
@export var boost_cap: float  ## The highest Ball.boost: 2 is twice the base speed
@export var shockwave_boost: float  ## A Shockwave multiplies Ball.boost by this
@export var launch_sway: float  ## Seconds the held ball's aim takes to sway from the top to the bottom and back
@export var multiball_gap: float  ## Seconds between the balls of the opening volley (stats.multiball)

@export_group("Drops")
@export var drop_speed: float  ## Units per second a drop moves left (Round, CHARGES)
@export var drop_size: float  ## The side of a drop's square

@export_group("Shots")
@export var shot_size: float  ## The side of a Cannon shot's square
@export var shot_life: float  ## Seconds a shot lasts at most (Round, SHOTS)

@export_group("Black Hole")
@export var black_hole_reach: float  ## How far from its centre a Black Hole pulls a ball
@export var black_hole_pull: float  ## Radians a ball turns per unit it moves, at the centre, fading to 0 at the reach (Round, BLACK HOLES)
@export var black_hole_hold: float  ## Seconds a Black Hole holds a ball

@export_group("Paddle")
@export var paddle_thickness: float
@export var paddle_inset: float  ## From the open side to the paddle's back edge
@export var paddle_max_angle: float  ## The angle from horizontal a ball leaves at when it hits the very end of the paddle

@export_group("Combo")
# multiplier = 1 + count / combo_breaks_per_step, in whole numbers: it steps at combo_breaks_per_step, twice it, ...
# window = max(combo_window_min,
#         (combo_window + combo_window_per_rank * (combo_rank - 1)) * combo_window_shrink ^ (multiplier - 1))
@export var combo_window: float  ## Seconds to hit the next brick, at combo rank 1 and multiplier 1
@export var combo_window_per_rank: float  ## Seconds each combo rank above 1 adds to the window
@export var combo_breaks_per_step: int  ## Hits in a combo (a break is one) that raise the multiplier by 1
@export var combo_window_shrink: float  ## The window is multiplied by this for every multiplier step above 1
@export var combo_window_min: float  ## The window never shrinks below this

@export_group("Coins")
@export var coins_per_brick: float  ## See Coins.total()


## The value of a stat by name: its property, or its entry in `extra`, or 0.
func base(stat: StringName) -> float:
	var v: Variant = get(stat)
	return v if v is float else extra.get(stat, 0.0)


## Sets a stat by name: its property if it has one, else its entry in `extra`.
func put(stat: StringName, value: float) -> void:
	if get(stat) is float:
		set(stat, value)
	else:
		extra[stat] = value


## How many of a kind this snapshot allows: the stat `<kind id>_count`, as a whole number.
func count(kind_id: StringName) -> int:
	return int(base(count_stat(kind_id)))


## How likely each standard brick left after the counts is to become this special brick: the stat `<kind id>_chance`.
func chance(kind_id: StringName) -> float:
	return base(StringName(String(kind_id) + "_chance"))


## HP a special brick of this kind has on top of its kind's own: the stat `<kind id>_health`, as a whole number.
## ponytail: only the Splitter has one (splitter_health); it reads 0 for the rest.
func health(kind_id: StringName) -> int:
	return int(base(StringName(String(kind_id) + "_health")))


## The name of the stat that counts a kind: &"bumper" gives &"bumper_count".
static func count_stat(kind_id: StringName) -> StringName:
	return StringName(String(kind_id) + "_count")


## A copy that shares nothing with this one. Use this, not duplicate(), which leaves `extra` shared.
func copy() -> Balance:
	var b: Balance = duplicate()
	b.extra = extra.duplicate()
	return b
