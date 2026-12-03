extends RichTextLabel
## The credits, in Settings' Credits panel: who made the game, the fonts and their licence, the palette, and
## Godot's licence with every third-party notice the engine carries (Engine.get_copyright_info and
## get_license_info, as Godot's own About box shows them), which the engine's licences ask a shipped game to show.
## Each heading is in the Tag look; the rest is plain body text. It scrolls by itself: the wheel, or the arrow and
## page keys while it has the focus.

## ponytail: a placeholder until the developer picks the name the game is credited to.
const MADE_BY := "YOUR NAME"


func _ready() -> void:
	var font := get_theme_font(&"font", &"Tag")
	var px := get_theme_font_size(&"font_size", &"Tag")
	var colour := get_theme_color(&"font_color", &"Tag")
	for s in sections():
		push_font(font, px)
		push_color(colour)
		add_text(s[0])
		pop()
		pop()
		add_text("\n" + s[1].strip_edges() + "\n\n")


## [heading, body] pairs, in the order shown.
static func sections() -> Array[Array]:
	var out: Array[Array] = [
		["MADE BY", MADE_BY],
		["FONTS", "\n".join([
			"Jersey 10: Copyright 2023 The Soft Type Project Authors (https://github.com/scfried/soft-type-jersey)",
			"Silkscreen: Copyright 2001 The Silkscreen Project Authors (https://github.com/googlefonts/silkscreen)",
			"Chakra Petch: Copyright 2018 The Chakra Petch Project Authors (https://github.com/m4rc1e/Chakra-Petch.git)",
			"These fonts are licensed under the SIL Open Font License, Version 1.1 (https://openfontlicense.org).",
		])],
		["PALETTE", "Endesga 64 by ENDESGA (https://lospec.com/palette-list/endesga-64)"],
		["ENGINE", "Made with Godot Engine %s (https://godotengine.org)\n\n%s" % [Engine.get_version_info().string, Engine.get_license_text()]],
	]
	var parts: Array[String] = []
	for c: Dictionary in Engine.get_copyright_info():
		if c.name == "Godot Engine":
			continue
		for p: Dictionary in c.parts:
			parts.append("%s\n© %s\nLicence: %s" % [c.name, "\n© ".join(p.copyright), p.license])
	out.append(["THIRD-PARTY COMPONENTS IN GODOT", "\n\n".join(parts)])
	var licences := Engine.get_license_info()
	for l: String in licences:
		out.append(["LICENCE: " + l.to_upper(), licences[l]])
	return out
