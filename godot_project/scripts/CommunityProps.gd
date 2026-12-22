extends RefCounted

const Shops = preload("res://scripts/ShopProps.gd")
const Venues = preload("res://scripts/LearningVenueProps.gd")
const WOOD := Color("a76f43")
const CREAM := Color("f3e3b6")
const BLUE := Color("567c9a")
const CLOTHES := ["die Kleidung","die Hose","das Hemd","das T-Shirt","die Jacke","der Mantel","der Pullover","das Kleid","der Rock","der Schuh","die Socke","der Hut","die Mütze","der Schal","die Brille","die Schuhe"]
const EXTRA_COLORS := {"grau":Color("8c9696"),"braun":WOOD,"orange":Color("db8b47"),"rosa":Color("db97a6"),"lila":Color("9b87bd"),"hell":CREAM,"dunkel":Color("354540")}

static func garment(village, parent: Node3D, word: String, color: Color = BLUE) -> void:
	if word == "die Socke":
		village.box(parent,Vector3(0,0.55,-0.13),Vector3(0.23,0.66,0.25),color)
		village.orb(parent,Vector3(0,0.20,0.16),Vector3(0.25,0.22,0.6),color)
		village.box(parent,Vector3(0,0.88,-0.13),Vector3(0.25,0.1,0.27),CREAM)
		return
	if word in ["der Schuh","die Schuhe"]:
		for x in ([0.0] if word=="der Schuh" else [-0.24,0.24]):
			village.orb(parent,Vector3(x,0.23,0.1),Vector3(0.35,0.25,0.68),color)
			village.box(parent,Vector3(x,0.12,0.1),Vector3(0.34,0.08,0.62),CREAM)
		return
	if word in ["der Hut","die Mütze"]:
		village.cylinder(parent,Vector3(0,0.3,0),0.44 if word=="der Hut" else 0.34,0.12,color)
		village.orb(parent,Vector3(0,0.48,0),Vector3(0.62,0.44,0.62),color)
		return
	if word == "die Brille":
		village.asset("characters/aid-glasses",Vector3(0,0.3,0),Vector3(0.9,0.35,0.35),parent)
		return
	village.cylinder(parent,Vector3(0,0.6,0),0.035,1.15,WOOD)
	village.box(parent,Vector3(0,0.08,0),Vector3(0.7,0.13,0.55),WOOD)
	if word == "die Hose":
		for x in [-0.2,0.2]: village.box(parent,Vector3(x,0.64,0),Vector3(0.34,0.92,0.23),color)
		village.box(parent,Vector3(0,1.05,0),Vector3(0.76,0.26,0.24),color)
	elif word in ["das Kleid","der Rock"]:
		var mesh := MeshInstance3D.new()
		var skirt := CylinderMesh.new(); skirt.top_radius=0.25; skirt.bottom_radius=0.49; skirt.height=0.65; skirt.radial_segments=10
		mesh.mesh=skirt; mesh.material_override=village.material(color); parent.add_child(mesh); mesh.position=Vector3(0,0.72,0)
		if word=="das Kleid": village.box(parent,Vector3(0,1.18,0),Vector3(0.54,0.42,0.25),color)
	elif word == "der Schal":
		for x in [-0.15,0.15]: village.box(parent,Vector3(x,0.8,0),Vector3(0.22,0.7 if x<0 else 0.48,0.09),color)
		village.box(parent,Vector3(0,1.12,0),Vector3(0.55,0.18,0.12),color)
	else:
		var long := word in ["der Mantel","die Jacke","der Pullover"]
		village.box(parent,Vector3(0,0.95 if long else 1.05,0),Vector3(0.62,0.85 if word=="der Mantel" else 0.58,0.24),color)
		for side in [-1,1]:
			var sleeve = village.box(parent,Vector3(side*0.43,0.99 if long else 1.14,0),Vector3(0.28,0.55 if long else 0.3,0.23),color)
			sleeve.rotation.z = side*0.32
		if word in ["das Hemd","die Jacke","der Mantel"]:
			for i in 3: village.box(parent,Vector3(0,0.88+i*0.14,0.13),Vector3(0.045,0.045,0.025),CREAM)

static func clothing(village, parent: Node3D, word: String) -> Node3D:
	if Shops.SWATCHES.has(word): return Shops.display(village,parent,word)
	var visual := Node3D.new(); parent.add_child(visual)
	if word in CLOTHES:
		garment(village,visual,word)
	elif EXTRA_COLORS.has(word):
		garment(village,visual,"das T-Shirt",EXTRA_COLORS[word])
	elif word == "bunt":
		garment(village,visual,"das T-Shirt",Color("c9504f"))
		village.box(visual,Vector3(0,1.05,0.13),Vector3(0.6,0.12,0.025),Color("e9bd48"))
	else: Shops.card(village,visual,word)
	return visual

static func computer(village, root: Node3D) -> void:
	village.box(root,Vector3(0,0.1,0),Vector3(0.9,0.12,0.7),WOOD)
	village.box(root,Vector3(0,0.6,-0.2),Vector3(0.85,0.58,0.12),Color("34555c"))
	village.box(root,Vector3(0,0.6,-0.13),Vector3(0.7,0.43,0.025),Color("9dc3cc"))
	village.box(root,Vector3(0,0.26,-0.2),Vector3(0.11,0.18,0.1),Color("34555c"))
	village.box(root,Vector3(0,0.2,0.2),Vector3(0.72,0.06,0.24),CREAM)

static func telephone(village, root: Node3D, mobile: bool) -> void:
	village.box(root,Vector3(0,0.23,0),Vector3(0.46 if mobile else 0.78,0.2,0.76),Color("34555c"))
	village.box(root,Vector3(0,0.345,-0.18),Vector3(0.31,0.025,0.28),Color("9dc3cc"))
	if not mobile: village.box(root,Vector3(0,0.4,0.22),Vector3(0.72,0.19,0.18),Color("34555c"))
	for i in 3: village.box(root,Vector3(-0.15+0.15*i,0.345,0.04),Vector3(0.08,0.025,0.08),CREAM)

static func office(village, parent: Node3D, word: String) -> Node3D:
	var visual := Node3D.new(); parent.add_child(visual)
	match word:
		"das Telefon": telephone(village,visual,false)
		"das Handy": telephone(village,visual,true)
		"der Computer", "das Internet", "die E-Mail", "der Arbeitsplatz", "das Büro": computer(village,visual)
		"der Brief", "die Nachricht": Venues.paper(village,visual,word)
		_: Shops.card(village,visual,word)
	return visual

static func park(village, parent: Node3D, word: String) -> Node3D:
	var visual := Node3D.new(); parent.add_child(visual)
	match word:
		"der Fußball", "Fußball spielen":
			village.orb(visual,Vector3(0,0.42,0),Vector3(0.72,0.72,0.72),CREAM)
			for at in [Vector3(0,0.42,0.34),Vector3(0.32,0.48,0),Vector3(-0.28,0.35,0.08),Vector3(0,0.72,0.05)]: village.orb(visual,at,Vector3(0.18,0.15,0.10),Color("343c36"))
		"das Tennis":
			village.orb(visual,Vector3(0.2,0.25,0),Vector3(0.3,0.3,0.3),Color("c7d35d"))
			village.box(visual,Vector3(-0.25,0.33,0),Vector3(0.10,0.65,0.10),WOOD)
			village.orb(visual,Vector3(-0.25,0.84,0),Vector3(0.42,0.63,0.09),Color("d4e4d8"))
		"die Kamera", "das Foto", "fotografieren":
			village.box(visual,Vector3(0,0.41,0),Vector3(0.85,0.65,0.43),Color("34555c"))
			village.cylinder(visual,Vector3(0,0.4,0.3),0.20,0.24,Color("172f37")).rotation.x=PI/2
		"das Geschenk":
			village.box(visual,Vector3(0,0.36,0),Vector3(0.72,0.72,0.72),Color("ce765b"))
			village.box(visual,Vector3(0,0.37,0.365),Vector3(0.13,0.74,0.03),CREAM)
			village.box(visual,Vector3(0,0.73,0),Vector3(0.13,0.03,0.74),CREAM)
		"die Sonne": village.orb(visual,Vector3(0,0.7,0),Vector3(0.8,0.8,0.18),Color("f1c15f"))
		"die Temperatur":
			village.box(visual,Vector3(0,0.65,0),Vector3(0.33,1.15,0.14),CREAM)
			village.box(visual,Vector3(0,0.55,0.08),Vector3(0.05,0.72,0.025),Color("c9504f"))
			village.orb(visual,Vector3(0,0.17,0.09),Vector3(0.16,0.16,0.08),Color("c9504f"))
			for i in 5: village.box(visual,Vector3(0.10,0.28+i*0.16,0.08),Vector3(0.09,0.02,0.025),BLUE)
		"der Wind", "die Luft":
			village.cylinder(visual,Vector3(0,0.65,0),0.035,1.2,WOOD)
			village.box(visual,Vector3(0.38,1.15,0),Vector3(0.7,0.25,0.10),Color("ce765b"))
		"die Musik", "Musik hören": village.asset("furniture/radio",Vector3(0,0.2,0),Vector3(0.85,0.55,0.45),visual)
		"das Schwimmbad", "schwimmen":
			village.box(visual,Vector3(0,0.15,0),Vector3(1.25,0.3,1),CREAM)
			village.box(visual,Vector3(0,0.31,0),Vector3(1.10,0.025,0.85),BLUE)
		"die Wolke", "der Regen", "der Schnee", "das Wetter":
			for x in [-0.3,0,0.3]: village.orb(visual,Vector3(x,0.85,0),Vector3(0.48,0.37,0.2),CREAM)
			if word in ["der Regen","der Schnee"]:
				for x in [-0.25,0,0.25]: village.orb(visual,Vector3(x,0.4,0),Vector3(0.1,0.26 if word=="der Regen" else 0.1,0.1),BLUE if word=="der Regen" else CREAM)
		"lesen": village.asset("furniture/books",Vector3(0,0.2,0),Vector3(0.8,0.45,0.65),visual)
		"der Park", "der Spaziergang", "spazieren gehen", "wandern": village.asset("town/tree",Vector3.ZERO,Vector3(0.9,1.5,0.9),visual)
		_: Shops.card(village,visual,word)
	return visual

static func home(village, parent: Node3D, word: String) -> Node3D:
	if word in ["das Wasser","die Butter","die Kartoffel","das Salz","der Zucker","die Uhr"]: return Shops.display(village,parent,word)
	if word in CLOTHES: return clothing(village,parent,word)
	if word in ["das Telefon","das Handy"]: return office(village,parent,word)
	if word == "der Rucksack": return Venues.railway(village,parent,word)
	if word not in ["das Bild","die Wand","der Boden","die Decke","die Matratze","der Koffer","das Handtuch","die Seife","die Zahnbürste","die Zahnpasta","das Shampoo","die Hilfe","der Vorhang","der Wecker"]: return null
	var visual := Node3D.new(); parent.add_child(visual)
	match word:
		"das Bild":
			village.box(visual,Vector3(0,0.68,0),Vector3(0.93,0.68,0.1),WOOD)
			village.box(visual,Vector3(0,0.68,0.06),Vector3(0.78,0.54,0.02),Color("a8c9cd"))
			village.orb(visual,Vector3(0.2,0.78,0.08),Vector3(0.2,0.2,0.035),Color("e9bd48"))
		"die Wand": village.box(visual,Vector3(0,0.7,0),Vector3(1.0,1.4,0.18),Color("ead9b9"))
		"der Boden":
			for i in 3: village.box(visual,Vector3((i-1)*0.33,0.09,0),Vector3(0.31,0.18,0.9),WOOD)
		"die Decke", "die Matratze", "das Handtuch":
			village.box(visual,Vector3(0,0.18,0),Vector3(0.95,0.28,0.72),CREAM if word=="die Matratze" else BLUE)
			village.box(visual,Vector3(0,0.34,0.2),Vector3(0.95,0.08,0.28),Color("b8d5df"))
		"der Koffer":
			village.box(visual,Vector3(0,0.48,0),Vector3(0.83,0.86,0.42),WOOD)
			village.box(visual,Vector3(0,0.98,0),Vector3(0.35,0.1,0.1),Color("34555c"))
		"die Seife": village.orb(visual,Vector3(0,0.15,0),Vector3(0.5,0.22,0.35),Color("e8b6a4"))
		"die Zahnbürste":
			village.box(visual,Vector3(0,0.12,0),Vector3(0.7,0.09,0.08),BLUE)
			village.box(visual,Vector3(0.28,0.18,0),Vector3(0.22,0.08,0.13),CREAM)
		"die Zahnpasta", "das Shampoo":
			village.cylinder(visual,Vector3(0,0.4,0),0.18,0.65,BLUE)
			village.cylinder(visual,Vector3(0,0.77,0),0.11,0.09,CREAM)
			Shops.label(village,visual,word,Vector3(0,0.4,0.19),0.004)
		"der Vorhang":
			village.asset("furniture/wallWindow",Vector3.ZERO,Vector3(1.0,1.4,0.25),visual)
			for x in [-0.41,0.41]: village.box(visual,Vector3(x,0.7,0.18),Vector3(0.27,1.4,0.09),BLUE)
		"der Wecker":
			var clock = Shops.display(village,visual,"die Uhr")
			if is_instance_valid(clock):
				for x in [-0.25,0.25]: village.orb(visual,Vector3(x,1.17,0),Vector3(0.26,0.18,0.22),Color("e9bd48"))
		_: Shops.card(village,visual,word)
	return visual

static func furnish(village, center: Vector3, location: String, width: float, depth: float) -> void:
	var back := -depth/2.0+1.6
	if location=="clothing_shop":
		for i in 4:
			var at := center+Vector3((i-1.5)*5.5,0,back)
			var root := Node3D.new(); village.add_child(root); root.position=at
			garment(village,root,["das Kleid","das Hemd","die Hose","die Jacke"][i],[Color("c9504f"),CREAM,BLUE,Color("76a954")][i])
		var checkout := center+Vector3(width/2-1.6,0,4.0)
		village.asset("furniture/kitchenCabinet",checkout,Vector3(1.7,1.0,1.1))
		var register_root := Node3D.new(); village.add_child(register_root); register_root.position=checkout+Vector3(0,1.0,0)
		Shops.display(village,register_root,"die Kasse")
		Shops.label(village,village,"KLEIDUNG · KASSE",center+Vector3(0,3.0,back),0.009)
	elif location in ["workplace","town_hall"]:
		for x in [-7.0,0.0,7.0]:
			var at := center+Vector3(x,1.0,back+2)
			var root := Node3D.new(); village.add_child(root); root.position=at
			if location=="workplace": computer(village,root)
			else: Venues.paper(village,root,"Dokumente")
		Shops.label(village,village,"BÜRO · ARBEITSPLATZ" if location=="workplace" else "RATHAUS · BÜRGERBÜRO",center+Vector3(0,3.0,back),0.009)
	elif location=="park":
		for x in [-width/2+2,width/2-2]: village.flower_bed(center+Vector3(x,0,back+4),Vector3(2.4,0.3,1.3))
		Shops.label(village,village,"STADTPARK · SPAZIERWEG",center+Vector3(0,2.8,back),0.01)
