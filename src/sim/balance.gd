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
@export var explosion_damage: float  ## Hits an explosion gives each brick in it
@export var rear_paddle: float  ## 0: off. Above 0: a paddle on the back wall adds this to Ball.boost on a hit
@export var guide: float  ## 0: off. Above 0: a line this many units long shows where the held ball would go (Round.guide)
@export var guide_bounces: float  ## 0: the Guide's line ends at the first thing the ball would touch. 1: it bounces on
@export var multiball: float  ## Balls that follow the first one off the paddle at launch, multiball_gap s apart (Round.launch)
@export var pierce: float  ## Level-brick HP a ball goes through before it next touches the paddle (Round, PIERCE)
@export var catch: float  ## 1 or more: a ball that touches the paddle while Round.catching is caught (Round, CATCH)

@export_group("Ball")
@export var ball_size: float  ## The side of the ball's square
@export var launch_gap: float  ## At rest, the gap between the paddle's face and the ball's near edge
@export var min_angle_vertical: float  ## After a bounce or a throw, the direction is at least this far from straight up or down
@export var min_angle_horizontal: float  ## ...and at least this far from straight left or right. A launch with the Guide is exempt
@export var boost_cap: float  ## The highest Ball.boost: 2 is twice the base speed
@export var launch_sway: float  ## Seconds the held ball's aim takes to sway from the top to the bottom and back
@export var multiball_gap: float  ## Seconds between the balls of the opening volley (stats.multiball)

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


## The value of a stat by name: its property, or 0 for a name with none.
func base(stat: StringName) -> float:
	var v: Variant = get(stat)
	return v if v is float else 0.0


## Sets a stat by name.
func put(stat: StringName, value: float) -> void:
	set(stat, value)


## A copy that shares nothing with this one.
func copy() -> Balance:
	return duplicate() as Balance
