extends RefCounted
## The "Bust the Brick" logo as the main menu draws it (src/menu/logo.gd), held still: the full logo and the mark
## alone (the K, its ball path and its effect, no words). TIME is the moment of its loop, picked by eye.

const TIME := 0.0


func renders() -> Array[Dictionary]:
	return [
		{"name": "logo", "make": _logo.bind(true)},
		{"name": "mark", "make": _logo.bind(false)},
	]


func _logo(words: bool) -> Logo:
	var logo := Logo.new()
	logo.playing = false
	logo.time = TIME
	logo.words = words
	return logo
