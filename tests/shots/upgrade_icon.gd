extends RefCounted
## Every upgrade's icon in a grid, each in a 56 px tile with a 48 px glyph (3 px a unit), for a human to look at.


func shots() -> Array[Dictionary]:
	return [{"name": "upgrade_icons", "crt": false, "setup": _grid}]


func _grid(main: Main) -> void:
	for child in main.screen.get_children():
		child.free()
	var sheet := Control.new()
	sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet.draw.connect(func() -> void:
		var i := 0
		for u in Progress.upgrades():
			var at := Vector2(56 + (i % 8) * 150, 40 + (i / 8) * 165)
			sheet.draw_rect(Rect2(at, Vector2(56, 56)), Palette.PANEL)
			sheet.draw_rect(Rect2(at, Vector2(56, 56)), Palette.PLAYER, false, 2.0)
			UpgradeIcon.draw(sheet, u.id, Rect2(at + Vector2(4, 4), Vector2(48, 48)), Palette.TEXT, Palette.PANEL)
			sheet.draw_string(ThemeDB.fallback_font, at + Vector2(-24, 86), u.id, HORIZONTAL_ALIGNMENT_LEFT, -1, 14,
					Palette.TEXT_DIM)
			i += 1)
	main.screen.add_child(sheet)
