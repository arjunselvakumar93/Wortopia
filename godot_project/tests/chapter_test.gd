extends SceneTree

var checks = 0
var failures: Array[String] = []
var game: Node3D

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		push_error("FAIL: "+message)
	else:
		print("PASS: "+message)

func choose(value: String) -> void:
	for node in game.ui.find_children("*","Button",true,false):
		if node.text == value and not node.is_queued_for_deletion() and node.is_visible_in_tree():
			node.pressed.emit()
			return
	check(false,"Choice exists: "+value)

func run() -> void:
	game = load("res://scenes/adventure.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	check(game.screen=="menu","Main menu loads")
	game.state.reset()
	game.session_kind="new"
	game.mood_screen()
	check(game.screen=="mood","Mood selection loads")
	game.choose_mode("story")
	check(game.screen=="cinema","Story starts the animated arrival")
	game.finish_cinematic()
	check(game.screen=="play" and game.player.enabled,"Skipping cinematic enables play")
	game.interact("apartment")
	check(game.room=="town","Apartment remains locked before Monica")
	game.interact("monica")
	await process_frame
	choose("Danke, Monica!")
	check(game.state.data.stage==1,"Monica advances objective")
	check("Key: Apartment keys" in game.state.data.items,"Apartment keys awarded")
	var coins = game.state.data.coins
	game.interact("monica")
	await process_frame
	choose("Danke, Monica!")
	check(game.state.data.coins==coins,"Repeated dialogue does not duplicate reward")
	check(game.state.data.items.count("Key: Apartment keys")==1,"Keys are unique")
	game.interact("apartment")
	check(game.room=="home" and game.state.data.stage==2,"Apartment entry progresses story")
	game.interact("bed")
	game.interact("table")
	game.interact("fridge")
	check(game.state.data.stage==3,"Household vocabulary completes exploration")
	game.interact("bed")
	check(game.state.data.objects.size()==3,"Vocabulary inspection is idempotent")
	game.player.position.z=5.4
	await process_frame
	check(game.room=="town","Walking through apartment doorway returns to town")
	game.interact("angel")
	await process_frame
	choose("Ich heiße Leo. Freut mich!")
	check(game.state.data.stage==4,"German greeting advances story")
	game.interact("bakery")
	game.interact("joseph")
	await process_frame
	choose("I'm ready to order >")
	await process_frame
	choose("Ich bin ein Brötchen.")
	check(game.state.data.stage==4,"Incorrect order preserves objective")
	check(game.state.data.mistakes.size()>0,"Mistakes enter notebook")
	await process_frame
	choose("Try again")
	await process_frame
	choose("Ein Brötchen, bitte.")
	check(game.state.data.stage==5,"Correct order completes chapter")
	check("Food: Fresh Brötchen" in game.state.data.items,"Bread reward granted")
	check(game.state.data.xp==125 and game.state.data.coins==55,"Chapter rewards have exact totals")
	check(game.state.data.story.unlocked_chapters.has("chapter-02") and not game.State.story.chapters.has("chapter-02"),"Chapter 2 unlocks as a planned chapter only")
	check(not game.state.complete_objective("order-bread") and game.state.data.xp==125 and game.state.data.coins==55,"Completing an objective twice cannot replay its rewards")
	game.resume_game()
	game.player.position.z=5.4
	await process_frame
	check(game.room=="town","Walking through bakery doorway returns to town")
	game.interact("bakery")
	game.checkpoint()
	var saved = game.state.data.duplicate(true)
	game.state.data = game.State.fresh()
	check(game.state.load_save(),"Checkpoint can be read")
	check(game.state.data.story.unlocked_chapters.has("chapter-02") and not game.state.complete_objective("order-bread"),"Reload preserves unlock and blocks reward replay")
	check(game.state.data.stage==5 and game.state.data.items==saved.items,"Story and inventory survive load")
	game.restore_position()
	check(game.room=="bakery" and absf(game.player.position.x-96)<0.1,"Room and position restore")
	for mode in ["listening","reading","writing"]:
		game.activity(mode)
		await process_frame
		if mode=="writing":
			game.input_answer.text="Ich heisse Leo."
			game.check_writing()
		else:
			game.mark_activity(true)
		var audio_ready = true
		if mode=="listening":
			audio_ready = load("res://assets/audio/order.mp3").get_length()>0.5
		check(mode in game.state.data.activities and audio_ready,mode+" completion persists")
	var xp = game.state.data.xp
	game.mark_activity(true)
	check(game.state.data.xp==xp,"Learning rewards cannot be farmed")
	check(game.state.data.stage==5,"Switching modes preserves story")
	game.teleport(Vector3(0,0.2,10),"town")
	await create_timer(0.4).timeout
	check(game.player.is_on_floor(),"Player stands on collision geometry")
	var query = PhysicsRayQueryParameters3D.create(Vector3(0,3,10),Vector3(0,-2,10),1)
	check(not game.get_world_3d().direct_space_state.intersect_ray(query).is_empty(),"Ground has a static collision body")
	var start = game.player.position
	var event = InputEventKey.new()
	event.physical_keycode=KEY_W
	event.keycode=KEY_W
	event.pressed=true
	Input.parse_input_event(event)
	await create_timer(0.6).timeout
	event.pressed=false
	Input.parse_input_event(event)
	check(game.player.position.distance_to(start)>0.5,"WASD moves player at runtime")
	check(game.player.animator.current_animation in ["walk","sprint"],"Movement drives skeletal animation")
	game.pause_menu()
	var paused_position = Vector2(game.player.position.x,game.player.position.z)
	await create_timer(0.25).timeout
	check(not game.player.enabled and paused_position.distance_to(Vector2(game.player.position.x,game.player.position.z))<0.01,"Menu stops player movement")
	for quality in ["Low","Medium","High"]:
		game.apply_graphics_quality(quality,false)
		check(game.state.data.graphics_quality==quality and game.sun_light.shadow_enabled==(quality=="High"),quality+" graphics preset applies")
	var file = FileAccess.open(game.State.SAVE_PATH,FileAccess.WRITE)
	file.store_string('{"version":2,"stage":999}')
	file.close()
	check(not game.state.load_save(),"Malformed checkpoint is rejected")
	game.state.data=saved
	game.state.save()
	print("RESULT: %d checks; %d failures" % [checks,failures.size()])
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures.is_empty() else 1)
