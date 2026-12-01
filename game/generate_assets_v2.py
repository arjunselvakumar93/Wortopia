#!/usr/bin/env python3
"""Wortopia Asset Generator v2 - Cartoonish, cozy pixel art"""

import os
from PIL import Image, ImageDraw

def hex_to_rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def create_chibi_character(name, hair, shirt):
    """Create chibi character sprite"""
    skin = (255, 220, 177)
    hair_rgb = hex_to_rgb(hair)
    shirt_rgb = hex_to_rgb(shirt)

    sprite = Image.new('RGBA', (192, 64), (0,0,0,0))
    for frame in range(4):
        x = frame * 48
        draw = ImageDraw.Draw(sprite)
        draw.ellipse([x+12,2,x+36,22], fill=skin, outline=(0,0,0), width=1)
        draw.rectangle([x+12,2,x+36,12], fill=hair_rgb, outline=(0,0,0), width=1)
        draw.ellipse([x+16,10,x+20,16], fill=(255,255,255), outline=(0,0,0))
        draw.ellipse([x+28,10,x+32,16], fill=(255,255,255), outline=(0,0,0))
        draw.ellipse([x+17,12,x+19,14], fill=(0,0,0))
        draw.ellipse([x+29,12,x+31,14], fill=(0,0,0))
        draw.arc([x+16,14,x+32,20], 0, 180, fill=(0,0,0), width=1)
        draw.rectangle([x+12,22,x+36,42], fill=shirt_rgb, outline=(0,0,0), width=1)
        draw.line([x+12,24,x+6,32], fill=skin, width=3)
        draw.line([x+36,24,x+42,32], fill=skin, width=3)
        leg_off = 2 if frame%2==0 else -2
        draw.line([x+16,42,x+16,60+leg_off], fill=(42,42,42), width=2)
        draw.line([x+32,42,x+32,60-leg_off], fill=(42,42,42), width=2)
        draw.ellipse([x+14,58,x+18,64], fill=(0,0,0))
        draw.ellipse([x+30,58,x+34,64], fill=(0,0,0))
    sprite.save(f'assets/{name}_v2.png')
    print(f"[OK] {name}")

def main():
    os.makedirs('assets', exist_ok=True)
    print("Generating improved assets...")
    create_chibi_character('leo', '#654321', '#6464b4')
    create_chibi_character('monica', '#888888', '#8888cc')
    create_chibi_character('angel', '#ffc864', '#ffb3cc')
    create_chibi_character('joseph', '#ff6464', '#8b4513')
    print("Complete!")

if __name__ == '__main__':
    main()
