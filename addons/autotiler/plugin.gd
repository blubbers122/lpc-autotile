@tool
extends EditorPlugin


# UI components
var dock_panel: Control
var paint_toggle_button: CheckButton
var terrain_option_button: OptionButton
var current_terrain_label: Label
var brush_terrain: int = 0
var painting_enabled: bool = false

# Brush modes
enum BrushMode { PAINT, BUCKET, RECT, ERASE }
var brush_mode: BrushMode = BrushMode.PAINT
var mode_names: Array[String] = ["Paint", "Bucket", "Rect", "Erase"]

var current_autotiler: MultiLayerAutotiler
var current_autotiler_path: String = ""

# Dragging state
var is_lmb_pressed: bool = false
var last_painted_cell: Vector2i = Vector2i(-99999, -99999)
var rect_start_cell: Vector2i = Vector2i.ZERO  # For rectangle mode


func _enter_tree() -> void:
	_update_autotiler_reference()
	_setup_ui()
	scene_changed.connect(_on_scene_changed)
	scene_saved.connect(_on_scene_saved)
	# Also detect scene on initial plugin load


func _exit_tree() -> void:
	if dock_panel:
		remove_control_from_docks(dock_panel)
		dock_panel.queue_free()


func _setup_ui() -> void:
	# Create main panel
	dock_panel = VBoxContainer.new()
	dock_panel.name = "AutotilerPanel"
	
	# Title label
	var title_label = Label.new()
	title_label.text = " Autotiler"
	title_label.add_theme_font_size_override("font_size", 16)
	dock_panel.add_child(title_label)
	
	# Paint mode toggle
	paint_toggle_button = CheckButton.new()
	paint_toggle_button.text = "Paint Mode"
	paint_toggle_button.toggled.connect(_on_paint_mode_toggled)
	dock_panel.add_child(paint_toggle_button)
	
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
	
	dock_panel.add_child(HSeparator.new())
	
	current_terrain_label = Label.new()
	current_terrain_label.text = "Current Terrain:"
	dock_panel.add_child(current_terrain_label)
	
	# Terrain selector
	terrain_option_button = OptionButton.new()
	for i in range(current_autotiler.terrain_set.terrains.size()):
		terrain_option_button.add_item(current_autotiler.terrain_set.terrains[i].name, i)
	terrain_option_button.item_selected.connect(_on_terrain_selected)
	dock_panel.add_child(terrain_option_button)
	
	# Help text
	var help_label = Label.new()
	help_label.text = "Controls:\nG/B/R/E: Change mode\nLeft Click: Paint/Bucket\nDrag: Draw area\nScroll: Change terrain"
	help_label.add_theme_font_size_override("font_size", 10)
	help_label.modulate.a = 0.7
	dock_panel.add_child(help_label)
	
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
	_update_autotiler_reference()

func _on_scene_changed(_scene_root: Node) -> void:
	_update_autotiler_reference()


func _find_autotiler_node(node: Node) -> Node:
	if node == null:
		return null
	
	if node.has_method("set_tile"):
		return node
	
	for child in node.get_children():
		var found = _find_autotiler_node(child)
		if found:
			return found
	
	return null


func _update_autotiler_reference() -> void:
	var edited_scene = get_tree().edited_scene_root
	if edited_scene and edited_scene.has_method("set_tile"):
		current_autotiler = edited_scene
		current_autotiler_path = edited_scene.get_path()
		print("✓ Found autotiler node directly: ", current_autotiler.name)
	else:
		# Try to find a node with set_tile method in children
		current_autotiler = _find_autotiler_node(edited_scene)
		if current_autotiler:
			print("✓ Found autotiler node in scene tree: ", current_autotiler.name)
		else:
			warn("✗ No autotiler node found with set_tile method")
			current_autotiler = null


func _set_brush_mode(new_mode: BrushMode) -> void:
	brush_mode = new_mode
	_update_ui()


func _update_ui() -> void:
	current_terrain_label.text = "Current Terrain: %s | Mode: %s" % [current_autotiler.terrain_set.terrains[brush_terrain].name, mode_names[brush_mode]]
	if terrain_option_button:
		terrain_option_button.select(brush_terrain)


func _handles(_obj: Object) -> bool:
	# Only handle editor input when paint mode is enabled
	return painting_enabled and current_autotiler != null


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
	var mouse_pos = editor_viewport.get_mouse_position()
	
	return viewport_rect.has_point(mouse_pos)


func _input(event: InputEvent) -> void:
	if not painting_enabled or current_autotiler == null:
		if current_autotiler == null:
			warn("no autotiler found")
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
			brush_terrain = (brush_terrain + 1) % current_autotiler.terrain_set.terrains.size()
			_update_ui()
			get_tree().get_root().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			brush_terrain = (brush_terrain - 1 + current_autotiler.terrain_set.terrains.size()) % current_autotiler.terrain_set.terrains.size()
			_update_ui()
			get_tree().get_root().set_input_as_handled()
	
	# Handle mouse motion for dragging
	elif event is InputEventMouseMotion:
		if is_lmb_pressed and (brush_mode == BrushMode.PAINT or brush_mode == BrushMode.ERASE):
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
	
	if current_autotiler.has_meta("display_tilemap1"):
		var tilemap = current_autotiler.get_meta("display_tilemap1")
		if tilemap:
			return tilemap.local_to_map(mouse_pos)
	
	return Vector2i.ZERO


func _bucket_fill_at_mouse() -> void:
	"""Bucket fill starting from the clicked cell."""
	if current_autotiler == null or not current_autotiler.has_method("set_tile"):
		return
	
	var start_cell = _get_mouse_cell()
	var original_terrain = current_autotiler.get_tile(start_cell)
	
	if original_terrain == brush_terrain:
		return
	
	
	# Flood fill using a queue, constrained to the world bounds
	var queue: Array[Vector2i] = [start_cell]
	var filled: Array[Vector2i] = []
	var bounds = current_autotiler.world_map.get_bounds()
	
	while queue.size() > 0:
		var current = queue.pop_front()
		
		if current in filled:
			continue
		
		if not current_autotiler.world_map.is_within_bounds(current):
			continue
		
		if current_autotiler.get_tile(current) != original_terrain:
			continue
		
		filled.append(current)
		current_autotiler.set_tile(current, brush_terrain as int)
		
		# Add neighbors to queue
		for neighbor in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next_cell = current + neighbor
			if next_cell not in filled:
				queue.append(next_cell)
	


func _fill_rectangle() -> void:
	"""Fill a rectangle from rect_start_cell to current mouse position."""
	if current_autotiler == null or not current_autotiler.has_method("set_tile"):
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
			current_autotiler.set_tile(cell, brush_terrain as int)
			count += 1
	


func _paint_at_mouse() -> void:
	if current_autotiler == null or not current_autotiler.has_method("set_tile"):
		warn("✗ autotiler has no set_tile method")
		return
	
	var edited_scene = get_tree().edited_scene_root
	if edited_scene == null:
		warn("✗ No edited scene root")
		return
	
	var viewport = edited_scene.get_viewport()
	if viewport == null:
		warn("✗ Viewport is null")
		return
	
	var mouse_pos = viewport.get_mouse_position()
	
	# Get the first display_tilemap to convert mouse position to map coordinates
	if current_autotiler.has_meta("display_tilemap1"):
		var tilemap = current_autotiler.get_meta("display_tilemap1")
		if tilemap:
			var cell = tilemap.local_to_map(mouse_pos)
			
			# Only paint if it's a different cell than last time (avoid spam)
			if cell != last_painted_cell:
				last_painted_cell = cell
				
				# Erase mode paints with default terrain
				var terrain_to_paint = brush_terrain
				if brush_mode == BrushMode.ERASE:
					terrain_to_paint = 0  # DIRT_TAN
				
				current_autotiler.set_tile(cell, terrain_to_paint)
		else:
			warn("✗ display_tilemap1 metadata exists but is null")
	else:
		warn("✗ display_tilemap1 metadata not found")


func warn(msg: String) -> void:
	push_warning(msg, '. Try saving the scene if you encounter issues with the autotiler reference')

func _process(_delta: float) -> void:
	# This function can be used for continuous input handling if needed
	pass
