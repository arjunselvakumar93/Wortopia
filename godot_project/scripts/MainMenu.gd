extends Control

func _ready():
	# Check if save file exists and disable continue button if not
	var save_exists = false

	if OS.get_name() == "Web":
		save_exists = JavaScriptBridge.eval('localStorage.getItem("wortopia_save") !== null')
	else:
		save_exists = ResourceLoader.exists("user://wortopia_save.json")

	if has_node("MenuButtons/ContinueButton"):
		$MenuButtons/ContinueButton.disabled = not save_exists

func _on_new_game():
	# Start a new game
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_continue():
	# Load saved game
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_settings():
	# Open settings menu (TODO: Implement settings scene)
	print("Settings menu not yet implemented")

func _on_credits():
	# Show credits
	print("Credits scene not yet implemented")

func _on_quit():
	get_tree().quit()
