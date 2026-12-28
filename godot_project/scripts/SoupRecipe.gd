extends RefCounted

const Basket = preload("res://scripts/QuantityBasket.gd")
const Builder = preload("res://scripts/SentenceBuilder.gd")
const ID := "lindenhof-tomato-soup"
# One collectible portion has the measure shown on its pantry label.
const INGREDIENTS := {
	"tomato":["die Tomate","food/tomato","1 Tomate","Eine Tomate ist rot.","src-11-027"],
	"onion":["die Zwiebel","food/onion","1 Zwiebel","Wir brauchen eine Zwiebel.","src-11-029"],
	"water":["das Wasser","food/glass","500 ml Wasser","Ein halber Liter sind 500 Milliliter.","a1-11-004"],
	"oil":["das Öl","food/bottle-oil","1 Esslöffel Öl","Ein Löffel Öl kommt in den Topf.","src-11-038"],
	"salt":["das Salz","food/bowl","1 Prise Salz","Ein bisschen Salz reicht.","src-11-036"],
	"potato":["die Kartoffel","","1 Kartoffel","Für diese Suppe brauchen wir keine Kartoffeln.","src-11-020"],
}
const ORDER := {"tomato":2,"onion":1,"water":1,"oil":1,"salt":1}
const TOOLS := {
	"sink":["die Spüle","furniture/kitchenSink","Wir waschen das Gemüse in der Spüle.","world-supp-015"],
	"knife":["das Messer","food/cooking-knife","Das Messer liegt auf dem Schneidebrett.","src-11-049"],
	"pot":["der Topf","food/pot","Wir geben das Gemüse in den Topf.","world-supp-016"],
	"jug":["das Wasser","food/glass","Jetzt geben wir das Wasser dazu.","a1-11-004"],
	"stove":["der Herd","furniture/kitchenStove","Auf dem Herd kochen wir die Suppe.","src-12-032"],
	"serve":["der Teller","food/plate","Wir servieren die Suppe auf einem tiefen Teller.","src-11-048"],
	"pan":["die Pfanne","food/frying-pan","Die Pfanne bleibt heute im Schrank.","world-supp-017"],
	"fridge":["der Kühlschrank","furniture/kitchenFridge","Die Milch und der Käse sind im Kühlschrank.","a1-12-005"],
	"spoon":["der Löffel","food/cooking-spoon","Mit dem Löffel mischen wir die Suppe.","src-11-051"],
}
const ACTIONS := ["sink","knife","pot","jug","stove","serve"]
const DE := ["Wasch das Gemüse.","Schneide die Tomaten und die Zwiebel.","Gib das Gemüse, das Öl und das Salz in den Topf.","Füge das Wasser hinzu.","Koch die Suppe.","Serviere die Suppe."]
const EN := ["Wash the vegetables.","Cut the tomatoes and onion.","Put the vegetables, oil and salt into the pot.","Add the water.","Cook the soup.","Serve the soup."]
const SEQUENCE := ["Danach kochen wir die Suppe.","Zum Schluss servieren wir sie.","Zuerst waschen wir das Gemüse.","Dann schneiden wir es."]
const SEQUENCE_ANSWER := "Zuerst waschen wir das Gemüse. Dann schneiden wir es. Danach kochen wir die Suppe. Zum Schluss servieren wir sie."
const SENTENCE := ["die Suppe","servieren","Zum Schluss","wir"]
const SENTENCE_ANSWER := "Zum Schluss servieren wir die Suppe"

static func ingredient_error(basket: Dictionary) -> String:
	for id in basket:
		if not ORDER.has(id): return "%s gehört nicht in diese Suppe." % INGREDIENTS[id][0].capitalize()
	for id in ORDER:
		if int(basket.get(id,0)) != ORDER[id]:
			return "%s · %d × %s" % [INGREDIENTS[id][0],ORDER[id],INGREDIENTS[id][2]]
	return ""

static func step_allowed(done: Array, station: String) -> bool:
	return done.size() < ACTIONS.size() and done == ACTIONS.slice(0,done.size()) and ACTIONS[done.size()] == station

static func restore(raw: Variant, stage: int) -> Dictionary:
	var saved: Dictionary = raw if raw is Dictionary and raw.get("recipe") == ID else {}
	var seen := []
	for id in TOOLS:
		if stage > 1 or (stage == 1 and saved.get("seen") is Array and id in saved.seen): seen.append(id)
	if stage == 1 and seen.size() == TOOLS.size(): seen.pop_back()
	var basket := Basket.restore(saved.get("basket"),INGREDIENTS.keys()) if stage == 3 else {}
	if stage > 3: basket = ORDER.duplicate()
	var done := []
	if stage > 4: done = ACTIONS.duplicate()
	elif stage == 4 and saved.get("done") is Array:
		for id in saved.done:
			if id is not String or not step_allowed(done,id): break
			done.append(id)
		if done.size() == ACTIONS.size(): done.pop_back()
	var cursor = saved.get("cursor",0)
	var index := clampi(int(cursor),0,3) if stage == 6 and (cursor is int or cursor is float) and cursor == floor(cursor) else 0
	return {"recipe":ID,"seen":seen,"basket":basket,"done":done,"station":done.back() if done.size() else "",
		"sequence":Builder.restore(saved.get("sequence"),SEQUENCE.size()) if stage == 5 else [],
		"cursor":index,"sentence":Builder.restore(saved.get("sentence"),SENTENCE.size()) if stage == 6 and index == 3 else []}

