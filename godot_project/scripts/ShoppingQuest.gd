extends RefCounted

const Basket = preload("res://scripts/QuantityBasket.gd")
const ORDER := {"der Apfel":3,"die Banane":2,"die Milch":1,"das Brot":1}
const PRICES := {"der Apfel":50,"die Banane":40,"die Milch":150,"das Brot":200,"die Tomate":60,"die Kartoffel":45,"der Käse":240,"das Wasser":90}
const LIST := "Drei Äpfel, zwei Bananen, ein Liter Milch und ein Brot."
const LESSON := {
	"der Apfel":"die Äpfel · Ich kaufe einen roten Apfel.",
	"die Banane":"die Bananen · Zwei gelbe Bananen, bitte.",
	"die Milch":"Ein Liter Milch, bitte. Milch is usually a mass noun.",
	"das Brot":"die Brote · Ich kaufe ein Brot."
}
const QUESTIONS := [
	{"de":"Drei Äpfel: Was kommt in den Korb?","en":"Three apples: what goes into the basket?","right":"Drei Äpfel","wrong":"Zwei Bananen","word":"der Apfel","hint":"Drei is three. Äpfel is the plural of Apfel."},
	{"de":"Ich kaufe …","en":"Choose the apple phrase after «Ich kaufe».","right":"einen roten Apfel","wrong":"ein roter Apfel","word":"der Apfel","hint":"Der Apfel is masculine. After kaufe, use einen roten Apfel."},
	{"de":"Wie möchtest du bezahlen?","en":"How would you like to pay? Choose the polite card payment answer.","right":"Mit Karte, bitte.","wrong":"Zwei Euro, bitte.","word":"die Kasse","hint":"Mit Karte means by card. Bitte makes the request polite."}
]

static func restore(saved: Variant) -> Dictionary:
	var result := {"seen":[],"basket":{},"quiz_index":0}
	if not saved is Dictionary:
		return result
	for word in LESSON:
		if saved.get("seen") is Array and word in saved.seen:
			result.seen.append(word)
	result.basket = Basket.restore(saved.get("basket"),PRICES.keys())
	var quiz = saved.get("quiz_index",0)
	if (quiz is int or quiz is float) and quiz == floor(quiz) and quiz >= 0 and quiz < QUESTIONS.size():
		result.quiz_index = int(quiz)
	return result

static func euros(cents: int) -> String:
	return "%d,%02d €" % [cents / 100,cents % 100]

static func matches(basket: Dictionary) -> bool:
	return Basket.matches(basket,ORDER)

func active(game) -> bool:
	return game.state.data.story.chapter_id == "chapter-03" and step(game) < 6

func step(game) -> int:
	return game.state.data.story.completed_objectives.size()

func summary(basket: Dictionary) -> String:
	var lines := PackedStringArray()
	for word in PRICES:
		if ORDER.has(word) or basket.has(word):
			lines.append("%s %d/%d" % [word,basket.get(word,0),ORDER.get(word,0)])
	return " · ".join(lines) + "\nBasket total: " + euros(Basket.total_cents(basket,PRICES))

func inspect(game, card: Control, word: String, location: String) -> void:
	if not active(game) or game.room != "supermarket" or location != "supermarket" or not PRICES.has(word):
		return
	var quest: Dictionary = game.state.data.shopping_quest
	if step(game) == 1 and LESSON.has(word) and word not in quest.seen:
		quest.seen.append(word)
		if quest.seen.size() == LESSON.size():
			game.state.complete_objective("learn-groceries")
		game.checkpoint()
	var unit := " / Liter" if word == "die Milch" or word == "das Wasser" else " / Stück"
	game.text(card,euros(PRICES[word])+unit+"   "+str(LESSON.get(word,"")),Rect2(36,305,700,34),16)
	if step(game) != 3:
		return
	var label: Label = game.text(card,summary(quest.basket),Rect2(36,470,545,40),12)
	for direction in [1,-1]:
		game.button(card,"+1" if direction == 1 else "−1",Rect2(590 if direction == 1 else 664,473,66,34),func():
			Basket.adjust(quest.basket,word,direction,PRICES.keys())
			label.text = summary(quest.basket)
			game.checkpoint())

func record(game, word: String, correct: bool, answer: String, expected: String) -> void:
	var entry: Dictionary = game.curriculum.find_vocabulary(word)
	if not entry.is_empty():
		game.state.record_learning(entry.id,correct,"vocabulary",answer,expected)

func talk(game) -> void:
	var npc := "regina_checkout"
	var quest: Dictionary = game.state.data.shopping_quest
	match step(game):
		0:
			game.dialogue(npc,"Oh je! Die Einkaufslisten sind durcheinander. Hilfst du mir?","Oh dear! The shopping lists are mixed up. Can you help me?",[["Ja, gern!",func(): advance(game,"meet-regina"); game.resume_game()]])
		1:
			game.dialogue(npc,"Schau dir Äpfel, Bananen, Milch und Brot an.","Inspect apples, bananas, milk and bread. A litre measures milk. A kilo measures weight.",[["Los geht's",game.resume_game]])
		2:
			game.dialogue(npc,LIST,"Three apples, two bananas, one litre of milk and one loaf. A red apple is ein roter Apfel. Say: Ich kaufe einen roten Apfel.",[["Liste merken",func(): advance(game,"read-shopping-list"); game.resume_game()]])
		3:
			game.dialogue(npc,LIST,summary(quest.basket),[["Korb prüfen",func(): deliver(game,npc)],["Weiter einkaufen",game.resume_game]])
		4:
			checkout(game,npc)
		5:
			challenge(game,npc)
		_:
			game.dialogue(npc,"Danke, Leo! Jetzt hat sogar die Banane die richtige Liste.","Thanks, Leo! Even the banana has the right list now.",[["Bis bald!",game.resume_game]])

func advance(game, objective: String) -> void:
	game.state.complete_objective(objective)
	game.checkpoint()

func deliver(game, npc: String) -> void:
	var basket: Dictionary = game.state.data.shopping_quest.basket
	if matches(basket):
		advance(game,"collect-groceries")
		checkout(game,npc)
		return
	record(game,"der Apfel",false,summary(basket),LIST)
	game.dialogue(npc,"Fast! Die Tomate hat sich wohl verlaufen.","Almost! Check the list and the quantities. Use −1 to remove extras.",[["Weiter einkaufen",game.resume_game]])

func checkout(game, npc: String) -> void:
	var cents := Basket.total_cents(ORDER,PRICES)
	game.dialogue(npc,"Was kostet das? Drei mal 50 Cent, zwei mal 40 Cent, 1,50 € und 2 €.","Add the four subtotals. This practice checkout uses euros and leaves your game coins alone.",[
		[euros(cents),func():
			advance(game,"pay-at-checkout")
			game.dialogue(npc,"Das kostet fünf Euro achtzig. Wie möchtest du bezahlen?","Five euros eighty. «Ich möchte bezahlen» means I'd like to pay. «Die Rechnung, bitte» means the bill, please. Choose card or cash.",[
				["Mit Karte, bitte.",func(): challenge(game,npc)],
				["Kann ich bar bezahlen?",func(): challenge(game,npc)]])],
		[euros(cents-50),func():
			record(game,"der Preis",false,euros(cents-50),euros(cents))
			game.dialogue(npc,"Fast! Rechne noch einmal.","First add €1.50 and €0.80. Then add the milk and the bread.",[["Noch einmal",func(): checkout(game,npc)]])]])

func challenge(game, npc: String) -> void:
	var quest: Dictionary = game.state.data.shopping_quest
	var question: Dictionary = QUESTIONS[quest.quiz_index]
	game.dialogue(npc,question.de,question.en,[
		[question.right,func():
			record(game,question.word,true,question.right,question.right)
			if int(quest.quiz_index)+1 == QUESTIONS.size():
				advance(game,"pass-shopping-challenge")
				game.journal()
			else:
				quest.quiz_index += 1
				game.checkpoint()
				challenge(game,npc)],
		[question.wrong,func():
			record(game,question.word,false,question.wrong,question.right)
			game.dialogue(npc,"Versuch es noch einmal!",question.hint,[["Noch einmal",func(): challenge(game,npc)]])]])
