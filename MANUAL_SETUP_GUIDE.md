# Wortopia 3D Migration — Manual Setup Guide

**For when automated downloads aren't available**

---

## Quick Start

This guide helps you complete the Wortopia 3D migration when network-based Godot installation isn't possible.

### Prerequisites
- Godot 4.3+ (download manually from https://godotengine.org/)
- Python 3.9+
- Blender 3.6+ (optional, for model customization)
- Git

---

## Step 1: Install Godot 4.3

### Windows
1. Visit https://godotengine.org/download/windows
2. Download "Godot Engine 4.3 — Standard (.exe)" (~90-100 MB)
3. Run the installer or execute `Godot_v4.3-stable_win64.exe`
4. Add to PATH or note the installation folder

### macOS
```bash
# Using Homebrew
brew install godot

# Or download manually from https://godotengine.org/download/macos
```

### Linux
```bash
# Ubuntu/Debian
sudo apt-get install godot

# Or download from https://godotengine.org/download/linux
```

---

## Step 2: Open Project in Godot

1. Launch Godot 4.3
2. Click **"Open"** in the Project Manager
3. Navigate to: `Wortopia/godot_project/`
4. Select `project.godot` and click **"Open"**
5. Wait for Godot to import scenes and scripts

**Expected output:** Godot opens with the main_menu scene visible

---

## Step 3: Acquire 3D Models

The game currently has placeholder models. For better quality, download from free sources:

### Quick Start (Use Procedural Assets)
```bash
# Already generated in godot_project/assets/3d/
# - characters/Leo.gltf
# - buildings/House.gltf

# These are placeholder models for testing
# Replace with better models from below
```

### Option A: Download from Quaternius (Recommended)

1. Visit https://quaternius.com/
2. Download free models:
   - **Characters:** Humanoid male character
   - **Buildings:** Cottage, House, Shop
   - **Props:** Trees, Benches, Lampposts
3. Place in `godot_project/assets/3d/import/`
4. Convert to GLTF if needed using Blender

```bash
# To convert FBX to GLTF using Blender:
blender --background model.fbx --python - << 'EOF'
import bpy
bpy.ops.import_scene.fbx(filepath="model.fbx")
bpy.ops.export_scene.gltf(filepath="model.glb", export_format="GLB")
EOF
```

### Option B: Download from Kenney

1. Visit https://kenney.nl/assets
2. Download "Game Assets" bundle
3. Look for:
   - Character models
   - Building packs
   - Furniture & Props
   - Nature & Plants
4. Place in `godot_project/assets/3d/import/`

### Option C: Download from OpenGameArt

1. Visit https://opengameart.org/
2. Search for "cartoon character" or "low-poly buildings"
3. Filter by license: CC0, CC-BY, CC-BY-SA
4. Download desired models

### Option D: Create in Blender

If none of the above work:

```bash
# Use the Blender asset generation script
python3 generate_3d_assets.py
# Or open Blender and run interactively:
blender --python generate_3d_assets.py
```

---

## Step 4: Import Models into Godot

For each model (Leo, buildings, props):

1. **In Godot Editor:**
   - Right-click `godot_project/assets/3d/characters/`
   - Select "Show in Explorer"
   - Paste GLTF files here

2. **Or via Command Line:**
   ```bash
   cp model.glb godot_project/assets/3d/characters/
   ```

3. **Godot Auto-Import:**
   - Godot automatically imports GLTF files
   - Check `.godot/imported/` folder for confirmation

---

## Step 5: Create Character Scenes

For each NPC, create an instance:

1. **In Godot Editor:**
   - Open `scenes/game.tscn`
   - Right-click **NPCContainer** → "Add Child Node"
   - Create **Node3D** named "Leo"
   - Attach script `scripts/NPCTemplate.gd`

2. **Or via Editor:**
   - Right-click **NPCContainer**
   - "Instantiate Child Scene" → Select character GLTF
   - Configure position, name, ID in inspector

---

## Step 6: Build & Export

### Test in Godot Editor

```bash
# Press F5 in Godot or:
godot --path godot_project
```

Expected: Game launches with:
- Main menu visible
- Can click "New Game"
- Leo spawns in town center
- Can move with WASD/Arrow Keys
- Can interact with NPCs with E

### Export to HTML5

```bash
# Windows
./build_game.bat

# macOS/Linux  
bash build_game.sh
```

This creates: `docs/index.html` (ready for browser)

**Or manually in Godot Editor:**
1. Project → Export Project
2. Select "Web" preset
3. Click "Export"
4. Save as `docs/index.html`

---

## Step 7: Deploy to GitHub Pages

```bash
git add -A
git commit -m "Build: 3D Godot export for browser"
git push origin main
```

The game deploys automatically to:  
**https://arjunselvakumar93.github.io/Wortopia/**

(Wait 2-3 minutes for GitHub Pages to rebuild)

---

## Troubleshooting

### "Godot command not found"
- **Windows:** Add Godot to PATH or use full exe path
- **Mac/Linux:** Use `which godot` to verify installation

### "GLTF model not visible"
1. Check file exists: `godot_project/assets/3d/characters/Leo.glb`
2. Verify in Godot: FileSystem tab should show it
3. Check script: Ensure MeshInstance3D references correct file

### "Blank screen on startup"
1. Check main scene: Project Settings → "Main Scene" → Should be `main_menu.tscn`
2. Verify export: `docs/index.html` should contain game code
3. Browser console: Press F12, check for errors

### "Audio not playing"
1. Check file paths in `DialogueUI.gd`
2. Place audio files in `godot_project/assets/audio/german/`
3. Test audio plays: Can use any .ogg or .mp3 format

### "Export fails"
1. Ensure `export_presets.cfg` exists
2. Run from project root: `cd wortopia && godot --headless --export-release "Web" docs/index.html`
3. Check Godot version: `godot --version` should be 4.3+

---

## Development Workflow

### Local Testing
```bash
# Terminal 1: Run HTTP server
python3 -m http.server --directory docs 8000

# Terminal 2: Open browser
# Visit http://localhost:8000
```

### Regular Build Cycle
```bash
# Edit scripts/scenes
# In Godot Editor:
#   - Make changes
#   - Press F5 to test
#   - Verify in-editor

# When ready to deploy:
./build_game.bat (Windows)
# or
bash build_game.sh (Mac/Linux)

# Test in browser at http://localhost:8000
git push  # Auto-deploys to GitHub Pages
```

---

## Next Milestones

### Immediate (Next 2 hours)
- [ ] Download Godot 4.3
- [ ] Import 3D character models
- [ ] Build towns with buildings
- [ ] Test movement and camera

### Short-term (Next day)
- [ ] Configure character animations
- [ ] Place NPCs in town
- [ ] Test NPC interactions
- [ ] Deploy first playable 3D build

### Medium-term (Next week)
- [ ] Add dialogue content
- [ ] Implement mission system
- [ ] Add learning content
- [ ] Polish visuals

### Long-term (Ongoing)
- [ ] German audio integration
- [ ] Advanced animations
- [ ] Weather/day-night system
- [ ] Backend AI tutoring

---

## Resources

### Documentation
- [Godot 4 Manual](https://docs.godotengine.org/en/stable/index.html)
- [3D Basics](https://docs.godotengine.org/en/stable/features/3d/index.html)
- [Web Export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

### Asset Sources
- **Free Models:** https://quaternius.com/, https://kenney.nl/, https://opengameart.org/
- **Audio:** https://freesound.org/, https://www.zapsplat.com/

### Learning Games Examples
- Animal Crossing New Horizons
- Disney Dreamlight Valley
- Duolingo

---

## Support

If you get stuck:

1. **Check Recent Git Commits**
   - `git log --oneline` shows what changed
   - `git show <commit>` shows the diff

2. **Check Error Messages**
   - Godot console (bottom of editor)
   - Browser console (F12 → Console tab)
   - Build logs in terminal

3. **Verify File Structure**
   ```bash
   find godot_project -type f -name "*.gd" -o -name "*.tscn"
   # Should show all scripts and scenes
   ```

4. **Test Minimal Example**
   - Create simple scene with ColorRect
   - Add Label with text "Hello"
   - Save and test to verify Godot works

---

**Questions?** Check the docs/ folder for detailed design documents.

**Ready to start?** Open Godot and begin with Step 2 above!
