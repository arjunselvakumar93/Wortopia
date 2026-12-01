extends Node2D

## NPC spawning and management
class_name NPCManager

class NPCData:
	var id: String
	var name: String
	var position: Vector2
	var dialogue_key: String
	var sprite_path: String

var npcs: Dictionary = {}
var current_location: String = "apartment"

@export var npc_scene_path: String = "res://scenes/npc.tscn"

func _ready() -> void:
	GameManager.instance.location_changed.connect(_on_location_changed)
	load_location_npcs(current_location)

func _on_location_changed(new_location: String) -> void:
	current_location = new_location
	clear_npcs()
	load_location_npcs(new_location)

func load_location_npcs(location: String) -> void:
	var npc_data = get_npcs_for_location(location)
	for data in npc_data:
		spawn_npc(data)

func spawn_npc(data: NPCData) -> void:
	var npc_scene = load(npc_scene_path)
	if npc_scene:
		var npc = npc_scene.instantiate()
		npc.position = data.position
		npc.setup(data.id, data.name, data.dialogue_key, data.sprite_path)
		add_child(npc)
		npcs[data.id] = npc

func clear_npcs() -> void:
	for npc in get_children():
		npc.queue_free()
	npcs.clear()

func get_npcs_for_location(location: String) -> Array[NPCData]:
	var npcs_list: Array[NPCData] = []

	match location:
		"apartment":
			var monica = NPCData.new()
			monica.id = "C09"
			monica.name = "Monica"
			monica.position = Vector2(400, 300)
			monica.dialogue_key = "intro_monica"
			monica.sprite_path = "res://assets/sprites/monica.png"
			npcs_list.append(monica)

		"town_center":
			var angel = NPCData.new()
			angel.id = "C02"
			angel.name = "Angel"
			angel.position = Vector2(640, 300)
			angel.dialogue_key = "intro_angel"
			angel.sprite_path = "res://assets/sprites/angel.png"
			npcs_list.append(angel)

		"bakery":
			var joseph = NPCData.new()
			joseph.id = "C03"
			joseph.name = "Joseph"
			joseph.position = Vector2(640, 400)
			joseph.dialogue_key = "intro_joseph"
			joseph.sprite_path = "res://assets/sprites/joseph.png"
			npcs_list.append(joseph)

	return npcs_list

func get_npc(npc_id: String) -> Node:
	return npcs.get(npc_id)
