extends RefCounted

const SAVE_PATH = "user://chapter_one_v2.json"
const OBJECTIVES = [
	"Find Monica by the fountain · receive your apartment keys",
	"Enter your apartment · the front door on Lindenstraße",
	"Explore three household objects · E near an object",
	"Meet Angel outside · practise a German greeting",
	"Visit Joseph at the bakery · order a Brötchen",
	"Chapter complete! Explore, learn, or visit Tiger in the square."
]
var data: Dictionary = fresh()

static func fresh() -> Dictionary:
	return {"version":2,"stage":0,"coins":20,"xp":0,"items":["Bag: Suitcase"],"vocabulary":[],"objects":[],"activities":[],"mistakes":[],"position":[0,0,17],"room":"town","sensitivity":0.003,"translation":true,"sun_shadows":false,"graphics_quality":"Low" if OS.has_feature("web") else "High"}

func reset() -> void:
	data = fresh()
	save()

func save() -> bool:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return true

func load_save() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not parsed is Dictionary or parsed.get("version",0) != 2:
		return false
	if not parsed.get("stage") is float and not parsed.get("stage") is int:
		return false
	if int(parsed.stage) < 0 or int(parsed.stage) > 5:
		return false
	for key in ["items","vocabulary","objects","activities","mistakes","position"]:
		if not parsed.get(key) is Array:
			return false
	if parsed.position.size() != 3:
		return false
	data = fresh()
	data.merge(parsed,true)
	return true

func advance(expected: int) -> bool:
	if int(data.stage) != expected or expected >= 5:
		return false
	data.stage = expected + 1
	data.xp += 25
	data.coins += 5
	save()
	return true

func learn(word: String) -> void:
	if word not in data.vocabulary:
		data.vocabulary.append(word)
		save()

func finish_activity(mode: String) -> bool:
	if mode in data.activities:
		return false
	data.activities.append(mode)
	data.xp += 15
	save()
	return true
