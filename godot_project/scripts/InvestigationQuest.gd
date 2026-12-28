extends RefCounted

const Evidence = preload("res://scripts/TigerEvidence.gd")
const STEPS := ["missing-tiger","cat-poster","interview-witnesses","inspect-clues","deduce-location","find-tiger","tiger-reunion"]
const DESCRIPTION := "Tiger ist klein und freundlich. Er hat orangefarbenes Fell und einen langen Schwanz."
var props: Array[Node3D] = []

func stage(g) -> int:
	return g.state.data.story.completed_objectives.size()

func advance(g) -> void:
	if stage(g) < STEPS.size() and g.state.complete_objective(STEPS[stage(g)]):
		g.checkpoint()
		g.resume_game()

func build(g) -> void:
	g.npc("investigation-alex","Alex · Polizei","character-female-b",Vector3(1,0,9)).hide()
	for id in Evidence.WITNESSES:
		var row: Dictionary = Evidence.WITNESSES[id]
		var actor: Dictionary = g.actors[row.actor]
		g.npc("witness-"+id,actor.title,actor.file,row.at).hide()
	for id in Evidence.CLUES:
		var row: Dictionary = Evidence.CLUES[id]
		g.add_target("clue-"+id,row.de,row.at)
		if not row.asset.is_empty():
			props.append(g.village.asset(row.asset,row.at,Vector3(0.55,0.2,0.55)))
		elif id == "prints":
			for i in 5:
				var at: Vector3 = row.at + Vector3(-i*0.75,0.035,i*0.25)
				props.append(g.village.orb(g.village,at,Vector3(0.22,0.027,0.28),Color("8b6349")))
		else:
			props.append(g.village.orb(g.village,row.at+Vector3(0,0.18,0),Vector3(0.33,0.32,0.33),Color("cf6952")))
	g.add_target("tiger-garden","Garten · leise nachsehen",Evidence.GARDEN)
	g.add_target("tiger-park","Park · nachsehen",Vector3(17,0,15))
	g.add_target("tiger-found","Tiger · die Katze",Evidence.GARDEN)

func available(g,id: String) -> bool:
	var active: bool = g.state.data.story.chapter_id == "chapter-09"
	if id == "tiger": return not active or stage(g) >= 7
	if not active: return false
	if id == "investigation-alex": return true
	if id.begins_with("witness-"): return stage(g) == 2
	if id.begins_with("clue-"): return stage(g) == 3
	if id == "tiger-found": return stage(g) == 5 and g.state.data.tiger_quest.spotted
	return stage(g) == 5 and (id == "tiger-park" or (id == "tiger-garden" and not g.state.data.tiger_quest.spotted))

func goal(g) -> Vector3:
	var q: Dictionary = g.state.data.tiger_quest
	if stage(g) == 2:
		for id in Evidence.WITNESSES:
			if id not in q.witnesses: return Evidence.WITNESSES[id].at
	if stage(g) == 3:
		for id in Evidence.CLUES:
			if id not in q.clues: return Evidence.CLUES[id].at
	if stage(g) == 5: return Evidence.GARDEN
	return Vector3(1,0,9)

func notes(g) -> String:
	var q: Dictionary = g.state.data.tiger_quest
	var lines := PackedStringArray([DESCRIPTION])
	if stage(g) > 1: lines.append(Evidence.DESCRIPTION+".")
	for id in q.witnesses: lines.append(Evidence.WITNESSES[id].de)
	for id in q.clues: lines.append(Evidence.CLUES[id].de)
	return "\n".join(lines)

func tiles(g, finale: bool) -> void:
	var choices: Array = Evidence.FINALE if finale else Evidence.POSTER
	var expected: String = Evidence.REPORT if finale else Evidence.DESCRIPTION
	var selected: Array = g.state.data.tiger_quest.report if finale else g.state.data.tiger_quest.poster
	var p = g.overlay("Wieder zu Hause" if finale else "Suchplakat","Build the German sentence from the example.")
	g.text(p,DESCRIPTION+"\n"+expected+".",Rect2(30,150,680,90),20)
	g.text(p,Evidence.BUILDER.answer(choices,selected),Rect2(30,255,680,46),22)
	for i in choices.size():
		g.button(p,choices[i],Rect2(30+i*220,320,210,48),func(): selected.append(i); g.checkpoint(); tiles(g,finale)).disabled = i in selected
	g.button(p,"Reset",Rect2(30,390,180,48),func(): selected.clear(); g.checkpoint(); tiles(g,finale))
	g.button(p,"Bestätigen",Rect2(355,390,320,48),func():
		if not Evidence.BUILDER.accepts(choices,selected,[expected]):
			g.toast("Vergleiche deinen Satz mit dem Beispiel.")
			return
		advance(g)
		if finale: g.dialogue("investigation-alex","Tiger ist wieder da! Er hat den Garten zum Schlafen benutzt.","Tiger is back. He was taking a nap in the garden.",[["Willkommen zurück!",g.resume_game]]))

func board(g) -> void:
	var q: Dictionary = g.state.data.tiger_quest
	var p = g.overlay("Hinweistafel",Evidence.QUESTIONS[q.deduction])
	g.text(p,notes(g),Rect2(30,145,680,240),17)
	for i in 2:
		g.button(p,Evidence.ANSWERS[q.deduction][i],Rect2(30+i*335,400,320,50),func():
			if i != 0:
				g.dialogue("investigation-alex","Lies die Hinweise noch einmal.","Compare Joseph’s carrot, Elisa’s sighting and the tracks.",[["Noch einmal",func(): board(g)]])
				return
			if q.deduction == Evidence.QUESTIONS.size()-1:
				if Evidence.can_deduce(q): advance(g)
			else: q.deduction += 1; g.checkpoint(); board(g))

func witness(g,id: String) -> void:
	var q: Dictionary = g.state.data.tiger_quest
	var row: Dictionary = Evidence.WITNESSES[id]
	var actor := "witness-"+id
	if q.pending == id or id in q.witnesses:
		g.dialogue(actor,row.de,row.en,[["Danke!",func():
			q.pending = ""
			if id not in q.witnesses: q.witnesses.append(id)
			if q.witnesses.size() == Evidence.WITNESSES.size(): advance(g)
			else: g.checkpoint(); g.resume_game()]])
	else:
		g.dialogue(actor,"Hallo, Leo!","Ask whether this witness saw Tiger.",[["Hast du Tiger gesehen?",func(): q.pending=id; g.checkpoint(); witness(g,id)]])

func interact(g,id: String) -> bool:
	var q: Dictionary = g.state.data.tiger_quest
	if id.begins_with("witness-") and available(g,id): witness(g,id.trim_prefix("witness-")); return true
	if id.begins_with("clue-") and available(g,id):
		var key := id.trim_prefix("clue-")
		var row: Dictionary = Evidence.CLUES[key]
		if key not in q.clues: q.clues.append(key)
		if q.clues.size() == Evidence.CLUES.size(): advance(g)
		else: g.checkpoint()
		var p = g.overlay("Ein Hinweis",row.de)
		if g.state.data.translation: g.text(p,row.en,Rect2(30,160,675,80),21)
		g.button(p,"Anhören",Rect2(230,496,180,48),func(): g.speak(row.de))
		return true
	match id:
		"tiger-park": g.toast("Tiger ist nicht hier. Die Spuren führen zum Garten.")
		"tiger-garden": q.spotted = true; g.checkpoint(); g.toast("Da ist Tiger! Er schläft im Garten.")
		"tiger-found": advance(g); g.toast("Du hast Tiger gefunden. Sag Alex Bescheid!")
		"investigation-alex":
			match stage(g):
				0: g.dialogue(id,"Tiger ist weg. Hilfst du mir, ihn zu suchen?","Tiger is missing. Help Alex describe him and ask the witnesses.",[["Ich helfe dir",func(): advance(g)]])
				1: tiles(g,false)
				4: board(g)
				5: g.dialogue(id,"Geh nach Westen zum Garten. Folge den Pfotenspuren.","Go west to the garden and follow the paw prints.",[["Zum Garten",g.resume_game]])
				6: tiles(g,true)
				7: g.dialogue(id,"Tiger ist wieder zu Hause.","Tiger is home again.",[["Bis später!",g.resume_game]])
				_: g.dialogue(id,"Schau in dein Tagebuch.","Check the journal for your next lead.",[["Weiter",g.resume_game]])
		_: return false
	return true
