# 🎨 LPC Autotiler Editor Plugin - START HERE

Welcome! Your LPC Autotiler tool has been converted into a **professional Godot Editor Plugin**. This document will get you started in 30 seconds.

## ⚡ Quick Start (30 Seconds)

### Step 1: Enable the Plugin
1. Open your Godot project
2. Go to **Project → Project Settings → Plugins**
3. Search for **"LPC Autotiler"**
4. **Check the box** to enable it ✓
5. The editor may ask to reload - **Click "Reload When Focused"**

### Step 2: Open Your Scene
1. Open **world.tscn** (or any scene with your world node)
2. The plugin panel appears on the **right side** of the editor

### Step 3: Start Painting
1. Check the **"Paint Mode"** checkbox in the plugin panel
2. Select a terrain from the **dropdown** (or scroll to cycle)
3. **Left click** on tiles in the viewport to paint them
4. Watch as autotiling happens automatically! 🎨

## 📚 Documentation Guide

### For Your First Use
- **`QUICK_REFERENCE.md`** ← Start here for the TL;DR version
- **`PLUGIN_INSTALLATION.md`** ← Detailed installation guide

### For Setup & Usage
- **`addons/lpc_autotiler/SETUP_GUIDE.md`** ← Step-by-step workflow
- **`addons/lpc_autotiler/README.md`** ← Complete user documentation

### For Developers
- **`addons/lpc_autotiler/API_REFERENCE.md`** ← API & integration guide
- **`addons/lpc_autotiler/ARCHITECTURE.md`** ← System design & internals

### For Project Overview
- **`IMPLEMENTATION_SUMMARY.md`** ← What was created & how it works

## 🎮 Mouse Controls

| What You Want | How to Do It |
|---------------|------------|
| Paint a tile | **Left Click** on the tile in the viewport |
| Change terrain | **Scroll Wheel Down** for next terrain |
| Change terrain | **Scroll Wheel Up** for previous terrain |
| Pick terrain | Use the **Dropdown Menu** in the panel |
| Stop painting | **Uncheck** the "Paint Mode" checkbox |

## 🎨 34 Terrain Types Available

**Dirt Family**: Tan, Brown, Dark, Roots  
**Rock Family**: White, Gray, Dark, Black  
**Grass Family**: Regular, Light, Dark, Dead  
**Water Family**: Shallows, Regular, Deep, Purple, Green  
**Ice Family**: Regular, Melting  
**Special**: Mud, Holes, Soil, Sand, Snow, Gravel, Lava, Stone, Mudstone, Earth

Browse the dropdown in the plugin panel to see all of them!

## ✅ Quick Checklist

Before you start, verify:

- [ ] Plugin is **enabled** in Project Settings → Plugins
- [ ] Your scene has the **world node** with world.gd script
- [ ] The world node has **display_tilemap1-4** assigned
- [ ] The tilemaps have **valid TileSets** configured
- [ ] You're in the **viewport** (not another panel)

## 🚀 First Painting Session

```
1. Enable Paint Mode ✓
2. Select "Dirt_Tan" from dropdown
3. Click a few tiles in the viewport
4. Scroll down to "Grass"
5. Click more tiles
6. Watch the autotiling work!
7. Scroll through more terrains and paint
8. Uncheck Paint Mode when done
```

## 🐛 Troubleshooting

**"Plugin doesn't appear in Project Settings"**
- Restart Godot
- Verify `addons/lpc_autotiler/plugin.cfg` exists

**"Paint Mode is on but clicking does nothing"**
- Make sure mouse is **over the viewport** (not UI panels)
- Verify **display_tilemaps have TileSets** assigned
- Check that **Paint Mode checkbox is checked** ✓

**"Terrain names look wrong"**
- Ensure `world.gd` and `plugin.gd` have same TERRAIN_NAMES array
- They should already match, but check if customized

## 📖 Where to Go Next

### Just Want to Paint?
→ Read **`QUICK_REFERENCE.md`**

### Want Detailed Setup?
→ Read **`PLUGIN_INSTALLATION.md`**

### Need Advanced Usage?
→ Read **`addons/lpc_autotiler/SETUP_GUIDE.md`**

### Want to Extend the Plugin?
→ Read **`addons/lpc_autotiler/API_REFERENCE.md`**

### Curious About Architecture?
→ Read **`addons/lpc_autotiler/ARCHITECTURE.md`**

## 🎯 What's New vs Old @tool Mode

| Feature | Old (@tool) | New (Plugin) |
|---------|-----------|-----------|
| Paint Mode | Requires export var toggle | One-click checkbox |
| UI | Manual setup required | Automatic panel |
| Terrain Select | Manual cycling | Dropdown + scroll |
| Multi-Scene | Limited | Works seamlessly |
| Performance | Always running | Zero overhead when off |
| Distribution | Part of script | Shareable addon |

## 💡 Pro Tips

✨ **Rapid Terrain Selection**
- Use scroll wheel to cycle through terrains
- Click dropdown for direct selection
- Both methods work perfectly!

✨ **Keep Paint Mode On**
- Paint Mode persists when switching between scenes
- You can paint multiple scenes without re-enabling

✨ **Automatic Autotiling**
- The plugin automatically handles all neighbor tiles
- No manual adjustments needed - it just works!

✨ **Works with Any Scene**
- Add this plugin to any compatible world script
- It auto-detects your world node
- Switch between scenes seamlessly

## 🔧 One-Time Setup (Already Done!)

Your `world.gd` has been updated to include:

```gdscript
# Store tilemaps as metadata for the plugin to access
set_meta("display_tilemap1", display_tilemap1)
set_meta("display_tilemap2", display_tilemap2)
set_meta("display_tilemap3", display_tilemap3)
set_meta("display_tilemap4", display_tilemap4)
```

This is **already added**, so no action needed! The plugin can now find your tilemaps automatically.

## 📦 What Was Created

```
Your Project/
├── addons/
│   └── lpc_autotiler/
│       ├── plugin.cfg           ← Plugin metadata
│       ├── plugin.gd            ← Main plugin (380+ lines)
│       ├── README.md            ← Full docs
│       ├── SETUP_GUIDE.md       ← Setup & workflow
│       ├── API_REFERENCE.md     ← Developer API
│       └── ARCHITECTURE.md      ← System design
├── world.gd                     ← Updated script
├── QUICK_REFERENCE.md           ← TL;DR version
├── PLUGIN_INSTALLATION.md       ← Detailed setup
├── IMPLEMENTATION_SUMMARY.md    ← What was done
└── START_HERE.md               ← This file!
```

## 🎓 Learning Path

**If you have 1 minute:**
- Skim this file
- Jump to QUICK_REFERENCE.md

**If you have 5 minutes:**
- Read PLUGIN_INSTALLATION.md
- Enable the plugin
- Try painting once

**If you have 15 minutes:**
- Read SETUP_GUIDE.md
- Enable plugin
- Paint for a few minutes
- Explore terrain types

**If you want to master it:**
- Read all documentation files in order
- Study ARCHITECTURE.md for deep understanding
- Read API_REFERENCE.md for customization

## ❓ FAQ

**Q: Does this replace the old @tool mode?**
A: Yes! The plugin provides everything the @tool mode did, plus more. The old @tool functions can be safely removed if desired.

**Q: Can I use this with other scenes?**
A: Yes! Any scene with a compatible world script. The plugin auto-detects it.

**Q: Will this affect my game performance?**
A: No! The plugin only runs in the editor, and only when Paint Mode is enabled.

**Q: Can I customize terrains?**
A: Yes! Edit the TerrainType enum in both plugin.gd and world.gd, add your terrain names, and update the tileset mappings.

**Q: Is the source code included?**
A: Yes! Full plugin source is in `addons/lpc_autotiler/plugin.gd` - fully documented and customizable.

## 🎉 You're Ready!

Everything is set up and ready to go. 

**Next Step**: Enable the plugin and start painting! 🚀

---

## 📞 Need Help?

1. **Quick answers** → See QUICK_REFERENCE.md
2. **Installation issues** → See PLUGIN_INSTALLATION.md  
3. **Usage questions** → See SETUP_GUIDE.md
4. **Technical questions** → See API_REFERENCE.md
5. **How it works** → See ARCHITECTURE.md

**All documentation is included in your project!**

---

Happy painting! 🎨

*LPC Autotiler Plugin v1.0*  
*Built for Godot 4.5+*

