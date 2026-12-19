extends "res://tests/clips/tb2_ch6_kit.gd"
## Chapter 6, the splitter (plan/172): level 2, one ball and the splitter line maxed (two small ones in a broken one's
## place), so the one ball becomes eight inside a second; no proc.


func _init() -> void:
	level = 2
	start = 16
	add = [&"SplitterChance", &"SplitterSplit", &"SplitterHits"]
