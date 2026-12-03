extends Control
## Settings: the CRT filter, reduce flashing, fullscreen, the music and sound volumes, muting in the background,
## and two buttons, Credits and Reset save. Each control sets its Settings property when it changes, and Settings
## applies and saves it at once, so there is nothing to confirm. A slider moves in steps of 5%, so a drag writes
## the file once per step it crosses, never once per frame. The back button and Esc return to the main menu.
##
## Fullscreen also changes on Alt+Enter (Main), so its toggle follows Settings.changed.
## Reset save swaps its row for a question, ERASE or KEEP, with the focus on KEEP. ERASE resets the save
## (Progress.reset, as the Admin panel's buttons change it, then Progress.save) and goes to the main menu on a
## fresh save, hints included. KEEP, Esc and the back button put the row back.
## Credits hides the settings panel and shows the credits (credits.gd) under the title CREDITS. Esc and the back
## button go back to the settings panel.

@onready var _crt: CheckBox = %Crt
@onready var _calm: CheckBox = %Calm
@onready var _full: CheckBox = %Full
@onready var _bar: UiTopBar = $Bar


func _ready() -> void:
	_crt.set_pressed_no_signal(Settings.crt)
	_calm.set_pressed_no_signal(Settings.reduce_flashing)
	_crt.toggled.connect(func(on: bool) -> void: Settings.crt = on)
	_calm.toggled.connect(func(on: bool) -> void: Settings.reduce_flashing = on)
	_full.toggled.connect(func(on: bool) -> void: Settings.fullscreen = on)
	_sync()
	Settings.changed.connect(_sync)  # a method, so the connection goes when the screen is freed
	var mute: CheckBox = %Mute
	mute.set_pressed_no_signal(Settings.mute_unfocused)
	mute.toggled.connect(func(on: bool) -> void: Settings.mute_unfocused = on)
	for pair: Array in [[%Music, &"music_volume"], [%Sound, &"sound_volume"]]:
		var slider: HSlider = pair[0]
		var shown: Label = slider.get_parent().get_node(^"Value")
		slider.set_value_no_signal(Settings.get(pair[1]))
		shown.text = _percent(slider.value)
		slider.value_changed.connect(func(v: float) -> void:
			Settings.set(pair[1], v)
			shown.text = _percent(v))
	(%Credits as Button).pressed.connect(_credits.bind(true))
	(%Reset as Button).pressed.connect(_confirm.bind(true))
	(%Keep as Button).pressed.connect(_confirm.bind(false))
	(%Erase as Button).pressed.connect(_erase)
	_bar.back.pressed.connect(_back)
	UiTheme.selection([_crt, _calm, _full, %Music, %Sound, %Mute, %Credits, %Reset, %Erase, %Keep, %Text])  # the cursor shows which
	_crt.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


## One step back: out of the credits or the question, or else to the main menu.
func _back() -> void:
	if (%CreditsPanel as Control).visible:
		_credits(false)
	elif (%ConfirmRow as Control).visible:
		_confirm(false)
	else:
		Main.show_menu()


func _credits(open: bool) -> void:
	(%CreditsPanel as Control).visible = open
	($Panel as Control).visible = not open
	_bar.title = "CREDITS" if open else "SETTINGS"
	(%Text if open else %Credits as Control).grab_focus()


func _confirm(ask: bool) -> void:
	(%ConfirmRow as Control).visible = ask
	(%Credits.get_parent() as Control).visible = not ask
	(%Keep if ask else %Reset as Control).grab_focus()


func _erase() -> void:
	Progress.reset()
	Progress.save()
	Main.show_menu()


func _sync() -> void:
	_full.set_pressed_no_signal(Settings.fullscreen)


func _percent(v: float) -> String:
	return "%d%%" % roundi(v * 100)
