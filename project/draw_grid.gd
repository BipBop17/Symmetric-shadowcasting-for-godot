extends Node2D


@export var cell_size: int = 32
@export var grid_color: Color = Color(0.1, 0.1, 0.1, 0.3)
@export var half_extents: Vector2i = Vector2i(13, 9)

func _draw() -> void:
	for x in range(-half_extents.x, half_extents.x + 1):
		var px := x * cell_size
		draw_line(
			Vector2(px, -half_extents.y * cell_size),
			Vector2(px, half_extents.y * cell_size),
			grid_color
		)

	for y in range(-half_extents.y, half_extents.y + 1):
		var py := y * cell_size
		draw_line(
			Vector2(-half_extents.x * cell_size, py),
			Vector2(half_extents.x * cell_size, py),
			grid_color
		)
