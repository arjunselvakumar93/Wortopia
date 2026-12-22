extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func model_path(node: Node) -> String:
	if node.scene_file_path.ends_with(".glb"):
		return node.scene_file_path
	for child in node.get_children():
		var path := model_path(child)
		if not path.is_empty(): return path
	return ""

func run() -> void:
	var game = load("res://scenes/adventure.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var output := FileAccess.open("res://../docs/world-vocabulary-audit.csv",FileAccess.WRITE)
	if output == null:
		push_error("Unable to write world vocabulary audit")
		quit(1)
		return
	output.store_csv_line(PackedStringArray(["object_id","vocabulary_id","german","english","location","current_model","proposed_representation","interaction","verification"]))
	for object in game.vocabulary_objects:
		var path := model_path(object.visual)
		var proposal := "Review semantic and visual match"
		if path.is_empty():
			path = "Procedural geometry"
			proposal = "Recognizable prop or contextual learning sign"
		output.store_csv_line(PackedStringArray([object.object_id,object.vocabulary_id,object.entry.display_german,object.entry.english,object.location_id,path,proposal,"Inspect / discovery","Needs visual review"]))
	output.close()
	print("WORLD_AUDIT objects=",game.vocabulary_objects.size())
	quit(0)
