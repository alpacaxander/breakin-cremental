class_name UpgradeIcon
## ponytail: a stub so the hub builds; the real icons are written on another branch, and a merge takes theirs.


## Draws upgrade_id's glyph into rect on the canvas item ci, in `ink`, with `cut` behind its badge.
static func draw(ci: RID, _upgrade_id: StringName, rect: Rect2, ink: Color, _cut: Color) -> void:
	RenderingServer.canvas_item_add_rect(ci, rect.grow(-rect.size.x / 4), ink)
