# Wortopia Godot 4 Setup Guide

## Prerequisites

- **Godot 4.3 or later** (download from https://godotengine.org)
- **Godot export templates** (install via Project → Export → Manage Export Templates)

## Setup Instructions

### 1. Open the Project in Godot

1. Launch Godot 4.3
2. Click "Open" and navigate to `game/project.godot`
3. Godot will import the project

### 2. Create Scenes

The game requires the following scene structure. Create them in Godot's scene editor:

#### Main Menu Scene (`res://scenes/main_menu.tscn`)

1. Create a new 2D scene
2. Add a Node2D as root (name: "MainMenu")
3. Add children:
   - Control node (name: "UI")
     - VBoxContainer
       - Label (text: "Wortopia", font_size: 72, centered)
       - Label (text: "Don't just learn German. Live it.", font_size: 24)
       - Button (text: "New Game", custom_minimum_size: Vector2(200, 60))
       - Button (text: "Continue", custom_minimum_size: Vector2(200, 60))
       - Button (text: "Settings", custom_minimum_size: Vector2(200, 60))
       - Button (text: "Quit", custom_minimum_size: Vector2(200, 60))

4. Attach script `res://scripts/main_menu_ui.gd` to root node

#### Mood Selection Scene (`res://scenes/mood_selection.tscn`)

1. Create a new 2D scene
2. Add a Node2D as root (name: "MoodSelection")
3. Add children:
   - Control node (name: "UI")
     - VBoxContainer
       - Label (text: "What are you in the mood for today?", font_size: 32)
       - HBoxContainer
         - Button (text: "Hören\n(Listening)", custom_minimum_size: Vector2(150, 100))
         - Button (text: "Lesen\n(Reading)", custom_minimum_size: Vector2(150, 100))
         - Button (text: "Schreiben\n(Writing)", custom_minimum_size: Vector2(150, 100))
       - HBoxContainer
         - Button (text: "Abenteuer\n(Story)", custom_minimum_size: Vector2(150, 100))
         - Button (text: "Überraschung\n(Surprise)", custom_minimum_size: Vector2(150, 100))
       - Label (text: "Session Duration:", font_size: 20)
       - HBoxContainer
         - Button (text: "5 min")
         - Button (text: "15 min")
         - Button (text: "30 min")
         - Button (text: "Unlimited")

4. Attach script `res://scripts/mood_selection_ui.gd` to root node

#### Game World Scene (`res://scenes/game_world.tscn`)

1. Create a new 2D scene
2. Add a Node2D as root (name: "GameWorld")
3. Add children:
   - **Locations/TileMap**: Add a TileMap2D for the town
     - For now: Add ColorRect nodes for each location
     - Apartment: ColorRect at (0, 0) size (400, 400), color: light brown
     - Town Center: ColorRect at (500, 0) size (400, 400), color: light gray
     - Bakery: ColorRect at (1000, 0) size (400, 400), color: wheat
     - Park: ColorRect at (0, 500) size (400, 400), color: light green
     - Railway: ColorRect at (500, 500) size (400, 400), color: steel
   - **Player**: 
     - CharacterBody2D (name: "Player")
       - Add child: AnimatedSprite2D (name: "AnimatedSprite2D")
       - Add child: CollisionShape2D (name: "CollisionShape2D")
           - Set shape to CapsuleShape2D
       - Attach script `res://scripts/player_controller.gd`
   - **NPCs**: Node2D (name: "NPCs")
     - Attach script `res://scripts/npc_manager.gd`
   - **UI**: CanvasLayer
     - Control (name: "HUD")
       - Label (name: "LocationLabel", text: "Apartment")
       - Label (name: "CoinsLabel", text: "€100")
       - Label (name: "XPLabel", text: "XP: 0")
     - Control (name: "DialogueUI")
       - ColorRect (name: "DialogueBox", size: (1280, 150))
       - Label (name: "CharacterName", text: "Character")
       - Label (name: "DialogueText", text: "Dialogue text...")
       - Attach script `res://scripts/dialogue_system.gd` to parent Control
     - Control (name: "MissionTrackerUI")
       - Attach script `res://scripts/mission_tracker.gd`
     - Control (name: "InventoryUI")
       - ItemList (name: "InventoryGrid")
       - Label (name: "ItemDescription")
       - Attach script `res://scripts/inventory_system.gd` to parent Control

4. Attach script `res://scripts/game_world.gd` to root node

#### NPC Scene (`res://scenes/npc.tscn`)

1. Create a new 2D scene
2. Add a Node2D as root (name: "NPC")
3. Add children:
   - AnimatedSprite2D (name: "Sprite")
   - Area2D (name: "InteractionArea")
     - CollisionShape2D (shape: CircleShape2D)
   - Label (name: "NameLabel", text: "NPC Name", offset: (0, -50))

4. Attach script `res://scripts/npc.gd` to root node

### 3. Create Scripts

Create the following UI/scene management scripts in `res://scripts/`:

**main_menu_ui.gd** - Attached to MainMenu scene
**mood_selection_ui.gd** - Attached to MoodSelection scene
**game_world.gd** - Attached to GameWorld scene root
**npc.gd** - Attached to NPC scene root

(Templates provided below)

### 4. Configure Audio Buses

1. Go to Audio → Add Bus
2. Create the following bus structure:
   - Master
     - Music
     - SFX

### 5. Set Up Animations

For PlayerController animations, create AnimationPlayer with these animations:
- walk_up
- walk_down
- walk_left
- walk_right
- idle_up
- idle_down
- idle_left
- idle_right

(Use simple colored squares or basic sprites for now)

### 6. Configure Export

1. Project → Export
2. Create a new "Web" export preset
3. Configure:
   - Rendering → Textures → VRAM Compression → Enable for Web
   - Rendering → Rendering → Single Threaded
   - HTML5 → Export Type → Generic
   - Export Templates → Download and install matching version

### 7. Testing

1. Press F5 to run the game
2. Test:
   - Main menu transitions
   - Character movement
   - NPC interactions
   - Dialogue display
   - Save/load functionality

## Directory Structure

```
game/
├── project.godot           # Godot project config
├── scenes/
│   ├── main_menu.tscn
│   ├── mood_selection.tscn
│   ├── game_world.tscn
│   ├── npc.tscn
│   └── ...
├── scripts/
│   ├── game_manager.gd
│   ├── player_controller.gd
│   ├── dialogue_system.gd
│   ├── npc_manager.gd
│   ├── mission_tracker.gd
│   ├── inventory_system.gd
│   ├── audio_manager.gd
│   ├── main_menu_ui.gd
│   ├── mood_selection_ui.gd
│   ├── game_world.gd
│   ├── npc.gd
│   └── ...
├── assets/
│   ├── sprites/
│   ├── audio/
│   │   ├── music/
│   │   └── sfx/
│   └── fonts/
├── data/
│   ├── dialogues.json
│   ├── missions.json
│   └── ...
└── GODOT_SETUP.md
```

## Next Steps

1. Follow the scene creation steps above
2. Create placeholder pixel-art sprites (or use colored rectangles)
3. Run the game (F5) and test basic functionality
4. Export to HTML5 for web deployment

## Troubleshooting

- **Scenes won't open**: Make sure project.godot is in the correct location
- **Scripts have errors**: Check that GDScript files are in `res://scripts/`
- **Audio won't play**: Verify audio files exist and bus names match
- **Export fails**: Download matching export templates via Project → Export

## Controls

- **Arrow Keys / WASD**: Move character
- **E / Space**: Interact with NPCs
- **I / Tab**: Open inventory
- **P**: Pause game
- **Esc**: Main menu
