#!/usr/bin/env python3
"""
Wortopia Enhanced Procedural 3D Asset Generator

Generates higher-quality 3D models with better geometry.
"""

import json
import math
from pathlib import Path

def create_gltf_model(vertices, faces, materials, name="Model"):
    """Create a minimal GLTF 2.0 model."""

    # Flatten vertices
    flat_vertices = []
    for v in vertices:
        flat_vertices.extend(v)

    # Flatten faces
    flat_indices = []
    for face in faces:
        flat_indices.extend(face)

    # Create vertex data as base64
    import struct
    vertex_bytes = struct.pack(f"{len(flat_vertices)}f", *flat_vertices)
    indices_bytes = struct.pack(f"{len(flat_indices)}I", *flat_indices)

    combined_data = vertex_bytes + indices_bytes
    import base64
    base64_data = base64.b64encode(combined_data).decode('ascii')

    gltf = {
        "asset": {"version": "2.0", "generator": "Wortopia Asset Generator"},
        "scene": 0,
        "scenes": [{
            "nodes": [0]
        }],
        "nodes": [{
            "mesh": 0,
            "translation": [0, 0, 0]
        }],
        "meshes": [{
            "primitives": [{
                "attributes": {"POSITION": 0},
                "indices": 1,
                "material": 0
            }],
            "name": name
        }],
        "materials": materials,
        "accessors": [
            {
                "bufferView": 0,
                "componentType": 5126,
                "count": len(vertices),
                "max": [5, 5, 5],
                "min": [-5, -5, -5],
                "type": "VEC3"
            },
            {
                "bufferView": 1,
                "componentType": 5125,
                "count": len(flat_indices),
                "type": "SCALAR"
            }
        ],
        "bufferViews": [
            {
                "buffer": 0,
                "byteLength": len(vertex_bytes),
                "byteOffset": 0,
                "byteStride": 12,
                "target": 34962
            },
            {
                "buffer": 0,
                "byteLength": len(indices_bytes),
                "byteOffset": len(vertex_bytes),
                "target": 34963
            }
        ],
        "buffers": [{
            "byteLength": len(combined_data),
            "uri": f"data:application/octet-stream;base64,{base64_data}"
        }]
    }

    return gltf


def create_leo_character():
    """Create an enhanced Leo character model."""

    vertices = [
        # Head (cube with rounded appearance)
        [-0.25, 1.5, -0.25], [0.25, 1.5, -0.25],
        [0.25, 1.9, -0.25], [-0.25, 1.9, -0.25],
        [-0.25, 1.5, 0.25], [0.25, 1.5, 0.25],
        [0.25, 1.9, 0.25], [-0.25, 1.9, 0.25],

        # Torso (larger cylinder-like)
        [-0.35, 0.9, -0.25], [0.35, 0.9, -0.25],
        [0.35, 1.5, -0.25], [-0.35, 1.5, -0.25],
        [-0.35, 0.9, 0.25], [0.35, 0.9, 0.25],
        [0.35, 1.5, 0.25], [-0.35, 1.5, 0.25],

        # Left arm
        [-0.6, 1.2, 0], [-0.35, 1.2, -0.08],
        [-0.35, 0.8, -0.08], [-0.6, 0.8, 0],

        # Right arm
        [0.6, 1.2, 0], [0.35, 1.2, -0.08],
        [0.35, 0.8, -0.08], [0.6, 0.8, 0],

        # Left leg
        [-0.15, 0, -0.15], [0.0, 0, -0.15],
        [0.0, 0.9, -0.15], [-0.15, 0.9, -0.15],

        # Right leg
        [0.0, 0, -0.15], [0.15, 0, -0.15],
        [0.15, 0.9, -0.15], [0.0, 0.9, -0.15],
    ]

    faces = [
        # Head faces
        [0, 1, 2], [0, 2, 3], [4, 7, 6], [4, 6, 5],
        [0, 4, 5], [0, 5, 1], [2, 6, 7], [2, 7, 3],
        [0, 3, 7], [0, 7, 4], [1, 5, 6], [1, 6, 2],

        # Torso faces
        [8, 9, 10], [8, 10, 11], [12, 15, 14], [12, 14, 13],
        [8, 12, 13], [8, 13, 9], [10, 14, 15], [10, 15, 11],

        # Arms
        [16, 17, 18], [16, 18, 19],
        [20, 23, 22], [20, 22, 21],

        # Legs
        [24, 25, 26], [24, 26, 27],
        [28, 31, 30], [28, 30, 29],
    ]

    materials = [{
        "name": "LeoSkin",
        "pbrMetallicRoughness": {
            "baseColorFactor": [0.95, 0.75, 0.65, 1.0],
            "metallicFactor": 0.0,
            "roughnessFactor": 0.9
        }
    }]

    return create_gltf_model(vertices, faces, materials, "Leo")


def create_house_building():
    """Create an enhanced house/apartment building."""

    vertices = [
        # Main walls (larger cube)
        [-3, 0, -2.5], [3, 0, -2.5],
        [3, 3.5, -2.5], [-3, 3.5, -2.5],
        [-3, 0, 2.5], [3, 0, 2.5],
        [3, 3.5, 2.5], [-3, 3.5, 2.5],

        # Roof base
        [-3.3, 3.5, -2.8], [3.3, 3.5, -2.8],
        [3.3, 3.5, 2.8], [-3.3, 3.5, 2.8],
        [0, 5, 0],  # Roof peak

        # Door
        [-0.6, 0, -2.6], [0.6, 0, -2.6],
        [0.6, 2.2, -2.6], [-0.6, 2.2, -2.6],

        # Window 1
        [-2, 2, -2.6], [-1, 2, -2.6],
        [-1, 3, -2.6], [-2, 3, -2.6],

        # Window 2
        [1, 2, -2.6], [2, 2, -2.6],
        [2, 3, -2.6], [1, 3, -2.6],
    ]

    faces = [
        # Main building walls
        [0, 1, 2], [0, 2, 3], [4, 7, 6], [4, 6, 5],
        [0, 4, 5], [0, 5, 1], [2, 6, 7], [2, 7, 3],
        [0, 3, 7], [0, 7, 4], [1, 5, 6], [1, 6, 2],

        # Roof
        [8, 9, 12], [9, 10, 12], [10, 11, 12], [11, 8, 12],

        # Door
        [13, 14, 15], [13, 15, 16],

        # Windows
        [17, 18, 19], [17, 19, 20],
        [21, 22, 23], [21, 23, 24],
    ]

    materials = [
        {
            "name": "BrickWall",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.85, 0.65, 0.45, 1.0],
                "metallicFactor": 0.0,
                "roughnessFactor": 0.95
            }
        },
        {
            "name": "RoofTile",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.65, 0.15, 0.15, 1.0],
                "metallic Factor": 0.0,
                "roughnessFactor": 0.85
            }
        }
    ]

    return create_gltf_model(vertices, faces, materials, "House")


def create_tree():
    """Create a simple tree."""

    vertices = [
        # Trunk (cube)
        [-0.3, 0, -0.3], [0.3, 0, -0.3],
        [0.3, 3, -0.3], [-0.3, 3, -0.3],
        [-0.3, 0, 0.3], [0.3, 0, 0.3],
        [0.3, 3, 0.3], [-0.3, 3, 0.3],

        # Foliage (sphere approximation - cube)
        [-2, 2.5, -2], [2, 2.5, -2],
        [2, 5.5, -2], [-2, 5.5, -2],
        [-2, 2.5, 2], [2, 2.5, 2],
        [2, 5.5, 2], [-2, 5.5, 2],
    ]

    faces = [
        # Trunk
        [0, 1, 2], [0, 2, 3], [4, 7, 6], [4, 6, 5],
        [0, 4, 5], [0, 5, 1], [2, 6, 7], [2, 7, 3],

        # Foliage
        [8, 9, 10], [8, 10, 11], [12, 15, 14], [12, 14, 13],
        [8, 12, 13], [8, 13, 9], [10, 14, 15], [10, 15, 11],
    ]

    materials = [
        {
            "name": "TreeTrunk",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.4, 0.2, 0.0, 1.0],
                "metallicFactor": 0.0,
                "roughnessFactor": 0.95
            }
        },
        {
            "name": "TreeFoliage",
            "pbrMetallicRoughness": {
                "baseColorFactor": [0.2, 0.6, 0.1, 1.0],
                "metallicFactor": 0.0,
                "roughnessFactor": 0.85
            }
        }
    ]

    return create_gltf_model(vertices, faces, materials, "Tree")


def generate_all():
    """Generate all models."""

    base_path = Path(__file__).parent / "godot_project" / "assets" / "3d"

    models = [
        ("characters/Leo.gltf", create_leo_character()),
        ("buildings/House.gltf", create_house_building()),
        ("props/Tree.gltf", create_tree()),
    ]

    for path, model in models:
        file_path = base_path / path
        file_path.parent.mkdir(parents=True, exist_ok=True)

        with open(file_path, 'w') as f:
            json.dump(model, f, indent=2)

        print(f"Created: {file_path}")


if __name__ == "__main__":
    generate_all()
    print("\n✓ Enhanced assets generated")
