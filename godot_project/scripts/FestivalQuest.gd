extends RefCounted

const Tasks = preload("res://scripts/FestivalTasks.gd")
const MAYOR := Vector3(1,0,9)
const ACTORS := {
	"mayor":["micheal",MAYOR],"joseph":["joseph",Vector3(10,0,10)],
	"david":["david_square",Vector3(-3,0,9)],"msd":["msd",Vector3(3.2,0,19.5)],
	"raayan":["raayan",Vector3(28,0,12)],"elisa":["elisa",Vector3(16,0,12)],
	"monica":["monica",Vector3(-5,0,6)],"victor":["victor",Vector3(18,0,13)],
	"john":["john",Vector3(5,0,10)]
}
const PRODUCTS := {"bread":["das Brot","food/bread"],"apple":["der Apfel","food/apple"],"cake":["der Kuchen","food/cake"]}
var decorations: Array[Node3D] = []
var ordinary_positions: Dictionary = {}
var ordinary_ids: Dictionary = {}
var festival_placements := false

func build(g) -> void:
	for id in ACTORS:
		if id == "msd": continue
		var actor: Dictionary = g.actors[ACTORS[id][0]]
		ordinary_positions[id] = actor.root.position
		ordinary_ids[ACTORS[id][0]] = true
		g.actors["festival-"+id] = actor
		g.add_target("festival-"+id,actor.title,ACTORS[id][1])
	for id in PRODUCTS:
		var at := Vector3(8+4*PRODUCTS.keys().find(id),0,13)
		decorations.append(g.village.asset(PRODUCTS[id][1],at,Vector3(0.65,0.65,0.65)))
		g.add_target("festival-stock-"+id,PRODUCTS[id][0],at)
	for id in ["sink","knife","serve"]:
		g.add_target("festival-cook-"+id,"Festküche · "+Tasks.Soup.TOOLS[id][0],g.cooking_quest.Kitchen.place(id))
	g.add_target("festival-square","Marktplatz · Besucher willkommen",Vector3(0,0,11))
	for i in 7:
		var flag = g.village.box(g.village,Vector3(-8+2.5*i,3.8,11),Vector3(0.9,0.4,0.08),Color(["ce765b","e7bb55","63958e"][i%3]))
		decorations.append(flag)
	decorations.append(g.village.asset("town/stall-green",Vector3(20,0,18),Vector3(3.0,3.0,2.0)))
	decorations.append(g.village.asset("food/cake",Vector3(20,1.15,18.3),Vector3(0.65,0.45,0.65)))
	decorations.append(g.village.asset("food/bread",Vector3(19.2,1.15,18.3),Vector3(0.65,0.35,0.5)))

func active(g) -> bool:
	return g.state.data.story.chapter_id == "chapter-10"

func stage(g) -> int:
	return g.state.data.story.completed_objectives.size()

func update_world(g) -> void:
	var use_festival: bool = active(g) and g.room == "town"
	if use_festival or festival_placements:
		for id in ordinary_positions:
			var actor: Node3D = g.actors["festival-"+id].root
			if use_festival != festival_placements:
				actor.position = ACTORS[id][1] if use_festival else ordinary_positions[id]
			if use_festival:
				actor.show()
			elif id in ["david","elisa","victor"]:
				actor.hide()
			else:
				actor.show()
	festival_placements = use_festival
	for prop in decorations: prop.visible = active(g)

func replaces_ordinary_target(g,id: String) -> bool:
	return active(g) and g.room == "town" and ordinary_ids.has(id)

func available(g,id: String) -> bool:
	if not active(g): return false
	var q: Dictionary = g.state.data.festival_quest
	if id.begins_with("festival-cook-"):
		return g.room == "restaurant" and stage(g)>0 and "festival-meal" not in q.done
	if g.room != "town": return false
	if id == "festival-mayor" or id == "festival-john": return true
	if id.begins_with("festival-stock-"): return stage(g)>0 and "festival-market" not in q.done
	return stage(g)>0

func complete(g,id: String) -> void:
	var q: Dictionary = g.state.data.festival_quest
	if id in Tasks.PREPARATIONS and id not in q.done: q.done.append(id)
	if stage(g)<Tasks.STEPS.size() and Tasks.STEPS[stage(g)] == id:
		g.state.complete_objective(id)
	while stage(g) in range(1,6) and Tasks.STEPS[stage(g)] in q.done:
		g.state.complete_objective(Tasks.STEPS[stage(g)])
	g.checkpoint()
	g.resume_game()

func notes(g) -> String:
	var lines := PackedStringArray(["Samstag · 16 Uhr · Marktplatz"])
	for id in Tasks.PREPARATIONS:
		lines.append(("✓ " if id in g.state.data.festival_quest.done else "○ ")+str(Tasks.PREPARATIONS[id]).trim_prefix("festival-").capitalize())
	return "\n".join(lines)

func market(g,id: String) -> void:
	var q: Dictionary = g.state.data.festival_quest
	var p = g.overlay(PRODUCTS[id][0],"Bestellung: drei Brote und zwei Äpfel.")
	g.text(p,"Im Korb: %d" % q.basket.get(id,0),Rect2(30,165,600,60),22)
	for i in 2:
		g.button(p,"Hinzufügen" if i == 0 else "Entfernen",Rect2(30+335*i,390,310,50),func():
			Tasks.Basket.adjust(q.basket,id,1 if i == 0 else -1,Tasks.PRICES.keys())
			g.checkpoint()
			market(g,id))

func assess(g) -> void:
	var q: Dictionary = g.state.data.festival_quest
	var index: int = q.answers.size()
	if index == Tasks.ASSESSMENT.size(): invitation(g); return
	var row: Array = Tasks.ASSESSMENT[index]
	var p = g.overlay("Johns Festaufgaben · %d / 13" % (index+1),row[1])
	g.text(p,row[0],Rect2(30,150,680,130),23)
	g.button(p,"Anhören",Rect2(30,285,175,48),func(): g.speak(row[0]))
	g.button(p,"Hinweis",Rect2(220,285,175,48),func():
		q.hint = true
		g.checkpoint()
		g.toast(row[2]))
	for i in 2:
		var correct := (index+i)%2 == 0
		g.button(p,row[2 if correct else 3],Rect2(30+i*335,390,320,55),func():
			if not correct:
				q.retry = true
				g.checkpoint()
				g.toast("Lies oder höre den Satz noch einmal.")
				return
			q.answers.append("assisted" if q.hint else "retry" if q.retry else "first")
			q.hint = false
			q.retry = false
			g.checkpoint()
			assess(g))

func invitation(g) -> void:
	var q: Dictionary = g.state.data.festival_quest
	var p = g.overlay("Johns Festaufgaben · 13 / 13","Write an invitation for Saturday using the phrase tiles.")
	g.text(p,Tasks.Builder.answer(Tasks.INVITATION_TILES,q.tiles),Rect2(30,165,680,55),22)
	for i in 3:
		g.button(p,Tasks.INVITATION_TILES[i],Rect2(30+220*i,260,210,48),func():
			q.tiles.append(i)
			g.checkpoint()
			invitation(g)).disabled = i in q.tiles
	g.button(p,"Reset",Rect2(30,390,160,50),func(): q.tiles.clear(); g.checkpoint(); invitation(g))
	g.button(p,"Bestätigen",Rect2(360,390,315,50),func():
		if Tasks.Builder.accepts(Tasks.INVITATION_TILES,q.tiles,["Möchtest du am Samstag mit uns feiern","Möchtest du mit uns feiern am Samstag"]):
			complete(g,"festival-assessment")
		else: g.toast("Beginne mit „Möchtest du“ und ende mit „feiern“."))

func campaign(g) -> void:
	var data: Dictionary = g.state.data
	if not Tasks.campaign_complete(data.completed_chapters): return
	var p = g.overlay("Wortopia — A1 Storyline Completed","10 / 10 chapters · Lindenhof Language Adventurer")
	g.text(p,"Vielen Dank für deine Hilfe! Viel Spaß beim Fest!\n\n%d XP · %d coins\n%d vocabulary discoveries · %d learning activities\nJohn: %d / 12 correct on the first attempt without a hint.\n\nKeep practising listening and invitations in the Academy.\nA2 preview · Chapter 11: The Apartment Upgrade" % [
		data.xp,data.coins,data.discovered_vocabulary.size(),data.activities.size(),data.festival_quest.answers.count("first")],Rect2(30,150,680,330),20)
	g.button(p,"Academy",Rect2(240,496,180,48),func(): g.open_learning())

func interact(g,id: String) -> bool:
	var q: Dictionary = g.state.data.festival_quest
	if id.begins_with("festival-stock-"): market(g,id.trim_prefix("festival-stock-")); return true
	if id.begins_with("festival-cook-"):
		var order := ["sink","knife","serve"]
		if q.cook < order.size():
			if id == "festival-cook-"+order[q.cook]:
				q.cook += 1
				if q.cook == order.size(): complete(g,"festival-meal")
				else: g.checkpoint()
				g.toast("Sehr gut!")
			else: g.toast("Zuerst waschen, dann schneiden, zum Schluss servieren.")
		return true
	match id:
		"festival-mayor":
			match stage(g):
				0: g.dialogue(id,"Willkommen! Das Fest beginnt am Samstag um 16 Uhr.","Help the town get ready for Saturday.",[["Ich helfe",func(): complete(g,"meet-mayor")]])
				7: g.dialogue(id,"Vielen Dank, Leo! Jetzt feiern wir zusammen.","The whole town is ready to celebrate.",[["Viel Spaß beim Fest!",func(): complete(g,"festival-celebration"); campaign(g)]])
				8: campaign(g)
				_:
					var p = g.overlay("Festplanung","Five preparations in any order")
					g.text(p,notes(g),Rect2(30,150,680,260),22)
		"festival-joseph":
			if not Tasks.Basket.matches(q.basket,Tasks.ORDER):
				g.dialogue(id,"Wir brauchen drei Brote und zwei Äpfel.","Add or remove items at the market. Bread costs €1.20 and apples €0.70 each.",[["Zum Markt",g.resume_game]])
			else:
				var cents: int = Tasks.Basket.total_cents(q.basket,Tasks.PRICES)
				g.dialogue(id,"Die Bestellung kostet %d,%02d €." % [cents/100,cents%100],"Confirm the fictional total and hand over the supplies.",[["Liefern",func(): complete(g,"festival-market")]])
		"festival-david":
			g.dialogue(id,"Einladungen für Monica und Victor. Samstag, 16 Uhr, auf dem Marktplatz.","Deliver these invitations in either order.",[["Einladungen nehmen",func(): q.invited=true; g.checkpoint(); g.resume_game()]])
		"festival-monica","festival-victor":
			if not q.invited: g.toast("Frag David nach den Einladungen.")
			else:
				g.dialogue(id,"Samstag um 16 Uhr? Ja, ich komme gern!","They accept the invitation.",[["Bis Samstag!",func():
					if id not in q.delivered: q.delivered.append(id)
					if q.delivered.size()==Tasks.RECIPIENTS.size(): complete(g,"festival-invitations")
					else: g.checkpoint(); g.resume_game()]])
		"msd":
			var service := Tasks.Rail.service("re-202")
			g.dialogue(id,"Der RE 202 kommt um %s Uhr an. Wo ist das Fest?" % Tasks.Rail.clock(service.arrival),"The festival is in the town square. Help the visitors find it.",[["Auf dem Marktplatz",func(): complete(g,"festival-visitors")],["Am Bahnhof",func(): g.toast("Das Fest ist auf dem Marktplatz.")] ])
		"festival-raayan":
			g.dialogue(id,"Wir brauchen zwei Tomaten. Zuerst waschen, dann schneiden, zum Schluss servieren.","Use the sink, knife and serving counter inside the restaurant.",[["In die Küche",g.resume_game]])
		"festival-elisa":
			g.dialogue(id,"Das Fest beginnt um 16 Uhr. Victor kommt um 17 Uhr. Planen wir eure Aktivität für 17 Uhr?","Pick the activity you prefer for when both friends can attend.",[["Musik um 17 Uhr",func(): complete(g,"festival-activities")],["Spiele um 17 Uhr",func(): complete(g,"festival-activities")],["Um 16 Uhr",func(): g.toast("Victor kommt erst um 17 Uhr.")] ])
		"festival-john":
			if stage(g)==6: assess(g)
			elif stage(g)>=7: g.dialogue(id,"Du hast viel gelernt, Leo!","Keep practising in the Academy.",[["Academy",func(): g.open_learning()],["Danke!",g.resume_game]])
			else: g.toast("Hilf zuerst bei den Vorbereitungen.")
		_: return false
	return true
