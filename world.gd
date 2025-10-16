@tool
extends Node2D

var world_map: Dictionary[Vector2i, TerrainType] = {}
@export var display_tilemap1: TileMapLayer
@export var display_tilemap2: TileMapLayer
@export var display_tilemap3: TileMapLayer
@export var display_tilemap4: TileMapLayer
@onready var current_brush_name: Label = %CurrentBrushName

@export var paint_mode: bool = false

@export var brush_terrain: TerrainType = TerrainType.DIRT_TAN

const SOURCE_ID: int = 1

var display_tilemaps: Array[TileMapLayer]:
	get():
		return [
	display_tilemap1,
	display_tilemap2,
	display_tilemap3,
	display_tilemap4
]

const TERRAIN_NAMES: Array[String] = [
	"Dirt_Tan",
	"Dirt_Brown",
	"Dirt_Dark",
	"Rock_White",
	"Rock_Gray",
	"Rock_Dark",
	"Rock_Black",
	"Hole_Brown",
	"Hole_Black",
	"Mud_Brown",
	"Grass",
	"Grass_Light",
	"Grass_Dark",
	"Grass_Dead",
	"Soil",
	"Sand",
	"Snow_1",
	"Snow_2",
	"Gravel_1",
	"Dirt_Roots",
	"Water_Shallows_Dirt",
	"Water",
	"Water_Deep",
	"Water_Purple",
	"Water_Green",
	"Lava",
	"Water_Shallows_Sand",
	"Ice",
	"Ice_Melting",
	"Earth_Cracked",
	"Stone_White",
	"Stone_Tan",
	"Mudstone_Gray",
	"Mudstone_Brown",
]

enum TerrainType {
	DIRT_TAN,
	DIRT_BROWN,
	DIRT_DARK,
	ROCK_WHITE,
	ROCK_GRAY,
	ROCK_DARK,
	ROCK_BLACK,
	HOLE_BROWN,
	HOLE_BLACK,
	MUD_BROWN,
	GRASS,
	GRASS_LIGHT,
	GRASS_DARK,
	GRASS_DEAD,
	SOIL,
	SAND,
	SNOW_1,
	SNOW_2,
	GRAVEL_1,
	DIRT_ROOTS,
	WATER_SHALLOWS_DIRT,
	WATER,
	WATER_DEEP,
	WATER_PURPLE,
	WATER_GREEN,
	LAVA,
	WATER_SHALLOWS_SAND,
	ICE,
	ICE_MELTING,
	EARTH_CRACKED,
	STONE_WHITE,
	STONE_TAN,
	MUDSTONE_GRAY,
	MUDSTONE_BROWN,
}

var _terrain_data: Array[int] = [0, 0, 0, 0]
var _atlas_coords_data: Array[Vector2i] = [Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO]

const NEIGHBORS: Array[Vector2i] = [
	Vector2i.ZERO,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.ONE,
]

const ATLAS_DIMENSIONS: Vector2i = Vector2i(32, 64)
const TERRAIN_TILE_CHUNK_DIMENSIONS: Vector2i = Vector2i(3, 7)
const TERRAIN_TO_TILE_INDEX: Dictionary[TerrainType, int] = {
	TerrainType.DIRT_TAN: 97,
	TerrainType.DIRT_BROWN: 100,
	TerrainType.DIRT_DARK: 103,
	TerrainType.ROCK_WHITE: 106,
	TerrainType.ROCK_GRAY: 109,
	TerrainType.ROCK_DARK: 112,
	TerrainType.ROCK_BLACK: 115,
	TerrainType.HOLE_BROWN: 118,
	TerrainType.HOLE_BLACK: 121,
	TerrainType.MUD_BROWN: 124,
	TerrainType.GRASS: 321,
	TerrainType.GRASS_LIGHT: 324,
	TerrainType.GRASS_DARK: 327,
	TerrainType.GRASS_DEAD: 330,
	TerrainType.SOIL: 333,
	TerrainType.SAND: 336,
	TerrainType.SNOW_1: 339,
	TerrainType.SNOW_2: 342,
	TerrainType.GRAVEL_1: 345,
	TerrainType.DIRT_ROOTS: 348,
	TerrainType.WATER_SHALLOWS_DIRT: 545,
	TerrainType.WATER: 548,
	TerrainType.WATER_DEEP: 551,
	TerrainType.WATER_PURPLE: 554,
	TerrainType.WATER_GREEN: 557,
	TerrainType.LAVA: 560,
	TerrainType.WATER_SHALLOWS_SAND: 837,
	TerrainType.ICE: 838,
	TerrainType.ICE_MELTING: 841,
	TerrainType.EARTH_CRACKED: 784,
	TerrainType.STONE_WHITE: 787,
	TerrainType.STONE_TAN: 790,
	TerrainType.MUDSTONE_GRAY: 793,
	TerrainType.MUDSTONE_BROWN: 796,
}
# TL,TR,BL,BR
const LOCAL_ATLAS_OFFSETS: Array[Vector2i] = [
	Vector2i(0,5), # 0000 - use center tile for isolated terrain
	Vector2i(0,2), # 0001
	Vector2i(2,2), # 0010
	Vector2i(1,2), # 0011
	Vector2i(0,4), # 0100
	Vector2i(0,3), # 0101
	Vector2i(0,6), # 0110
	Vector2i(2,1), # 0111
	Vector2i(2,4), # 1000
	Vector2i(1,6), # 1001
	Vector2i(2,3), # 1010
	Vector2i(1,1), # 1011
	Vector2i(1,4), # 1100
	Vector2i(2,0), # 1101
	Vector2i(1,0), # 1110
	Vector2i(1,3), # 1111
]


func _ready() -> void:
	current_brush_name.text = TERRAIN_NAMES[brush_terrain]
	for x: int in range(-20, 20):
		for y: int in range(-20, 20):
			set_tile(Vector2i(x, y), TerrainType.DIRT_TAN)

func get_atlas_coords(terrain_type: TerrainType, bitmask: int) -> Vector2i:
	var atlas_coords: Vector2i = id_to_atlas_coords(TERRAIN_TO_TILE_INDEX[terrain_type])
	var terrain_chunk_coords: Vector2i = atlas_coords / TERRAIN_TILE_CHUNK_DIMENSIONS
	atlas_coords = terrain_chunk_coords * TERRAIN_TILE_CHUNK_DIMENSIONS
	atlas_coords += LOCAL_ATLAS_OFFSETS[bitmask]
	return atlas_coords

func id_to_atlas_coords(id: int) -> Vector2i:
	var x: int = id % ATLAS_DIMENSIONS.x
	var y: int = floori(id / float(ATLAS_DIMENSIONS.x))
	return Vector2i(x, y)

func set_tile(cell: Vector2i, terrain_type: TerrainType) -> void:
	world_map[cell] = terrain_type
	update_display_tilemaps(cell)

func get_tile(cell: Vector2i) -> TerrainType:
	return world_map[cell] if world_map.has(cell) else TerrainType.DIRT_TAN

func update_display_tilemaps(cell: Vector2i) -> void:
	for i: int in 4:
		var update_cell: Vector2i = cell + NEIGHBORS[i]
		update_display_tilemap(update_cell)

func get_autotile_bit(terrain_check: TerrainType, coords: Vector2i) -> int:
	var bit: int = 0
	var neighbor_terrain: TerrainType
	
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

	var top_left_tile: TerrainType = get_tile(coords + Vector2i(-1,-1))
	var top_right_tile: TerrainType = get_tile(coords + Vector2i(0,-1))
	var bottom_left_tile: TerrainType = get_tile(coords + Vector2i(-1,0))
	var bottom_right_tile: TerrainType = get_tile(coords + Vector2i(0,0))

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

func _is_mouse_in_editor_viewport() -> bool:
	if not Engine.is_editor_hint():
		return true  # In game mode, always allow

	# Get the viewport and check if mouse is within reasonable viewport bounds
	var viewport = get_viewport()
	if viewport == null:
		return false

	# Get mouse position relative to the viewport (0,0 is top-left of viewport)
	var mouse_pos = viewport.get_mouse_position()
	
	var editor_camera: Camera2D = EditorInterface.get_editor_viewport_2d().get_camera_2d()
	#var viewport2d = EditorInterface.get_editor_viewport_2d().global_canvas_transform.origin
	if editor_camera:
		
		print(editor_camera.global_position)

	var viewport_size = viewport.get_size()
	print(viewport_size, mouse_pos)

	var viewport_rect = viewport.get_visible_rect()

	return viewport_rect.has_point(mouse_pos)

	

func _process(_delta: float) -> void:
	if not paint_mode or not Engine.is_editor_hint() or not _is_mouse_in_editor_viewport():
		return
	var mouse_pos: Vector2i = get_global_mouse_position()
	var cell: Vector2i = display_tilemap1.local_to_map(mouse_pos)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		print('click')
		set_tile(cell, brush_terrain)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_WHEEL_DOWN):
		brush_terrain = (brush_terrain + 1) % TERRAIN_NAMES.size()
		current_brush_name.text = TERRAIN_NAMES[brush_terrain]
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_WHEEL_UP):
		brush_terrain = (brush_terrain - 1 + TERRAIN_NAMES.size()) % TERRAIN_NAMES.size()
		current_brush_name.text = TERRAIN_NAMES[brush_terrain]
