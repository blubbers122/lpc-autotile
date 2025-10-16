@tool
extends Resource
class_name WorldMapResource

@export var map: Dictionary[Vector2i, int] = {}

var bounds: Rect2i = Rect2i()

func _init() -> void:
	resource_path = "" 

func get_terrain(pos: Vector2i) -> int:
	return map.get(pos, 0)

func set_terrain(pos: Vector2i, terrain_type: int) -> void:
	var was_set = pos in map
	var is_being_cleared = terrain_type == 0
	
	if is_being_cleared and was_set:
		map.erase(pos)
	else:
		map[pos] = terrain_type
	
	_update_bounds()
	emit_changed()

func has_terrain(pos: Vector2i) -> bool:
	return pos in map

func clear() -> void:
	map.clear()
	bounds = Rect2i()
	emit_changed()

func get_all_cells() -> Array[Vector2i]:
	return map.keys()

func get_terrain_count() -> int:
	return map.size()

func get_bounds() -> Rect2i:
	return bounds

func is_within_bounds(pos: Vector2i) -> bool:
	if bounds.size == Vector2i.ZERO:
		return true
	return bounds.has_point(pos)

func _update_bounds() -> void:
	if map.is_empty():
		bounds = Rect2i()
		return
	
	var cells = map.keys()
	var min_x = cells[0].x
	var max_x = cells[0].x
	var min_y = cells[0].y
	var max_y = cells[0].y
	
	for cell in cells:
		min_x = mini(min_x, cell.x)
		max_x = maxi(max_x, cell.x)
		min_y = mini(min_y, cell.y)
		max_y = maxi(max_y, cell.y)
	
	bounds = Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)
