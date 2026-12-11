@tool
extends GameplayObject
class_name GameplaySpring
@export var strength:float = 500

func process_changes(player:CharacterBody2D):
	if not animated.is_playing():
		player.velocity.y = -strength
		animated.play()

func _restart() -> void:
	pass
