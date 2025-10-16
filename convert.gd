@tool
extends EditorScript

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

func id_to_atlas_coords(id: int) -> Vector2i:
	var x: int = id % ATLAS_DIMENSIONS.x
	var y: int = floori(id / float(ATLAS_DIMENSIONS.x))
	return Vector2i(x, y)

func _run() -> void:
	var terrain_set: TerrainSet = TerrainSet.new()
	for i: int in TerrainType.MUDSTONE_BROWN:
		var terrain: Terrain = Terrain.new()
		var type: String = TERRAIN_NAMES[i]
		
		var atlas_chunk_offset: Vector2i = id_to_atlas_coords(TERRAIN_TO_TILE_INDEX[i])
		atlas_chunk_offset /= TERRAIN_TILE_CHUNK_DIMENSIONS
		
		terrain.name = type
		terrain.height = i
		terrain.atlas_chunk_offset = atlas_chunk_offset
		terrain_set.terrains.append(terrain)
	ResourceSaver.save(terrain_set, 'res://terrain_set.tres')
