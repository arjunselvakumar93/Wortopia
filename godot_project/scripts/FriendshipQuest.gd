extends RefCounted

const Conversation = preload("res://scripts/ConversationEngine.gd")
const Planner = preload("res://scripts/AppointmentPlanner.gd")
const Builder = preload("res://scripts/SentenceBuilder.gd")
const ELISA := Vector3(-4,0,9)
const VICTOR := Vector3(4,0,9)
const PARK := Vector3(12,0,15)
const LEISURE := {"friend_book":"das Buch","friend_cup":"die Tasse"}
const HOBBIES := ["lesen","Musik hören"]
const NODES := {
	"intro":{"de":"Hallo, ich bin Elisa! Wie heißt du?","en":"Hi, I’m Elisa! What’s your name? You can say Ich heiße Leo or Ich bin Leo.","choices":[{"text":"Ich heiße Leo.","next":"elisa-done"},{"text":"Ich bin Leo.","next":"elisa-done"}]},
	"hobby":{"de":"Ich spiele gern Badminton. Was machst du gern?","en":"I like playing badminton. Gern means you enjoy doing something. Mag means you like something. Lieber means you prefer it.","choices":[{"text":"Ich lese gern.","next":"reading"},{"text":"Ich höre gern Musik.","next":"music"}]},
	"invite":{"de":"Möchtest du am Samstag mit uns ins Café gehen?","en":"Would you like to come to the café with us on Saturday? Accept or politely suggest Sunday.","choices":[{"text":"Ja, gerne!","next":"accept"},{"text":"Leider keine Zeit. Morgen?","next":"decline"}]},
	"accepted":{"de":"Schön! Dann bis Samstag.","en":"Great! See you Saturday.","choices":[{"text":"Weiter","next":"invite-done"}]},
	"declined":{"de":"Kein Problem! Sonntag geht auch.","en":"No problem! Sunday also works.","choices":[{"text":"Weiter","next":"invite-done"}]}
}
const ENDPOINTS := ["elisa-done","reading","music","accept","decline","invite-done"]
const RECAP := [
	{"id":"friend-recap-intro","de":"Wo wohnst du?","en":"Elisa asks where you live. Reply with your town.","right":"Ich wohne in Lindenhof.","wrong":"Mir geht es gut.","hint":"Wo asks for a place. Ich wohne in … means I live in …"},
	{"id":"friend-recap-hobby","de":"Was machst du gern?","en":"Victor asks what you like doing. Choose a hobby reply.","right":"Ich gehe gern spazieren.","wrong":"Am Samstag.","hint":"Gern describes an activity you enjoy. Am Samstag gives a day."},
	{"id":"friend-recap-invite","de":"Wollen wir morgen wieder ins Café gehen?","en":"Elisa invites you back tomorrow. Choose the reply that accepts.","right":"Ja, gerne!","wrong":"Leider habe ich keine Zeit.","hint":"Both replies are polite. Ja, gerne accepts the invitation."}
]

static func restore(saved: Variant) -> Dictionary:
	var result := {"hobby":"","seen":[],"branch":"","meeting":{},"planning":0,"met_victor":false,"final_tiles":[],"recap":0}
	if not saved is Dictionary: return result
	if saved.get("hobby") in HOBBIES: result.hobby = saved.hobby
	if saved.get("branch") in ["accept","decline"]: result.branch = saved.branch
	for id in LEISURE:
		if saved.get("seen") is Array and id in saved.seen: result.seen.append(id)
	if saved.get("planning") == 1: result.planning = 1
	if Planner.matches(saved.get("meeting",{}) if saved.get("meeting") is Dictionary else {},[slot(result.branch)]):
		result.meeting = slot(result.branch)
	result.met_victor = saved.get("met_victor",false)==true and not result.meeting.is_empty()
	result.final_tiles = Builder.restore(saved.get("final_tiles"),4)
	var recap = saved.get("recap",0)
	if (recap is int or recap is float) and recap == floor(recap) and recap>=0 and recap<=RECAP.size():
		result.recap=int(recap)
	return result

static func slot(branch: String) -> Dictionary:
	return {"day":"Sonntag" if branch=="decline" else "Samstag","minute":930,"place":"cafe"}

func step(game) -> int:
	return game.state.data.story.completed_objectives.size()

func advance(game, id: String) -> void:
	game.state.complete_objective(id)
	game.checkpoint()

func talk(game, npc: String) -> void:
	var progress: Dictionary = game.state.data.friendship_quest
	if npc=="victor_park" and step(game)==5 and not progress.met_victor:
		game.dialogue(npc,"Ich bin im Park. Wo seid ihr?","Victor brought a racket to the park. Remind him that the meeting is at the café.",[
			["Wir treffen uns im Café.",func(): progress.met_victor=true; game.checkpoint(); game.resume_game()],
			["Wir treffen uns im Park.",func(): mistake(game,npc,"friend-place","Wir treffen uns im Park.","Wir treffen uns im Café. „Im Café“ means at the café.")]])
		return
	match step(game):
		0:
			if npc=="elisa": node(game,npc,"intro"); return
		1:
			if npc=="victor": node(game,npc,"hobby"); return
		3:
			if npc=="elisa":
				node(game,npc,{"accept":"accepted","decline":"declined"}.get(progress.branch,"invite"))
				return
		4:
			if npc=="elisa": plan(game); return
		5:
			if npc=="elisa" and progress.met_victor:
				advance(game,"resolve-misunderstanding")
				finale(game)
				return
		6:
			if npc=="elisa": finale(game); return
	game.dialogue(npc,"Hallo, Leo! Schön, dich zu sehen.","Good to see you! Check your journal for your next objective.",[["Bis später!",game.resume_game]])

func node(game, npc: String, id: String) -> void:
	Conversation.show_node(game,npc,NODES[id],func(next: String): follow_node(game,npc,next))

func follow_node(game, npc: String, next: String) -> void:
	var progress: Dictionary = game.state.data.friendship_quest
	match next:
		"elisa-done":
			advance(game,"meet-elisa")
			game.dialogue(npc,"Freut mich! Mir geht es gut. Ich wohne in Lindenhof.","Nice to meet you! I’m well. I live in Lindenhof. Try asking Victor about his hobbies.",[["Bis später!",game.resume_game]])
		"reading","music":
			progress.hobby = HOBBIES[0 if next=="reading" else 1]
			advance(game,"meet-victor")
			game.dialogue(npc,"Bücher sind toll!" if next=="reading" else "Musik mag ich auch!","Find the book and cup near the square before you make a plan.",[["Los geht's",game.resume_game]])
		"accept","decline":
			progress.branch = next
			game.checkpoint()
			node(game,npc,"accepted" if next=="accept" else "declined")
		"invite-done":
			advance(game,"respond-invitation")
			game.resume_game()

func inspect(game, id: String) -> void:
	var word: String = LEISURE[id]
	var entry: Dictionary = game.curriculum.find_vocabulary(word)
	var progress: Dictionary = game.state.data.friendship_quest
	if step(game)==2 and id not in progress.seen:
		progress.seen.append(id)
		if not entry.is_empty(): game.state.discover_object(id,entry.id,"town",3)
		if progress.seen.size()==LEISURE.size(): advance(game,"discover-leisure")
		game.checkpoint()
	var panel: Control = game.overlay(word,str(entry.get("english","")))
	game.text(panel,"Die Bücher · Ich lese gern ein Buch." if id=="friend_book" else "Die Tassen · Ich möchte ins Café gehen.",Rect2(30,165,680,75),23)
	game.button(panel,"Listen",Rect2(250,496,140,48),func(): game.speak(word))

func plan(game) -> void:
	var progress: Dictionary = game.state.data.friendship_quest
	var correct := slot(progress.branch)
	if progress.planning==0:
		game.dialogue("elisa","Ich habe am %s Zeit. Wann treffen wir uns?" % correct.day,"Am introduces the day. Choose the day Elisa is free.",[
			["Am "+correct.day,func(): progress.planning=1; game.checkpoint(); plan(game)],
			["Am Montag",func(): mistake(game,"elisa","friend-day","Am Montag","Am "+correct.day)]])
		return
	game.dialogue("elisa","Victor kann um halb vier. Wir treffen uns im Café.","Um introduces the clock time. Halb vier means halfway to four: 15:30. Choose the time and place.",[
		["15:30 · Café",func():
			var choice := {"day":correct.day,"minute":Planner.CLOCK["halb vier"],"place":"cafe"}
			if Planner.matches(choice,[correct]):
				progress.meeting=choice
				advance(game,"arrange-meeting")
				game.dialogue("elisa","Victor schreibt: Ich bin im Park. Wo seid ihr?","Victor went to the park! Find him by the lawn and remind him about the café.",[["Ich suche Victor.",game.resume_game]])],
		["16:30 · Park",func(): mistake(game,"elisa","friend-time","16:30 · Park","15:30 · Café. Halb vier is 3:30, not 4:30.")]])

func mistake(game, npc: String, id: String, answer: String, hint: String) -> void:
	game.state.record_learning(id,false,"grammar",answer,hint)
	game.dialogue(npc,"Fast! Versuch es noch einmal.","Try again. "+hint,[["Noch einmal",func(): talk(game,npc)]])

func finale(game) -> void:
	var progress: Dictionary = game.state.data.friendship_quest
	if progress.recap < RECAP.size():
		var question: Dictionary = RECAP[progress.recap]
		game.dialogue("elisa",question.de,question.en,[
			[question.right,func(): progress.recap+=1; game.checkpoint(); finale(game)],
			[question.wrong,func(): mistake(game,"elisa",question.id,question.wrong,question.hint)]])
		return
	var panel: Control = game.overlay("At the café","Put the closing plan into a sentence.")
	var words: Array = ["im Café","treffen","wir","uns"]
	var chosen: Array = progress.final_tiles
	var line: Label = game.text(panel,Builder.answer(words,chosen),Rect2(30,257,675,70),24)
	for i in words.size():
		var tile: Button = game.button(panel,words[i],Rect2(30+i*165,168,155,48),func(): pass)
		tile.disabled = i in chosen
		tile.pressed.connect(func(): chosen.append(i); tile.disabled=true; line.text=Builder.answer(words,chosen); game.checkpoint())
	game.button(panel,"Reset",Rect2(30,345,145,45),func(): chosen.clear(); game.checkpoint(); finale(game))
	game.button(panel,"Confirm plan",Rect2(420,345,260,45),func():
		if not Builder.accepts(words,chosen,["Wir treffen uns im Café","Im Café treffen wir uns"]):
			game.state.record_learning("friend-finale",false,"grammar",Builder.answer(words,chosen),"Wir treffen uns im Café")
			line.text="Try Reset. Begin with Wir treffen or Im Café treffen."
			return
		advance(game,"friendship-finale")
		game.dialogue("elisa","Endlich! Victor hat den Schläger dabei, aber keinen Kaffee.","At last! Victor brought his racket, but forgot the coffee. See you next time!",[["Bis später!",game.resume_game]]))
