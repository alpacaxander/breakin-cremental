class_name EndScreen
extends Control
## The end of the game (docs/business/demo-release.md, item 8): once, after the Summary of the round that won it, the
## level screen hands over to this one (Level._ending) in place of wherever the player was going next. It says the
## game is complete, thanks the player and offers the feedback link (Links; hidden while its URL is empty). The demo
## build (DEMO) says the demo is complete instead and offers the wishlist too, first, so it starts selected. Keep
## Playing, the back button and Esc go to the upgrade screen. It never stops a round: a round is over before its Summary.

## Its count in Progress.hints, beside the onboarding hints', so Progress.reset() brings it back. The name is from
## when only the demo had an ending; it stays so a save keeps its count.
const SEEN := &"demo_end"

## True in the demo build: its export presets set the `demo` feature tag (custom_features="demo").
static var DEMO := OS.has_feature("demo")


## True the first time it is asked once the game is won (Progress.unlocked past the last level), and false ever
## after: it counts that time in the save.
static func take() -> bool:
	if Progress.unlocked <= Progress.level_count or Progress.hints.get(SEEN, 0) > 0:
		return false
	Progress.hints[SEEN] = 1
	Progress.save()
	return true


func _ready() -> void:
	UiTheme.light(%Title, Palette.PLAYER)
	Links.wire(%Wishlist, Links.WISHLIST_URL)
	Links.wire(%Feedback, Links.FEEDBACK_URL)
	(%Keep as Button).pressed.connect(Main.show_hub)
	var back := UiBackButton.new()
	back.position = UiTopBar.BACK
	back.pressed.connect(Main.show_hub)
	add_child(back)
	UiTheme.selection((%Buttons as Control).get_children())


## Shows the demo's text and wishlist, or the full game's (Main.show_end), and selects the first button shown.
func show_for(demo: bool) -> void:
	(%Tag as Label).text = "DEMO COMPLETE" if demo else "GAME COMPLETE"
	(%Wishlist as Control).visible = demo and Links.WISHLIST_URL != ""
	var buttons := (%Buttons as Control).get_children()
	(buttons.filter(func(b: Button) -> bool: return b.visible)[0] as Button).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		Main.show_hub()
