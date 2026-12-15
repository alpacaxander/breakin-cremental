extends RefCounted
## The hub's hints (src/hub, the Hub rows in src/autoload/hints.gd): O3's seed swelling on a fresh save
## with coins (a strip, and again zoomed in) and PLAY swelling after the first purchase. O9's key node has no picture
## while no upgrade costs keys (ticket 081; Chain Lightning's, 086, brings one). Checked in tests/cases/hints_hub.gd.


func shots() -> Array[Dictionary]:
	return [
		{"name": "o3_seed", "setup": _seed, "frames": 6, "every": 7},
		{"name": "o3_seed_zoomed", "setup": _zoomed, "frames": 3, "every": 14},
		{"name": "o3_bought", "setup": _bought, "settle": 30},
	]


func _seed(main: Main) -> void:
	Progress.coins = 8
	Main.show_hub()
	await main.get_tree().process_frame


func _zoomed(main: Main) -> void:
	await _seed(main)
	var web: HubWeb = _hub(main).get_node("Web")
	web.zoom_at(web.seed_node().get_global_rect().get_center() - web.global_position, 1.8)


func _bought(main: Main) -> void:
	await _seed(main)
	await main.get_tree().process_frame
	var hub := _hub(main)
	hub.buy((hub.get_node("Web") as HubWeb).seed_node())


func _hub(main: Main) -> Control:
	return main.screen.get_child(0).get_node("Hub")
