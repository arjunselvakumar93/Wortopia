# Wortopia 3D — Asset Acquisition Plan

**Status:** In Progress  
**Date:** 2026-12-01

## Strategy

Acquire free, redistribution-compatible 3D asset packs from reputable sources. Use Blender for customization and procedural modeling where necessary. Verify individual asset licenses and maintain a comprehensive licensing document.

## Asset Sources

### Primary Sources
- **Quaternius** (https://quaternius.com/) - Free low-poly 3D models, CC0 public domain
- **Kenney** (https://kenney.nl/assets) - Game assets, various CC0 licenses
- **OpenGameArt** (https://opengameart.org/) - Community 3D models
- **Sketchfab** - Filter for CC0, CC-BY, and CC-BY-SA licenses

## Required Asset Categories

### 1. Characters (Animated)
- [ ] Leo (protagonist) - base humanoid, casual clothes, backpack
- [ ] Monica (landlord) - adult female, strict but friendly look
- [ ] Angel (neighbor) - young adult, cheerful expression
- [ ] Joseph (baker) - middle-aged, chef's hat, grumpy expressions
- [ ] MSD (train conductor) - adult male, conductor uniform
- [ ] Tiger (cat) - orange cartoon cat, mischievous animations

**Strategy:** 
- Look for Quaternius humanoid base models (free, CC0)
- Customize clothing in Blender
- Reuse character rigs for consistency

### 2. Buildings & Architecture
- [ ] Half-timbered German houses (3-4 variations)
- [ ] Railway station with platform
- [ ] Bakery shop front
- [ ] Supermarket
- [ ] Town square/plaza
- [ ] Park structures (gazebo, benches)

**Strategy:**
- Look for modular building assets from Kenney or OpenGameArt
- Create variations using procedural placement
- Ensure German architectural style (half-timber, red tile roofs)

### 3. Interior Furnishings
- [ ] Apartment furniture (bed, table, chairs, sofa)
- [ ] Kitchen appliances
- [ ] Bakery counter, shelves
- [ ] Display items (bread, pastries)

**Strategy:**
- Kenney has extensive furniture packs
- Mix and match from multiple sources
- Use simple low-poly models for performance

### 4. Environmental Props
- [ ] Trees (various types)
- [ ] Flowers, bushes, vegetation
- [ ] Streetlights
- [ ] Benches
- [ ] Fences
- [ ] Mailboxes
- [ ] Fountains
- [ ] Bicycles
- [ ] Trash bins

**Strategy:**
- Quaternius and Kenney have extensive prop libraries
- Use procedural placement for vegetation
- Keep polygon counts reasonable

### 5. Vehicles & Infrastructure
- [ ] Train with tracks
- [ ] Cobblestone street textures
- [ ] Railway platform details

**Strategy:**
- Simple geometric models for train
- Blender procedural for rail infrastructure

## Licensing Documentation

All assets must be tracked in `docs/ASSETS_AND_LICENSES.md` with:
- Asset name
- Source URL
- License type (CC0, CC-BY, CC-BY-SA, etc.)
- Original creator (if applicable)
- Modifications made

## Asset Processing Workflow

1. **Download** → Organize by category
2. **Inspect** in Blender → Check polygon counts, UV mapping
3. **Optimize** → Reduce geometry if necessary, bake textures
4. **Export to GLTF/GLB** → For Godot compatibility
5. **Import to Godot** → Verify materials, animations
6. **Document** → Add to licensing document

## Performance Targets

- Character models: 500-2000 polygons each
- Building models: 2000-5000 polygons each
- Props: 100-500 polygons each
- Textures: 512x512 or 1024x1024 max per asset

## Next Steps

1. Download Quaternius character pack
2. Download Kenney furniture & building packs
3. Search OpenGameArt for German architecture
4. Create Blender workspace for customization
5. Begin character customization (Leo, Monica)
