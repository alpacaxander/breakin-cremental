extends RefCounted
## The hub's hints (src/hub, the Hub rows in src/autoload/hints.gd): O3's seed swelling on a fresh save
## with coins (a strip, and again zoomed in), PLAY swelling after the first purchase and O9's key nodes with a key
## held. Checked in tests/cases/hints_hub.gd.


func shots() -> Array[Dictionary]:
	return [
		{"name": "o3_seed", "setup": _seed, "frames": 6, "every": 7},
		{"name": "o3_seed_zoomed", "setup": _zoomed, "frames": 3, "every": 14},
		{"name": "o3_bought", "setup": _bought, "settle": 30},
		{"name": "o9_keys", "setup": _keys, "settle": 30},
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


func _keys(main: Main) -> void:
	var probe: HubWeb = (load(HubWeb.SCENE) as PackedScene).instantiate()
	probe.own([&"PaddleSpeed", &"Combo", &"SpareBall", &"PowerBrick", &"PowerBrick2"])  # next to all four key nodes
	probe.free()
	Progress.unlocked = 2
	Progress.coins = 40
	Main.show_hub()
	await main.get_tree().process_frame


func _hub(main: Main) -> Control:
	return main.screen.get_child(0).get_node("Hub")
