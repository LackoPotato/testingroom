extends Control
@export var buttons:Array[Button]
@export var play:Texture
@export var play_fast:Texture
@export var play_slow:Texture
@export var pause:Texture
@export var drawing:Texture
@export var erasing:Texture
@export var cam_active:Texture
@export var cam_inactive:Texture

func _ready() -> void:
	change_draw_state()
	change_speed()
	Global.speed_changed.connect(change_speed)
	Global.draw_state_changed.connect(change_draw_state)
	for button in buttons:
		button.pressed.connect(switch_selection.bind(button.name))

func switch_selection(item:String) -> void:
	switch(item)
	Global.draw_state = Global.DRAWSTATES.DRAW
	Global.selected_item = Global.item_info[item] 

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
		%camera.texture =cam_inactive
	else:
		%status.texture = pause
		%camera.texture =cam_active

func change_draw_state() -> void:
	match Global.draw_state:
		Global.DRAWSTATES.NONE:
			%drawingstatus.texture = null
		Global.DRAWSTATES.DRAW:
			%drawingstatus.texture = drawing
		Global.DRAWSTATES.ERASE:
			%drawingstatus.texture = erasing
