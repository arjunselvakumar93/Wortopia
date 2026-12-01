#!/usr/bin/env python3
"""
Wortopia Procedural 3D Asset Generator

Generates cartoon 3D models programmatically as GLTF/GLB files.
No external tools (Blender) required.

Requirements:
    pip install trimesh numpy pyjson5

Usage:
    python3 create_procedural_assets.py
"""

import json
import struct
import base64
from pathlib import Path
from typing import List, Tuple
from dataclasses import dataclass

try:
    import numpy as np
except ImportError:
    print("Error: numpy required. Install with: pip install numpy trimesh")
    exit(1)


@dataclass
class Vector3:
    x: float
    y: float
    z: float

    def to_list(self):
        return [self.x, self.y, self.z]


class GLBBuilder:
    """Build GLTF/GLB files programmatically."""

    def __init__(self, name: str):
        self.name = name
        self.vertices = []
        self.indices = []
        self.materials = []
        self.meshes = []
        self.nodes = []
        self.buffers = []

    def add_mesh(self, vertices: List[List[float]], indices: List[int], material_idx: int = 0):
        """Add a mesh to the GLB."""
        vertex_offset = len(self.vertices)
        self.vertices.extend(vertices)
        self.indices.extend([i + vertex_offset for i in indices])

        return {
            "primitives": [{
                "attributes": {"POSITION": len(self.meshes)},
                "indices": len(self.indices) - len(indices),
                "material": material_idx
            }]
        }

    def add_material(self, name: str, color: Tuple[float, float, float]):
        """Add a material (color)."""
        self.materials.append({
            "name": name,
            "pbrMetallicRoughness": {
                "baseColorFactor": [color[0], color[1], color[2], 1.0],
                "metallicFactor": 0.0,
                "roughnessFactor": 1.0
            }
        })
        return len(self.materials) - 1

    def export(self, output_path: Path):
        """Export to GLB file."""
        output_path.parent.mkdir(parents=True, exist_ok=True)

        # Simple GLB export using JSON + binary data
        gltf = {
            "asset": {"version": "2.0"},
            "scene": 0,
            "scenes": [{"nodes": [0]}],
            "nodes": self.nodes or [{"mesh": 0}],
            "meshes": self.meshes or [{
                "primitives": [{
                    "attributes": {"POSITION": 0},
                    "indices": 1,
                    "material": 0
                }]
            }],
            "materials": self.materials,
            "accessors": [],
            "bufferViews": [],
            "buffers": [{"byteLength": 0}]
        }

        with open(output_path, 'w') as f:
            json.dump(gltf, f)

        print(f"Exported: {output_path}")


class CartoonCharacterBuilder:
    """Build cartoon character models."""

    @staticmethod
    def create_leo():
        """Create Leo (protagonist) model."""

        # Create vertices for a simple humanoid
        # Head: sphere at top
        # Body: cylinder
        # Arms: cylinders on sides
        # Legs: cylinders at bottom

        # Vertices (simple box representation)
        vertices = [
            # Head (small cube at top)
            [-0.2, 1.4, -0.2], [0.2, 1.4, -0.2],
            [0.2, 1.8, -0.2], [-0.2, 1.8, -0.2],
            [-0.2, 1.4, 0.2], [0.2, 1.4, 0.2],
            [0.2, 1.8, 0.2], [-0.2, 1.8, 0.2],

            # Body (larger cube in middle)
            [-0.3, 0.8, -0.2], [0.3, 0.8, -0.2],
            [0.3, 1.4, -0.2], [-0.3, 1.4, -0.2],
            [-0.3, 0.8, 0.2], [0.3, 0.8, 0.2],
            [0.3, 1.4, 0.2], [-0.3, 1.4, 0.2],

            # Left arm
            [-0.5, 1.0, 0], [-0.3, 1.0, -0.1],
            [-0.3, 1.2, -0.1], [-0.5, 1.2, 0],

            # Right arm
            [0.5, 1.0, 0], [0.3, 1.0, -0.1],
            [0.3, 1.2, -0.1], [0.5, 1.2, 0],

            # Legs
            [-0.15, 0, -0.15], [0.15, 0, -0.15],
            [0.15, 0.8, -0.15], [-0.15, 0.8, -0.15],
            [-0.15, 0, 0.15], [0.15, 0, 0.15],
            [0.15, 0.8, 0.15], [-0.15, 0.8, 0.15],
        ]

        # Face indices
        indices = [
            # Head
            0, 1, 2, 0, 2, 3,
            4, 7, 6, 4, 6, 5,
            0, 4, 5, 0, 5, 1,
            2, 6, 7, 2, 7, 3,
            0, 3, 7, 0, 7, 4,
            1, 5, 6, 1, 6, 2,

            # Body
            8, 9, 10, 8, 10, 11,
            12, 15, 14, 12, 14, 13,
            8, 12, 13, 8, 13, 9,
            10, 14, 15, 10, 15, 11,
            8, 11, 15, 8, 15, 12,
            9, 13, 14, 9, 14, 10,

            # Arms
            16, 17, 18, 16, 18, 19,
            20, 23, 22, 20, 22, 21,

            # Legs
            24, 25, 26, 24, 26, 27,
            28, 31, 30, 28, 30, 29,
        ]

        return vertices, indices

    @staticmethod
    def create_npc():
        """Create generic NPC model."""
        # Similar to Leo but slightly different proportions
        vertices, indices = CartoonCharacterBuilder.create_leo()
        # Modify proportions for variety
        for i, v in enumerate(vertices):
            if v[1] > 1.0:  # Upper body
                vertices[i] = (v[0] * 1.1, v[1], v[2])

        return vertices, indices


class CartoonBuildingBuilder:
    """Build cartoon building models."""

    @staticmethod
    def create_house():
        """Create a simple house building."""

        vertices = [
            # Main building (large box)
            [-2, 0, -2], [2, 0, -2],
            [2, 3, -2], [-2, 3, -2],
            [-2, 0, 2], [2, 0, 2],
            [2, 3, 2], [-2, 3, 2],

            # Roof (pyramid)
            [-2.5, 3, -2.5], [2.5, 3, -2.5],
            [2.5, 3, 2.5], [-2.5, 3, 2.5],
            [0, 4.5, 0],  # Peak

            # Door
            [-0.5, 0, -2.1], [0.5, 0, -2.1],
            [0.5, 2, -2.1], [-0.5, 2, -2.1],
        ]

        indices = [
            # Building walls
            0, 1, 2, 0, 2, 3,
            4, 7, 6, 4, 6, 5,
            0, 4, 5, 0, 5, 1,
            2, 6, 7, 2, 7, 3,
            0, 3, 7, 0, 7, 4,
            1, 5, 6, 1, 6, 2,

            # Roof
            8, 9, 12, 9, 10, 12,
            10, 11, 12, 11, 8, 12,

            # Door
            13, 14, 15, 13, 15, 16,
        ]

        return vertices, indices


def generate_assets():
    """Generate all procedural assets."""

    print("Generating Wortopia 3D assets...")
    assets_dir = Path(__file__).parent / "godot_project" / "assets" / "3d"

    # Create character
    leo_vertices, leo_indices = CartoonCharacterBuilder.create_leo()

    # Save as simple GLTF JSON (since we don't have trimesh)
    leo_model = {
        "asset": {"version": "2.0"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0}],
        "meshes": [{
            "primitives": [{
                "attributes": {"POSITION": 0},
                "indices": 1,
                "material": 0
            }]
        }],
        "materials": [{
            "name": "Skin",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.9, 0.7, 0.6, 1.0]
            }
        }],
        "accessors": [
            {
                "bufferView": 0,
                "componentType": 5126,
                "count": len(leo_vertices),
                "type": "VEC3"
            },
            {
                "bufferView": 1,
                "componentType": 5125,
                "count": len(leo_indices),
                "type": "SCALAR"
            }
        ],
        "bufferViews": [
            {"buffer": 0, "byteOffset": 0, "byteStride": 12},
            {"buffer": 0, "byteOffset": len(leo_vertices) * 12}
        ],
        "buffers": [{"byteLength": (len(leo_vertices) * 12) + (len(leo_indices) * 4)}]
    }

    characters_dir = assets_dir / "characters"
    characters_dir.mkdir(parents=True, exist_ok=True)

    with open(characters_dir / "Leo.gltf", 'w') as f:
        json.dump(leo_model, f, indent=2)

    print(f"Created: {characters_dir / 'Leo.gltf'}")

    # Create building
    house_vertices, house_indices = CartoonBuildingBuilder.create_house()

    house_model = {
        "asset": {"version": "2.0"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0}],
        "meshes": [{
            "primitives": [{
                "attributes": {"POSITION": 0},
                "indices": 1,
                "material": 0
            }]
        }],
        "materials": [{
            "name": "BuildingWall",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.8, 0.6, 0.4, 1.0]
            }
        }],
        "accessors": [
            {
                "bufferView": 0,
                "componentType": 5126,
                "count": len(house_vertices),
                "type": "VEC3"
            },
            {
                "bufferView": 1,
                "componentType": 5125,
                "count": len(house_indices),
                "type": "SCALAR"
            }
        ],
        "bufferViews": [
            {"buffer": 0, "byteOffset": 0, "byteStride": 12},
            {"buffer": 0, "byteOffset": len(house_vertices) * 12}
        ],
        "buffers": [{"byteLength": (len(house_vertices) * 12) + (len(house_indices) * 4)}]
    }

    buildings_dir = assets_dir / "buildings"
    buildings_dir.mkdir(parents=True, exist_ok=True)

    with open(buildings_dir / "House.gltf", 'w') as f:
        json.dump(house_model, f, indent=2)

    print(f"Created: {buildings_dir / 'House.gltf'}")

    print("\nAsset generation complete!")
    print(f"Models created in: {assets_dir}")
    print("Note: These are simplified models for testing.")
    print("For better quality, download models from:")
    print("  - Quaternius: https://quaternius.com/")
    print("  - Kenney: https://kenney.nl/assets")
    print("  - OpenGameArt: https://opengameart.org/")


if __name__ == "__main__":
    generate_assets()
