# LPC Autotiler Editor Plugin - Installation & Usage

## What's New

Your LPC Autotiler tool functionality has been converted into a full-featured **Godot Editor Plugin**! 🎨

This plugin allows you to use the custom autotiler on any scene with your world script, with a convenient dockable UI panel.

## Quick Start

### 1. Enable the Plugin

1. Open your project in Godot 4.5+
2. Go to **Project → Project Settings → Plugins**
3. Search for "LPC Autotiler"
4. Click the checkbox to enable it
5. The editor may ask to reload - click **Reload When Focused**

### 2. Open Your Scene

1. Open `world.tscn` (or any scene with a world node)
2. The "LPC Autotiler" panel will appear on the right side
3. You're ready to paint!

### 3. Start Painting

- Check the **"Paint Mode"** checkbox to enable painting
- **Left Click**: Paint tiles
- **Scroll Up/Down**: Cycle through terrain types
- **Dropdown Menu**: Select a specific terrain type

## Key Features

✅ **Dockable Editor Panel** - Convenient UI integrated into the editor
✅ **Paint Mode Toggle** - Enable/disable painting without restarting
✅ **Terrain Selector** - Dropdown menu for quick terrain selection
✅ **Scroll Wheel Support** - Cycle through terrains with mouse scroll
✅ **Multi-Scene Support** - Works with any compatible scene
✅ **Same Controls** - Uses the same mouse controls as before

## What Changed

### Updated Files

- `world.gd` - Updated `_ready()` to store tilemaps as metadata for plugin access
- `addons/lpc_autotiler/plugin.gd` - Main plugin implementation
- `addons/lpc_autotiler/plugin.cfg` - Plugin configuration

### New Files

- `addons/lpc_autotiler/README.md` - Full documentation
- `addons/lpc_autotiler/SETUP_GUIDE.md` - Detailed setup instructions
- `addons/lpc_autotiler/API_REFERENCE.md` - API and integration guide

## Plugin Controls

```
┌─────────────────────────────────┐
│   LPC Autotiler                 │
├─────────────────────────────────┤
│ ☐ Paint Mode                    │  Toggle to enable/disable
├─────────────────────────────────┤
│ Current Terrain: [Dirt_Tan]     │  Shows active terrain
│ [Dropdown Menu ▼]               │  Select any terrain
├─────────────────────────────────┤
│ Controls:                       │
│ Left Click: Paint               │
│ Scroll Up/Down: Cycle Terrain   │
└─────────────────────────────────┘
```

## Advantages Over Tool Mode

| Feature | Before (@tool) | After (Plugin) |
|---------|---------|--------|
| Always Running | ✓ | ✗ (Toggleable) |
| UI Panel | ✗ (Export vars only) | ✓ (Full dockable panel) |
| Paint Mode Toggle | ✓ (Requires export var) | ✓ (Built-in) |
| Works on Any Scene | Depends on script | ✓ (Automatic detection) |
| Performance Impact | Constant | None when disabled |
| Terrain Selector | Requires UI setup | ✓ (Automatic dropdown) |

## Removing the Tool Script Functions

If you want to remove the old @tool functionality from `world.gd`:

1. Remove the `@tool` decorator from the script
2. Remove the `paint_mode` and `brush_terrain` export variables
3. Remove the `_process()` and `_is_mouse_in_editor_viewport()` functions
4. Remove the `current_brush_name` onready variable

The plugin completely replaces this functionality, so these are no longer needed.

**Note:** The autotiling logic (`set_tile()`, `update_display_tilemap()`, etc.) should remain unchanged - the plugin uses these methods to apply the painting.

## Integration with Other Scenes

The plugin automatically detects any scene with a compatible world node. To use it with a new scene:

1. Ensure your world script has:
   - A `set_tile(cell: Vector2i, terrain_type: int)` method
   - Export variables: `display_tilemap1` through `display_tilemap4`
   - Metadata setup in `_ready()` (see documentation)

2. Simply open the scene - the plugin will adapt automatically

## Troubleshooting

### Plugin doesn't appear in Projects Settings → Plugins

**Solution:**
- Make sure the `addons/lpc_autotiler/plugin.cfg` exists and is valid
- Restart Godot
- Try manually removing and re-adding the addon folder

### Paint Mode checkbox appears but clicking doesn't paint

**Solution:**
- Verify Paint Mode is checked (checkbox should be ✓)
- Ensure mouse is over the viewport, not other panels
- Check that display_tilemaps are properly configured in the scene
- Verify tilemaps have valid TileSets assigned

### Terrain dropdown is empty or shows wrong names

**Solution:**
- Ensure `world.gd` and `plugin.gd` have the same TERRAIN_NAMES array
- Check the order of terrain names matches the enum
- Restart the editor after making changes

### Plugin doesn't detect my world node

**Solution:**
- The world node must have a `world_map` attribute or `set_tile()` method
- Add metadata setup to `_ready()`:
  ```gdscript
  set_meta("display_tilemap1", display_tilemap1)
  set_meta("display_tilemap2", display_tilemap2)
  set_meta("display_tilemap3", display_tilemap3)
  set_meta("display_tilemap4", display_tilemap4)
  ```

## Documentation

For detailed information, see:

- `addons/lpc_autotiler/README.md` - Full plugin documentation
- `addons/lpc_autotiler/SETUP_GUIDE.md` - Step-by-step setup guide
- `addons/lpc_autotiler/API_REFERENCE.md` - API and integration details

## Support

If you encounter issues:

1. Check the documentation files in `addons/lpc_autotiler/`
2. Review the plugin source code in `plugin.gd`
3. Ensure your world script matches the required interface
4. Try disabling and re-enabling the plugin

## Next Steps

1. ✅ Enable the plugin (Project → Project Settings → Plugins)
2. ✅ Open your scene
3. ✅ Check "Paint Mode" in the plugin panel
4. ✅ Start painting!

Enjoy your new streamlined autotiler! 🎨

