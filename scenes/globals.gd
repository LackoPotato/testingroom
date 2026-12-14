extends Node
var speed:float = 1:
	set(s):
		speed = s
		speed_changed.emit()
signal speed_changed
@warning_ignore("unused_signal")
signal rob_player_control()
@warning_ignore("unused_signal")
signal return_player_control()
@warning_ignore("unused_signal")
signal player_tick(delta:float)
@warning_ignore("unused_signal")
signal restart
@warning_ignore("unused_signal")
signal player_dead
@warning_ignore("unused_signal")
signal exit_reached
@warning_ignore("unused_signal")
signal return_to_menu

var fps:int = 60
var velocity_values:Array[Vector2]
var values_averaged:int = 5
var reading_from_track:bool = true
var object_path_color:Color = Color("ffff00")
var player_path_color:Color = Color.WHITE

signal update_cost()
var cost:float:
	set(c):
		cost = c
		update_cost.emit()

enum DRAWSTATES{NONE,DRAW,ERASE}

var current_track:Array[int]:
	set(c):
		current_track = c
		track_changed.emit()
signal track_changed
const LEFTKEY:int = 0b100
const RIGHTKEY:int = 0b010
const JUMPKEY:int = 0b001
var current_track_index:int:
	set(i):
		current_track_index = i 
		track_index_changed.emit()
signal track_index_changed

var draw_state:DRAWSTATES:
	set(d):
		draw_state = d
		draw_state_changed.emit()
signal draw_state_changed

func get_delay() -> float:
	return 1./(Global.fps*Global.speed)
func get_delta() -> float:
	return 1./float(Global.fps)
func get_average_velocity() -> Vector2:
	var t:Vector2 = Vector2.ZERO
	for v in velocity_values:
		t += v
	if t:
		return t/len(velocity_values)
	return t

var item_info:Dictionary[String,Item] = {
	"tile":Item.new("Tile","Basic Tile",1,null,null, 1,Vector2i.ZERO,false,true,Vector2i(1,1)),
	"platform":Item.new("Platform","One-way platform",2,null,null,1,Vector2i.ZERO,false,true,Vector2i(3,1)),
	"spike":Item.new("Spikes","Owie",0,null,null,1,Vector2i.ZERO,false,true,Vector2i(3,0)),
	"bow":Item.new("Bow","Slings you in a direction",4,preload("res://GameplayObjects/bow.tscn"),preload("res://textures/objects/bow.tres"),4,Vector2i(8*4 ,0),true),
	"fan":Item.new("Fan","Accelerates you in a direction",4,preload("res://GameplayObjects/fan.tscn"),preload("res://textures/objects/fan.tres"),4,Vector2i(33 ,0),true),
	"spring":Item.new("Spring","Bouncy",3,preload("res://GameplayObjects/spring.tscn"),preload("res://textures/objects/spring.tres"),4),
	"saw":Item.new("Saw","Owie",0,preload("res://GameplayObjects/saw.tscn"),preload("res://textures/objects/saw.tres"),4)
}
var current_level:Level:
	set(c):
		current_level = c
		change_level.emit(c)
signal change_level(level:Level)
var level_info:Array[Level] = [
	Level.new("Level 0 - Tutorial",preload("res://scenes/levels/level.tscn"),4.33,8),
	Level.new("Level 1 - Crossing",preload("res://scenes/levels/level05.tscn"),1.83,3),
	Level.new("Level 2 - Saws",preload("res://scenes/levels/level2.tscn"),2.03,8),
	Level.new("Level 3 - Crossing (again)",preload("res://scenes/levels/level1.tscn"),2.03,5),
	Level.new("Level 4 - Falling",preload("res://scenes/levels/level3.tscn"),4.10,8),
]
var current_level_index:int

class Item:
	var name:String
	var description:String
	var cost:float
	var directional:bool
	var is_tile:bool
	var atlas_id:Vector2i
	var scene:PackedScene
	var texture:SpriteFrames
	var texture_scale:float
	var texture_offset:Vector2i
	@warning_ignore("shadowed_variable")
	func _init(name:String,description:String,cost:float,scene:PackedScene,texture:SpriteFrames, texture_scale:float = 1,offset:Vector2 = Vector2.ZERO, directional:bool = false,is_tile:bool = false, atlas_id:Vector2i = Vector2i.ZERO) -> void:
		self.name = name
		self.description = description
		self.cost = cost
		self.directional = directional
		self.is_tile = is_tile
		self.atlas_id = atlas_id
		self.scene = scene
		self.texture_scale = texture_scale
		self.texture =texture
		self.texture_offset =offset

class Level:
	var scene:PackedScene
	var budget_time:float
	var budget_cost:float
	var best_cost:float = 99999
	var best_time:float = 99999:
		set(t):
			best_time = floorf(100*t)/100
	var title:String
	@warning_ignore("shadowed_variable")
	func _init(title:String,scene:PackedScene,budget_time:float,budget_cost:float) -> void:
		self.scene = scene
		self.title = title
		self.budget_time = budget_time
		self.budget_cost = budget_cost
	func has_hit_budget_before() -> bool:
		return best_cost <= budget_cost
	func has_hit_time_before() -> bool:
		return best_time <= budget_time

var selected_item:Item
var selected_flipped:bool
var spent:float = 0
var showing_results:bool = false
func get_cost_string() -> String:
	if Global.current_level:
		return "%1.2f/%1.2f" % [(Global.cost),Global.current_level.budget_cost]
	return ""
func get_time_string() -> String:
	if Global.current_level:
		return ("%1.2f/%1.2f" %[(Global.current_track_index/float(Global.fps)),Global.current_level.budget_time])
	return ""
