extends "res://tests/clips/mechanic.gd"
## The Rear Paddle: the stretch of the back wall opposite the paddle speeds up a ball that hits it. Pierce lets the
## volley drill through to the back wall, and a long paddle makes the stretch long.


func _init() -> void:
	level = 1  # its columns have gaps the volley reaches the back wall through
	ranks = {&"rear_paddle": 2, &"paddle_size": 5, &"pierce": 3, &"multiball": 3}
