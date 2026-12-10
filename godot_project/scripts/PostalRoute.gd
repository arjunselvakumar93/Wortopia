extends RefCounted

const DeliveryEngine = preload("res://scripts/DeliveryEngine.gd")
const Builder = preload("res://scripts/SentenceBuilder.gd")
const DAVID := Vector3(0, 0, 13)
const PRACTICE := Vector3(0, 0, 8)
const NORMAL := ["monica-letter", "joseph-parcel", "regina-letter"]
const MISSING := "victor-parcel"

static func address(street: String, number: int) -> Dictionary:
	return {"street": street, "number": number, "postal_code": "00006", "town": "Lindenhof"}

static func engine():
	return DeliveryEngine.new({
		"residential": {"address": address("Lindenstraße", 12), "recipients": ["monica"], "room": "town"},
		"bakery": {"address": address("Bäckergasse", 4), "recipients": ["joseph"], "room": "bakery_learning"},
		"market": {"address": address("Marktplatz", 8), "recipients": ["regina"], "room": "supermarket"},
		"park": {"address": address("Parkweg", 2), "recipients": ["victor_postal"], "room": "town"},
	}, {
		"monica-letter": {"destination": "residential", "recipient": "monica", "name": "Monica", "item": "der Brief"},
		"joseph-parcel": {"destination": "bakery", "recipient": "joseph", "name": "Joseph", "item": "das Paket"},
		"regina-letter": {"destination": "market", "recipient": "regina", "name": "Regina", "item": "der Brief"},
		"victor-parcel": {"destination": "park", "recipient": "victor_postal", "name": "Victor", "item": "das Paket"},
	})

static func restore(raw: Variant, objective: int) -> Dictionary:
	var saved: Dictionary = raw if raw is Dictionary else {}
	var asked: bool = objective >= 6 or (objective == 5 and saved.get("asked") == true)
	var completed: Array = NORMAL.duplicate() if objective >= 5 else []
	if objective == 4:
		completed = engine().restore_completed(saved.get("completed"), NORMAL)
		if completed.size() == NORMAL.size():
			completed.pop_back()
	if objective >= 6:
		completed.append(MISSING)
	var checkpoint = saved.get("checkpoint", 0)
	if not (checkpoint is int or checkpoint is float) or checkpoint != floor(checkpoint):
		checkpoint = 0
	var limit: int = {1: 5, 2: 1, 3: 2, 5: 1, 6: 4}.get(objective, 0)
	checkpoint = clampi(int(checkpoint), 0, limit)
	if objective == 5 and asked:
		checkpoint = 1
	var tiles: Array = Builder.restore(saved.get("tiles"),4) if objective == 6 and checkpoint == 4 else []
	return {"completed": completed, "asked": asked, "checkpoint": checkpoint, "tiles": tiles}
