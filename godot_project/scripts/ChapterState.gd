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
	return {"version":4,"stage":0,"coins":20,"xp":0,"items":["Bag: Suitcase"],"vocabulary":[],"objects":[],"activities":[],"mistakes":[],"position":[0,0,17],"room":"town","sensitivity":0.003,"translation":true,"sun_shadows":false,"graphics_quality":"Medium" if OS.has_feature("web") else "High","text_scale":1.0,"learning":{},"bookmarks":[],"session_history":[],"rewarded_exercises":[],"source_import_status":"960/960 supplied rows reconciled","discovered_vocabulary":[],"discovered_objects":[],"location_discovery":{},"completed_world_missions":[],"current_world_mission":{},"vocabulary_vision":false,"world_labels":true}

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
	if not parsed is Dictionary or int(parsed.get("version",0)) not in [2,3,4]:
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
	data.version = 4
	for key in ["learning","bookmarks","session_history","rewarded_exercises"]:
		if not data.has(key) or (key=="learning" and not data[key] is Dictionary) or (key!="learning" and not data[key] is Array):
			data[key] = {} if key=="learning" else []
	data.text_scale = clampf(float(data.get("text_scale",1.0)),0.85,1.35)
	save()
	return true

func discover_object(object_id: String, vocabulary_id: String, location_id: String, reward: int = 3) -> bool:
	var first_word = vocabulary_id not in data.discovered_vocabulary
	if object_id not in data.discovered_objects: data.discovered_objects.append(object_id)
	if first_word:
		data.discovered_vocabulary.append(vocabulary_id)
		introduce(vocabulary_id)
		data.xp += reward
	if not data.location_discovery.has(location_id): data.location_discovery[location_id] = []
	if vocabulary_id not in data.location_discovery[location_id]: data.location_discovery[location_id].append(vocabulary_id)
	save()
	return first_word

func start_world_mission(mission: Dictionary) -> void:
	data.current_world_mission = mission
	save()

func complete_world_mission(vocabulary_id: String) -> bool:
	var mission: Dictionary = data.get("current_world_mission",{})
	if mission.is_empty() or mission.get("target_id","") != vocabulary_id: return false
	var completion_id = str(mission.get("id",""))
	if completion_id not in data.completed_world_missions:
		data.completed_world_missions.append(completion_id)
		data.xp += int(mission.get("reward",10))
	data.current_world_mission = {}
	save()
	return true

func record_learning(entry_id: String, correct: bool, mode: String, answer: String = "", expected: String = "", hint: bool = false) -> void:
	var now = int(Time.get_unix_time_from_system())
	var record: Dictionary = data.learning.get(entry_id,{"state":"introduced","attempts":0,"correct":0,"incorrect":0,"hints":0,"last_practice":0,"next_revision":0,"modes":[]})
	record.attempts = int(record.attempts)+1
	record.correct = int(record.correct)+(1 if correct else 0)
	record.incorrect = int(record.incorrect)+(0 if correct else 1)
	record.hints = int(record.hints)+(1 if hint else 0)
	record.last_practice = now
	if mode not in record.modes: record.modes.append(mode)
	if correct and int(record.correct)>=3 and int(record.incorrect)==0:
		record.state = "recently_mastered"
		record.next_revision = now+7*86400
	elif correct:
		record.state = "practiced"
		record.next_revision = now+2*86400
	else:
		record.state = "needs_revision"
		record.next_revision = now+86400
		var mistake = {"id":entry_id,"mode":mode,"answer":answer,"expected":expected,"time":now}
		data.mistakes.append(mistake)
		if data.mistakes.size()>100: data.mistakes.pop_front()
	data.learning[entry_id] = record
	save()

func introduce(entry_id: String) -> void:
	if not data.learning.has(entry_id):
		data.learning[entry_id] = {"state":"introduced","attempts":0,"correct":0,"incorrect":0,"hints":0,"last_practice":0,"next_revision":0,"modes":[]}
		save()

func reward_exercise(exercise_id: String, amount: int = 5) -> bool:
	if exercise_id in data.rewarded_exercises: return false
	data.rewarded_exercises.append(exercise_id)
	data.xp += amount
	save()
	return true

func finish_session(mode: String, topic: String, correct: int, total: int) -> void:
	data.session_history.append({"mode":mode,"topic":topic,"correct":correct,"total":total,"time":int(Time.get_unix_time_from_system())})
	if data.session_history.size()>30: data.session_history.pop_front()
	save()

func toggle_bookmark(entry_id: String) -> bool:
	if entry_id in data.bookmarks: data.bookmarks.erase(entry_id)
	else: data.bookmarks.append(entry_id)
	save()
	return entry_id in data.bookmarks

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
