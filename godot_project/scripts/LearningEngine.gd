extends RefCounted

const CATALOG_PATH = "res://curriculum/a1/catalog.json"
var catalog: Dictionary = {}
var vocabulary_by_display: Dictionary = {}

func load_catalog() -> bool:
	if not FileAccess.file_exists(CATALOG_PATH): return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if not parsed is Dictionary: return false
	catalog = parsed
	vocabulary_by_display.clear()
	for item in catalog.get("vocabulary",[]):
		var key := normalize(str(item.get("display_german","")))
		if not vocabulary_by_display.has(key):
			vocabulary_by_display[key] = item
	return validate().errors.is_empty()

func validate() -> Dictionary:
	var errors: Array[String] = []
	var topic_ids: Dictionary = {}
	for topic in catalog.get("topics",[]):
		if not topic.has("id") or not topic.has("title"): errors.append("Invalid topic")
		elif topic_ids.has(topic.id): errors.append("Duplicate topic "+topic.id)
		else: topic_ids[topic.id]=true
	var ids: Dictionary = {}
	for word in catalog.get("vocabulary",[]):
		if str(word.get("german","")).is_empty() or str(word.get("english","")).is_empty(): errors.append("Missing word text")
		if ids.has(word.get("id","")): errors.append("Duplicate vocabulary ID "+str(word.get("id","")))
		ids[word.get("id","")]=true
		if not topic_ids.has(word.get("topic","")): errors.append("Missing topic for "+str(word.get("id","")))
		if word.get("article","") not in ["","der","die","das"]: errors.append("Invalid article "+str(word.get("id","")))
	var exercise_ids: Dictionary = {}
	for mode in ["listening","reading","writing"]:
		for exercise in catalog.get(mode,[]):
			if exercise_ids.has(exercise.get("id","")): errors.append("Duplicate exercise "+str(exercise.get("id","")))
			exercise_ids[exercise.get("id","")]=true
			if not topic_ids.has(exercise.get("topic","")): errors.append("Exercise topic missing "+str(exercise.get("id","")))
			if mode=="listening" and not str(exercise.get("audio","")).begins_with("browser-tts:") and not ResourceLoader.exists(exercise.get("audio","")): errors.append("Missing audio "+str(exercise.get("audio","")))
			if mode in ["listening","reading"] and (exercise.get("options",[]).size()<2 or exercise.get("answer","") not in exercise.get("options",[])): errors.append("Invalid choices "+str(exercise.get("id","")))
			if mode=="writing" and exercise.get("accepted",[]).is_empty(): errors.append("No accepted answer "+str(exercise.get("id","")))
	return {"errors":errors,"topics":topic_ids.size(),"vocabulary":ids.size(),"exercises":exercise_ids.size(),"grammar":catalog.get("grammar",[]).size(),"mini_games":catalog.get("mini_games",[]).size()}

func topics() -> Array: return catalog.get("topics",[])
func vocabulary(topic: String = "") -> Array:
	return catalog.get("vocabulary",[]).filter(func(v): return topic.is_empty() or v.topic==topic)
func exercises(mode: String, topic: String = "") -> Array:
	var source: Array = catalog.get(mode,[])
	return source.filter(func(e): return topic.is_empty() or e.get("topic","")==topic)
func grammar() -> Array: return catalog.get("grammar",[])
func mini_games() -> Array: return catalog.get("mini_games",[])

func find_vocabulary(display: String) -> Dictionary:
	return vocabulary_by_display.get(normalize(display),{})

func make_session(mode: String, topic: String, length: int, state: Dictionary) -> Array:
	var source: Array
	if mode=="vocabulary": source=vocabulary(topic)
	elif mode=="grammar": source=grammar().filter(func(g): return topic.is_empty() or topic in g.get("related_topics",[]))
	elif mode=="mini_game": source=mini_game_questions(topic)
	else: source=exercises(mode,topic)
	var due: Array = source.filter(func(item): return state.get("learning",{}).get(item.get("id",""),{}).get("state","")=="needs_revision")
	var fresh: Array = source.filter(func(item): return item not in due)
	due.shuffle(); fresh.shuffle()
	var result = due+fresh
	return [] if result.is_empty() else result.slice(0,mini(length,result.size()))

func mini_game_questions(topic: String) -> Array:
	var result: Array = []
	var words = vocabulary(topic)
	for word in words:
		if not str(word.article).is_empty():
			result.append({"id":"article-"+word.id,"topic":word.topic,"kind":"article","question":"Choose the article for “"+word.german+"”","options":["der","die","das"],"answer":word.article,"word_id":word.id})
		result.append({"id":"hunt-"+word.id,"topic":word.topic,"kind":"meaning","question":"Find the meaning of “"+word.display_german+"”","options":meaning_options(word,words),"answer":word.english,"word_id":word.id})
		if word.topic in ["food","shopping"]:
			result.append({"id":"bakery-"+word.id,"topic":word.topic,"kind":"bakery_boss","question":"A customer asks for “"+word.display_german+"”. What should you select?","options":meaning_options(word,words),"answer":word.english,"word_id":word.id})
		if word.topic in ["sentences","greetings","verbs"]:
			var sentence = "Heute lernen wir "+word.display_german+"."
			result.append({"id":"express-"+word.id,"topic":word.topic,"kind":"sentence_express","question":"Choose the correctly ordered sentence.","options":[sentence,"Heute wir "+word.display_german+" lernen.","Lernen heute "+word.display_german+" wir.",word.display_german+" wir heute lernen."],"answer":sentence,"word_id":word.id})
	return result

func meaning_options(word: Dictionary, source: Array) -> Array:
	var result: Array = [word.english]
	for other in source:
		if other.english not in result: result.append(other.english)
		if result.size()==4: break
	result.shuffle()
	return result

static func normalize(value: String) -> String:
	return " ".join(value.strip_edges().to_lower().replace("ß","ss").trim_suffix(".").split(" ",false))
