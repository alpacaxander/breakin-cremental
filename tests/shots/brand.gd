extends RefCounted
## The 4K frames the brand stills are cut from (docs/demo-release.md, item 27): a busy level 3, the web mostly
## bought and Setup, from real play as in tests/shots/store.gd, whose setups these reuse, with every onboarding hint
## already seen so no "CATCH IT" sits on the art. tests/media/brand.sh runs this list on a virtual display big enough
## for 3840 x 2160 and crops the frames it picks into the capsules. A plain `tests/run.sh shots` skips it: xvfb-run's
## default screen is too small for the window, so it runs only when named.

const SIZE := Vector2i(3840, 2160)

var _store: RefCounted = (load("res://tests/shots/store.gd") as GDScript).new()


func shots() -> Array[Dictionary]:
	if not "brand" in OS.get_cmdline_user_args():
		return []
	return [
		{"name": "l3_busy", "save": "maxed", "size": SIZE, "setup": _seen.bind(_store._play.bind(3, _store.PLACED_3, 300)), "settle": 0, "frames": 30, "every": 8},
		{"name": "web", "size": SIZE, "setup": _seen.bind(_store._web.bind("Level 3.3", 0.75)), "settle": 30},
		{"name": "setup_l3", "save": "maxed", "size": SIZE, "setup": _seen.bind(_store._setup.bind(3, _store.PLACED_3)), "settle": 30},
	]


## Runs `setup` as a player who has seen every hint.
func _seen(main: Main, setup: Callable) -> void:
	for row in Hints.rows:
		Progress.hints[row.id] = 99
	@warning_ignore("redundant_await")
	await setup.call(main)
