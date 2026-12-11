extends Node2D
@export var original_map:TileMapLayer
@export var player:CharacterBody2D
@export var player_overlay:TileMapLayer
@export var player_map:TileMapLayer
@export var player_elements:Node2D
@export var overlay:Color
@export var deleted_overlay:Color


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.player_tick.connect(player_tick)   

func pause() -> void:
	previous_speed = Global.speed if Global.speed > 0 else 1.
	Global.speed = 0

var previous_speed:float = 0
func _physics_process(_delta: float) -> void:
	if Global.reading_from_track:
		if Input.is_action_just_pressed("toggle_pause"):
			if Global.speed:
				pause()
			else:
				Global.speed = previous_speed
		if Input.is_action_just_pressed("speed_up"):
			Global.speed = 2
		if Input.is_action_just_pressed("slow_down"):
			Global.speed = 0.5
	if Input.is_action_just_pressed("restart"):
		reset_player_playback()
	if Input.is_action_just_pressed("reset"):
		reset()
	if Input.is_action_just_pressed("erase"):
		Global.draw_state = Global.DRAWSTATES.ERASE
	
	player_overlay.clear()
	%mousecheck.global_position = get_global_mouse_position()
	if Global.draw_state == Global.DRAWSTATES.ERASE:
		player_overlay.modulate = deleted_overlay
		var atlas:Vector2i = Vector2(1,1)
		var position_to_edit:Vector2i = player_overlay.local_to_map(player_overlay.get_local_mouse_position())
		player_overlay.set_cell(position_to_edit,2,atlas)
		if Input.is_action_pressed("place_tile"):
			for area in %mousecheck.get_overlapping_areas():
				if area is GameplayObject and area in player_elements.get_children():
					area.queue_free()
			var position_to_place:Vector2 = player_map.local_to_map(player_map.get_local_mouse_position())
			player_map.erase_cell(position_to_place)
			reset_player_playback()
			pause()
	elif Global.selected_item:
		player_overlay.modulate = overlay
		var item:Global.Item = Global.selected_item
		if item.is_tile:
			var atlas:Vector2i = item.atlas_id
			var position_to_edit:Vector2i = player_overlay.local_to_map(player_overlay.get_local_mouse_position())
			player_overlay.set_cell(position_to_edit,2,atlas)
			if Input.is_action_pressed("place_tile") and not (position_to_edit in original_map.get_used_cells()):
				var position_to_place:Vector2 = player_map.local_to_map(player_map.get_local_mouse_position())
				player_map.set_cell(position_to_place,2,atlas)
				reset_player_playback()
				pause()
		else:
			%item.sprite_frames = item.texture
			%item.scale = Vector2(item.texture_scale,item.texture_scale)
			%item.position =item.texture_offset
			%item.show()
			if Input.is_action_just_pressed("place_tile"):
				var instance:Node = item.scene.instantiate()
				if instance is GameplayObject:
					instance.flipped = false
				instance.global_position = Vector2(item.texture_offset) + get_global_mouse_position()
				player_elements.add_child(instance)
				reset_player_playback()
				pause()
	else:
		%item.hide()

func get_total_cost() -> float:
	var total_cost:float = 0
	for id in Global.item_info:
		var item:Global.Item = Global.item_info[id]
		if item.is_tile:
			total_cost += item.cost*len(player_map.get_used_cells_by_id(2,item.atlas_id))
	return total_cost

func player_tick(_delta:float) -> void:
	player_path.append(player.position)
	queue_redraw() 

func reset_player_playback() -> void:
	player_path.clear()
	Global.restart.emit()
var player_path:Array[Vector2]
func _draw() -> void:
	if len(player_path) > 2:
		draw_polyline(player_path,Global.player_path_color,5)

func reset() -> void:
	player_map.clear()
	for item in player_elements.get_children():
		item.queue_free()
