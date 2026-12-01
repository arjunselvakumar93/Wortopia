# Wortopia Town Layout — 3D Environment Design

**Version:** 1.0  
**Status:** Design Phase (ready for implementation in Godot)  
**Coordinates:** Unity 3D coordinate system (Y = up)

---

## Overview

Wortopia town is a compact, highly detailed German-inspired settlement designed for a 3D top-down exploration game. The town fits within a ~100x100 unit play area to maintain browser performance while providing rich exploration.

```
                    RAILWAY STATION
                        [Platform]
                          |
         PARK          TOWN SQUARE      SCHOOL
        [Fountain]       [Hub]        [Future]
          |                |               |
    [Benches]         [NPcs]          [John]
                                      [Lessons]
                                      
    APARTMENT          BAKERY          SUPERMARKET
    [Monica]           [Joseph]        [Regina]
    [Leo Home]         [Bread]         [Shopping]
    
    [Streets with:]
    - Cobblestone textures
    - Streetlights (every 10 units)
    - Benches and seating
    - Lampposts
    - Bicycle racks
    - Mailboxes
    - Trash bins
    - Signage
```

---

## Locations & Coordinates

### 1. Railway Station
**Position:** (0, 0, 15)  
**Scale:** 10x6x8 units  
**Key Elements:**
- Station building with ticket window
- Railway platform (10 units long)
- Train on tracks (animated arrival/departure)
- MSD the conductor (C06)
- Waiting benches
- Timetable board

**Educational Integration:**
- Opening cinematic: Leo arrives on train
- Transport vocabulary (Bahnhof, Zug, Gleis)
- Travel dialogue with MSD

### 2. Town Square (Central Hub)
**Position:** (-5, 0, 0)  
**Scale:** 15x15 units  
**Key Elements:**
- Central fountain
- Benches (4-6)
- Directional signs pointing to key locations
- Angel (C02) - friendly neighbor
- Information board
- Market stand (optional)

**Educational Integration:**
- Starting exploration point
- Greeting conversations
- Direction/navigation dialogue
- Multiple NPC encounters

### 3. Leo's Apartment
**Position:** (-15, 0, -8)  
**Scale:** 6x6x5 units  
**Interior Layout:**
- Main room (bed, table, chairs)
- Small kitchen area
- Door to hallway
- Window with town view
- Monica (C09) - landlord
- Storage area

**Educational Integration:**
- Home base / save point
- Furniture vocabulary (Möbel)
- Daily routine vocabulary
- Apartment decoration rewards

### 4. Joseph's Bakery
**Position:** (8, 0, -5)  
**Scale:** 7x6x5 units  
**Interior Layout:**
- Shop front counter
- Display cases with bread
- Kitchen area (visible through window)
- Seating area (2-3 tables)
- Joseph (C03) - grumpy baker
- Exit door

**Educational Integration:**
- Bread types (Brot, Brötchen, Kuchen)
- Food vocabulary
- Shopping dialogue
- German bakery culture
- Food prices and transactions

### 5. Regina's Supermarket
**Position:** (12, 0, 5)  
**Scale:** 10x8x6 units  
**Interior Layout:**
- Entrance with trolleys
- Shelves (organized by category)
- Checkout counter
- Produce section
- Frozen section
- Regina (C04) - owner
- Storage room (locked)

**Educational Integration:**
- Comprehensive shopping vocabulary
- Grocery items (Obst, Gemüse, Fleisch)
- Price negotiation
- Store layout navigation
- Payment and transactions

### 6. Town Park
**Position:** (-12, 0, 10)  
**Scale:** 12x12 units  
**Key Elements:**
- Tall trees (6-8)
- Grass field
- Park benches (4-5)
- Play equipment (future content)
- Fountain/pond
- Flower beds
- Walking paths

**Educational Integration:**
- Nature vocabulary (Baum, Blume, Grass)
- Relaxation activity
- Character encounters
- Weather-related dialogue
- Seasonal activities

### 7. Streets & Connecting Areas
**Elements Throughout:**
- Cobblestone streets
- Streetlights (positioned every 8-10 units)
- Benches for seating
- Bicycle racks
- Mailboxes (1-2 around town)
- Street signs (Bahnhofstrasse, Parkstrasse, etc.)
- Fences and gates
- Vegetation (flowers, bushes)
- Lampposts with realistic lighting

**Traffic:**
- No vehicles initially
- Potential for train animations

---

## NPC Locations & Movement

| NPC | ID | Location | Role | Hours |
|-----|----|-----------|----|-------|
| Leo | C01 | Apartment | Protagonist | Always |
| Monica | C09 | Apartment | Landlord | Early morning, Evening |
| Angel | C02 | Town Square | Neighbor | Afternoon |
| Joseph | C03 | Bakery | Baker | Morning, Afternoon |
| Regina | C04 | Supermarket | Shopkeeper | Afternoon, Evening |
| MSD | C06 | Station | Conductor | Train arrival times |
| John | C05 | (School) | Teacher | (Future milestone) |
| Raayan | C08 | (Café) | Chef | (Future milestone) |

**AI Movement System (Future):**
- NPCs patrol locations during active hours
- Return home at night
- Respond to player schedule
- Dynamic scheduling system

---

## Lighting Setup

### Global Lighting
- **Directional Light** (sun simulation)
  - Angle: 45° from northeast
  - Color: Warm white (#FFF8E7)
  - Intensity: 2.0 LUX
  - Shadows: Real-time, soft

### Local Lighting
- **Streetlights**
  - Omni lights at ~6 units height
  - Warm yellow (#FFEB3B)
  - Intensity: 1.5
  - Falloff: ~15 unit radius
  - Number: ~8-10 around town

- **Building Interiors**
  - Ceiling lights (soft white)
  - Window lighting (ambient glow)
  - Door frame lights (accent color)

### Time of Day
- **Morning** (6:00 - 12:00)
  - Cool blue-white light
  - Long shadows
  - Golden hour effects (7:00 - 9:00)

- **Afternoon** (12:00 - 18:00)
  - Bright, neutral light
  - Short shadows
  - High saturation

- **Evening** (18:00 - 22:00)
  - Warm orange light
  - Long shadows
  - Streetlights activate gradually

- **Night** (22:00 - 6:00)
  - Dark blue ambient light
  - Streetlights only
  - Reduced visibility

---

## Environmental Details

### Vegetation
- **Trees:** 15-20 spread throughout
  - Variety: Oak, Maple, Linden
  - Height: 6-10 units
  - Foliage density: Medium-High

- **Flowers & Bushes:**
  - Park has flower beds
  - Building corners have planters
  - Seasonal variations (future)

- **Grass:** Dynamic shader with wind animation

### Architecture Style
**German Countryside Aesthetic:**
- Half-timbered buildings (Fachwerk)
- Steep tile roofs (red clay)
- Small windows with shutters
- Wooden doors and frames
- Cobblestone streets
- Stone boundaries and walls

### Materials & Textures

| Element | Material | Color Range | Notes |
|---------|----------|-------------|-------|
| Building walls | Stone/Plaster | Cream (#F5E6D3) | Slight weathering |
| Roofs | Clay tiles | Red (#C1440E) | Slight variation |
| Streets | Cobblestone | Gray (#7F8C8D) | Wet look in rain |
| Wood | Timber | Brown (#654321) | Detailed grain |
| Doors | Stained wood | Dark brown (#3E2723) | Metallic hinges |
| Windows | Glass | Light blue tint | Reflective shader |
| Grass | Procedural | Green (#2E7D32) | Wind animation |
| Metal | Steel | Dark gray (#37474F) | Lampposts, signs |

---

## Performance Optimization

### LOD System (Level of Detail)
1. **High Detail (< 5 units from camera)**
   - Full geometry
   - Complex materials
   - Real-time shadows

2. **Medium Detail (5-20 units)**
   - Simplified geometry (-30% polys)
   - Baked textures
   - Static shadows

3. **Low Detail (> 20 units)**
   - Silhouette only
   - Billboard trees
   - No shadows

### Culling Strategy
- Frustum culling: Automatic (Godot)
- Occlusion culling: Buildings block interiors
- Portal culling: Future optimization

### Asset Counts (Target)
- **Buildings:** 5 major + interiors
- **Props:** 50-80 (benches, signs, etc.)
- **Trees:** 15-20 optimized
- **Lights:** 10-12 (1 directional + 10 omni)
- **Polygons (Total):** ~150-200K (high LOD)
- **Textures:** ~20-30 unique (512-1024px)

**Browser Target:**
- Load time: < 3 seconds
- Frame rate: 60 FPS on mid-range laptops
- Memory: < 150MB (including game code)

---

## Weather System (Future)

### Rain
- Particle effect overlay
- Wet surface shader
- Sound effects
- NPC behavior changes

### Snow
- Particle effect + environment texture
- Roof snow accumulation
- Footprint system

### Seasons
- Spring: Flowers bloom, light greens
- Summer: Full vegetation, warm lighting
- Autumn: Orange/red foliage, cool shadows
- Winter: Snow, bare trees, cold blue light

---

## Navigation & Pathfinding

### Movement Zones
- **Walkable areas:** Streets, squares, parks
- **Non-walkable:** Buildings interiors (door transitions)
- **Restricted:** Fences, water

### Navigation Mesh (Future)
- Automatically generated from colliders
- Used for NPC pathfinding
- Player collision against buildings

### Teleportation Points
- Building interiors (seamless)
- Train station (scene transition)
- School/future locations (future)

---

## Camera Perspectives

### Third-Person
- **Distance:** 5-6 units behind player
- **Height:** 2 units above player
- **Angle:** ~30° looking down
- **Rotation:** Mouse-look for environment exploration

### Interior Rooms
- **Distance:** 4-5 units (tighter)
- **Field of View:** 60° (normal) → 75° (wider view)
- **Height:** 2 units (adjusted for ceiling)

### Cinematic Sequences
- Smooth camera paths
- Focus transitions between characters
- Slow pan reveals

---

## Implementation Priority

### Phase 1 (Immediate)
1. ✅ Town layout design (this document)
2. ⏳ Import/create building models
3. ⏳ Place main buildings (5 locations)
4. ⏳ Add streetlights and signs
5. ⏳ Create walking paths

### Phase 2 (Interiors)
6. Create apartment interior
7. Create bakery interior
8. Create supermarket interior

### Phase 3 (Polish)
9. Add vegetation (trees, flowers)
10. Add environmental details (benches, signs, etc.)
11. Set up lighting and atmosphere
12. Optimize performance

### Phase 4 (Advanced)
13. Weather system
14. Dynamic time of day
15. NPC schedules and AI pathfinding
16. Advanced particle effects

---

## Testing Checklist

- [ ] All buildings visible from town center
- [ ] No visible seams between assets
- [ ] Camera doesn't clip through walls
- [ ] Player can navigate all streets
- [ ] Interiors load smoothly
- [ ] Frame rate stays > 50 FPS
- [ ] All NPCs spawn at correct locations
- [ ] Dialogue triggers work from correct distances
- [ ] No missing textures
- [ ] Audio ambience plays correctly
- [ ] Lighting feels natural and appealing

---

**Next Step:** Acquire 3D models from Quaternius/Kenney and begin town construction in Godot
