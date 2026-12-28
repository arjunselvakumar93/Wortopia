extends RefCounted

const FOOD_MODELS := {
	"das Brot":"food/bread", "der Kuchen":"food/cake", "das Croissant":"food/croissant",
	"der Apfel":"food/apple", "die Banane":"food/banana", "die Orange":"food/orange",
	"die Tomate":"food/tomato", "die Zwiebel":"food/onion", "die Milch":"food/carton",
	"der Käse":"food/cheese", "das Ei":"food/egg", "das Fleisch":"food/meat-raw",
	"der Fisch":"food/fish", "der Kaffee":"food/cup-coffee", "der Tee":"food/cup-tea",
	"die Flasche":"food/bottle-oil", "die Tasse":"food/cup", "der Teller":"food/plate",
	"das Messer":"food/cooking-knife", "die Gabel":"food/cooking-fork", "der Löffel":"food/cooking-spoon"
}
const WOOD := Color("a76f43")
const CREAM := Color("f3e3b6")
const METAL := Color("617976")
const SWATCHES := {"rot":Color("c9504f"),"blau":Color("457dbd"),"grün":Color("5b9b55"),"gelb":Color("e9bd48"),"weiß":Color("f6f1dc"),"schwarz":Color("333a38")}
const NUMBERS := {"eins":1,"zwei":2,"drei":3,"vier":4,"fünf":5}

static func label(_village, parent: Node3D, value: String, at: Vector3, size: float = 0.008) -> void:
	var sign := Label3D.new()
	parent.add_child(sign)
	sign.position = at
	sign.text = value
	sign.font_size = 48
	sign.pixel_size = size
	sign.modulate = Color("fff3d4")
	sign.outline_size = 8

static func card(village, root: Node3D, value: String) -> void:
	village.box(root,Vector3(0,0.07,0),Vector3(1.0,0.14,0.65),WOOD)
	village.box(root,Vector3(0,0.64,0),Vector3(0.10,1.05,0.10),WOOD)
	village.box(root,Vector3(0,1.04,0),Vector3(1.45,0.66,0.14),Color("315749"))
	label(village,root,value,Vector3(0,1.04,0.09),0.006)

static func display(village, root: Node3D, word: String) -> Node3D:
	var visual := Node3D.new()
	root.add_child(visual)
	if SWATCHES.has(word):
		card(village,visual,word)
		village.box(visual,Vector3(0,0.22,0.3),Vector3(0.75,0.24,0.44),SWATCHES[word])
		return visual
	if NUMBERS.has(word):
		card(village,visual,word)
		for i in NUMBERS[word]:
			village.orb(visual,Vector3((i%3-1)*0.25,0.25,0.26+floori(float(i)/3)*0.26),Vector3(0.21,0.21,0.21),Color("c75342"))
		return visual
	if FOOD_MODELS.has(word):
		village.asset(FOOD_MODELS[word],Vector3(0,0.28,0),Vector3(0.85,0.65,0.7),visual)
		village.box(visual,Vector3(0,0.14,0),Vector3(1.1,0.28,0.9),CREAM)
		return visual
	match word:
		"das Brötchen":
			village.orb(visual,Vector3(0,0.45,0),Vector3(0.95,0.6,0.65),Color("d19a50"))
			village.box(visual,Vector3(0,0.72,0),Vector3(0.48,0.025,0.055),Color("f9dda0"))
		"die Brezel":
			for x in [-0.23,0.23]:
				var ring := MeshInstance3D.new()
				var mesh := TorusMesh.new()
				mesh.inner_radius = 0.12; mesh.outer_radius = 0.25
				mesh.rings = 12; mesh.ring_segments = 8
				ring.mesh = mesh; ring.material_override = village.material(Color("b27136"))
				visual.add_child(ring); ring.position = Vector3(x,0.35,0)
			village.orb(visual,Vector3(0,0.33,0.29),Vector3(0.76,0.16,0.23),Color("b27136"))
		"die Butter":
			village.box(visual,Vector3(0,0.28,0),Vector3(0.8,0.32,0.45),Color("f3d366"))
			village.box(visual,Vector3(0,0.45,0),Vector3(0.82,0.03,0.48),CREAM)
			label(village,visual,"BUTTER",Vector3(0,0.34,0.24),0.004)
		"das Mehl", "der Zucker", "das Salz":
			village.box(visual,Vector3(0,0.48,0),Vector3(0.62,0.9,0.38),CREAM)
			village.box(visual,Vector3(0,0.83,0),Vector3(0.66,0.1,0.4),WOOD)
			label(village,visual,word.get_slice(" ",1).to_upper(),Vector3(0,0.52,0.2),0.005)
		"die Kartoffel":
			for x in [-0.23,0.25]: village.orb(visual,Vector3(x,0.31,0),Vector3(0.55,0.38,0.48),Color("b68b53"))
		"der Salat", "das Gemüse", "das Obst":
			village.asset("food/bowl",Vector3.ZERO,Vector3(0.9,0.32,0.8),visual)
			if word == "der Salat":
				for x in [-0.23,0,0.23]: village.orb(visual,Vector3(x,0.36,0),Vector3(0.45,0.25,0.5),Color("76a954"))
			else:
				var files := ["food/carrot","food/onion","food/tomato"] if word == "das Gemüse" else ["food/apple","food/banana","food/orange"]
				for i in files.size(): village.asset(files[i],Vector3((i-1)*0.3,0.28,0),Vector3(0.35,0.35,0.35),visual)
		"das Wasser", "der Saft":
			var color := Color("78a9cc") if word == "das Wasser" else Color("ec9c42")
			village.cylinder(visual,Vector3(0,0.48,0),0.24,0.85,color)
			village.cylinder(visual,Vector3(0,0.97,0),0.12,0.15,CREAM)
			label(village,visual,word.get_slice(" ",1),Vector3(0,0.5,0.25),0.004)
		"der Ofen": village.asset("furniture/kitchenStove",Vector3.ZERO,Vector3(1.1,1.3,0.9),visual)
		"die Kasse":
			village.box(visual,Vector3(0,0.3,0),Vector3(0.95,0.55,0.75),METAL)
			village.box(visual,Vector3(0,0.85,-0.2),Vector3(0.7,0.42,0.12),Color("274a47"))
			for i in 4: village.box(visual,Vector3(-0.3+i*0.2,0.6,0.18),Vector3(0.13,0.035,0.18),CREAM)
		"der Korb", "der Einkaufswagen":
			var cart := word == "der Einkaufswagen"
			var y := 0.55 if cart else 0.2
			village.box(visual,Vector3(0,y,0),Vector3(0.85,0.12,0.6),METAL if cart else WOOD)
			for side in [-1,1]:
				village.box(visual,Vector3(side*0.42,y+0.2,0),Vector3(0.08,0.4,0.6),METAL if cart else WOOD)
				village.box(visual,Vector3(0,y+0.2,side*0.3),Vector3(0.85,0.4,0.06),METAL if cart else WOOD)
				if cart:
					for z in [-0.24,0.24]: village.orb(visual,Vector3(side*0.35,0.15,z),Vector3(0.18,0.3,0.3),Color("343c36"))
			village.box(visual,Vector3(0,y+0.55,-0.26),Vector3(0.8,0.08,0.08),WOOD)
		"die Uhr":
			village.cylinder(visual,Vector3(0,0.72,0),0.47,0.12,CREAM).rotation.x = PI/2
			village.box(visual,Vector3(0,0.87,0.07),Vector3(0.045,0.3,0.03),METAL)
			village.box(visual,Vector3(0.11,0.72,0.07),Vector3(0.22,0.045,0.03),METAL)
		"die Rechnung", "der Preis", "das Angebot", "billig", "teuer", "kaufen", "bezahlen", "der Supermarkt", "der Bäcker", "das Geld", "der Euro", "der Cent", "der Liter", "das Kilo":
			card(village,visual,word)
		_:
			visual.queue_free()
			return null
	return visual

static func pastry(village, parent: Node3D, product: String, at: Vector3) -> void:
	var root := Node3D.new(); parent.add_child(root); root.position=at
	match product:
		"Torte":
			for i in 3: village.cylinder(root,Vector3(0,0.07+i*0.14,0),0.29,0.14,Color("e9bc85") if i==1 else Color("f5e1c4"))
			for x in [-0.16,0,0.16]: village.orb(root,Vector3(x,0.46,0),Vector3(0.13,0.12,0.13),Color("c9504f"))
		"Apfelkuchen":
			village.cylinder(root,Vector3(0,0.11,0),0.32,0.22,Color("ba8250"))
			for i in 5:
				var angle := TAU*i/5.0
				village.orb(root,Vector3(cos(angle)*0.17,0.24,sin(angle)*0.17),Vector3(0.21,0.08,0.12),Color("e4b85d"))
		"Berliner":
			village.orb(root,Vector3(0,0.20,0),Vector3(0.63,0.40,0.60),Color("be844c"))
			for x in [-0.12,0,0.12]: village.orb(root,Vector3(x,0.39,0),Vector3(0.07,0.025,0.06),CREAM)
			village.orb(root,Vector3(0,0.21,0.29),Vector3(0.10,0.10,0.035),Color("b94b51"))
		"Zimtschnecke":
			village.cylinder(root,Vector3(0,0.13,0),0.28,0.25,Color("cf9b58"))
			for radius in [0.09,0.19]:
				var ring := MeshInstance3D.new(); var mesh := TorusMesh.new()
				mesh.inner_radius=radius-0.025; mesh.outer_radius=radius+0.025; mesh.rings=12; mesh.ring_segments=6
				ring.mesh=mesh; ring.material_override=village.material(Color("8d582e")); root.add_child(ring); ring.position=Vector3(0,0.265,0)
		"Sandwich":
			for i in 4:
				village.box(root,Vector3(0,0.07+i*0.09,0),Vector3(0.57,0.09,0.45),[Color("deb781"),Color("78aa53"),Color("f2ce75"),Color("deb781")][i])
		"Marmelade":
			village.cylinder(root,Vector3(0,0.19,0),0.18,0.38,Color("b94b51"))
			village.cylinder(root,Vector3(0,0.40,0),0.19,0.06,CREAM)

static func furnish(village, center: Vector3, market: bool) -> void:
	var back := -11.2 if market else -8.5
	var labels := ["OBST","GEMÜSE","MILCH","GETRÄNKE","BROT"] if market else ["BROT & BRÖTCHEN","GEBÄCK","KAFFEE"]
	var files := ["food/apple","food/carrot","food/carton","food/bottle-oil","food/bread"] if market else ["food/bread","food/croissant","food/cup-coffee"]
	for i in labels.size():
		var at := center+Vector3((i-(labels.size()-1)/2.0)*5.5,0,back)
		village.asset("furniture/bookcaseOpen",at,Vector3(3.6,2.4,1.0))
		village.box(village,at+Vector3(0,2.65,0.45),Vector3(3.6,0.48,0.12),Color("315749"))
		label(village,village,labels[i],at+Vector3(0,2.65,0.55),0.009)
		for x in [-1.0,0.0,1.0]: village.asset(files[i],at+Vector3(x,0.75,0.3),Vector3(0.7,0.55,0.65))
	if not market:
		village.asset("furniture/kitchenCabinet",center+Vector3(12,0,back),Vector3(2.2,0.9,1.1))
		village.asset("furniture/kitchenCoffeeMachine",center+Vector3(12,0.9,back),Vector3(0.9,0.7,0.8))
		village.asset("furniture/kitchenStove",center+Vector3(-12,0,back),Vector3(1.6,1.7,1.1))
		var counter := center+Vector3(13.5,0,-3)
		village.asset("furniture/kitchenCabinet",counter,Vector3(2.0,1.0,5.0))
		var glass = village.box(village,counter+Vector3(-1.0,1.33,0),Vector3(0.06,0.66,5.0),Color("b8d7dc"))
		var glass_material := StandardMaterial3D.new()
		glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glass_material.albedo_color = Color(0.66,0.86,0.88,0.25)
		glass.material_override = glass_material
		glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		label(village,village,"Torte · Keks · Baguette",counter+Vector3(-1.0,1.6,0),0.007)
		village.asset("food/cake",counter+Vector3(0,1.0,-1.4),Vector3(0.9,0.55,0.9))
		village.asset("food/loaf",counter+Vector3(0,1.0,1.3),Vector3(0.5,0.4,1.4))
		for i in 3: village.cylinder(village,counter+Vector3((i-1)*0.35,1.05,0),0.16,0.1,Color("bf8950"))
		var pastry_counter := center+Vector3(-13.5,0,-3)
		village.asset("furniture/kitchenCabinet",pastry_counter,Vector3(2,1.0,5.0))
		var products := ["Torte","Apfelkuchen","Berliner","Zimtschnecke","Sandwich","Marmelade"]
		for i in products.size():
			var at := pastry_counter+Vector3((i%2-0.5)*0.8,1.0,(floori(float(i)/2)-1)*1.25)
			pastry(village,village,products[i],at)
		# One menu faces the aisle. Its two lines mirror the back and front rows.
		var menu := Node3D.new()
		village.add_child(menu)
		menu.position = pastry_counter + Vector3(-0.94,1.83,0)
		menu.rotation.y = PI / 2.0
		village.box(menu,Vector3.ZERO,Vector3(4.85,0.83,0.08),Color("315749"))
		for row in 2:
			var names = [products[4+row],products[2+row],products[row]]
			label(village,menu,"  ·  ".join(names),Vector3(0,0.17-row*0.34,0.055),0.0042)
	else:
		var shelf := center+Vector3(14,0,back)
		village.asset("furniture/bookcaseOpen",shelf,Vector3(2.4,2.4,1.0))
		label(village,village,"VORRAT",shelf+Vector3(0,2.6,0.55),0.008)
		for i in 3:
			var at := shelf+Vector3((i-1)*0.65,0.7,0.3)
			village.box(village,at+Vector3(0,0.23,0),Vector3(0.42,0.46,0.33),CREAM)
			label(village,village,["REIS","NUDELN","JOGHURT"][i],at+Vector3(0,0.23,0.18),0.0035)
		var produce := center+Vector3(-11,1.52,back+0.3)
		for i in 3:
			var at := produce+Vector3((i-1)*0.45,0.16,0)
			village.orb(village,at,Vector3(0.34,0.36,0.34),Color("c9504f"))
			village.box(village,at+Vector3(0,0.18,0),Vector3(0.16,0.05,0.16),Color("5b9b55"))
		var cucumber := center+Vector3(-5.5,1.66,back+0.3)
		village.cylinder(village,cucumber,0.13,0.7,Color("5b984d")).rotation.z=PI/2
		for i in 2: village.asset("food/bottle-oil",shelf+Vector3(-0.4+i*0.8,1.52,0.3),Vector3(0.4,0.6,0.4))
