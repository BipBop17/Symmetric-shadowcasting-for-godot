extends Node

@onready var tilemap = %Map
@onready var fogmap = %Fog
var map_visibility_mask:PackedInt32Array
var map_width:int
var tiles:Array[Vector2i]
var map_rect:Rect2i

var vision_range:float = 10

var diagonals_block:bool = true
var cpp:bool = true

var current_tile:Vector2i
func _ready() -> void:
	tiles = tilemap.get_used_cells()
	map_rect = tilemap.get_used_rect()
	map_width = map_rect.size.x
	diagonals_block = %Diagonals.button_pressed
	vision_range = %VisionRange.value
	cpp = %Cpp.button_pressed
	
	%VisionRange.value_changed.connect(func(val): vision_range = val)
	%Cpp.toggled.connect(func(val): cpp = val)
	%Diagonals.toggled.connect(func(val): diagonals_block = val)
	
	
	_make_map_visibility_mask()
	
	current_tile = tilemap.local_to_map(tilemap.get_local_mouse_position())
	_recalc_vision()
	
	
	
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		var coord:Vector2i = tilemap.local_to_map(tilemap.get_local_mouse_position())
		if !map_rect.has_point(coord):
			return
		if tilemap.get_cell_source_id(coord) == 1:
			tilemap.set_cell(coord,0,Vector2i.ZERO)
		else:
			tilemap.set_cell(coord,1,Vector2i.ZERO)
		_change_tile_in_map_visibility_mask(coord)
	if event is InputEventMouseMotion:
		if current_tile != tilemap.local_to_map(tilemap.get_local_mouse_position()):
			current_tile = tilemap.local_to_map(tilemap.get_local_mouse_position())
			%Player.position = (tilemap.get_local_mouse_position() - Vector2(16,16)).snapped(Vector2(32,32)) - Vector2(4,4)
			_recalc_vision()
	if event.is_action_pressed("Diagonals"):
		%Diagonals.button_pressed = !%Diagonals.button_pressed
		_recalc_vision()
	if event.is_action_pressed("increase_range"):
		%VisionRange.value = %VisionRange.value + 1
		_recalc_vision()
	if event.is_action_pressed("decrease_range"):
		%VisionRange.value = %VisionRange.value - 1
		_recalc_vision()
	if event.is_action_pressed("swap_cpp"):
		%Cpp.button_pressed = !%Cpp.button_pressed
		_recalc_vision()

	
func _make_map_visibility_mask():
	map_visibility_mask.resize(tiles.size())
	for tile:Vector2i in tiles:
		
		var blocking_view:bool = tilemap.get_cell_tile_data(tile).get_custom_data("blocking_view")
		tile = tile - map_rect.position
		map_visibility_mask[tile.x + tile.y*map_width] = int(blocking_view)

func _change_tile_in_map_visibility_mask(tile:Vector2i):
	
	var blocking_view:bool = tilemap.get_cell_tile_data(tile).get_custom_data("blocking_view")
	tile = tile - map_rect.position
	map_visibility_mask[tile.x + tile.y*map_width] = int(blocking_view)


func _recalc_vision():
	var mouse_to_mask:Vector2i = current_tile - map_rect.position
	var visible:PackedInt32Array
	var t = Time.get_ticks_usec() 
	if cpp:
		visible = SymmetricShadowcasting.get_visible_tiles(mouse_to_mask,map_width,map_visibility_mask,vision_range,diagonals_block)
		print("Time cpp msec: %f"% ((Time.get_ticks_usec()-t)/1000.))
	else:
		visible = LoS.get_visible_tiles(current_tile - map_rect.position,map_width,map_visibility_mask,vision_range,diagonals_block)
		print("Time gdscript msec: %f"% ((Time.get_ticks_usec()-t)/1000.))
	for tile:Vector2i in tiles:
		fogmap.set_cell(tile,0,Vector2i.ZERO)
	for i in range(visible.size()):
		#print(i)
		var coord:Vector2i = Vector2i(i%map_width,i/map_width) + map_rect.position
		if visible[i] == 1:
			fogmap.set_cell(coord)
	fogmap.set_cell(current_tile)
	
