extends RefCounted

const ShopProps = preload("res://scripts/ShopProps.gd")
const PublicServiceProps = preload("res://scripts/PublicServiceProps.gd")
const LearningVenueProps = preload("res://scripts/LearningVenueProps.gd")
const CommunityProps = preload("res://scripts/CommunityProps.gd")

var game: Node3D
var village: Node3D
var serial := 0

const APARTMENT := Vector3(140,0,0)
const BAKERY := Vector3(188,0,0)
const SUPERMARKET := Vector3(232,0,0)
const STATION := Vector3(276,0,0)

const TOWN_INTERIORS = {
	"school":{"title":"DEUTSCHSCHULE · JOHN DURAIRAJ","center":Vector3(324,0,0),"entry":Vector3(20,0,-10),"count":35,"topics":["education"]},
	"hospital":{"title":"KRANKENHAUS · DOKTOR ANGEL","center":Vector3(370,0,0),"entry":Vector3(-20,0,-10),"count":35,"topics":["health"]},
	"restaurant":{"title":"RAAYANS RESTAURANT","center":Vector3(416,0,0),"entry":Vector3(25,0,8),"count":40,"topics":["food"]},
	"library":{"title":"BIBLIOTHEK · LESEN UND LEIHEN","center":Vector3(462,0,0),"entry":Vector3(-30,0,8),"count":25,"topics":["education","technology"]},
	"post_office":{"title":"POST · DAVID","center":Vector3(508,0,0),"entry":Vector3(28,0,-2),"count":25,"topics":["public","connectors"]},
	"town_hall":{"title":"RATHAUS · MICHEAL","center":Vector3(554,0,0),"entry":Vector3(-28,0,-2),"count":25,"topics":["public","personal"]},
	"clothing_shop":{"title":"KLEIDUNG · GRÖSSEN UND FARBEN","center":Vector3(600,0,0),"entry":Vector3(22,0,14),"count":40,"topics":["clothes","adjectives"]},
	"workplace":{"title":"ARBEITSPLATZ · BÜRO","center":Vector3(646,0,0),"entry":Vector3(-22,0,14),"count":35,"topics":["work","technology"]},
	"police_station":{"title":"POLIZEI · ALEX","center":Vector3(692,0,0),"entry":Vector3(12,0,-14),"count":20,"topics":["public","travel"]},
	"park":{"title":"STADTPARK · STRASSEN UND NATUR","center":Vector3(738,0,0),"entry":Vector3(-12,0,-14),"count":40,"topics":["hobbies","weather","travel"]},
}

var town_words: Dictionary = {}

const APARTMENT_GROUPS = {
	"apartment_living": ["das Sofa","der Tisch","der Stuhl","der Fernseher","der Teppich","die Lampe","das Fenster","die Tür","der Vorhang","das Regal","das Bücherregal","das Buch","die Uhr","das Bild","die Pflanze","das Telefon","die Wand","der Boden","das Radio","die Zeitung"],
	"apartment_bedroom": ["das Bett","das Kissen","die Decke","die Matratze","der Schrank","der Spiegel","der Wecker","die Lampe","der Nachttisch","die Kleidung","die Hose","das Hemd","die Jacke","der Pullover","die Schuhe","der Koffer","der Rucksack","das Buch","das Handy","die Tür"],
	"apartment_kitchen": ["der Kühlschrank","der Herd","der Backofen","die Spüle","der Schrank","der Teller","die Tasse","das Glas","das Messer","die Gabel","der Löffel","der Topf","die Pfanne","die Flasche","das Wasser","die Milch","das Brot","das Ei","der Käse","die Butter","der Apfel","die Banane","die Kartoffel","die Tomate","das Salz","der Zucker","der Kaffee","der Tee","der Tisch","der Stuhl","die Lampe","das Fenster","die Tür","der Boden","die Wand"],
	"apartment_bathroom": ["die Dusche","die Badewanne","die Toilette","das Waschbecken","der Spiegel","das Handtuch","die Seife","die Zahnbürste","die Zahnpasta","das Shampoo","die Waschmaschine","das Wasser","die Tür","das Fenster","die Wand","der Boden","die Lampe","die Uhr","das Radio","die Hilfe"],
}

const BAKERY_WORDS = ["das Brot","das Brötchen","die Brezel","der Kuchen","das Croissant","die Butter","das Mehl","der Zucker","das Salz","das Ei","die Milch","der Kaffee","der Tee","die Tasse","der Teller","das Messer","die Gabel","der Löffel","der Korb","der Ofen","die Kasse","der Preis","die Rechnung","der Tisch","der Stuhl","die Tür","das Fenster","die Uhr","der Bäcker","kaufen"]
const SUPERMARKET_WORDS = ["der Supermarkt","der Einkaufswagen","der Korb","die Kasse","der Preis","das Geld","der Euro","der Cent","die Rechnung","das Angebot","billig","teuer","kaufen","bezahlen","das Brot","das Brötchen","der Apfel","die Banane","die Orange","die Kartoffel","die Tomate","die Zwiebel","der Salat","das Gemüse","das Obst","das Wasser","die Milch","der Saft","der Kaffee","der Tee","der Käse","die Butter","das Ei","das Fleisch","der Fisch","das Salz","der Zucker","das Mehl","die Flasche","die Tasse","der Teller","das Messer","die Gabel","der Löffel","rot","blau","grün","gelb","weiß","schwarz","eins","zwei","drei","vier","fünf","der Liter","das Kilo","die Tür","das Fenster","die Uhr"]
const STATION_WORDS = ["der Bahnhof","der Zug","das Gleis","die Fahrkarte","der Fahrplan","die Uhr","der Koffer","der Rucksack","der Automat","die Abfahrt","die Ankunft","die Verspätung","die Information","der Eingang","der Ausgang","die Reise","fahren","ankommen","abfahren","warten","die Minute","die Stunde","heute","morgen","eins","zwei","drei","der Bus","das Taxi","die Straße"]

var area_offsets: Dictionary = {}
var area_words: Dictionary = {}
var built_areas: Dictionary = {}
var location_counts: Dictionary = {}
var decorated_legacy_areas: Dictionary = {}

func build(owner: Node3D, world: Node3D) -> void:
	game = owner
	village = world
	# Calculate stable object IDs in the original construction order, even when
	# a player visits the rooms in a different order. No game mesh is loaded here.
	var offset := 0
	area_words["apartment_learning"] = APARTMENT_GROUPS
	area_words["bakery_learning"] = {"bakery":BAKERY_WORDS}
	area_words["supermarket"] = {"supermarket":SUPERMARKET_WORDS}
	area_words["railway_learning"] = {"railway_station":STATION_WORDS}
	for location_id in TOWN_INTERIORS:
		var config: Dictionary = TOWN_INTERIORS[location_id]
		town_words[location_id] = topic_words(config.topics,int(config.count))
		area_words[location_id] = {location_id:town_words[location_id]}
	for area in area_words:
		area_offsets[area] = offset
		for location in area_words[area]:
			var ids: Dictionary = {}
			for word in area_words[area][location]:
				var entry = game.curriculum.find_vocabulary(str(word))
				if not entry.is_empty():
					offset += 1
					ids[entry.id] = true
			location_counts[location] = ids.size()
	game.add_target("apartment_learning","Explore all four apartment rooms",Vector3(66,0,-4.0))
	game.add_target("bakery_learning","Enter the expanded bakery",Vector3(96,0,-4.0))
	game.add_target("supermarket_learning","Enter Regina's supermarket",Vector3(-23,0,3.0))
	game.add_target("station_learning","Explore the railway station",Vector3(0,0,23.0))
	for location_id in TOWN_INTERIORS:
		var config: Dictionary = TOWN_INTERIORS[location_id]
		var entry: Vector3 = config.entry
		village.sign_text(str(config.title).get_slice(" · ",0),entry+Vector3(0,3.2,0),8.0)
		village.box(village,entry+Vector3(0,0.08,0),Vector3(4.5,0.16,3.0),Color("d8c29d"))
		game.add_target("enter_location:"+location_id,"Enter "+location_id.replace("_"," ").capitalize(),entry)
	if not OS.has_feature("web"):
		for area in area_words:
			await ensure_area(area)

func needs_area(area: String) -> bool:
	return area_words.has(area) and not built_areas.has(area)

func decorate_legacy_area(area: String) -> void:
	if area not in ["home","bakery"] or decorated_legacy_areas.has(area): return
	decorated_legacy_areas[area] = true
	if area == "home":
		village.asset("food/cup",Vector3(68.55,1.1,0.28),Vector3(0.23,0.26,0.23))
		village.asset("food/plate",Vector3(67.5,1.1,0.25),Vector3(0.45,0.09,0.45))
	else:
		var at := Vector3(100.6,0,0.4)
		village.asset("furniture/kitchenCabinet",at,Vector3(1.3,1.0,1.2))
		village.asset("food/cake",at+Vector3(0,1.0,0),Vector3(0.65,0.45,0.65))
		ShopProps.label(village,village,"KUCHEN",at+Vector3(0,1.7,0.6),0.006)

func ensure_area(area: String) -> void:
	if not needs_area(area): return
	serial = area_offsets[area]
	match area:
		"apartment_learning": await build_apartment()
		"bakery_learning": await build_bakery()
		"supermarket": await build_supermarket()
		"railway_learning": await build_railway()
		_: await build_town_interior(area)
	built_areas[area] = true
	print("AREA_READY ",area," objects=",game.vocabulary_objects.size())

func build_apartment() -> void:
	build_room_shell(APARTMENT,Vector3(39,0.3,25),"LEOS WOHNUNG · 95 ENTDECKUNGEN")
	var group_index = 0
	for location in APARTMENT_GROUPS:
		var center = APARTMENT + [Vector3(-10,0,-6),Vector3(10,0,-6),Vector3(-10,0,6),Vector3(10,0,6)][group_index]
		village.sign_text(location.replace("apartment_","").to_upper(),center+Vector3(0,3,-4.8),8)
		# Seven rows extended beyond the kitchen floor. Keep discovery order intact.
		if location == "apartment_kitchen":
			await place_grid(APARTMENT_GROUPS[location],center,location,7,2.5)
		else:
			await place_grid(APARTMENT_GROUPS[location],center,location,5,2.9)
		if OS.has_feature("web"): await game.get_tree().process_frame
		group_index += 1
	game.add_target("exit_apartment_learning","Return to Lindenhof",APARTMENT+Vector3(0,0,11))
	exit_marker(APARTMENT,11)
	game.add_target("mission_apartment","John's object hunt · Wo ist die Lampe?",APARTMENT+Vector3(0,0,6))

func build_bakery() -> void:
	build_room_shell(BAKERY,Vector3(31,0.3,19),"JOSEPHS BACKSTUBE · BAKERY BOSS")
	ShopProps.furnish(village,BAKERY,false)
	await place_grid(BAKERY_WORDS,BAKERY,"bakery",6,3.0)
	if OS.has_feature("web"): await game.get_tree().process_frame
	game.add_target("exit_bakery_learning","Return to the square",BAKERY+Vector3(0,0,8))
	exit_marker(BAKERY,8)
	game.add_target("mission_bakery","Bakery Boss · collect Joseph's order",BAKERY+Vector3(0,0,5))

func build_supermarket() -> void:
	build_room_shell(SUPERMARKET,Vector3(39,0.3,25),"REGINAS MARKT · 60 ENTDECKUNGEN")
	ShopProps.furnish(village,SUPERMARKET,true)
	village.box(village,SUPERMARKET+Vector3(-7.3,0.55,9),Vector3(2.4,1.1,1.15),Color("8b6044"),true)
	village.box(village,SUPERMARKET+Vector3(-7.3,1.14,9),Vector3(2.55,0.14,1.25),Color("f4e3ba"))
	village.sign_text("KASSE · CHECKOUT",SUPERMARKET+Vector3(-7.3,1.9,9.7),2.6,village)
	await place_grid(SUPERMARKET_WORDS,SUPERMARKET,"supermarket",10,3.1)
	if OS.has_feature("web"): await game.get_tree().process_frame
	game.add_target("exit_supermarket","Return to the square",SUPERMARKET+Vector3(0,0,11))
	exit_marker(SUPERMARKET,11)
	game.add_target("mission_supermarket","Regina's shopping list",SUPERMARKET+Vector3(0,0,7))

func build_railway() -> void:
	build_room_shell(STATION,Vector3(35,0.3,21),"BAHNHOF · GLEIS UND FAHRPLAN")
	LearningVenueProps.furnish(village,STATION,"railway_station",35,21)
	await place_grid(STATION_WORDS,STATION,"railway_station",6,3.1)
	for platform in range(1,4):
		var at := STATION + Vector3(4*platform,0,6)
		village.sign_text("Gleis %d" % platform,at+Vector3(0,2.8,0),2.7,village)
		game.add_target("rail-platform-%d" % platform,"Gleis %d" % platform,at)
	var train_at := STATION + Vector3(15,0,2)
	village.box(village,train_at,Vector3(2.8,0.3,12),Color("586872"),true)
	village.asset("train/train-electric-city-a",train_at+Vector3(0,0.2,0),Vector3(2.6,2.8,8))
	village.box(village,train_at+Vector3(-1.6,0.4,0),Vector3(0.16,0.8,12),Color("e1b45d"),true)
	game.add_target("exit_station_learning","Return to Wortopia station",STATION+Vector3(0,0,9))
	exit_marker(STATION,9)
	game.add_target("mission_station","Platform challenge · find die Fahrkarte",STATION+Vector3(0,0,6))

func build_town_interior(location_id: String) -> void:
	var config: Dictionary = TOWN_INTERIORS[location_id]
	var words: Array = town_words[location_id]

	var center: Vector3 = config.center
	var columns = 5 if int(config.count)<=25 else 7
	var rows = ceili(float(words.size())/columns)
	var width = maxf(24.0,columns*3.1+4.0)
	var depth = maxf(18.0,rows*3.1+5.0)
	build_room_shell(center,Vector3(width,0.3,depth),config.title+" · %d ENTDECKUNGEN"%words.size(),location_id)
	furnish_location(location_id,center,width,depth)
	if location_id in ["school","library","restaurant"]:
		LearningVenueProps.furnish(village,center,location_id,width,depth)
	if location_id in ["police_station","post_office","hospital"]:
		PublicServiceProps.furnish(village,center,location_id,width,depth)
	if location_id in ["clothing_shop","workplace","town_hall","park"]:
		CommunityProps.furnish(village,center,location_id,width,depth)
	await place_grid(words,center,location_id,columns,3.1)
	game.add_target("exit_location:"+location_id,"Return to the town",center+Vector3(0,0,depth/2.0-2.0))
	exit_marker(center,depth/2.0-2.0)
	game.add_target("mission_location:"+location_id,"Start a physical "+location_id.replace("_"," ")+" mission",center+Vector3(0,0,depth/2.0-5.0))

func topic_words(topics: Array, count: int) -> Array:
	var result: Array = []
	for topic in topics:
		for entry in game.curriculum.vocabulary(str(topic)):
			var display = str(entry.get("display_german",entry.get("german","")))
			if not display.is_empty() and display not in result: result.append(display)
			if result.size()>=count: return result
	# A location target is mandatory; fill any short topic from the reconciled
	# catalog while retaining stable IDs and row provenance.
	for entry in game.curriculum.vocabulary():
		var display = str(entry.get("display_german",entry.get("german","")))
		if not display.is_empty() and display not in result: result.append(display)
		if result.size()>=count: break
	return result

func exit_marker(center: Vector3, z: float) -> void:
	var marker := Node3D.new()
	village.add_child(marker)
	marker.position = center+Vector3(2.5,0,z+0.8)
	marker.rotation.y = PI
	ShopProps.card(village,marker,"AUSGANG ←")

func interior_center(location_id: String) -> Vector3:
	return TOWN_INTERIORS.get(location_id,{}).get("center",Vector3.ZERO)

func interior_entry(location_id: String) -> Vector3:
	return TOWN_INTERIORS.get(location_id,{}).get("entry",Vector3.ZERO)

func mission_word(location_id: String) -> String:
	var words: Array = town_words.get(location_id,[])
	return str(words[0]) if not words.is_empty() else ""

func prop(file: String, at: Vector3, size: Vector3 = Vector3.ONE, angle: float = 0.0) -> void:
	village.asset("furniture/"+file,at,size,village,angle)

func furnish_location(location_id: String, center: Vector3, width: float, depth: float) -> void:
	var back = -depth/2.0+1.4
	match location_id:
		"school":
			for x in [-8.0,0.0,8.0]:
				for z in [-4.5,2.0]:
					prop("table",center+Vector3(x,0,z),Vector3(2.4,1.0,1.2))
					prop("chair",center+Vector3(x,0,z+1.5),Vector3(0.9,1.1,0.9),PI)
			for x in [-8.0,8.0]: prop("bookcaseOpen",center+Vector3(x,0,back),Vector3(1.7,2.5,0.8))
		"hospital":
			for x in [-8.0,0.0,8.0]: prop("bedDouble",center+Vector3(x,0,back+2),Vector3(2.5,1.0,2.4))
			for x in [-7.0,-3.5,3.5,7.0]: prop("chairCushion",center+Vector3(x,0,3.5),Vector3(0.9,1.1,0.9),PI)
			prop("bathroomSink",center+Vector3(width/2.0-2,0,back),Vector3(1.2,1.6,0.9))
		"restaurant":
			for x in [-8.0,0.0,8.0]:
				prop("tableRound",center+Vector3(x,0,2.5),Vector3(1.8,1.0,1.8))
				prop("chairCushion",center+Vector3(x-1.6,0,2.5),Vector3(0.8,1.0,0.8),-PI/2)
				prop("chairCushion",center+Vector3(x+1.6,0,2.5),Vector3(0.8,1.0,0.8),PI/2)
			prop("kitchenStove",center+Vector3(-5,0,back),Vector3(1.6,1.8,1.0))
			prop("kitchenSink",center+Vector3(0,0,back),Vector3(1.8,1.6,1.0))
			prop("kitchenFridge",center+Vector3(5,0,back),Vector3(1.5,2.3,1.2))
		"library":
			for x in [-8.0,-4.0,4.0,8.0]: prop("bookcaseOpen",center+Vector3(x,0,back),Vector3(1.7,2.6,0.8))
			for x in [-5.0,5.0]: prop("table",center+Vector3(x,0,2),Vector3(3.0,1.0,1.3))
		"clothing_shop":
			for x in [-9.0,-4.5,0.0,4.5,9.0]: prop("coatRackStanding",center+Vector3(x,0,back+1),Vector3(1.1,2.0,1.1))
			prop("bathroomMirror",center+Vector3(width/2.0-1.0,1.2,0),Vector3(1.4,2.0,0.5),-PI/2)
		"park":
			for x in [-10.0,-5.0,5.0,10.0]: village.asset("town/tree",center+Vector3(x,0,back+1),Vector3(2.2,4.5,2.2))
			village.bench(center+Vector3(-6,0.5,3)); village.bench(center+Vector3(6,0.5,3))
		"police_station", "post_office":
			# Dedicated service counters are built by PublicServiceProps.
			pass
		_:
			# Post office, town hall, workplace and police station share a
			# recognizable public-service counter and waiting layout.
			for x in [-7.0,0.0,7.0]:
				prop("table",center+Vector3(x,0,back+2),Vector3(2.6,1.0,1.2))
				prop("chair",center+Vector3(x,0,back+3.4),Vector3(0.9,1.1,0.9),PI)
			for x in [-6.0,-2.0,2.0,6.0]: prop("chairCushion",center+Vector3(x,0,3.5),Vector3(0.85,1.0,0.85),PI)
			prop("bookcaseClosed",center+Vector3(width/2.0-1.5,0,back),Vector3(1.6,2.5,0.8))

func build_room_shell(center: Vector3, size: Vector3, title: String, location: String = "") -> void:
	var floor_color: Color = {"park":Color("8ca96b"),"hospital":Color("b8c5bd"),"police_station":Color("a4b8bb"),"restaurant":Color("b38468"),"clothing_shop":Color("c1a8b2"),"school":Color("c3a881")}.get(location,Color("ba9470"))
	var wall_color: Color = {"park":Color("76945e"),"hospital":Color("d4e5e1"),"police_station":Color("c6d9df"),"restaurant":Color("edd2ae"),"clothing_shop":Color("ecdadf")}.get(location,Color("ead9b9"))
	village.box(village,center+Vector3(0,-0.15,0),size,floor_color,true)
	village.box(village,center+Vector3(0,2,-size.z/2),Vector3(size.x,4,0.25),wall_color,true)
	for side in [-1,1]: village.box(village,center+Vector3(side*size.x/2,2,0),Vector3(0.25,4,size.z),wall_color.darkened(0.07),true)
	village.sign_text(title,center+Vector3(0,3.4,-size.z/2+0.2),minf(size.x-2,18),village)

func place_grid(words: Array, center: Vector3, location: String, columns: int, spacing: float) -> void:
	var rows = ceili(float(words.size())/columns)
	var batch_started := Time.get_ticks_usec()
	var longest_batch := 0
	for i in words.size():
		var x = (i%columns-(columns-1)/2.0)*spacing
		var z = (i/columns-(rows-1)/2.0)*spacing
		place_object(str(words[i]),center+Vector3(x,0,z),location,i)
		if OS.has_feature("web") and (Time.get_ticks_usec()-batch_started>=20000 or (i+1)%6==0):
			longest_batch = maxi(longest_batch,Time.get_ticks_usec()-batch_started)
			await game.get_tree().process_frame
			batch_started = Time.get_ticks_usec()
	if OS.has_feature("web"):
		longest_batch = maxi(longest_batch,Time.get_ticks_usec()-batch_started)
		print("LOADING_BATCH ",location," max_ms=",longest_batch/1000.0)

func place_object(display: String, at: Vector3, location: String, variant: int) -> void:
	var entry = game.curriculum.find_vocabulary(display)
	if entry.is_empty():
		push_warning("World vocabulary missing: "+display)
		return
	entry = entry.duplicate(true)
	if str(entry.get("audio","")).is_empty(): entry.audio = "browser-tts:"+str(entry.get("display_german",display))
	serial += 1
	var root = Node3D.new(); village.add_child(root); root.position = at
	var visual: Node3D
	if location in ["bakery","supermarket"]:
		visual = ShopProps.display(village,root,display)
		if is_instance_valid(visual):
			visual.set_meta("representation","Shop display / contextual reference")
			game.add_vocab_object("world-%04d"%serial,entry,location,root,visual)
			return
	if location in ["police_station","post_office","hospital"]:
		visual = PublicServiceProps.display(village,root,display,location)
		visual.set_meta("representation","Public-service miniature / contextual reference")
		game.add_vocab_object("world-%04d"%serial,entry,location,root,visual)
		return
	if location in ["school","library"]:
		visual = LearningVenueProps.education(village,root,display)
	elif location == "railway_station":
		visual = LearningVenueProps.railway(village,root,display)
	elif location == "restaurant":
		visual = LearningVenueProps.restaurant(village,root,display)
	elif location == "town_hall":
		visual = PublicServiceProps.display(village,root,display,location)
	elif location == "clothing_shop":
		visual = CommunityProps.clothing(village,root,display)
	elif location == "workplace":
		visual = CommunityProps.office(village,root,display)
	elif location == "park":
		visual = CommunityProps.park(village,root,display)
	elif location.begins_with("apartment_"):
		visual = CommunityProps.home(village,root,display)
	if is_instance_valid(visual):
		visual.set_meta("representation",location.replace("_"," ").capitalize()+" display / contextual reference")
		game.add_vocab_object("world-%04d"%serial,entry,location,root,visual)
		return
	var key = display.to_lower()
	var models = {
		"das Kissen":"furniture/pillow","der Fernseher":"furniture/televisionModern","der Teppich":"furniture/rugRectangle","die Lampe":"furniture/lampRoundTable","das Fenster":"furniture/wallWindow","die Tür":"furniture/doorway","der Vorhang":"furniture/wallWindow","das Regal":"furniture/bookcaseClosed","das Bücherregal":"furniture/bookcaseOpen","das Buch":"furniture/books","die Pflanze":"furniture/pottedPlant","das Radio":"furniture/radio","der Spiegel":"furniture/bathroomMirror","der Wecker":"furniture/lampRoundTable","der Nachttisch":"furniture/sideTableDrawers","die Kleidung":"furniture/coatRackStanding","die Jacke":"furniture/coatRackStanding","der Pullover":"furniture/coatRackStanding","der Herd":"furniture/kitchenStove","der Backofen":"furniture/kitchenStove","die Spüle":"furniture/kitchenSink","der Schrank":"furniture/kitchenCabinet","der Teller":"food/plate","die Tasse":"food/cup","das Glas":"food/glass","das Messer":"food/cooking-knife","die Gabel":"food/cooking-fork","der Löffel":"food/cooking-spoon","der Topf":"food/pot","die Pfanne":"food/frying-pan","die Flasche":"food/bottle-oil","die Milch":"food/carton","das Ei":"food/egg","der Käse":"food/cheese","die Banane":"food/banana","die Tomate":"food/tomato","die Zwiebel":"food/onion","die Orange":"food/orange","der Kuchen":"food/cake","der Kaffee":"food/cup-coffee","der Tee":"food/cup-tea","der Korb":"food/bag","die Dusche":"furniture/shower","die Badewanne":"furniture/bathtub","die Toilette":"furniture/toilet","das Waschbecken":"furniture/bathroomSink","die Waschmaschine":"furniture/washer"
	}
	if location == "railway_station" and display == "der Zug":
		visual = village.asset("train/train-electric-city-a",Vector3.ZERO,Vector3(0.9,0.9,1.8),root)
	elif location == "railway_station" and display == "das Gleis":
		visual = village.asset("train/railroad-rail-straight",Vector3.ZERO,Vector3(1.0,0.2,1.7),root)
	elif location == "railway_station" and display == "der Automat":
		visual = village.box(root,Vector3(0,0.7,0),Vector3(0.85,1.4,0.55),Color("cc785a"))
		village.box(root,Vector3(0,1.03,0.29),Vector3(0.59,0.38,0.04),Color("304d58"))
	elif location == "railway_station" and display == "der Koffer":
		visual = village.box(root,Vector3(0,0.5,0),Vector3(0.83,0.86,0.42),Color("a87645"))
		village.box(root,Vector3(0,0.98,0),Vector3(0.35,0.11,0.11),Color("4d473c"))
	elif models.has(display): visual=village.asset(models[display],Vector3.ZERO,Vector3(1.0,1.25,1.0),root)
	elif "bett" in key: visual=village.asset("furniture/bedDouble",Vector3.ZERO,Vector3(2.2,1.1,2.7),root)
	elif "sofa" in key: visual=village.asset("furniture/loungeSofa",Vector3.ZERO,Vector3(2.4,1.2,1.2),root)
	elif "stuhl" in key: visual=village.asset("furniture/chairCushion",Vector3.ZERO,Vector3(0.8,1.2,0.8),root)
	elif "tisch" in key: visual=village.asset("furniture/tableRound",Vector3.ZERO,Vector3(1.7,1.0,1.4),root)
	elif "kühlschrank" in key: visual=village.asset("furniture/kitchenFridge",Vector3.ZERO,Vector3(1.2,2.1,1.0),root)
	elif "buch" in key or "zeitung" in key or "magazin" in key or "heft" in key: visual=village.asset("furniture/books",Vector3(0,0.25,0),Vector3(0.9,0.7,0.9),root)
	elif "computer" in key or "internet" in key or "telefon" in key or "handy" in key: visual=village.asset("furniture/televisionModern",Vector3(0,0.35,0),Vector3(0.9,0.8,0.5),root)
	elif "kleid" in key or "hemd" in key or "hose" in key or "jacke" in key or "schuh" in key or "hut" in key: visual=village.asset("furniture/coatRackStanding",Vector3.ZERO,Vector3(0.7,1.4,0.7),root)
	elif "baum" in key or "blume" in key or "park" in key: visual=village.asset("town/tree",Vector3.ZERO,Vector3(1.3,2.3,1.3),root)
	elif "brot" in key or "brötchen" in key: visual=village.asset("food/bread",Vector3(0,0.35,0),Vector3(0.8,0.4,0.55),root)
	elif "croissant" in key or "brezel" in key: visual=village.asset("food/croissant",Vector3(0,0.35,0),Vector3(0.7,0.35,0.5),root)
	elif "apfel" in key: visual=village.asset("food/apple",Vector3(0,0.35,0),Vector3(0.55,0.55,0.55),root)
	elif variant%3==0: visual=village.box(root,Vector3(0,0.5,0),Vector3(0.8,1.0,0.7),Color("d79d61"))
	elif variant%3==1: visual=village.cylinder(root,Vector3(0,0.45,0),0.42,0.9,Color("80a99b"))
	else: visual=village.orb(root,Vector3(0,0.55,0),Vector3(0.48,0.6,0.48),Color("c77b69"))
	game.add_vocab_object("world-%04d"%serial,entry,location,root,visual)
