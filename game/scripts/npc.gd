extends Node2D

## NPC controller
class_name NPC

var npc_id: String = ""
var npc_name: String = ""
var dialogue_key: String = ""

@onready var sprite = $Sprite
@onready var interaction_area = $InteractionArea
@onready var name_label = $NameLabel

signal interaction_requested(npc_id: String, npc_name: String)

func setup(id: String, name: String, dialogue_key: String, sprite_path: String) -> void:
	npc_id = id
	npc_name = name
	self.dialogue_key = dialogue_key

	if name_label:
		name_label.text = name

	# Load sprite if file exists
	if sprite and ResourceLoader.exists(sprite_path):
		sprite.texture = load(sprite_path)

func _ready() -> void:
	if interaction_area:
		interaction_area.area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	# Check if player entered interaction range
	if area.is_in_group("player"):
		# Show interaction prompt
		print("Press E to interact with " + npc_name)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and is_in_interaction_range():
		interact()
		get_tree().root.set_input_as_handled()

func is_in_interaction_range() -> bool:
	# This would check distance to player in real implementation
	return true  # Placeholder

func interact() -> void:
	interaction_requested.emit(npc_id, npc_name)
	# This would be handled by game world to show dialogue
	var game_world = get_tree().root.get_node_or_null("GameWorld")
	if game_world:
		game_world.show_dialogue(npc_id, npc_name, dialogue_key)
