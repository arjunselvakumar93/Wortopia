extends SceneTree

func _initialize() -> void:
	bake.call_deferred()

func own_nodes(node: Node, owner_node: Node) -> void:
	for child in node.get_children():
		own_nodes(child,owner_node)
		if child is MeshInstance3D and not child.visible:
			child.free()
		elif child.get_class()=="Node3D" and child.get_child_count()==0:
			child.free()
		else:
			child.owner = owner_node

func bake() -> void:
	var game = load("res://scenes/adventure.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var village = game.village
	var geometry = Node3D.new()
	geometry.name = "VillageGeometry"
	root.add_child(geometry)
	for child in village.get_children():
		child.reparent(geometry)
	own_nodes(geometry,geometry)
	var packed = PackedScene.new()
	var error = packed.pack(geometry)
	if error==OK:
		error = ResourceSaver.save(packed,"res://scenes/village_baked.scn",ResourceSaver.FLAG_COMPRESS)
	print("Village bake: ",error_string(error))
	game.queue_free()
	geometry.queue_free()
	await process_frame
	await process_frame
	quit(0 if error==OK else 1)
