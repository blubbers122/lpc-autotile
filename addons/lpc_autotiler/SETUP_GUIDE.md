# LPC Autotiler Plugin - Setup Guide

## Quick Start

1. The plugin is now in your `addons/lpc_autotiler` folder
2. Reload Godot or go to Project → Project Settings → Plugins
3. Enable the "LPC Autotiler" plugin
4. The plugin panel will appear on the right side of the editor

## How It Works

The LPC Autotiler plugin converts the tool functionality from `world.gd` into an editor plugin that:

- Detects any scene with a world node that has the `world_map` attribute
- Provides a convenient UI panel for toggling paint mode and selecting terrains
- Intercepts mouse input in the editor viewport for painting
- Calls the `set_tile()` method on your world node to update the tilemap
- Automatically applies autotiling logic from your world script

## Installation Steps

### Step 1: Enable the Plugin
1. Go to **Project → Project Settings → Plugins**
2. Find "LPC Autotiler" in the list
3. Click the checkbox to enable it
4. The editor might ask to reload - click "Reload When Focused" or manually reload

### Step 2: Verify Your world.gd Script
The plugin needs the following from your world script:
- A `set_tile(cell: Vector2i, terrain_type: int)` method
- Export variables for `display_tilemap1` through `display_tilemap4`
- The `_ready()` function should store tilemaps as metadata (already updated)

### Step 3: Open Your Scene
1. Open the scene that contains your world node
2. The plugin will automatically detect it
3. The "LPC Autotiler" panel should appear on the right side

## Using the Plugin

### Panel Interface

```
┌─────────────────────────────┐
│   LPC Autotiler             │
├─────────────────────────────┤
│ ☐ Paint Mode                │  <- Toggle to enable painting
├─────────────────────────────┤
│ Current Terrain: Dirt_Tan   │  <- Shows selected terrain
│ [Dropdown: Select Terrain]  │  <- Quick select dropdown
├─────────────────────────────┤
│ Controls:                   │
│ Left Click: Paint           │
│ Scroll Up/Down: Cycle       │
└─────────────────────────────┘
```

### Workflow

1. **Enable Paint Mode**: Check the "Paint Mode" checkbox
2. **Select Terrain**: Use the dropdown or scroll wheel to pick a terrain type
3. **Paint**: Click on tiles in the viewport to paint them
4. **Cycle Terrains**: Scroll up/down to quickly cycle through terrain types

## Advanced Usage

### Multiple Scenes

The plugin automatically detects the world node in any open scene. Just:
1. Open a different scene with a compatible world node
2. The plugin will adapt to that scene
3. You can switch between scenes while keeping paint mode enabled

### Custom Autotiler Scripts

The plugin works with any script that:

1. Has a `set_tile(cell: Vector2i, terrain_type: int)` method
2. Stores display_tilemaps as metadata in `_ready()`:
```gdscript
func _ready() -> void:
    set_meta("display_tilemap1", display_tilemap1)
    set_meta("display_tilemap2", display_tilemap2)
    set_meta("display_tilemap3", display_tilemap3)
    set_meta("display_tilemap4", display_tilemap4)
```

3. Has the same terrain enum and TERRAIN_NAMES array

### Keyboard Shortcuts

- **Left Mouse Button**: Paint at cursor
- **Scroll Wheel Up**: Previous terrain
- **Scroll Wheel Down**: Next terrain

## Troubleshooting

### "Paint Mode checkbox appears but nothing happens when I paint"

**Solution:**
- Ensure the mouse cursor is over the viewport (not other panels)
- Verify your world node has the `display_tilemap1` export variable set
- Check that the display_tilemaps are stored as metadata in `_ready()`
- The tilemaps might not have a valid tileset configured

### "Plugin doesn't detect my world node"

**Solution:**
- The world node must have a `world_map` attribute or be named a certain way
- Alternatively, ensure it has the `set_tile()` method
- Try reloading the scene with F5 in the viewport
- Restart the editor if the plugin was just enabled

### "Terrain dropdown is empty"

**Solution:**
- Ensure the TERRAIN_NAMES constant matches your enum
- The plugin should automatically populate from TERRAIN_NAMES
- Check the script is using the same enum values

### "Mouse clicks don't paint but no errors show"

**Solution:**
- Check that "Paint Mode" is enabled (checkbox should be checked)
- Ensure your viewport is focused (click on it first)
- Verify the tilemaps have valid tilesets
- The painted cell might be outside the display_tilemaps boundaries

## Differences from Tool Mode

The plugin-based approach has these advantages over the @tool mode:

| Feature | @tool Mode | Plugin |
|---------|-----------|--------|
| Always-on | ✓ | ✗ (Toggle on/off) |
| Requires paint_mode export | ✓ | ✗ (Built-in toggle) |
| Scene dependency | ✓ | ✓ |
| UI Integration | Limited | Full dockable panel |
| Works on any compatible script | ✗ | ✓ |
| No performance impact when disabled | ✗ | ✓ |

## Tips and Tricks

### Rapid Terrain Selection
- Use the scroll wheel to rapidly cycle through terrains
- Press in the dropdown for instant selection of any terrain
- The current terrain is always displayed

### Batch Operations
- Paint Mode stays enabled when switching between scenes
- You can paint in multiple scenes without re-enabling the plugin

### Performance
- The plugin only processes input when Paint Mode is enabled
- Disabling Paint Mode has minimal performance impact
- The autotiling calculations are delegated to your world script

## Removing the Plugin

If you want to remove the plugin:
1. Go to Project → Project Settings → Plugins
2. Disable the "LPC Autotiler" plugin
3. Delete the `addons/lpc_autotiler` folder from your project
4. Restart the editor

## Support

For issues or questions:
- Check the README.md in the plugin folder
- Review the plugin.gd source code
- Ensure your world.gd matches the expected interface

