extends Control

## Dialogue display and management system
class_name DialogueSystem

var current_dialogue: Array[String] = []
var current_dialogue_index: int = 0
var is_dialogue_active: bool = false
var current_character: String = ""
var current_character_id: String = ""

@onready var dialogue_box = $DialogueBox
@onready var character_name_label = $CharacterName
@onready var dialogue_text = $DialogueText
@onready var portrait = $Portrait

signal dialogue_finished
signal choice_selected(choice_index: int)

func _ready() -> void:
	if dialogue_box:
		dialogue_box.visible = false

	set_process_input(false)

func _input(event: InputEvent) -> void:
	if not is_dialogue_active:
		return

	if event.is_action_pressed("ui_accept"):
		advance_dialogue()
		get_tree().root.set_input_as_handled()

func start_dialogue(character_name: String, character_id: String, messages: Array[String]) -> void:
	current_character = character_name
	current_character_id = character_id
	current_dialogue = messages
	current_dialogue_index = 0
	is_dialogue_active = true
	set_process_input(true)

	if dialogue_box:
		dialogue_box.visible = true
	if character_name_label:
		character_name_label.text = character_name

	show_current_message()

func show_current_message() -> void:
	if current_dialogue_index < current_dialogue.size():
		if dialogue_text:
			dialogue_text.text = current_dialogue[current_dialogue_index]
	else:
		end_dialogue()

func advance_dialogue() -> void:
	current_dialogue_index += 1
	if current_dialogue_index >= current_dialogue.size():
		end_dialogue()
	else:
		show_current_message()

func end_dialogue() -> void:
	is_dialogue_active = false
	set_process_input(false)
	if dialogue_box:
		dialogue_box.visible = false
	dialogue_finished.emit()

func get_dialogue_data(character_id: String, dialogue_key: String) -> Array[String]:
	# Load dialogue from JSON data
	var dialogue_data = load_dialogue_file()
	if character_id in dialogue_data and dialogue_key in dialogue_data[character_id]:
		return dialogue_data[character_id][dialogue_key]
	return ["Hallo!", "How are you?"]

func load_dialogue_file() -> Dictionary:
	var file_path = "res://data/dialogues.json"
	if ResourceLoader.exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		if file:
			var json = JSON.new()
			json.parse(file.get_as_text())
			return json.data if json.data is Dictionary else {}
	return {}

func show_monologue(character_name: String, character_id: String, text: String) -> void:
	start_dialogue(character_name, character_id, [text])
