@tool
extends GameplayObject
class_name GameplayBow
@export var strength:float = 2000
var stopped:bool = false
var cancel:bool = false
@export var shut_up:bool = false

func process_changes(player:CharacterBody2D):
	if not stopped:
		cancel = false
		stopped = true
		animated.play()
		Global.rob_player_control.emit()
		await animated.animation_finished
		if not cancel:
			if not shut_up:
				%play.play()
			if sign(player.velocity.x) == int(flipped):
				player.velocity.x += -strength if flipped else strength
			else:
				player.velocity.x = -strength if flipped else strength
			Global.return_player_control.emit()
		animated.frame = 0
		cancel = false

func _restart() -> void:
	cancel = true


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		stopped = false
