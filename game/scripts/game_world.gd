extends Node2D

## Game world controller
class_name GameWorldController

@export var starting_location: String = "apartment"

@onready var player = $Player
@onready var npc_manager = $NPCs
@onready var dialogue_system = $UI/DialogueUI
@onready var mission_tracker = $UI/MissionTrackerUI
@onready var hud = $UI/HUD

func _ready() -> void:
	# Initialize systems
	if not GameManager.instance:
		push_error("GameManager not found!")
		return

	# Start at correct location
	GameManager.instance.change_location(starting_location)

	# Connect signals
	GameManager.instance.coins_changed.connect(_on_coins_changed)
	GameManager.instance.xp_gained.connect(_on_xp_gained)
	GameManager.instance.location_changed.connect(_on_location_changed)

	# Start first mission if none active
	if GameManager.instance.active_missions.is_empty():
		GameManager.instance.start_mission("mission_01")

	update_hud()

func _process(delta: float) -> void:
	# Check for location transitions (simple boundary-based)
	check_location_boundaries()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		get_tree().root.set_input_as_handled()

func check_location_boundaries() -> void:
	if not player:
		return

	var pos = player.position
	var new_location = GameManager.instance.current_location

	# Simple boundary detection (customize based on actual map)
	if pos.x < 100 and pos.y < 100:
		new_location = "apartment"
	elif pos.x > 500 and pos.x < 900 and pos.y < 100:
		new_location = "town_center"
	elif pos.x > 1000 and pos.y < 100:
		new_location = "bakery"
	elif pos.x < 100 and pos.y > 500:
		new_location = "park"
	elif pos.x > 500 and pos.x < 900 and pos.y > 500:
		new_location = "railway"

	if new_location != GameManager.instance.current_location:
		GameManager.instance.change_location(new_location)

func _on_coins_changed(amount: float) -> void:
	update_hud()

func _on_xp_gained(amount: int) -> void:
	update_hud()

func _on_location_changed(location: String) -> void:
	update_hud()
	print("Moved to location: " + location)

func update_hud() -> void:
	if hud:
		var location_label = hud.get_node_or_null("LocationLabel")
		var coins_label = hud.get_node_or_null("CoinsLabel")
		var xp_label = hud.get_node_or_null("XPLabel")

		if location_label:
			location_label.text = GameManager.instance.current_location.capitalize()
		if coins_label:
			coins_label.text = "€" + str(int(GameManager.instance.current_coins))
		if xp_label:
			xp_label.text = "XP: " + str(GameManager.instance.current_xp)

func show_dialogue(character_id: String, character_name: String, dialogue_key: String) -> void:
	if dialogue_system:
		var messages = dialogue_system.get_dialogue_data(character_id, dialogue_key)
		dialogue_system.start_dialogue(character_name, character_id, messages)

func _notification(NOTIFICATION_WM_CLOSE_REQUEST) -> void:
	GameManager.instance.save_game_data()
	get_tree().quit()
