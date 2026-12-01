extends Control

## Mission tracking and display
class_name MissionTracker

var missions: Dictionary = {}

@onready var mission_log = $MissionLog
@onready var active_missions_list = $ActiveMissionsList

signal mission_updated

func _ready() -> void:
	GameManager.instance.mission_started.connect(_on_mission_started)
	GameManager.instance.mission_completed.connect(_on_mission_completed)
	load_missions_database()
	update_ui()

func load_missions_database() -> void:
	var missions_file = "res://data/missions.json"
	if ResourceLoader.exists(missions_file):
		var file = FileAccess.open(missions_file, FileAccess.READ)
		if file:
			var json = JSON.new()
			json.parse(file.get_as_text())
			missions = json.data if json.data is Dictionary else {}

func _on_mission_started(mission_id: String) -> void:
	update_ui()
	mission_updated.emit()

func _on_mission_completed(mission_id: String) -> void:
	update_ui()
	mission_updated.emit()

func update_ui() -> void:
	if active_missions_list:
		active_missions_list.clear()
		for mission_id in GameManager.instance.active_missions:
			if mission_id in missions:
				var mission = missions[mission_id]
				active_missions_list.add_item(mission.get("title", mission_id))

func get_mission(mission_id: String) -> Dictionary:
	return missions.get(mission_id, {})

func get_active_missions() -> Array[String]:
	return GameManager.instance.active_missions

func is_mission_completed(mission_id: String) -> bool:
	return mission_id in GameManager.instance.completed_missions
