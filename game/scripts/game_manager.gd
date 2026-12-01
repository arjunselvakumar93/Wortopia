extends Node

## Global game state manager
class_name GameManager

# Player state
var player_name: String = "Leo"
var current_location: String = "apartment"
var current_coins: float = 100.0
var current_xp: int = 0
var inventory: Dictionary = {}
var completed_missions: Array[String] = []
var active_missions: Array[String] = []

# Game state
var is_paused: bool = false
var current_difficulty: String = "beginner"  # beginner, learning, immersion, exam
var current_learning_mode: String = ""  # horen, lesen, schreiben, abenteuer, uberraschung

# Signals
signal coins_changed(new_amount: float)
signal xp_gained(amount: int)
signal mission_started(mission_id: String)
signal mission_completed(mission_id: String)
signal location_changed(location: String)
signal pause_changed(is_paused: bool)

# Singleton
static var instance: GameManager

func _ready() -> void:
	if instance != null:
		queue_free()
		return
	instance = self
	add_to_group("persist")
	load_game_data()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func toggle_pause() -> void:
	is_paused = !is_paused
	get_tree().paused = is_paused
	pause_changed.emit(is_paused)

func add_coins(amount: float) -> void:
	current_coins += amount
	coins_changed.emit(current_coins)
	if current_coins < 0:
		current_coins = 0
		coins_changed.emit(0.0)

func add_xp(amount: int) -> void:
	current_xp += amount
	xp_gained.emit(amount)

func start_mission(mission_id: String) -> void:
	if not mission_id in active_missions:
		active_missions.append(mission_id)
		mission_started.emit(mission_id)

func complete_mission(mission_id: String) -> void:
	if mission_id in active_missions:
		active_missions.erase(mission_id)
	if not mission_id in completed_missions:
		completed_missions.append(mission_id)
	mission_completed.emit(mission_id)

func change_location(location: String) -> void:
	current_location = location
	location_changed.emit(location)

func add_inventory_item(item_id: String, quantity: int = 1) -> void:
	if item_id not in inventory:
		inventory[item_id] = 0
	inventory[item_id] += quantity

func remove_inventory_item(item_id: String, quantity: int = 1) -> bool:
	if item_id in inventory and inventory[item_id] >= quantity:
		inventory[item_id] -= quantity
		return true
	return false

func save_game_data() -> void:
	var save_file = FileAccess.open("user://wortopia_save.dat", FileAccess.WRITE)
	var save_data = {
		"player_name": player_name,
		"current_location": current_location,
		"current_coins": current_coins,
		"current_xp": current_xp,
		"inventory": inventory,
		"completed_missions": completed_missions,
		"active_missions": active_missions,
		"difficulty": current_difficulty
	}
	save_file.store_var(save_data)

func load_game_data() -> void:
	if not FileAccess.file_exists("user://wortopia_save.dat"):
		return
	var save_file = FileAccess.open("user://wortopia_save.dat", FileAccess.READ)
	var save_data = save_file.get_var()

	player_name = save_data.get("player_name", "Leo")
	current_location = save_data.get("current_location", "apartment")
	current_coins = save_data.get("current_coins", 100.0)
	current_xp = save_data.get("current_xp", 0)
	inventory = save_data.get("inventory", {})
	completed_missions = save_data.get("completed_missions", [])
	active_missions = save_data.get("active_missions", [])
	current_difficulty = save_data.get("difficulty", "beginner")

func reset_game() -> void:
	player_name = "Leo"
	current_location = "apartment"
	current_coins = 100.0
	current_xp = 0
	inventory = {}
	completed_missions = []
	active_missions = []
