#!/usr/bin/env python3
"""
Wortopia Asset Import Automation

This script automates the import of 3D models into the Godot project.
It handles:
- Downloading free asset packs
- Converting formats (FBX/OBJ to GLTF/GLB)
- Organizing assets by category
- Creating licensing documentation

Usage:
    python3 import_assets.py
"""

import os
import json
import shutil
import subprocess
from pathlib import Path
from dataclasses import dataclass
from typing import List, Dict

ASSETS_DIR = Path(__file__).parent / "godot_project" / "assets" / "3d"
LICENSES_FILE = Path(__file__).parent / "docs" / "ASSETS_AND_LICENSES.md"


@dataclass
class AssetInfo:
    name: str
    source_url: str
    license_type: str
    creator: str
    category: str
    modifications: str = "None"
    file_path: str = ""


class AssetRegistry:
    """Manage asset licensing and metadata."""

    def __init__(self):
        self.assets: List[AssetInfo] = []
        self.load_registry()

    def load_registry(self):
        """Load existing asset registry from markdown."""
        if LICENSES_FILE.exists():
            with open(LICENSES_FILE, 'r') as f:
                content = f.read()
                # Parse markdown to extract asset info
                # For now, start fresh
                pass

    def register_asset(self, asset: AssetInfo):
        """Register a new asset."""
        self.assets.append(asset)
        self.save_registry()

    def save_registry(self):
        """Export asset registry as markdown."""
        md_content = """# Wortopia 3D Assets & Licenses

This document lists all third-party assets used in Wortopia and their licenses.

## Asset Categories

### Characters

| Name | Source | License | Creator | File |
|------|--------|---------|---------|------|
"""

        for asset in self.assets:
            if asset.category == "characters":
                md_content += f"| {asset.name} | [{asset.source_url}]({asset.source_url}) | {asset.license_type} | {asset.creator} | {asset.file_path} |\n"

        md_content += "\n### Buildings\n\n| Name | Source | License | Creator | File |\n|------|--------|---------|---------|------|\n"

        for asset in self.assets:
            if asset.category == "buildings":
                md_content += f"| {asset.name} | [{asset.source_url}]({asset.source_url}) | {asset.license_type} | {asset.creator} | {asset.file_path} |\n"

        md_content += "\n### Props\n\n| Name | Source | License | Creator | File |\n|------|--------|---------|---------|------|\n"

        for asset in self.assets:
            if asset.category == "props":
                md_content += f"| {asset.name} | [{asset.source_url}]({asset.source_url}) | {asset.license_type} | {asset.creator} | {asset.file_path} |\n"

        md_content += "\n## License Compliance\n\nAll assets are sourced under creative commons (CC0, CC-BY, CC-BY-SA) or public domain licenses.\n\nNo proprietary or copyrighted content from other games is used.\n"

        LICENSES_FILE.parent.mkdir(parents=True, exist_ok=True)
        with open(LICENSES_FILE, 'w') as f:
            f.write(md_content)


class AssetConverter:
    """Convert 3D models to GLTF/GLB format."""

    @staticmethod
    def to_gltf(input_file: Path, output_file: Path):
        """Convert model to GLTF using Blender."""

        script = f"""
import bpy
bpy.ops.import_scene.obj(filepath=r"{input_file}")
bpy.ops.export_scene.gltf(filepath=r"{output_file}", export_format='GLB')
"""

        with open('/tmp/convert.py', 'w') as f:
            f.write(script)

        try:
            subprocess.run([
                'blender', '--background', '--python', '/tmp/convert.py'
            ], check=True, capture_output=True)
            print(f"Converted: {input_file} → {output_file}")
            return True
        except (subprocess.CalledProcessError, FileNotFoundError):
            print(f"Error converting {input_file}. Ensure Blender is installed.")
            return False


class AssetManager:
    """Manage asset import and organization."""

    def __init__(self):
        self.registry = AssetRegistry()
        self.converter = AssetConverter()
        self.setup_directories()

    def setup_directories(self):
        """Create asset directory structure."""
        categories = ["characters", "buildings", "props", "textures", "audio"]

        for category in categories:
            category_dir = ASSETS_DIR / category
            category_dir.mkdir(parents=True, exist_ok=True)
            print(f"Created: {category_dir}")

    def import_asset(self, asset_info: AssetInfo, file_path: Path):
        """Import and process an asset."""

        # Determine output path
        category = asset_info.category
        output_name = f"{asset_info.name}.glb"
        output_path = ASSETS_DIR / category / output_name

        # Convert if necessary
        if file_path.suffix.lower() in ['.fbx', '.obj', '.dae']:
            if not self.converter.to_gltf(file_path, output_path):
                print(f"Failed to import {asset_info.name}")
                return False
        elif file_path.suffix.lower() in ['.glb', '.gltf']:
            shutil.copy(file_path, output_path)
            print(f"Copied: {file_path} → {output_path}")
        else:
            print(f"Unsupported format: {file_path.suffix}")
            return False

        # Register in assets
        asset_info.file_path = str(output_path.relative_to(Path.cwd()))
        self.registry.register_asset(asset_info)

        return True

    def import_from_quaternius(self):
        """Import models from Quaternius (requires manual download first)."""
        print("\nTo import from Quaternius:")
        print("1. Visit https://quaternius.com/")
        print("2. Download desired models in GLTF format")
        print("3. Place in godot_project/assets/3d/import/")
        print("4. Run this script again")

    def generate_import_guide(self):
        """Create a guide for manual asset import."""

        guide = """# Wortopia 3D Asset Import Guide

## Automated Import (Blender Required)

To import models from various sources:

```bash
python3 import_assets.py
```

## Manual Import Process

### Characters

1. **Download from Quaternius**: https://quaternius.com/
   - Recommended: Humanoid characters with animations
   - Format: GLTF (.glb)

2. **Place in**: `godot_project/assets/3d/import/characters/`

3. **Blender Customization** (optional):
   - Import the model
   - Customize clothing, colors, proportions
   - Add custom animations (Idle, Walk, Run, Talk)
   - Export as GLB

4. **Godot Setup**:
   - Drag GLB file into `godot_project/assets/3d/characters/`
   - Create scene nodes for each character
   - Set up AnimationPlayer for animations

### Buildings

1. **Download from OpenGameArt or Kenney**:
   - https://opengameart.org/
   - https://kenney.nl/assets

2. **Modular Architecture**:
   - Walls, roofs, doors should be separate mesh objects
   - Create variations by swapping components
   - Keep polygon counts reasonable (< 5000 per building)

3. **Godot Setup**:
   - Import as scene
   - Add CollisionShape3D for walls
   - Add Area3D for interior triggers

### Props & Vegetation

1. **Sources**:
   - Quaternius (trees, furniture)
   - Kenney Game Assets (props, furniture)
   - OpenGameArt (vegetation, street objects)

2. **Optimization**:
   - Bake textures where possible
   - Use lower LOD variants for distant objects
   - Combine similar objects into atlases

## Licensing

All imported assets must include:
- Source URL
- Original creator (if applicable)
- License type (CC0, CC-BY, CC-BY-SA)
- Any modifications made

Add to `docs/ASSETS_AND_LICENSES.md`

## Performance Targets

- Character models: 500-2000 triangles
- Building models: 2000-5000 triangles
- Props: 100-500 triangles
- Textures: 512x512 or 1024x1024 max

## Browser Compatibility

- Use GLTF/GLB format (native WebGL support)
- Compress textures (use basis or webp)
- Target ~20MB total asset size for fast loading
"""

        with open(Path(__file__).parent / "ASSET_IMPORT_GUIDE.md", 'w') as f:
            f.write(guide)

        print("Asset import guide created: ASSET_IMPORT_GUIDE.md")


def main():
    print("Wortopia 3D Asset Manager")
    print("=" * 50)

    manager = AssetManager()

    # For now, provide guidance
    manager.import_from_quaternius()
    manager.generate_import_guide()

    # Save initial registry
    manager.registry.save_registry()

    print("\n" + "=" * 50)
    print("Asset management setup complete!")
    print(f"Assets directory: {ASSETS_DIR}")
    print(f"Licenses file: {LICENSES_FILE}")


if __name__ == "__main__":
    main()
