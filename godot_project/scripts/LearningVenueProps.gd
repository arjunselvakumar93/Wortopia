extends RefCounted

const Shops = preload("res://scripts/ShopProps.gd")
const WOOD := Color("a76f43")
const CREAM := Color("f3e3b6")
const GREEN := Color("315749")

static func paper(village, parent: Node3D, word: String) -> void:
	village.box(parent,Vector3(0,0.07,0),Vector3(1.0,0.14,0.7),WOOD)
	village.box(parent,Vector3(0,0.34,0),Vector3(0.75,0.08,0.54),CREAM)
	for i in 3: village.box(parent,Vector3(0,0.39,-0.13+i*0.15),Vector3(0.55,0.015,0.028),Color("7a9389"))
	Shops.label(village,parent,word,Vector3(0,0.17,0.4),0.004)

static func education(village, parent: Node3D, word: String) -> Node3D:
	var visual := Node3D.new(); parent.add_child(visual)
	match word:
		"das Buch", "das Heft", "der Text": village.asset("furniture/books",Vector3(0,0.25,0),Vector3(0.85,0.55,0.65),visual)
		"das Papier", "die Prüfung", "die Aufgabe", "die Hausaufgabe", "die Übung", "die Seite": paper(village,visual,word)
		"der Stift", "der Bleistift":
			village.box(visual,Vector3(0,0.1,0),Vector3(0.9,0.18,0.64),CREAM)
			village.cylinder(visual,Vector3(0,0.34,0),0.065,0.8,Color("e9b64d") if word=="der Bleistift" else Color("457d9a")).rotation.z=PI/2
			village.orb(visual,Vector3(-0.43,0.34,0),Vector3(0.14,0.08,0.08),Color("414444"))
		"die Frage": Shops.card(village,visual,"Frage: Wo?")
		"die Antwort": Shops.card(village,visual,"Antwort: Hier.")
		"das Wort": Shops.card(village,visual,"Wort: Haus")
		"der Satz": Shops.card(village,visual,"Ich lerne Deutsch.")
		"der Buchstabe": Shops.card(village,visual,"A · B · C")
		"die Nummer": Shops.card(village,visual,"1 · 2 · 3")
		"richtig": Shops.card(village,visual,"✓ richtig")
		"falsch", "der Fehler": Shops.card(village,visual,"× "+word)
		_: Shops.card(village,visual,word)
	return visual

static func railway(village, parent: Node3D, word: String) -> Node3D:
	if word in ["der Zug","das Gleis","der Automat","der Koffer"]: return null
	var visual := Node3D.new(); parent.add_child(visual)
	match word:
		"die Fahrkarte": paper(village,visual,"FAHRKARTE")
		"der Fahrplan": Shops.card(village,visual,"FAHRPLAN · Abfahrt")
		"die Uhr", "die Minute", "die Stunde":
			var clock = Shops.display(village,visual,"die Uhr")
			if is_instance_valid(clock): Shops.label(village,visual,word,Vector3(0,0.2,0.1),0.005)
		"der Rucksack":
			village.box(visual,Vector3(0,0.53,0),Vector3(0.68,0.9,0.5),Color("567c9a"))
			village.box(visual,Vector3(0,0.35,0.27),Vector3(0.48,0.46,0.12),Color("305b72"))
			for x in [-0.19,0.19]: village.box(visual,Vector3(x,0.53,-0.3),Vector3(0.08,0.7,0.1),WOOD)
		"der Bus", "das Taxi":
			var bus := word=="der Bus"
			village.box(visual,Vector3(0,0.5,0),Vector3(1.05,0.7,0.55),Color("4d91a4") if bus else Color("f0c55e"))
			village.box(visual,Vector3(0,0.72,0.29),Vector3(0.82,0.22,0.03),Color("b8d5df"))
			for x in [-0.35,0.35]:
				for z in [-0.29,0.29]: village.orb(visual,Vector3(x,0.2,z),Vector3(0.28,0.28,0.11),Color("303c3d"))
		"die Straße":
			village.box(visual,Vector3(0,0.09,0),Vector3(1.3,0.18,0.85),Color("666c6d"))
			for x in [-0.4,0.0,0.4]: village.box(visual,Vector3(x,0.19,0),Vector3(0.2,0.02,0.06),CREAM)
		"die Abfahrt": Shops.card(village,visual,"Abfahrt →")
		"die Ankunft": Shops.card(village,visual,"← Ankunft")
		"der Eingang": Shops.card(village,visual,"Eingang →")
		"der Ausgang": Shops.card(village,visual,"← Ausgang")
		_: Shops.card(village,visual,word)
	return visual

static func restaurant(village, parent: Node3D, word: String) -> Node3D:
	var existing = Shops.display(village,parent,word)
	if is_instance_valid(existing): return existing
	var visual := Node3D.new(); parent.add_child(visual)
	var models := {"die Suppe":"food/pot-stew","das Öl":"food/bottle-oil","der Pfeffer":"food/pepper-mill","das Getränk":"food/glass","das Frühstück":"food/croissant","das Mittagessen":"food/pot-stew"}
	if models.has(word):
		village.asset(models[word],Vector3(0,0.18,0),Vector3(0.9,0.65,0.8),visual)
		return visual
	match word:
		"das Essen", "das Abendessen", "das Hähnchen", "der Schinken":
			village.asset("food/plate",Vector3.ZERO,Vector3(0.9,0.12,0.85),visual)
			if word == "das Hähnchen":
				village.orb(visual,Vector3(0,0.3,0),Vector3(0.68,0.36,0.56),Color("be844c"))
				village.orb(visual,Vector3(0.31,0.3,0),Vector3(0.36,0.2,0.2),Color("e6c997"))
			elif word == "der Schinken":
				for i in 3: village.box(visual,Vector3((i-1)*0.18,0.18+i*0.035,0),Vector3(0.28,0.045,0.44),Color("d58b7a"))
			else:
				village.asset("food/fish" if word=="das Abendessen" else "food/bread",Vector3(-0.15,0.14,0),Vector3(0.5,0.28,0.5),visual)
				village.asset("food/carrot",Vector3(0.24,0.14,0),Vector3(0.25,0.16,0.4),visual)
		"die Birne":
			village.orb(visual,Vector3(0,0.36,0),Vector3(0.65,0.63,0.65),Color("a6bc62"))
			village.orb(visual,Vector3(0,0.67,0),Vector3(0.38,0.48,0.38),Color("a6bc62"))
		"die Gurke", "die Wurst":
			village.cylinder(visual,Vector3(0,0.3,0),0.15,0.92,Color("5b984d") if word=="die Gurke" else Color("a66c50")).rotation.z=PI/2
		"der Reis", "die Nudeln", "der Joghurt":
			village.asset("food/bowl",Vector3.ZERO,Vector3(0.85,0.34,0.75),visual)
			village.orb(visual,Vector3(0,0.29,0),Vector3(0.64,0.22,0.58),Color("d4af64") if word=="die Nudeln" else CREAM)
			Shops.label(village,visual,word,Vector3(0,0.18,0.41),0.004)
		"die Schokolade":
			for x in [-0.25,0.0,0.25]:
				for z in [-0.15,0.15]: village.box(visual,Vector3(x,0.15,z),Vector3(0.23,0.16,0.28),Color("79503a"))
		"das Eis":
			village.cylinder(visual,Vector3(0,0.38,0),0.18,0.65,Color("d39c5d"))
			village.orb(visual,Vector3(0,0.82,0),Vector3(0.55,0.55,0.55),Color("f1d8ac"))
		_: Shops.card(village,visual,word)
	return visual

static func furnish(village, center: Vector3, location: String, width: float, depth: float) -> void:
	var back := -depth/2.0+1.6
	if location in ["school","library"]:
		village.box(village,center+Vector3(0,2.1,back),Vector3(6,1.8,0.12),GREEN)
		Shops.label(village,village,"A B C · 1 2 3\nIch lerne Deutsch.",center+Vector3(0,2.1,back+0.07),0.012)
		village.asset("furniture/table",center+Vector3(-width/2+1.5,0,3.8),Vector3(2.2,1.0,1.3))
		village.asset("furniture/books",center+Vector3(-width/2+1.5,1.0,3.8),Vector3(0.75,0.35,0.6))
		var clock := Node3D.new(); village.add_child(clock); clock.position=center+Vector3(5,1.7,-depth/2+0.2)
		Shops.display(village,clock,"die Uhr")
		var map := Node3D.new(); village.add_child(map); map.position=center+Vector3(-5,1.7,-depth/2+0.2)
		village.box(map,Vector3.ZERO,Vector3(2.0,1.2,0.10),Color("86b9c9"))
		for at in [Vector3(-0.55,0.22,0.06),Vector3(-0.4,-0.23,0.06),Vector3(0.45,0.14,0.06),Vector3(0.6,-0.3,0.06)]: village.orb(map,at,Vector3(0.45,0.36,0.04),Color("88a96b"))
		Shops.label(village,map,"WELTKARTE",Vector3(0,-0.53,0.08),0.006)
	elif location == "railway_station":
		for x in [-11.5,11.5]: village.bench(center+Vector3(x,0,8.5))
		village.asset("furniture/table",center+Vector3(-13,0,back),Vector3(2.7,1.0,1.2))
		Shops.label(village,village,"FAHRKARTEN · INFORMATION",center+Vector3(-13,1.9,back+0.4),0.008)
		village.asset("food/bag",center+Vector3(-13,0,back+1.5),Vector3(0.65,0.9,0.65))
		var board := center+Vector3(-7,2.1,back)
		village.box(village,board,Vector3(3.6,1.1,0.12),GREEN)
		Shops.label(village,village,"ANKUNFT · ABFAHRT\nInformation am Schalter",board+Vector3(0,0,0.07),0.007)
	elif location == "restaurant":
		for x in [-8.0,0.0,8.0]:
			var at := center+Vector3(x,1.0,2.5)
			village.asset("food/plate",at+Vector3(-0.35,0,0),Vector3(0.5,0.1,0.5))
			village.asset("food/glass",at+Vector3(0.4,0,0),Vector3(0.23,0.35,0.23))
			village.asset("food/cooking-fork",at+Vector3(-0.75,0,0),Vector3(0.2,0.06,0.45))
		Shops.label(village,village,"SPEISEKARTE · GUTEN APPETIT",center+Vector3(0,3.0,back+0.3),0.009)
		var display := center+Vector3(width/2-1.6,0,3.8)
		village.asset("furniture/kitchenCabinet",display,Vector3(2.0,1.0,1.1))
		village.cylinder(village,display+Vector3(-0.42,1.1,0),0.35,0.16,Color("d79d61"))
		village.cylinder(village,display+Vector3(-0.42,1.20,0),0.29,0.045,Color("d79f50"))
		for i in 4: village.orb(village,display+Vector3(-0.42+cos(TAU*i/4)*0.17,1.24,sin(TAU*i/4)*0.17),Vector3(0.12,0.035,0.12),Color("c9504f"))
		Shops.pastry(village,village,"Sandwich",display+Vector3(0.48,1.0,0))
