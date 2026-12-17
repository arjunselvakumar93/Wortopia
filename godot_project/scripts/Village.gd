extends Node3D

var game: Node3D
var materials: Dictionary = {}
var apartment_spawn = Vector3(66,0,4)
var bakery_spawn = Vector3(96,0,4)

func contact_shadow(parent: Node3D, at: Vector3, radius: float) -> void:
	var shadow = cylinder(parent,at,radius,0.005,Color("4d6352"))
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(0.18,0.24,0.17,0.18)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.material_override = m
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func material(color: Color) -> StandardMaterial3D:
	if not materials.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.88
		materials[color] = m
	return materials[color]

func box(parent: Node3D, at: Vector3, size: Vector3, color: Color, solid: bool = false) -> MeshInstance3D:
	var mesh = MeshInstance3D.new()
	var geometry = BoxMesh.new()
	geometry.size = size
	mesh.mesh = geometry
	mesh.material_override = material(color)
	parent.add_child(mesh)
	mesh.position = at
	if solid:
		collider(parent,at,size)
	return mesh

func collider(parent: Node3D, at: Vector3, size: Vector3) -> void:
	var body = StaticBody3D.new()
	if size.y <= 0.8 and size.x >= 10 and size.z >= 10:
		body.add_to_group("camera_floor")
	parent.add_child(body)
	body.position = at
	var c = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = size
	c.shape = shape
	body.add_child(c)

func orb(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh = MeshInstance3D.new()
	var s = SphereMesh.new()
	s.radial_segments = 12
	s.rings = 6
	mesh.mesh = s
	mesh.material_override = material(color)
	parent.add_child(mesh)
	mesh.position = at
	mesh.scale = size
	return mesh

func cylinder(parent: Node3D, at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh = MeshInstance3D.new()
	var c = CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 16
	mesh.mesh = c
	mesh.material_override = material(color)
	parent.add_child(mesh)
	mesh.position = at
	return mesh

func asset(file: String, at: Vector3, size: Vector3, parent: Node3D = self, angle: float = 0) -> Node3D:
	var path = file if file.contains("/") else "town/"+file
	var resource_path: String = "res://assets/kenney/"+path+".glb"
	var node: Node3D = game.instantiate_model(resource_path,parent)
	if file == "roof-gable":
		if not materials.has("roof"):
			var shader = Shader.new()
			shader.code = "shader_type spatial; uniform sampler2D atlas : source_color, filter_nearest; void fragment(){vec3 c=texture(atlas,UV).rgb; if(c.g>c.r*1.15 && c.g>c.b*0.9){c=vec3(0.61,0.24,0.16);} ALBEDO=c; ROUGHNESS=0.9;}"
			var roof = ShaderMaterial.new()
			roof.shader = shader
			roof.set_shader_parameter("atlas",load("res://assets/kenney/town/Textures/colormap.png"))
			materials["roof"] = roof
		for mesh in node.find_children("*","MeshInstance3D",true,false):
			mesh.material_override = materials["roof"]
	var bounds: AABB = game.imported_model_bounds(resource_path,node)
	var factor = Vector3(size.x/maxf(bounds.size.x,0.01),size.y/maxf(bounds.size.y,0.01),size.z/maxf(bounds.size.z,0.01))
	var holder = Node3D.new()
	parent.add_child(holder)
	node.reparent(holder)
	node.scale = factor
	node.position = -(bounds.position+bounds.size*Vector3(0.5,0,0.5))*factor
	holder.position = at
	holder.rotation.y = angle
	return holder

func sign_text(text: String, at: Vector3, width: float = 4, parent: Node3D = self, color: Color = Color("fff3d4")) -> void:
	# Signs sit near several camera paths. A thin collision plane lets the
	# SpringArm shorten before the camera enters the opaque green sign mesh.
	# The signs are mounted above the player's capsule, so walking remains free.
	box(parent,at,Vector3(width,0.65,0.18),Color("24483d"),true)
	var label = Label3D.new()
	label.text = text
	label.font_size = 60
	label.pixel_size = 0.008
	label.modulate = color
	label.outline_size = 6
	parent.add_child(label)
	label.position = at+Vector3(0,0,0.12)

func build() -> void:
	seed(1602)
	box(self,Vector3(0,-0.35,0),Vector3(85,0.7,100),Color("7c9a64"),true)
	# A small connected neighbourhood, bordered by gardens and soft hills.
	box(self,Vector3(0,-0.03,0),Vector3(21,0.12,19),Color("b0a994"))
	box(self,Vector3(0,-0.01,15),Vector3(7,0.12,18),Color("b0a994"))
	box(self,Vector3(-15,-0.01,1),Vector3(13,0.12,5),Color("b0a994"))
	box(self,Vector3(15,-0.01,1),Vector3(13,0.12,5),Color("b0a994"))
	# Static cobble meshes preserve their geometry in headless scene baking.
	for tone in range(3):
		var instance = MeshInstance3D.new()
		var stone = BoxMesh.new()
		stone.size = Vector3(0.71,0.07,0.43)
		stone.material = material([Color("bbb6a5"),Color("aaa798"),Color("c7beab")][tone])
		var points: Array[Vector3] = []
		for x in range(-27,28):
			for z in range(-19,48):
				var p = Vector3(x*0.77+fmod(abs(z),2)*0.38,0.07,z*0.49)
				if (abs(p.x)<10.3 and abs(p.z)<9.2 or abs(p.x)<3.35 and p.z>=9.2 or abs(p.z)<2.3) and posmod(x+z,3)==tone:
					points.append(p)
		var surface = SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(stone.material)
		for point in points:
			surface.append_from(stone,0,Transform3D(Basis.IDENTITY,point))
		instance.mesh = surface.commit()
		add_child(instance)
	house(Vector3(-13,0,-8),"LINDENHOF · 4",Color("e3c798"),0)
	house(Vector3(13,0,-8),"JOSEPHS BÄCKEREI",Color("e5ba86"),0)
	house(Vector3(-23,0,6),"REGINAS MARKT",Color("c2d4b0"),0.25)
	house(Vector3(23,0,6),"RATHAUS",Color("d4c2b5"),-0.25)
	house(Vector3(-13,0,-20),"LINDENSTRASSE",Color("ddc3a9"),0)
	house(Vector3(13,0,-20),"GASTHOF ZUR LINDE",Color("e3d5ab"),0)
	station()
	fountain()
	for side in [-1,1]:
		for z in [-6,5,16]:
			var x = side*8.6 if z<10 else side*5.7
			asset("lantern",Vector3(x,0,z),Vector3(0.6,3.8,0.6))
		for x in [5,17]:
			flower_bed(Vector3(side*x,0,-4),Vector3(2.6,0.4,1))
		for z in [3,10]:
			bench(Vector3(side*6,0,z),PI/2*side)
	for i in range(34):
		var angle = TAU*i/34.0
		var p = Vector3(cos(angle)*randf_range(26,35),0,sin(angle)*randf_range(26,35))
		asset("tree-high-round" if i%3==0 else "tree",p,Vector3(3.2,randf_range(5.5,8),3.2))
		if i%3==0:
			asset("rock-wide",p+Vector3(1,0,1),Vector3(1.7,1,1.3))
	for p in [Vector3(-8,0,-13),Vector3(8,0,-13),Vector3(-19,0,-4),Vector3(20,0,-4),Vector3(-6,0,18),Vector3(6,0,18)]:
		asset("tree-high-round",p,Vector3(2.8,5.6,2.8))
		flower_bed(p,Vector3(2.8,0.3,2))
	for i in range(9):
		orb(self,Vector3(-35+i*8,-2,-37),Vector3(15,9+sin(i)*3,12),Color("6c8a64"))
	for p in [Vector3(4,0,-6),Vector3(-5,0,-6)]:
		cafe_table(p)
	asset("stall-green",Vector3(-20,0,3),Vector3(3.5,3.4,2))
	for i in range(4):
		orb(self,Vector3(-21+i*0.6,1.3,3.6),Vector3(0.35,0.35,0.35),Color("d58045"))
	# Park, pond, picnic furniture and fenced gardens.
	cylinder(self,Vector3(20,0.04,18),4,0.1,Color("9faaa0"))
	cylinder(self,Vector3(20,0.11,18),3.65,0.08,Color("70aeb0"))
	asset("fountain-center",Vector3(20,0.15,18),Vector3(0.65,1.2,0.65))
	cafe_table(Vector3(14,0,18))
	for x in range(10,26,3):
		asset("fence",Vector3(x,0,25),Vector3(2.8,1,0.2))
	sign_text("< Lindenhof    •    Bäckerei >",Vector3(0,3,-7.5),6)
	box(self,Vector3(0,1.4,-7.5),Vector3(0.15,3,0.15),Color("665345"))
	interior(Vector3(66,0,0),false)
	interior(Vector3(96,0,0),true)
	register_targets()
	batch_static_geometry()

func register_targets() -> void:
	game.add_target("apartment","Lindenhof · your apartment",Vector3(-13,0,-4.5))
	game.add_target("bakery","Joseph's bakery · enter",Vector3(13,0,-4.5))
	game.add_target("exit_home","Return to Lindenstraße",apartment_spawn)
	game.add_target("exit_bakery","Return to the square",bakery_spawn)
	game.add_target("bed","das Bett · the bed",Vector3(62,0,-2.5))
	game.add_target("table","der Tisch · the table",Vector3(68,0,0))
	game.add_target("fridge","der Kühlschrank · the refrigerator",Vector3(70,0,-3))
	# Licensed furniture replaces the initial blockout; collision remains simple.
	# The room shells are deliberately open above for camera readability.

func batch_static_geometry() -> void:
	# Merge static triangles by material and neighbourhood, retaining simple
	# collision bodies. Characters stay separate and keep their skeletal rigs.
	var batches: Dictionary = {}
	var vertex_material = StandardMaterial3D.new()
	vertex_material.vertex_color_use_as_albedo = true
	vertex_material.roughness = 0.9
	var sources = find_children("*","MeshInstance3D",true,false)
	for node in sources:
		var relative: Transform3D = global_transform.affine_inverse()*node.global_transform
		var zone = int(node.global_position.x/50.0)
		for surface in node.mesh.get_surface_count():
			var mat = node.get_active_material(surface)
			var source_mesh: Mesh = node.mesh
			var source_surface = surface
			var material_key = str(mat.get_instance_id())
			if mat is StandardMaterial3D:
				# Imported pack pieces often contain separate, identical atlas
				# materials. They can safely share a single render batch.
				material_key = str(mat.albedo_color)+":"+str(mat.roughness)+":"+str(mat.metallic)+":"+str(mat.cull_mode)
				if mat.albedo_texture: material_key += ":"+mat.albedo_texture.resource_path
				elif mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
					# Bake flat palette colours into vertices so the many tiny
					# garden/furniture surfaces share one material and draw call.
					var arrays = node.mesh.surface_get_arrays(surface)
					var colors = PackedColorArray()
					colors.resize(arrays[Mesh.ARRAY_VERTEX].size())
					colors.fill(mat.albedo_color)
					arrays[Mesh.ARRAY_COLOR] = colors
					var colored = ArrayMesh.new()
					colored.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
					source_mesh = colored
					source_surface = 0
					mat = vertex_material
					material_key = "flat_palette"
			var key = material_key+":"+str(zone)
			if not batches.has(key):
				var tool = SurfaceTool.new()
				tool.begin(Mesh.PRIMITIVE_TRIANGLES)
				tool.set_material(mat)
				batches[key] = tool
			batches[key].append_from(source_mesh,source_surface,relative)
		node.visible = false
	for key in batches:
		var merged = MeshInstance3D.new()
		merged.mesh = batches[key].commit()
		add_child(merged)
	print("Static village batches: ",batches.size()," from ",sources.size()," mesh instances")

func house(at: Vector3, title: String, plaster: Color, angle: float) -> void:
	var root = Node3D.new()
	add_child(root)
	root.position = at
	root.rotation.y = angle
	box(root,Vector3(0,2.6,0),Vector3(7.7,5.2,5.4),plaster,true)
	box(root,Vector3(0,0.25,0),Vector3(8,0.5,5.7),Color("8c8c80"))
	# Imported modular timber, shuttered windows and entrance.
	for x in [-2.5,0,2.5]:
		for y in [0.5,2.9]:
			asset("wall-wood-window-shutters" if y>1 or x!=0 else "wall-wood-door",Vector3(x,y,2.74),Vector3(0.28,2.25,2.4),root,-PI/2)
		box(root,Vector3(x,2.65,2.84),Vector3(0.14,5.1,0.18),Color("674c36"))
	for y in [0.6,2.9,5.1]:
		box(root,Vector3(0,y,2.85),Vector3(7.8,0.18,0.2),Color("674c36"))
	for side in [-1,1]:
		for z in [-1.4,1.4]:
			for y in [0.5,2.9]:
				asset("wall-wood-window-shutters",Vector3(side*3.9,y,z),Vector3(0.28,2.25,2.4),root,0 if side==1 else PI)
	for x in [-2.5,0,2.5]:
		for y in [0.5,2.9]:
			asset("wall-wood-window-shutters",Vector3(x,y,-2.75),Vector3(0.28,2.25,2.4),root,PI/2)
	asset("roof-gable",Vector3(0,5.1,0),Vector3(8.7,3.1,6.4),root,PI/2)
	asset("chimney",Vector3(2,6.4,-1),Vector3(0.65,2.5,0.65),root)
	sign_text(title,Vector3(0,2.8,3.03),6.5,root)
	if title.contains("BAHNHOF"):
		var clock_face = cylinder(root,Vector3(0,4.35,2.98),0.46,0.08,Color("ede2be"))
		clock_face.rotation.x = PI/2
		box(root,Vector3(0,4.49,3.05),Vector3(0.05,0.3,0.04),Color("344f45"))
		var hand = box(root,Vector3(0.1,4.29,3.06),Vector3(0.3,0.05,0.04),Color("344f45"))
		hand.rotation.z = -0.5
	for x in [-2.5,2.5]:
		flower_bed(Vector3(x,0.1,3.2),Vector3(1.7,0.35,0.65),root)
	if title.contains("BÄCKEREI"):
		asset("stall-red",Vector3(0,0,4.2),Vector3(5,2.5,1.8),root)
		for i in range(7):
			orb(root,Vector3(-1.6+i*0.5,1.0,4.3),Vector3(0.4,0.22,0.3),Color("dca451"))

func flower_bed(at: Vector3, size: Vector3, parent: Node3D = self) -> void:
	box(parent,at+Vector3(0,size.y/2,0),size,Color("827261"))
	box(parent,at+Vector3(0,size.y,0),Vector3(size.x*0.9,0.08,size.z*0.85),Color("546848"))
	for i in range(6):
		var p = at+Vector3(randf_range(-size.x*0.4,size.x*0.4),size.y+0.12,randf_range(-size.z*0.3,size.z*0.3))
		orb(parent,p,Vector3(0.22,0.19,0.22),[Color("edb157"),Color("e78291"),Color("f1e4ba")][i%3])

func bench(at: Vector3, angle: float = 0, parent: Node3D = self) -> void:
	asset("stall-bench",at,Vector3(2.2,0.6,0.65),parent,angle)
	var back = box(parent,at+Vector3(0,0.85,-0.25).rotated(Vector3.UP,angle),Vector3(2.2,0.5,0.13),Color("92734f"))
	back.rotation.y = angle

func cafe_table(at: Vector3) -> void:
	cylinder(self,at+Vector3(0,0.85,0),0.8,0.12,Color("ddbd85"))
	cylinder(self,at+Vector3(0,0.4,0),0.12,0.8,Color("575f50"))
	for side in [-1,1]:
		asset("stall-stool",at+Vector3(1.25*side,0,0),Vector3(0.55,0.55,0.55))
	cylinder(self,at+Vector3(0,1.03,0),0.12,0.24,Color("f2e3bf"))
	orb(self,at+Vector3(0,1.21,0),Vector3(0.25,0.22,0.25),Color("e58c93"))

func fountain() -> void:
	asset("fountain-round-detail",Vector3(0,0,0),Vector3(4.4,0.65,4.4))
	cylinder(self,Vector3(0,0.44,0),1.85,0.08,Color("79b8bb"))
	asset("fountain-center",Vector3(0,0.48,0),Vector3(1.2,2.2,1.2))
	cylinder(self,Vector3(0,1.3,0),0.17,1.6,Color("a5b7ab"))
	cylinder(self,Vector3(0,1.95,0),0.75,0.15,Color("b8c5b9"))
	cylinder(self,Vector3(0,2.04,0),0.67,0.04,Color("7bb7b5"))
	for i in range(8):
		var p = Vector3(sin(i*TAU/8)*0.6,1.6,cos(i*TAU/8)*0.6)
		orb(self,p,Vector3(0.06,0.5,0.06),Color("bbe3d8"))
	collider(self,Vector3(0,0.5,0),Vector3(3.8,1,3.8))

func station() -> void:
	house(Vector3(0,0,29),"WORTOPIA · BAHNHOF",Color("dbcca6"),PI)
	box(self,Vector3(0,0.25,23),Vector3(20,0.5,3),Color("a5a59b"),true)
	for x in [-0.8,0.8]:
		box(self,Vector3(x,0.18,39.5),Vector3(0.12,0.15,20),Color("616b65"))
	for z in range(30,50):
		box(self,Vector3(0,0.08,z),Vector3(2.4,0.12,0.22),Color("7b674d"))
	asset("train/train-electric-city-a",Vector3(0,0.3,36),Vector3(2.8,3.3,8))
	asset("train/train-electric-city-b",Vector3(0,0.3,44),Vector3(2.8,3.3,8))
	collider(self,Vector3(0,1.7,36),Vector3(2.8,3.3,8))
	sign_text("BAHNHOF",Vector3(-6.8,2.9,26.8),3.2)
	bench(Vector3(-6,0.5,23))
	bench(Vector3(6,0.5,23))

func interior(at: Vector3, bakery: bool) -> void:
	var root = Node3D.new()
	add_child(root)
	root.position = at
	box(root,Vector3(0,-0.15,0),Vector3(12,0.3,11),Color("ba9470"),true)
	box(root,Vector3(0,2,-5.5),Vector3(12,4,0.3),Color("e8d5ad"),true)
	for side in [-1,1]:
		box(root,Vector3(side*6,2,0),Vector3(0.3,4,11),Color("dfc8a1"),true)
		box(root,Vector3(side*5.8,2.5,0),Vector3(0.12,1.7,2.5),Color("a9c5c6"))
	for z in range(-5,6):
		box(root,Vector3(0,0.02,z),Vector3(11.9,0.02,0.035),Color("8e7059"))
	box(root,Vector3(0,0.08,1.5),Vector3(4,0.04,3),Color("b16f5c") if bakery else Color("568e84"))
	sign_text("JOSEPHS BACKSTUBE" if bakery else "LEOS ZUHAUSE · LINDENHOF 4",Vector3(0,3.2,-5.25),8,root)
	if bakery:
		box(root,Vector3(0,0.7,-1.7),Vector3(8,1.4,1),Color("8b6044"),true)
		box(root,Vector3(0,1.45,-1.7),Vector3(8.2,0.15,1.2),Color("e8cca2"))
		for i in range(11):
				asset("food/croissant",Vector3(-3.3+i*0.65,1.55,-1.6),Vector3(0.5,0.28,0.4),root)
		for y in [0.7,1.6,2.5]:
			box(root,Vector3(0,y,-4.8),Vector3(9,0.15,0.8),Color("8b6044"))
			for i in range(9):
				asset("food/bread",Vector3(-3.5+i*0.85,y+0.1,-4.8),Vector3(0.65,0.28,0.35),root)
		bench(Vector3(-4,0,2.5),0,root)
		asset("stall-stool",Vector3(3.5,0,2),Vector3(0.65,0.7,0.65),root)
	else:
		asset("furniture/bedDouble",Vector3(-3.5,0,-2.5),Vector3(2.5,1.2,3.5),root)
		collider(root,Vector3(-3.5,0.5,-2.5),Vector3(2.5,1,3.5))
		asset("furniture/kitchenFridge",Vector3(4.3,0,-3.5),Vector3(1.5,2.6,1.3),root)
		collider(root,Vector3(4.3,1,-3.5),Vector3(1.5,2,1.3))
		asset("furniture/kitchenCabinet",Vector3(0,0,-4.6),Vector3(2.1,1.2,1.2),root)
		asset("furniture/kitchenSink",Vector3(2,0,-4.6),Vector3(1.9,1.2,1.2),root)
		asset("furniture/kitchenCabinetUpperDouble",Vector3(1,2.2,-5.1),Vector3(4,1,0.5),root)
		collider(root,Vector3(1,0.6,-4.6),Vector3(4.7,1.2,1.2))
		asset("furniture/tableRound",Vector3(2,0,0),Vector3(2.3,1.1,1.8),root)
		collider(root,Vector3(2,0.5,0),Vector3(2,1,1.6))
		asset("furniture/chairCushion",Vector3(2,0,1.8),Vector3(0.8,1.3,0.8),root,PI)
		asset("furniture/loungeSofa",Vector3(-4,0,2.5),Vector3(3,1.5,1.4),root)
		collider(root,Vector3(-4,0.6,2.5),Vector3(3,1.2,1.4))
		asset("furniture/bookcaseOpen",Vector3(-5.3,0,-0.3),Vector3(1,2.6,1.7),root,PI/2)
		asset("furniture/pottedPlant",Vector3(4.8,0,3),Vector3(0.9,1.8,0.9),root)
		asset("furniture/lampRoundFloor",Vector3(-2,0,3),Vector3(0.65,2.2,0.65),root)
		asset("furniture/books",Vector3(2,1.1,0),Vector3(0.6,0.2,0.4),root)
	# Enclose the foreground, leaving a broad exit threshold.
	for side in [-1,1]:
		box(root,Vector3(side*4,1,5.4),Vector3(4,2,0.2),Color("d9bf97"),true)
