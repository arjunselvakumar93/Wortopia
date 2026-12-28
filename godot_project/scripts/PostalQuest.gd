extends RefCounted

const Route = preload("res://scripts/PostalRoute.gd")
const Conversation = preload("res://scripts/ConversationEngine.gd")
const WorldLearning = preload("res://scripts/WorldLearning.gd")
const Builder = preload("res://scripts/SentenceBuilder.gd")
const DAVID := "david_square"
const STEPS := ["meet-david","read-address","walk-directions","sort-mail","deliver-mail","missing-parcel","postal-finale"]
const TARGETS := {
	"monica": ["residential","monica"],
	"joseph_workbench": ["bakery","joseph"],
	"regina_checkout": ["market","regina"],
	"victor_postal": ["park","victor"],
}
const ADDRESS := [
	["Wer ist der Empfänger?", "Monica", "David", "Der Empfänger bekommt den Brief."],
	["Wer ist der Absender?", "David", "Monica", "Der Absender schickt den Brief."],
	["Wie heißt die Straße?", "Lindenstraße", "Lindenhof", "Lindenstraße ist der Straßenname."],
	["Wie lautet die Hausnummer?", "12", "00006", "Die Hausnummer steht hinter dem Straßennamen."],
	["Welche Zahl ist die Postleitzahl?", "00006", "12", "Die Postleitzahl steht vor dem Ort."],
	["Wie heißt der Ort?", "Lindenhof", "Lindenstraße", "Der Ort steht hinter der Postleitzahl."],
]
const SORT := [
	["Wohin geht der Brief für Monica?", "Lindenstraße 12", "Marktplatz 8", "Der Brief geht zu Monica in der Lindenstraße."],
	["Wohin geht das Paket für Joseph?", "Bäckergasse 4", "Parkweg 2", "Joseph arbeitet in der Bäckerei."],
	["Wohin geht der Brief für Regina?", "Marktplatz 8", "Lindenstraße 12", "Regina arbeitet im Supermarkt."],
]
const FINAL := [
	["Wer bekommt den Brief an Monica, Lindenstraße 12?", "Monica", "David", "Der Name oben nennt den Empfänger."],
	["Welche Zahl ist die Hausnummer?", "12", "00006", "Die Zahl hinter der Straße ist die Hausnummer."],
	["Wie fragt Leo höflich nach dem Bahnhof?", "Wie komme ich zum Bahnhof?", "Geh zum Bahnhof!", "Eine Frage ist hier höflicher als ein Befehl."],
	["Die Person wartet gegenüber der Post. Wo ist sie?", "Auf der anderen Seite", "Direkt neben der Post", "Gegenüber bedeutet auf der anderen Seite."],
]
const QUESTION_TILES := ["die Post?","ist","wo","Entschuldigung,"]
const POLITE_QUESTION := "Entschuldigung, wo ist die Post?"
const QUESTION_REFERENCES := {
	1: ["a1-01-002","a1-01-002","src-01-007","src-01-008","src-01-009","a1-01-002"],
	3: ["a1-01-002","a1-01-002","a1-01-002"],
	6: ["a1-01-002","src-01-008","a1-15-002",""],
}
const MONICA_DIRECTIONS := {
	"de":"Suchen Sie jemanden?",
	"en":"Ask which way to the park.",
	"choices":[
		{"text":"Entschuldigung, wo ist der Park?","next":"park"},
		{"text":"Wo ist der Bahnhof?","next":"retry"},
	],
}
const FIELD_NOTES := [
	["The envelope","die Adresse · die Straße · die Hausnummer · die Postleitzahl\nder Brief · das Paket · der Briefkasten · die Post\nder Absender · der Empfänger",
		"Address, street, house number, postal code. Letter, parcel, mailbox, post office. Sender and recipient. On the front, write the recipient’s name, street and number, then postal code and town."],
	["Ask politely","Entschuldigung, wo ist die Post?\nWo ist der Supermarkt? Wie komme ich zum Bahnhof?\nIst die Bäckerei hier in der Nähe? Können Sie mir helfen?",
		"Excuse me, where is the post office? Where is the supermarket? How do I get to the station? Is the bakery nearby? Can you help me?"],
	["Follow directions","Gehen Sie geradeaus. Gehen Sie nach links. Gehen Sie nach rechts.\nBiegen Sie links ab. Biegen Sie rechts ab. Die Post ist dort.",
		"Go straight ahead. Go left. Go right. Turn left. Turn right. The post office is over there."],
	["Describe a location","Die Post ist links. Der Park ist rechts. Die Bäckerei ist in der Nähe.\nDer Briefkasten ist neben der Tür. Ich warte vor der Post.\nDer Garten ist hinter dem Haus. Der Park ist zwischen zwei Straßen.\nDer Bahnhof ist gegenüber dem Park.",
		"Left, right, nearby, next to, in front of, behind, between and opposite. These are language examples. Use the in-world signs for the delivery route."],
	["Confirm the details","Monica, Lindenstraße zwölf, null null null null sechs Lindenhof.\nKönnen Sie den Namen bitte buchstabieren? M – O – N – I – C – A.\nIst das Ihr Paket? Nein, es ist für Victor.",
		"Say the house number as a number and read this fictional postal code digit by digit. Ask for the spelling of a name, then confirm who should get the parcel."],
]
var delivery = Route.engine()

func step(game) -> int:
	return game.state.data.story.completed_objectives.size()

func objective_position(game) -> Vector3:
	var progress: Dictionary = game.state.data.postal_quest
	match step(game):
		2:
			return Route.PRACTICE if progress.checkpoint == 1 else Route.DAVID
		4:
			match game.room:
				"bakery": return Vector3(96,0,-4)
				"bakery_learning": return WorldLearning.BAKERY + Vector3(-5,0,6)
				"supermarket": return WorldLearning.SUPERMARKET + Vector3(-5,0,9)
			if "monica-letter" not in progress.completed:
				return Vector3(-3.8,0,2.4)
			if "joseph-parcel" not in progress.completed:
				return Vector3(13,0,-4.5)
			return Vector3(-23,0,3)
		5:
			if progress.asked:
				return game.friendship_quest.PARK
	return Route.DAVID

func advance(game) -> void:
	var progress: Dictionary = game.state.data.postal_quest
	progress.checkpoint = 0
	progress.tiles.clear()
	game.state.complete_objective(STEPS[step(game)])
	game.checkpoint()
	game.resume_game()

func questions(game, rows: Array, heading: String) -> void:
	var progress: Dictionary = game.state.data.postal_quest
	var index: int = progress.checkpoint
	var row: Array = rows[index]
	var reference: String = QUESTION_REFERENCES[step(game)][index]
	var correct := func():
		if not reference.is_empty():
			game.state.record_learning(reference,true,"postal",row[1],row[1])
		if index + 1 == rows.size():
			if step(game) == 6:
				progress.checkpoint += 1
				game.checkpoint()
				final_question(game)
			else:
				advance(game)
		else:
			progress.checkpoint += 1
			game.checkpoint()
			questions(game, rows, heading)
	var wrong := func():
		if not reference.is_empty():
			game.state.record_learning(reference,false,"postal",row[2],row[1])
		game.dialogue(DAVID, row[3], "Review the address or direction and try again.", [["Try again", func(): questions(game, rows, heading)]])
	var options := [[row[1],correct],[row[2],wrong]]
	if index % 2:
		options.reverse()
	game.dialogue(DAVID, heading + "\n\n" + row[0], row[3] if heading.is_empty() else "Read the information above before choosing.", options)

func talk(game, id: String) -> bool:
	var progress: Dictionary = game.state.data.postal_quest
	if id == "elisa":
		game.dialogue(id,"Monica schreibt ihren Namen mit C: M – O – N – I – C – A.","Elisa helps Leo check the spelling. Monica spells her name with a C.",[["Danke!",game.resume_game]])
		return true
	if id == "alex":
		game.dialogue(id,"Entschuldigung, können Sie mir helfen? So fragt man höflich.","Alex gives Leo a polite phrase to use when asking a stranger for help.",[["Vielen Dank!",game.resume_game]])
		return true
	if id == DAVID:
		match step(game):
			0:
				game.dialogue(id,"Meine Briefe und Pakete! Die Adressen sind durcheinander. Können Sie mir helfen?","My letters and parcels! The addresses are mixed up. Can you help me?",[["Ja, gern!",func(): advance(game)]])
			1:
				questions(game, ADDRESS, "Absender: David · Empfänger: Monica\nLindenstraße 12 · 00006 Lindenhof")
			2:
				game.dialogue(id,"Schauen Sie zum Brunnen. Gehen Sie geradeaus bis zum Postschild.","Face the fountain. Walk straight ahead to the postal sign. Links is left, rechts is right, neben is next to, gegenüber is opposite, and in der Nähe is nearby.",[["Zur Straße",func():
					progress.checkpoint = 1
					game.checkpoint()
					game.resume_game()]])
			3:
				questions(game, SORT, "Monica · Lindenstraße 12   |   Joseph · Bäckergasse 4\nRegina · Marktplatz 8   |   00006 Lindenhof")
			4:
				game.dialogue(id, "Hier sind die Briefe und das Paket.", "Deliver in any order. Keep the envelopes in your journal for reference.", [["Journal",game.journal],["Weiter",game.resume_game]])
			5:
				game.dialogue(id, "Das Paket ist für Victor. Er wartet im Park.", "David almost sent the parcel to a bakery. Ask Monica where to find Victor.", [["Verstanden",func():
					progress.checkpoint = 1
					game.checkpoint()
					game.resume_game()]])
			6:
				if progress.checkpoint == FINAL.size():
					final_question(game)
				else:
					questions(game, FINAL, "Monica · Lindenstraße 12 · 00006 Lindenhof\nGegenüber = opposite. Wie komme ich zum Bahnhof? = How do I get to the station?")
			_:
				game.dialogue(id, "Danke! Alles ist angekommen.", "Thanks! Everything arrived.", [["Gern!",game.resume_game]])
		return true
	if id == "postal-sign" and step(game) == 2 and progress.checkpoint == 1:
		advance(game)
		return true
	if step(game) == 5 and id == "monica":
		if progress.checkpoint == 0:
			game.dialogue(id,"Frag bitte David.","Ask David about the missing parcel first.",[["Weiter",game.resume_game]])
			return true
		Conversation.show_node(game,id,MONICA_DIRECTIONS,func(next: String):
			if next == "retry":
				talk(game,id)
				return
			progress.asked = true
			game.checkpoint()
			game.dialogue(id,"Victor wartet am Parkweg.", "Look for Victor by the park lawn.", [["Vielen Dank!",game.resume_game]]))
		return true
	if not TARGETS.has(id) or step(game) not in [4,5]:
		return false
	if step(game) == 5 and (id != "victor_postal" or not progress.asked):
		return false
	if step(game) == 4 and id == "victor_postal":
		return false
	var issued: Array = Route.NORMAL if step(game) == 4 else [Route.MISSING]
	var options: Array = []
	for mail in issued:
		if mail not in progress.completed:
			options.append([description(mail),func(): hand_over(game,id,mail,issued)])
	options.append(["Weiter",game.resume_game])
	game.dialogue(id,"Ist das für mich?","Check the recipient and address before handing over an item.",options)
	return true

func description(id: String) -> String:
	var item: Dictionary = delivery.deliveries[id]
	var address: Dictionary = delivery.destinations[item.destination].address
	return "%s · %s · %s %d" % [item.item,item.name,address.street,address.number]

func field_notes(game) -> void:
	var panel: Control = game.overlay("Postal field notes","Lindenhof · Addresses and directions")
	var scroll := ScrollContainer.new()
	panel.add_child(scroll)
	scroll.position = Vector2(30,145)
	scroll.size = Vector2(680,330)
	var cards := VBoxContainer.new()
	scroll.add_child(cards)
	cards.custom_minimum_size.x = 650
	for note in FIELD_NOTES:
		var title := Label.new()
		title.text = note[0]
		title.add_theme_color_override("font_color",Color("264438"))
		title.add_theme_font_size_override("font_size",22)
		cards.add_child(title)
		var german := Label.new()
		german.text = note[1]
		german.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		german.add_theme_color_override("font_color",Color("264438"))
		cards.add_child(german)
		if game.state.data.translation:
			var english := Label.new()
			english.text = note[2]
			english.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			english.add_theme_color_override("font_color",Color("647260"))
			cards.add_child(english)
		var listen := Button.new()
		listen.text = "Listen"
		listen.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		listen.pressed.connect(func(): game.speak(note[1]))
		cards.add_child(listen)
	game.button(panel,"Journal",Rect2(230,496,220,48),game.journal)

func final_question(game) -> void:
	var panel: Control = game.overlay("At the post office","Build a polite question. Start with Entschuldigung, then wo ist …")
	var chosen: Array = game.state.data.postal_quest.tiles
	var line: Label = game.text(panel,Builder.answer(QUESTION_TILES,chosen),Rect2(30,257,675,70),24)
	for index in QUESTION_TILES.size():
		var tile: Button = game.button(panel,QUESTION_TILES[index],Rect2(30+index*165,168,155,48),func(): pass)
		tile.disabled = index in chosen
		tile.pressed.connect(func():
			chosen.append(index)
			tile.disabled = true
			line.text = Builder.answer(QUESTION_TILES,chosen)
			game.checkpoint())
	game.button(panel,"Reset",Rect2(30,345,145,45),func():
		chosen.clear()
		game.checkpoint()
		final_question(game))
	game.button(panel,"Confirm question",Rect2(420,345,260,45),func():
		if not Builder.accepts(QUESTION_TILES,chosen,[POLITE_QUESTION]):
			line.text = "Try Reset. Begin with Entschuldigung, wo ist …"
			return
		advance(game)
		game.dialogue(DAVID,"Danke, Leo! Der letzte Brief ist angekommen.","Thanks, Leo! The last letter has arrived.",[["Gern!",game.resume_game]]))

func hand_over(game, id: String, mail: String, issued: Array) -> void:
	var progress: Dictionary = game.state.data.postal_quest
	var target: Array = TARGETS[id]
	var expected_room: String = delivery.destinations[target[0]].room
	var result: String = delivery.attempt(mail,target[0] if game.room == expected_room else "",target[1],issued,progress.completed)
	if result != "delivered":
		game.dialogue(id,"Die Adresse stimmt nicht.","Check the envelope. The item is still in your bag.",[["Try again",func(): talk(game,id)],["Weiter",game.resume_game]])
		return
	if issued.all(func(item): return item in progress.completed):
		advance(game)
	else:
		game.checkpoint()
	game.dialogue(id,"Vielen Dank!","Delivered to the correct recipient.",[["Weiter",game.resume_game]])
