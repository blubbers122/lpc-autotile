@tool
extends Resource
class_name WorldMapResource

## Dictionary storing terrain type for each tile position
## Format: Vector2i -> TerrainType (int)
@export var map: Dictionary[Vector2i, int] = {}

func _init() -> void:
	resource_path = ""  # Allow saving as part of scene

func get_terrain(pos: Vector2i) -> int:
	return map.get(pos, 0)  # Default to DIRT_TAN (0)

func set_terrain(pos: Vector2i, terrain_type: int) -> void:
	map[pos] = terrain_type
	emit_changed()  # Notify that the resource changed (for auto-save)

func has_terrain(pos: Vector2i) -> bool:
	return pos in map

func clear() -> void:
	map.clear()
	emit_changed()

func get_all_cells() -> Array[Vector2i]:
	return map.keys()

func get_terrain_count() -> int:
	return map.size()
