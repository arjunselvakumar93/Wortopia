extends RefCounted

const FIRST := "chapter-01"
const PATH := "res://story/catalog.json"
var chapters: Dictionary = {}

func _init() -> void:
	var catalog = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	var issues := validate_catalog(catalog)
	if not issues.is_empty():
		push_error("Invalid story catalog: " + str(issues))
		return
	for chapter in catalog.chapters:
		chapters[chapter.id] = chapter

static func valid_id(value: Variant) -> bool:
	if not value is String:
		return false
	var pattern := RegEx.create_from_string("^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$")
	return pattern.search(value) != null

static func validate_catalog(catalog: Variant) -> Array:
	if not catalog is Dictionary or not catalog.get("chapters") is Array or not catalog.get("planned_chapters") is Array:
		return ["Missing chapter lists"]
	var ids: Dictionary = {}
	for id in catalog.planned_chapters:
		if not valid_id(id) or ids.has(id):
			return ["Invalid or duplicate planned chapter ID"]
		ids[id] = true
	var playable: Dictionary = {}
	for chapter in catalog.chapters:
		if not chapter is Dictionary or not valid_id(chapter.get("id")) or ids.has(chapter.id):
			return ["Invalid or duplicate chapter ID"]
		ids[chapter.id] = true
		playable[chapter.id] = true
		for field in ["title","completion"]:
			if not chapter.get(field) is String or chapter[field].strip_edges().is_empty():
				return ["Missing chapter " + field]
		if not chapter.get("objectives") is Array or chapter.objectives.is_empty():
			return ["Chapter requires objectives"]
		var objectives: Dictionary = {}
		for objective in chapter.objectives:
			if not objective is Dictionary or not valid_id(objective.get("id")) or objectives.has(objective.id):
				return ["Invalid or duplicate objective ID"]
			objectives[objective.id] = true
			if not objective.get("text") is String or objective.text.strip_edges().is_empty():
				return ["Missing objective text"]
			for reward in ["xp","coins"]:
				var value = objective.get(reward)
				if not (value is int or value is float) or value < 0 or value > 10000 or value != floor(value):
					return ["Invalid objective reward"]
			var items = objective.get("items",[])
			if not items is Array or not items.all(func(item): return item is String and not item.strip_edges().is_empty()):
				return ["Invalid item rewards"]
	if not playable.has(FIRST):
		return ["Missing Chapter 1"]
	for chapter in catalog.chapters:
		if chapter.has("unlocks") and (not valid_id(chapter.unlocks) or not ids.has(chapter.unlocks) or chapter.unlocks == chapter.id):
			return ["Invalid chapter unlock"]
	return []

func progress_from_count(chapter_id: String, count: int) -> Dictionary:
	var chapter: Dictionary = chapters[chapter_id]
	var completed: Array = []
	for objective in chapter.objectives.slice(0,count):
		completed.append(objective.id)
	var unlocked := [chapter_id]
	if completed.size() == chapter.objectives.size() and chapter.has("unlocks"):
		unlocked.append(chapter.unlocks)
	return {"chapter_id":chapter_id,"completed_objectives":completed,"unlocked_chapters":unlocked}

func current_text(progress: Dictionary) -> String:
	var chapter: Dictionary = chapters[progress.chapter_id]
	var count: int = progress.completed_objectives.size()
	return chapter.objectives[count].text if count < chapter.objectives.size() else chapter.completion

func complete(progress: Dictionary, objective_id: String) -> Dictionary:
	var chapter: Dictionary = chapters[progress.chapter_id]
	var count: int = progress.completed_objectives.size()
	if count >= chapter.objectives.size() or chapter.objectives[count].id != objective_id:
		return {}
	var objective: Dictionary = chapter.objectives[count]
	return {"progress":progress_from_count(chapter.id,count+1),"xp":int(objective.xp),"coins":int(objective.coins),"items":objective.get("items",[])}
