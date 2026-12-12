extends RefCounted
## The "Bust the Brick" logo as the main menu draws it (src/menu/logo.gd), held still: the full logo, the words on
## two lines for tall formats, and the mark alone (the K, its ball path and its effect, no words). TIME is the moment
## of its loop, picked by eye. Then the whole loop in motion, centred on the game's base at 1920 x 1080.
## tests/media/brand.sh builds the capsules, banners and avatar from these.

const TIME := 0.0


func renders() -> Array[Dictionary]:
	return [
		{"name": "logo", "make": _logo.bind(true, false)},
		{"name": "stack", "make": _logo.bind(true, true)},
		{"name": "mark", "make": _logo.bind(false, false)},
		{"name": "logo_loop", "make": _centred, "opaque": true, "scales": [1.5], "seconds": Logo.LOOP, "frame": _at},
	]


func _logo(words: bool, stacked: bool) -> Logo:
	var logo := Logo.new()
	logo.playing = false
	logo.time = TIME
	logo.words = words
	logo.stacked = stacked
	return logo


## The one-line logo moved down so its line is the frame's middle (the menu draws it at Logo.LOGO_MID).
func _centred() -> Control:
	var box := Control.new()
	box.size = Main.FRAME
	box.position.y = Main.FRAME.y / 2 - Logo.LOGO_MID
	box.add_child(_logo(true, false))
	return box


func _at(box: Control, t: float) -> void:
	var logo: Logo = box.get_child(0)
	logo.time = t
	logo.queue_redraw()
