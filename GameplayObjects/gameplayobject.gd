@tool
@abstract
extends Area2D
class_name GameplayObject
var animated:AnimatedSprite2D 
@export var animation:SpriteFrames:
	set(a):
		animation = a
		if animated:
			animated.sprite_frames = a
@export var flipped:bool = false:
	set(f):
		flipped = f
		scale.x = -scale.x
@export var play_animation:bool:
	set(_a):
		if animated:
			animated.play()
@export var root:Node = self
var cost:float

@abstract func process_changes(player:CharacterBody2D) -> void
@abstract func _restart() -> void
func _ready() -> void:
	animated = AnimatedSprite2D.new()
	animated.sprite_frames = animation
	scale.x = abs(scale.x) * (-1 if flipped else 1)
	if not Engine.is_editor_hint():
		Global.speed_changed.connect(_update_speed)
		Global.restart.connect(_restart)
	add_child(animated)

func _update_speed() -> void:
	animated.speed_scale = Global.speed
