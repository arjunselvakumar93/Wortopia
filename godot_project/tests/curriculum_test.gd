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
	var legacy = State.fresh()
	legacy.version = 2; legacy.stage = 3; legacy.coins = 42; legacy.erase("learning"); legacy.erase("bookmarks"); legacy.erase("session_history"); legacy.erase("rewarded_exercises")
	var file = FileAccess.open(State.SAVE_PATH,FileAccess.WRITE); file.store_string(JSON.stringify(legacy)); file.close()
	game = load("res://scenes/adventure.tscn").instantiate(); root.add_child(game)
	await process_frame; await process_frame
	check(game.state.data.version==3 and game.state.data.stage==3 and game.state.data.coins==42,"Version 2 save migrates without losing story progress")
	var report: Dictionary = game.curriculum.validate()
	check(report.errors.is_empty(),"Curriculum validator reports no errors")
	check(report.topics==26,"All 26 topic categories load")
	check(report.vocabulary==130,"130 supplementary starter entries load")
	check(game.curriculum.catalog.listening.size()==60,"60 listening activities load")
	check(game.curriculum.catalog.reading.size()==60,"60 reading activities load")
	check(game.curriculum.catalog.writing.size()==50,"50 writing activities load")
	check(report.grammar==20,"20 grammar lessons load")
	check(report.mini_games==4,"Four mini-game definitions load")
	var game_kinds: Dictionary = {}
	for question in game.curriculum.mini_game_questions(""): game_kinds[question.kind]=true
	check(["bakery_boss","article","sentence_express","meaning"].all(func(kind): return game_kinds.has(kind)),"All four mini-game mechanics produce dynamic questions")
	var audio_valid = true
	for exercise in game.curriculum.catalog.listening:
		var stream = load(exercise.audio)
		if stream==null or stream.get_length()<0.3: audio_valid=false
	check(audio_valid,"All listening activities reference playable audio")
	var ids: Dictionary = {}
	for word in game.curriculum.catalog.vocabulary: ids[word.id]=true
	check(ids.size()==game.curriculum.catalog.vocabulary.size(),"Vocabulary IDs are unique")
	var sample = game.curriculum.catalog.vocabulary[0]
	game.state.introduce(sample.id)
	check(game.state.data.learning[sample.id].state=="introduced","Vocabulary discovery persists")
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
	check(nameplates.size()>=6,"Every named humanoid NPC has a dark billboard nameplate")
	game.resume_game(); game.player.position=Vector3(-3.8,0.2,3.8)
	await process_frame; await process_frame
	var prompt_style = game.prompt_panel.get_theme_stylebox("panel") as StyleBoxFlat
	check(game.prompt_panel.visible and prompt_style.bg_color.a>0.8,"Screen-space interaction prompt is visible with opaque contrast")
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
	game.queue_free(); await process_frame; await process_frame
	print("RESULT: %d curriculum checks; %d failures" % [checks,failures.size()])
	quit(0 if failures.is_empty() else 1)
