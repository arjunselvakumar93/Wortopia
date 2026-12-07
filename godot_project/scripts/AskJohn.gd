extends Control

var game
var engine
var question: LineEdit
var answer: RichTextLabel
var status: Label
var ask_button: Button
var request: HTTPRequest
var endpoint := ""
var last_citations: Array = []

func setup(owner_game, learning_engine) -> void:
	game = owner_game
	engine = learning_engine
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	endpoint = str(ProjectSettings.get_setting("ask_john/backend_url",""))
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--ask-john-url="):
			endpoint = argument.trim_prefix("--ask-john-url=").trim_suffix("/")
	build()

func build() -> void:
	var shade = ColorRect.new()
	shade.color = Color(0.035,0.07,0.065,0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var card = Panel.new()
	card.position = Vector2(150,55)
	card.size = Vector2(980,610)
	var style = StyleBoxFlat.new()
	style.bg_color = Color("f8f2df")
	style.border_color = Color("d0a651")
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0,0,0,0.28)
	style.shadow_size = 16
	card.add_theme_stylebox_override("panel",style)
	add_child(card)

	game.text(card,"ASK JOHN",Rect2(34,24,220,28),16,Color("9b672d"))
	game.text(card,"A friendly guide to A1 German",Rect2(34,54,620,48),31,Color("24483d"))
	game.text(card,"Grounded in Wortopedia · your full save never leaves this device",Rect2(36,101,730,26),15,Color("607068"))
	game.button(card,"×  Close",Rect2(810,27,135,42),close)

	var portrait = Panel.new()
	portrait.position = Vector2(36,145)
	portrait.size = Vector2(170,170)
	var portrait_style = StyleBoxFlat.new()
	portrait_style.bg_color = Color("315f52")
	portrait_style.set_corner_radius_all(18)
	portrait.add_theme_stylebox_override("panel",portrait_style)
	card.add_child(portrait)
	game.text(portrait,"JOHN",Rect2(25,34,120,34),24,Color("f8e6b5"))
	game.text(portrait,"Durairaj",Rect2(25,67,120,30),20,Color.WHITE)
	game.text(portrait,"Deutschlehrer\nA1 tutor",Rect2(25,108,120,48),15,Color("d8e6dd"))

	answer = RichTextLabel.new()
	answer.position = Vector2(230,145)
	answer.size = Vector2(715,285)
	answer.bbcode_enabled = true
	answer.fit_content = false
	answer.scroll_active = true
	answer.add_theme_font_size_override("normal_font_size",19)
	answer.add_theme_font_size_override("bold_font_size",20)
	answer.add_theme_color_override("default_color",Color("24483d"))
	answer.text = "[b]Hallo! Ich bin John.[/b]\n\nAsk about a German word or A1 grammar point, paste a short sentence after “Correct:”, or ask what to practise next.\n\nTry: [color=#8a5a35]Why is it die Wohnung?[/color]"
	card.add_child(answer)

	question = LineEdit.new()
	question.position = Vector2(36,462)
	question.size = Vector2(718,52)
	question.placeholder_text = "Ask about German, or type: Correct: Ich bist Leo"
	question.max_length = 600
	question.add_theme_font_size_override("font_size",19)
	question.text_submitted.connect(func(_value): submit())
	card.add_child(question)
	ask_button = game.button(card,"Ask John",Rect2(770,462,175,52),submit)

	status = game.text(card,"",Rect2(38,523,905,28),14,Color("607068"))
	var mode = "Offline reference ready" if endpoint.is_empty() else "Secure tutor gateway ready"
	status.text = mode+" · Enter sends only your question and minimal learning IDs"
	game.button(card,"Articles",Rect2(36,557,135,38),func(): preset("How do der, die and das work?"))
	game.button(card,"Correct",Rect2(184,557,135,38),func(): preset("Correct: Ich bist Leo"))
	game.button(card,"Practice",Rect2(332,557,135,38),func(): preset("What should I practise next?"))
	game.button(card,"Wortopedia",Rect2(770,557,175,38),func(): game.open_learning("grammar"))

	request = HTTPRequest.new()
	request.timeout = 12.0
	request.request_completed.connect(_request_completed)
	add_child(request)
	question.grab_focus()

func preset(value: String) -> void:
	question.text = value
	question.grab_focus()

func submit() -> void:
	var value = question.text.strip_edges()
	if value.length() < 2: return
	if endpoint.is_empty():
		render_offline(value,"The online tutor is not configured in this static build.")
		return
	ask_button.disabled = true
	status.text = "John is checking the reviewed A1 library…"
	answer.text = "[b]Einen Moment…[/b]\n\nRetrieving the most relevant Wortopedia records."
	var sentence = ""
	if value.to_lower().begins_with("correct:"):
		sentence = value.substr(value.find(":")+1).strip_edges()
	var recent: Array = game.state.data.get("discovered_vocabulary",[]).slice(maxi(0,game.state.data.get("discovered_vocabulary",[]).size()-8))
	var mistakes: Array = []
	for item in game.state.data.get("mistakes",[]).slice(maxi(0,game.state.data.get("mistakes",[]).size()-8)):
		if item is Dictionary: mistakes.append(str(item.get("id","")))
	var payload = {
		"request_id":"game-%d-%d" % [Time.get_unix_time_from_system(),randi()],
		"question":value,
		"sentence":sentence if not sentence.is_empty() else null,
		"interface_language":"en","cefr":"A1",
		"context":{"room":game.room,"story_stage":int(game.state.data.get("stage",0)),"recent_vocabulary_ids":recent,"mistake_ids":mistakes,"grammar_lesson_ids":[]}
	}
	var error = request.request(endpoint+"/v1/tutor/ask",["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(payload))
	if error != OK:
		render_offline(value,"The tutor gateway could not be reached.")

func _request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	ask_button.disabled = false
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		render_offline(question.text,"Tutor unavailable (HTTP %d)." % response_code)
		return
	var data = JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary or str(data.get("short_answer","")).is_empty():
		render_offline(question.text,"The tutor returned an invalid response.")
		return
	render_response(data)

func render_response(data: Dictionary) -> void:
	var output = "[b]John[/b]\n"+escape_bbcode(str(data.short_answer))+"\n"
	var correction = data.get("correction",null)
	if correction is Dictionary:
		output += "\n[b]Correction[/b]\n[color=#a24c32]%s[/color] → [color=#315f52]%s[/color]\n%s\n" % [escape_bbcode(str(correction.original)),escape_bbcode(str(correction.corrected)),escape_bbcode(str(correction.reason))]
	var examples: Array = data.get("examples",[])
	if not examples.is_empty():
		output += "\n[b]Examples[/b]\n"
		for example in examples:
			output += "• %s — %s\n" % [escape_bbcode(str(example.get("german",""))),escape_bbcode(str(example.get("english","")))]
	last_citations = data.get("citations",[])
	if not last_citations.is_empty():
		output += "\n[b]Wortopedia sources[/b]\n"
		for citation in last_citations:
			output += "• %s · %s\n" % [escape_bbcode(str(citation.get("id",""))),escape_bbcode(str(citation.get("title","")))]
	answer.text = output
	status.text = "Grounded answer · %d reviewed source%s · conversation is not saved" % [last_citations.size(),"" if last_citations.size()==1 else "s"]

func render_offline(query: String, reason: String) -> void:
	ask_button.disabled = false
	var words = query.to_lower().replace("?","").split(" ",false)
	var best_grammar: Dictionary = {}
	var best_score = 0
	for lesson in engine.grammar():
		var haystack = (str(lesson.get("title",""))+" "+str(lesson.get("explanation",""))).to_lower()
		var score = 0
		for word in words:
			if word.length()>3 and word in haystack: score += 1
		if score>best_score: best_score=score; best_grammar=lesson
	var best_word: Dictionary = {}
	for entry in engine.vocabulary():
		var german = str(entry.get("german","")).to_lower()
		if german.length()>2 and german in query.to_lower(): best_word=entry; break
	var output = "[b]Offline Wortopedia[/b]\n"+escape_bbcode(reason)+" Core gameplay and the reviewed library remain available.\n\n"
	if not best_word.is_empty():
		output += "[b]%s[/b] means “%s”." % [escape_bbcode(str(best_word.get("display_german",best_word.german))),escape_bbcode(str(best_word.english))]
		if not str(best_word.get("article","")).is_empty(): output += " Its article is [b]%s[/b]." % best_word.article
		output += "\n\nSource: %s" % best_word.id
	elif not best_grammar.is_empty():
		output += "[b]%s[/b]\n%s\n\nExample: %s\nWatch out: %s\n\nSource: %s" % [escape_bbcode(str(best_grammar.title)),escape_bbcode(str(best_grammar.explanation)),escape_bbcode(str(best_grammar.example_de)),escape_bbcode(str(best_grammar.common_mistake)),best_grammar.id]
	else:
		output += "I could not match that safely offline. Open Wortopedia to browse all 20 reviewed grammar lessons, or try naming the German word directly."
	answer.text = output
	status.text = "Offline reference · no network data sent · AI correction unavailable"

func escape_bbcode(value: String) -> String:
	return value.replace("[","[​")

func close() -> void:
	game.resume_game()

