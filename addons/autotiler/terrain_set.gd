@tool
class_name TerrainSet extends Resource

@export var terrains: Array[Terrain] = []

# this is tilesetter-ordered wang export format
# order is important - bitmask is used to index this
@export var LOCAL_ATLAS_OFFSETS: Array[Vector2i] = [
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

# size of atlas in tiles
@export var ATLAS_DIMENSIONS: Vector2i = Vector2i(32, 64)

# dimensions of space dedicated for one terrain chunk (in tiles)
@export var TERRAIN_TILE_CHUNK_DIMENSIONS: Vector2i = Vector2i(3, 7)
