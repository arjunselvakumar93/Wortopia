extends RefCounted

const ID := "missing-tiger"
const POSTER := ["orangefarbene Katze","eine kleine","Ich suche"]
const DESCRIPTION := "Ich suche eine kleine orangefarbene Katze"
const FINALE := ["im Garten","Tiger","ist"]
const REPORT := "Tiger ist im Garten"
const SQUARE := Vector3(3,0.12,4)
const GARDEN := Vector3(-8,0.12,16)
const LOCATIONS := {"bakery":"die Bäckerei","park":"der Park","garden":"der Garten"}
const WITNESSES := {
	"joseph":{"actor":"joseph","at":Vector3(10,0,10),"de":"Neben der Bäckerei lag etwas Orangefarbenes. Das war eine Karotte!","en":"There was something orange beside the bakery. It was a carrot!"},
	"elisa":{"actor":"elisa","at":Vector3(16,0,12),"de":"Ich habe Tiger im Park gesehen. Er ist in Richtung Garten gelaufen.","en":"I saw Tiger in the park. He went toward the garden."},
	"raayan":{"actor":"raayan","at":Vector3(25,0,12),"de":"Tigers Napf ist leer. Er war heute schon hier.","en":"Tiger’s bowl is empty. He has already been here today."},
}
const CLUES := {
	"bowl":{"at":Vector3(24,0,14),"de":"Der Napf ist leer.","en":"The food bowl is empty.","location":"park","asset":"food/bowl"},
	"prints":{"at":Vector3(0,0,13),"de":"Die Pfotenspuren führen zum Garten.","en":"The paw prints lead to the garden.","location":"garden","asset":""},
	"toy":{"at":Vector3(-6,0,15),"de":"Tigers Spielzeug liegt vor dem Garten.","en":"Tiger’s toy is by the garden entrance.","location":"garden","asset":""},
}
const QUESTIONS := ["Was hat Joseph gesehen?","Wo hat Elisa Tiger gesehen?","Wo solltest du jetzt suchen?"]
const ANSWERS := [["Eine Karotte","Eine Katze"],["Im Park","In der Bäckerei"],["Im Garten","In der Bäckerei"]]
const BUILDER = preload("res://scripts/SentenceBuilder.gd")

static func known_ids(value: Variant, registry: Dictionary) -> Array:
	var result := []
	if value is Array:
		for id in value:
			if id is String and registry.has(id) and id not in result:
				result.append(id)
	return result

static func can_deduce(evidence: Dictionary) -> bool:
	return known_ids(evidence.get("witnesses"),WITNESSES).size() == WITNESSES.size() and known_ids(evidence.get("clues"),CLUES).size() == CLUES.size()

static func restore(raw: Variant, stage: int) -> Dictionary:
	var saved: Dictionary = raw if raw is Dictionary and raw.get("id") == ID else {}
	var witnesses := WITNESSES.keys() if stage > 2 else known_ids(saved.get("witnesses"),WITNESSES) if stage == 2 else []
	var clues := CLUES.keys() if stage > 3 else known_ids(saved.get("clues"),CLUES) if stage == 3 else []
	if stage == 2 and witnesses.size() == WITNESSES.size(): witnesses.pop_back()
	if stage == 3 and clues.size() == CLUES.size(): clues.pop_back()
	var deduction = saved.get("deduction",0)
	if (deduction is not int and deduction is not float) or deduction != floor(deduction): deduction = 0
	var pending = saved.get("pending","")
	return {"id":ID,"witnesses":witnesses,"clues":clues,
		"spotted":stage == 5 and saved.get("spotted") == true,
		"pending":pending if stage == 2 and pending is String and WITNESSES.has(pending) and pending not in witnesses else "",
		"deduction":clampi(int(deduction),0,QUESTIONS.size()-1) if stage == 4 else 0,
		"poster":BUILDER.restore(saved.get("poster"),POSTER.size()) if stage == 1 else [],
		"report":BUILDER.restore(saved.get("report"),FINALE.size()) if stage == 6 else []}
