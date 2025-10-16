# LPC Autotiler Plugin

An editor plugin for Godot 4.5+ that provides an intuitive interface for editing tilemaps using the LPC autotiling system.

## Installation

1. Copy the `addons/lpc_autotiler` folder into your project's `addons` directory
2. Open your project in Godot
3. Go to Project → Project Settings → Plugins
4. Enable the "LPC Autotiler" plugin

## Usage

### Setup

1. Ensure your scene has a node with the `world.gd` script (or similar autotiler script)
2. Configure the export variables on the world node:
   - `display_tilemap1` through `display_tilemap4`: TileMapLayer nodes
3. The plugin will automatically detect the world node when you open the scene

### Editor Controls

- **Paint Mode**: Toggle the checkbox in the LPC Autotiler panel to enable/disable painting
- **Left Click**: Paint tiles at the mouse cursor with the selected terrain
- **Scroll Wheel Up**: Cycle to the previous terrain type
- **Scroll Wheel Down**: Cycle to the next terrain type
- **Terrain Selector**: Use the dropdown in the panel to select a specific terrain type

### Panel Interface

The plugin adds a dockable panel to the editor with:
- **Paint Mode**: Toggle button to enable/disable painting
- **Terrain Selector**: Dropdown menu to choose the current terrain type
- **Current Terrain Display**: Shows the name of the currently selected terrain
- **Control Help**: Quick reference for keyboard/mouse controls

## Integration with Your Script

The plugin works with any script that has:
- A `set_tile(cell: Vector2i, terrain_type: int)` method
- Export variables for `display_tilemap1`, `display_tilemap2`, `display_tilemap3`, `display_tilemap4`

### Required Setup in Your Script

To ensure the plugin can find your tilemaps, add this to your `_ready()` function:

```gdscript
func _ready() -> void:
	# Store tilemaps as metadata for the plugin to access
	set_meta("display_tilemap1", display_tilemap1)
	set_meta("display_tilemap2", display_tilemap2)
	set_meta("display_tilemap3", display_tilemap3)
	set_meta("display_tilemap4", display_tilemap4)
	# ... rest of your code
```

## Features

- Real-time autotile updates as you paint
- Support for 34 different terrain types
- Smooth terrain cycling with scroll wheel
- Visual terrain selector dropdown
- Works with any compatible autotiler script
- Seamless editor integration

## Troubleshooting

### Plugin doesn't detect my world node
- Ensure the node has the `world_map` attribute or `set_tile()` method
- Check that the node is not hidden in the scene tree
- Try reloading the scene or restarting the editor

### Painting doesn't work
- Make sure "Paint Mode" is enabled in the plugin panel
- Verify that the mouse cursor is over the viewport
- Check that your display_tilemaps are properly configured

### Terrain selector shows empty
- Ensure your script defines the TERRAIN_NAMES array with proper values
- Check the plugin configuration matches your script's enum

## License

Created for use with LPC autotile projects

