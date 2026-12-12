extends CharacterBody2D
@export_category("Recording")
@export var track:Array[int]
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
var tick:int = 0
var pause_movement:bool = false:
	set(s):
		pause_movement = s
		change_speed()

const LEFTKEY:int = 0b100
const RIGHTKEY:int = 0b010
const JUMPKEY:int = 0b001
@onready var initial_position:Vector2 = global_position
func restart() -> void:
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
	Global.restart.connect(restart)
	%run_timer.wait_time = 1./Global.fps
	Global.rob_player_control.connect(set.bind("pause_movement",true))
	Global.return_player_control.connect(set.bind("pause_movement",false))
	Global.speed_changed.connect(change_speed)
	track = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 5, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

	%run_timer.timeout.connect(_tick)
	%run_timer.start()

func change_speed() -> void:
	%run_timer.stop()
	%run_timer.wait_time = Global.get_delay()
	if Global.speed:
		%run_timer.start()

var dead:bool = false
func _tick() -> void:
	if Input.is_action_just_pressed("end_track_recording"):
		print(track)
	if %death_check.has_overlapping_bodies():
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
		Global.player_tick.emit(delta)

func run_tick(delta:float,left:bool,right:bool,jump:bool) -> void:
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

		var direction := int(right) - int(left)
		if direction:
			if not overspeed or sign(velocity.x) != direction:
				velocity.x += direction * acceleration * delta
			elif not is_on_floor():
				velocity.x += direction * air_overspeed_acceleration * delta
		else:
			velocity.x = move_toward(velocity.x, 0, acceleration*delta)
		if overspeed and is_on_floor():
			velocity.x = move_toward(velocity.x, max_speed * sign(velocity.x), max_speed_decay*delta)
		move_and_slide()
