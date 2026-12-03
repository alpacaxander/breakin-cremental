class_name EndScreen
extends Control
## The end of the demo (docs/demo-release.md, item 8): once, after the Summary of the round that won it, the level
## screen hands over to this one (Level._ending) in place of wherever the player was going next. It says the demo
## is over, thanks the player, offers the wishlist (first, so it starts selected) and the feedback link (Links;
## either is hidden while its URL is empty) and says the game goes on. Keep Playing, the back button and Esc go to
## the upgrade screen. It never stops a round: a round is over before its Summary.

## Its count in Progress.hints, beside the onboarding hints', so Progress.reset() brings it back.
const SEEN := &"demo_end"


## True the first time it is asked once the demo is won (Progress.unlocked past the last level), and false ever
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
	var buttons := (%Buttons as Control).get_children()
	UiTheme.selection(buttons)
	(buttons.filter(func(b: Button) -> bool: return b.visible)[0] as Button).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		Main.show_hub()
