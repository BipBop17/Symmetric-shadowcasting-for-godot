extends RefCounted
class_name LoS
## algorithm taken from https://www.albertford.com/shadowcasting/
enum quads {NORTH, EAST, SOUTH, WEST}

const BLOCK_SIGHT := 1 << 0

static func get_visible_tiles(start_tile:Vector2i, map_width:int, map_flags_array:PackedInt32Array, max_dist: float=100, diag_block = true) -> PackedInt32Array:
	var visible_tiles_mask:= PackedInt32Array()
	visible_tiles_mask.resize(map_flags_array.size())
	for quad in range(4):
		scan_iterative(quad,start_tile,map_width, map_flags_array, visible_tiles_mask,max_dist,diag_block)
	return visible_tiles_mask
	
static func scan_iterative(quad:int, start_tile:Vector2i,map_width:int, map_flags_array:PackedInt32Array, visible_tiles_mask:PackedInt32Array, max_dist: float=100, diag_block = true)->PackedInt32Array:
	var depths: PackedInt32Array = PackedInt32Array([1])
	var starts: PackedFloat32Array = PackedFloat32Array([-1.0])
	var ends: PackedFloat32Array = PackedFloat32Array([1.0])
	var max_dist_sq:float = max_dist * max_dist
	var map_height: int = map_flags_array.size()/map_width
	while depths.size() > 0:
		var depth: int = depths[depths.size() - 1]
		var start_slope: float = starts[starts.size() - 1]
		var end_slope: float = ends[ends.size() - 1]
		depths.remove_at(depths.size() - 1)
		starts.remove_at(starts.size() - 1)
		ends.remove_at(ends.size() - 1)
		# Две (казалось бы всегда противоположные) переменные нужны,
		# чтобы при первом прогоне, они обе были отрицательными
		var prev_visible: bool = false 
		var prev_blocked: bool = false 

		var min_col: int = floori(depth * start_slope + 0.5)
		var max_col: int = ceili(depth * end_slope - 0.5)

		for col in range(min_col, max_col + 1):
			var dir_x: int
			var dir_y: int
			match quad:
				quads.NORTH: dir_x = col;  dir_y = -depth
				quads.SOUTH: dir_x = col;  dir_y =  depth
				quads.EAST:  dir_x = depth; dir_y =  col
				quads.WEST:  dir_x = -depth; dir_y = col
			var real_x: int = start_tile.x + dir_x
			var real_y: int = start_tile.y + dir_y
			
			var in_bounds: bool = real_x >= 0 and real_x < map_width and real_y >= 0 and real_y < map_height
			var in_range: bool = (dir_x * dir_x + dir_y * dir_y) <= max_dist_sq
			var blocked: bool
			var index_in_mask: int = real_y * map_width + real_x
			if in_bounds:
				blocked = (map_flags_array[index_in_mask] & BLOCK_SIGHT) != 0
			else:
				blocked = true
			var visible: bool = (not blocked) and in_range

			# Диагональная проверка, чтобы нельзя было смотреть через угол двух диагональных стен
			var diag_blocked: bool = false
			if (diag_block and visible):
				var sx: int = signi(start_tile.x-real_x) 
				var sy: int = signi(start_tile.y-real_y)
				if sx != 0 and sy != 0:
					var idx_a: int = (real_y + sy) * map_width + real_x
					var idx_b: int = real_y * map_width + (real_x + sx)
					var ax: int = real_x
					var ay: int = real_y + sy
					var bx: int = real_x + sx
					var by: int = real_y

					var a_ok: bool = ax >= 0 and ax < map_width and ay >= 0 and ay < map_height
					var b_ok: bool = bx >= 0 and bx < map_width and by >= 0 and by < map_height
					
					var a: bool = a_ok and (map_flags_array[idx_a] & BLOCK_SIGHT) == 0
					var b: bool = b_ok and(map_flags_array[idx_b] & BLOCK_SIGHT) == 0
					visible = a or b
					diag_blocked = not visible

			if in_bounds and in_range and !diag_blocked and (!visible or (col >= depth * start_slope and col <= depth * end_slope)):
				# "!visible and" condition is needed to expand vision on the walls.  
				visible_tiles_mask[index_in_mask] = 1

			if prev_blocked and visible:
				start_slope = (2.0 * col - 1.0) / (2.0 * depth)
			if prev_visible and !visible:
				# новая ветка
				depths.append(depth + 1)
				starts.append(start_slope)
				ends.append((2.0 * col - 1.0) / (2.0 * depth))
			prev_visible = visible
			prev_blocked = !visible

		if prev_visible:
			depths.append(depth + 1)
			starts.append(start_slope)
			ends.append(end_slope)

	return visible_tiles_mask
