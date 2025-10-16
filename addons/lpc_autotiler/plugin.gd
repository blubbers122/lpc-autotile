@tool
extends EditorPlugin

# Terrain type enum (must match world.gd)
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

const SOURCE_ID: int = 1
const ATLAS_DIMENSIONS: Vector2i = Vector2i(32, 64)
const TERRAIN_TILE_CHUNK_DIMENSIONS: Vector2i = Vector2i(3, 7)

const NEIGHBORS: Array[Vector2i] = [
	Vector2i.ZERO,
	Vector2i.RIGHT,
	Vector2i.DOWN,
	Vector2i.ONE,
]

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

# UI components
var dock_panel: Control
var paint_toggle_button: CheckButton
var terrain_option_button: OptionButton
var current_terrain_label: Label
var brush_terrain: int = TerrainType.DIRT_TAN
var painting_enabled: bool = false

# Brush modes
enum BrushMode { PAINT, BUCKET, RECT, ERASE }
var brush_mode: BrushMode = BrushMode.PAINT
var mode_names: Array[String] = ["Paint", "Bucket", "Rect", "Erase"]

# Current world reference
var current_world: Node
var current_world_path: String = ""

# Dragging state
var is_lmb_pressed: bool = false
var last_painted_cell: Vector2i = Vector2i(-99999, -99999)
var rect_start_cell: Vector2i = Vector2i.ZERO  # For rectangle mode


func _enter_tree() -> void:
	_setup_ui()
	scene_changed.connect(_on_scene_changed)
	scene_saved.connect(_on_scene_saved)
	# Also detect scene on initial plugin load
	_update_world_reference()


func _exit_tree() -> void:
	if dock_panel:
		remove_control_from_docks(dock_panel)
		dock_panel.queue_free()


func _setup_ui() -> void:
	# Create main panel
	dock_panel = VBoxContainer.new()
	dock_panel.name = "LPCAutotilerPanel"
	
	# Title label
	var title_label = Label.new()
	title_label.text = "LPC Autotiler"
	title_label.add_theme_font_size_override("font_size", 16)
	dock_panel.add_child(title_label)
	
	# Paint mode toggle
	paint_toggle_button = CheckButton.new()
	paint_toggle_button.text = "Paint Mode"
	paint_toggle_button.toggled.connect(_on_paint_mode_toggled)
	dock_panel.add_child(paint_toggle_button)
	
	# Separator
	dock_panel.add_child(HSeparator.new())
	
	# Brush mode label
	var mode_label = Label.new()
	mode_label.text = "Brush Mode:"
	dock_panel.add_child(mode_label)
	
	# Brush mode buttons container
	var mode_buttons_container = HBoxContainer.new()
	
	var paint_btn = Button.new()
	paint_btn.text = "Paint (B)"
	paint_btn.pressed.connect(func(): _set_brush_mode(BrushMode.PAINT))
	mode_buttons_container.add_child(paint_btn)
	
	var bucket_btn = Button.new()
	bucket_btn.text = "Bucket (G)"
	bucket_btn.pressed.connect(func(): _set_brush_mode(BrushMode.BUCKET))
	mode_buttons_container.add_child(bucket_btn)
	
	var rect_btn = Button.new()
	rect_btn.text = "Rect (R)"
	rect_btn.pressed.connect(func(): _set_brush_mode(BrushMode.RECT))
	mode_buttons_container.add_child(rect_btn)
	
	var erase_btn = Button.new()
	erase_btn.text = "Erase (E)"
	erase_btn.pressed.connect(func(): _set_brush_mode(BrushMode.ERASE))
	mode_buttons_container.add_child(erase_btn)
	
	dock_panel.add_child(mode_buttons_container)
	
	# Separator
	dock_panel.add_child(HSeparator.new())
	
	# Terrain label
	current_terrain_label = Label.new()
	current_terrain_label.text = "Current Terrain:"
	dock_panel.add_child(current_terrain_label)
	
	# Terrain selector
	terrain_option_button = OptionButton.new()
	for i in range(TERRAIN_NAMES.size()):
		terrain_option_button.add_item(TERRAIN_NAMES[i], i)
	terrain_option_button.item_selected.connect(_on_terrain_selected)
	dock_panel.add_child(terrain_option_button)
	
	# Help text
	var help_label = Label.new()
	help_label.text = "Controls:\nG/B/R/E: Change mode\nLeft Click: Paint/Bucket\nDrag: Draw area\nScroll: Change terrain"
	help_label.add_theme_font_size_override("font_size", 10)
	help_label.modulate.a = 0.7
	dock_panel.add_child(help_label)
	
	# Add spacer
	dock_panel.add_child(Control.new())
	
	add_control_to_dock(DOCK_SLOT_RIGHT_BR, dock_panel)
	_update_ui()


func _on_paint_mode_toggled(enabled: bool) -> void:
	painting_enabled = enabled


func _on_terrain_selected(index: int) -> void:
	brush_terrain = index
	terrain_option_button.set_item_metadata(index, index)
	_update_ui()

func _on_scene_saved(_path: String) -> void:
	# world_map is now a Resource, so it automatically persists
	# No need to rebuild - the resource saves with the scene
	print("💾 Scene saved - world_map resource persisted")
	_update_world_reference()

func _on_scene_changed(_scene_root: Node) -> void:
	# Called when scene changes
	_update_world_reference()


func _find_world_node(node: Node) -> Node:
	if node == null:
		return null
	
	if node.has_method("set_tile"):
		return node
	
	for child in node.get_children():
		var found = _find_world_node(child)
		if found:
			return found
	
	return null


func _update_world_reference() -> void:
	# Get the edited scene and look for a world script
	var edited_scene = get_tree().edited_scene_root
	print('updating edited scene')
	if edited_scene and edited_scene.has_method("set_tile"):
		current_world = edited_scene
		current_world_path = edited_scene.get_path()
		print("✓ Found world node directly: ", current_world.name)
	else:
		# Try to find a node with set_tile method in children
		current_world = _find_world_node(edited_scene)
		if current_world:
			print("✓ Found world node in scene tree: ", current_world.name)
		else:
			print("✗ No world node found with set_tile method")
			current_world = null


func _set_brush_mode(new_mode: BrushMode) -> void:
	brush_mode = new_mode
	print("🎨 Brush mode: ", mode_names[brush_mode])
	_update_ui()


func _update_ui() -> void:
	current_terrain_label.text = "Current Terrain: %s | Mode: %s" % [TERRAIN_NAMES[brush_terrain], mode_names[brush_mode]]
	if terrain_option_button:
		terrain_option_button.select(brush_terrain)


func _handles(_obj: Object) -> bool:
	# Only handle editor input when paint mode is enabled
	return painting_enabled and current_world != null


func _is_mouse_in_viewport() -> bool:
	# Check if mouse is actually over the 2D viewport, not other editor UI
	var viewport = get_tree().get_edited_scene_root()
	if viewport == null:
		return false
	
	var editor_viewport = EditorInterface.get_editor_viewport_3d()
	if editor_viewport == null:
		editor_viewport = EditorInterface.get_editor_viewport_2d()
	
	if editor_viewport == null:
		return false
	
	var viewport_rect = editor_viewport.get_visible_rect()
	var mouse_pos = editor_viewport.get_mouse_position()#get_tree().get_global_mouse_position()
	
	return viewport_rect.has_point(mouse_pos)


func _input(event: InputEvent) -> void:
	if not painting_enabled or current_world == null:
		return
	
	# Check for keyboard mode switching (always active, not just in viewport)
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_B:
				_set_brush_mode(BrushMode.PAINT)
				return
			KEY_G:
				_set_brush_mode(BrushMode.BUCKET)
				return
			KEY_R:
				_set_brush_mode(BrushMode.RECT)
				return
			KEY_E:
				_set_brush_mode(BrushMode.ERASE)
				return
	
	# Only handle input if mouse is over the viewport
	if not _is_mouse_in_viewport():
		return
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				print("◆ Left mouse down - Mode: ", mode_names[brush_mode])
				is_lmb_pressed = true
				
				if brush_mode == BrushMode.RECT:
					rect_start_cell = _get_mouse_cell()
				else:
					last_painted_cell = Vector2i(-99999, -99999)
				
				# Paint or bucket fill immediately on click
				if brush_mode == BrushMode.PAINT or brush_mode == BrushMode.ERASE:
					_paint_at_mouse()
				elif brush_mode == BrushMode.BUCKET:
					_bucket_fill_at_mouse()
				
				get_tree().get_root().set_input_as_handled()
			else:
				print("◆ Left mouse up")
				is_lmb_pressed = false
				
				# If in rect mode, fill the rectangle
				if brush_mode == BrushMode.RECT:
					_fill_rectangle()
				
				last_painted_cell = Vector2i(-99999, -99999)
				rect_start_cell = Vector2i.ZERO
				get_tree().get_root().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			brush_terrain = (brush_terrain + 1) % TERRAIN_NAMES.size()
			print("⬇ Scroll down: selected ", TERRAIN_NAMES[brush_terrain])
			_update_ui()
			get_tree().get_root().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			brush_terrain = (brush_terrain - 1 + TERRAIN_NAMES.size()) % TERRAIN_NAMES.size()
			print("⬆ Scroll up: selected ", TERRAIN_NAMES[brush_terrain])
			_update_ui()
			get_tree().get_root().set_input_as_handled()
	
	# Handle mouse motion for dragging
	elif event is InputEventMouseMotion:
		if is_lmb_pressed and (brush_mode == BrushMode.PAINT or brush_mode == BrushMode.ERASE):
			# Paint/erase while dragging (works for both modes)
			_paint_at_mouse()
			get_tree().get_root().set_input_as_handled()


func _get_mouse_cell() -> Vector2i:
	"""Helper to get the tile cell under the mouse cursor."""
	var edited_scene = get_tree().edited_scene_root
	if edited_scene == null:
		return Vector2i.ZERO
	
	var viewport = edited_scene.get_viewport()
	if viewport == null:
		return Vector2i.ZERO
	
	var mouse_pos = viewport.get_mouse_position()
	
	if current_world.has_meta("display_tilemap1"):
		var tilemap = current_world.get_meta("display_tilemap1")
		if tilemap:
			return tilemap.local_to_map(mouse_pos)
	
	return Vector2i.ZERO


func _bucket_fill_at_mouse() -> void:
	"""Bucket fill starting from the clicked cell."""
	if current_world == null or not current_world.has_method("set_tile"):
		return
	
	var start_cell = _get_mouse_cell()
	var original_terrain = current_world.get_tile(start_cell)
	
	# Don't fill if it's already the target terrain
	if original_terrain == brush_terrain:
		return
	
	print("🪣 Bucket fill from ", start_cell, " replacing ", original_terrain, " with ", brush_terrain)
	
	# Flood fill using a queue, constrained to the world bounds
	var queue: Array[Vector2i] = [start_cell]
	var filled: Array[Vector2i] = []
	var bounds = current_world.world_map.get_bounds()
	
	while queue.size() > 0:
		var current = queue.pop_front()
		
		if current in filled:
			continue
		
		# Stop if outside the bounds of the world
		if not current_world.world_map.is_within_bounds(current):
			continue
		
		if current_world.get_tile(current) != original_terrain:
			continue
		
		filled.append(current)
		current_world.set_tile(current, brush_terrain as int)
		
		# Add neighbors to queue
		for neighbor in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next_cell = current + neighbor
			if next_cell not in filled:
				queue.append(next_cell)
	
	print("✓ Filled ", filled.size(), " cells (bounds: ", bounds, ")")


func _fill_rectangle() -> void:
	"""Fill a rectangle from rect_start_cell to current mouse position."""
	if current_world == null or not current_world.has_method("set_tile"):
		return
	
	var end_cell = _get_mouse_cell()
	
	var min_x = mini(rect_start_cell.x, end_cell.x)
	var max_x = maxi(rect_start_cell.x, end_cell.x)
	var min_y = mini(rect_start_cell.y, end_cell.y)
	var max_y = maxi(rect_start_cell.y, end_cell.y)
	
	var count = 0
	for x in range(min_x, max_x + 1):
		for y in range(min_y, max_y + 1):
			var cell = Vector2i(x, y)
			current_world.set_tile(cell, brush_terrain as int)
			count += 1
	
	print("▭ Filled rectangle: ", count, " cells")


func _paint_at_mouse() -> void:
	if current_world == null or not current_world.has_method("set_tile"):
		print("✗ World has no set_tile method")
		return
	
	var edited_scene = get_tree().edited_scene_root
	if edited_scene == null:
		print("✗ No edited scene root")
		return
	
	var viewport = edited_scene.get_viewport()
	if viewport == null:
		print("✗ Viewport is null")
		return
	
	var mouse_pos = viewport.get_mouse_position()
	print("  Mouse pos: ", mouse_pos)
	
	# Get the first display_tilemap to convert mouse position to map coordinates
	if current_world.has_meta("display_tilemap1"):
		var tilemap = current_world.get_meta("display_tilemap1")
		if tilemap:
			var cell = tilemap.local_to_map(mouse_pos)
			
			# Only paint if it's a different cell than last time (avoid spam)
			if cell != last_painted_cell:
				last_painted_cell = cell
				print("  Tile cell: ", cell)
				
				# Erase mode paints with default terrain
				var terrain_to_paint = brush_terrain
				if brush_mode == BrushMode.ERASE:
					terrain_to_paint = 0  # DIRT_TAN
					print("  Erasing at ", cell)
				
				current_world.set_tile(cell, terrain_to_paint)
				print("✓ Called set_tile(", cell, ", ", terrain_to_paint, ")")
		else:
			print("✗ display_tilemap1 metadata exists but is null")
	else:
		print("✗ display_tilemap1 metadata not found")


func _process(_delta: float) -> void:
	# This function can be used for continuous input handling if needed
	pass
