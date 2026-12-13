extends Control
@export var pages:Array[Control]
@export var level_scene:PackedScene
var empty:Color = Color("333333")
var hit:Color = Color("d3c200")
func hide_pages() -> void:
	for page in pages:
		page.hide()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	opened()
	Global.connect("change_level",change_level)
	Global.return_to_menu.connect(opened)

func change_level(_l) -> void:
	hide()

func opened() -> void:
	for child in %levelbar.get_children():
		child.queue_free()
	for info in Global.level_info:
		var level:Node = level_scene.instantiate()
		(level.get_node("%play") as Button).pressed.connect(Global.set.bind("current_level",(info)))
		(level.get_node("%title") as Label).text = info.title
		(level.get_node("%cost") as TextureRect).self_modulate = hit if info.has_hit_budget_before() else empty
		(level.get_node("%time") as TextureRect).self_modulate = hit if info.has_hit_time_before() else empty
		%levelbar.add_child(level)

func _on_close_pressed() -> void:
	hide_pages()


func _on_play_pressed() -> void:
	hide_pages()
	%levelselect.show()


func _on_settings_pressed() -> void:
	hide_pages()
	%settingspage.show()


func _on_credits_2_pressed() -> void:
	hide_pages()
	%credits.show()


func _on_sound_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Sound"),value)
	%sound.play()


func _on_music_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"),value)
	%music.play()
