@tool
class_name TerrainSet extends Resource

@export var terrains: Array[Terrain] = []

enum AtlasFormat {
	# format used in LPC terrains free asset pack
	LPC,
	# this is tilesetter-ordered wang export format
	TILESETTER
}

const LOCAL_ATLAS_OFFSETS_BY_FORMAT: Dictionary[AtlasFormat, Array] = {
	AtlasFormat.LPC: [
		Vector2i(-1,-1), # 0000 - use center tile for isolated terrain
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
	],
	AtlasFormat.TILESETTER: [
		Vector2i(-1,-1), # 0000
		Vector2i(0,0), # 0001
		Vector2i(2,0), # 0010
		Vector2i(1,0), # 0011
		Vector2i(0,2), # 0100
		Vector2i(0,1), # 0101
		Vector2i(4,2), # 0110
		Vector2i(4,1), # 0111
		Vector2i(2,2), # 1000
		Vector2i(3,2), # 1001
		Vector2i(2,1), # 1010
		Vector2i(3,1), # 1011
		Vector2i(1,2), # 1100
		Vector2i(4,0), # 1101
		Vector2i(3,0), # 1110
		Vector2i(1,1), # 1111
	]
}

const TERRAIN_CHUNK_DIMENSIONS_BY_FORMAT: Dictionary[AtlasFormat, Vector2i] = {
	AtlasFormat.LPC: Vector2i(3, 7),
	AtlasFormat.TILESETTER: Vector2i(5, 3)
}

@export var atlas_format: AtlasFormat = AtlasFormat.TILESETTER:
	set(value):
		atlas_format = value
		LOCAL_ATLAS_OFFSETS.assign(LOCAL_ATLAS_OFFSETS_BY_FORMAT[atlas_format])
		TERRAIN_CHUNK_DIMENSIONS = TERRAIN_CHUNK_DIMENSIONS_BY_FORMAT[atlas_format]

# order is important - bitmask is used to index this
@export var LOCAL_ATLAS_OFFSETS: Array[Vector2i]

# size of atlas in tiles
@export var ATLAS_DIMENSIONS: Vector2i = Vector2i(32, 64)

# dimensions of the space dedicated for one terrain chunk (in tiles)
@export var TERRAIN_CHUNK_DIMENSIONS: Vector2i

#assumed that each souce atlas texture is the same size
@export var SOURCE_IDS: Array[int] = []
