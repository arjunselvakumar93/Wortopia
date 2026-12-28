extends RefCounted

const Signs = preload("res://scripts/ShopProps.gd")
const WOOD := Color("a76f43")
const CREAM := Color("f3e3b6")
const BLUE := Color("457d9a")
const BODY_POINTS := {"der Körper":Vector2(50,53),"der Kopf":Vector2(50,14),"das Gesicht":Vector2(50,16),"das Haar":Vector2(50,7),"das Auge":Vector2(46,15),"das Ohr":Vector2(61,16),"die Nase":Vector2(50,18),"der Mund":Vector2(50,23),"der Zahn":Vector2(50,23),"der Hals":Vector2(50,30),"die Schulter":Vector2(66,37),"der Arm":Vector2(75,52),"die Hand":Vector2(82,66),"der Finger":Vector2(85,71),"der Bauch":Vector2(50,57),"der Rücken":Vector2(50,47),"das Bein":Vector2(60,79),"das Knie":Vector2(59,88),"der Fuß":Vector2(62,104),"das Herz":Vector2(54,44)}

static func poster(village, parent: Node3D, word: String, diagram: bool) -> void:
	village.box(parent,Vector3(0,0.07,0),Vector3(1.0,0.14,0.65),WOOD)
	village.box(parent,Vector3(0,0.55,0),Vector3(0.1,1.0,0.1),WOOD)
	village.box(parent,Vector3(0,1.17,0),Vector3(1.4,1.58,0.12),Color("315749"))
	if diagram:
		var point: Vector2 = BODY_POINTS[word]
		# A single small texture per diagram, avoiding multiple anatomy meshes.
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="115" viewBox="0 0 100 115"><rect width="100" height="115" fill="#f4edd5"/><g fill="#789b91" stroke="#789b91" stroke-width="10" stroke-linecap="round"><circle cx="50" cy="16" r="11" stroke="none"/><path d="M50 30 L50 65 M50 36 L74 55 L82 67 M50 36 L26 55 L18 67 M50 65 L38 87 L37 104 M50 65 L62 87 L63 104"/><rect x="39" y="33" width="22" height="32" rx="8" stroke="none"/></g><circle cx="%s" cy="%s" r="6" fill="#cf6550" stroke="#fff6dd" stroke-width="2"/></svg>' % [point.x,point.y]
		var image := Image.new()
		if image.load_svg_from_string(svg) == OK:
			var mesh := MeshInstance3D.new()
			var quad := QuadMesh.new(); quad.size = Vector2(0.95,1.08); mesh.mesh = quad
			var material := StandardMaterial3D.new(); material.albedo_texture = ImageTexture.create_from_image(image); material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mesh.material_override = material; mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(mesh); mesh.position = Vector3(0,1.35,0.071)
	Signs.label(village,parent,word,Vector3(0,0.54,0.08),0.006)

static func globe(village, root: Node3D) -> void:
	village.cylinder(root,Vector3(0,0.16,0),0.35,0.15,WOOD)
	village.cylinder(root,Vector3(0,0.42,0),0.055,0.42,WOOD)
	village.orb(root,Vector3(0,0.91,0),Vector3(0.85,0.85,0.85),BLUE)
	for at in [Vector3(-0.2,0.98,0.31),Vector3(0.18,1.12,0.24),Vector3(0.22,0.78,0.28),Vector3(-0.29,0.8,-0.23)]:
		village.orb(root,at,Vector3(0.25,0.22,0.09),Color("80aa64"))

static func machine(village, root: Node3D) -> void:
	village.box(root,Vector3(0,0.7,0),Vector3(0.85,1.4,0.6),BLUE)
	village.box(root,Vector3(0,1.03,0.31),Vector3(0.6,0.38,0.04),Color("315749"))
	village.box(root,Vector3(0,0.6,0.31),Vector3(0.35,0.06,0.03),Color("232f36"))

static func directory_model(village, root: Node3D, word: String) -> bool:
	if word not in ["die Polizei","das Rathaus","das Amt","die Bibliothek","die Kirche","die Stadtmitte","das Zentrum","der Platz","das Dorf","die Brücke","die Grenze","die Hauptstadt","die Werkstatt","die Reparatur","der Friseur","die Reiseagentur","die Auskunft","das Schild","der Verein","die Post","die Bank","die Apotheke","der Supermarkt"]:
		return false
	village.box(root,Vector3(0,0.08,0),Vector3(1.45,0.16,1.05),CREAM)
	match word:
		"die Brücke":
			village.box(root,Vector3(0,0.19,0),Vector3(0.6,0.09,1.0),BLUE)
			village.box(root,Vector3(0,0.52,0),Vector3(1.35,0.15,0.45),WOOD)
			for x in [-0.5,0.5]: village.box(root,Vector3(x,0.32,0),Vector3(0.17,0.48,0.45),WOOD)
		"die Grenze":
			for x in [-0.5,0,0.5]: village.box(root,Vector3(x,0.55,0),Vector3(0.08,0.9,0.08),WOOD)
			village.box(root,Vector3(0,0.73,0),Vector3(1.35,0.08,0.08),Color("c9504f"))
		"die Stadtmitte", "das Zentrum", "der Platz", "das Dorf", "die Hauptstadt":
			for x in [-0.46,0.46]:
				village.box(root,Vector3(x,0.48,-0.23),Vector3(0.48,0.62,0.48),Color("d4b28b"))
				village.asset("town/roof-gable",Vector3(x,0.78,-0.23),Vector3(0.55,0.28,0.55),root)
			village.cylinder(root,Vector3(0,0.23,0.23),0.23,0.14,BLUE)
		"die Post":
			village.box(root,Vector3(0,0.62,0),Vector3(0.8,0.8,0.55),Color("e8b848"))
			village.box(root,Vector3(0,0.89,0.29),Vector3(0.55,0.065,0.035),Color("354540"))
		"die Bank":
			for i in 3: village.cylinder(root,Vector3((i-1)*0.27,0.24+0.07*i,0),0.14,0.28+0.12*i,Color("d8b15b"))
		"die Apotheke":
			village.box(root,Vector3(0,0.5,0),Vector3(0.8,0.65,0.5),Color("e8e5da"))
			village.box(root,Vector3(0,0.55,0.26),Vector3(0.46,0.13,0.03),Color("c6574a"))
			village.box(root,Vector3(0,0.55,0.27),Vector3(0.13,0.46,0.03),Color("c6574a"))
		"der Supermarkt": village.asset("town/stall-green",Vector3(0,0.16,0),Vector3(1.2,0.8,0.8),root)
		"die Bibliothek": village.asset("furniture/bookcaseOpen",Vector3(0,0.16,0),Vector3(0.9,0.9,0.6),root)
		"die Kirche":
			village.box(root,Vector3(0,0.53,0),Vector3(0.7,0.75,0.65),Color("e3d3b9"))
			village.asset("town/roof-gable",Vector3(0,0.9,0),Vector3(0.85,0.35,0.8),root)
			village.box(root,Vector3(0,1.03,-0.24),Vector3(0.3,1.3,0.3),Color("b39472"))
			village.box(root,Vector3(0,1.76,-0.24),Vector3(0.30,0.07,0.07),WOOD)
			village.box(root,Vector3(0,1.8,-0.24),Vector3(0.07,0.30,0.07),WOOD)
		"das Schild", "die Auskunft":
			Signs.card(village,root,word)
			return true
		_:
			var color := BLUE if word == "die Polizei" else Color("ddc3a0")
			village.box(root,Vector3(0,0.57,0),Vector3(1.0,0.82,0.75),color)
			village.asset("town/roof-gable",Vector3(0,0.98,0),Vector3(1.15,0.35,0.85),root)
			village.box(root,Vector3(0,0.45,0.39),Vector3(0.25,0.55,0.05),WOOD)
			for x in [-0.32,0.32]: village.box(root,Vector3(x,0.63,0.39),Vector3(0.2,0.26,0.05),Color("87b8c5"))
	village.box(root,Vector3(0,0.30,0.56),Vector3(1.45,0.33,0.08),Color("315749"))
	Signs.label(village,root,word,Vector3(0,0.30,0.61),0.005)
	return true

static func display(village, root: Node3D, word: String, _location: String) -> Node3D:
	var visual := Node3D.new()
	root.add_child(visual)
	if BODY_POINTS.has(word):
		poster(village,visual,word,true)
		return visual
	match word:
		"die Welt": globe(village,visual)
		"der Automat": machine(village,visual)
		"das Medikament", "die Tablette":
			village.box(visual,Vector3(0,0.16,0),Vector3(0.83,0.3,0.55),CREAM)
			for i in 3: village.orb(visual,Vector3((i-1)*0.23,0.35,0),Vector3(0.18,0.08,0.25),Color("fff9e4"))
			Signs.label(village,visual,word,Vector3(0,0.16,0.29),0.004)
		"das Rezept":
			village.box(visual,Vector3(0,0.45,0),Vector3(0.75,0.85,0.05),CREAM)
			for i in 4: village.box(visual,Vector3(0,0.2+i*0.13,0.035),Vector3(0.48,0.025,0.02),BLUE)
			Signs.label(village,visual,"Rezept",Vector3(0,0.76,0.04),0.005)
		_:
			if not directory_model(village,visual,word): Signs.card(village,visual,word)
	return visual

static func furnish(village, center: Vector3, location: String, width: float, depth: float) -> void:
	var side := width/2.0-1.6
	var back := -depth/2.0+1.6
	var workstation := center+Vector3(-side,0,3.8)
	village.asset("furniture/table",workstation,Vector3(2.2,1.0,1.4))
	village.asset("furniture/televisionModern",workstation+Vector3(0,1.0,-0.15),Vector3(0.78,0.58,0.35))
	var phone := workstation+Vector3(0.74,1.0,0.28)
	village.box(village,phone+Vector3(0,0.08,0),Vector3(0.48,0.16,0.43),BLUE)
	village.box(village,phone+Vector3(0,0.21,0.12),Vector3(0.49,0.12,0.12),Color("315749"))
	for i in 3: village.box(village,phone+Vector3(-0.15+i*0.15,0.17,-0.09),Vector3(0.08,0.015,0.08),CREAM)
	village.asset("furniture/chairCushion",workstation+Vector3(0,0,-1.2),Vector3(0.9,1.1,0.9))
	village.asset("furniture/sideTableDrawers",workstation+Vector3(0,0,1.6),Vector3(0.9,1.1,0.9))
	var title: String = {"police_station":"POLIZEI · AUSKUNFT","post_office":"POST · ANNAHME","hospital":"PRAXIS · EMPFANG"}[location]
	Signs.label(village,village,title,workstation+Vector3(0,2.1,0),0.008)
	for i in 3:
		var at := center+Vector3(side,0,-3.6+i*2.7)
		village.asset("furniture/chairCushion",at,Vector3(0.85,1.1,0.85),village,-PI/2)
	if location == "post_office":
		for i in 3:
			var at := center+Vector3(-6+i*6,0,back)
			village.asset("furniture/bookcaseOpen",at,Vector3(3.0,2.4,0.9))
			for x in [-0.8,0.0,0.8]:
				village.box(village,at+Vector3(x,0.85,0.2),Vector3(0.6,0.48,0.5),Color("c7a075"))
				village.box(village,at+Vector3(x,0.85,0.46),Vector3(0.3,0.15,0.025),CREAM)
		Signs.label(village,village,"BRIEFE · PAKETE",center+Vector3(0,2.75,back+0.55),0.009)
		var scale := workstation+Vector3(-0.65,1.0,0)
		village.box(village,scale+Vector3(0,0.08,0),Vector3(0.52,0.16,0.48),BLUE)
		village.box(village,scale+Vector3(0,0.2,0),Vector3(0.52,0.05,0.48),CREAM)
		village.box(village,scale+Vector3(0,0.14,0.25),Vector3(0.28,0.07,0.025),Color("315749"))
		for i in 3: village.box(village,scale+Vector3(-0.15+i*0.13,0.26+i*0.02,0),Vector3(0.28,0.025,0.20),CREAM)
	elif location == "police_station":
		village.asset("furniture/bookcaseClosed",center+Vector3(side,0,back),Vector3(2.0,2.5,0.8))
		village.asset("furniture/bookcaseOpen",center+Vector3(0,0,back),Vector3(3.5,2.5,0.8))
		village.asset("food/bag",center+Vector3(0.7,0.85,back+0.25),Vector3(0.65,0.8,0.5))
		Signs.label(village,village,"FUNDBÜRO",center+Vector3(0,2.75,back+0.55),0.009)
		var map := Node3D.new(); village.add_child(map); map.position = center+Vector3(-5,0,back)
		Signs.card(village,map,"STADTPLAN")
		village.box(map,Vector3(0,1.95,0),Vector3(1.45,1.1,0.08),Color("b8d2a3"))
		for x in [-0.45,0.45]: village.box(map,Vector3(x,1.95,0.06),Vector3(0.1,1.05,0.025),CREAM)
		village.box(map,Vector3(0,1.95,0.07),Vector3(1.4,0.12,0.025),CREAM)
	else:
		village.asset("furniture/bookcaseClosed",center+Vector3(side,0,back),Vector3(1.5,2.3,0.8))
		var aid := center+Vector3(side,1.1,back+0.45)
		village.box(village,aid,Vector3(0.6,0.45,0.4),CREAM)
		village.box(village,aid+Vector3(0,0,0.21),Vector3(0.26,0.08,0.03),Color("c5534a"))
		village.box(village,aid+Vector3(0,0,0.22),Vector3(0.08,0.26,0.03),Color("c5534a"))
		var medical := workstation+Vector3(-0.65,1.0,0.2)
		village.box(village,medical+Vector3(0,0.06,0),Vector3(0.47,0.12,0.1),CREAM)
		village.box(village,medical+Vector3(-0.15,0.13,0),Vector3(0.10,0.025,0.045),BLUE)
		var ring := MeshInstance3D.new(); var tube := TorusMesh.new()
		tube.inner_radius=0.11; tube.outer_radius=0.16; tube.rings=12; tube.ring_segments=6
		ring.mesh=tube; ring.material_override=village.material(Color("34555c")); village.add_child(ring); ring.position=medical+Vector3(0,0.06,-0.25)
	var clock := Node3D.new(); village.add_child(clock); clock.position=center+Vector3(side-1.0,1.7,-depth/2+0.2)
	Signs.display(village,clock,"die Uhr")
