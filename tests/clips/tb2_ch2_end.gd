extends "res://tests/clips/tb2_ch2_blast.gd"
## Trailer 169, cut 2a.3's alternative (plan/187): tb2_ch2_blast on a seed whose last ball is lost with a 42 combo at
## x4 running, so its cash-out (+772 of the round's 2,132) plays into the Summary, which waits for it and counts;
## then the loop as there.
##   MEDIA=<main checkout>/docs/business/media/raw tests/run.sh clip tb2_ch2_end


func _init() -> void:
	super._init()
	# The biggest share of its round a cash-out at the end took in a sweep of seeds 1 to 40 (the next: 18, 41 x4,
	# +612 of 5,976; 13 ended on the line at 56 x5, but with only the boss left that combo paid +45).
	start = 1
