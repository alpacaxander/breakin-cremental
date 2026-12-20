extends "res://tests/clips/tb2_ch1_l3.gd"
## Trailer 169, chapter 1, rung 4 re-shot (plan/186): tb2_ch1_l3 with Brick Density maxed (2 copies), so level 3's
## pattern is one checkerboard all the way; the first cycle's pairs step 1 s after the launch.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb2_ch1_l3d


func _init() -> void:
	super()
	ranks = {&"brick_density": 2}
