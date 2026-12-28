extends SceneTree

var checks = 0
var failures: Array[String] = []
var game: Node3D

func _initialize() -> void: run.call_deferred()
func check(condition: bool, message: String) -> void:
	checks += 1
	if condition: print("PASS: "+message)
	else: failures.append(message); push_error("FAIL: "+message)

func run() -> void:
	var State = load("res://scripts/ChapterState.gd")
	var Story = preload("res://scripts/StoryEngine.gd")
	var catalog = JSON.parse_string(FileAccess.get_file_as_string(Story.PATH))
	check(Story.validate_catalog(catalog).is_empty(),"Story catalog is valid")
	var broken: Dictionary = catalog.duplicate(true)
	broken.chapters[0].objectives.append(broken.chapters[0].objectives[0])
	check(not Story.validate_catalog(broken).is_empty(),"Duplicate story objective IDs are rejected")
	var fresh_state = State.new()
	check(not fresh_state.complete_objective("order-bread") and fresh_state.data.xp==0,"Out-of-order completion cannot award XP")
	var legacy = State.fresh()
	legacy.version = 2; legacy.stage = 3; legacy.coins = 42; legacy.erase("learning"); legacy.erase("bookmarks"); legacy.erase("session_history"); legacy.erase("rewarded_exercises")
	var file = FileAccess.open(State.SAVE_PATH,FileAccess.WRITE); file.store_string(JSON.stringify(legacy)); file.close()
	game = load("res://scenes/adventure.tscn").instantiate(); root.add_child(game)
	await process_frame; await process_frame
	check(game.state.data.version==5 and game.state.data.stage==3 and game.state.data.coins==42,"Version 2 save migrates to schema 5 without losing story progress")
	check(game.state.data.story.completed_objectives==["meet-monica","enter-apartment","inspect-household"] and not game.state.data.story.unlocked_chapters.has("chapter-02"),"Migration maps legacy stages to stable IDs without unlocking early")
	var migrated_snapshot: Dictionary = game.state.data.duplicate(true)
	for prior_version in [3,4]:
		var prior = State.fresh(); prior.version=prior_version; prior.stage=2; prior.coins=37; prior.items.append("Test: Preserved")
		file=FileAccess.open(State.SAVE_PATH,FileAccess.WRITE); file.store_string(JSON.stringify(prior)); file.close()
		check(game.state.load_save() and game.state.data.version==5 and game.state.data.stage==2 and game.state.data.coins==37 and "Test: Preserved" in game.state.data.items,"Version %d save loads without losing progress"%prior_version)
	var finished = State.fresh()
	finished.version = 4; finished.stage = 5; finished.xp = 125; finished.coins = 55
	finished.bookmarks = ["a1-01-001"]; finished.graphics_quality = "Low"
	file=FileAccess.open(State.SAVE_PATH,FileAccess.WRITE); file.store_string(JSON.stringify(finished)); file.close()
	check(game.state.load_save() and game.state.data.story.unlocked_chapters.has("chapter-02") and game.state.data.xp==125 and game.state.data.coins==55 and game.state.data.bookmarks==finished.bookmarks and game.state.data.graphics_quality=="Low","Completed legacy saves unlock Chapter 2 without replaying rewards or changing preferences")
	var valid_before_corruption: Dictionary = game.state.data.duplicate(true)
	file=FileAccess.open(State.SAVE_PATH,FileAccess.WRITE); file.store_string('{"version":4,"stage":2}'); file.close()
	check(not game.state.load_save() and game.state.data==valid_before_corruption,"Incomplete save is rejected without erasing in-memory progress")
	game.state.data=migrated_snapshot; game.state.save()
	var report: Dictionary = game.curriculum.validate()
	check(report.errors.is_empty(),"Curriculum validator reports no errors")
	check(report.topics==26,"All 26 topic categories load")
	check(report.vocabulary==1017,"Complete reconciled catalog and world supplements load")
	check(game.curriculum.catalog.source_reconciliation.source_rows==960 and game.curriculum.catalog.source_reconciliation.accounted_rows==960,"All 960 supplied source rows are accounted for")
	check(game.curriculum.catalog.source_reconciliation.existing_ids_reused==102,"102 existing stable vocabulary IDs are preserved")
	check(game.curriculum.catalog.source_reconciliation.unresolved_rows==0,"Vocabulary reconciliation has no unresolved source rows")
	check(game.curriculum.catalog.listening.size()==150,"150 listening activities load")
	check(game.curriculum.catalog.reading.size()==150,"150 reading activities load")
	check(game.curriculum.catalog.writing.size()==100,"100 writing activities load")
	check(report.grammar==20,"20 grammar lessons load")
	check(report.mini_games==4,"Four mini-game definitions load")
	var game_kinds: Dictionary = {}
	for question in game.curriculum.mini_game_questions(""): game_kinds[question.kind]=true
	check(["bakery_boss","article","sentence_express","meaning"].all(func(kind): return game_kinds.has(kind)),"All four mini-game mechanics produce dynamic questions")
	var audio_valid = true
	for exercise in game.curriculum.catalog.listening:
		if str(exercise.audio).begins_with("browser-tts:"): continue
		var stream = load(exercise.audio)
		if stream==null or stream.get_length()<0.3: audio_valid=false
	check(audio_valid,"All listening activities reference playable MP3 or German browser speech")
	var ids: Dictionary = {}
	for word in game.curriculum.catalog.vocabulary: ids[word.id]=true
	check(ids.size()==game.curriculum.catalog.vocabulary.size(),"Vocabulary IDs are unique")
	var source_refs: Dictionary = {}
	for word in game.curriculum.catalog.vocabulary:
		for reference in word.get("source_references",[]): source_refs[reference]=true
	check(source_refs.size()==960,"Every source row has a unique catalog provenance reference")
	var location_counts: Dictionary = {}
	for object in game.vocabulary_objects: location_counts[object.location_id]=int(location_counts.get(object.location_id,0))+1
	check(location_counts.get("apartment_living",0)==20 and location_counts.get("apartment_bedroom",0)==20 and location_counts.get("apartment_kitchen",0)==35 and location_counts.get("apartment_bathroom",0)==20,"Apartment contains 95 interactive objects across four furnished rooms")
	check(location_counts.get("bakery",0)==30 and location_counts.get("supermarket",0)==60 and location_counts.get("railway_station",0)==30,"Bakery, supermarket and station meet interactive object targets")
	var expanded_targets = {"school":35,"hospital":35,"restaurant":40,"library":25,"post_office":25,"town_hall":25,"clothing_shop":40,"workplace":35,"police_station":20,"park":40}
	check(expanded_targets.keys().all(func(location): return location_counts.get(location,0)==expanded_targets[location]),"Ten expanded town locations meet their physical vocabulary targets")
	check(game.vocabulary_objects.size()==535,"All 535 physical vocabulary objects are registered")
	var discovery_ids: Dictionary = {}
	for object in game.vocabulary_objects:
		discovery_ids[object.object_id] = true
	check(discovery_ids.size()==535 and discovery_ids.has("world-0001") and discovery_ids.has("world-0535"),"All original discovery IDs remain unique")
	check(game.world_learning.location_counts.keys().all(func(location): return game.world_learning.location_counts[location]>0),"Every planned location retains a discovery total")
	check(game.vocabulary_objects.all(func(object): return is_instance_valid(object.visual)),"Every vocabulary object has an inspectable visual")
	check(expanded_targets.keys().all(func(location): return game.targets.any(func(target): return target.id=="enter_location:"+location) and game.targets.any(func(target): return target.id=="exit_location:"+location) and game.targets.any(func(target): return target.id=="mission_location:"+location)),"Every expanded location has a town entrance, return route and physical mission")
	game.interact("enter_location:school")
	check(game.room=="school" and game.player.position.distance_to(game.world_learning.interior_center("school"))<10.0,"School entrance physically moves the player into its interior")
	game.interact("mission_location:school")
	check(not game.state.data.current_world_mission.is_empty() and game.state.data.current_world_mission.location=="school","Expanded location mission persists its physical target")
	game.interact("exit_location:school")
	check(game.room=="town" and game.player.position.distance_to(game.world_learning.interior_entry("school"))<4.0,"Expanded location return route restores the town")
	check(game.vocabulary_objects.all(func(object): return object.visible and not object.entry.is_empty() and not str(object.entry.get("audio","")).is_empty()),"Every physical object is visible and has vocabulary plus pronunciation support")
	check(game.vocabulary_objects.all(func(object): return object.label != null and not object.label.visible),"Vocabulary labels default to non-overlapping nearest-object mode")
	var sample = game.curriculum.catalog.vocabulary[0]
	game.state.introduce(sample.id)
	check(game.state.data.learning[sample.id].state=="introduced","Vocabulary discovery persists")
	var world_object = game.vocabulary_objects[0]
	var discovery_xp = game.state.data.xp
	check(game.state.discover_object(world_object.object_id,world_object.vocabulary_id,world_object.location_id,3),"Physical object discovery records the vocabulary concept")
	check(not game.state.discover_object(world_object.object_id,world_object.vocabulary_id,world_object.location_id,3) and game.state.data.xp==discovery_xp+3,"Repeated inspection cannot farm discovery XP")
	game.state.start_world_mission({"id":"test-mission","target_id":world_object.vocabulary_id,"reward":10})
	var mission_xp = game.state.data.xp
	check(game.state.complete_world_mission(world_object.vocabulary_id) and game.state.data.xp==mission_xp+10,"Physical vocabulary mission completes and awards its reward once")
	check(not game.state.complete_world_mission(world_object.vocabulary_id) and game.state.data.xp==mission_xp+10,"Completed physical mission cannot be farmed")
	check(game.state.data.location_discovery.has(world_object.location_id),"Location discovery progress persists in schema 5")
	check(game.player.camera.near<=0.08 and game.player.camera.far>=180.0 and game.get_tree().get_nodes_in_group("camera_floor").size()>=4,"Camera clipping and broad-floor obstruction safeguards are active")
	game.state.record_learning(sample.id,false,"writing","wrong",sample.display_german)
	check(game.state.data.learning[sample.id].state=="needs_revision","Incorrect answers schedule revision")
	check(game.state.data.mistakes[-1] is Dictionary,"Structured mistake enters Mein Fehlerbuch")
	game.state.record_learning(sample.id,true,"writing",sample.display_german,sample.display_german)
	check(game.state.data.learning[sample.id].state=="practiced","Correct retry updates vocabulary state")
	check(game.state.toggle_bookmark(sample.id) and sample.id in game.state.data.bookmarks,"Bookmarks persist")
	var xp = game.state.data.xp
	check(game.state.reward_exercise("test-reward",5),"First exercise completion awards XP")
	check(not game.state.reward_exercise("test-reward",5) and game.state.data.xp==xp+5,"Repeat exercise cannot farm XP")
	var session = game.curriculum.make_session("listening","food",5,game.state.data)
	var session_ids: Dictionary = {}
	for item in session: session_ids[item.id]=true
	check(session.size()==5 and session_ids.size()==5,"Learning session contains five non-repeated questions")
	game.state.finish_session("listening","food",4,5)
	check(game.state.data.session_history[-1].correct==4,"Session history persists actual score")
	var nameplates = game.find_children("Nameplate","MeshInstance3D",true,false)
	check(nameplates.size()>=11,"Every named humanoid NPC has a dark billboard nameplate")
	check(["doctor_angel","raayan","david","micheal","alex"].all(func(id): return game.actors.has(id)),"Expanded locations include their finalized named characters")
	check(nameplates.all(func(plate): return plate.visibility_range_begin>=5.0),"NPC nameplates disappear before intersecting the camera near plane")
	game.resume_game(); game.player.position=Vector3(-3.8,0.2,3.8)
	await process_frame; await process_frame
	var prompt_style = game.prompt_panel.get_theme_stylebox("panel") as StyleBoxFlat
	check(game.prompt_panel.visible and prompt_style.bg_color.a>0.8,"Screen-space interaction prompt is visible with opaque contrast")
	check(game.prompt.get_theme_constant("outline_size")>=6 and game.prompt.position.y>=10 and game.prompt_panel.position.y<620,"Interaction text has outline, safe padding and bottom-edge clearance")
	check(game.prompt.text.contains("Monica"),"Interaction prompt identifies nearby NPC")
	game.open_learning("listening","food"); await process_frame
	var learning = game.modal
	check(learning.anchor_right==1.0 and learning.anchor_bottom==1.0,"Learning interface uses responsive full-rect anchors")
	check(learning.topic_select.item_count==27,"Topic selector exposes all 26 topics plus mixed revision")
	learning.show_grammar_index("articles")
	check(learning.content.find_children("*","Button",true,false).any(func(node): return node.text=="Open lesson"),"Grammar library search returns related reviewed lessons")
	learning.start_session("listening","food",5)
	check(learning.session.size()==5 and learning.mode=="listening","Listening UI starts a multi-question session")
	var first = learning.session[0]
	learning.answer(true,first.id,first.answer,first.answer)
	learning.finish_or_next()
	check(learning.index==1,"Correct answer advances to the next question")
	var save_before_tutor: Dictionary = game.state.data.duplicate(true)
	game.open_ask_john(); await process_frame
	var tutor = game.modal
	check(tutor.question != null and tutor.answer != null and tutor.ask_button != null,"Ask John opens from the Academy as a keyboard-accessible tutor panel")
	tutor.preset("What does Wohnung mean?"); tutor.submit(); await process_frame
	check(tutor.answer.text.contains("Wohnung") and tutor.answer.text.contains("Offline Wortopedia"),"Ask John provides a cited offline vocabulary fallback when no gateway is configured")
	check(game.state.data==save_before_tutor,"Ask John transmits no save and does not alter player progress")
	game.queue_free(); await process_frame; await process_frame
	print("RESULT: %d curriculum checks; %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
