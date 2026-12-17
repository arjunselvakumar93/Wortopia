extends RefCounted

const Recipe = preload("res://scripts/SoupRecipe.gd")
const Kitchen = preload("res://scripts/RestaurantKitchen.gd")
const STEPS := ["meet-chef","tour-kitchen","read-recipe","stock-pot","cook-soup","sort-recipe","serve-friends"]
const AMOUNTS := "2 Tomaten · 1 Zwiebel · 500 ml Wasser · 1 Esslöffel Öl · 1 Prise Salz"
const FINAL := [
	["Eine Tomate. Und im Plural?","Die Tomaten","Der Tomaten","src-11-027"],
	["Wie viel Wasser brauchen wir?","Einen halben Liter","Zwei Liter","a1-11-004"],
	["Was machen wir nach dem Schneiden?","Wir geben das Gemüse in den Topf.","Wir servieren sofort.","world-supp-016"],
]
const GLOSS := {"sink":"sink","knife":"knife","pot":"pot","jug":"water","stove":"stove","serve":"plate","pan":"frying pan","fridge":"refrigerator","spoon":"spoon","tomato":"tomato","onion":"onion","water":"water","oil":"oil","salt":"salt","potato":"potato"}

func stage(g) -> int:
	return g.state.data.story.completed_objectives.size()

func advance(g) -> void:
	if stage(g) < STEPS.size() and g.state.complete_objective(STEPS[stage(g)]):
		g.checkpoint()
		g.resume_game()

func goal(g) -> Vector3:
	if g.room != "restaurant": return g.world_learning.interior_entry("restaurant")
	var q: Dictionary = g.state.data.cooking_quest
	match stage(g):
		1:
			for id in Recipe.TOOLS:
				if id not in q.seen: return Kitchen.place(id)
		3:
			for id in Recipe.ORDER:
				if q.basket.get(id,0) != Recipe.ORDER[id]: return Kitchen.place(id)
		4:
			if q.done.size() < Recipe.ACTIONS.size(): return Kitchen.place(Recipe.ACTIONS[q.done.size()])
	return Kitchen.CHEF

func recipe_card(g) -> void:
	var p = g.overlay("Raayans Tomatensuppe","Rezept für unsere Freunde")
	var lines := PackedStringArray([AMOUNTS,""])
	for i in Recipe.DE.size():
		lines.append("%d. %s%s" % [i+1,Recipe.DE[i],"  ·  "+Recipe.EN[i] if g.state.data.translation else ""])
	lines.append("\nDie Tomate → die Tomaten. Ein Liter = 1000 ml. Ein halber Liter = 500 ml.")
	if g.state.data.translation: lines.append("Zuerst = first · dann / danach = then / after that · zum Schluss = finally.")
	var scroll := ScrollContainer.new()
	p.add_child(scroll)
	scroll.position = Vector2(30,148)
	scroll.size = Vector2(680,330)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var instructions = g.text(scroll,"\n".join(lines),Rect2(0,0,650,300),18)
	instructions.custom_minimum_size = Vector2(645,0)
	instructions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.button(p,"Anhören",Rect2(230,496,180,48),func(): g.speak(AMOUNTS+". "+" ".join(Recipe.DE)))
	if stage(g) == 2:
		g.button(p,"Zutaten sammeln",Rect2(430,496,265,48),func(): advance(g))

func pantry(g, id: String) -> void:
	var q: Dictionary = g.state.data.cooking_quest
	var row: Array = Recipe.INGREDIENTS[id]
	var p = g.overlay(row[0],"Vorrat · "+GLOSS[id])
	g.text(p,row[3]+"\nEine Portion: "+row[2]+"\n\nRezept: "+AMOUNTS,Rect2(30,155,680,150),21)
	g.state.discover_object("kitchen-pantry-"+id,row[4],"restaurant")
	if stage(g) == 3:
		g.text(p,"Im Korb: %d × %s" % [q.basket.get(id,0),row[2]],Rect2(30,325,680,50),23)
		for i in 2:
			var delta := 1 if i == 0 else -1
			g.button(p,"+ Portion" if i == 0 else "− Portion",Rect2(30+330*i,390,310,52),func():
				Recipe.Basket.adjust(q.basket,id,delta,Recipe.INGREDIENTS.keys())
				g.checkpoint()
				pantry(g,id))

func tool(g, id: String) -> void:
	var row: Array = Recipe.TOOLS[id]
	var q: Dictionary = g.state.data.cooking_quest
	g.state.discover_object("kitchen-tool-"+id,row[3],"restaurant")
	if stage(g) == 1 and id not in q.seen:
		q.seen.append(id)
		if q.seen.size() == Recipe.TOOLS.size(): advance(g)
		else: g.checkpoint()
	var p = g.overlay(row[0],"Raayans Küche · "+GLOSS[id])
	g.text(p,row[2],Rect2(30,160,675,90),23)
	g.button(p,"Anhören",Rect2(230,496,180,48),func(): g.speak(row[0]+". "+row[2]))
	if stage(g) != 4: return
	var index: int = q.done.size()
	var instruction: String = Recipe.DE[index]
	g.text(p,"Schritt %d: %s\n%s" % [index+1,instruction,Recipe.EN[index] if g.state.data.translation else ""],Rect2(30,255,680,96),22)
	g.button(p,"Hier arbeiten",Rect2(360,390,315,55),func():
		if not Recipe.step_allowed(q.done,id):
			g.dialogue("raayan","Das ist eine Suppe, kein Experiment! "+instruction,"Try the station for the next instruction.",[["Zur Küche",g.resume_game]])
			return
		q.done.append(id)
		q.station = id
		g.player.animate("interact-right")
		if q.done.size() == Recipe.ACTIONS.size(): advance(g)
		else: g.checkpoint(); g.resume_game()
		g.toast("Sehr gut! "+instruction))

func tiles(g, finale: bool) -> void:
	var q: Dictionary = g.state.data.cooking_quest
	var choices: Array = Recipe.SENTENCE if finale else Recipe.SEQUENCE
	var selected: Array = q.sentence if finale else q.sequence
	var p = g.overlay("Guten Appetit!" if finale else "Die vertauschten Notizen","Say “Finally we serve the soup.”" if finale else "Ordne Raayans Rezept: zuerst → dann → danach → zum Schluss.")
	g.text(p,Recipe.Builder.answer(choices,selected),Rect2(30,152,680,78),18)
	for i in choices.size():
		var b = g.button(p,choices[i],Rect2(30+(i%2)*340,245+floori(i/2.0)*62,330,52),func(): selected.append(i); g.checkpoint(); tiles(g,finale))
		b.disabled = i in selected
	g.button(p,"Undo",Rect2(30,390,150,50),func(): selected.pop_back(); g.checkpoint(); tiles(g,finale)).disabled = selected.is_empty()
	g.button(p,"Reset",Rect2(190,390,150,50),func(): selected.clear(); g.checkpoint(); tiles(g,finale))
	g.button(p,"Bestätigen",Rect2(360,390,320,50),func():
		var expected := Recipe.SENTENCE_ANSWER if finale else Recipe.SEQUENCE_ANSWER
		if not Recipe.Builder.accepts(choices,selected,[expected]):
			g.toast("Beginne mit „Zum Schluss servieren …“." if finale else "Erst waschen, dann schneiden, danach kochen, zum Schluss servieren.")
			return
		advance(g)
		if finale: g.dialogue("raayan","Alle an den Tisch! Die Suppe ist fertig. Und meine Notizen sind noch trocken!","Dinner is served. Raayan even kept his notes dry.",[["Guten Appetit!",g.resume_game]]))

func finale(g) -> void:
	var q: Dictionary = g.state.data.cooking_quest
	if q.cursor >= FINAL.size(): tiles(g,true); return
	var row: Array = FINAL[q.cursor]
	var p = g.overlay("Am Tisch",row[0])
	g.text(p,"Raayans Rezept · "+AMOUNTS,Rect2(30,160,680,90),20)
	for i in 2:
		var index: int = 1+(q.cursor+i)%2
		g.button(p,row[index],Rect2(30+i*340,350,330,65),func():
			g.state.record_learning(row[3],index==1,"cooking",row[index],row[1])
			if index == 1: q.cursor += 1; g.checkpoint(); finale(g)
			else: g.toast("Schau ins Rezept: "+row[1]))

func interact(g, id: String) -> bool:
	if id == "elisa_dinner":
		g.dialogue(id,"Die Suppe duftet! Danke, Leo. Kannst du mir das Rezept geben?","The soup smells lovely. Elisa would like a copy of the recipe.",[["Das Rezept",func(): recipe_card(g)],["Guten Appetit!",g.resume_game]])
		return true
	if id.begins_with("cook-"): tool(g,id.trim_prefix("cook-")); return true
	if id.begins_with("pantry-"): pantry(g,id.trim_prefix("pantry-")); return true
	if id != "raayan": return false
	var q: Dictionary = g.state.data.cooking_quest
	match stage(g):
		0: g.dialogue(id,"Leo! Meine Rezeptkarten! Heute kochen wir Tomatensuppe. Hilfst du mir?","My recipe cards are all mixed up! Explore the kitchen beyond the dining room.",[["In die Küche",func(): advance(g)]])
		1: g.dialogue(id,"Wo sind Topf, Messer und Löffel?","Inspect the nine tools in the kitchen. Your journal shows which ones remain.",[["Weiter",g.resume_game]])
		2: recipe_card(g)
		3:
			var issue := Recipe.ingredient_error(q.basket)
			if issue.is_empty(): advance(g); g.toast("Alle Zutaten sind da. Wasch das Gemüse!")
			else: g.dialogue(id,"Schau in den Korb: "+issue,"Add or remove portions at the ingredient counters.",[["Zur Küche",g.resume_game]])
		4: recipe_card(g)
		5: tiles(g,false)
		6: finale(g)
		_: return false
	return true

func journal(g,p,can_start_next: bool = false) -> String:
	var q: Dictionary = g.state.data.cooking_quest
	g.button(p,"Rezept",Rect2(230,496,135,48),func(): recipe_card(g))
	g.button(p,"Wortopedia",Rect2(475,91,180,38),func(): g.open_learning("grammar"))
	if not can_start_next:
		g.button(p,"Food practice",Rect2(375,496,165,48),func(): g.open_learning("vocabulary","food"))
		g.button(p,"Ask John",Rect2(550,496,145,48),func():
			g.open_ask_john()
			g.modal.preset("Why is the plural die Kartoffeln? How do I give simple cooking instructions?"))
	var lines := PackedStringArray(["\nRAAYANS KÜCHE",AMOUNTS])
	for id in Recipe.TOOLS: lines.append(("✓ " if id in q.seen else "○ ")+Recipe.TOOLS[id][0])
	for id in q.basket: lines.append("%d × %s" % [q.basket[id],Recipe.INGREDIENTS[id][2]])
	lines.append("\nDu-Form: Du wäschst → Wasch! Du gibst → Gib! Du nimmst → Nimm!\nNimm die Schüssel. Misch das Gemüse. Gib das Öl hinzu. Wir brauchen einen Löffel. Jetzt kochen wir. Zum Schluss servieren wir.\nAuch in der Küche: die Karotte, das Brot, die Milch und der Käse. Zwei Tomaten, drei Kartoffeln, 100 Gramm Käse.")
	return "\n".join(lines)+"\n"

