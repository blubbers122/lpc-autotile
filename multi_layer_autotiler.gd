@tool
class_name MultiLayerAutotiler extends Node2D

@export var world_map: WorldMapResource:
	set(value):
		world_map = value
		if world_map == null:
			for tilemap: TileMapLayer in display_tilemaps:
				tilemap.clear()
@export var terrain_set: TerrainSet
@export var display_tilemap1: TileMapLayer
@export var display_tilemap2: TileMapLayer
@export var display_tilemap3: TileMapLayer
@export var display_tilemap4: TileMapLayer
@onready var current_brush_name: Label = %CurrentBrushName

@export var brush_terrain: int = 0

const SOURCE_ID: int = 1

var display_tilemaps: Array[TileMapLayer]:
	get():
		return [
	display_tilemap1,
	display_tilemap2,
	display_tilemap3,
	display_tilemap4
]

var _terrain_data: Array[int] = [0, 0, 0, 0]
var _atlas_coords_data: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO]

const NEIGHBORS: Array[Vector2i] = [
	Vector2i.ZERO,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.ONE,
]


func _ready() -> void:
	current_brush_name.text = terrain_set.terrains[brush_terrain].name
	
	# Create or use existing WorldMapResource
	if world_map == null:
		world_map = WorldMapResource.new()
	
	# Store tilemaps as metadata for the LPC Autotiler plugin
	set_meta("display_tilemap1", display_tilemap1)
	set_meta("display_tilemap2", display_tilemap2)
	set_meta("display_tilemap3", display_tilemap3)
	set_meta("display_tilemap4", display_tilemap4)
	
	print("✓ World initialized with world_map resource")


func get_atlas_coords(terrain_type: int, bitmask: int) -> Vector2i:
	return terrain_set.terrains[terrain_type].atlas_chunk_offset * terrain_set.TERRAIN_TILE_CHUNK_DIMENSIONS + terrain_set.LOCAL_ATLAS_OFFSETS[bitmask]


func set_tile(cell: Vector2i, terrain_type: int) -> void:
	world_map.set_terrain(cell, int(terrain_type))
	update_display_tilemaps(cell)

func get_tile(cell: Vector2i) -> int:
	return world_map.get_terrain(cell)

func update_display_tilemaps(cell: Vector2i) -> void:
	for i: int in 4:
		var update_cell: Vector2i = cell + NEIGHBORS[i]
		update_display_tilemap(update_cell)

func get_autotile_bit(terrain_check: int, coords: Vector2i) -> int:
	var bit: int = 0
	var neighbor_terrain: int
	
	neighbor_terrain = get_tile(coords - NEIGHBORS[0])  # ZERO
	if neighbor_terrain == terrain_check:
		bit |= 1
	
	neighbor_terrain = get_tile(coords - NEIGHBORS[1])  # RIGHT
	if neighbor_terrain == terrain_check:
		bit |= 2
	
	neighbor_terrain = get_tile(coords - NEIGHBORS[2])  # DOWN
	if neighbor_terrain == terrain_check:
		bit |= 4
	
	neighbor_terrain = get_tile(coords - NEIGHBORS[3])  # ONE
	if neighbor_terrain == terrain_check:
		bit |= 8
	
	return bit

func update_display_tilemap(coords: Vector2i) -> void:

	var top_left_tile: int = get_tile(coords + Vector2i(-1,-1))
	var top_right_tile: int = get_tile(coords + Vector2i(0,-1))
	var bottom_left_tile: int = get_tile(coords + Vector2i(-1,0))
	var bottom_right_tile: int = get_tile(coords + Vector2i(0,0))

	for tilemap: TileMapLayer in display_tilemaps:
		tilemap.erase_cell(coords)

	_terrain_data[0] = bottom_right_tile
	_terrain_data[1] = bottom_left_tile
	_terrain_data[2] = top_right_tile
	_terrain_data[3] = top_left_tile
	
	_atlas_coords_data[0] = get_atlas_coords(bottom_right_tile, get_autotile_bit(bottom_right_tile, coords))
	_atlas_coords_data[1] = get_atlas_coords(bottom_left_tile, get_autotile_bit(bottom_left_tile, coords))
	_atlas_coords_data[2] = get_atlas_coords(top_right_tile, get_autotile_bit(top_right_tile, coords))
	_atlas_coords_data[3] = get_atlas_coords(top_left_tile, get_autotile_bit(top_left_tile, coords))
	
	# Sort terrains and atlas coords by terrain type
	for i: int in range(1, 4):
		var key_terrain: int = _terrain_data[i]
		var key_coords: Vector2i = _atlas_coords_data[i]
		var j: int = i - 1
		
		while j >= 0 and _terrain_data[j] > key_terrain:
			_terrain_data[j + 1] = _terrain_data[j]
			_atlas_coords_data[j + 1] = _atlas_coords_data[j]
			j -= 1
		
		_terrain_data[j + 1] = key_terrain
		_atlas_coords_data[j + 1] = key_coords
	
	# Draw tiles, but skip duplicates where both terrain type AND atlas coords are identical
	var layer_idx: int = 0
	for i: int in 4:
		if i > 0 and _terrain_data[i] == _terrain_data[i - 1] and _atlas_coords_data[i] == _atlas_coords_data[i - 1]:
			continue
		display_tilemaps[layer_idx].set_cell(coords, SOURCE_ID, _atlas_coords_data[i])
		layer_idx += 1

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var mouse_pos: Vector2i = get_global_mouse_position()
	var cell: Vector2i = display_tilemap1.local_to_map(mouse_pos)
	if Input.is_action_pressed("click"):
		print('click')
		set_tile(cell, brush_terrain)
	if Input.is_action_just_pressed("scroll_down"):
		brush_terrain = (brush_terrain + 1) % terrain_set.terrains.size()
		current_brush_name.text = terrain_set.terrains[brush_terrain].name
	elif Input.is_action_just_pressed("scroll_up"):
		brush_terrain = (brush_terrain - 1 + terrain_set.terrains.size()) % terrain_set.terrains.size()
		current_brush_name.text = terrain_set.terrains[brush_terrain].name
