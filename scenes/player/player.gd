extends CharacterBody2D

@export var just_tick:bool = false:
	set(t):
		just_tick = t
		set_physics_process(t)
@export_category("Recording")
@export var track_string:String
var track:Array[int]
@export_category("Player Tuning")
@export var acceleration:float = 2500.0
@export var max_speed:float = 500
@export var jump_velocity:Vector2 = Vector2(0,400.0)
@export var air_overspeed_acceleration:float = 100
@export var jump_buffer_time:float = 1
@export var cayote_buffer_time:float = 1
@export var max_speed_decay:float = 100
var jump_buffer:float = 99
var cayote_time:float = 0
var tick:int = 0:
	set(t):
		tick = t
		Global.current_track_index = t
var pause_movement:bool = false:
	set(s):
		pause_movement = s
		change_speed()

const LEFTKEY:int = 0b100
const RIGHTKEY:int = 0b010
const JUMPKEY:int = 0b001
@onready var initial_position:Vector2 = global_position
func restart() -> void:
	if not just_tick:
		jump_buffer = 99
		cayote_time = 0
		tick = 0
		global_position = initial_position
		velocity = Vector2.ZERO
		pause_movement = false
		show()
		dead = false
		if not Global.reading_from_track:
			track.clear()

func _ready() -> void:
	set_physics_process(false)
	Global.restart.connect(restart)
	%run_timer.wait_time = 1./Global.fps
	Global.rob_player_control.connect(set.bind("pause_movement",true))
	Global.return_player_control.connect(set.bind("pause_movement",false))
	Global.speed_changed.connect(change_speed)
	Global.exit_reached.connect(on_exit)
	%run_timer.timeout.connect(_tick)
	%run_timer.start()
	track = get_track_from_string()
	restart()
	Global.current_track = track

func get_track_from_string() -> Array[int]:
	var new_track:Array[int] = []
	for i in track_string:
		new_track.append(int(i))
	var buffer:Array[int]
	buffer.resize(120)
	new_track.append_array(buffer)
	return new_track

func get_string_from_track() -> String:
	var string:String = ""
	for i in track:
		string += str(i)
	return string

func on_exit() -> void:
	if not Global.reading_from_track:
		print(get_string_from_track())
func change_speed() -> void:
	%run_timer.stop()
	%run_timer.wait_time = Global.get_delay()
	if Global.speed:
		%run_timer.start()

var dead:bool = false
func _tick() -> void:
	if not Global.reading_from_track and Input.is_action_just_pressed("end_track_recording"):
		print(get_string_from_track())
	if %death_check.has_overlapping_bodies() and not just_tick:
		hide()
		dead = true
		Global.player_dead.emit()
	else:
		var left:bool
		var right:bool
		var jump:bool 
		if Global.reading_from_track:
			if tick < len(track):
				var inputs:int = track[tick]
				left = bool(inputs & LEFTKEY)
				right = bool(inputs & RIGHTKEY)
				jump = bool(inputs & JUMPKEY)
				tick += 1
		else:
			left = Input.is_action_pressed("left")
			right = Input.is_action_pressed("right")
			jump = Input.is_action_just_pressed("jump")
			var input_int:int = int(left)*LEFTKEY | int(right)*RIGHTKEY | int(jump)*JUMPKEY
			track.append(input_int)
		var delta:float = Global.get_delta()
		Global.velocity_values.append(velocity)
		if len(Global.velocity_values) > Global.values_averaged:
			Global.velocity_values.pop_front()
		run_tick(delta,left,right,jump)
		if not just_tick:
			Global.player_tick.emit(delta)

func run_tick(delta:float,left:bool,right:bool,jump:bool) -> void:
	var external_acceleration:bool = false
	if not pause_movement and not dead:
		var overspeed:bool = abs(velocity.x) > max_speed
		if not is_on_floor():
			velocity += get_gravity() * delta
		jump_buffer += delta
		cayote_time += delta
		if jump:
			jump_buffer = 0
		if is_on_floor():
			cayote_time = 0 
		
		
		# Handle jump.
		if jump_buffer < jump_buffer_time and cayote_time < cayote_buffer_time:
			cayote_time = cayote_buffer_time
			jump_buffer = jump_buffer_time
			velocity.x += jump_velocity.x * sign(velocity.x)
			velocity.y = -jump_velocity.y
		
		for check in %check.get_overlapping_areas():
			if check is GameplayObject:
				check.process_changes(self)
				external_acceleration = true

		var direction := int(right) - int(left)
		if direction:
			if not overspeed or sign(velocity.x) != direction:
				velocity.x += direction * acceleration * delta
			elif not is_on_floor():
				velocity.x += direction * air_overspeed_acceleration * delta
		elif not external_acceleration:
			velocity.x = move_toward(velocity.x, 0, acceleration*delta)
		if overspeed and is_on_floor():
			velocity.x = move_toward(velocity.x, max_speed * sign(velocity.x), max_speed_decay*delta)
		move_and_slide()

func _physics_process(delta: float) -> void:
	run_tick(delta,false,false,false)
