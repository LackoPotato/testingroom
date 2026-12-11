extends Node2D
@export var player:CharacterBody2D
@export var player_path_color:Color
@export var player_overlay:TileMapLayer
@export var player_map:TileMapLayer
@export var player_elements:Node2D
var selected_tile:String
var tiles:Dictionary[String,Vector2i] = {
	"tile":Vector2i(1,1),
	"platform":Vector2i(3,1),
}
func selected_is_tile() -> bool:
	return selected_tile in tiles

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.player_tick.connect(player_tick)
	reset()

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
	player_overlay.clear()
	if selected_tile:
		if selected_is_tile:
			var position_to_edit:Vector2 = player_overlay.local_to_map(player_overlay.get_local_mouse_position())
			player_overlay.set_cell(position_to_edit,2,tiles[selected_tile])
			if Input.is_action_pressed("place_tile"):
				var position_to_place:Vector2 = player_map.local_to_map(player_map.get_local_mouse_position())
				player_map.set_cell(position_to_place,2,tiles[selected_tile])
				reset_player_playback()
				pause()

func player_tick(_delta:float) -> void:
	player_path.append(player.position)
	queue_redraw() 

func reset_player_playback() -> void:
	player_path.clear()
	Global.restart.emit()
var player_path:Array[Vector2]
func _draw() -> void:
	if len(player_path) > 2:
		draw_polyline(player_path,player_path_color,5)

func reset() -> void:
	player_map.clear()
	for item in player_elements.get_children():
		item.queue_free()


func _on_ui_switch_selection(type: String) -> void:
	selected_tile = type
