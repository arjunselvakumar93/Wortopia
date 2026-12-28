extends RefCounted

const ID := "lindenhof-festival"
const STEPS := ["meet-mayor","festival-market","festival-invitations","festival-visitors","festival-meal","festival-activities","festival-assessment","festival-celebration"]
const PREPARATIONS := {
	"festival-market":"festival-joseph",
	"festival-invitations":"festival-david",
	"festival-visitors":"festival-msd",
	"festival-meal":"festival-raayan",
	"festival-activities":"festival-elisa"
}
const RECIPIENTS := ["festival-monica","festival-victor"]
const ORDER := {"bread":3,"apple":2}
const PRICES := {"bread":120,"apple":70,"cake":290}
const Basket = preload("res://scripts/QuantityBasket.gd")
const Soup = preload("res://scripts/SoupRecipe.gd")
const Rail = preload("res://scripts/RailTimetable.gd")
const Builder = preload("res://scripts/SentenceBuilder.gd")
const ASSESSMENT := [
	["Das Fest beginnt am Samstag um 16 Uhr auf dem Marktplatz.","Wann beginnt das Fest?","Um 16 Uhr","Um 6 Uhr"],
	["Die Bühne steht auf dem Marktplatz.","Wo ist die Bühne?","Auf dem Marktplatz","Am Bahnhof"],
	["Der Zug kommt um 15 Uhr an.","Wann kommt der Zug an?","Um 15 Uhr","Um 16 Uhr"],
	["Ein Brot kostet 1,20 €. Wir brauchen drei Brote.","Was kosten drei Brote?","3,60 €","1,20 €"],
	["Ich komme aus Berlin. Jetzt wohne ich in Lindenhof.","Wo wohnst du?","In Lindenhof","Aus Berlin"],
	["Ich heiße Leo. Wie heißt du?","Antworte als Elisa.","Ich heiße Elisa.","Du heißt Elisa."],
	["Zum Fest gibt es Musik. Elisa tanzt gern.","Was macht Elisa gern?","Sie tanzt gern.","Er tanze gern."],
	["Ein Apfel, zwei Äpfel. Ich kaufe zwei Äpfel.","Was kaufst du?","Zwei Äpfel","Zwei Apfel"],
	["Tiger ist eine kleine Katze. Er schläft im Garten.","Wo schläft Tiger?","Im Garten","Neben dem Bahnhof"],
	["Zuerst waschen wir das Gemüse. Dann schneiden wir es.","Was machen wir zuerst?","Wir waschen das Gemüse.","Wir schneiden das Gemüse."],
	["Wir haben kein Brot. Kannst du Brot kaufen?","Antworte, wenn du helfen kannst.","Ja, ich kann Brot kaufen.","Ja, ich kann kaufe Brot."],
	["Möchtest du am Samstag mit uns feiern?","Nimm die Einladung an.","Ja, sehr gern!","Nein, leider nicht."]
]
const INVITATION_TILES := ["am Samstag","mit uns feiern","Möchtest du"]

static func known(raw: Variant, allowed: Array) -> Array:
	var result := []
	if raw is Array:
		for value in raw:
			if value in allowed and value not in result: result.append(value)
	return result

static func restore(raw: Variant, stage: int) -> Dictionary:
	var saved: Dictionary = raw if raw is Dictionary and raw.get("id") == ID else {}
	var done := known(saved.get("done"),PREPARATIONS.keys()) if stage > 0 else []
	for i in range(1,mini(stage,6)):
		if STEPS[i] not in done: done.append(STEPS[i])
	var delivered := known(saved.get("delivered"),RECIPIENTS)
	if "festival-invitations" in done: delivered = RECIPIENTS.duplicate()
	var answers := []
	if stage >= 6 and saved.get("answers") is Array:
		for value in saved.answers.slice(0,ASSESSMENT.size()):
			if value not in ["first","retry","assisted"]: break
			answers.append(value)
	return {"id":ID,"done":done,"basket":Basket.restore(saved.get("basket"),PRICES.keys()),
		"invited":saved.get("invited") == true or not delivered.is_empty(),"delivered":delivered,
		"cook":clampi(int(saved.get("cook",0)) if saved.get("cook") is int or saved.get("cook") is float else 0,0,3),
		"answers":answers,"hint":saved.get("hint") == true,"retry":saved.get("retry") == true,
		"tiles":Builder.restore(saved.get("tiles"),INVITATION_TILES.size())}

static func campaign_complete(history: Array) -> bool:
	for i in range(1,11):
		if "chapter-%02d" % i not in history: return false
	return true
