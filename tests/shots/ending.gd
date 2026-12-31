extends RefCounted
## The end of the game and the links: the demo's end screen as a build with no URLs shows it (Keep Playing alone),
## the full game's, and the demo's end screen and the main menu with both link buttons shown, as they will be once Links has its URLs.


func shots() -> Array[Dictionary]:
	return [
		{"name": "end", "save": "maxed", "setup": _end.bind(false)},
		{"name": "end_game", "save": "maxed", "setup": func(_main: Main) -> void: Main.show_end(false)},
		{"name": "end_links", "save": "maxed", "setup": _end.bind(true)},
		{"name": "end_links_flat", "save": "maxed", "crt": false, "setup": _end.bind(true)},
		{"name": "menu_links", "setup": _menu_links},
	]


func _end(main: Main, links: bool) -> void:
	Main.show_end(true)
	if links:
		_show_links(main, ^"%Wishlist")


func _menu_links(main: Main) -> void:
	_show_links(main, ^"%Play")


## Shows both link buttons, which an empty URL hides, and puts the focus on `focus`.
func _show_links(main: Main, focus: NodePath) -> void:
	var screen := main.screen.get_child(0)
	for b: NodePath in [^"%Wishlist", ^"%Feedback"]:
		(screen.get_node(b) as Control).show()
	(screen.get_node(focus) as Control).grab_focus()
