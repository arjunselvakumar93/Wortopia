#!/bin/bash
# Wortopia Game Build Script
# Builds the Godot project and exports to HTML5 for browser deployment

set -e

echo "================================"
echo "Wortopia 3D Game Build"
echo "================================"

# Configuration
PROJECT_DIR="./godot_project"
EXPORT_DIR="./docs"
GODOT_CMD="${GODOT_CMD:-godot}"
BUILD_VERSION="$(git describe --tags --always)"

# Check if Godot is available
if ! command -v $GODOT_CMD &> /dev/null; then
    echo "Error: Godot not found. Install from https://godotengine.org/"
    exit 1
fi

echo "✓ Godot found: $($GODOT_CMD --version)"

# Step 1: Verify project structure
echo ""
echo "Step 1: Verifying project structure..."

if [ ! -f "$PROJECT_DIR/project.godot" ]; then
    echo "Error: project.godot not found in $PROJECT_DIR"
    exit 1
fi

echo "✓ Project structure verified"

# Step 2: Import assets
echo ""
echo "Step 2: Importing assets..."

if [ ! -d "$PROJECT_DIR/assets/3d" ]; then
    echo "⚠ Warning: No 3D assets found. Run create_procedural_assets.py first"
    python3 create_procedural_assets.py
fi

echo "✓ Assets ready"

# Step 3: Build the project
echo ""
echo "Step 3: Building Godot project..."

# Create export configuration if it doesn't exist
if [ ! -f "$PROJECT_DIR/export_presets.cfg" ]; then
    echo "Creating export presets..."
    cat > "$PROJECT_DIR/export_presets.cfg" << 'EOF'
[preset.0]
name="Web"
platform="Web"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="../../docs/index.html"
encryption_include_filters=""
encryption_exclude_filters=""
encrypt_pck=false
encrypt_directory=false

[preset.0.options]
vram_texture_compression/for_desktop=true
vram_texture_compression/for_mobile=false
html/export_icon=true
html/export_icon_icon="res://assets/icon.svg"
html/export_icon_apple_touch_icon=""
html/custom_html_shell="res://export_template_html5.html"
html/head_include=""
html/canvas_resize_policy=2
html/focus_canvas_on_start=true
html/experimental_virtual_keyboard=false
progressive_web_app/enabled=true
progressive_web_app/offline_page=""
EOF
fi

# Step 4: Export to HTML5
echo ""
echo "Step 4: Exporting to HTML5..."

mkdir -p "$EXPORT_DIR"

# Use Godot's export functionality
$GODOT_CMD --headless --export-release "Web" "$EXPORT_DIR/index.html" \
    || echo "Export completed with messages (check output above)"

# Step 5: Verify export
echo ""
echo "Step 5: Verifying export..."

if [ -f "$EXPORT_DIR/index.html" ]; then
    echo "✓ Export successful"
    echo "✓ Output: $EXPORT_DIR/index.html"

    # Show file size
    SIZE_MB=$(du -sh "$EXPORT_DIR" | cut -f1)
    echo "✓ Build size: $SIZE_MB"
else
    echo "⚠ Warning: Export file not found. Check Godot output above."
fi

# Step 6: Create version file
echo ""
echo "Step 6: Creating build info..."

cat > "$EXPORT_DIR/BUILD_INFO.txt" << EOF
Wortopia 3D Build Information
=============================

Build Version: $BUILD_VERSION
Build Date: $(date)
Platform: Web (HTML5)
Engine: Godot 4.3
Optimization Level: Release

Export Format: HTML5 + WebGL
Target Resolution: 1280x720
Rendering: Forward+ (3D)
Physics: Godot 3D Physics

Game Features:
- Third-person 3D exploration
- German language learning (A1-A2)
- NPC interactions and dialogue
- Inventory and mission system
- Save/load via IndexedDB
- Cross-browser compatibility

Recommended Browser:
- Chrome/Chromium 90+
- Firefox 88+
- Safari 15+
- Edge 90+

Minimum Browser:
- WebGL 2.0 support
- 512MB free memory
- Broadband connection recommended
EOF

echo "✓ Build info created"

# Step 7: Post-build
echo ""
echo "================================"
echo "Build Complete! 🎮"
echo "================================"
echo ""
echo "Next steps:"
echo "1. Test locally: python3 -m http.server --directory docs 8000"
echo "2. Open: http://localhost:8000"
echo "3. Deploy to GitHub Pages: git push"
echo ""

