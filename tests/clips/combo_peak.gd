extends "res://tests/clips/mechanic.gd"
## The combo at its peak: every upgrade at its top rank and every item placed (tests/shots/store.gd, PLACED_3), so
## the combo climbs through its milestones with every effect lit, then cashes out at `cash_at` as its window
## running out would (as store.gd's cash_out shot does).

var cash_at := 300  # the combo count


func _init() -> void:
	seconds = 8.0
	placed = Store.PLACED_3
	for u in Progress.upgrades():
		ranks[u.id] = u.max_rank


func _tick(round: Round) -> void:
	if round.combo.count >= cash_at:
		print("%5.2f cash out at %d" % [_step / 120.0, round.combo.count])
		cash_at = 1 << 30
		round.combo.held = 0.0
		if round.combo.tick(99.0):
			round.combo_changed.emit(0, 1)
