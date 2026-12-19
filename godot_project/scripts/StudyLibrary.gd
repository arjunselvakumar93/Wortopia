extends RefCounted

const PAGE_SIZE := 12
var academy: Control
var query := ""
var topic := ""
var kind := ""
var bookmarks_only := false
var page := 0
var results: VBoxContainer
var summary: Label
var previous: Button
var next: Button
var chapter_topics: Dictionary = {}
var grammar_guidance: Dictionary = {}

func setup(owner: Control) -> void:
	academy = owner
	var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://curriculum/a1/study_chapters.json"))
	if parsed is Dictionary: chapter_topics = parsed
	parsed = JSON.parse_string(FileAccess.get_file_as_string("res://curriculum/a1/study_grammar.json"))
	if parsed is Dictionary: grammar_guidance = parsed

func home() -> void:
	academy.clear_content()
	academy.header("Study Library","Read and revise offline. Your existing Academy progress and bookmarks stay with you.")
	var row := HBoxContainer.new()
	academy.content.add_child(row)
	row.add_child(academy.action("Vocabulary notes",show_vocabulary))
	row.add_child(academy.action("Grammar notes",show_grammar))
	row.add_child(academy.action("Chapter revision",show_chapters))
	row.add_child(academy.action("Downloads",downloads))
	var revision := HBoxContainer.new()
	academy.content.add_child(revision)
	revision.add_child(academy.action("Useful sentences",func(): topic="sentences"; show_vocabulary()))
	revision.add_child(academy.action("My bookmarks",func(): bookmarks_only=true; show_vocabulary()))
	revision.add_child(academy.action("My mistakes",academy.show_mistakes))
	var info = academy.section()
	info.add_child(academy.label("A1 revision guide",26))
	info.add_child(academy.label("Choose a topic, read the German and English examples, then try the relevant Academy exercises. Review mistakes and bookmarked words. The ten story chapters provide practical revision. Independent linguistic review remains outstanding.",20))
	academy.content.add_child(academy.action("‹ Academy",academy.show_home,false))

func scroll_list() -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	academy.content.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	return list

func matching_words(catalog: Array, saved: Array) -> Array:
	var found := []
	var wanted := query.strip_edges().to_lower()
	for item in catalog:
		if not topic.is_empty() and item.topic != topic: continue
		if not kind.is_empty() and item.part_of_speech != kind: continue
		if bookmarks_only and item.id not in saved: continue
		if wanted not in item.display_german.to_lower() and wanted not in item.english.to_lower(): continue
		found.append(item)
	return found

func show_vocabulary() -> void:
	academy.clear_content()
	academy.header("Vocabulary notes","Search German or English. Open a word to read its examples and bookmark it.")
	var filters := HBoxContainer.new()
	academy.content.add_child(filters)
	var search := LineEdit.new()
	search.placeholder_text = "German or English"
	search.text = query
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filters.add_child(search)
	var topics := OptionButton.new()
	topics.fit_to_longest_item = false
	topics.custom_minimum_size.x = 280
	topics.add_item("All topics")
	for item in academy.engine.topics():
		topics.add_item(item.title)
		if topic == item.id: topics.select(topics.item_count-1)
	filters.add_child(topics)
	var types := OptionButton.new()
	types.fit_to_longest_item = false
	types.custom_minimum_size.x = 135
	var values := [""]
	types.add_item("All word types")
	for item in academy.engine.vocabulary():
		if item.part_of_speech not in values:
			values.append(item.part_of_speech)
			types.add_item(item.part_of_speech)
	types.select(maxi(0,values.find(kind)))
	filters.add_child(types)
	var saved := CheckButton.new()
	saved.text = "Bookmarks"
	saved.button_pressed = bookmarks_only
	filters.add_child(saved)
	summary = academy.label("",16)
	academy.content.add_child(summary)
	results = scroll_list()
	var nav := HBoxContainer.new()
	academy.content.add_child(nav)
	nav.add_child(academy.action("‹ Library",home,false))
	previous = academy.action("Previous",func(): page-=1; refresh(),false)
	next = academy.action("Next",func(): page+=1; refresh(),false)
	nav.add_child(previous)
	nav.add_child(next)
	search.text_changed.connect(func(value): query=value; page=0; refresh())
	topics.item_selected.connect(func(index): topic="" if index==0 else academy.engine.topics()[index-1].id; page=0; refresh())
	types.item_selected.connect(func(index): kind=values[index]; page=0; refresh())
	saved.toggled.connect(func(value): bookmarks_only=value; page=0; refresh())
	refresh()

func refresh() -> void:
	for child in results.get_children():
		results.remove_child(child)
		child.queue_free()
	var found := matching_words(academy.engine.vocabulary(),academy.game.state.data.bookmarks)
	page = clampi(page,0,maxi(0,ceili(float(found.size())/PAGE_SIZE)-1))
	summary.text = "%d matches · page %d / %d" % [found.size(),page+1,maxi(1,ceili(float(found.size())/PAGE_SIZE))]
	previous.disabled = page==0
	next.disabled = (page+1)*PAGE_SIZE>=found.size()
	if found.is_empty():
		results.add_child(academy.label("No matches. Change the search or filters."))
	for item in found.slice(page*PAGE_SIZE,(page+1)*PAGE_SIZE):
		results.add_child(academy.action(item.display_german+"  ·  "+item.english,func(): show_word(item),false))

func ask(question: String) -> void:
	academy.game.open_ask_john()
	academy.game.modal.preset(question)

func show_word(item: Dictionary) -> void:
	academy.clear_content()
	academy.header(item.display_german,item.english+" · "+item.part_of_speech+" · "+item.id)
	var list := scroll_list()
	list.add_child(academy.label("Article: "+str(item.article)+" · Plural: "+str(item.plural if not item.plural.is_empty() else "pending verification"),20))
	list.add_child(academy.label(item.example_de,26))
	var translation = academy.label(item.example_en,20)
	translation.visible = bool(academy.game.state.data.translation)
	list.add_child(translation)
	list.add_child(academy.action("Show / hide English example",func(): translation.visible = not translation.visible,false))
	list.add_child(academy.label(str(item.get("validation","Review pending")),15))
	var row := HBoxContainer.new()
	academy.content.add_child(row)
	row.add_child(academy.action("‹ Vocabulary",show_vocabulary,false))
	row.add_child(academy.action("Remove bookmark" if item.id in academy.game.state.data.bookmarks else "Bookmark",func(): academy.game.state.toggle_bookmark(item.id); show_word(item)))
	row.add_child(academy.action("Listen",func(): academy.game.speak(item.display_german),false))
	row.add_child(academy.action("Practise topic",func(): academy.start_session("vocabulary",item.topic,5)))
	row.add_child(academy.action("Ask John",func(): ask("Explain "+item.display_german+". Please include its meaning and article.")))

func show_grammar() -> void:
	academy.clear_content()
	academy.header("Grammar notes","Choose one of the canonical grammar lessons.")
	var list := scroll_list()
	for item in academy.engine.grammar():
		list.add_child(academy.action(item.title,func(): grammar_detail(item),false))
	academy.content.add_child(academy.action("‹ Library",home,false))

func grammar_detail(item: Dictionary) -> void:
	academy.clear_content()
	academy.header(item.title,item.id)
	var list := scroll_list()
	for value in [item.explanation,item.example_de,item.example_en,item.common_mistake]:
		list.add_child(academy.label(value,22))
	var notes: Array = grammar_guidance.get(item.id,[])
	if notes.size() == 5:
		list.add_child(academy.label("Study explanation · review pending",16))
		list.add_child(academy.label(notes[0],20))
		list.add_child(academy.label(notes[1],23))
		list.add_child(academy.label(notes[2],20))
		list.add_child(academy.label(notes[3],20))
		var answer = academy.label(notes[4],20)
		answer.hide()
		list.add_child(academy.action("Reveal answer",func(): answer.visible = not answer.visible,false))
		list.add_child(answer)
	var row := HBoxContainer.new()
	academy.content.add_child(row)
	row.add_child(academy.action("‹ Grammar",show_grammar,false))
	row.add_child(academy.action("Practise grammar",func(): academy.start_session("grammar","",5)))
	row.add_child(academy.action("Ask John",func(): ask("Explain "+item.title+" with an A1 example.")))

func show_chapters() -> void:
	academy.clear_content()
	academy.header("Chapter revision","Review the actual story objectives. Completed chapters are marked.")
	var list := scroll_list()
	for id in academy.game.State.story.chapters:
		var chapter: Dictionary = academy.game.State.story.chapters[id]
		list.add_child(academy.action(chapter.title+(" · completed" if id in academy.game.state.data.get("completed_chapters",[]) else ""),func(): chapter_detail(chapter),false))
	academy.content.add_child(academy.action("‹ Library",home,false))

func chapter_detail(chapter: Dictionary) -> void:
	academy.clear_content()
	academy.header(chapter.title,chapter.id)
	var list := scroll_list()
	for objective in chapter.objectives:
		list.add_child(academy.label(objective.text,20))
	for reference in chapter_topics.get(chapter.id,[]):
		var words: Array = academy.engine.vocabulary(reference).slice(0,5)
		if words.is_empty(): continue
		list.add_child(academy.label("Topic revision · "+reference.capitalize(),20))
		for word in words:
			list.add_child(academy.label(word.display_german+" · "+word.english,18))
		list.add_child(academy.action("Practise "+reference,func(): academy.start_session("vocabulary",reference,5),false))
	var row := HBoxContainer.new()
	academy.content.add_child(row)
	row.add_child(academy.action("‹ Chapters",show_chapters,false))
	row.add_child(academy.action("Academy practice",academy.show_home))
	row.add_child(academy.action("Ask John",func(): ask("Help me revise "+chapter.title+" at A1 level.")))

func downloads() -> void:
	academy.clear_content()
	academy.header("Study downloads","UTF-8 vocabulary files generated from the same catalog used by Academy.")
	var box = academy.section()
	box.add_child(academy.action("Download vocabulary CSV",func(): export_words(false)))
	box.add_child(academy.action("Download Anki TSV",func(): export_words(true)))
	box.add_child(academy.label("The TSV uses German, English and the curriculum ID as separate fields. Missing grammatical details retain their review status."))
	academy.content.add_child(academy.action("‹ Library",home,false))

func export_words(tsv: bool) -> void:
	var keys := ["display_german","english","id"] if tsv else ["id","display_german","english","topic","part_of_speech","article","plural","example_de","example_en","validation"]
	var delimiter := "\t" if tsv else ","
	var rows := PackedStringArray()
	if not tsv: rows.append(delimiter.join(keys))
	for item in academy.engine.vocabulary():
		var fields := PackedStringArray()
		for key in keys:
			var value := str(item.get(key,""))
			fields.append(value.replace("\t"," ").replace("\n"," ") if tsv else '"'+value.replace('"','""')+'"')
		rows.append(delimiter.join(fields))
	var bytes := ("\n".join(rows)+"\n").to_utf8_buffer()
	var filename := "wortopia-a1-flashcards.tsv" if tsv else "wortopia-a1-vocabulary.csv"
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(bytes,filename,"text/tab-separated-values" if tsv else "text/csv")
	else:
		var file := FileAccess.open("user://"+filename,FileAccess.WRITE)
		if file:
			file.store_buffer(bytes)
			academy.game.toast("Saved "+filename+" in your local Wortopia data folder.")
		else: academy.game.toast("Unable to save the study resource.")
