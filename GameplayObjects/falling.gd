extends CharacterBody2D
var path:Array[Vector2]
@export var drawer:Node2D
@export var max_fall_speed:float = 900
@export var is_drawing:bool = true
func _ready() -> void:
	Global.player_tick.connect(_tick)
	Global.restart.connect(_restart)
	drawer.draw.connect(draw_path)
	

func _tick(delta:float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		velocity.y = min(velocity.y,max_fall_speed)
	path.append(global_position)
	move_and_slide()
	drawer.queue_redraw()

@onready var initial_position:Vector2 = global_position
func _restart() -> void:
	velocity = Vector2.ZERO
	global_position = initial_position
	path.clear()

func draw_path() -> void:
	if len(path) > 2 and is_drawing:
		drawer. draw_polyline(path,Global.object_path_color,5)
