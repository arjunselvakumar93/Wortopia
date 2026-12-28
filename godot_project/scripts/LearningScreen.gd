extends Panel

var game: Node3D
var engine: RefCounted
var mode = "vocabulary"
var topic = ""
var session: Array = []
var index = 0
var score = 0
var answered = false
var content: VBoxContainer
var topic_select: OptionButton
var mode_select: OptionButton
var length_select: OptionButton
var feedback: Label
var answer_input: LineEdit
var audio_player: AudioStreamPlayer
var scale_factor = 1.0
var study_library = preload("res://scripts/StudyLibrary.gd").new()

const MODES = ["vocabulary","listening","reading","writing","grammar","mini_game"]
const MODE_TITLES = ["Vocabulary discovery","Hören · Listening","Lesen · Reading","Schreiben · Writing","Grammar library","Mini-games"]

func setup(owner_game: Node3D, learning_engine: RefCounted, initial_mode: String = "", initial_topic: String = "") -> void:
	game = owner_game
	engine = learning_engine
	mode = initial_mode if initial_mode in MODES else "vocabulary"
	topic = initial_topic
	scale_factor = float(game.state.data.get("text_scale",1.0))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 72; offset_top = 34; offset_right = -72; offset_bottom = -34
	var style = StyleBoxFlat.new()
	style.bg_color = Color("f6efd9f8")
	style.set_corner_radius_all(24)
	style.shadow_color = Color(0.03,0.10,0.08,0.35)
	style.shadow_size = 18
	add_theme_stylebox_override("panel",style)
	var margin = MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: margin.add_theme_constant_override("margin_"+["left","top","right","bottom"][side],28)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation",14)
	margin.add_child(content)
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	study_library.setup(self)
	show_home()

func clear_content() -> void:
	for child in content.get_children(): child.queue_free()

func label(value: String, size: int = 18, color: Color = Color("24483d")) -> Label:
	var node = Label.new()
	node.text = value
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size",roundi(size*scale_factor))
	node.add_theme_color_override("font_color",color)
	return node

func action(value: String, callback: Callable, primary: bool = true) -> Button:
	var node = Button.new()
	node.text = value
	node.custom_minimum_size = Vector2(150,46*scale_factor)
	node.add_theme_font_size_override("font_size",roundi(17*scale_factor))
	if not primary:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("d9ddca")
		style.set_corner_radius_all(10)
		style.content_margin_left = 14; style.content_margin_right = 14
		node.add_theme_stylebox_override("normal",style)
		node.add_theme_color_override("font_color",Color("24483d"))
	node.pressed.connect(callback)
	return node

func section(color: Color = Color("e4e6d2")) -> VBoxContainer:
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(16)
	style.content_margin_left=22; style.content_margin_right=22; style.content_margin_top=16; style.content_margin_bottom=16
	panel.add_theme_stylebox_override("panel",style)
	content.add_child(panel)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation",10)
	panel.add_child(box)
	return box

func header(title: String, subtitle: String) -> void:
	var row = HBoxContainer.new()
	content.add_child(row)
	var titles = VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(titles)
	titles.add_child(label("A1 · WORTOPIA ACADEMY",13,Color("5d7168")))
	titles.add_child(label(title,32))
	titles.add_child(label(subtitle,16,Color("607068")))
	row.add_child(action("Mein Deutsch",show_dashboard,false))
	row.add_child(action("Close",func(): game.mood_screen(),false))

func show_home() -> void:
	clear_content()
	header("Learn German in Lindenhof","Choose a topic, practice several questions, and keep your story progress safe.")
	var choices = section(Color("e2e8d4"))
	var row = HBoxContainer.new(); row.add_theme_constant_override("separation",12); choices.add_child(row)
	var mode_box = VBoxContainer.new(); mode_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(mode_box)
	mode_box.add_child(label("Learning mode",15))
	mode_select = OptionButton.new(); mode_select.custom_minimum_size=Vector2(260,48); mode_box.add_child(mode_select)
	for title in MODE_TITLES: mode_select.add_item(title)
	mode_select.select(MODES.find(mode))
	var topic_box = VBoxContainer.new(); topic_box.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(topic_box)
	topic_box.add_child(label("Topic · 26 available",15))
	topic_select = OptionButton.new(); topic_select.custom_minimum_size=Vector2(320,48); topic_box.add_child(topic_select)
	topic_select.add_item("All topics · revision mix")
	for item in engine.topics(): topic_select.add_item("%02d · %s" % [item.number,item.title])
	if not topic.is_empty():
		for i in engine.topics().size():
			if engine.topics()[i].id==topic: topic_select.select(i+1)
	var length_box = VBoxContainer.new(); row.add_child(length_box)
	length_box.add_child(label("Session",15))
	length_select = OptionButton.new(); length_select.custom_minimum_size=Vector2(150,48); length_box.add_child(length_select)
	for amount in ["5 questions","10 questions","20 questions"]: length_select.add_item(amount)
	var buttons = HBoxContainer.new(); buttons.add_theme_constant_override("separation",12); choices.add_child(buttons)
	buttons.add_child(action("Start learning  ›",start_selected))
	buttons.add_child(action("Ask John",game.open_ask_john,false))
	buttons.add_child(action("Grammar reference",show_grammar_index,false))
	buttons.add_child(action("Mein Fehlerbuch",show_mistakes,false))
	buttons.add_child(action("Study Library",study_library.home,false))
	var info = section(Color("eadcc6"))
	info.add_child(label("1,017 catalog entries · 960 supplied rows · 150 listening · 150 reading · 100 writing · 20 grammar lessons · 4 mini-game types",20))
	info.add_child(label("All 26 supplied topic tables are integrated with row-level provenance. 102 existing IDs were preserved; formal Goethe checklist validation remains separate.",15,Color("665f52")))

func start_selected() -> void:
	mode = MODES[mode_select.selected]
	topic = "" if topic_select.selected==0 else engine.topics()[topic_select.selected-1].id
	start_session(mode,topic,[5,10,20][length_select.selected])

func start_session(next_mode: String, next_topic: String, amount: int) -> void:
	mode=next_mode; topic=next_topic; index=0; score=0
	session=engine.make_session(mode,topic,amount,game.state.data)
	if session.is_empty():
		show_home(); game.toast("That topic has no exercises in this mode yet. Try All topics."); return
	render_question()

func render_question() -> void:
	answered=false; clear_content()
	var current: Dictionary = session[index]
	header(MODE_TITLES[MODES.find(mode)],"Exercise %d of %d   ·   Score %d   ·   Up to 5 XP" % [index+1,session.size(),score])
	var progress = ProgressBar.new(); progress.max_value=session.size(); progress.value=index; progress.show_percentage=false; progress.custom_minimum_size.y=12; content.add_child(progress)
	var card = section(Color("ffffff"))
	if mode=="vocabulary": render_vocabulary(card,current)
	elif mode=="listening": render_listening(card,current)
	elif mode=="reading": render_reading(card,current)
	elif mode=="writing": render_writing(card,current)
	elif mode=="grammar": render_grammar(card,current)
	else: render_choice(card,current)
	feedback=label("",18); feedback.custom_minimum_size.y=48; content.add_child(feedback)
	var nav=HBoxContainer.new(); nav.add_theme_constant_override("separation",12); content.add_child(nav)
	nav.add_child(action("‹ Learning menu",show_home,false))
	var spacer=Control.new(); spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL; nav.add_child(spacer)
	if index>0: nav.add_child(action("Previous",func(): index-=1; render_question(),false))

func render_vocabulary(card: VBoxContainer, item: Dictionary) -> void:
	game.state.introduce(item.id)
	card.add_child(label("VOCABULARY CARD · "+str(item.topic).to_upper(),13,Color("62746a")))
	card.add_child(label((item.article+" " if not str(item.article).is_empty() else "")+item.german,38))
	card.add_child(label(item.english,24,Color("8a5a35")))
	card.add_child(label(item.example_de+"\n"+item.example_en,18))
	var buttons=HBoxContainer.new(); buttons.add_theme_constant_override("separation",10); card.add_child(buttons)
	buttons.add_child(action("Play pronunciation",func(): game.speak(item.display_german),false))
	buttons.add_child(action("★ Bookmark" if item.id not in game.state.data.bookmarks else "★ Bookmarked",func(): game.state.toggle_bookmark(item.id); render_question(),false))
	buttons.add_child(action("Practice this word",func(): answer(true,item.id,"","discovered")))

func render_listening(card: VBoxContainer, item: Dictionary) -> void:
	card.add_child(label("HÖREN · Listen before reading",13,Color("62746a")))
	card.add_child(label("Which meaning matches the word you heard?",25))
	var controls=HBoxContainer.new(); controls.add_theme_constant_override("separation",10); card.add_child(controls)
	controls.add_child(action("▶ Play audio",func(): play_audio(item,1.0)))
	controls.add_child(action("½ Slow",func(): play_audio(item,0.72),false))
	controls.add_child(action("Transcript after answer",func(): if answered: feedback.text=item.transcript,false))
	choice_grid(card,item)

func play_audio(item: Dictionary, speed: float) -> void:
	var path = str(item.get("audio",""))
	if path.begins_with("browser-tts:"):
		game.speak(str(item.get("script",item.get("transcript",""))))
	elif ResourceLoader.exists(path):
		audio_player.stream=load(path); audio_player.pitch_scale=speed; audio_player.play()
	else: game.toast("Audio file is unavailable.")

func render_reading(card: VBoxContainer, item: Dictionary) -> void:
	card.add_child(label(str(item.document_type).to_upper()+" · "+item.title,13,Color("62746a")))
	var document=Label.new(); document.text=item.text; document.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; document.custom_minimum_size=Vector2(0,90); document.add_theme_font_size_override("font_size",roundi(24*scale_factor)); document.add_theme_color_override("font_color",Color("263f38")); card.add_child(document)
	card.add_child(label(item.question,20))
	choice_grid(card,item)

func render_writing(card: VBoxContainer, item: Dictionary) -> void:
	card.add_child(label(str(item.interface).to_upper()+" · structured writing",13,Color("62746a")))
	card.add_child(label(item.prompt,24))
	answer_input=LineEdit.new(); answer_input.placeholder_text="Type your answer in German"; answer_input.custom_minimum_size=Vector2(0,54); answer_input.add_theme_font_size_override("font_size",roundi(21*scale_factor)); card.add_child(answer_input)
	card.add_child(action("Check answer",func(): check_writing(item)))
	answer_input.text_submitted.connect(func(_value): check_writing(item))

func check_writing(item: Dictionary) -> void:
	var normalized=engine.normalize(answer_input.text)
	var accepted=item.accepted.map(func(value): return engine.normalize(value))
	answer(normalized in accepted,item.id,answer_input.text,item.model)

func render_grammar(card: VBoxContainer, item: Dictionary) -> void:
	card.add_child(label("GRAMMAR · "+item.category,13,Color("62746a")))
	card.add_child(label(item.title,30))
	card.add_child(label(item.explanation,19))
	card.add_child(label(item.example_de,25,Color("8a5a35")))
	card.add_child(label("Common mistake: "+item.common_mistake,16,Color("8b3f36")))
	card.add_child(action("I understand · mark practiced",func(): answer(true,item.id,"","reviewed")))

func render_choice(card: VBoxContainer, item: Dictionary) -> void:
	card.add_child(label(str(item.get("kind","practice")).replace("_"," ").to_upper(),13,Color("62746a")))
	card.add_child(label(item.question,25))
	choice_grid(card,item)

func choice_grid(card: VBoxContainer, item: Dictionary) -> void:
	var grid=GridContainer.new(); grid.columns=2; grid.add_theme_constant_override("h_separation",10); grid.add_theme_constant_override("v_separation",10); card.add_child(grid)
	var options: Array=item.options.duplicate(); options.shuffle()
	for value in options:
		var choice=action(value,func(): answer(value==item.answer,item.id,value,item.answer))
		choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL; grid.add_child(choice)

func answer(correct: bool, exercise_id: String, supplied: String, expected: String) -> void:
	if answered: return
	answered=true
	var entry_id=exercise_id
	if session[index].has("vocabulary_ids") and not session[index].vocabulary_ids.is_empty(): entry_id=session[index].vocabulary_ids[0]
	if session[index].has("word_id"): entry_id=session[index].word_id
	game.state.record_learning(entry_id,correct,mode,supplied,expected)
	if correct:
		score+=1
		var rewarded=game.state.reward_exercise(exercise_id,5)
		feedback.text="✓ Richtig! +5 XP" if rewarded else "✓ Richtig! Already rewarded; practice still counts."
		feedback.add_theme_color_override("font_color",Color("23704b"))
	else:
		feedback.text="Not yet. Correct answer: "+expected+" · added to Mein Fehlerbuch."
		feedback.add_theme_color_override("font_color",Color("9b3d34"))
	var next=action("Session summary" if index+1>=session.size() else "Next exercise  ›",finish_or_next)
	content.add_child(next)

func finish_or_next() -> void:
	if index+1<session.size(): index+=1; render_question()
	else: show_summary()

func show_summary() -> void:
	game.state.finish_session(mode,topic,score,session.size())
	clear_content(); header("Session complete","Real progress, saved on this device.")
	var box=section(Color("dce8d3")); box.add_child(label("%d / %d correct" % [score,session.size()],40)); box.add_child(label("Review mistakes now or start another mixed session. First-time correct answers award XP; repeats do not create unlimited rewards.",18))
	var row=HBoxContainer.new(); row.add_theme_constant_override("separation",12); box.add_child(row); row.add_child(action("Practice again",func(): start_session(mode,topic,session.size()))); row.add_child(action("Learning menu",show_home,false)); row.add_child(action("Mein Fehlerbuch",show_mistakes,false))

func show_dashboard() -> void:
	clear_content(); header("Mein Deutsch","Metrics calculated from your saved learning history.")
	var counts={"introduced":0,"practiced":0,"recently_mastered":0,"needs_revision":0}
	for record in game.state.data.learning.values():
		var status=str(record.get("state","introduced")); counts[status]=int(counts.get(status,0))+1
	var box=section(Color("dce8d3")); box.add_child(label("%d available   ·   %d introduced   ·   %d practiced   ·   %d mastered   ·   %d to revise" % [engine.catalog.vocabulary.size(),counts.introduced,counts.practiced,counts.recently_mastered,counts.needs_revision],22))
	box.add_child(label("Sessions completed: %d   ·   Story objective: %d / 5   ·   Coins: %d   ·   XP: %d" % [game.state.data.session_history.size(),game.state.data.stage,game.state.data.coins,game.state.data.xp],18))
	var scroll=ScrollContainer.new(); scroll.custom_minimum_size=Vector2(0,350); scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL; content.add_child(scroll)
	var topic_panel=PanelContainer.new(); topic_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL; scroll.add_child(topic_panel)
	var topic_style=StyleBoxFlat.new(); topic_style.bg_color=Color("e4e6d2"); topic_style.set_corner_radius_all(16); topic_style.content_margin_left=22; topic_style.content_margin_right=22; topic_style.content_margin_top=16; topic_style.content_margin_bottom=16; topic_panel.add_theme_stylebox_override("panel",topic_style)
	var topic_box=VBoxContainer.new(); topic_panel.add_child(topic_box); topic_box.add_child(label("Topic progress",22))
	for item in engine.topics():
		var available=engine.vocabulary(item.id).size(); var learned=0
		for word in engine.vocabulary(item.id):
			if game.state.data.learning.has(word.id): learned+=1
		topic_box.add_child(label("%02d  %-32s  %d / %d" % [item.number,item.title,learned,available],14))
	content.add_child(action("‹ Learning menu",show_home,false))

func show_grammar_index(query: String = "") -> void:
	clear_content(); header("Wortopedia grammar","John's reviewed A1 reference library · static lessons, not an AI chatbot.")
	var search=LineEdit.new(); search.placeholder_text="Search grammar: articles, questions, modal verbs..."; search.text=query; search.custom_minimum_size=Vector2(0,48); search.add_theme_font_size_override("font_size",roundi(19*scale_factor)); content.add_child(search)
	var scroll=ScrollContainer.new(); scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL; content.add_child(scroll)
	var list=VBoxContainer.new(); list.size_flags_horizontal=Control.SIZE_EXPAND_FILL; scroll.add_child(list)
	for lesson in engine.grammar():
		if not query.is_empty() and query.to_lower() not in (lesson.title+" "+lesson.explanation).to_lower(): continue
		var row=HBoxContainer.new(); list.add_child(row)
		var description=label(lesson.title+"\n"+lesson.explanation,16); description.size_flags_horizontal=Control.SIZE_EXPAND_FILL; row.add_child(description)
		row.add_child(action("Open lesson",func(): session=[lesson]; index=0; score=0; mode="grammar"; render_question(),false))
	search.text_submitted.connect(func(value): show_grammar_index(value))
	content.add_child(action("‹ Learning menu",show_home,false))

func show_mistakes() -> void:
	clear_content(); header("Mein Fehlerbuch","Your recent mistakes and the expected answers.")
	var scroll=ScrollContainer.new(); scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL; content.add_child(scroll)
	var list=VBoxContainer.new(); list.size_flags_horizontal=Control.SIZE_EXPAND_FILL; scroll.add_child(list)
	var mistakes: Array=game.state.data.mistakes
	if mistakes.is_empty(): list.add_child(label("No learning mistakes yet. Tiger is impressed and slightly suspicious.",20))
	for i in range(maxi(0,mistakes.size()-20),mistakes.size()):
		var mistake=mistakes[i]
		if mistake is Dictionary: list.add_child(label("%s · Your answer: %s · Correct: %s" % [mistake.get("mode","practice"),mistake.get("answer","—"),mistake.get("expected","—")],16))
		else: list.add_child(label(str(mistake),16))
	content.add_child(action("Retry difficult words",func(): start_session("vocabulary","",10)))
	content.add_child(action("‹ Learning menu",show_home,false))
