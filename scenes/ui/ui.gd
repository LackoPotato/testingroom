extends Control
signal switch_selection(type:String)
@export var buttons:Array[Button]
@export var play:Texture
@export var play_fast:Texture
@export var play_slow:Texture
@export var pause:Texture

func _ready() -> void:
	change_speed()
	switch_selection.connect(switch)
	Global.speed_changed.connect(change_speed)
	for button in buttons:
		button.pressed.connect(switch_selection.emit.bind(button.name))

func switch(type:String) -> void:
	for button in buttons:
		button.release_focus()
		if button.name != type:
			button.button_pressed = false
		else:
			button.button_pressed = true

func change_speed() -> void:
	if Global.speed:
		if Global.speed > 1:
			%status.texture = play_fast
		elif Global.speed < 1:
			%status.texture = play_slow
		else:
			%status.texture = play
	else:
		%status.texture = pause
