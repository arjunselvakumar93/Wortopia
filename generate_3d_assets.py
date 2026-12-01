#!/usr/bin/env python3
"""
Wortopia 3D Asset Generator

This script generates 3D models for the Wortopia game using Blender.
It creates characters, buildings, interiors, and props in GLTF/GLB format.

Usage:
    blender --background --python generate_3d_assets.py

Requirements:
    - Blender 3.6+ (with Python bpy module)
"""

import bpy
import bmesh
import os
from pathlib import Path
from mathutils import Vector, Matrix

# Configuration
ASSETS_DIR = Path(__file__).parent / "godot_project" / "assets" / "3d"
EXPORT_FORMAT = "glb"  # GLTF binary format for smaller file sizes

class AssetGenerator:
    """Base class for generating 3D assets."""

    def __init__(self, name: str):
        self.name = name
        self.collection = None
        self.objects = []

    def create_collection(self):
        """Create a Blender collection for this asset."""
        self.collection = bpy.data.collections.new(self.name)
        bpy.context.scene.collection.children.link(self.collection)
        return self.collection

    def add_object(self, obj):
        """Add object to this asset's collection."""
        self.collection.objects.link(obj)
        bpy.context.collection.objects.unlink(obj)
        self.objects.append(obj)
        return obj

    def export_glb(self, filename: str = None):
        """Export asset as GLTF binary file."""
        if filename is None:
            filename = f"{self.name}.glb"

        ASSETS_DIR.mkdir(parents=True, exist_ok=True)
        filepath = ASSETS_DIR / filename

        # Select all objects in collection
        for obj in self.objects:
            obj.select_set(True)

        bpy.ops.export_scene.gltf(
            filepath=str(filepath),
            use_selection=True,
            export_format='GLB',
            export_texture_dir=str(ASSETS_DIR),
        )

        print(f"Exported: {filepath}")
        return filepath


class CharacterGenerator(AssetGenerator):
    """Generate humanoid characters."""

    def __init__(self, name: str, **kwargs):
        super().__init__(name)
        self.height = kwargs.get("height", 1.7)
        self.build = kwargs.get("build", "normal")  # normal, slim, stocky
        self.skin_color = kwargs.get("skin_color", (0.9, 0.7, 0.6, 1.0))

    def create_base_body(self):
        """Create a stylized humanoid body."""
        self.create_collection()

        # Head
        head = bpy.data.objects.new(f"{self.name}_Head", bpy.data.meshes.new(f"{self.name}_Head"))
        self.add_object(head)

        # Create UV sphere for head
        bpy.context.view_layer.objects.active = head
        head.select_set(True)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.3, location=(0, self.height - 0.4, 0))
        head = bpy.context.active_object
        self.objects[-1] = head

        # Body (capsule shape)
        body_mesh = bpy.data.meshes.new(f"{self.name}_Body")
        body = bpy.data.objects.new(f"{self.name}_Body", body_mesh)
        self.add_object(body)

        bpy.context.view_layer.objects.active = body
        body.select_set(True)
        bpy.ops.mesh.primitive_cylinder_add(
            radius=0.2,
            depth=0.6,
            location=(0, self.height - 1.0, 0)
        )

        # Arms
        for x_offset in [-0.3, 0.3]:
            arm = bpy.data.objects.new(
                f"{self.name}_Arm_{'L' if x_offset < 0 else 'R'}",
                bpy.data.meshes.new(f"{self.name}_Arm")
            )
            self.add_object(arm)
            bpy.context.view_layer.objects.active = arm
            arm.select_set(True)
            bpy.ops.mesh.primitive_cylinder_add(
                radius=0.1,
                depth=0.8,
                location=(x_offset, self.height - 0.8, 0)
            )

        # Legs
        for x_offset in [-0.1, 0.1]:
            leg = bpy.data.objects.new(
                f"{self.name}_Leg_{'L' if x_offset < 0 else 'R'}",
                bpy.data.meshes.new(f"{self.name}_Leg")
            )
            self.add_object(leg)
            bpy.context.view_layer.objects.active = leg
            leg.select_set(True)
            bpy.ops.mesh.primitive_cylinder_add(
                radius=0.15,
                depth=0.8,
                location=(x_offset, self.height - 1.6, 0)
            )

        # Apply material
        self._apply_material("skin", self.skin_color)

        return self.objects

    def _apply_material(self, name: str, color: tuple):
        """Apply a material to all objects."""
        mat = bpy.data.materials.new(name)
        mat.use_nodes = True
        mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = color

        for obj in self.objects:
            if obj.data.materials:
                obj.data.materials[0] = mat
            else:
                obj.data.materials.append(mat)

    def add_clothing(self, clothing_type: str):
        """Add clothing to the character."""
        # TODO: Implement clothing customization
        pass


class BuildingGenerator(AssetGenerator):
    """Generate buildings and structures."""

    def __init__(self, name: str, **kwargs):
        super().__init__(name)
        self.width = kwargs.get("width", 4.0)
        self.height = kwargs.get("height", 5.0)
        self.depth = kwargs.get("depth", 4.0)
        self.style = kwargs.get("style", "modern")  # modern, traditional, german

    def create_basic_building(self):
        """Create a simple box building with roof and door."""
        self.create_collection()

        # Walls
        wall_mesh = bpy.data.meshes.new(f"{self.name}_Walls")
        wall_obj = bpy.data.objects.new(f"{self.name}_Walls", wall_mesh)
        self.add_object(wall_obj)

        bpy.context.view_layer.objects.active = wall_obj
        wall_obj.select_set(True)

        bpy.ops.mesh.primitive_cube_add(
            size=1,
            location=(0, self.height / 2, 0)
        )
        wall_obj = bpy.context.active_object
        wall_obj.scale = (self.width / 2, self.height / 2, self.depth / 2)

        self.objects[-1] = wall_obj

        # Roof (pyramid)
        roof_mesh = bpy.data.meshes.new(f"{self.name}_Roof")
        roof_obj = bpy.data.objects.new(f"{self.name}_Roof", roof_mesh)
        self.add_object(roof_obj)

        bpy.context.view_layer.objects.active = roof_obj
        roof_obj.select_set(True)

        bpy.ops.mesh.primitive_cone_add(
            radius1=self.width / 2 + 0.5,
            depth=self.height / 2,
            location=(0, self.height + self.height / 4, 0)
        )

        roof_obj = bpy.context.active_object
        self.objects[-1] = roof_obj

        # Door
        door_mesh = bpy.data.meshes.new(f"{self.name}_Door")
        door_obj = bpy.data.objects.new(f"{self.name}_Door", door_mesh)
        self.add_object(door_obj)

        bpy.context.view_layer.objects.active = door_obj
        door_obj.select_set(True)

        bpy.ops.mesh.primitive_cube_add(
            size=1,
            location=(0, 1.0, self.depth / 2 + 0.1)
        )

        door_obj = bpy.context.active_object
        door_obj.scale = (0.8, 2.0, 0.1)
        self.objects[-1] = door_obj

        # Apply materials
        self._apply_wall_material()

        return self.objects

    def _apply_wall_material(self):
        """Apply material to building walls."""
        mat = bpy.data.materials.new("BuildingWall")
        mat.use_nodes = True
        mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.8, 0.6, 0.4, 1.0)

        self.objects[0].data.materials.append(mat)

        roof_mat = bpy.data.materials.new("Roof")
        roof_mat.use_nodes = True
        roof_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.6, 0.1, 0.1, 1.0)

        if len(self.objects) > 1:
            self.objects[1].data.materials.append(roof_mat)


class PropGenerator(AssetGenerator):
    """Generate simple props and furniture."""

    @staticmethod
    def create_tree(name: str = "Tree"):
        """Create a simple tree prop."""
        gen = PropGenerator(name)
        gen.create_collection()

        # Trunk
        trunk_mesh = bpy.data.meshes.new(f"{name}_Trunk")
        trunk = bpy.data.objects.new(f"{name}_Trunk", trunk_mesh)
        gen.add_object(trunk)

        bpy.context.view_layer.objects.active = trunk
        trunk.select_set(True)
        bpy.ops.mesh.primitive_cylinder_add(radius=0.3, depth=4.0, location=(0, 2.0, 0))
        trunk = bpy.context.active_object
        gen.objects[-1] = trunk

        # Foliage (sphere)
        foliage_mesh = bpy.data.meshes.new(f"{name}_Foliage")
        foliage = bpy.data.objects.new(f"{name}_Foliage", foliage_mesh)
        gen.add_object(foliage)

        bpy.context.view_layer.objects.active = foliage
        foliage.select_set(True)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=2.0, location=(0, 5.0, 0))
        foliage = bpy.context.active_object
        gen.objects[-1] = foliage

        # Apply materials
        trunk_mat = bpy.data.materials.new("TreeTrunk")
        trunk_mat.use_nodes = True
        trunk_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.4, 0.2, 0.0, 1.0)
        trunk.data.materials.append(trunk_mat)

        foliage_mat = bpy.data.materials.new("TreeFoliage")
        foliage_mat.use_nodes = True
        foliage_mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.2, 0.6, 0.2, 1.0)
        foliage.data.materials.append(foliage_mat)

        return gen


def generate_all_assets():
    """Generate all required assets for Wortopia."""

    print("Starting Wortopia 3D asset generation...")

    # Characters
    print("\nGenerating characters...")

    leo = CharacterGenerator("Leo", height=1.7, build="normal", skin_color=(0.9, 0.7, 0.6, 1.0))
    leo.create_base_body()
    leo.export_glb("characters/Leo.glb")

    monica = CharacterGenerator("Monica", height=1.65, build="stocky", skin_color=(0.85, 0.65, 0.55, 1.0))
    monica.create_base_body()
    monica.export_glb("characters/Monica.glb")

    # Buildings
    print("\nGenerating buildings...")

    apartment = BuildingGenerator("Apartment", width=6.0, height=4.0, depth=5.0, style="german")
    apartment.create_basic_building()
    apartment.export_glb("buildings/Apartment.glb")

    bakery = BuildingGenerator("Bakery", width=5.0, height=4.0, depth=4.0, style="german")
    bakery.create_basic_building()
    bakery.export_glb("buildings/Bakery.glb")

    # Props
    print("\nGenerating props...")

    tree_gen = PropGenerator.create_tree("Tree")
    tree_gen.export_glb("props/Tree.glb")

    print("\nAsset generation complete!")


if __name__ == "__main__":
    # Only run if Blender is available
    if bpy:
        generate_all_assets()
    else:
        print("Error: This script must be run with Blender")
