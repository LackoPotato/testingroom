extends Node
var speed:float = 1:
	set(s):
		speed = s
		speed_changed.emit()
signal speed_changed
signal rob_player_control()
signal return_player_control()
signal player_tick(delta:float)
signal restart
var fps:int = 60
var velocity_values:Array[Vector2]
var values_averaged:int = 5
var reading_from_track:bool = true
func get_delay() -> float:
	return 1./(Global.fps*Global.speed)
func get_delta() -> float:
	return 1./Global.fps
func get_average_velocity() -> Vector2:
	var t:Vector2 = Vector2.ZERO
	for v in velocity_values:
		t += v
	if t:
		return t/len(velocity_values)
	return t
