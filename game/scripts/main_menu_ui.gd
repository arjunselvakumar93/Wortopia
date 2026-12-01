extends Node2D

## Main menu UI controller
class_name MainMenuUI

signal game_started(continue_game: bool)

func _ready() -> void:
	if not GameManager.instance:
		# Create GameManager if it doesn't exist
		var gm = load("res://scripts/game_manager.gd").new()
		get_tree().root.add_child(gm)

	# Connect button signals
	var buttons = find_buttons()
	for button in buttons:
		if button.text == "New Game":
			button.pressed.connect(_on_new_game)
		elif button.text == "Continue":
			button.pressed.connect(_on_continue_game)
		elif button.text == "Settings":
			button.pressed.connect(_on_settings)
		elif button.text == "Quit":
			button.pressed.connect(_on_quit)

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

func _on_new_game() -> void:
	GameManager.instance.reset_game()
	get_tree().change_scene_to_file("res://scenes/mood_selection.tscn")

func _on_continue_game() -> void:
	GameManager.instance.load_game_data()
	get_tree().change_scene_to_file("res://scenes/game_world.tscn")

func _on_settings() -> void:
	# Placeholder for settings menu
	print("Settings menu not yet implemented")

func _on_quit() -> void:
	get_tree().quit()
