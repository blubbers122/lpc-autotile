# LPC Autotiler Plugin - API Reference

## Overview

The LPC Autotiler plugin provides a dockable editor panel for painting tilemaps using LPC autotiling. This document describes the plugin's interface and how to integrate with it.

## Plugin Class: `LPCAutotilerPlugin`

The main plugin class extends `EditorPlugin` and handles all functionality.

### Signals

**Note:** The plugin doesn't emit custom signals, but uses EditorPlugin signals:
- `scene_changed()` - Automatically connected to detect world nodes in new scenes

### Properties

#### Public Properties

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `brush_terrain` | `int` | `0` (DIRT_TAN) | Current selected terrain type |
| `painting_enabled` | `bool` | `false` | Whether paint mode is active |
| `current_world` | `Node` | `null` | Reference to the detected world node |

#### Private Properties

| Property | Type | Description |
|----------|------|-------------|
| `dock_panel` | `Control` | The dockable UI panel |
| `paint_toggle_button` | `CheckButton` | Paint mode toggle |
| `terrain_option_button` | `OptionButton` | Terrain selector dropdown |
| `current_terrain_label` | `Label` | Current terrain display |

### Methods

#### `_setup_ui() -> void`
Creates and configures the dockable panel UI. Called during plugin initialization.

**Returns:** `void`

**Called by:** `_enter_tree()`

#### `_on_paint_mode_toggled(enabled: bool) -> void`
Callback when paint mode checkbox is toggled.

**Parameters:**
- `enabled: bool` - Whether paint mode should be enabled

**Returns:** `void`

**Effects:**
- Sets `painting_enabled` to the provided value
- Calls `set_input_filter_enabled()` to enable/disable input handling

#### `_on_terrain_selected(index: int) -> void`
Callback when terrain is selected from dropdown.

**Parameters:**
- `index: int` - The index of the selected terrain in TERRAIN_NAMES

**Returns:** `void`

**Effects:**
- Updates `brush_terrain` to the selected index
- Calls `_update_ui()` to refresh the display

#### `_on_scene_changed() -> void`
Callback when the edited scene changes. Detects world nodes automatically.

**Returns:** `void`

**Effects:**
- Searches for a node with the `world_map` attribute
- Updates `current_world` reference
- Enables/disables input handling based on detection

#### `_find_world_node(node: Node) -> Node`
Recursively searches for a world node starting from the given node.

**Parameters:**
- `node: Node` - The node to start searching from

**Returns:** `Node` or `null` - The found world node or null if not found

**Search Criteria:**
- Node must have a `world_map` attribute or property
- Recursively checks all children

#### `_update_ui() -> void`
Refreshes the UI to display current state.

**Returns:** `void`

**Effects:**
- Updates terrain label with current terrain name
- Syncs dropdown selection

#### `_handles(obj: Object) -> bool`
Determines if the plugin should handle input for the given object.

**Parameters:**
- `obj: Object` - The object being queried

**Returns:** `bool` - Always returns `false` (uses `_input()` instead)

#### `_input(event: InputEvent) -> bool`
Processes editor input events. Called when paint mode is active.

**Parameters:**
- `event: InputEvent` - The input event to process

**Returns:** `bool` - Whether the event was handled

**Handled Events:**
- **Left Mouse Button (pressed):** Calls `_paint_at_mouse()`, returns `true`
- **Scroll Wheel Down (pressed):** Cycles to next terrain, returns `true`
- **Scroll Wheel Up (pressed):** Cycles to previous terrain, returns `true`

#### `_paint_at_mouse() -> void`
Paints a tile at the current mouse position.

**Returns:** `void`

**Requirements:**
- `current_world` must have `set_tile()` method
- Mouse must be over viewport
- `display_tilemap1` must be available as metadata

**Effects:**
- Converts mouse position to tilemap coordinates
- Calls `set_tile()` on the world node
- Triggers viewport redraw

## Constants

### Terrain Types

Enum: `TerrainType` (34 types)
```gdscript
DIRT_TAN, DIRT_BROWN, DIRT_DARK, ROCK_WHITE, ROCK_GRAY, ROCK_DARK,
ROCK_BLACK, HOLE_BROWN, HOLE_BLACK, MUD_BROWN, GRASS, GRASS_LIGHT,
GRASS_DARK, GRASS_DEAD, SOIL, SAND, SNOW_1, SNOW_2, GRAVEL_1,
DIRT_ROOTS, WATER_SHALLOWS_DIRT, WATER, WATER_DEEP, WATER_PURPLE,
WATER_GREEN, LAVA, WATER_SHALLOWS_SAND, ICE, ICE_MELTING,
EARTH_CRACKED, STONE_WHITE, STONE_TAN, MUDSTONE_GRAY, MUDSTONE_BROWN
```

### Autotile Configuration

- `SOURCE_ID: int = 1` - TileSet source ID
- `ATLAS_DIMENSIONS: Vector2i = Vector2i(32, 64)` - Tileset dimensions
- `TERRAIN_TILE_CHUNK_DIMENSIONS: Vector2i = Vector2i(3, 7)` - Terrain chunk size
- `LOCAL_ATLAS_OFFSETS: Array[Vector2i]` - Bitmask to atlas offset mapping (16 entries)

## Integration Requirements

For a script to work with the plugin, it must:

### 1. Required Method

```gdscript
func set_tile(cell: Vector2i, terrain_type: int) -> void:
    # Update tilemap at position
    # Apply autotiling logic
```

### 2. Required Export Variables

```gdscript
@export var display_tilemap1: TileMapLayer
@export var display_tilemap2: TileMapLayer
@export var display_tilemap3: TileMapLayer
@export var display_tilemap4: TileMapLayer
```

### 3. Required in _ready()

```gdscript
set_meta("display_tilemap1", display_tilemap1)
set_meta("display_tilemap2", display_tilemap2)
set_meta("display_tilemap3", display_tilemap3)
set_meta("display_tilemap4", display_tilemap4)
```

### 4. Required Constants/Properties

```gdscript
# Must have world_map property
var world_map: Dictionary[Vector2i, int] = {}

# Must match plugin enum (same order)
const TERRAIN_NAMES: Array[String] = [
    "Dirt_Tan", "Dirt_Brown", ... # All 34 terrain names
]
```

## Example: Extending for Custom Terrain

To add custom terrain types to the plugin:

1. **Update the plugin's TerrainType enum** in `plugin.gd`:
```gdscript
enum TerrainType {
    # ... existing types ...
    MY_CUSTOM_TERRAIN,  # Add new type
}
```

2. **Add to TERRAIN_NAMES**:
```gdscript
const TERRAIN_NAMES: Array[String] = [
    # ... existing names ...
    "My_Custom_Terrain",
]
```

3. **Update your world script** the same way to match

4. **Add tileset mappings** to both scripts

## Example: Creating a Custom Autotiler Plugin

To create a custom plugin based on this one:

```gdscript
@tool
extends EditorPlugin

class_name MyCustomAutotilerPlugin

# Reuse the terrain configuration from plugin.gd
# or define your own

func _enter_tree() -> void:
    _setup_ui()
    scene_changed.connect(_on_scene_changed)

# ... implement your custom painting logic ...
```

## Performance Considerations

- The plugin only processes input when `painting_enabled` is `true`
- Input handling uses the `_input()` method (efficient event filtering)
- Autotiling calculations are delegated to the world script
- No continuous polling occurs

## Debugging

Enable debug output by adding prints to key methods:

```gdscript
func _paint_at_mouse() -> void:
    print("Paint mode: ", painting_enabled)
    print("Current world: ", current_world)
    print("Brush terrain: ", brush_terrain)
    # ... rest of method
```

## Common Integration Issues

### Issue: Plugin doesn't find world node
**Solution:** Ensure your world node has either:
- A `world_map` property/attribute
- The node itself extends a script with these

### Issue: Painting doesn't update display
**Solution:** Verify your `set_tile()` method:
- Actually updates the display tilemaps
- Calls `get_tree().get_root().queue_redraw()` to refresh viewport

### Issue: Terrain selector shows wrong names
**Solution:** Ensure TERRAIN_NAMES array in plugin.gd matches:
- Your world script's TERRAIN_NAMES exactly
- Same order and count as TerrainType enum

## License

Part of the LPC Autotiler plugin ecosystem.

