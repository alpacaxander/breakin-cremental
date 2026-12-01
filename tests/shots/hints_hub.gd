extends RefCounted
## The hub's hints (src/hub, the Hub rows in src/autoload/hints.gd): O3's seed and Buy swelling on a fresh save
## with coins (a strip, and again zoomed in), its bar line and Play Level after the first purchase, O9's key nodes
## with a key held, and O12's pan line over the whole web, which overflows the view. Checked in
## tests/cases/hints_hub.gd.


func shots() -> Array[Dictionary]:
	return [
		{"name": "o3_seed", "setup": _seed, "frames": 6, "every": 7},
		{"name": "o3_seed_zoomed", "setup": _zoomed, "frames": 3, "every": 14},
		{"name": "o3_bought", "setup": _bought, "settle": 30},
		{"name": "o9_keys", "setup": _keys, "settle": 30},
		{"name": "o12_pan", "save": "maxed", "setup": _maxed},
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
	(_hub(main).get_node("Detail") as Node).buy()


func _keys(main: Main) -> void:
	HubWeb.own_first(11)
	Progress.unlocked = 2
	Progress.coins = 40
	Main.show_hub()
	await main.get_tree().process_frame


func _maxed(main: Main) -> void:
	Main.show_hub()
	await main.get_tree().process_frame


func _hub(main: Main) -> Control:
	return main.screen.get_child(0).get_node("Hub")
