@tool
extends GameplayObject
class_name GameplaySpring
@export var strength:float = 500
@export var shut_up:bool = false
func process_changes(player:CharacterBody2D):
	if not animated.is_playing():
		if not shut_up:
			%audio.play()
		player.velocity.y = -strength
		animated.play()

func _restart() -> void:
	pass
