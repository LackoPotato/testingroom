extends Camera2D
@export var player:CharacterBody2D
@export var follow_player:bool = false
@export var sensitivity:float = 1
@export var drag_decay:float = 3000
@export var max_drag_speed:float = 1000


var mouse_change:Vector2
func _ready() -> void:
	Input.use_accumulated_input = true
	Global.player_tick.connect(player_tick)
	Global.speed_changed.connect(speed_changed)

func speed_changed() -> void:
	follow_player = bool(Global.speed)
  
func player_tick(delta:float) -> void:
	if follow_player and Global.current_level:
		if Global.speed:
			var tween:Tween = get_tree().create_tween()
			tween.tween_property(self,"position",player.position+(Global.get_average_velocity())*delta,Global.get_delta())
			cam_scale = 1

func _process(delta: float) -> void:
	if not follow_player:
		position += -mouse_change*delta
		mouse_change.x = move_toward(mouse_change.x,0,drag_decay*delta)
		if abs(mouse_change.x) > max_drag_speed:
			mouse_change.x = max_drag_speed*sign(mouse_change.x)
		mouse_change.y = move_toward(mouse_change.y,0,drag_decay*delta)
		if abs(mouse_change.y) > max_drag_speed:
			mouse_change.y = max_drag_speed*sign(mouse_change.y)
		if Input.is_action_just_released("zoom_in"):
			cam_scale -= delta*sens_scale
		if Input.is_action_just_released("zoom_out"):
			cam_scale += delta*sens_scale

var min_scale:float = 0.5
var cam_scale:float = 1:
	set(s):
		cam_scale = clampf(s,min_scale,max_scale)
		zoom = Vector2(cam_scale,cam_scale)
var max_scale:float = 1
var sens_scale:float = 2

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if not follow_player:
			if Input.is_action_pressed("drag"):
				mouse_change = event.velocity*sensitivity*1/cam_scale
		
