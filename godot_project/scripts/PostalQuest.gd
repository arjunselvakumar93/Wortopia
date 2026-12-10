extends RefCounted

const Route = preload("res://scripts/PostalRoute.gd")
const DAVID := "david_square"
const STEPS := ["meet-david","read-address","walk-directions","sort-mail","deliver-mail","missing-parcel","postal-finale"]
const TARGETS := {
	"monica": ["residential","monica"],
	"joseph_workbench": ["bakery","joseph"],
	"regina_checkout": ["market","regina"],
	"victor_postal": ["park","victor_postal"],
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
var delivery = Route.engine()

func step(game) -> int:
	return game.state.data.story.completed_objectives.size()

func advance(game) -> void:
	var progress: Dictionary = game.state.data.postal_quest
	progress.checkpoint = 0
	game.state.complete_objective(STEPS[step(game)])
	game.checkpoint()
	game.resume_game()

func questions(game, rows: Array, heading: String) -> void:
	var progress: Dictionary = game.state.data.postal_quest
	var index: int = progress.checkpoint
	var row: Array = rows[index]
	var correct := func():
		if index + 1 == rows.size():
			advance(game)
		else:
			progress.checkpoint += 1
			game.checkpoint()
			questions(game, rows, heading)
	var wrong := func():
		game.dialogue(DAVID, row[3], "Review the address or direction and try again.", [["Try again", func(): questions(game, rows, heading)]])
	var options := [[row[1],correct],[row[2],wrong]]
	if index % 2:
		options.reverse()
	game.dialogue(DAVID, heading + "\n\n" + row[0], row[3] if heading.is_empty() else "Read the information above before choosing.", options)

func talk(game, id: String) -> bool:
	var progress: Dictionary = game.state.data.postal_quest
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
				game.dialogue(id, "Das Paket ist für Victor. Er wartet im Park.", "David almost sent the parcel to a bakery. Ask Monica where to find Victor.", [["Verstanden",game.resume_game]])
			6:
				questions(game, FINAL, "Monica · Lindenstraße 12 · 00006 Lindenhof\nGegenüber = opposite. Wie komme ich zum Bahnhof? = How do I get to the station?")
			_:
				game.dialogue(id, "Danke! Alles ist angekommen.", "Thanks! Everything arrived.", [["Gern!",game.resume_game]])
		return true
	if id == "postal-sign" and step(game) == 2 and progress.checkpoint == 1:
		advance(game)
		return true
	if step(game) == 5 and id == "monica":
		game.dialogue(id, "Suchen Sie jemanden?", "Ask which way to the park.", [
			["Entschuldigung, wo ist der Park?",func():
				progress.asked = true
				game.checkpoint()
				game.dialogue(id,"Victor wartet am Parkweg.", "Look for Victor by the park lawn.", [["Vielen Dank!",game.resume_game]])],
			["Wo ist der Bahnhof?",func(): talk(game,id)],
		])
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
