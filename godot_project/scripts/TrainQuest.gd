extends RefCounted

const Rail = preload("res://scripts/RailTimetable.gd")
const STEPS := ["meet-conductor","explore-station","read-timetable","buy-tickets","hear-announcement","find-train","travel-finale"]
const WORDS := ["der Zug","das Gleis","der Fahrplan","der Automat","die Uhr","der Koffer","die Information","der Bahnhof"]
const ORDER := {"route":"re-202","kind":"one-way","passengers":3,"day":"saturday"}
const TRANSCRIPT := "Achtung! Der RE 202 nach Bergdorf hat zehn Minuten Verspätung. Er fährt heute von Gleis drei ab."
const LESSON := [
	["Welcher Zug fährt nach Bergdorf?","RE 202","RB 101"],
	["Wann fährt er planmäßig ab?","10:30","11:10"],
	["Wann kommt er planmäßig an?","11:10","10:30"],
	["Wie lange dauert die Fahrt?","40 Minuten","30 Minuten"],
	["Von welchem Gleis fährt er laut Plan?","Gleis 2","Gleis 1"],
]
const ANNOUNCEMENT := [
	["Welcher Zug hat Verspätung?","RE 202","RB 303"],
	["Wie viel später fährt er?","10 Minuten","20 Minuten"],
	["Von welchem Gleis fährt er heute?","Gleis 3","Gleis 2"],
]
const FINAL := [
	["Wann fährt der RE 202 jetzt ab?","10:40","10:30"],
	["Welche Fahrkarten brauchen die Freunde?","Drei einfache Fahrkarten","Eine Rückfahrkarte"],
	["Was bedeutet Gleisänderung?","Der Zug fährt von einem anderen Gleis.","Der Zug fällt aus."],
]
const FIELDS := ["route","kind","passengers","day","payment"]
const OPTIONS := [["re-202","rb-101"],["one-way","return"],[3,1],["saturday","sunday"],["card","cash"]]
const LABELS := [["Bergdorf","Sonnenstadt"],["Einfache Fahrt","Hin und zurück"],["3 Personen","1 Person"],["Samstag","Sonntag"],["Mit Karte","Bar"]]
const TILES := ["nach","Bergdorf","Wir","fahren"]
const REFERENCES := {
	2:["a1-15-001","src-15-022","src-15-023","src-07-004","src-15-021"],
	4:["a1-15-001","src-15-024","src-15-021"],
	6:["src-15-022","a1-15-004","src-15-021"]
}
const Builder = preload("res://scripts/SentenceBuilder.gd")

static func restore(raw: Variant, stage: int) -> Dictionary:
	var saved: Dictionary = raw if raw is Dictionary else {}
	var seen: Array = []
	for word in WORDS:
		if stage > 1 or (stage == 1 and saved.get("seen") is Array and word in saved.seen):
			seen.append(word)
	if stage == 1 and seen.size() == WORDS.size():
		seen.pop_back()
	var draft := {}
	if stage >= 3 and saved.get("draft") is Dictionary:
		for i in FIELDS.size():
			var value = saved.draft.get(FIELDS[i])
			if value not in OPTIONS[i]: break
			draft[FIELDS[i]] = value
	if stage > 3 and Rail.ticket_error(draft,ORDER) != "":
		draft = ORDER.duplicate()
		draft.payment = "card"
	var cursor = saved.get("cursor",0)
	var limit: int = {2:4,4:2,6:3}.get(stage,0)
	return {"seen":seen,"draft":draft,"cursor":clampi(int(cursor),0,limit) if cursor is float or cursor is int else 0,
		"directions":stage == 5 and saved.get("directions") == true,"tiles":Builder.restore(saved.get("tiles"),4) if stage == 6 else []}

func step(g) -> int:
	return g.state.data.story.completed_objectives.size()

func advance(g) -> void:
	g.state.data.train_quest.cursor = 0
	g.state.complete_objective(STEPS[step(g)])
	g.checkpoint()
	g.resume_game()

func inspect(g, object) -> void:
	if step(g) != 1 or object.location_id != "railway_station": return
	var word = object.entry.get("display_german","")
	var seen: Array = g.state.data.train_quest.seen
	if word in WORDS and word not in seen:
		seen.append(word)
		if seen.size() == WORDS.size(): advance(g)
		else: g.checkpoint()

func board(g) -> String:
	var lines := PackedStringArray(["Zug   ·   Ziel   ·   Abfahrt / Ankunft   ·   Gleis"])
	for id in Rail.ROUTES:
		var row := Rail.service(id,"bergdorf-delay" if step(g) >= 4 else "")
		lines.append("%s   %s   %s / %s   Gl. %d" % [row.train,row.name,Rail.clock(row.departure),Rail.clock(row.arrival),row.platform])
	return "\n".join(lines)

func quiz(g, rows: Array, guide: String) -> void:
	var q: Dictionary = g.state.data.train_quest
	var row: Array = rows[q.cursor]
	var p = g.overlay("Reise nach Bergdorf",row[0])
	g.text(p,guide,Rect2(30,155,675,180),19)
	for i in 2:
		var index: int = 1 + (i + q.cursor) % 2
		g.button(p,row[index],Rect2(30+i*335,370,325,55),func():
			g.state.record_learning(REFERENCES[step(g)][q.cursor],index == 1,"railway",row[index],row[1])
			if index != 1:
				g.toast("Noch einmal: "+str(row[1]))
				quiz_feedback(g,rows,guide,row[1])
				return
			q.cursor += 1
			if q.cursor == rows.size() and step(g) != 6: advance(g)
			elif q.cursor == rows.size(): g.checkpoint(); sentence(g)
			else: g.checkpoint(); quiz(g,rows,guide))
	g.button(p,"Listen",Rect2(300,496,180,48),func(): g.speak(TRANSCRIPT if step(g)==4 else row[0]))

func quiz_feedback(g, rows, guide, answer) -> void:
	g.dialogue("msd","Schau noch einmal: "+str(answer),"Compare this answer with the board or announcement.",[["Noch einmal",func(): quiz(g,rows,guide)]])

func tickets(g) -> void:
	var draft: Dictionary = g.state.data.train_quest.draft
	var p = g.overlay("Fahrkartenautomat","Samstag · drei Personen · einfache Fahrt nach Bergdorf")
	g.text(p,"Eine einfache Fahrt = one way. Hin und zurück = return.\nEine einfache Fahrt nach Bergdorf kostet 4,50 € pro Person.",Rect2(30,155,674,95),20)
	if draft.size() < FIELDS.size():
		var i := draft.size()
		for j in 2:
			g.button(p,LABELS[i][j],Rect2(30+j*335,320,320,55),func():
				draft[FIELDS[i]] = OPTIONS[i][j]
				g.checkpoint()
				tickets(g))
	else:
		var cents := Rail.ticket_total(draft.route,draft.kind,int(draft.passengers))
		var details := PackedStringArray()
		for i in FIELDS.size():
			details.append(str(LABELS[i][OPTIONS[i].find(draft[FIELDS[i]])]))
		g.text(p," · ".join(details)+" · %d,%02d €" % [floori(cents/100.0),cents%100],Rect2(30,260,680,80),20)
		g.button(p,"Kaufen",Rect2(360,370,310,55),func():
			var error := Rail.ticket_error(draft,ORDER)
			if error.is_empty(): advance(g)
			else: g.dialogue("msd","Das passt nicht.","Check your choice for "+error+". The group needs three one-way tickets to Bergdorf on Saturday.",[["Neu wählen",func(): draft.clear(); g.checkpoint(); tickets(g)]]))

func sentence(g) -> void:
	var q: Dictionary = g.state.data.train_quest
	var p = g.overlay("Fahrtbereit","Put the words in order to say “We are travelling to Bergdorf.”")
	g.text(p,Builder.answer(TILES,q.tiles),Rect2(30,150,680,60),22)
	for i in TILES.size():
		var b = g.button(p,TILES[i],Rect2(30+i*165,250,155,48),func(): q.tiles.append(i); g.checkpoint(); sentence(g))
		b.disabled = i in q.tiles
	g.button(p,"Reset",Rect2(30,355,180,48),func(): q.tiles.clear(); g.checkpoint(); sentence(g))
	g.button(p,"Bestätigen",Rect2(350,355,300,48),func():
		if Builder.accepts(TILES,q.tiles,["Wir fahren nach Bergdorf"]):
			advance(g)
			g.dialogue("msd","Alle einsteigen! Elisa und Victor sind bereit. Gute Reise!","Everyone is ready for the trip.",[["Danke!",g.resume_game]])
		else:
			g.state.record_learning("a1-15-001",false,"railway",Builder.answer(TILES,q.tiles),"Wir fahren nach Bergdorf")
			q.tiles.clear()
			g.checkpoint()
			sentence(g)
			g.toast("Begin with Wir fahren, then add nach Bergdorf."))

func interact(g, id: String) -> bool:
	var stage := step(g)
	if id == "rail-board":
		if stage == 2:
			quiz(g,LESSON,board(g)+"\nHalb elf = 10:30. Von 10:30 bis 11:10 sind es 40 Minuten.")
		else:
			var display = g.overlay("Abfahrten","Lindenhof · Fahrplan")
			g.text(display,board(g),Rect2(30,165,675,230),21)
		return true
	if id in ["elisa_rail","victor_rail"]:
		g.dialogue(id,"Die Fahrkarten sind da. Jetzt fehlt nur noch unser Picknick!","We have the tickets. Now we just need our picnic!",[["Gute Reise!",g.resume_game]])
		return true
	if id in ["alex","david","john_academy"]:
		var advice: Dictionary = {
			"alex":["Bleib auf dem Bahnsteig. Wo ist Gleis drei?","Stay on the platform. Ask where platform three is."],
			"david":["Die Abfahrt ist am Bahnhof. Die Ankunft ist in Bergdorf.","Departure is at the station. Arrival is in Bergdorf."],
			"john_academy":["Abfahren: Der Zug fährt um halb elf ab. Ankommen: Er kommt um elf Uhr zehn an.","The verb endings ab and an go at the end of these statements."],
		}
		g.dialogue(id,advice[id][0],advice[id][1],[["Danke!",g.resume_game]])
		return true
	if id.begins_with("rail-platform-") and stage == 5:
		if not g.state.data.train_quest.directions or id != "rail-platform-3":
			g.toast("Frag MSD. Der RE 202 fährt heute von Gleis 3.")
		else:
			g.dialogue("msd","Welcher Zug fährt nach Bergdorf?","Help the passengers identify their train.",[["RE 202",func(): advance(g)],["RB 303",func(): g.resume_game(); g.toast("Prüfe die Zugnummer.")]])
		return true
	if id != "msd" or stage >= STEPS.size(): return false
	match stage:
		0: g.dialogue(id,"Elisa und Victor warten. Wo ist unser Zug? Lesen wir den Fahrplan!","Join your friends. Inspect the eight station objects listed in the journal.",[["Zum Bahnhof",func(): advance(g)]])
		1: g.dialogue(id,"Erkunde den Bahnhof.","Enter the railway learning hall and inspect the objects in your journal.",[["Weiter",g.resume_game]])
		2: quiz(g,LESSON,board(g)+"\nHalb elf = 10:30. Von 10:30 bis 11:10 sind es 40 Minuten.")
		3: tickets(g)
		4:
			var guide := TRANSCRIPT+"\nVerspätung = später. Gleisänderung = ein anderes Gleis."
			if g.state.data.translation:
				guide += "\nThe train to Bergdorf is ten minutes late. It now leaves from platform three."
			quiz(g,ANNOUNCEMENT,guide)
		5: g.dialogue(id,"Geht in die Bahnhofshalle zu Gleis drei.","Walk to the platform signs inside the station hall.",[["Verstanden",func(): g.state.data.train_quest.directions=true; g.checkpoint(); g.resume_game()]])
		6:
			if g.state.data.train_quest.cursor == FINAL.size(): sentence(g)
			else: quiz(g,FINAL,board(g)+"\nDrei einfache Fahrkarten · Gleisänderung: heute Gleis 3.")
	return true
