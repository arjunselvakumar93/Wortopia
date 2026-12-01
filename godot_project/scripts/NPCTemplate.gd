extends Node3D

class_name NPCTemplate

## NPC template system for creating characters with standard properties

@export var npc_id: String = "C02"
@export var display_name: String = "NPC Name"
@export var role: String = "Neighbor"  # Neighbor, Baker, Shopkeeper, etc.
@export var initial_position: Vector3 = Vector3.ZERO
@export var spawn_location: String = "town_center"
@export var dialogue_enabled: bool = true
@export var interaction_distance: float = 2.5

@onready var character_body = $CharacterBody3D
@onready var mesh = $MeshInstance3D
@onready var animation_player = $AnimationPlayer
@onready var animation_tree = $AnimationTree

var dialogue_data: Dictionary = {}
var current_animation: String = "Idle"
var is_interacting: bool = false
var is_talking: bool = false

func _ready():
	# Initialize NPC
	set_position(initial_position)
	load_npc_data()
	setup_animations()

func load_npc_data():
	"""Load NPC data from curriculum database."""
	# This will be populated from curriculum/characters.json
	dialogue_data = {
		"greeting": {
			"text": "Hallo!",
			"english": "Hello!",
			"audio_path": "res://assets/audio/german/greeting_%s.ogg" % npc_id
		},
		"farewell": {
			"text": "Auf Wiedersehen!",
			"english": "Goodbye!",
			"audio_path": "res://assets/audio/german/farewell_%s.ogg" % npc_id
		}
	}

func setup_animations():
	"""Configure animation player with default animations."""
	if animation_player:
		# Ensure animations exist or create defaults
		for anim_name in ["Idle", "Walk", "Run", "Talk", "Wave"]:
			if not animation_player.has_animation(anim_name):
				_create_placeholder_animation(anim_name)

func _create_placeholder_animation(anim_name: String):
	"""Create a placeholder animation."""
	var anim = Animation.new()
	anim.length = 1.0

	# Add a simple position track
	var track_idx = anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(track_idx, ".:position")
	anim.track_insert_key(track_idx, 0.0, position)
	anim.track_insert_key(track_idx, 1.0, position)

	animation_player.add_animation(anim_name, anim)

func interact():
	"""Handle NPC interaction (called by player)."""
	if not dialogue_enabled or is_interacting:
		return

	is_interacting = true
	play_animation("Talk")
	show_dialogue()

func show_dialogue():
	"""Display dialogue to player."""
	is_talking = true

	var game = get_tree().root.get_child(0)
	if game.has_node("HUD/DialogueUI"):
		var dialogue_ui = game.get_node("HUD/DialogueUI")
		dialogue_ui.show_dialogue(display_name, dialogue_data["greeting"])
		await dialogue_ui.tree_exited

	end_interaction()

func end_interaction():
	"""End NPC interaction."""
	is_interacting = false
	is_talking = false
	play_animation("Idle")

func play_animation(anim_name: String, speed: float = 1.0):
	"""Play an animation."""
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.speed_scale = speed
		animation_player.play(anim_name)
		current_animation = anim_name

func face_player():
	"""Make NPC face the player."""
	var player = get_tree().root.get_child(0).get_node_or_null("Town/Leo")
	if player:
		look_at(player.global_position, Vector3.UP)

func get_dialogue_for_key(key: String) -> Dictionary:
	"""Get specific dialogue."""
	return dialogue_data.get(key, dialogue_data.get("greeting", {}))

func complete_mission_objective(objective_id: String):
	"""Mark a mission objective as complete."""
	var game = get_tree().root.get_child(0)
	if game.has_method("complete_mission"):
		game.complete_mission(objective_id)

static func create_from_data(npc_data: Dictionary) -> NPCTemplate:
	"""Factory method to create NPC from data."""
	var npc = NPCTemplate.new()
	npc.npc_id = npc_data.get("id", "C00")
	npc.display_name = npc_data.get("name", "NPC")
	npc.role = npc_data.get("role", "NPC")
	npc.spawn_location = npc_data.get("location", "town_center")

	return npc
