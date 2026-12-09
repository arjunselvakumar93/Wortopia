extends RefCounted

const ORDER := {"das Brötchen":2,"die Brezel":1}
const LESSON := {"das Brötchen":"die Brötchen","die Brezel":"die Brezeln","das Brot":"die Brote"}
const CUSTOMER := "Ich möchte zwei Brötchen und eine Brezel, bitte."
const PRODUCTS := ["das Brötchen","die Brezel","das Brot","der Kuchen","die Butter","die Milch","das Croissant"]

static func restore(saved: Variant) -> Dictionary:
	var result := {"seen":[],"basket":{}}
	if not saved is Dictionary:
		return result
	for word in LESSON:
		if saved.get("seen") is Array and word in saved.seen:
			result.seen.append(word)
	if saved.get("basket") is Dictionary:
		for word in PRODUCTS:
			var amount = saved.basket.get(word,0)
			if (amount is int or amount is float) and amount == floor(amount) and amount > 0 and amount <= 9:
				result.basket[word] = int(amount)
	return result

static func adjust(basket: Dictionary, word: String, delta: int) -> void:
	if word not in PRODUCTS:
		return
	var count := clampi(int(basket.get(word,0))+delta,0,9)
	if count == 0:
		basket.erase(word)
	else:
		basket[word] = count

static func matches(basket: Dictionary) -> bool:
	return basket.size() == ORDER.size() and int(basket.get("das Brötchen",0)) == 2 and int(basket.get("die Brezel",0)) == 1

static func summary(basket: Dictionary) -> String:
	var lines := PackedStringArray()
	for word in PRODUCTS:
		if ORDER.has(word) or basket.has(word):
			lines.append("%s: %d / %d" % [word,basket.get(word,0),ORDER.get(word,0)])
	return " · ".join(lines)

func active(game) -> bool:
	return game.state.data.story.chapter_id == "chapter-02" and step(game) < 5

func step(game) -> int:
	return game.state.data.story.completed_objectives.size()

func inspect(game, card: Control, word: String, location: String) -> void:
	if not active(game) or game.room != "bakery_learning" or location != "bakery":
		return
	var quest: Dictionary = game.state.data.bakery_quest
	if step(game) == 1 and LESSON.has(word) and word not in quest.seen:
		quest.seen.append(word)
		if quest.seen.size() == LESSON.size():
			game.state.complete_objective("learn-bakery-words")
		game.checkpoint()
	if LESSON.has(word):
		game.text(card,"%s → %s" % [word,LESSON[word]],Rect2(36,305,700,34),18)
	if step(game) != 3 or word not in PRODUCTS:
		return
	var label: Label = game.text(card,summary(quest.basket),Rect2(36,472,545,36),13)
	for direction in [1,-1]:
		game.button(card,"+1" if direction == 1 else "−1",Rect2(590 if direction == 1 else 664,473,66,34),func():
			adjust(quest.basket,word,direction)
			label.text = summary(quest.basket)
			game.checkpoint())

func talk(game) -> void:
	var npc := "joseph_workbench"
	var quest: Dictionary = game.state.data.bakery_quest
	match step(game):
		0:
			game.dialogue(npc,"Oh nein! Die Bestellungen sind weg. Kannst du mir helfen?","Oh no! The orders are gone. Can you help me?",[["Ja, gern!",func():
				game.state.complete_objective("meet-joseph")
				game.checkpoint()
				game.resume_game()]])
		1:
			game.dialogue(npc,"Schau dir das Brot, das Brötchen und die Brezel an.","Inspect the bread, bread roll and pretzel. Read the singular and plural on each card.",[["Los geht's",game.resume_game]])
		2,3:
			game.dialogue(npc,CUSTOMER,"I'd like two bread rolls and one pretzel, please. " + (summary(quest.basket) if step(game)==3 else "Listen or read, then use +1 and −1 on the product cards."),[
				["Bestellung merken" if step(game)==2 else "Korb abgeben",func():
					if step(game)==2:
						game.state.complete_objective("review-order")
						game.checkpoint()
						game.resume_game()
					else:
						deliver(game,npc)],
				["Zurück",game.resume_game]])
		4:
			final_question(game,npc)
		_:
			game.dialogue(npc,"Danke, Leo! Jetzt ist alles wieder in Ordnung.","Thanks, Leo! Everything is back in order.",[["Bis bald!",game.resume_game]])

func deliver(game, npc: String) -> void:
	var basket: Dictionary = game.state.data.bakery_quest.basket
	if matches(basket):
		game.state.complete_objective("fill-basket")
		game.checkpoint()
		final_question(game,npc)
		return
	game.state.record_learning(game.curriculum.find_vocabulary("das Brötchen").id,false,"vocabulary",summary(basket),CUSTOMER)
	game.dialogue(npc,"Das passt noch nicht. Die Brezel zählt nicht als Brötchen!","The order doesn't match yet. Check the basket totals and use −1 to remove extras.",[["Ich versuche es noch mal",game.resume_game]])

func final_question(game, npc: String) -> void:
	game.dialogue(npc,"Perfekt! Und für die nächste Bestellung: ein Brot oder eine Brot?","Perfect! For the next order, which article goes with Brot?",[
		["Ein Brot",func():
			if game.state.complete_objective("finish-bakery-order"):
				game.state.record_learning(game.curriculum.find_vocabulary("das Brot").id,true,"vocabulary","ein Brot","ein Brot")
			game.checkpoint()
			game.journal()],
		["Eine Brot",func():
			game.state.record_learning(game.curriculum.find_vocabulary("das Brot").id,false,"vocabulary","eine Brot","ein Brot")
			game.dialogue(npc,"Fast! Das Brot → ein Brot.","Almost! Brot is neuter. Use ein. Try again.",[["Noch einmal",func(): final_question(game,npc)]])]])
