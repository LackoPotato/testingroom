@tool
extends GameplayObject
class_name GameplayFan
@export var force:float = 10

# Called when the node enters the scene tree for the first time.
func process_changes(player:CharacterBody2D) -> void:
	var change:float = (force * (-1 if flipped else 1))
	player.velocity.x += change
	print(change)

func _restart() -> void:
	pass
