extends Node3D

@export var npc_id: String = "C02"
@export var npc_name: String = "Angel"
@export var dialogue_key: String = "npc_angel_greeting"
@export var interaction_distance: float = 3.0

@onready var mesh_instance = $MeshInstance3D
@onready var animation_player = $AnimationPlayer
@onready var collision_shape = $CollisionShape3D

var dialogues = {}
var current_dialogue_index = 0
var is_talking = false

func _ready():
	# Load dialogue data from curriculum
	load_dialogues()

func load_dialogues():
	# This will be populated from curriculum data
	# For now, provide defaults
	dialogues = {
		"greeting": {
			"text": "Hallo! Wie geht es dir?",
			"english": "Hello! How are you?",
			"audio": "res://assets/audio/german/greeting.ogg"
		},
		"goodbye": {
			"text": "Auf Wiedersehen!",
			"english": "Goodbye!",
			"audio": "res://assets/audio/german/goodbye.ogg"
		}
	}

func interact():
	if not is_talking:
		start_dialogue()

func start_dialogue():
	is_talking = true

	# Play talk animation
	if animation_player and animation_player.has_animation("Talk"):
		animation_player.play("Talk")

	# Show dialogue box
	var game = get_tree().root.get_child(0)
	if game.has_node("DialogueUI"):
		var dialogue_ui = game.get_node("DialogueUI")
		dialogue_ui.show_dialogue(npc_name, dialogues["greeting"])

func end_dialogue():
	is_talking = false
	if animation_player:
		animation_player.play("Idle")

func play_animation(anim_name: String):
	if animation_player and animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

func face_direction(target_position: Vector3):
	look_at(target_position, Vector3.UP)
