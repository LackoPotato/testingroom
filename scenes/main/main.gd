extends Node2D
var original_map:TileMapLayer
var player:CharacterBody2D
@export var player_overlay:TileMapLayer
@export var player_map:TileMapLayer
@export var player_elements:Node2D
@export var player_color:Color
@export var overlay:Color
@export var deleted_overlay:Color
var level:Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_elements.modulate = player_color
	player_map.modulate = player_color
	Global.player_tick.connect(player_tick)   
	Global.player_dead.connect(dead_player)
	Global.exit_reached.connect(exit_reached)
	set_physics_process(false)
	start_level(preload("res://scenes/levels/level.tscn"))

func exit_reached() -> void:
	pause()
	

func dead_player() -> void:
	pause()
	call_deferred("reset_player_playback")

func pause() -> void:
	previous_speed = Global.speed if Global.speed > 0 else 1.
	Global.speed = 0

func start_level(scene:PackedScene) -> void:
	reset()
	if level:
		level.queue_free()
	level = scene.instantiate()
	original_map = level.get_node("%originalmap") as TileMapLayer
	player = level.get_node("%player") as CharacterBody2D
	%camera.player = player
	Global.update_cost.emit(get_total_cost())
	reset_player_playback()
	add_child(level)
	set_physics_process(true)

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
		Global.speed = previous_speed
	if Input.is_action_just_pressed("reset"):
		reset()
	if Input.is_action_just_pressed("erase"):
		Global.draw_state = Global.DRAWSTATES.ERASE
	
	player_overlay.clear()
	%item.hide()
	%mousecheck.global_position = get_global_mouse_position()
	if Global.draw_state == Global.DRAWSTATES.ERASE:
		player_overlay.modulate = deleted_overlay
		var atlas:Vector2i = Vector2(1,1)
		var position_to_edit:Vector2i = player_overlay.local_to_map(player_overlay.get_local_mouse_position())
		player_overlay.set_cell(position_to_edit,2,atlas)
		if placed_tile:
			for area in %mousecheck.get_overlapping_areas():
				if area is GameplayObject:
					if area.is_in_group("player"):
						area.root.queue_free()
			var position_to_place:Vector2 = player_map.local_to_map(player_map.get_local_mouse_position())
			player_map.erase_cell(position_to_place)
			update_costs()
	elif Global.selected_item:
		player_overlay.modulate = overlay
		var item:Global.Item = Global.selected_item
		if item.is_tile:
			var atlas:Vector2i = item.atlas_id
			var position_to_edit:Vector2i = player_overlay.local_to_map(player_overlay.get_local_mouse_position())
			player_overlay.set_cell(position_to_edit,2,atlas)
			if placed_tile and not (position_to_edit in original_map.get_used_cells()):
				var position_to_place:Vector2 = player_map.local_to_map(player_map.get_local_mouse_position())
				player_map.set_cell(position_to_place,2,atlas)
				update_costs()
		else:
			%item.sprite_frames = item.texture
			%item.scale = Vector2(item.texture_scale,item.texture_scale)
			%item.position =item.texture_offset
			%item.self_modulate = overlay
			%item.show()
			if just_placed_tile:
				var instance:Node = item.scene.instantiate()
				var obj:GameplayObject = get_gameplay_obj(instance)
				if obj:
					obj.flipped = false
					obj.add_to_group("player")
					obj.cost = item.cost
				instance.global_position = Vector2(item.texture_offset) + get_global_mouse_position()
				player_elements.add_child(instance)
				update_costs()
	placed_tile = false
	just_placed_tile = false

func get_gameplay_obj(node:Node) -> GameplayObject:
	if node is GameplayObject:
		return node
	var object:Node = node.get_node_or_null("%item")
	if object and object is GameplayObject:
		return object
	return null

func get_total_cost() -> float:
	var total_cost:float = 0
	for id in Global.item_info:
		var item:Global.Item = Global.item_info[id]
		if item.is_tile:
			total_cost += item.cost*len(player_map.get_used_cells_by_id(2,item.atlas_id))
	for child in player_elements.get_children():
		var obj:GameplayObject = get_gameplay_obj(child)
		if obj: 
			total_cost += obj.cost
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

func update_costs() -> void:
	Global.update_cost.emit(get_total_cost())
	reset_player_playback()
	pause()

var placed_tile:bool = false
var just_placed_tile:bool = false
func _unhandled_input(event: InputEvent) -> void:
	placed_tile = Input.is_action_pressed("place_tile")
	just_placed_tile = Input.is_action_just_pressed("place_tile")
