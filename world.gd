extends Node2D


@export var world_tilemap: TileMapLayer
@export var display_tilemap1: TileMapLayer
@export var display_tilemap2: TileMapLayer
@export var display_tilemap3: TileMapLayer
@export var display_tilemap4: TileMapLayer

const SOURCE_ID: int = 1

var display_tilemaps: Array[TileMapLayer] = [
	display_tilemap1,
	display_tilemap2,
	display_tilemap3,
	display_tilemap4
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

const NEIGHBORS: Array[Vector2i] = [
	Vector2i.ZERO,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.ONE,
]

const ATLAS_DIMENSIONS: Vector2i = Vector2i(32, 64)
const TERRAIN_TILE_CHUNK_DIMENSIONS: Vector2i = Vector2i(3, 7)
const TERRAINS_PER_ROW: int = floori(ATLAS_DIMENSIONS.x / float(TERRAIN_TILE_CHUNK_DIMENSIONS.x))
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
	#Vector2i(1,0), # 1110
	#Vector2i(2,0), # 1101
	#Vector2i(1,1), # 1011
	#Vector2i(2,1), # 0111
#
	#Vector2i(0,2), # 0001
	#Vector2i(1,2), # 0011
	#Vector2i(2,2), # 0010
	#Vector2i(0,3), # 0101
	#Vector2i(1,3), # 1111
	#Vector2i(2,3), # 1010
	#Vector2i(0,4), # 0100
	#Vector2i(1,4), # 1100
	#Vector2i(2,4), # 1000
#
	#Vector2i(0,6), # 0110
	#Vector2i(1,6), # 1001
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

# index with terrain type then with bitmask of presence in corners
# var atlas_coords = TERRAIN_ATLAS_COORDS[terrain_id][bitmask]
#var TERRAIN_ATLAS_COORDS: Dictionary[int, Vector2i] = {
	#
#}
#

func _ready() -> void:
	for x: int in range(-20, 20):
		for y: int in range(-20, 20):
			set_tile(Vector2i(x, y), TerrainType.DIRT_TAN)

func get_atlas_coords(terrain_type: TerrainType, bitmask: int) -> Vector2i:
	var atlas_coords: Vector2i = id_to_atlas_coords(TERRAIN_TO_TILE_INDEX[terrain_type])
	#print('base atlas', atlas_coords)
	var terrain_chunk_coords: Vector2i = atlas_coords / TERRAIN_TILE_CHUNK_DIMENSIONS
	#print('terrain_chunk_coords', terrain_chunk_coords)
	#top left of terrain chunk in atlas
	atlas_coords = terrain_chunk_coords * TERRAIN_TILE_CHUNK_DIMENSIONS
	#print("top left of terrain chunk", atlas_coords)
	atlas_coords += LOCAL_ATLAS_OFFSETS[bitmask]
	#print('atlas coords', atlas_coords)
	return atlas_coords

func id_to_atlas_coords(id: int) -> Vector2i:
	var x: int = id % ATLAS_DIMENSIONS.x
	var y: int = floori(id / float(ATLAS_DIMENSIONS.x))
	return Vector2i(x, y)

func set_tile(cell: Vector2i, terrain_type: TerrainType) -> void:
	world_tilemap.set_cell(cell, SOURCE_ID, id_to_atlas_coords(TERRAIN_TO_TILE_INDEX[terrain_type]))
	update_display_tilemaps(cell)

func get_tile(cell: Vector2i) -> TerrainType:
	var atlas_coords: Vector2i = world_tilemap.get_cell_atlas_coords(cell)
	var terrain_chunk_coords: Vector2i = atlas_coords / TERRAIN_TILE_CHUNK_DIMENSIONS
	
	var id: int = terrain_chunk_coords.y * TERRAINS_PER_ROW + terrain_chunk_coords.x
	#print('tile is ', id)
	return id as TerrainType

func update_display_tilemaps(cell: Vector2i) -> void:
	for i: int in NEIGHBORS.size():
		var new_cell: Vector2i = cell + NEIGHBORS[i];
		update_display_tilemap(new_cell)
			

func get_autotile_bit(terrain_check: TerrainType, coords: Vector2i) -> int:
	var bits: PackedInt32Array = [0,0,0,0]
	
	for i: int in bits.size():
		if get_tile(coords - NEIGHBORS[i]) == terrain_check:
			bits[i] = 1
	#tl,tr,bl,br
	return bits[0] + bits[1] * 2 + bits[2] * 4 + bits[3] * 8

func update_display_tilemap(coords: Vector2i) -> void:
	print("update display tilemap", coords)
	# // get 4 world tile neighbours
	var top_left_coords: Vector2i = coords + Vector2i(-1,-1)
	var top_right_coords: Vector2i = coords + Vector2i(0,-1)
	var bottom_left_coords: Vector2i = coords + Vector2i(-1,0)
	var bottom_right_coords: Vector2i = coords + Vector2i(0,0)
	
	
	var top_left_terrain: int = get_tile(top_left_coords);
	var top_right_terrain: int = get_tile(top_right_coords);
	var bottom_left_terrain: int = get_tile(bottom_left_coords);
	var bottom_right_terrain: int = get_tile(bottom_right_coords);

	display_tilemap1.erase_cell(coords)
	display_tilemap2.erase_cell(coords)
	display_tilemap3.erase_cell(coords)
	display_tilemap4.erase_cell(coords)

	var br_bitmask: int = get_autotile_bit(bottom_right_terrain, coords)
	
	var br_coords: Vector2i = get_atlas_coords(bottom_right_terrain, br_bitmask)
	
	var bl_bitmask: int = get_autotile_bit(bottom_left_terrain, coords)
	
	var bl_coords: Vector2i = get_atlas_coords(bottom_left_terrain, bl_bitmask)

	var tr_bitmask: int = get_autotile_bit(top_right_terrain, coords)
	
	var tr_coords: Vector2i = get_atlas_coords(top_right_terrain, tr_bitmask)

	var tl_bitmask: int = get_autotile_bit(top_left_terrain, coords)
	
	print("tl terrain", top_left_terrain, 'tl bitmask', tl_bitmask)
	var tl_coords: Vector2i = get_atlas_coords(top_left_terrain, tl_bitmask)
	
	display_tilemap1.set_cell(coords, SOURCE_ID, br_coords)
	display_tilemap2.set_cell(coords, SOURCE_ID, bl_coords)
	display_tilemap3.set_cell(coords, SOURCE_ID, tr_coords)
	display_tilemap4.set_cell(coords, SOURCE_ID, tl_coords)
	print("setting ", coords, ' to ', 'tl: ', tl_coords, 'tr:', tr_coords, 'bl: ', bl_coords, 'br: ', br_coords)
	
	#var atlas_coords: Vector2i = NEIGHBORS_TO_ATLAS_COORDS[encode_tile_id(top_left, top_right, bottom_left, bottom_right)]

func encode_tile_id(top_left: int, top_right: int, bottom_left: int, bottom_right: int) -> int:
	return (top_left << 24) | (top_right << 16) | (bottom_left << 8) | bottom_right


func _process(_delta: float) -> void:
	var mouse_pos: Vector2i = get_global_mouse_position()
	var cell: Vector2i = world_tilemap.local_to_map(mouse_pos)
	if Input.is_action_pressed("click"):
		print('clicked', cell)
		set_tile(cell, TerrainType.DIRT_BROWN)
	elif Input.is_action_pressed("click_right"):
		set_tile(cell, TerrainType.GRASS)
