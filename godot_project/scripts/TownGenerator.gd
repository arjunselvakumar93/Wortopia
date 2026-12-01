extends Node3D

## Procedurally generates the Wortopia town with buildings, NPCs, and props

@export var town_seed: int = 42
@export var enable_lighting: bool = true
@export var enable_physics: bool = true

var buildings: Dictionary = {}
var npcs: Dictionary = {}
var props: Array = []

func _ready():
	print("Generating Wortopia 3D Town...")

	# Set random seed for reproducibility
	seed(town_seed)

	# Create town sections
	create_lighting()
	create_terrain()
	create_buildings()
	create_npcs()
	create_environmental_props()
	create_streets_and_paths()

	print("Town generation complete!")

func create_lighting():
	"""Set up town lighting."""
	if not enable_lighting:
		return

	# Main directional light (sun)
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.position = Vector3(20, 15, 10)
	sun.look_at(Vector3(0, 0, 0), Vector3.UP)
	sun.light_energy_lux = 2000
	sun.shadow_enabled = true
	sun.shadow_blur = 2
	sun.shadow_distance_fade_begin = 100
	sun.shadow_distance_fade_length = 50

	# Environment with ambient light
	var env = WorldEnvironment.new()
	add_child(env)

	var sky = Sky.new()
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.7, 0.8, 1.0)
	sky.material = material

	var environment = Environment.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_LIGHT_DISABLED
	environment.ambient_light_energy = 0.3
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment = environment

func create_terrain():
	"""Create ground plane."""
	var ground_mesh = PlaneMesh.new()
	ground_mesh.size = Vector2(200, 200)

	var ground = MeshInstance3D.new()
	add_child(ground)
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.1, 0)

	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.4, 0.6, 0.3, 1.0)
	ground.set_surface_override_material(0, material)

	if enable_physics:
		var collision_shape = CollisionShape3D.new()
		collision_shape.shape = BoxShape3D.new()
		collision_shape.shape.size = Vector3(200, 0.2, 200)
		ground.add_child(collision_shape)

func create_buildings():
	"""Create main buildings in the town."""

	# Railway Station (at center, north)
	create_building("Railway Station", Vector3(0, 0, 25), Vector3(10, 4, 8), Color.GRAY)

	# Leo's Apartment (west side)
	create_building("Apartment", Vector3(-15, 0, 0), Vector3(6, 4, 6), Color(0.85, 0.65, 0.45))

	# Joseph's Bakery (east side)
	create_building("Bakery", Vector3(15, 0, -5), Vector3(7, 4, 6), Color(0.9, 0.7, 0.4))

	# Regina's Supermarket (east, further)
	create_building("Supermarket", Vector3(20, 0, 10), Vector3(10, 4, 8), Color(0.8, 0.5, 0.2))

	# Town Hall (south center)
	create_building("Town Hall", Vector3(0, 0, -20), Vector3(8, 5, 8), Color(0.4, 0.3, 0.6))

func create_building(name: String, position: Vector3, size: Vector3, color: Color):
	"""Create a single building."""

	var building = Node3D.new()
	building.name = name
	building.position = position
	add_child(building)

	# Main walls
	var walls_mesh = BoxMesh.new()
	walls_mesh.size = size

	var walls = MeshInstance3D.new()
	building.add_child(walls)
	walls.mesh = walls_mesh
	walls.position = Vector3(0, size.y / 2, 0)

	var material = StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	walls.set_surface_override_material(0, material)

	# Roof (cone shape)
	var roof_mesh = ConeMesh.new()
	roof_mesh.bottom_radius = size.x / 1.5
	roof_mesh.height = size.y / 2

	var roof = MeshInstance3D.new()
	building.add_child(roof)
	roof.mesh = roof_mesh
	roof.position = Vector3(0, size.y + size.y / 4, 0)

	var roof_material = StandardMaterial3D.new()
	roof_material.albedo_color = Color(0.6, 0.1, 0.1, 1.0)
	roof.set_surface_override_material(0, roof_material)

	# Door
	var door_mesh = BoxMesh.new()
	door_mesh.size = Vector3(size.x / 4, size.y * 0.6, 0.2)

	var door = MeshInstance3D.new()
	building.add_child(door)
	door.mesh = door_mesh
	door.position = Vector3(0, size.y * 0.3, size.z / 2 + 0.1)

	var door_material = StandardMaterial3D.new()
	door_material.albedo_color = Color(0.3, 0.1, 0.0, 1.0)
	door.set_surface_override_material(0, door_material)

	# Windows
	for x in [-1, 1]:
		var window_mesh = BoxMesh.new()
		window_mesh.size = Vector3(size.x * 0.15, size.y * 0.15, 0.1)

		var window = MeshInstance3D.new()
		building.add_child(window)
		window.mesh = window_mesh
		window.position = Vector3(x * size.x * 0.3, size.y * 0.65, size.z / 2 + 0.05)

		var window_material = StandardMaterial3D.new()
		window_material.albedo_color = Color(0.6, 0.8, 1.0, 0.8)
		window.set_surface_override_material(0, window_material)

	# Physics collision
	if enable_physics:
		var collision = CollisionShape3D.new()
		collision.shape = BoxShape3D.new()
		collision.shape.size = size
		building.add_child(collision)

	buildings[name] = building

func create_npcs():
	"""Create NPC characters in the town."""

	# Monica at Apartment
	create_npc_character("Monica", Vector3(-15, 0, 0), "C09", "Landlord")

	# Angel at Town Square
	create_npc_character("Angel", Vector3(-5, 0, 5), "C02", "Neighbor")

	# Joseph at Bakery
	create_npc_character("Joseph", Vector3(15, 0, -5), "C03", "Baker")

	# MSD at Railway Station
	create_npc_character("MSD", Vector3(0, 0, 25), "C06", "Conductor")

func create_npc_character(name: String, position: Vector3, npc_id: String, role: String):
	"""Create an NPC character."""

	var npc_scene = Node3D.new()
	npc_scene.name = name
	npc_scene.position = position
	add_child(npc_scene)

	# Simple character representation (cube body)
	var body_mesh = BoxMesh.new()
	body_mesh.size = Vector3(0.6, 1.4, 0.4)

	var body = MeshInstance3D.new()
	npc_scene.add_child(body)
	body.mesh = body_mesh
	body.position = Vector3(0, 0.7, 0)

	var body_material = StandardMaterial3D.new()
	body_material.albedo_color = Color(0.9, 0.7, 0.6, 1.0)
	body.set_surface_override_material(0, body_material)

	# Head
	var head_mesh = BoxMesh.new()
	head_mesh.size = Vector3(0.4, 0.4, 0.4)

	var head = MeshInstance3D.new()
	npc_scene.add_child(head)
	head.mesh = head_mesh
	head.position = Vector3(0, 1.5, 0)

	var head_material = StandardMaterial3D.new()
	head_material.albedo_color = Color(1.0, 0.8, 0.6, 1.0)
	head.set_surface_override_material(0, head_material)

	# Interaction area
	var interaction_area = Area3D.new()
	npc_scene.add_child(interaction_area)

	var collision_shape = CollisionShape3D.new()
	collision_shape.shape = SphereShape3D.new()
	collision_shape.shape.radius = 2.0
	interaction_area.add_child(collision_shape)

	# Store NPC data
	npcs[name] = {
		"node": npc_scene,
		"id": npc_id,
		"role": role,
		"position": position
	}

func create_environmental_props():
	"""Create trees, benches, lights, etc."""

	# Trees around park
	var tree_positions = [
		Vector3(-20, 0, 15),
		Vector3(-15, 0, 20),
		Vector3(-10, 0, 15),
		Vector3(10, 0, 15),
		Vector3(15, 0, 20),
		Vector3(20, 0, 15),
	]

	for tree_pos in tree_positions:
		create_tree(tree_pos)

	# Streetlights along paths
	var light_positions = [
		Vector3(-10, 0, 0),
		Vector3(0, 0, 0),
		Vector3(10, 0, 0),
		Vector3(-10, 0, 15),
		Vector3(0, 0, 15),
		Vector3(10, 0, 15),
	]

	for light_pos in light_positions:
		create_streetlight(light_pos)

func create_tree(position: Vector3):
	"""Create a tree prop."""

	var tree = Node3D.new()
	tree.position = position
	add_child(tree)

	# Trunk
	var trunk_mesh = CylinderMesh.new()
	trunk_mesh.height = 4
	trunk_mesh.bottom_radius = 0.3
	trunk_mesh.top_radius = 0.2

	var trunk = MeshInstance3D.new()
	tree.add_child(trunk)
	trunk.mesh = trunk_mesh
	trunk.position = Vector3(0, 2, 0)

	var trunk_material = StandardMaterial3D.new()
	trunk_material.albedo_color = Color(0.4, 0.2, 0.0, 1.0)
	trunk.set_surface_override_material(0, trunk_material)

	# Foliage
	var foliage_mesh = SphereMesh.new()
	foliage_mesh.radial_segments = 8
	foliage_mesh.rings = 4

	var foliage = MeshInstance3D.new()
	tree.add_child(foliage)
	foliage.mesh = foliage_mesh
	foliage.scale = Vector3(2, 2, 2)
	foliage.position = Vector3(0, 4, 0)

	var foliage_material = StandardMaterial3D.new()
	foliage_material.albedo_color = Color(0.2, 0.6, 0.1, 1.0)
	foliage.set_surface_override_material(0, foliage_material)

	props.append(tree)

func create_streetlight(position: Vector3):
	"""Create a streetlight."""

	var light = Node3D.new()
	light.position = position
	add_child(light)

	# Pole
	var pole_mesh = CylinderMesh.new()
	pole_mesh.height = 3
	pole_mesh.bottom_radius = 0.08
	pole_mesh.top_radius = 0.08

	var pole = MeshInstance3D.new()
	light.add_child(pole)
	pole.mesh = pole_mesh
	pole.position = Vector3(0, 1.5, 0)

	var pole_material = StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.2, 0.2, 0.2, 1.0)
	pole.set_surface_override_material(0, pole_material)

	# Light bulb
	var bulb = OmniLight3D.new()
	light.add_child(bulb)
	bulb.position = Vector3(0, 3.2, 0)
	bulb.light_energy_lumens = 500
	bulb.omni_range = 15
	bulb.omni_attenuation = 2.0

	props.append(light)

func create_streets_and_paths():
	"""Create street pathways."""

	# Main streets
	var streets = [
		# North-South main street
		{"from": Vector3(-20, -0.05, 0), "to": Vector3(20, -0.05, 0), "width": 4},
		# East-West main street
		{"from": Vector3(0, -0.05, -20), "to": Vector3(0, -0.05, 30), "width": 4},
	]

	for street in streets:
		var street_mesh = BoxMesh.new()
		var direction = (street["to"] - street["from"]).normalized()
		var length = street["from"].distance_to(street["to"])

		street_mesh.size = Vector3(length, 0.1, street["width"])

		var street_node = MeshInstance3D.new()
		add_child(street_node)
		street_node.mesh = street_mesh
		street_node.position = street["from"] + direction * length / 2

		var material = StandardMaterial3D.new()
		material.albedo_color = Color(0.4, 0.4, 0.4, 1.0)
		street_node.set_surface_override_material(0, material)

func get_building(name: String) -> Node3D:
	"""Get a building by name."""
	return buildings.get(name)

func get_npc(name: String) -> Dictionary:
	"""Get NPC data by name."""
	return npcs.get(name, {})
