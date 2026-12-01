#!/usr/bin/env python3
"""Wortopia Asset Generator - Generates pixel-art sprites and tiles."""

import os
from PIL import Image, ImageDraw

def create_tileset():
    """Create basic tileset (grass, roads, trees, buildings)"""
    tile_size = 32
    tileset = Image.new('RGBA', (512, 512), (0, 0, 0, 0))
    draw = ImageDraw.Draw(tileset)

    # Grass tile (0, 0)
    draw.rectangle([0, 0, tile_size-1, tile_size-1], fill=(100, 150, 80))
    draw.point([(5, 5), (10, 15), (15, 8), (20, 12)], fill=(80, 120, 60))

    # Road tile (32, 0)
    draw.rectangle([32, 0, 63, 31], fill=(120, 120, 120))
    draw.rectangle([32, 14, 63, 18], fill=(255, 255, 100))

    # Tree tile (64, 0)
    draw.rectangle([74, 10, 94, 30], fill=(101, 67, 33))
    draw.ellipse([64, 0, 94, 20], fill=(34, 139, 34))

    # Grass with flowers (96, 0)
    draw.rectangle([96, 0, 127, 31], fill=(100, 150, 80))
    draw.ellipse([105, 10, 110, 15], fill=(255, 100, 150))
    draw.ellipse([115, 15, 120, 20], fill=(255, 200, 100))

    # Building/Wall (128, 0)
    draw.rectangle([128, 0, 159, 31], fill=(180, 100, 50))
    draw.rectangle([138, 8, 148, 16], fill=(100, 150, 255))
    draw.rectangle([138, 16, 148, 24], fill=(100, 150, 255))
    draw.rectangle([128, 24, 159, 31], fill=(100, 70, 30))

    # Door (160, 0)
    draw.rectangle([160, 0, 191, 31], fill=(139, 69, 19))
    draw.rectangle([170, 10, 180, 25], fill=(200, 200, 200))

    # Window (192, 0)
    draw.rectangle([192, 5, 223, 27], fill=(135, 206, 235))
    draw.line([207, 5, 207, 27], fill=(0, 0, 0), width=1)
    draw.line([192, 16, 223, 16], fill=(0, 0, 0), width=1)

    tileset.save('assets/tileset.png')
    print("[OK] Created tileset.png")

def create_character_sprite(name, color_hair, color_skin):
    """Create a simple character sprite"""
    frame_width = 32
    frame_height = 48
    frames = 4

    sprite_sheet = Image.new('RGBA', (frame_width * frames, frame_height), (0, 0, 0, 0))

    for direction in range(frames):
        x_offset = direction * frame_width
        draw = ImageDraw.Draw(sprite_sheet)

        draw.ellipse([x_offset + 10, 4, x_offset + 22, 16], fill=color_skin)
        draw.rectangle([x_offset + 10, 4, x_offset + 22, 10], fill=color_hair)
        draw.point([x_offset + 13, 10], fill=(0, 0, 0))
        draw.point([x_offset + 19, 10], fill=(0, 0, 0))
        draw.rectangle([x_offset + 10, 16, x_offset + 22, 32], fill=(100, 100, 150))
        draw.line([x_offset + 10, 18, x_offset + 6, 24], fill=color_skin, width=2)
        draw.line([x_offset + 22, 18, x_offset + 26, 24], fill=color_skin, width=2)
        leg_offset = 2 if direction % 2 == 0 else -2
        draw.line([x_offset + 13, 32, x_offset + 13, 46 + leg_offset], fill=(51, 51, 51), width=2)
        draw.line([x_offset + 19, 32, x_offset + 19, 46 - leg_offset], fill=(51, 51, 51), width=2)
        draw.ellipse([x_offset + 11, 44, x_offset + 15, 48], fill=(0, 0, 0))
        draw.ellipse([x_offset + 17, 44, x_offset + 21, 48], fill=(0, 0, 0))

    sprite_sheet.save(f'assets/{name}.png')
    print(f"[OK] Created {name}.png")

def create_character_portrait(name, color_hair, color_skin):
    """Create character portrait"""
    size = 128
    portrait = Image.new('RGBA', (size, size), (200, 200, 200, 255))
    draw = ImageDraw.Draw(portrait)

    draw.rectangle([0, 0, size-1, size-1], outline=(0, 0, 0), width=3)
    draw.ellipse([20, 10, 108, 70], fill=color_skin, outline=(0, 0, 0), width=2)
    draw.ellipse([20, 10, 108, 45], fill=color_hair, outline=(0, 0, 0), width=2)
    draw.ellipse([35, 35, 45, 50], fill=(255, 255, 255), outline=(0, 0, 0))
    draw.ellipse([83, 35, 93, 50], fill=(255, 255, 255), outline=(0, 0, 0))
    draw.point([40, 42], fill=(0, 0, 0))
    draw.point([88, 42], fill=(0, 0, 0))
    draw.line([64, 50, 64, 60], fill=(0, 0, 0), width=2)
    draw.arc([55, 55, 73, 70], 0, 180, fill=(0, 0, 0), width=2)
    draw.rectangle([50, 68, 78, 85], fill=color_skin)
    draw.rectangle([30, 85, 98, 125], fill=(100, 100, 150), outline=(0, 0, 0), width=2)

    portrait.save(f'assets/{name}_portrait.png')
    print(f"[OK] Created {name}_portrait.png")

def main():
    """Generate all assets"""
    os.makedirs('assets', exist_ok=True)

    print("Generating pixel-art assets...")
    create_tileset()
    create_character_sprite('leo', (101, 67, 33), (255, 220, 177))
    create_character_sprite('monica', (100, 100, 100), (255, 220, 177))
    create_character_sprite('angel', (255, 200, 100), (255, 220, 177))
    create_character_sprite('joseph', (255, 100, 100), (255, 220, 177))

    create_character_portrait('leo', (101, 67, 33), (255, 220, 177))
    create_character_portrait('monica', (100, 100, 100), (255, 220, 177))
    create_character_portrait('angel', (255, 200, 100), (255, 220, 177))
    create_character_portrait('joseph', (255, 100, 100), (255, 220, 177))

    print("Asset generation complete!")

if __name__ == '__main__':
    main()
