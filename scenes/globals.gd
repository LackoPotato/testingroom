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
var fps:int = 60
var velocity_values:Array[Vector2]
var values_averaged:int = 5
var reading_from_track:bool = true
var object_path_color:Color = Color("ffff00")
var player_path_color:Color = Color.WHITE
signal update_cost(cost:float)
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
	return 1./Global.fps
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
	"bow":Item.new("Bow","Slings you in a direction",10,preload("res://GameplayObjects/bow.tscn"),preload("res://textures/objects/bow.tres"),4,Vector2i(8*4 ,0),true),
	"spring":Item.new("Spring","Bouncy",5,preload("res://GameplayObjects/spring.tscn"),preload("res://textures/objects/spring.tres"),4)
}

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

var selected_item:Item
var selected_flipped:bool
var spent:float = 0
