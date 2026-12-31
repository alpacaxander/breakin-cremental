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
@export var damage: float  ## A ball hit's damage before damage_percent (Round.ball_damage)
@export var damage_percent: float  ## A ball hit's damage is raised by this share: 0.25 is 25% more
@export var crit_chance: float  ## The chance a ball's hit crits: 0.05 is 5%
@export var crit_damage: float  ## A crit deals this many times the hit's damage: 2 is double
@export var execute: float  ## A ball's hit on a brick below half its HP deals this share more (Round, A BALL'S HIT)
@export var opener: float  ## A ball's hit on a brick at its full HP deals this share more (Round, A BALL'S HIT)
@export var deep_strike: float  ## A ball's hit deals this share more for each column its brick stands from the pattern's front (Brick.depth; the boss as the last column)
@export var rampage: float  ## A ball's hit deals this share more for every rampage_bricks level bricks broken this round (Rampage; Round, A BALL'S HIT)
@export var rampage_bricks: float  ## The level bricks broken a step of Rampage
@export var overtime: float  ## A ball's hit deals this share more for every second of the round (Overtime; Round, A BALL'S HIT)
@export var bulwark: float  ## A ball's hit deals this share more for each Shield layer up (Bulwark; Round, A BALL'S HIT)
@export var boss_damage: float  ## Any hit on the boss, a proc's too, deals this share more: 0.25 is 25% (Round._hit)
@export var boss_rampage: float  ## Any hit on the boss deals this share more for every boss_rampage_bricks level bricks broken this round (Boss Damage II; Round._hit)
@export var boss_rampage_bricks: float  ## The level bricks broken a step of Boss Damage II
@export var boss_slow: float  ## Seconds a ball's hit on the boss holds the field's cycle, once a cycle (Round, MOVING LEVELS)
@export var overkill: float  ## A ball's hit that breaks a brick carries this share of the damage past its HP to the ball's next brick hit (Ball.overkill; Round, A BALL'S HIT)
@export var combo_damage: float  ## Damage is raised by this share of the running combo's multiplier above 1 (Round.ball_damage)
@export var combo_rank: float  ## 0: combos are off. 1: on. Each rank above 1 widens the window
@export var explosion_chance: float  ## The chance each level brick holds a 1 x 1 explosive brick, rolled as it is made: 0.01 is 1%; over the size squared at bigger sizes (Round, PROCS AND CHAINS)
@export var explosion_reach: float  ## How far a 1 x 1 explosive brick's blast reaches from its centre on every side, in units: a square (Round.reach_of for the bigger ones)
@export var explosive_grow: float  ## Cluster and Payload copies: an explosive brick is 1, 2 or 4 grid squares a side
@export var explosion_damage: float  ## A blast deals this share of the damage of the ball's hit that started its chain
@export var lightning_chance: float  ## The chance a ball's hit sets off Chain Lightning, before static (Round, PROCS AND CHAINS)
@export var static_growth: float  ## A ball's static charge grows this much a second in play (Ball.static_charge)
@export var static_cap: float  ## A ball's static charge grows to this at most
@export var arc_jumps: float  ## How many jumps an arc of Chain Lightning makes at most
@export var lightning_damage: float  ## An arc's jump deals this share of the damage of the ball's hit that started it
@export var frag_charges: float  ## How many Frag charges the paddle loads a ball with (Round, PROCS AND CHAINS)
@export var frag_shards: float  ## How many shards a Frag throws
@export var frag_damage: float  ## A shard deals this share of the damage of the ball's hit that threw it
@export var burn: float  ## 1 with Burn owned: a ball's hit while the combo is high sets the brick burning (Round, PROCS AND CHAINS)
@export var burn_threshold: float  ## The combo's multiplier from which a ball's hit sets the brick burning
@export var burn_damage: float  ## A burn deals this share of the damage of the ball's hit that started its chain, a tick Round.BURN_SHARE of it
@export var black_hole: float  ## 1 with the Black hole owned: a ball's crits in a row open one (Round, THE BLACK HOLE)
@export var black_hole_streak: float  ## The crits in a row that open it (Hair Trigger takes 1 off)
@export var black_hole_growth: float  ## Its size, from 1, grows this much for each ball it takes (Mass)
@export var black_hole_accretion: float  ## and this much for each body its pulses break (Accretion)
@export var black_hole_rebirth: float  ## 1 with Rebirth: every Round.HOLE_REBIRTH-th body its pulses break becomes a ball it holds
@export var cannon: float  ## Cannons floating behind the Shield, each fired by a paddle hit while behind the paddle (Round, THE CANNON)
@export var cannon_pierce: float  ## The most bodies a cannon's shot hits (Pierce adds to it)
@export var cannon_damage: float  ## A shot deals this share of a ball's hit's damage (Round.ball_damage) to each body it hits
@export var cannon_frag: float  ## 1 with Cannon Frag: the paddle loads each shot with Frag's charges, as it loads a ball
@export var multiball: float  ## Balls that follow the first one off the paddle at launch, multiball_gap s apart (Round.launch)
@export var guide: float  ## 0: off. Above 0: a line this many units long shows where the waiting ball would go (Round.guide)
@export var guide_bounces: float  ## 0: the Guide's line ends at the first thing the ball would touch. 1: it bounces on, to the paddle or the open side
@export var boss_boost: float  ## Units a second a ball's hit on the boss adds to its Ball.boost, with no cap (Boss Rush; Round, ONE BOUNCE)
@export var return_lane: float  ## Return Lane copies: an inbound ball past its edge is capped at a share of base_speed (Round.speed_of)
@export var shove: float  ## The chance each level brick that is neither explosive nor a splitter is a shove brick, rolled as it is made: 0.02 is 2% (Round, KNOCKBACK)
@export var shove_force: float  ## Columns a shove brick pushes the field back on top of 1 (Shove Force; Round, KNOCKBACK)
@export var booster_chance: float  ## The chance each level brick that is none of the kinds above is a booster, rolled as it is made (Round, BOOSTERS)
@export var booster_boost: float  ## Units a second a pass through a booster adds to the ball's Ball.boost, with no cap (Booster Speed)
@export var booster_charges: float  ## A booster's charges: the passes it takes to break, one chevron each (Booster Charges; Round, BOOSTERS)
@export var booster_one_way: float  ## One-Way copies: from 1 a ball moving toward the paddle bounces off a booster, which then cools (Round.booster_cooldown)
@export var splitter_chance: float  ## The chance each level brick that is not explosive is a splitter, rolled as it is made (Round, SPLITTERS)
@export var splitter_hits: float  ## The hits a splitter takes to break, 1 damage each whatever the hit's
@export var splitter_split: float  ## 1 with Splitter Split owned: a broken splitter leaves 2 small ones in its cell
@export var vault: float  ## The chance each column of the pattern brings in a Vault, rolled as the round is built (Round, VAULTS)
@export var vault_size: float  ## Squares a Vault's ring is thicker than 1 (Vault Size; Round._vault)
@export var vault_gold: float  ## Gold a Vault's core pays on top of 1 (Vault Core; Round, VAULTS)
@export var gilded: float  ## The chance a level brick that pays coins also pays 1 gold as it breaks (Gilded Bricks; Round, VAULTS)
@export var long_field: float  ## The share a level's length grows by: the pattern runs that much longer before the moat (Long Field; Round, BUILDING)
@export var arena_rows: float  ## Rows the arena grows by, a multiple of 4 (Arena Size; Board.grow)
@export var brick_density: float  ## Brick Density copies: the rank whose density the level packs its pattern to (Board.fills, Board.densify)
@export var shield: float  ## Shield copies: layers behind the paddle, each sending back one ball the paddle missed (Round, THE SHIELD)
@export var second_wind: float  ## Times a round the last ball lost comes back on the paddle (Second Wind; Round, ONE STEP, 6)
@export var paddle_regen: float  ## The paddle grows back this share of paddle_size a second while it is short (Round, THE PADDLE'S HP)
@export var paddle_regen_delay: float  ## Seconds of play after the paddle shrinks before it grows back

@export_group("Ball")
@export var ball_size: float  ## The side of the ball's square
@export var base_speed: float  ## The ball's speed before Ball Speed: the Return Lane caps at shares of it, and the trail is 7 squares at it
@export var launch_gap: float  ## At rest, the gap between the paddle's face and the ball's near edge
@export var min_angle_vertical: float  ## After a bounce or a throw, the direction is at least this far from straight up or down
@export var min_angle_horizontal: float  ## ...and at least this far from straight left or right (a launch with the Guide is exempt)
@export var launch_sway: float  ## Seconds the held ball's aim takes to sway from the top to the bottom and back
@export var multiball_gap: float  ## Seconds between the balls of the opening volley (stats.multiball)
@export var respawn_time: float  ## Seconds a round a ball short (Multiball) takes to put a new one on the paddle (Round, RESPAWN)

@export_group("Paddle")
@export var paddle_thickness: float
@export var paddle_inset: float  ## From the open side to the paddle's back edge: room for the Shield and the cannons behind it (Round, THE CANNON)
@export var paddle_max_angle: float  ## The angle from horizontal a ball leaves at when it hits the very end of the paddle
@export var shield_recharge: float  ## Seconds a broken Shield layer takes to grow back, one at a time (Round, THE SHIELD)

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
@export var brick_coins: float  ## Points each level brick's break scores on top of its size and the level (Bounty; Coins.worth)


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
