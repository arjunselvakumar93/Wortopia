extends Node2D

## Mood selection screen controller
class_name MoodSelectionUI

var selected_mood: String = ""
var selected_duration: int = 15

signal mood_selected(mood: String, duration: int)

func _ready() -> void:
	var buttons = find_buttons()
	for button in buttons:
		match button.text:
			"Hören\n(Listening)":
				button.pressed.connect(func(): _on_mood_selected("horen"))
			"Lesen\n(Reading)":
				button.pressed.connect(func(): _on_mood_selected("lesen"))
			"Schreiben\n(Writing)":
				button.pressed.connect(func(): _on_mood_selected("schreiben"))
			"Abenteuer\n(Story)":
				button.pressed.connect(func(): _on_mood_selected("abenteuer"))
			"Überraschung\n(Surprise)":
				button.pressed.connect(func(): _on_mood_selected("uberraschung"))
			"5 min":
				button.pressed.connect(func(): _on_duration_selected(5))
			"15 min":
				button.pressed.connect(func(): _on_duration_selected(15))
			"30 min":
				button.pressed.connect(func(): _on_duration_selected(30))
			"Unlimited":
				button.pressed.connect(func(): _on_duration_selected(0))

func find_buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	for child in get_all_children():
		if child is Button:
			buttons.append(child)
	return buttons

func get_all_children(node: Node = null) -> Array[Node]:
	if node == null:
		node = self

	var children: Array[Node] = []
	for child in node.get_children():
		children.append(child)
		children.append_array(get_all_children(child))
	return children

func _on_mood_selected(mood: String) -> void:
	selected_mood = mood
	GameManager.instance.current_learning_mode = mood
	print("Mood selected: " + mood)
	# Start game after mood selection
	get_tree().change_scene_to_file("res://scenes/game_world.tscn")

func _on_duration_selected(duration: int) -> void:
	selected_duration = duration
	print("Duration selected: " + str(duration) + " minutes")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
