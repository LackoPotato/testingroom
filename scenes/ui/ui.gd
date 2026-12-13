extends Control
@export var buttons:Array[Button]
@export var playing:Texture
@export var play_fast:Texture
@export var play_slow:Texture
@export var exit:Texture
@export var pause:Texture
@export var drawing:Texture
@export var erasing:Texture
@export var cam_active:Texture
@export var cam_inactive:Texture
@export var track_scene:PackedScene
@export var odd_color:Color
@export var even_color:Color
@export var current_color:Color

func _ready() -> void:
	change_draw_state()
	change_speed()
	Global.speed_changed.connect(change_speed)
	Global.draw_state_changed.connect(change_draw_state)
	Global.track_changed.connect(update_trackbox)
	Global.track_index_changed.connect(update_trackbox_index)
	Global.update_cost.connect(update_costs)
	for button in buttons:
		button.pressed.connect(switch_selection.bind(button.name))

func update_costs() -> void:
	%cost.text = Global.get_cost_string()

func update_trackbox() -> void:
	for child in %trackbox.get_children():
		child.queue_free()
	for index in len(Global.current_track):
		var i:int = Global.current_track[index]
		var track_input:Node = track_scene.instantiate()
		track_input.self_modulate = odd_color if index % 2 == 1 else even_color
		track_input.get_node("%left").modulate.a =  255*(i & Global.LEFTKEY)
		track_input.get_node("%right").modulate.a =  255*(i & Global.RIGHTKEY)
		track_input.get_node("%jump").modulate.a =  255*(i & Global.JUMPKEY)
		%trackbox.add_child(track_input)

func update_trackbox_index() -> void:
	%time.text = Global.get_time_string()
	if Global.reading_from_track:
		var cell:Control = %trackbox.get_child(Global.current_track_index) as Control
		if cell:
			#performance? whats taht
			var children:Array[Node] = %trackbox.get_children()
			for i in len(children):
				var child:Node = children[i]
				child.self_modulate = odd_color if i % 2 == 1 else even_color
			
			%scroll.scroll_vertical = (cell.position).y
			cell.self_modulate = current_color

func switch_selection(item:String) -> void:
	switch(item)
	Global.draw_state = Global.DRAWSTATES.DRAW
	Global.selected_item = Global.item_info[item] 
	%flipped.visible = Global.selected_item.directional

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
			%status.texture = playing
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


func _on_flipped_toggled(toggled_on: bool) -> void:
	Global.selected_flipped = toggled_on

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("flip"):
		%flipped.button_pressed = not %flipped.button_pressed 
