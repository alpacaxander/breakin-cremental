extends RefCounted
## The hints Core shows (src/autoload/hints.gd) on a fresh save: O1, level 1's first round with its target in
## primary text over the screen's own first line, and O5, the next round's ball waiting with the launch line
## promoted. Compare them with the preview's hint line (docs/architecture.md, "Hints").


func shots() -> Array[Dictionary]:
	return [
		{"name": "o1_target", "setup": _target},
		{"name": "o5_waiting", "setup": _waiting},
	]


func _target(_main: Main) -> void:
	Main.show_level(1)


func _waiting(main: Main) -> void:
	var level := Main.show_level(1)
	await main.get_tree().process_frame
	level.start()
