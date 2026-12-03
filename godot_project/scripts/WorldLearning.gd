extends RefCounted

var game: Node3D
var village: Node3D
var serial := 0

const APARTMENT := Vector3(140,0,0)
const BAKERY := Vector3(188,0,0)
const SUPERMARKET := Vector3(232,0,0)
const STATION := Vector3(276,0,0)

const APARTMENT_GROUPS = {
	"apartment_living": ["das Sofa","der Tisch","der Stuhl","der Fernseher","der Teppich","die Lampe","das Fenster","die Tür","der Vorhang","das Regal","das Bücherregal","das Buch","die Uhr","das Bild","die Pflanze","das Telefon","die Wand","der Boden","das Radio","die Zeitung"],
	"apartment_bedroom": ["das Bett","das Kissen","die Decke","die Matratze","der Schrank","der Spiegel","der Wecker","die Lampe","der Nachttisch","die Kleidung","die Hose","das Hemd","die Jacke","der Pullover","die Schuhe","der Koffer","der Rucksack","das Buch","das Handy","die Tür"],
	"apartment_kitchen": ["der Kühlschrank","der Herd","der Backofen","die Spüle","der Schrank","der Teller","die Tasse","das Glas","das Messer","die Gabel","der Löffel","der Topf","die Pfanne","die Flasche","das Wasser","die Milch","das Brot","das Ei","der Käse","die Butter","der Apfel","die Banane","die Kartoffel","die Tomate","das Salz","der Zucker","der Kaffee","der Tee","der Tisch","der Stuhl","die Lampe","das Fenster","die Tür","der Boden","die Wand"],
	"apartment_bathroom": ["die Dusche","die Badewanne","die Toilette","das Waschbecken","der Spiegel","das Handtuch","die Seife","die Zahnbürste","die Zahnpasta","das Shampoo","die Waschmaschine","das Wasser","die Tür","das Fenster","die Wand","der Boden","die Lampe","die Uhr","das Radio","die Hilfe"],
}

const BAKERY_WORDS = ["das Brot","das Brötchen","die Brezel","der Kuchen","das Croissant","die Butter","das Mehl","der Zucker","das Salz","das Ei","die Milch","der Kaffee","der Tee","die Tasse","der Teller","das Messer","die Gabel","der Löffel","der Korb","der Ofen","die Kasse","der Preis","die Rechnung","der Tisch","der Stuhl","die Tür","das Fenster","die Uhr","der Bäcker","kaufen"]
const SUPERMARKET_WORDS = ["der Supermarkt","der Einkaufswagen","der Korb","die Kasse","der Preis","das Geld","der Euro","der Cent","die Rechnung","das Angebot","billig","teuer","kaufen","bezahlen","das Brot","das Brötchen","der Apfel","die Banane","die Orange","die Kartoffel","die Tomate","die Zwiebel","der Salat","das Gemüse","das Obst","das Wasser","die Milch","der Saft","der Kaffee","der Tee","der Käse","die Butter","das Ei","das Fleisch","der Fisch","das Salz","der Zucker","das Mehl","die Flasche","die Tasse","der Teller","das Messer","die Gabel","der Löffel","rot","blau","grün","gelb","weiß","schwarz","eins","zwei","drei","vier","fünf","der Liter","das Kilo","die Tür","das Fenster","die Uhr"]
const STATION_WORDS = ["der Bahnhof","der Zug","das Gleis","die Fahrkarte","der Fahrplan","die Uhr","der Koffer","der Rucksack","der Automat","die Abfahrt","die Ankunft","die Verspätung","die Information","der Eingang","der Ausgang","die Reise","fahren","ankommen","abfahren","warten","die Minute","die Stunde","heute","morgen","eins","zwei","drei","der Bus","das Taxi","die Straße"]

func build(owner: Node3D, world: Node3D) -> void:
	game = owner; village = world
	build_room_shell(APARTMENT,Vector3(39,0.3,25),"LEOS WOHNUNG · 95 ENTDECKUNGEN")
	var group_index = 0
	for location in APARTMENT_GROUPS:
		var center = APARTMENT + [Vector3(-10,0,-6),Vector3(10,0,-6),Vector3(-10,0,6),Vector3(10,0,6)][group_index]
		village.sign_text(location.replace("apartment_","").to_upper(),center+Vector3(0,3,-4.8),8)
		place_grid(APARTMENT_GROUPS[location],center,location,5,2.9)
		group_index += 1
	game.add_target("exit_apartment_learning","Return to Lindenhof",APARTMENT+Vector3(0,0,11))
	game.add_target("mission_apartment","John's object hunt · Wo ist die Lampe?",APARTMENT+Vector3(0,0,6))

	build_room_shell(BAKERY,Vector3(31,0.3,19),"JOSEPHS BACKSTUBE · BAKERY BOSS")
	place_grid(BAKERY_WORDS,BAKERY,"bakery",6,3.0)
	game.add_target("exit_bakery_learning","Return to the square",BAKERY+Vector3(0,0,8))
	game.add_target("mission_bakery","Bakery Boss · collect Joseph's order",BAKERY+Vector3(0,0,5))

	build_room_shell(SUPERMARKET,Vector3(39,0.3,25),"REGINAS MARKT · 60 ENTDECKUNGEN")
	place_grid(SUPERMARKET_WORDS,SUPERMARKET,"supermarket",10,3.1)
	game.add_target("exit_supermarket","Return to the square",SUPERMARKET+Vector3(0,0,11))
	game.add_target("mission_supermarket","Regina's shopping list",SUPERMARKET+Vector3(0,0,7))

	build_room_shell(STATION,Vector3(35,0.3,21),"BAHNHOF · GLEIS UND FAHRPLAN")
	place_grid(STATION_WORDS,STATION,"railway_station",6,3.1)
	game.add_target("exit_station_learning","Return to Wortopia station",STATION+Vector3(0,0,9))
	game.add_target("mission_station","Platform challenge · find die Fahrkarte",STATION+Vector3(0,0,6))

	game.add_target("apartment_learning","Explore all four apartment rooms",Vector3(66,0,-4.0))
	game.add_target("bakery_learning","Enter the expanded bakery",Vector3(96,0,-4.0))
	game.add_target("supermarket_learning","Enter Regina's supermarket",Vector3(-23,0,3.0))
	game.add_target("station_learning","Explore the railway station",Vector3(0,0,23.0))

func build_room_shell(center: Vector3, size: Vector3, title: String) -> void:
	village.box(village,center+Vector3(0,-0.15,0),size,Color("ba9470"),true)
	village.box(village,center+Vector3(0,2,-size.z/2),Vector3(size.x,4,0.25),Color("ead9b9"),true)
	for side in [-1,1]: village.box(village,center+Vector3(side*size.x/2,2,0),Vector3(0.25,4,size.z),Color("dfc8a1"),true)
	village.sign_text(title,center+Vector3(0,3.4,-size.z/2+0.2),minf(size.x-2,18),village)

func place_grid(words: Array, center: Vector3, location: String, columns: int, spacing: float) -> void:
	var rows = ceili(float(words.size())/columns)
	for i in words.size():
		var x = (i%columns-(columns-1)/2.0)*spacing
		var z = (i/columns-(rows-1)/2.0)*spacing
		place_object(str(words[i]),center+Vector3(x,0,z),location,i)

func place_object(display: String, at: Vector3, location: String, variant: int) -> void:
	var entry = game.curriculum.find_vocabulary(display)
	if entry.is_empty():
		push_warning("World vocabulary missing: "+display)
		return
	serial += 1
	var root = Node3D.new(); village.add_child(root); root.position = at
	var visual: Node3D
	var key = display.to_lower()
	var models = {
		"das Kissen":"furniture/pillow","der Fernseher":"furniture/televisionModern","der Teppich":"furniture/rugRectangle","die Lampe":"furniture/lampRoundTable","das Fenster":"furniture/wallWindow","die Tür":"furniture/doorway","der Vorhang":"furniture/wallWindow","das Regal":"furniture/bookcaseClosed","das Bücherregal":"furniture/bookcaseOpen","das Buch":"furniture/books","die Pflanze":"furniture/pottedPlant","das Radio":"furniture/radio","der Spiegel":"furniture/bathroomMirror","der Wecker":"furniture/lampRoundTable","der Nachttisch":"furniture/sideTableDrawers","die Kleidung":"furniture/coatRackStanding","die Jacke":"furniture/coatRackStanding","der Pullover":"furniture/coatRackStanding","der Herd":"furniture/kitchenStove","der Backofen":"furniture/kitchenStove","die Spüle":"furniture/kitchenSink","der Schrank":"furniture/kitchenCabinet","der Teller":"food/plate","die Tasse":"food/cup","das Glas":"food/glass","das Messer":"food/cooking-knife","die Gabel":"food/cooking-fork","der Löffel":"food/cooking-spoon","der Topf":"food/pot","die Pfanne":"food/frying-pan","die Flasche":"food/bottle-oil","die Milch":"food/carton","das Ei":"food/egg","der Käse":"food/cheese","die Banane":"food/banana","die Tomate":"food/tomato","die Zwiebel":"food/onion","die Orange":"food/orange","der Kuchen":"food/cake","der Kaffee":"food/cup-coffee","der Tee":"food/cup-tea","der Korb":"food/bag","die Dusche":"furniture/shower","die Badewanne":"furniture/bathtub","die Toilette":"furniture/toilet","das Waschbecken":"furniture/bathroomSink","die Waschmaschine":"furniture/washer"
	}
	if models.has(display): visual=village.asset(models[display],Vector3.ZERO,Vector3(1.0,1.25,1.0),root)
	elif "bett" in key: visual=village.asset("furniture/bedDouble",Vector3.ZERO,Vector3(2.2,1.1,2.7),root)
	elif "sofa" in key: visual=village.asset("furniture/loungeSofa",Vector3.ZERO,Vector3(2.4,1.2,1.2),root)
	elif "stuhl" in key: visual=village.asset("furniture/chairCushion",Vector3.ZERO,Vector3(0.8,1.2,0.8),root)
	elif "tisch" in key: visual=village.asset("furniture/tableRound",Vector3.ZERO,Vector3(1.7,1.0,1.4),root)
	elif "kühlschrank" in key: visual=village.asset("furniture/kitchenFridge",Vector3.ZERO,Vector3(1.2,2.1,1.0),root)
	elif "brot" in key or "brötchen" in key: visual=village.asset("food/bread",Vector3(0,0.35,0),Vector3(0.8,0.4,0.55),root)
	elif "croissant" in key or "brezel" in key: visual=village.asset("food/croissant",Vector3(0,0.35,0),Vector3(0.7,0.35,0.5),root)
	elif "apfel" in key: visual=village.asset("food/apple",Vector3(0,0.35,0),Vector3(0.55,0.55,0.55),root)
	elif variant%3==0: visual=village.box(root,Vector3(0,0.5,0),Vector3(0.8,1.0,0.7),Color("d79d61"))
	elif variant%3==1: visual=village.cylinder(root,Vector3(0,0.45,0),0.42,0.9,Color("80a99b"))
	else: visual=village.orb(root,Vector3(0,0.55,0),Vector3(0.48,0.6,0.48),Color("c77b69"))
	game.add_vocab_object("world-%04d"%serial,entry,location,root,visual)
