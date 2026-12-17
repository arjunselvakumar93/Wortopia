extends RefCounted

const SAVE_PATH = "user://chapter_one_v2.json"
const Story = preload("res://scripts/StoryEngine.gd")
static var story = Story.new()
var data: Dictionary = fresh()

static func fresh() -> Dictionary:
	return {"version":5,"story":story.progress_from_count(Story.FIRST,0),"stage":0,"coins":20,"xp":0,"items":["Bag: Suitcase"],"vocabulary":[],"objects":[],"activities":[],"mistakes":[],"position":[0,0,17],"room":"town","sensitivity":0.003,"translation":true,"sun_shadows":false,"graphics_quality":"Medium" if OS.has_feature("web") else "High","text_scale":1.0,"learning":{},"bookmarks":[],"session_history":[],"rewarded_exercises":[],"source_import_status":"960/960 supplied rows reconciled","discovered_vocabulary":[],"discovered_objects":[],"location_discovery":{},"completed_world_missions":[],"current_world_mission":{},"vocabulary_vision":false,"world_labels":true}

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
	if not parsed is Dictionary:
		return false
	var version = parsed.get("version")
	if not (version is int or version is float) or version != floor(version) or int(version) not in [2,3,4,5]:
		return false
	if not parsed.get("stage") is float and not parsed.get("stage") is int:
		return false
	if parsed.stage != floor(parsed.stage) or parsed.stage < 0 or parsed.stage > 5:
		return false
	for key in ["items","vocabulary","objects","activities","mistakes","position"]:
		if not parsed.get(key) is Array:
			return false
	if parsed.position.size() != 3:
		return false
	var progress: Dictionary
	if parsed.version == 5:
		if not parsed.get("story") is Dictionary:
			return false
		var chapter_id = parsed.story.get("chapter_id")
		var completed = parsed.story.get("completed_objectives")
		if not chapter_id is String or not story.chapters.has(chapter_id) or not completed is Array:
			return false
		progress = story.progress_from_count(chapter_id,completed.size())
		if JSON.stringify(progress) != JSON.stringify(parsed.story):
			return false
	else:
		progress = story.progress_from_count(Story.FIRST,int(parsed.stage))
	data = fresh()
	data.merge(parsed,true)
	data.version = 5
	data.story = progress
	data.stage = progress.completed_objectives.size() if progress.chapter_id == Story.FIRST else 5
	rebuild_story_history()
	var basket = data.get("bakery_quest",{})
	data.bakery_quest = BakeryQuest.restore(basket) if progress.chapter_id == "chapter-02" or data.has("bakery_quest") else {}
	data.shopping_quest = ShoppingQuest.restore(data.get("shopping_quest",{})) if progress.chapter_id == "chapter-03" or data.has("shopping_quest") else {}
	if progress.chapter_id == "chapter-04" or data.has("grammar_quest"):
		data.grammar_quest = GrammarQuest.restore(data.get("grammar_quest"),progress.completed_objectives.size() if progress.chapter_id=="chapter-04" else 6)
	if progress.chapter_id == "chapter-05":
		data.friendship_quest = FriendshipQuest.restore(data.get("friendship_quest"))
	if progress.chapter_id == "chapter-06":
		data.postal_quest = PostalRoute.restore(data.get("postal_quest"),progress.completed_objectives.size())
	if progress.chapter_id == "chapter-07":
		data.train_quest = TrainQuest.restore(data.get("train_quest"),progress.completed_objectives.size())
	if progress.chapter_id == "chapter-08":
		data.cooking_quest = SoupRecipe.restore(data.get("cooking_quest"),progress.completed_objectives.size())
	if progress.chapter_id == "chapter-09":
		data.tiger_quest = TigerEvidence.restore(data.get("tiger_quest"),progress.completed_objectives.size())
	if progress.chapter_id == "chapter-10":
		data.festival_quest = FestivalTasks.restore(data.get("festival_quest"),progress.completed_objectives.size())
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

func complete_objective(objective_id: String) -> bool:
	var result: Dictionary = story.complete(data.story,objective_id)
	if result.is_empty():
		return false
	data.story = result.progress
	if data.story.chapter_id == Story.FIRST:
		data.stage = data.story.completed_objectives.size()
	rebuild_story_history()
	data.xp += result.xp
	data.coins += result.coins
	for item in result.items:
		if item not in data.items:
			data.items.append(item)
	save()
	return true

const BakeryQuest = preload("res://scripts/BakeryQuest.gd")
const ShoppingQuest = preload("res://scripts/ShoppingQuest.gd")
const GrammarQuest = preload("res://scripts/GrammarQuest.gd")
const FriendshipQuest = preload("res://scripts/FriendshipQuest.gd")
const PostalRoute = preload("res://scripts/PostalRoute.gd")
const TrainQuest = preload("res://scripts/TrainQuest.gd")
const SoupRecipe = preload("res://scripts/SoupRecipe.gd")
const TigerEvidence = preload("res://scripts/TigerEvidence.gd")
const FestivalTasks = preload("res://scripts/FestivalTasks.gd")

func rebuild_story_history() -> void:
	var completed_chapters: Array = []
	var claimed: Array = []
	var unlocked := [Story.FIRST]
	var previous: String = Story.FIRST
	while previous != data.story.chapter_id and story.chapters.has(previous) and previous not in completed_chapters:
		completed_chapters.append(previous)
		for objective in story.chapters[previous].objectives:
			claimed.append(previous + "/" + objective.id)
		previous = story.chapters[previous].get("unlocks","")
		if not previous.is_empty() and previous not in unlocked:
			unlocked.append(previous)
	for id in data.story.completed_objectives:
		claimed.append(data.story.chapter_id + "/" + id)
	if data.story.completed_objectives.size() == story.chapters[data.story.chapter_id].objectives.size():
		completed_chapters.append(data.story.chapter_id)
		for id in data.story.unlocked_chapters:
			if id not in unlocked:
				unlocked.append(id)
	data.completed_chapters = completed_chapters
	data.claimed_story_rewards = claimed
	data.unlocked_story_chapters = unlocked

func activate_chapter(chapter_id: String) -> bool:
	if chapter_id == data.story.chapter_id or not story.chapters.has(chapter_id) or chapter_id not in data.story.unlocked_chapters:
		return false
	data.story = story.progress_from_count(chapter_id,0)
	if chapter_id == "chapter-02":
		data.bakery_quest = BakeryQuest.restore({})
	elif chapter_id == "chapter-03":
		data.shopping_quest = ShoppingQuest.restore({})
	elif chapter_id == "chapter-04":
		data.grammar_quest = GrammarQuest.restore({},0)
	elif chapter_id == "chapter-05":
		data.friendship_quest = FriendshipQuest.restore({})
	elif chapter_id == "chapter-06":
		data.postal_quest = PostalRoute.restore({},0)
	elif chapter_id == "chapter-07":
		data.train_quest = TrainQuest.restore({},0)
	elif chapter_id == "chapter-08":
		data.cooking_quest = SoupRecipe.restore({},0)
	elif chapter_id == "chapter-09":
		data.tiger_quest = TigerEvidence.restore({},0)
	elif chapter_id == "chapter-10":
		data.festival_quest = FestivalTasks.restore({},0)
	rebuild_story_history()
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
