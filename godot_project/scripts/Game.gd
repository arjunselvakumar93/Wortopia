extends Node

signal learning_mode_changed(mode)
signal mission_completed(mission_id)
signal inventory_updated
signal coins_changed(amount)
signal xp_gained(amount)

var player: CharacterBody3D
var current_location: String = "town_center"
var learning_mode: String = "abenteuer"

var game_state = {
	"player_name": "Leo",
	"coins": 100,
	"xp": 0,
	"level": 1,
	"location": "town_center",
	"inventory": [],
	"missions": {
		"mission_01": {"name": "A New Beginning", "completed": false, "progress": 0},
		"mission_02": {"name": "Meet the Neighbor", "completed": false, "progress": 0},
		"mission_03": {"name": "The Angry Baker", "completed": false, "progress": 0},
	},
	"discovered_vocab": [],
	"completed_activities": [],
}

func _ready():
	# Load saved game if it exists
	load_game()

	# Generate town if it doesn't exist
	if not has_node("TownGenerator"):
		var town_gen = preload("res://scripts/TownGenerator.gd").new()
		add_child(town_gen)
		town_gen.name = "TownGenerator"

	# Find or create player
	player = get_node_or_null("Town/Leo")
	if not player:
		# Create player if not found
		player = CharacterBody3D.new()
		player.name = "Leo"
		if has_node("Town"):
			get_node("Town").add_child(player)
		else:
			var town = Node3D.new()
			town.name = "Town"
			add_child(town)
			town.add_child(player)

		# Add player script
		var player_script = preload("res://scripts/Player3D.gd").new()
		player.add_script(player_script)

		# Add collision shape
		var collision = CollisionShape3D.new()
		collision.shape = CapsuleShape3D.new()
		player.add_child(collision)

		# Add mesh for visibility
		var mesh = MeshInstance3D.new()
		mesh.mesh = BoxMesh.new()
		mesh.mesh.size = Vector3(0.5, 1.6, 0.4)
		player.add_child(mesh)

		# Color the player
		var material = StandardMaterial3D.new()
		material.albedo_color = Color(0.95, 0.75, 0.65, 1.0)
		mesh.set_surface_override_material(0, material)

	# Initialize UI
	update_hud()

func _process(_delta):
	if Input.is_action_just_pressed("ui_accept"):
		if player:
			player.interact()

	if Input.is_action_just_pressed("ui_menu"):
		pause_game()

	if Input.is_action_just_pressed("inventory"):
		toggle_inventory()

func add_coins(amount: int):
	game_state["coins"] += amount
	coins_changed.emit(amount)
	update_hud()
	save_game()

func add_xp(amount: int):
	game_state["xp"] += amount
	xp_gained.emit(amount)

	# Level up every 100 XP
	var new_level = 1 + game_state["xp"] / 100
	if new_level > game_state["level"]:
		game_state["level"] = new_level
		show_level_up()

	update_hud()
	save_game()

func complete_mission(mission_id: String):
	if mission_id in game_state["missions"]:
		game_state["missions"][mission_id]["completed"] = true
		mission_completed.emit(mission_id)
		add_xp(50)
		add_coins(10)
		save_game()

func learn_vocabulary(word_id: String):
	if word_id not in game_state["discovered_vocab"]:
		game_state["discovered_vocab"].append(word_id)
		inventory_updated.emit()
		save_game()

func save_game():
	var save_data = JSON.stringify(game_state)
	# Use IndexedDB via JavaScript bridge in HTML5 export
	if OS.get_name() == "Web":
		JavaScriptBridge.eval('localStorage.setItem("wortopia_save", "%s")' % save_data.to_lower())
	else:
		# Desktop: Save to file
		var file = FileAccess.open("user://wortopia_save.json", FileAccess.WRITE)
		if file:
			file.store_string(save_data)

func load_game():
	var save_data = {}

	if OS.get_name() == "Web":
		var js_data = JavaScriptBridge.eval('localStorage.getItem("wortopia_save")')
		if js_data:
			save_data = JSON.parse_string(js_data)
	else:
		var file = FileAccess.open("user://wortopia_save.json", FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			save_data = JSON.parse_string(json_string)

	if save_data:
		game_state.merge(save_data)

func update_hud():
	# Update HUD with current state
	if has_node("HUD"):
		var hud = get_node("HUD")
		if hud.has_method("update_coins"):
			hud.update_coins(game_state["coins"])
		if hud.has_method("update_xp"):
			var xp_progress = (game_state["xp"] % 100) / 100.0
			hud.update_xp(game_state["level"], xp_progress)

func toggle_inventory():
	if has_node("InventoryUI"):
		var inv = get_node("InventoryUI")
		inv.visible = not inv.visible

func pause_game():
	get_tree().paused = not get_tree().paused
	if has_node("PauseMenu"):
		get_node("PauseMenu").visible = get_tree().paused

func show_level_up():
	print("Level up! Now level %d" % game_state["level"])
	# TODO: Show level-up animation/notification

func change_location(location_name: String):
	current_location = location_name
