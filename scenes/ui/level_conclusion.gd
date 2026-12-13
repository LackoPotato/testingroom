extends Control
signal skip_finish
@export var template_text:String = "Test Report------------------
Budget%023s
Time%025s

Awards-----------------------"
@export var empty:Color
@export var hit_before:Color
@export var hit:Color
@export var machine:AudioStream
@export var cheer:AudioStream
@export var drumroll:AudioStream
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	Global.exit_reached.connect(_on_exit)
	Global.change_level.connect(change_level)
	do_hide()

func change_level(_c:Global.Level) -> void:
	has_exited_before = false

func do_hide() -> void:
	%panel.position.y = -480
	Global.showing_results = false
	hide()

var has_exited_before:bool = false
func _on_exit() -> void:
	if Global.current_level.best_cost > Global.cost:
		Global.current_level.best_cost = Global.cost
	if Global.current_level.best_time > Global.current_track_index/float(Global.fps):
		Global.current_level.best_time = Global.current_track_index/float(Global.fps)
	do_hide()
	if not has_exited_before:
		%buttons.hide()
		%next.hide()
		var tween:Tween = get_tree().create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_IN_OUT)
		show()
		Global.showing_results = true
		%time.hide()
		%cost.hide()
		%play.stream = machine
		tween.tween_property(%panel,"position:y",0,1)
		%label.visible_ratio = 0
		%label.text = template_text % [
			Global.get_cost_string(),
			Global.get_time_string()
		]
		var subtween:Tween =get_tree().create_tween()
		subtween.tween_callback(%play.play)
		subtween.tween_property(%label,"visible_ratio",1,4)
		subtween.tween_callback(show_empty)
		subtween.tween_callback(play_drumroll)
		subtween.tween_interval(2)
		subtween.tween_callback(show_after)
		tween.tween_subtween(subtween)
		tween.finished.connect(skip_finish.emit)
		await (skip_finish)
		%buttons.show()
		if Global.current_level_index+1 < len(Global.level_info):
			%next.show()
		tween.custom_step(99)
		%play.stop()
		play_yay()

func play_drumroll() -> void:
	%play.stream = drumroll
	%play.play()

func play_yay() -> void:
	%play.stream = cheer
	%play.play()

func show_empty() -> void:
	%time.show()
	%cost.show()
	%time.modulate = hit_before if Global.current_level.has_hit_time_before() else empty
	%cost.modulate = hit_before if Global.current_level.has_hit_budget_before() else empty

func show_after() -> void:
	if (Global.current_track_index/float(Global.fps)) <= Global.current_level.budget_time:
		%time.modulate = hit
	if (Global.cost) <= Global.current_level.budget_cost:
		%cost.modulate = hit
	
func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		skip_finish.emit()


func _on_edit_pressed() -> void:
	do_hide()


func _on_menu_pressed() -> void:
	Global.return_to_menu.emit()
	do_hide()


func _on_next_pressed() -> void:
	Global.current_level_index += 1
	Global.current_level = Global.level_info[Global.current_level_index]
	do_hide()
