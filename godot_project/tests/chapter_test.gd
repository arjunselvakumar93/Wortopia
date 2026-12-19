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
	var container: Control = game.modal if is_instance_valid(game.modal) else game.ui
	for node in container.find_children("*","Button",true,false):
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
	check(game.state.data.story.unlocked_chapters.has("chapter-02") and game.state.data.story.chapter_id=="chapter-01","Chapter 2 unlocks without interrupting Chapter 1")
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
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_01_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
		game.state.data=saved
	await bakery_chapter()
	await shopping_chapter()
	await master_chapter()
	await friendship_chapter()
	postal_chapter()
	kitchen_chapter()
	tiger_chapter()
	festival_chapter()
	print("RESULT: %d checks; %d failures" % [checks,failures.size()])
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures.is_empty() else 1)

func bakery_chapter() -> void:
	var before: Dictionary = game.state.data.duplicate(true)
	var phase_one := before.duplicate(true)
	for field in ["completed_chapters","claimed_story_rewards","unlocked_story_chapters","bakery_quest"]:
		phase_one.erase(field)
	var legacy_file := FileAccess.open(game.State.SAVE_PATH,FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify(phase_one))
	legacy_file.close()
	var fresh_state = game.State.new()
	check(not fresh_state.activate_chapter("chapter-02"),"Chapter 2 cannot start before Chapter 1")
	check(game.state.load_save(),"Completed Phase 1 save loads")
	game.restore_position()
	game.resume_game()
	game.journal()
	choose("Start Chapter 2")
	check(game.state.data.story.chapter_id=="chapter-02" and game.state.data.stage==5,"Journal activates Chapter 2 while preserving legacy stage")
	check(game.state.data.completed_chapters==["chapter-01"] and game.state.data.claimed_story_rewards.size()==5,"Chapter 1 history and claims survive activation")
	check(game.state.data.items==before.items and game.state.data.coins==before.coins and game.state.data.xp==before.xp,"Activation preserves inventory and balances")
	check(not game.state.complete_objective("finish-bakery-order"),"Final challenge cannot complete out of order")
	game.interact("bakery_learning")
	game.interact("joseph_workbench")
	choose("Ja, gern!")
	for word in ["das Brötchen","die Brezel","das Brot"]:
		inspect_bakery(word)
		choose("Continue exploring")
	check(game.state.data.story.completed_objectives==["meet-joseph","learn-bakery-words"],"Physical cards teach three words before the order")
	game.interact("joseph_workbench")
	choose("Bestellung merken")
	inspect_bakery("das Brötchen")
	choose("+1")
	choose("Continue exploring")
	game.interact("joseph_workbench")
	choose("Korb abgeben")
	check(game.bakery_quest.step(game)==3,"An incomplete quantity cannot be delivered")
	choose("Ich versuche es noch mal")
	inspect_bakery("das Brot")
	choose("+1")
	choose("Continue exploring")
	inspect_bakery("die Brezel")
	choose("+1")
	choose("Continue exploring")
	check(game.state.load_save() and game.state.data.room=="bakery_learning" and game.state.data.bakery_quest.basket.size()==3,"Mid-order reload restores location and basket")
	game.restore_position()
	inspect_bakery("das Brötchen")
	choose("+1")
	choose("Continue exploring")
	game.interact("joseph_workbench")
	choose("Korb abgeben")
	check(game.bakery_quest.step(game)==3,"An extra product blocks an otherwise correct order")
	choose("Ich versuche es noch mal")
	inspect_bakery("das Brot")
	choose("−1")
	choose("Continue exploring")
	game.interact("joseph_workbench")
	choose("Korb abgeben")
	check(game.bakery_quest.step(game)==4,"Correct quantities advance to the final challenge")
	choose("Eine Brot")
	check(game.state.data.mistakes[-1].answer=="eine Brot","Article mistakes enter revision")
	choose("Noch einmal")
	choose("Ein Brot")
	check(game.state.load_save() and game.state.data.completed_chapters==["chapter-01","chapter-02"],"Chapter completion survives reload alongside Chapter 1")
	check(game.state.data.claimed_story_rewards.size()==10 and not game.state.complete_objective("finish-bakery-order"),"Completed reward cannot be replayed")
	check("chapter-03" in game.state.data.unlocked_story_chapters and game.state.data.story.chapter_id=="chapter-02","Chapter 3 unlocks with explicit activation")

func inspect_bakery(word: String) -> void:
	inspect_product(word,"bakery")

func inspect_product(word: String, location: String) -> void:
	for object in game.vocabulary_objects:
		if object.location_id==location and object.entry.display_german==word:
			game.interact("vocab:"+object.object_id)
			return
	check(false,"Physical product exists: "+word)

func shopping_chapter() -> void:
	var fresh_state = game.State.new()
	check(not fresh_state.activate_chapter("chapter-03"),"Chapter 3 rejects early activation")
	# Save in the open approach and walk to the market prompt in Chromium.
	game.teleport(Vector3(-18,0,0),"town")
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_02_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
	var coins: int = game.state.data.coins
	game.journal()
	choose("Start Chapter 3")
	check(game.state.data.story.chapter_id=="chapter-03" and game.state.data.stage==5 and game.state.data.completed_chapters==["chapter-01","chapter-02"],"Chapter 3 activation preserves prior history and stage")
	check(game.state.data.claimed_story_rewards.size()==10 and game.state.data.coins==coins,"Activation preserves claims and coins")
	check(game.state.data.shopping_quest.basket.is_empty(),"New shopping basket starts empty")
	game.interact("supermarket_learning")
	game.interact("regina_checkout")
	choose("Ja, gern!")
	for word in game.shopping_quest.ORDER:
		inspect_product(word,"supermarket")
		choose("Continue exploring")
	check(game.shopping_quest.step(game)==2,"Four stable grocery records teach before assessment")
	game.interact("regina_checkout")
	choose("Liste merken")
	inspect_product("die Tomate","supermarket")
	choose("+1")
	choose("Continue exploring")
	game.interact("regina_checkout")
	choose("Korb prüfen")
	check(game.shopping_quest.step(game)==3,"An incorrect product keeps shopping open")
	choose("Weiter einkaufen")
	for word in game.shopping_quest.ORDER:
		inspect_product(word,"supermarket")
		for i in int(game.shopping_quest.ORDER[word]):
			choose("+1")
		choose("Continue exploring")
	check(game.state.load_save() and game.state.data.shopping_quest.basket.size()==5 and game.state.data.room=="supermarket","Basket quantities and room survive mid-shopping reload")
	inspect_product("die Tomate","supermarket")
	choose("−1")
	choose("Continue exploring")
	inspect_product("der Apfel","supermarket")
	choose("−1")
	choose("Continue exploring")
	game.interact("regina_checkout")
	choose("Korb prüfen")
	check(game.shopping_quest.step(game)==3,"An incorrect quantity is rejected")
	choose("Weiter einkaufen")
	inspect_product("der Apfel","supermarket")
	choose("+1")
	choose("Continue exploring")
	check(game.shopping_quest.Basket.total_cents(game.state.data.shopping_quest.basket,game.shopping_quest.PRICES)==580,"The complete list totals exactly 580 integer cents")
	game.interact("regina_checkout")
	choose("Korb prüfen")
	choose("5,30 €")
	check(game.shopping_quest.step(game)==4 and game.state.data.mistakes[-1].answer=="5,30 €","Incorrect checkout answer records revision and can be retried")
	check(game.state.load_save() and game.shopping_quest.step(game)==4,"Checkout survives reload")
	game.interact("regina_checkout")
	choose("5,80 €")
	check(game.state.data.coins==coins,"Practice checkout does not debit coins")
	choose("Mit Karte, bitte.")
	choose("Drei Äpfel")
	check(game.state.load_save() and game.state.data.shopping_quest.quiz_index==1,"Final challenge progress survives reload")
	game.interact("regina_checkout")
	choose("einen roten Apfel")
	choose("Mit Karte, bitte.")
	check(game.state.load_save() and game.state.data.completed_chapters==["chapter-01","chapter-02","chapter-03"],"All completed chapters survive reload")
	check(game.state.data.claimed_story_rewards.size()==16 and game.state.data.coins==coins+15 and not game.state.complete_objective("pass-shopping-challenge"),"Shopping rewards pay once")
	check("chapter-04" in game.state.data.unlocked_story_chapters and game.state.data.story.chapter_id=="chapter-03","The Master unlocks for explicit activation")

func master_chapter() -> void:
	check(not game.State.new().activate_chapter("chapter-04"),"Chapter 4 cannot be started early")
	var refs: Array = []
	for lesson in game.curriculum.grammar():
		refs.append(lesson.id)
	var all_references_valid := true
	for exercises in game.grammar_quest.LESSONS.values():
		for exercise in exercises:
			all_references_valid = all_references_valid and exercise.ref in refs
	check(all_references_valid,"All Master reference links resolve to existing Wortopedia lessons")
	game.teleport(Vector3(20,0,-9),"town")
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_03_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
	var coins: int = game.state.data.coins
	game.journal()
	choose("Start Chapter 4")
	check(game.state.data.completed_chapters==["chapter-01","chapter-02","chapter-03"],"Activation retains three completed chapters")
	game.interact("enter_location:school")
	game.interact("john_academy")
	choose("Los geht's")
	game.interact("john_academy")
	choose("Ask John")
	check(game.screen=="ask_john" and game.modal.question.text.contains("du and Sie"),"Master lesson opens Ask John with a contextual question")
	game.resume_game()
	game.interact("john_academy")
	choose("ich")
	choose("Sie")
	check(game.grammar_quest.step(game)==2,"Pronouns include self and formal address")
	choose("lernst")
	check(game.state.data.mistakes[-1].id=="master-verbs-ich","Incorrect conjugation enters revision")
	choose("lerne")
	choose("wohnst")
	choose("sind")
	choose("Deutsch")
	choose("Check sentence")
	check(game.grammar_quest.step(game)==3,"Incomplete sentence keeps the exercise open")
	choose("Reset")
	choose("am Montag")
	choose("lerne")
	check(game.state.load_save() and game.state.data.grammar_quest.tiles==[3,1] and game.state.data.room=="school","Sentence tiles and Academy position survive reload")
	game.interact("john_academy")
	choose("ich")
	choose("Deutsch")
	choose("Check sentence")
	check(game.state.data.learning["master-order-v2"].correct==1,"Fronted time phrase is accepted")
	choose("wo")
	choose("wohnst")
	choose("du")
	choose("Check sentence")
	choose("Bis gleich!")
	game.interact("exit_location:school")
	game.interact("angel")
	choose("Wo wohnst du?")
	choose("Danke, Angel!")
	check(game.state.load_save() and game.state.data.grammar_quest.field_complete,"Angel’s field task survives reload")
	game.interact("enter_location:school")
	game.interact("john_academy")
	choose("einen")
	choose("keine")
	choose("hast")
	choose("du")
	choose("Hunger")
	choose("Check sentence")
	choose("Danke, John!")
	check(game.state.load_save() and game.state.data.completed_chapters.size()==4 and game.state.data.claimed_story_rewards.size()==22,"Four-chapter history and reward claims restore")
	check(game.state.data.coins==coins+20 and not game.state.complete_objective("masters-challenge"),"Chapter 4 rewards are granted once")
	check("chapter-05" in game.state.data.unlocked_story_chapters and game.state.data.story.chapter_id=="chapter-04","The New Friends unlocks for explicit activation")

func friendship_chapter() -> void:
	var quest = game.friendship_quest
	check(quest.Conversation.validate(quest.NODES,quest.ENDPOINTS),"Conversation references resolve")
	check(not game.State.new().activate_chapter("chapter-05"),"Chapter 5 cannot start early")
	check(quest.Planner.CLOCK["halb vier"]==930 and quest.slot("decline").day=="Sonntag","German half-hour and alternate day are structured")
	game.teleport(Vector3(-4,0,10),"town")
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_04_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
	var coins: int = game.state.data.coins
	game.journal()
	choose("Start Chapter 5")
	check(game.state.data.completed_chapters.size()==4 and game.state.data.grammar_quest.field_complete,"Friendship activation retains past chapters and grammar mission")
	game.interact("elisa")
	choose("Ich bin Leo.")
	choose("Bis später!")
	var mistakes: int = game.state.data.mistakes.size()
	game.interact("victor")
	choose("Ich höre gern Musik.")
	choose("Los geht's")
	check(game.state.data.friendship_quest.hobby=="Musik hören" and game.state.data.mistakes.size()==mistakes,"Hobby preferences are saved without being graded")
	game.interact("friend_book")
	choose("< Return")
	game.interact("friend_cup")
	choose("< Return")
	check(quest.step(game)==3 and game.state.data.friendship_quest.seen.size()==2,"Physical leisure items advance the quest")
	game.interact("elisa")
	choose("Leider keine Zeit. Morgen?")
	check(game.state.load_save() and game.state.data.friendship_quest.branch=="decline","Polite decline persists before the alternative reply")
	game.interact("elisa")
	choose("Weiter")
	game.interact("elisa")
	choose("Am Montag")
	check(game.state.data.mistakes[-1].id=="friend-day","Incorrect day records meaningful feedback")
	choose("Noch einmal")
	choose("Am Sonntag")
	check(game.state.load_save() and game.state.data.friendship_quest.planning==1,"Reload retains the agreed day")
	game.interact("elisa")
	choose("16:30 · Park")
	choose("Noch einmal")
	choose("15:30 · Café")
	choose("Ich suche Victor.")
	check(game.state.data.friendship_quest.meeting==quest.slot("decline"),"Polite refusal converges on a valid Sunday appointment")
	game.interact("victor_park")
	choose("Wir treffen uns im Café.")
	check(game.state.load_save() and game.state.data.friendship_quest.met_victor,"Park conversation checkpoint restores")
	game.interact("elisa")
	choose("Mir geht es gut.")
	choose("Noch einmal")
	choose("Ich wohne in Lindenhof.")
	choose("Ich gehe gern spazieren.")
	choose("Ja, gerne!")
	for word in ["im Café","treffen","wir","uns"]: choose(word)
	choose("Confirm plan")
	choose("Bis später!")
	check(game.state.load_save() and game.state.data.completed_chapters.size()==5 and game.state.data.claimed_story_rewards.size()==29,"All five chapters and reward claims restore")
	check(game.state.data.coins==coins+20 and not game.state.complete_objective("friendship-finale"),"Friendship reward grants once")
	check("chapter-06" in game.state.data.unlocked_story_chapters,"The Lost Postman is eligible after Chapter 5")
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_05_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()

func postal_chapter() -> void:
	var quest = game.postal_quest
	var engine = quest.delivery
	var completed: Array = []
	check(engine.validate(),"Postal catalog references are valid")
	check(not engine.valid_address({"street":"Lindenstraße","number":0,"postal_code":"00006","town":"Lindenhof"}),"House number must be positive")
	check(engine.attempt("monica-letter","residential","joseph",quest.Route.NORMAL,completed)=="wrong-recipient","Wrong recipient preserves the letter")
	check(not game.State.new().activate_chapter("chapter-06"),"Chapter 6 cannot start early")
	var coins: int = game.state.data.coins
	check(game.state.activate_chapter("chapter-06") and game.state.data.completed_chapters.size()==5,"Postal activation retains Chapter 1–5 history")
	game.journal()
	choose("Postal notes")
	check(game.modal.find_children("*","ScrollContainer",true,false).size()==1,"Postal field notes open from the journal")
	choose("Journal")
	game.resume_game()
	game.room = "town"
	game.interact("david_square")
	choose("Ja, gern!")
	game.interact("david_square")
	for row in quest.ADDRESS:
		choose(row[1])
	check(quest.step(game)==2,"Address card covers all six fields")
	game.interact("postal-sign")
	check(quest.step(game)==2,"Postal sign requires directions first")
	game.interact("david_square")
	choose("Zur Straße")
	game.interact("postal-sign")
	game.interact("david_square")
	for row in quest.SORT:
		choose(row[1])
	game.interact("monica")
	choose(quest.description("regina-letter"))
	check(game.state.data.postal_quest.completed.is_empty(),"Wrong destination preserves all items")
	choose("Try again")
	choose(quest.description("monica-letter"))
	check(game.state.load_save() and game.state.data.postal_quest.completed==["monica-letter"],"Mid-route reload restores delivered items")
	game.room = "supermarket"
	game.interact("regina_checkout")
	choose(quest.description("regina-letter"))
	game.room = "bakery_learning"
	game.interact("joseph_workbench")
	choose(quest.description("joseph-parcel"))
	check(quest.step(game)==5 and game.state.data.coins==coins,"Flexible delivery order leaves coins intact")
	game.room = "town"
	game.interact("david_square")
	choose("Verstanden")
	game.interact("monica")
	choose("Entschuldigung, wo ist der Park?")
	check(game.state.load_save() and game.state.data.postal_quest.asked,"Missing parcel conversation restores")
	game.interact("victor_postal")
	choose(quest.description("victor-parcel"))
	game.interact("david_square")
	for row in quest.FINAL:
		choose(row[1])
	for tile in ["Entschuldigung,","wo","ist","die Post?"]:
		choose(tile)
	choose("Confirm question")
	choose("Gern!")
	check(game.state.load_save() and game.state.data.completed_chapters.size()==6,"Chapter 6 completion restores")
	check("chapter-07" in game.state.data.unlocked_story_chapters,"The Missing Train unlocks after Chapter 6")
	check(game.state.data.coins==coins+20 and not game.state.complete_objective("postal-finale"),"Postal reward grants once")
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_06_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
	var rail = game.train_quest
	check(game.state.activate_chapter("chapter-07"),"Activate The Missing Train")
	game.interact("msd")
	choose("Zum Bahnhof")
	for object in game.vocabulary_objects:
		if object.location_id == "railway_station" and object.entry.display_german in rail.WORDS:
			game.inspect_vocabulary_object(object)
	check(rail.step(game)==2,"Eight physical inspections complete the station tour")
	game.interact("msd")
	for row in rail.LESSON: choose(row[1])
	game.interact("msd")
	choose("Bergdorf")
	check(game.state.load_save() and game.state.data.train_quest.draft.route=="re-202","Ticket draft survives reload")
	game.interact("msd")
	for label in ["Einfache Fahrt","3 Personen","Samstag","Mit Karte","Kaufen"]: choose(label)
	var paid_balance: int = game.state.data.coins
	check(paid_balance==coins+20 and rail.step(game)==4,"Purchase leaves player coins intact")
	game.interact("msd")
	choose("RE 202")
	check(game.state.load_save() and game.state.data.train_quest.cursor==1,"Announcement checkpoint survives reload")
	game.interact("msd")
	choose("10 Minuten")
	choose("Gleis 3")
	game.interact("msd")
	choose("Verstanden")
	game.interact("rail-platform-2")
	check(rail.step(game)==5,"Wrong platform allows another attempt")
	game.interact("rail-platform-3")
	choose("RE 202")
	game.interact("msd")
	for row in rail.FINAL: choose(row[1])
	for tile in ["Wir","fahren","nach","Bergdorf","Bestätigen","Danke!"]: choose(tile)
	check(game.state.load_save() and "chapter-08" in game.state.data.unlocked_story_chapters,"Completed rail journey unlocks the kitchen")
	check(game.state.data.coins==paid_balance+20 and not game.state.complete_objective("travel-finale"),"Train reward grants once")
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_07_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()

func kitchen_chapter() -> void:
	var quest = game.cooking_quest
	var recipe = quest.Recipe
	var coins: int = game.state.data.coins
	var claims: int = game.state.data.claimed_story_rewards.size()
	var fresh = game.State.new()
	check(not fresh.activate_chapter("chapter-08"),"A fresh game cannot activate the kitchen")
	check(game.state.activate_chapter("chapter-08"),"A completed rail journey admits the player to the kitchen")
	game.resume_game()
	game.teleport(quest.Kitchen.CHEF+Vector3(-0.2,0,-0.25),"restaurant")
	game._process(0.016)
	check(game.nearest.get("id")=="raayan","Raayan has a clear interaction point outside the food displays")
	for row in recipe.TOOLS.values()+recipe.INGREDIENTS.values():
		check(game.curriculum.find_vocabulary(row[0]).get("id")==row.back(),"Kitchen object maps to the existing vocabulary entry for "+row[0])
	check(recipe.restore({"recipe":"unknown","basket":{"onion":2}},3).basket.is_empty(),"Unknown recipe cannot supply ingredients")
	check(recipe.restore({"recipe":recipe.ID,"done":["sink","serve"]},4).done == ["sink"],"Out-of-order preparation checkpoint stops at the last valid action")
	game.interact("raayan")
	choose("In die Küche")
	for id in recipe.TOOLS:
		game.interact("cook-"+id)
	var discovery_xp: int = game.state.data.xp
	game.interact("cook-pot")
	check(game.state.data.xp == discovery_xp and quest.stage(game)==2,"Nine stations advance once and repeated discoveries preserve XP")
	game.interact("raayan")
	choose("Zutaten sammeln")
	game.interact("pantry-potato")
	choose("+ Portion")
	game.interact("raayan")
	check(quest.stage(game)==3,"An extra potato blocks the recipe")
	game.interact("pantry-potato")
	choose("− Portion")
	for id in recipe.ORDER:
		game.interact("pantry-"+id)
		for i in recipe.ORDER[id]: choose("+ Portion")
		if id == "tomato":
			choose("+ Portion")
			check(game.state.load_save() and game.state.data.cooking_quest.basket.tomato==3,"Ingredient quantities survive reload")
			check(not recipe.ingredient_error(game.state.data.cooking_quest.basket).is_empty(),"Three tomatoes require a correction")
			game.interact("pantry-tomato")
			choose("− Portion")
	game.interact("raayan")
	check(quest.stage(game)==4,"Correct ingredients start preparation")
	game.interact("cook-stove")
	choose("Hier arbeiten")
	check(game.state.data.cooking_quest.done.is_empty(),"Premature cooking keeps the next step available")
	for id in recipe.ACTIONS:
		game.interact("cook-"+id)
		choose("Hier arbeiten")
		if id == "knife":
			check(game.state.load_save() and game.state.data.cooking_quest.done == ["sink","knife"] and game.state.data.cooking_quest.station=="knife","Preparation and last station survive reload")
	game.interact("raayan")
	choose(recipe.SEQUENCE[0])
	choose("Undo")
	choose(recipe.SEQUENCE[1])
	choose("Reset")
	check(game.state.data.cooking_quest.sequence.is_empty(),"Undo and Reset clear selected recipe lines")
	choose(recipe.SEQUENCE[2])
	check(game.state.load_save() and game.state.data.cooking_quest.sequence == [2],"Partial sequence survives reload")
	game.interact("raayan")
	for i in [3,0,1]: choose(recipe.SEQUENCE[i])
	choose("Bestätigen")
	game.interact("raayan")
	for row in quest.FINAL: choose(row[1])
	for i in [2,1,3,0]: choose(recipe.SENTENCE[i])
	choose("Bestätigen")
	choose("Guten Appetit!")
	var xp: int = game.state.data.xp
	check(game.state.load_save() and game.state.data.completed_chapters.size()==8 and "chapter-09" in game.state.data.unlocked_story_chapters  ,"Serving dinner unlocks the ninth chapter")
	game.interact("raayan")
	check(game.state.data.coins == coins+20 and game.state.data.claimed_story_rewards.size()==claims+7 and not game.state.complete_objective("serve-friends") and game.state.data.xp==xp,"Revisiting Raayan preserves rewards and chapter history")

func tiger_chapter() -> void:
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_08_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
	var quest = game.investigation
	var evidence = quest.Evidence
	var coins: int = game.state.data.coins
	check(quest.available(game,"tiger"),"Tiger is available before the investigation")
	check(game.state.activate_chapter("chapter-09"),"Dinner unlocks the investigation")
	check(not quest.available(game,"tiger"),"The square interaction disappears during the investigation")
	game.interact("investigation-alex")
	choose("Ich helfe dir")
	game.interact("investigation-alex")
	for i in [2,1,0]: choose(evidence.POSTER[i])
	choose("Bestätigen")
	game.interact("witness-raayan")
	choose("Hast du Tiger gesehen?")
	check(game.state.load_save() and game.state.data.tiger_quest.pending == "raayan","Pending interview survives reload")
	for id in ["raayan","joseph","elisa"]:
		game.interact("witness-"+id)
		if id != "raayan": choose("Hast du Tiger gesehen?")
		choose("Danke!")
	check(not evidence.can_deduce(game.state.data.tiger_quest),"Witness statements alone cannot solve the case")
	for id in ["toy","toy","bowl","prints"]: game.interact("clue-"+id)
	check(game.state.load_save() and game.state.data.tiger_quest.clues.size()==3,"Three unique clues survive reload")
	game.interact("investigation-alex")
	choose("Eine Katze")
	check(game.state.data.tiger_quest.deduction==0,"An incorrect answer leaves the question open")
	choose("Noch einmal")
	choose("Eine Karotte")
	check(game.state.load_save() and game.state.data.tiger_quest.deduction==1,"Deduction progress survives reload")
	game.interact("investigation-alex")
	choose("Im Park")
	choose("Im Garten")
	game.interact("tiger-park")
	check(not quest.available(game,"tiger-found"),"Searching the park does not find Tiger")
	game.interact("tiger-garden")
	check(game.state.load_save() and quest.available(game,"tiger-found"),"Tiger remains discoverable after reload")
	game.interact("tiger-found")
	game.interact("investigation-alex")
	for i in [1,2,0]: choose(evidence.FINALE[i])
	choose("Bestätigen")
	check(game.state.load_save() and "chapter-10" in game.state.data.unlocked_story_chapters and quest.available(game,"tiger"),"The reunion restores Tiger and unlocks the future festival")
	check(game.state.data.coins==coins+20 and not game.state.complete_objective("tiger-reunion"),"The reunion awards coins once")

func festival_chapter() -> void:
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_09_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
	var quest = game.festival
	var tasks = quest.Tasks
	var coins: int = game.state.data.coins
	check(not game.State.new().activate_chapter("chapter-10"),"Only a completed investigation unlocks the festival")
	check(game.state.activate_chapter("chapter-10"),"Activate The Town Festival")
	check(game.actors["festival-raayan"].root == game.actors.raayan.root and game.actors["festival-john"].root == game.actors.john.root,"Festival roles reuse ordinary NPC instances")
	var prior_room: String = game.room
	game.room = "town"
	quest.update_world(game)
	check(quest.replaces_ordinary_target(game,"raayan") and game.actors.raayan.root.position == quest.ACTORS.raayan[1],"Festival placement replaces the ordinary interaction point")
	game.room = prior_room
	quest.update_world(game)
	check(not quest.replaces_ordinary_target(game,"raayan") and game.actors.raayan.root.position == quest.ordinary_positions.raayan,"Interior entry restores the ordinary actor placement")
	game.interact("festival-mayor")
	choose("Ich helfe")
	game.interact("festival-elisa")
	choose("Spiele um 17 Uhr")
	check(game.state.load_save() and quest.stage(game)==1 and "festival-activities" in game.state.data.festival_quest.done,"Parallel preparations survive reload")
	game.interact("festival-john")
	check(quest.stage(game)==1,"John waits for all preparations")
	game.interact("festival-stock-bread")
	for i in 4: choose("Hinzufügen")
	game.interact("festival-stock-apple")
	for i in 2: choose("Hinzufügen")
	game.interact("festival-joseph")
	check(quest.stage(game)==1,"Extra bread prevents delivery")
	game.interact("festival-stock-bread")
	choose("Entfernen")
	check(tasks.Basket.total_cents(game.state.data.festival_quest.basket,tasks.PRICES)==500,"The fictional total is five euros")
	game.interact("festival-joseph")
	choose("Liefern")
	game.interact("festival-david")
	choose("Einladungen nehmen")
	for id in ["festival-victor","festival-monica"]:
		game.interact(id)
		choose("Bis Samstag!")
	game.interact("msd")
	choose("Auf dem Marktplatz")
	game.interact("festival-cook-serve")
	check(game.state.data.festival_quest.cook==0,"Serving cannot precede preparation")
	for id in ["sink","knife","serve"]: game.interact("festival-cook-"+id)
	check(quest.stage(game)==6 and game.state.data.coins==coins,"Finishing the preparations unlocks John and preserves coins")
	game.interact("festival-john")
	choose(tasks.ASSESSMENT[0][3])
	choose("Hinweis")
	choose(tasks.ASSESSMENT[0][2])
	check(game.state.load_save() and game.state.data.festival_quest.answers==["assisted"],"Assisted assessment answers restore separately")
	game.interact("festival-john")
	for row in tasks.ASSESSMENT.slice(1): choose(row[2])
	for i in [2,0,1]: choose(tasks.INVITATION_TILES[i])
	choose("Bestätigen")
	game.interact("festival-mayor")
	choose("Viel Spaß beim Fest!")
	check(game.state.load_save() and tasks.campaign_complete(game.state.data.completed_chapters),"All ten chapters remain completed after reload")
	game.interact("festival-mayor")
	check("chapter-11" in game.state.data.unlocked_story_chapters and not game.state.activate_chapter("chapter-11"),"Chapter eleven is a future reservation")
	check(game.state.data.coins==coins+25 and not game.state.complete_objective("festival-celebration"),"Celebration rewards are awarded once")
	var library = preload("res://scripts/StudyLibrary.gd").new()
	library.query = "Apfel"
	var matches: Array = library.matching_words(game.curriculum.vocabulary(),game.state.data.bookmarks)
	check(matches.any(func(item): return item.id == "a1-11-003"),"Study search finds the existing apple entry")
	library.query = "apple"
	library.topic = "food"
	check(library.matching_words(game.curriculum.vocabulary(),[]).any(func(item): return item.id == "a1-11-003"),"English search accepts the food topic")
	var xp: int = game.state.data.xp
	game.state.toggle_bookmark("a1-11-003")
	check(game.state.load_save() and "a1-11-003" in game.state.data.bookmarks and game.state.data.xp==xp,"Study bookmarks persist without XP changes")
	if "--browser-fixture" in OS.get_cmdline_user_args():
		var fixture = FileAccess.open("user://completed_chapter_10_fixture.json",FileAccess.WRITE)
		fixture.store_string(JSON.stringify(game.state.data))
		fixture.close()
