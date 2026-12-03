class_name VocabularyObject
extends Node3D

var object_id := ""
var vocabulary_id := ""
var location_id := ""
var entry: Dictionary = {}
var interaction_distance := 2.8
var discovery_reward := 3
var label: Label3D
var visual: Node3D
var base_scale := Vector3.ONE

func setup(next_object_id: String, next_entry: Dictionary, next_location: String, next_visual: Node3D) -> void:
	object_id = next_object_id
	entry = next_entry
	vocabulary_id = str(entry.get("id",""))
	location_id = next_location
	visual = next_visual
	if visual:
		base_scale = visual.scale
	label = Label3D.new()
	label.text = str(entry.get("display_german",entry.get("german","")))
	label.font_size = 48
	label.pixel_size = 0.008
	label.outline_size = 8
	label.modulate = Color("fff3d4")
	label.position = Vector3(0,1.65,0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = false
	label.visible = false
	add_child(label)

func set_focused(value: bool, vision: bool = false) -> void:
	if label: label.visible = value or vision
	if visual:
		var target = base_scale * (1.055 if value else 1.0)
		visual.scale = visual.scale.lerp(target,0.28)

func prompt_title(discovered: bool) -> String:
	var name = str(entry.get("display_german",entry.get("german","")))
	return (name if discovered else "Discover: "+name)+" · inspect"
