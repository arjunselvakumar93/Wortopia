extends RefCounted

const Recipe = preload("res://scripts/SoupRecipe.gd")
const ORIGIN := Vector3(416,0,0)
const CHEF := ORIGIN + Vector3(-6,0.12,12)

static func place(id: String) -> Vector3:
	var i := Recipe.TOOLS.keys().find(id)
	if i >= 0:
		return ORIGIN + (Vector3(-10+4*i,0,15) if i < 6 else Vector3(-8+8*(i-6),0,29))
	return ORIGIN + Vector3(-10+4*Recipe.INGREDIENTS.keys().find(id),0,21)

static func build(g, village) -> Node3D:
	var wood := Color("a46840")
	var cream := Color("f5dda9")
	village.box(village,ORIGIN+Vector3(0,-0.16,21),Vector3(26,0.3,22),Color("c49b71"),true)
	for side in [-1,1]:
		village.box(village,ORIGIN+Vector3(side*13,0.55,21),Vector3(0.25,1.1,22),cream,true)
	village.box(village,ORIGIN+Vector3(0,0.75,32),Vector3(26,1.5,0.25),Color("a7bc9a"),true)
	village.sign_text("RAAYANS KÜCHE",ORIGIN+Vector3(0,2.4,31.8),4.8)
	village.asset("furniture/pottedPlant",ORIGIN+Vector3(-11,0,31),Vector3(1.1,1.8,1.1))
	village.asset("furniture/pottedPlant",ORIGIN+Vector3(11,0,31),Vector3(1.1,1.8,1.1))
	for id in Recipe.TOOLS:
		var at := place(id) + Vector3(0,0,1.5)
		var row: Array = Recipe.TOOLS[id]
		if id in ["sink","stove","fridge"]:
			village.asset(row[1],at,Vector3(1.7,2.35 if id == "fridge" else 1.15,1.3))
		else:
			counter(village,at,cream)
			if id == "knife": village.box(village,at+Vector3(0,1.04,0),Vector3(1.35,0.09,0.8),wood)
			village.asset(row[1],at+Vector3(0,1.1,0),Vector3(1.15,0.6 if id in ["pot","jug"] else 0.18,0.7))
		g.add_target("cook-"+id,row[0]+" · Küche",place(id))
	for id in Recipe.INGREDIENTS:
		var at := place(id)+Vector3(0,0,1.5)
		counter(village,at,cream)
		var row: Array = Recipe.INGREDIENTS[id]
		if id == "potato":
			village.orb(village,at+Vector3(0,1.24,0),Vector3(0.7,0.44,0.52),Color("b38a50"))
		else:
			village.asset(row[1],at+Vector3(0,1.03,0),Vector3(0.75,0.72,0.68))
		g.add_target("pantry-"+id,row[0]+" · Vorrat",place(id))
	var dish = village.asset("food/pot-stew",place("serve")+Vector3(0,1.1,1.5),Vector3(1,0.62,0.8))
	dish.hide()
	return dish

static func counter(village, at: Vector3, cream: Color) -> void:
	village.asset("furniture/kitchenCabinet",at,Vector3(2.2,0.96,1.25))
	village.collider(village,at+Vector3(0,0.48,0),Vector3(2.2,0.96,1.25))
	village.box(village,at+Vector3(0,0.98,0),Vector3(2.32,0.1,1.35),cream)

