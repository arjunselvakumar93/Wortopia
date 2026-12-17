extends RefCounted

const Builder = preload("res://scripts/SentenceBuilder.gd")
const LESSONS := {
	1:[
		{"id":"master-pronouns-self","ref":"grammar-01","title":"Pronoun challenge","teach":"ich = I, du = you (one friend), er/sie/es = he/she/it. Wir = we, ihr = you (friends), sie = they. Capitalized Sie is polite, singular or plural.","prompt":"Leo spricht über sich. ___ lerne Deutsch.","en":"Leo is talking about himself.","options":["ich","du","er"],"accepted":["ich"],"hint":"Use ich for yourself."},
		{"id":"master-pronouns-formal","ref":"grammar-01","title":"Pronoun challenge","teach":"Use du with one friend. Use Sie when addressing a customer politely: Wo wohnen Sie?","prompt":"Guten Tag! Wo wohnen ___?","en":"Good day! Where do you live? (polite)","options":["wir","Sie","ihr"],"accepted":["Sie"],"hint":"Polite address uses capitalized Sie."}
	],
	2:[
		{"id":"master-verbs-ich","ref":"grammar-08","title":"Verb workshop","teach":"Regular verbs often use -e with ich, -st with du and -t with er/sie/es: ich lerne, du wohnst, er macht. Also: ich komme, ich gehe.","prompt":"Ich ___ Deutsch.","en":"I am learning German.","options":["lernst","lerne","lernen"],"accepted":["lerne"],"hint":"With ich, use lerne."},
		{"id":"master-verbs-du","ref":"grammar-08","title":"Verb workshop","teach":"Wohnen is regular: ich wohne, du wohnst, wir wohnen. Sprechen changes its stem: ich spreche, du sprichst.","prompt":"Du ___ in Lindenhof.","en":"You live in Lindenhof.","options":["wohnen","wohnt","wohnst"],"accepted":["wohnst"],"hint":"Du takes -st here."},
		{"id":"master-verbs-wir","ref":"grammar-06","title":"Verb workshop","teach":"Sein is irregular: ich bin, du bist, er ist, wir sind. Haben: ich habe, du hast, wir haben.","prompt":"Wir ___ Freunde.","en":"We are friends.","options":["sind","ist","bist"],"accepted":["sind"],"hint":"Wir sind means we are."}
	],
	3:[
		{"id":"master-order-v2","ref":"grammar-10","title":"Sentence machine","teach":"In a statement the finite verb takes position two. A phrase such as Am Montag counts as one position.","prompt":"Build a statement about learning German on Monday.","en":"I learn German on Monday.","tiles":["Deutsch","lerne","ich","am Montag"],"accepted":["Ich lerne am Montag Deutsch","Am Montag lerne ich Deutsch","Ich lerne Deutsch am Montag","Deutsch lerne ich am Montag"],"hint":"Start with ich or am Montag, then put lerne second."},
		{"id":"master-order-question","ref":"grammar-11","title":"Sentence machine","teach":"In a W-question put the question word first, then the verb. Yes/no questions begin with the verb: Hast du Hunger?","prompt":"Ask someone where they live.","en":"Where do you live?","tiles":["du","wohnst","wo"],"accepted":["Wo wohnst du"],"hint":"Start with wo, then add wohnst."}
	],
	5:[
		{"id":"master-final-article","ref":"grammar-14","title":"Master’s final challenge","teach":"The subject uses the nominative. A direct object usually uses the accusative. Der/ein Apfel becomes den/einen Apfel. Die/eine Banane stays the same.","prompt":"Ich kaufe ___ Apfel.","en":"I am buying an apple.","options":["ein","einen","eine"],"accepted":["einen"],"hint":"Apfel is masculine and here it is the direct object."},
		{"id":"master-final-negation","ref":"grammar-13","title":"Master’s final challenge","teach":"Use kein/keine to negate an indefinite noun: kein Auto, keine Banane. Use nicht for cases such as Ich wohne nicht in Berlin.","prompt":"Das ist ___ Banane.","en":"That is not a banana.","options":["nicht","kein","keine"],"accepted":["keine"],"hint":"Banane is feminine. Use keine before the noun."},
		{"id":"master-final-question","ref":"grammar-12","title":"Master’s final challenge","teach":"A yes/no question begins with the finite verb. Du hast becomes Hast du …?","prompt":"Ask your friend whether they are hungry.","en":"Are you hungry?","tiles":["Hunger","du","hast"],"accepted":["Hast du Hunger"],"hint":"Start with hast, followed by du."}
	]
}
const OBJECTIVES := {1:"pronoun-challenge",2:"verb-workshop",3:"sentence-machine",5:"masters-challenge"}
const TUTOR_PROMPTS := {
	"grammar-01":"What is the difference between du and Sie?",
	"grammar-06":"When do I use bin, bist and sind?",
	"grammar-08":"How do I conjugate regular verbs with ich and du?",
	"grammar-10":"Why does the verb come second in a German sentence?",
	"grammar-11":"How do I form a W-question in German?",
	"grammar-12":"Why does the verb come first in Hast du Hunger?",
	"grammar-13":"When do I use kein instead of nicht?",
	"grammar-14":"Why is it einen Apfel in Ich kaufe einen Apfel?"
}

static func restore(value: Variant, step: int) -> Dictionary:
	var data := {"index":0,"tiles":[],"field_complete":false}
	if not value is Dictionary:
		return data
	data.field_complete = value.get("field_complete",false) == true
	var index = value.get("index")
	var exercises: Array = LESSONS.get(step,[])
	if (index is int or index is float) and index == floor(index) and index >= 0 and index < exercises.size():
		data.index = int(index)
		data.tiles = Builder.restore(value.get("tiles"),exercises[data.index].get("tiles",[]).size())
	return data

func step(game) -> int:
	return game.state.data.story.completed_objectives.size()

func active(game) -> bool:
	return game.state.data.story.chapter_id=="chapter-04" and step(game)<6

func talk(game) -> void:
	match step(game):
		0:
			game.dialogue("john_academy","Willkommen, Leo! Wörter sind wie Zutaten. Jetzt machen wir Sätze daraus.","Words are like ingredients. Let’s turn them into sentences, try one with Angel, and finish with a short challenge.",[["Los geht's",func(): game.state.complete_objective("meet-master"); game.checkpoint(); game.resume_game()]])
		4:
			if game.state.data.grammar_quest.field_complete:
				game.state.complete_objective("grammar-in-town")
				game.checkpoint()
				show(game)
			else:
				game.dialogue("john_academy","Frag Angel: Wo wohnst du? Komm dann zurück.","Ask Angel where she lives, then return to me.",[["Bis gleich!",game.resume_game]])
		6:
			game.dialogue("john_academy","Gut gemacht, Leo! Jetzt kannst du mit deinen Wörtern ganze Sätze bauen.","Well done! You can build sentences with the words you’ve learned.",[["Danke, John!",game.resume_game]])
		_:
			show(game)

func field(game) -> void:
	game.dialogue("angel","Hallo, Leo! Was möchtest du wissen?","Greet Angel informally and ask where she lives.",[
		["Wo wohnst du?",func():
			game.state.data.grammar_quest.field_complete = true
			game.checkpoint()
			game.dialogue("angel","Ich wohne in Lindenhof. Und du?","I live in Lindenhof. Now return to John at the Academy.",[["Danke, Angel!",game.resume_game]])],
		["Wo du wohnst?",func():
			game.state.record_learning("master-field-question",false,"grammar","Wo du wohnst?","Wo wohnst du?")
			game.dialogue("angel","Fast! Wo wohnst du?","In this question, put wohnst immediately after wo.",[["Noch einmal",func(): field(game)]])]])

func show(game, feedback: String = "") -> void:
	var phase := step(game)
	var progress: Dictionary = game.state.data.grammar_quest
	var exercises: Array = LESSONS[phase]
	var exercise: Dictionary = exercises[progress.index]
	var panel: Control = game.overlay(exercise.title,"%d / %d · Wortopedia %s" % [progress.index+1,exercises.size(),exercise.ref])
	game.button(panel,"Open reference",Rect2(484,89,220,40),func():
		for lesson in game.curriculum.grammar():
			if lesson.id == exercise.ref:
				game.open_learning("grammar")
				game.modal.show_grammar_index(lesson.title)
				return)
	game.text(panel,exercise.teach,Rect2(30,145,680,86),17)
	game.text(panel,exercise.prompt,Rect2(30,235,680,42),22)
	if game.state.data.translation:
		game.text(panel,exercise.en,Rect2(30,275,680,30),15)
	game.text(panel,feedback,Rect2(30,420,680,72),16)
	game.button(panel,"Hint",Rect2(223,496,120,48),func(): show(game,exercise.hint))
	game.button(panel,"Listen",Rect2(352,496,122,48),func(): game.speak(exercise.prompt))
	game.button(panel,"Ask John",Rect2(483,496,220,48),func():
		game.open_ask_john()
		game.modal.preset(TUTOR_PROMPTS[exercise.ref]))
	if exercise.has("tiles"):
		game.text(panel,Builder.answer(exercise.tiles,progress.tiles),Rect2(30,350,680,35),20)
		for index in exercise.tiles.size():
			var tile: Button = game.button(panel,exercise.tiles[index],Rect2(30+index*165,306,154,42),func():
				progress.tiles.append(index)
				game.checkpoint()
				show(game))
			tile.disabled = index in progress.tiles
		game.button(panel,"Undo",Rect2(30,385,130,35),func(): if not progress.tiles.is_empty(): progress.tiles.pop_back(); game.checkpoint(); show(game))
		game.button(panel,"Reset",Rect2(168,385,130,35),func(): progress.tiles.clear(); game.checkpoint(); show(game))
		game.button(panel,"Check sentence",Rect2(480,380,220,40),func():
			var answer := Builder.answer(exercise.tiles,progress.tiles)
			submit(game,exercise,answer,Builder.accepts(exercise.tiles,progress.tiles,exercise.accepted)))
	else:
		for index in exercise.options.size():
			var option: String = exercise.options[index]
			game.button(panel,option,Rect2(30+index*225,310,210,48),func(): submit(game,exercise,option,option in exercise.accepted))

func submit(game, exercise: Dictionary, answer: String, correct: bool) -> void:
	game.state.record_learning(exercise.id,correct,"grammar",answer,str(exercise.accepted[0]))
	if not correct:
		show(game,exercise.hint)
		return
	var phase := step(game)
	var progress: Dictionary = game.state.data.grammar_quest
	progress.index += 1
	progress.tiles.clear()
	if progress.index < LESSONS[phase].size():
		game.checkpoint()
		show(game,"Richtig! ✓")
		return
	progress.index = 0
	game.state.complete_objective(OBJECTIVES[phase])
	game.checkpoint()
	if step(game) == 6 or step(game) == 4:
		talk(game)
	else:
		show(game,"Richtig! Next challenge.")
