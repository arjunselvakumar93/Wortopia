extends Node3D

const VERSION = "0.6.1 · Raayan’s Kitchen"
const State = preload("res://scripts/ChapterState.gd")
const Player = preload("res://scripts/AdventurePlayer.gd")
const Village = preload("res://scripts/Village.gd")
const LearningEngine = preload("res://scripts/LearningEngine.gd")
const LearningScreen = preload("res://scripts/LearningScreen.gd")
const VocabularyObject = preload("res://scripts/VocabularyObject.gd")
const WorldLearning = preload("res://scripts/WorldLearning.gd")
const AskJohn = preload("res://scripts/AskJohn.gd")
var state = State.new()
var curriculum = LearningEngine.new()
var village: Node3D
var player: CharacterBody3D
var scene_camera: Camera3D
var ui: Control
var menu: Control
var modal: Control
var hud: Control
var money: Label
var mission: Label
var chapter_heading: Label
var prompt: Label
var prompt_panel: Panel
var location_label: Label
var navigation: Label
var xp_bar: ProgressBar
var targets: Array[Dictionary] = []
var actors: Dictionary = {}
var nearest: Dictionary = {}
var room = "town"
var screen = "menu"
var session_kind = "new"
var clock = 0.0
var cinematic_time = 0.0
var cinema_label: Label
var autosave_time = 0.0
var activity_mode = ""
var input_answer: LineEdit
var activity_feedback: Label
var toast_label: Label
var toast_panel: Panel
var cat: Node3D
var photographed = false
var metrics: Array[float] = []
var portrait_nodes: Array[Node] = []
var sun_light: DirectionalLight3D
var performance_reported = false
var cinema_spoken = false
var browser_view: SubViewport
var vocabulary_objects: Array[Node3D] = []
var focused_vocabulary: Node3D
var vocabulary_vision := false
var world_learning = WorldLearning.new()
var bakery_quest = preload("res://scripts/BakeryQuest.gd").new()
var shopping_quest = preload("res://scripts/ShoppingQuest.gd").new()
var grammar_quest = preload("res://scripts/GrammarQuest.gd").new()
var friendship_quest = preload("res://scripts/FriendshipQuest.gd").new()
var postal_quest = preload("res://scripts/PostalQuest.gd").new()
var train_quest = preload("res://scripts/TrainQuest.gd").new()
var cooking_quest = preload("res://scripts/CookingQuest.gd").new()
var soup_dish: Node3D
var investigation = preload("res://scripts/InvestigationQuest.gd").new()
var festival = preload("res://scripts/FestivalQuest.gd").new()
var departures_display := Label3D.new()
var displayed_rail_event := "uninitialized"
var postal_sign: Label3D
var browser_test_observation := false
var model_scenes: Dictionary = {}
var model_bounds_cache: Dictionary = {}
var vocabulary_cells: Dictionary = {}
var visible_vocabulary: Array = []
const VOCABULARY_CELL_SIZE := 16.0

var world_ready := false
var catalog_ready := false
var menu_backdrop: Control
var world_backdrop: TextureRect
var hud_update_time := 0.0

func _ready() -> void:
	set_process(false)
	browser_test_observation = OS.has_feature("web") and "--observe-browser-test" in OS.get_cmdline_user_args()
	Engine.max_fps = 60
	state.load_save()
	vocabulary_vision = bool(state.data.get("vocabulary_vision",false))
	if OS.has_feature("web"):
		get_viewport().disable_3d = true
		loading_phase("Preparing the main menu…")
		await get_tree().process_frame
	var canvas = CanvasLayer.new()
	add_child(canvas)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	build_theme()
	build_hud()
	if OS.has_feature("web"):
		build_menu_backdrop()
	else:
		await ensure_world()
	main_menu()
	set_process(true)
	end_loading()
	print("WORTOPIA_READY "+VERSION)
	if "--qa" in OS.get_cmdline_user_args():
		qa_suite.call_deferred()
	if "--qa-learning" in OS.get_cmdline_user_args():
		qa_learning_suite.call_deferred()
	if "--qa-v031" in OS.get_cmdline_user_args():
		qa_v031_suite.call_deferred()
	if "--qa-v040" in OS.get_cmdline_user_args():
		qa_v040_suite.call_deferred()

func build_menu_backdrop() -> void:
	var background := ColorRect.new()
	background.color = Color("315749")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(background)
	ui.move_child(background,0)
	menu_backdrop = background
	var town := TextureRect.new()
	background.add_child(town)
	town.texture = load("res://assets/menu-town.png")
	town.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	town.stretch_mode = TextureRect.STRETCH_SCALE
	town.anchor_left = 0.3583333
	town.anchor_right = 1.0
	town.anchor_bottom = 1.0
	town.mouse_filter = Control.MOUSE_FILTER_IGNORE

func loading_phase(message: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.dispatchEvent(new CustomEvent('wortopia-loading',{detail:"+JSON.stringify(message)+"}))")
	print("LOADING_PHASE ",message)

func end_loading() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.dispatchEvent(new Event('wortopia-ready'))")

func begin_loading(message: String) -> void:
	clear_overlay()
	screen = "loading"
	hud.hide()
	if is_instance_valid(browser_view): browser_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	loading_phase(message)

func ensure_catalog() -> void:
	if catalog_ready: return
	begin_loading("Preparing the learning catalog…")
	if OS.has_feature("web"): await get_tree().process_frame
	var phase_started := Time.get_ticks_usec()
	if not curriculum.load_catalog():
		push_error("A1 curriculum failed validation: "+str(curriculum.validate().errors))
	else:
		print("CURRICULUM_READY ",JSON.stringify(curriculum.validate()))
	print("LOADING_BATCH catalog_ms=",(Time.get_ticks_usec()-phase_started)/1000.0)
	catalog_ready = true

func ensure_world() -> void:
	if world_ready: return
	await ensure_catalog()
	begin_loading("Loading Lindenhof…")
	if OS.has_feature("web"): await get_tree().process_frame
	var phase_started := Time.get_ticks_usec()
	lighting()
	if ResourceLoader.exists("res://scenes/village_baked.scn") and "--bake-village" not in OS.get_cmdline_user_args():
		village = Village.new()
		village.game = self
		add_child(village)
		village.add_child(load("res://scenes/village_baked.scn").instantiate())
		village.register_targets()
	else:
		village = Village.new()
		village.game = self
		add_child(village)
		village.build()
	print("LOADING_BATCH town_ms=",(Time.get_ticks_usec()-phase_started)/1000.0)
	if OS.has_feature("web"):
		await get_tree().process_frame
	await world_learning.build(self,village)
	if not OS.has_feature("web"):
		soup_dish = cooking_quest.Kitchen.build(self,village)
	print("Village ready")
	loading_phase("Preparing the townspeople…")
	await spawn_npcs()
	npc("elisa","Elisa","character-female-d",friendship_quest.ELISA).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	npc("victor","Victor","character-male-e",friendship_quest.VICTOR).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	npc("victor_park","Victor","character-male-e",friendship_quest.PARK).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	npc("david_square","David · Postbote","character-male-e",postal_quest.Route.DAVID).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	npc("victor_postal","Victor","character-male-e",friendship_quest.PARK).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	npc("elisa_rail","Elisa","character-female-d",WorldLearning.STATION+Vector3(10,0,3)).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	npc("victor_rail","Victor","character-male-e",WorldLearning.STATION+Vector3(12,0,3)).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	npc("elisa_dinner","Elisa","character-female-d",cooking_quest.Kitchen.place("serve")+Vector3(1.7,0,1.3)).hide()
	if OS.has_feature("web"): await get_tree().process_frame
	investigation.build(self)
	if OS.has_feature("web"): await get_tree().process_frame
	festival.build(self)
	departures_display.position = WorldLearning.STATION + Vector3(0,2.4,-9.6)
	departures_display.font_size = 44
	departures_display.pixel_size = 0.006
	departures_display.outline_size = 8
	add_child(departures_display)
	departures_display.hide()
	add_target("rail-board","Abfahrten · timetable",WorldLearning.STATION+Vector3(0,0,-8))
	add_target("postal-sign","Post · Lindenhof",postal_quest.Route.PRACTICE)
	postal_sign = Label3D.new()
	postal_sign.text = "POST · Marktplatz"
	postal_sign.font_size = 44
	postal_sign.pixel_size = 0.008
	postal_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	postal_sign.position = postal_quest.Route.PRACTICE + Vector3(0,1.3,0)
	postal_sign.hide()
	add_child(postal_sign)
	village.asset("furniture/books",Vector3(-2,0.2,12),Vector3(0.7,0.4,0.6))
	village.asset("food/cup",Vector3(2,0.2,12),Vector3(0.5,0.55,0.5))
	add_target("friend_book","das Buch · reading",Vector3(-2,0,12))
	add_target("friend_cup","die Tasse · café",Vector3(2,0,12))
	print("Characters ready")
	loading_phase("Preparing Leo…")
	if OS.has_feature("web"): await get_tree().process_frame
	player = Player.new()
	player.game = self
	add_child(player)
	player.position = Vector3(0,0.2,17)
	scene_camera = Camera3D.new()
	add_child(scene_camera)
	scene_camera.fov = 49
	scene_camera.position = Vector3(24,18,30)
	scene_camera.look_at(Vector3(0,1.5,0))
	scene_camera.current = true
	if OS.has_feature("web"):
		setup_browser_viewport()
		await prepare_town_materials()
	world_ready = true
	print("WORTOPIA_WORLD_READY objects=",vocabulary_objects.size())

func ensure_current_area(area: String) -> void:
	world_learning.decorate_legacy_area(area)
	if not world_learning.needs_area(area): return
	begin_loading("Loading "+area.replace("_"," ")+"…")
	if OS.has_feature("web"): await get_tree().process_frame
	await world_learning.ensure_area(area)
	if area == "restaurant" and not is_instance_valid(soup_dish):
		if OS.has_feature("web"): await get_tree().process_frame
		soup_dish = cooking_quest.Kitchen.build(self,village)
	# The player camera must exclude the floor of a newly built area.
	for floor_body in get_tree().get_nodes_in_group("camera_floor"):
		if floor_body is CollisionObject3D: player.arm.add_excluded_object(floor_body.get_rid())

func setup_browser_viewport() -> void:
	# Compatibility does not support scaling_3d_scale. Render the shared
	# world through a smaller viewport while keeping the interface sharp.
	var view = SubViewport.new()
	browser_view = view
	view.name = "BrowserWorld"
	add_child(view)
	view.world_3d = get_world_3d()
	view.size = Vector2i(960,540)
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	view.msaa_3d = Viewport.MSAA_DISABLED
	scene_camera.reparent(view)
	player.pivot.reparent(view)
	get_viewport().disable_3d = true
	var background = TextureRect.new()
	ui.add_child(background)
	ui.move_child(background,0)
	world_backdrop = background
	background.hide()
	background.texture = view.get_texture()
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().size_changed.connect(_refresh_browser_quality)
	apply_graphics_quality(str(state.data.get("graphics_quality","Medium")),false,true)

func prepare_town_materials() -> void:
	# Compatibility links each new shader synchronously. Draw the existing
	# scene a material family at a time behind the loading screen, yielding
	# to the browser between draws. Keep node visibility and collision intact.
	var groups := {}
	for item in find_children("*","GeometryInstance3D",true,false):
		if not item.is_visible_in_tree() or not item.layers: continue
		var key = item.get_class()
		if item is MeshInstance3D and item.mesh and item.mesh.get_surface_count():
			var mat = item.get_active_material(0)
			if mat is ShaderMaterial:
				key = mat.shader
			elif mat is BaseMaterial3D:
				key = str([mat.shading_mode,mat.transparency,mat.vertex_color_use_as_albedo,
					mat.albedo_texture != null,mat.texture_filter,mat.cull_mode,mat.specular_mode,mat.diffuse_mode])
		if not groups.has(key): groups[key] = {}
		groups[key][item] = item.layers
		item.layers = 0
	var index := 0
	for group in groups.values():
		index += 1
		loading_phase("Preparing town materials %d / %d" % [index,groups.size()])
		for item in group:
			item.layers = group[item]
		browser_view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		# A draw on consecutive animation frames can starve browser timers.
		# Leave one idle viewport frame between batches.
		await get_tree().process_frame
		await get_tree().process_frame

func browser_render_size(quality: String) -> Vector2i:
	var window_size = Vector2(DisplayServer.window_get_size())
	if window_size.x < 1 or window_size.y < 1:
		window_size = Vector2(1280,720)
	# canvas_items preserves the 16:9 design viewport and letterboxes other
	# browser shapes. Size the 3D buffer from that content rectangle, not the
	# outer window, so 4:3 windows never stretch the world horizontally.
	var design_aspect = 1280.0/720.0
	var content_size = window_size
	if window_size.x/window_size.y > design_aspect:
		content_size.x = window_size.y*design_aspect
	else:
		content_size.y = window_size.x/design_aspect
	var scale = {"Low":0.5,"Medium":0.75,"High":0.875}[quality]
	var cap = {"Low":Vector2(800,450),"Medium":Vector2(1280,720),"High":Vector2(1600,900)}[quality]
	var target = content_size*scale
	var cap_scale = minf(1.0,minf(cap.x/target.x,cap.y/target.y))
	target *= cap_scale
	return Vector2i(maxi(2,roundi(target.x/2.0)*2),maxi(2,roundi(target.y/2.0)*2))

func _refresh_browser_quality() -> void:
	if OS.has_feature("web") and is_instance_valid(browser_view):
		apply_graphics_quality(str(state.data.get("graphics_quality","Medium")),false,true)

func apply_graphics_quality(value: String, persist: bool = true, preserve_shadows: bool = false) -> void:
	var quality = value if value in ["Low","Medium","High"] else ("Medium" if OS.has_feature("web") else "High")
	if OS.has_feature("web"):
		Engine.max_fps = 30 if quality == "Low" or screen not in ["play","cinema"] else 60
	if OS.has_feature("web") and is_instance_valid(browser_view):
		browser_view.size = browser_render_size(quality)
		browser_view.msaa_3d = {"Low":Viewport.MSAA_DISABLED,"Medium":Viewport.MSAA_DISABLED,"High":Viewport.MSAA_2X}[quality]
		if world_backdrop.visible and browser_view.render_target_update_mode == SubViewport.UPDATE_DISABLED:
			browser_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	else:
		get_viewport().msaa_3d = {"Low":Viewport.MSAA_DISABLED,"Medium":Viewport.MSAA_2X,"High":Viewport.MSAA_4X}[quality]
	var shadows_enabled = bool(state.data.sun_shadows) if preserve_shadows else quality == "High"
	if is_instance_valid(sun_light): sun_light.shadow_enabled = shadows_enabled
	state.data.graphics_quality = quality
	state.data.sun_shadows = shadows_enabled
	if persist:
		state.save()
	var aa = {"Low":"off","Medium":"off","High":"MSAA 2x"}[quality] if OS.has_feature("web") else {"Low":"off","Medium":"MSAA 2x","High":"MSAA 4x"}[quality]
	print("GRAPHICS_QUALITY %s resolution=%s shadows=%s aa=%s post_processing=off" % [quality,str(browser_view.size) if is_instance_valid(browser_view) else "window",shadows_enabled,aa])

func lighting() -> void:
	var environment = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky = Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_QUALITY
	var sm = ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("83b9cc")
	sm.sky_horizon_color = Color("e4dfc5")
	sm.ground_horizon_color = Color("e4dfc5")
	sm.ground_bottom_color = Color("6b8f71")
	sky.sky_material = sm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.ambient_light_color = Color("e3e5d6")
	e.ambient_light_energy = 0.45
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment.environment = e
	add_child(environment)
	var sun = DirectionalLight3D.new()
	sun_light = sun
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.light_color = Color("ffffff")
	sun.light_energy = 0.65
	sun.shadow_enabled = not OS.has_feature("web") or state.data.sun_shadows
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 35

func model_bounds(root: Node3D) -> AABB:
	var bounds = AABB()
	var first = true
	for node in root.find_children("*","MeshInstance3D",true,false):
		var relative: Transform3D = root.global_transform.affine_inverse()*node.global_transform
		var b: AABB = relative*node.get_aabb()
		bounds = b if first else bounds.merge(b)
		first = false
	return bounds

func instantiate_model(path: String, parent: Node3D) -> Node3D:
	if not model_scenes.has(path):
		model_scenes[path] = load(path)
	var model: Node3D = model_scenes[path].instantiate()
	parent.add_child(model)
	return model

func imported_model_bounds(path: String, model: Node3D) -> AABB:
	if not model_bounds_cache.has(path):
		model_bounds_cache[path] = model_bounds(model)
	return model_bounds_cache[path]

func make_character(file: String, parent: Node3D, at: Vector3, height: float = 1.8) -> Node3D:
	var path := "res://assets/kenney/characters/"+file+".glb"
	var model := instantiate_model(path,parent)
	var b := imported_model_bounds(path,model)
	var factor = height/maxf(b.size.y,0.1)
	model.scale = Vector3.ONE*factor
	model.position = at-Vector3(0,b.position.y*factor,0)
	var animator = find_animator(model)
	if animator:
		for animation in animator.get_animation_list():
			if animation in ["idle","walk","sprint"]:
				animator.get_animation(animation).loop_mode = Animation.LOOP_LINEAR
		animator.play("idle")
	return model

func find_animator(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root
	for node in root.get_children():
		var found = find_animator(node)
		if found:
			return found
	return null

func add_target(id: String, title: String, at: Vector3) -> void:
	targets.append({"id":id,"title":title,"at":at})

func npc(id: String, title: String, file: String, at: Vector3) -> Node3D:
	var root = Node3D.new()
	add_child(root)
	root.position = at
	var visual = make_character(file,root,Vector3.ZERO,1.9)
	village.contact_shadow(root,Vector3(0,0.02,0),0.53)
	actors[id] = {"root":root,"visual":visual,"file":file,"title":title,"animator":find_animator(visual)}
	add_target(id,title,at)
	var label = Label3D.new()
	label.text = title
	label.font_size = 34
	label.pixel_size = 0.0058
	label.position = Vector3(0,2.52,0.015)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color("fff3d4")
	label.outline_modulate = Color("102e27")
	label.outline_size = 14
	label.visibility_range_end = 18.0
	label.visibility_range_end_margin = 3.0
	# A billboard intersecting the camera becomes a solid dark-green viewport
	# obstruction. Fade the complete nameplate before it reaches the near plane.
	label.visibility_range_begin = 5.0
	label.visibility_range_begin_margin = 1.5
	root.add_child(label)
	var plate = MeshInstance3D.new()
	plate.name = "Nameplate"
	var quad = QuadMesh.new(); quad.size = Vector2(2.6,0.58); plate.mesh = quad
	var plate_material = StandardMaterial3D.new()
	plate_material.albedo_color = Color(0.035,0.12,0.10,0.82)
	plate_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	plate_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plate_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	plate.material_override = plate_material
	plate.position = Vector3(0,2.52,0)
	plate.visibility_range_end = 18.0
	plate.visibility_range_end_margin = 3.0
	plate.visibility_range_begin = 5.0
	plate.visibility_range_begin_margin = 1.5
	root.add_child(plate)
	return root

func update_npc_processing() -> void:
	if not OS.has_feature("web"): return
	var seen: Dictionary = {}
	for actor in actors.values():
		var root: Node3D = actor.root
		if seen.has(root): continue
		seen[root] = true
		var animator: AnimationPlayer = actor.animator
		if animator:
			animator.active = screen in ["play","cinema"] and root.is_visible_in_tree() and player.position.distance_squared_to(root.position)<900.0

func spawn_npcs() -> void:
	var monica = npc("monica","Monica · Landlord","character-female-d",Vector3(-3.8,0.12,2.4))
	if OS.has_feature("web"): await get_tree().process_frame
	var glasses = load("res://assets/kenney/characters/aid-glasses.glb").instantiate()
	monica.add_child(glasses)
	glasses.position = Vector3(0,1.4,0.22)
	glasses.scale = Vector3.ONE*1.7
	village.box(monica,Vector3(-0.65,0.8,0.2),Vector3(0.35,0.5,0.06),Color("a68658"))
	npc("angel","Angel · Neighbour","character-female-b",Vector3(-9,0.12,-1))
	if OS.has_feature("web"): await get_tree().process_frame
	var joseph = npc("joseph","Joseph · Baker","character-male-f",Vector3(96,0,-3.3))
	if OS.has_feature("web"): await get_tree().process_frame
	npc("joseph_workbench","Joseph · Baker","character-male-f",WorldLearning.BAKERY+Vector3(-5,0,6))
	if OS.has_feature("web"): await get_tree().process_frame
	village.cylinder(joseph,Vector3(0,2.0,0),0.38,0.3,Color("f4ead2"))
	for x in [-0.2,0,0.2]:
		village.orb(joseph,Vector3(x,2.2,0),Vector3(0.44,0.36,0.45),Color("fff2dc"))
	village.box(joseph,Vector3(0,0.78,0.38),Vector3(0.55,0.7,0.08),Color("f3e7d0"))
	var msd = npc("msd","MSD · Conductor","character-male-e",Vector3(3.2,0.1,19.5))
	if OS.has_feature("web"): await get_tree().process_frame
	village.cylinder(msd,Vector3(0,1.93,0),0.4,0.15,Color("314e66"))
	npc("regina","Regina · Shopkeeper","character-female-a",Vector3(-18,0.12,2))
	if OS.has_feature("web"): await get_tree().process_frame
	npc("regina_checkout","Regina · Shopkeeper","character-female-a",WorldLearning.SUPERMARKET+Vector3(-5,0,9))
	if OS.has_feature("web"): await get_tree().process_frame
	var john = npc("john","John Durairaj · Teacher","character-male-d",Vector3(7.5,0.12,2.5))
	if OS.has_feature("web"): await get_tree().process_frame
	var academy_john = npc("john_academy","John Durairaj · Teacher","character-male-d",WorldLearning.TOWN_INTERIORS.school.center+Vector3(-6,0.12,8.5))
	if OS.has_feature("web"): await get_tree().process_frame
	village.box(academy_john,Vector3(0,0.85,0.34),Vector3(0.46,0.56,0.05),Color("5a7291"))
	npc("doctor_angel","Doctor Angel · Ärztin","character-female-a",world_learning.interior_center("hospital")+Vector3(-6,0.12,5))
	if OS.has_feature("web"): await get_tree().process_frame
	npc("raayan","Raayan · Koch","character-male-f",cooking_quest.Kitchen.CHEF)
	if OS.has_feature("web"): await get_tree().process_frame
	npc("david","David · Postbote","character-male-e",world_learning.interior_center("post_office")+Vector3(-6,0.12,5))
	if OS.has_feature("web"): await get_tree().process_frame
	npc("micheal","Micheal · Rathaus","character-male-e",world_learning.interior_center("town_hall")+Vector3(-6,0.12,5))
	if OS.has_feature("web"): await get_tree().process_frame
	npc("alex","Alex · Polizei","character-female-b",world_learning.interior_center("police_station")+Vector3(-6,0.12,5))
	if OS.has_feature("web"): await get_tree().process_frame
	village.box(john,Vector3(0,0.85,0.34),Vector3(0.46,0.56,0.05),Color("5a7291"))
	cat = Node3D.new()
	add_child(cat)
	cat.position = Vector3(3,0.12,4)
	village.contact_shadow(cat,Vector3(0,0.02,0),0.45)
	village.orb(cat,Vector3(0,0.38,0),Vector3(0.48,0.5,0.9),Color("d78d42"))
	village.orb(cat,Vector3(0,0.69,0.4),Vector3(0.56,0.5,0.48),Color("e8a053"))
	for x in [-0.19,0.19]:
		var ear = village.box(cat,Vector3(x,0.95,0.42),Vector3(0.16,0.24,0.18),Color("d68b45"))
		ear.rotation.z = -x
		village.orb(cat,Vector3(x*0.7,0.75,0.625),Vector3(0.12,0.14,0.05),Color("e9e9bf"))
		village.orb(cat,Vector3(x*0.7,0.75,0.65),Vector3(0.045,0.1,0.025),Color("304238"))
		for z in [-0.27,0.25]:
			village.orb(cat,Vector3(x,0.17,z),Vector3(0.14,0.3,0.18),Color("bd763a"))
	village.orb(cat,Vector3(0,0.65,-0.5),Vector3(0.13,0.8,0.13),Color("bb763a"))
	add_target("tiger","Tiger · suspiciously innocent cat",cat.position)

func build_theme() -> void:
	var theme = Theme.new()
	var font = load("res://assets/fonts/NotoSans.ttf") as FontFile
	font.fallbacks = [load("res://assets/fonts/NotoSansSymbols2-Regular.ttf")]
	theme.default_font = font
	theme.default_font_size = 18
	theme.set_color("font_color","Label",Color("24483d"))
	theme.set_color("font_color","Button",Color("fff2d6"))
	theme.set_color("font_hover_color","Button",Color("ffffff"))
	for type in ["normal","hover","pressed","focus","disabled"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("2e6254") if type == "normal" else Color("47816b")
		if type == "disabled":
			style.bg_color = Color("a0ab99")
		style.set_corner_radius_all(12)
		style.content_margin_left = 18
		style.content_margin_right = 18
		style.content_margin_top = 7
		style.content_margin_bottom = 7
		if type == "focus":
			style.set_border_width_all(3)
			style.border_color = Color("d8ab56")
		theme.set_stylebox(type,"Button",style)
	ui.theme = theme

func panel(parent: Control, rect: Rect2, color: Color = Color("f6efd9")) -> Panel:
	var p = Panel.new()
	p.position = rect.position
	p.size = rect.size
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(20)
	style.shadow_color = Color(0.08,0.17,0.13,0.18)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0,5)
	p.add_theme_stylebox_override("panel",style)
	parent.add_child(p)
	return p

func text(parent: Control, value: String, rect: Rect2, font_size: int = 18, color: Color = Color("24483d")) -> Label:
	var l = Label.new()
	parent.add_child(l)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = value
	l.position = rect.position
	l.size = Vector2(rect.size.x,maxf(rect.size.y,font_size*1.6))
	l.add_theme_font_size_override("font_size",roundi(font_size*float(state.data.get("text_scale",1.0))))
	l.add_theme_color_override("font_color",color)
	l.set_deferred("size",Vector2(rect.size.x,maxf(rect.size.y,font_size*1.6)))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func button(parent: Control, value: String, rect: Rect2, callback: Callable) -> Button:
	var b = Button.new()
	parent.add_child(b)
	b.text = value
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size",roundi(17*float(state.data.get("text_scale",1.0))))
	b.pressed.connect(callback)
	return b

func clear_overlay() -> void:
	if is_instance_valid(menu):
		menu.queue_free()
		menu = null
	if is_instance_valid(modal):
		modal.queue_free()
		modal = null
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(player):
		player.enabled = false
		player.set_physics_process(false)
	if world_ready and OS.has_feature("web"):
		if is_instance_valid(browser_view): browser_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		for actor in actors.values():
			if actor.animator: actor.animator.active = false

func main_menu() -> void:
	clear_overlay()
	screen = "menu"
	if OS.has_feature("web"): Engine.max_fps = 30
	hud.hide()
	if is_instance_valid(menu_backdrop): menu_backdrop.show()
	if is_instance_valid(world_backdrop): world_backdrop.hide()
	if is_instance_valid(scene_camera): scene_camera.current = true
	if is_instance_valid(browser_view): browser_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	update_npc_processing()
	menu = panel(ui,Rect2(48,44,410,632),Color(0.97,0.94,0.85,0.97))
	text(menu,"A LITTLE TOWN. A NEW LANGUAGE.",Rect2(30,26,350,28),13)
	text(menu,"Wortopia",Rect2(26,60,360,80),59)
	text(menu,"Make yourself at home.",Rect2(30,145,340,38),24)
	text(menu,"A cosy German adventure\nChapter 01 · The keys to a new life",Rect2(30,192,345,64),18)
	button(menu,"New game   >",Rect2(30,282,350,52),func(): session_kind="new"; mood_screen())
	var continue_button = button(menu,"Continue your journey",Rect2(30,344,350,48),func(): session_kind="continue"; mood_screen())
	continue_button.disabled = not FileAccess.file_exists(State.SAVE_PATH)
	button(menu,"Learning modes",Rect2(30,402,350,44),func(): session_kind="learn"; mood_screen())
	button(menu,"Wortopedia",Rect2(30,455,168,42),func(): open_learning("grammar"))
	button(menu,"Settings",Rect2(208,455,172,42),settings)
	button(menu,"Credits",Rect2(30,507,350,40),credits)
	text(menu,"A1–A2  •  No account needed\nv"+VERSION,Rect2(30,561,350,48),13)

func mood_screen() -> void:
	clear_overlay()
	screen = "mood"
	menu = panel(ui,Rect2(108,70,1064,580),Color(0.97,0.94,0.85,0.98))
	text(menu,"YOUR DAY IN WORTOPIA",Rect2(36,24,900,24),14)
	text(menu,"What are you in the mood for today?",Rect2(36,61,980,60),37)
	text(menu,"A little progress, at your own pace. Your story will be waiting.",Rect2(36,120,980,36),19)
	var entries = [["Audio","Hören","Listen to everyday German","listening"],["▤","Lesen","A note from your landlord","reading"],["✎","Schreiben","Introduce yourself to Angel","writing"],["◎","Sprechen","Speaking · coming later","speaking"],["⌂","Abenteuer","A suitcase. A town. A fresh start.","story"],["+","Überraschung","Let the town choose for you","surprise"]]
	for i in entries.size():
		var entry = entries[i]
		var x = 36+(i%3)*332
		var y = 180+(i/3 as int)*156
		var card = panel(menu,Rect2(x,y,312,140),[Color("e0e7ce"),Color("e9d8bd"),Color("d4e4dc")][i%3])
		var icon = preload("res://scripts/LearningIcon.gd").new()
		icon.kind = i
		icon.position = Vector2(17,9)
		icon.size = Vector2(60,58)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(icon)
		text(card,entry[2],Rect2(18,67,280,28),14)
		var b = button(card,entry[1],Rect2(100,14,195,43),func(): choose_mode(entry[3]))
		b.disabled = entry[3]=="speaking"
	button(menu,"< Back",Rect2(36,510,130,44),main_menu if session_kind!="switch" else resume_game)

func choose_mode(mode: String) -> void:
	if session_kind in ["continue","learn"]:
		state.load_save()
		room = state.data.room
	if mode == "surprise":
		mode = ["listening","reading","writing"][randi()%3]
	if mode == "story":
		await ensure_world()
		if session_kind == "new":
			var preferences := {}
			for key in ["graphics_quality","sun_shadows","sensitivity","translation","text_scale","world_labels"]:
				preferences[key] = state.data[key]
			state.reset()
			state.data.merge(preferences,true)
			state.save()
			start_cinematic()
		else:
			if session_kind in ["continue","learn"]:
				await restore_position()
			resume_game()
	else:
		if world_ready and session_kind in ["continue","learn"]: await restore_position()
		open_learning(mode)

func open_learning(initial_mode: String = "", initial_topic: String = "") -> void:
	await ensure_catalog()
	end_loading()
	clear_overlay()
	screen = "learning"
	hud.hide()
	var learning = LearningScreen.new()
	ui.add_child(learning)
	modal = learning
	learning.setup(self,curriculum,initial_mode,initial_topic)

func open_ask_john() -> void:
	clear_overlay()
	screen = "ask_john"
	if is_instance_valid(player): player.enabled = false
	hud.hide()
	var tutor = AskJohn.new()
	ui.add_child(tutor)
	modal = tutor
	tutor.setup(self,curriculum)

func build_hud() -> void:
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	var stats = panel(hud,Rect2(24,22,280,90))
	money = text(stats,"",Rect2(18,10,250,27),20)
	xp_bar = ProgressBar.new()
	stats.add_child(xp_bar)
	xp_bar.position = Vector2(18,51)
	xp_bar.size = Vector2(240,15)
	xp_bar.show_percentage = false
	xp_bar.max_value = 150
	location_label = text(hud,"",Rect2(450,28,400,40),22,Color("fff6df"))
	location_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button(hud,"  Menu",Rect2(1110,24,146,46),pause_menu)
	var objective = panel(hud,Rect2(24,548,370,145))
	chapter_heading = text(objective,"CHAPTER 01  /  A NEW BEGINNING",Rect2(18,13,340,20),12)
	mission = text(objective,"",Rect2(18,40,334,62),19)
	navigation = text(objective,"",Rect2(18,109,335,23),14)
	var controls = panel(hud,Rect2(900,592,356,101),Color(0.96,0.94,0.86,0.95))
	text(controls,"WASD / arrows · move   Shift · run\nRight mouse · camera   Wheel · zoom\nE · inspect   V · vocab vision   J · journal",Rect2(15,13,330,75),14)
	prompt_panel = panel(hud,Rect2(426,594,448,82),Color(0.035,0.12,0.10,0.94))
	var key_panel = panel(prompt_panel,Rect2(14,14,54,54),Color("f4d786"))
	var key_label = text(key_panel,"E",Rect2(0,5,54,42),24,Color("183d33")); key_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	prompt = text(prompt_panel,"",Rect2(82,14,350,54),21,Color("fff7e2"))
	prompt.add_theme_constant_override("outline_size",6)
	prompt.add_theme_color_override("font_outline_color",Color(0.01,0.04,0.03,0.95))
	prompt.add_theme_constant_override("shadow_offset_x",2)
	prompt.add_theme_constant_override("shadow_offset_y",2)
	prompt.add_theme_color_override("font_shadow_color",Color(0,0,0,0.72))
	prompt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_panel.hide()
	toast_panel = panel(hud,Rect2(340,112,600,64),Color(0.035,0.12,0.10,0.94))
	toast_label = text(toast_panel,"",Rect2(20,8,560,48),19,Color("fff5d8"))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast_panel.hide()

func update_hud() -> void:
	actors["investigation-alex"].root.visible = investigation.available(self,"investigation-alex")
	for id in investigation.Evidence.WITNESSES:
		actors["witness-"+id].root.visible = investigation.available(self,"witness-"+id)
	for prop in investigation.props: prop.visible = investigation.available(self,"clue-prints") or investigation.available(self,"tiger-garden")
	var friends_active: bool = state.data.story.chapter_id=="chapter-05"
	for friend in ["elisa","victor","victor_park"]:
		actors[friend].root.visible = friend_target_available(friend)
	actors.david_square.root.visible = friend_target_available("david_square")
	actors.victor_postal.root.visible = friend_target_available("victor_postal")
	departures_display.visible = state.data.story.chapter_id == "chapter-07"
	if departures_display.visible:
		var event := "bergdorf-delay" if train_quest.step(self)>=4 else ""
		if displayed_rail_event != event:
			displayed_rail_event = event
			var service: Dictionary = train_quest.Rail.service("re-202",event)
			departures_display.text = "RE 202   Bergdorf   %s   Gleis %d" % [train_quest.Rail.clock(service.departure),service.platform]
	for id in ["elisa_rail","victor_rail"]:
		actors[id].root.visible = friend_target_available(id)
	postal_sign.visible = state.data.story.chapter_id == "chapter-06"
	money.text = "  %d coins     +  %d XP" % [state.data.coins,state.data.xp]
	xp_bar.value = state.data.xp
	mission.text = State.story.current_text(state.data.story)
	chapter_heading.text = "CHAPTER 02  /  THE ANGRY BAKER" if state.data.story.chapter_id == "chapter-02" else "CHAPTER 01  /  A NEW BEGINNING"
	if state.data.story.chapter_id == "chapter-03":
		chapter_heading.text = "CHAPTER 03  /  SHOPPING DISASTER"
	if state.data.story.chapter_id == "chapter-04":
		chapter_heading.text = "CHAPTER 04  /  THE MASTER"
	elif friends_active:
		chapter_heading.text = "CHAPTER 05  /  THE NEW FRIENDS"
	elif state.data.story.chapter_id == "chapter-06":
		chapter_heading.text = "CHAPTER 06  /  THE LOST POSTMAN"
	elif state.data.story.chapter_id == "chapter-07":
		chapter_heading.text = "CHAPTER 07  /  THE MISSING TRAIN"
	elif state.data.story.chapter_id == "chapter-08":
		chapter_heading.text = "CHAPTER 08  /  RAAYAN'S KITCHEN"
	elif state.data.story.chapter_id == "chapter-09":
		chapter_heading.text = "CHAPTER 09  /  WHERE IS TIGER?"
	elif festival.active(self):
		chapter_heading.text = "CHAPTER 10  /  THE TOWN FESTIVAL"
	if is_instance_valid(soup_dish):
		soup_dish.visible = "chapter-08" in state.data.get("completed_chapters",[]) or (state.data.story.chapter_id == "chapter-08" and cooking_quest.stage(self) >= 5)
	actors.elisa_dinner.root.visible = friend_target_available("elisa_dinner")
	var location_names = {"town":"Wortopia · Marktplatz","home":"Lindenhof · Leo's apartment","bakery":"Joseph's bakery","apartment_learning":"Leo's apartment · four rooms","bakery_learning":"Joseph's bakery · Backstube","supermarket":"Regina's supermarket","railway_learning":"Wortopia railway station","school":"German school · John Durairaj","hospital":"Hospital · Doctor Angel","restaurant":"Raayan's restaurant","library":"Wortopia library","post_office":"Post office · David","town_hall":"Town hall · Micheal","clothing_shop":"Clothing shop","workplace":"Workplace · Office","police_station":"Police station · Alex","park":"Town park and streets"}
	location_label.text = location_names.get(room,"Wortopia · "+room.replace("_"," ").capitalize())
	if room == "town" and player.position.z>14:
		location_label.text = "Wortopia · Bahnhof"
	var goal = objective_position()
	var delta = goal-player.position
	navigation.text = "*  Objective  %d m  ·  M opens your town map" % int(Vector2(delta.x,delta.z).length())
	if bakery_quest.active(self) and bakery_quest.step(self) == 3:
		navigation.text = "Basket progress · J opens your order"
	if shopping_quest.active(self) and shopping_quest.step(self) == 3:
		navigation.text = "Shopping list and basket · J"
	festival.update_world(self)

func friend_target_available(id: String) -> bool:
	if id.begins_with("festival-"): return festival.available(self,id)
	if festival.replaces_ordinary_target(self,id): return false
	if id == "tiger" or id == "investigation-alex" or id.begins_with("tiger-") or id.begins_with("clue-") or id.begins_with("witness-"):
		return investigation.available(self,id)
	if id == "elisa_dinner": return state.data.story.chapter_id == "chapter-08" and cooking_quest.stage(self) >= 5
	if id.begins_with("cook-") or id.begins_with("pantry-"): return state.data.story.chapter_id == "chapter-08"
	if id == "rail-board": return state.data.story.chapter_id == "chapter-07"
	if id in ["elisa_rail","victor_rail"]:
		return state.data.story.chapter_id == "chapter-07" and train_quest.step(self) >= 6
	if id.begins_with("rail-platform-"):
		return state.data.story.chapter_id == "chapter-07" and train_quest.step(self) == 5
	if id == "elisa" and state.data.story.chapter_id == "chapter-06":
		return true
	if id in ["david_square","victor_postal","postal-sign"]:
		if state.data.story.chapter_id != "chapter-06":
			return false
		match id:
			"victor_postal": return postal_quest.step(self) == 5 and state.data.postal_quest.asked
			"postal-sign": return postal_quest.step(self) == 2 and state.data.postal_quest.checkpoint == 1
			_: return true
	if id not in ["elisa","victor","victor_park"] and not friendship_quest.LEISURE.has(id):
		return true
	if state.data.story.chapter_id!="chapter-05":
		return false
	var at_park: bool = friendship_quest.step(self)==5 and not state.data.friendship_quest.met_victor
	return (id!="victor_park" or at_park) and (id!="victor" or not at_park)

func objective_position() -> Vector3:
	if festival.active(self): return festival.MAYOR if festival.stage(self) != 6 else festival.ACTORS.john[1]
	if state.data.story.chapter_id == "chapter-09": return investigation.goal(self)
	if state.data.story.chapter_id == "chapter-08": return cooking_quest.goal(self)
	if state.data.story.chapter_id == "chapter-07":
		if train_quest.step(self) in [1,5] and room == "railway_learning":
			return WorldLearning.STATION + Vector3(12,0,6)
		return Vector3(0,0,23) if train_quest.step(self) == 1 or (train_quest.step(self) == 5 and state.data.train_quest.directions) else Vector3(3.2,0,19.5)
	if state.data.story.chapter_id == "chapter-06":
		return postal_quest.objective_position(self)
	if state.data.story.chapter_id=="chapter-05":
		match friendship_quest.step(self):
			1: return friendship_quest.VICTOR
			2: return Vector3(-2 if "friend_book" not in state.data.friendship_quest.seen else 2,0,12)
			5: return friendship_quest.ELISA if state.data.friendship_quest.met_victor else friendship_quest.PARK
			_: return friendship_quest.ELISA
	if grammar_quest.active(self):
		var school: Dictionary = WorldLearning.TOWN_INTERIORS.school
		if grammar_quest.step(self)==4 and not state.data.grammar_quest.field_complete:
			return school.center+Vector3(0,0,8) if room=="school" else Vector3(-9,0,-1)
		return school.center+Vector3(-6,0,8.5) if room=="school" else school.entry
	if shopping_quest.active(self):
		return WorldLearning.SUPERMARKET+Vector3(-5,0,9) if room=="supermarket" else Vector3(-23,0,3)
	if bakery_quest.active(self):
		if room == "bakery_learning":
			return WorldLearning.BAKERY + Vector3(-5,0,6)
		if room == "bakery":
			return Vector3(96,0,-4)
		return Vector3(13,0,-4.5)
	if room == "home":
		if int(state.data.stage)==2:
			for target in targets:
				if target.id in ["bed","table","fridge"] and target.id not in state.data.objects:
					return target.at
		return village.apartment_spawn
	if room == "bakery":
		return Vector3(96,0,-0.8) if int(state.data.stage)==4 else village.bakery_spawn
	return [Vector3(-3.8,0,2.4),Vector3(-13,0,-4.5),Vector3(66,0,-1),Vector3(-9,0,-1),Vector3(13,0,-4.5),Vector3(3,0,4)][int(state.data.stage)]

func resume_game() -> void:
	if not world_ready:
		main_menu()
		return
	end_loading()
	if OS.has_feature("web"): Engine.max_fps = 30 if state.data.graphics_quality == "Low" else 60
	if is_instance_valid(menu_backdrop): menu_backdrop.hide()
	if is_instance_valid(world_backdrop): world_backdrop.show()
	clear_overlay()
	if is_instance_valid(browser_view):
		browser_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	screen = "play"
	hud.show()
	player.enabled = true
	player.set_physics_process(true)
	player.sensitivity = state.data.sensitivity
	player.camera.current = true
	update_hud()
	update_npc_processing()

func checkpoint() -> void:
	state.data.position = [player.position.x,player.position.y,player.position.z]
	state.data.room = room
	state.save()

func restore_position() -> void:
	var p = state.data.position
	var valid_rooms = ["town","home","bakery","apartment_learning","bakery_learning","supermarket","railway_learning"]
	valid_rooms.append_array(WorldLearning.TOWN_INTERIORS.keys())
	room = state.data.room if state.data.room in valid_rooms else "town"
	await ensure_current_area(room)
	player.position = Vector3(float(p[0]),maxf(0.2,float(p[1])),float(p[2]))
	player.set_camera_now()

func start_cinematic() -> void:
	end_loading()
	if OS.has_feature("web"): Engine.max_fps = 30 if state.data.graphics_quality == "Low" else 60
	if is_instance_valid(menu_backdrop): menu_backdrop.hide()
	if is_instance_valid(world_backdrop): world_backdrop.show()
	clear_overlay()
	if is_instance_valid(browser_view):
		browser_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	screen = "cinema"
	hud.hide()
	cinematic_time = 0
	cinema_spoken = false
	room = "town"
	player.position = Vector3(0,0.2,18)
	player.visual.rotation.y = PI
	scene_camera.current = true
	update_npc_processing()
	menu = panel(ui,Rect2(145,546,990,132),Color(0.97,0.94,0.85,0.97))
	cinema_label = text(menu,"",Rect2(25,15,940,80),22)
	button(menu,"Skip arrival  >",Rect2(770,80,195,40),finish_cinematic)

func finish_cinematic() -> void:
	player.position = Vector3(0,0.2,17)
	player.yaw = 0
	player.set_camera_now()
	checkpoint()
	resume_game()
	toast("Monica: Your apartment is Lindenhof 4. Find me by the fountain!")

func _process(delta: float) -> void:
	if browser_test_observation:
		var observed := {"x":player.position.x if is_instance_valid(player) else 0.0,"z":player.position.z if is_instance_valid(player) else 17.0,"screen":screen,"room":room,"nearest":nearest.get("id",""),"title":nearest.get("title",""),"worldReady":world_ready,"loadedAreas":world_learning.built_areas.size(),"vocabularyObjects":vocabulary_objects.size(),"quality":state.data.graphics_quality}
		JavaScriptBridge.eval("window.wortopiaObservation = " + JSON.stringify(observed))
	if not world_ready or screen == "loading": return
	clock += delta
	if OS.has_feature("web") and screen not in ["play","cinema"]: return
	if clock>15 and not performance_reported:
		performance_reported = true
		print("RENDER_METRICS ",JSON.stringify({"fps":Engine.get_frames_per_second(),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"static_memory_mb":Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0,"sun_shadows":sun_light.shadow_enabled}))
	if cat:
		var searching: bool = state.data.story.chapter_id == "chapter-09" and investigation.stage(self) < 7
		cat.visible = not searching or investigation.available(self,"tiger-found")
		if searching: cat.position = investigation.Evidence.GARDEN
		elif is_equal_approx(cat.position.x,investigation.Evidence.GARDEN.x): cat.position = investigation.Evidence.SQUARE
		cat.rotation.y = sin(clock*0.7)*0.4
		cat.position.y = 0.12+maxf(0,sin(clock*2))*0.04
	if screen == "menu" and not OS.has_feature("web"):
		scene_camera.position = Vector3(24+sin(clock*0.07)*3,18,30)
		scene_camera.look_at(Vector3(0,1.5,0))
	if screen == "cinema":
		cinematic_time += delta
		var t = clampf(cinematic_time/12,0,1)
		scene_camera.position = Vector3(19,14,43).lerp(Vector3(6,4.4,22),smoothstep(0,1,t))
		scene_camera.look_at(Vector3(0,1,27).lerp(Vector3(2,1.3,19),t))
		if cinematic_time<4:
			cinema_label.text = "A new town. One suitcase. Approximately three German words.\nLeo has arrived in Wortopia."
		elif cinematic_time<8:
			if not cinema_spoken:
				cinema_spoken = true
				speak("Willkommen in Wortopia!")
			cinema_label.text = "MSD: Willkommen in Wortopia! Der Zug hat heute nur zwei Minuten Verspätung.\nWelcome! The train is only two minutes late today. A personal record."
			var a = find_animator(actors.msd.visual)
			if a.current_animation != "interact-right": a.play("interact-right",0.2)
		else:
			cinema_label.text = "Leo: Zwei ... what?  •  Monica: Lindenhof 4. Keys with me. No elephants, please.\nWASD to walk · Hold right mouse to look · E to meet your neighbours"
			player.animate("emote-no")
		if cinematic_time>13:
			finish_cinematic()
	if screen != "play":
		return
	if room == "home" and player.position.z>5.2:
		teleport(Vector3(-13,0,-2.5),"town")
		return
	if room == "bakery" and player.position.z>5.2:
		teleport(Vector3(13,0,-2.5),"town")
		return
	metrics.append(delta*1000)
	if metrics.size()>1800: metrics.pop_front()
	nearest = {}
	# NPCs and doors should remain comfortably reachable when lower browser
	# frame rates stop the player a little short. Vocabulary objects retain
	# their own tighter interaction_distance below.
	var distance = 3.2
	var previous_focus = focused_vocabulary
	focused_vocabulary = null
	for target in targets:
		if not friend_target_available(target.id):
			continue
		var d = player.position.distance_to(target.at)
		if d<distance:
			distance = d
			nearest = target
	var radius := 12.0 if vocabulary_vision else 2.8
	var low := vocabulary_cell(player.position-Vector3(radius,0,radius))
	var high := vocabulary_cell(player.position+Vector3(radius,0,radius))
	var nearby: Array = []
	for x in range(low.x,high.x+1):
		for z in range(low.y,high.y+1):
			for object in vocabulary_cells.get(Vector2i(x,z),[]):
				var d = player.position.distance_to(object.global_position)
				if vocabulary_vision and d<12.0: nearby.append(object)
				if d < minf(distance,object.interaction_distance):
					distance = d
					focused_vocabulary = object
					nearest = {"id":"vocab:"+object.object_id,"title":object.prompt_title(object.vocabulary_id in state.data.discovered_vocabulary),"at":object.global_position}
	if is_instance_valid(focused_vocabulary) and focused_vocabulary not in nearby: nearby.append(focused_vocabulary)
	for object in visible_vocabulary:
		if object not in nearby: object.set_focused(false)
	for object in nearby:
		object.set_focused(object == focused_vocabulary,vocabulary_vision)
	if previous_focus != focused_vocabulary and is_instance_valid(previous_focus):
		previous_focus.visual.scale = previous_focus.base_scale
	visible_vocabulary = nearby
	prompt.text = nearest.title if not nearest.is_empty() else ""
	prompt_panel.visible = not nearest.is_empty()
	hud_update_time += delta
	if not OS.has_feature("web") or hud_update_time >= 0.1:
		update_hud()
		update_npc_processing()
		hud_update_time = 0.0
	autosave_time += delta
	if autosave_time>10:
		checkpoint()
		autosave_time = 0

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE:
		if screen == "cinema": finish_cinematic()
		elif screen == "play": pause_menu()
		elif screen != "menu" and screen != "loading": resume_game()
	elif screen == "play":
		match event.keycode:
			KEY_E: if not nearest.is_empty(): interact(nearest.id)
			KEY_V:
				vocabulary_vision = not vocabulary_vision
				state.data.vocabulary_vision = vocabulary_vision
				state.save()
				toast("Vocabulary Vision: "+("on" if vocabulary_vision else "off"))
			KEY_TAB: inventory()
			KEY_J: journal()
			KEY_M: town_map()

func toast(message: String) -> void:
	toast_label.text = message
	toast_panel.show()
	var timer = get_tree().create_timer(5)
	timer.timeout.connect(func():
		if is_instance_valid(toast_label) and toast_label.text == message:
			toast_label.text=""
			toast_panel.hide())

func teleport(at: Vector3, next_room: String) -> void:
	await ensure_current_area(next_room)
	player.position = at+Vector3(0,0.2,0)
	room = next_room
	player.yaw = 0
	player.set_camera_now()
	checkpoint()
	resume_game()

func react(id: String, animation: String) -> void:
	if not actors.has(id): return
	var anim = find_animator(actors[id].visual)
	if anim and anim.has_animation(animation):
		anim.play(animation,0.15)
		get_tree().create_timer(2).timeout.connect(func(): if is_instance_valid(anim): anim.play("idle",0.2))

func interact(id: String) -> void:
	if festival.active(self) and festival.interact(self,id): return
	if state.data.story.chapter_id == "chapter-09" and investigation.interact(self,id): return
	if state.data.story.chapter_id == "chapter-08" and cooking_quest.interact(self,id): return
	if state.data.story.chapter_id == "chapter-07" and train_quest.interact(self,id): return
	if state.data.story.chapter_id == "chapter-06" and postal_quest.talk(self,id):
		return
	if id in ["elisa","victor","victor_park"]:
		if state.data.story.chapter_id=="chapter-05":
			friendship_quest.talk(self,id)
		else:
			dialogue(id,"Hallo!","Hello!",[["Bis später!",resume_game]])
		return
	if friendship_quest.LEISURE.has(id):
		if state.data.story.chapter_id=="chapter-05":
			friendship_quest.inspect(self,id)
		else:
			toast(friendship_quest.LEISURE[id])
		return
	if id.begins_with("vocab:"):
		for object in vocabulary_objects:
			if object.object_id == id.trim_prefix("vocab:"):
				inspect_vocabulary_object(object)
				return
	if id.begins_with("enter_location:"):
		var location_id = id.trim_prefix("enter_location:")
		teleport(world_learning.interior_center(location_id)+Vector3(0,0,7),location_id)
		return
	if id.begins_with("exit_location:"):
		var location_id = id.trim_prefix("exit_location:")
		teleport(world_learning.interior_entry(location_id)+Vector3(0,0,2),"town")
		return
	if id.begins_with("mission_location:"):
		var location_id = id.trim_prefix("mission_location:")
		var target = world_learning.mission_word(location_id)
		start_world_mission("location-"+location_id,location_id.replace("_"," ").capitalize()+" discovery",target,"Find and inspect "+target+" in this location.",10)
		return
	match id:
		"monica":
			react(id,"interact-right")
			dialogue(id,"Guten Tag! Ich bin Monica. Hier ist dein Schlüssel. Willkommen zu Hause!","Good day! I'm Monica. Here is your key. Welcome home! And remember: no elephants in the stairwell.",[["Danke, Monica!",func():
				if state.complete_objective("meet-monica"):
					state.learn("der Schlüssel · the key")
				checkpoint()
				resume_game()], ["Practice personal info",func(): open_learning("writing","personal")]])
		"apartment":
			if int(state.data.stage)<1:
				toast("The door is locked. Monica has your keys by the fountain.")
			else:
				state.complete_objective("enter-apartment")
				teleport(village.apartment_spawn,"home")
		"exit_home": teleport(Vector3(-13,0,-2.5),"town")
		"bakery": teleport(village.bakery_spawn,"bakery")
		"exit_bakery": teleport(Vector3(13,0,-2.5),"town")
		"apartment_learning": teleport(WorldLearning.APARTMENT+Vector3(0,0,9),"apartment_learning")
		"exit_apartment_learning": teleport(Vector3(66,0,-1),"home")
		"bakery_learning": teleport(WorldLearning.BAKERY+Vector3(0,0,7),"bakery_learning")
		"exit_bakery_learning": teleport(Vector3(13,0,-2.5),"town")
		"supermarket_learning": teleport(WorldLearning.SUPERMARKET+Vector3(0,0,9),"supermarket")
		"exit_supermarket": teleport(Vector3(-23,0,1),"town")
		"station_learning": teleport(WorldLearning.STATION+Vector3(0,0,7),"railway_learning")
		"exit_station_learning": teleport(Vector3(0,0,20),"town")
		"mission_apartment": start_world_mission("apartment_lamp","John asks: Wo ist die Lampe?","die Lampe","Find and inspect the lamp in one of Leo's rooms.",10)
		"mission_bakery": start_world_mission("bakery_roll","Joseph's order","das Brötchen","Ich möchte ein Brötchen. Find and inspect the bread roll.",10)
		"mission_supermarket": start_world_mission("market_apples","Regina's shopping list","der Apfel","Drei Äpfel: locate the apples and inspect the product.",10)
		"mission_station": start_world_mission("station_ticket","Platform challenge","die Fahrkarte","Find the ticket before the train departs.",10)
		"bed","table","fridge":
			var words = {"bed":"das Bett · the bed","table":"der Tisch · the table","fridge":"der Kühlschrank · the refrigerator"}
			state.learn(words[id])
			if id not in state.data.objects: state.data.objects.append(id)
			if state.data.objects.size()>=3: state.complete_objective("inspect-household")
			checkpoint()
			toast(words[id]+"  —  added to your vocabulary")
		"angel":
			if grammar_quest.active(self) and grammar_quest.step(self)==4:
				grammar_quest.field(self)
				return
			react(id,"interact-left")
			dialogue(id,"Hallo! Ich heiße Angel. Wie heißt du?","Hello! My name is Angel. What's your name? Say: Ich heiße Leo. I have already told the entire street you're here. Twice.",[["Ich heiße Leo. Freut mich!",func():
				state.learn("Hallo · hello")
				state.learn("Ich heiße Leo. · My name is Leo.")
				state.complete_objective("greet-angel")
				checkpoint()
				react("angel","emote-yes")
				resume_game()], ["Practise greetings",func(): open_learning("vocabulary","greetings")]])
		"joseph": bakery_lesson()
		"joseph_workbench":
			if state.data.story.chapter_id == "chapter-02":
				bakery_quest.talk(self)
			else:
				toast("Joseph is sorting orders. Check your journal after Chapter 1.")
		"regina_checkout":
			if state.data.story.chapter_id == "chapter-03":
				shopping_quest.talk(self)
			else:
				toast("Regina is getting the checkout ready.")
		"msd": dialogue(id,"Guten Tag! Der Bahnhof ist hier. Eins, zwei, drei ... Gleis drei!","Hello! The station is here. One, two, three ... platform three! Don't worry, even the pigeons miss their train.",[["Danke!",resume_game],["Train listening",func(): open_learning("listening","travel")]])
		"regina": dialogue(id,"Ein Apfel, eine Banane, ein Brot. Der, die, das — alles frisch!","An apple, a banana, a loaf of bread. Everything fresh! Visit Wortopedia to discover German articles.",[["Bis später!",resume_game],["Shopping practice",func(): open_learning("mini_game","shopping")]])
		"john": dialogue(id,"Hallo, ich bin John. Grammatik ist kein Monster. Höchstens ein sehr kleines Monster mit Tabellen.","Hello, I am John. Ask me about A1 German, or use the reviewed Wortopedia library when offline.",[["Ask John",open_ask_john],["Open grammar library",func(): open_learning("grammar")],["Not now",resume_game]])
		"john_academy":
			if state.data.story.chapter_id=="chapter-04":
				grammar_quest.talk(self)
			else:
				dialogue(id,"Willkommen in der Deutschschule!","Welcome to the Academy.",[["Wortopedia",func(): open_learning("grammar")],["Ask John",open_ask_john]])
		"doctor_angel": dialogue(id,"Guten Tag. Wo tut es weh? Wir üben Körper, Termine und Gesundheit.","Hello. Where does it hurt? Practise body words, appointments, and health with Doctor Angel.",[["Health practice",func(): open_learning("vocabulary","health")],["Danke",resume_game]])
		"raayan": dialogue(id,"Willkommen! Heute kochen wir mit Gemüse. Schneiden, mischen, probieren!","Welcome! Today we cook with vegetables: cut, mix, and taste.",[["Food practice",func(): open_learning("mini_game","food")],["Später",resume_game]])
		"david": dialogue(id,"Ein Brief, eine Postkarte oder ein Paket? Die Marke nicht vergessen!","A letter, postcard, or parcel? Do not forget the stamp.",[["Public vocabulary",func(): open_learning("vocabulary","public")],["Danke",resume_game]])
		"micheal": dialogue(id,"Willkommen im Rathaus. Bitte Name, Adresse und Formular.","Welcome to the town hall. Please provide your name, address, and form.",[["Writing practice",func(): open_learning("writing","personal")],["Danke",resume_game]])
		"alex": dialogue(id,"Was ist passiert? Beschreibe die Person und zeige den Weg auf der Karte.","What happened? Describe the person and show the route on the map.",[["Directions practice",func(): open_learning("reading","travel")],["Danke",resume_game]])
		"tiger":
			toast("Tiger has stolen an imaginary Brötchen. Your actual inventory is safe.")
			var tween = create_tween()
			tween.tween_property(cat,"position",Vector3(6,0.12,6),0.7)
			tween.tween_property(cat,"position",Vector3(3,0.12,4),2)
			get_tree().create_timer(2.1).timeout.connect(func():
				# Tiger's delayed invitation must never replace a newly opened screen.
				if screen == "play" and room == "town":
					open_learning("mini_game","home"))

func add_vocab_object(object_id: String, entry: Dictionary, location_id: String, root: Node3D, visual: Node3D) -> void:
	var component = VocabularyObject.new()
	root.add_child(component)
	component.setup(object_id,entry,location_id,visual)
	var cell := vocabulary_cell(component.global_position)
	if not vocabulary_cells.has(cell): vocabulary_cells[cell] = []
	vocabulary_cells[cell].append(component)
	vocabulary_objects.append(component)

func vocabulary_cell(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x/VOCABULARY_CELL_SIZE),floori(at.z/VOCABULARY_CELL_SIZE))

func inspect_vocabulary_object(object: Node3D) -> void:
	if state.data.story.chapter_id == "chapter-07": train_quest.inspect(self,object)
	var first = state.discover_object(object.object_id,object.vocabulary_id,object.location_id,object.discovery_reward)
	var mission_complete = state.complete_world_mission(object.vocabulary_id)
	clear_overlay(); screen="vocabulary_card"; player.enabled=false; hud.hide()
	var p = panel(ui,Rect2(250,105,780,510),Color(0.97,0.94,0.85,0.98))
	modal = p
	var entry: Dictionary = object.entry
	text(p,"DISCOVERED IN "+object.location_id.replace("_"," ").to_upper(),Rect2(36,28,700,25),13,Color("607068"))
	text(p,str(entry.get("display_german","")),Rect2(36,66,700,58),38)
	text(p,str(entry.get("english","")),Rect2(36,128,700,42),24,Color("8a5a35"))
	var article = str(entry.get("article",""))
	var plural = str(entry.get("plural",""))
	var details = "Article: %s    Plural: %s    Part of speech: %s" % [article if not article.is_empty() else "—",plural if not plural.is_empty() else "not supplied",str(entry.get("part_of_speech","pending"))]
	text(p,details,Rect2(36,184,700,34),16)
	text(p,str(entry.get("example_de",""))+"\n"+str(entry.get("example_en","")),Rect2(36,230,700,100),20)
	var found = state.data.location_discovery.get(object.location_id,[]).size()
	var unique: Array = []
	for candidate in vocabulary_objects:
		if candidate.location_id==object.location_id and candidate.vocabulary_id not in unique: unique.append(candidate.vocabulary_id)
	var reward_text = "Mission complete · +10 XP" if mission_complete else (("New discovery · +%d XP"%object.discovery_reward) if first else "Already discovered · practice without extra XP")
	text(p,reward_text,Rect2(36,342,700,28),17,Color("23704b") if first or mission_complete else Color("607068"))
	text(p,"Location progress: %d / %d vocabulary concepts"%[found,unique.size()],Rect2(36,378,700,28),17)
	button(p,"▶ Pronunciation",Rect2(36,425,210,48),func(): speak(str(entry.get("display_german",""))))
	button(p,"★ Bookmark",Rect2(264,425,190,48),func(): state.toggle_bookmark(object.vocabulary_id); toast("Bookmark updated"))
	button(p,"Continue exploring",Rect2(472,425,270,48),resume_game)
	if state.data.story.chapter_id == "chapter-07" and object.location_id == "railway_station":
		var rail_word: String = entry.get("display_german","")
		if train_quest.step(self) == 3 and rail_word == "der Automat":
			button(p,"Fahrkarte kaufen",Rect2(460,345,280,48),func(): train_quest.tickets(self))
		elif train_quest.step(self) == 2 and rail_word == "der Fahrplan":
			button(p,"Fahrplan lesen",Rect2(460,345,280,48),func(): train_quest.interact(self,"rail-board"))
	bakery_quest.inspect(self,p,str(entry.get("display_german","")),object.location_id)
	shopping_quest.inspect(self,p,str(entry.get("display_german","")),object.location_id)

func start_world_mission(id: String, title: String, target_display: String, instruction: String, reward: int) -> void:
	var entry = curriculum.find_vocabulary(target_display)
	if entry.is_empty(): toast("Mission vocabulary is unavailable."); return
	state.start_world_mission({"id":id,"title":title,"target_id":entry.id,"target_display":entry.display_german,"instruction":instruction,"reward":reward,"location":room})
	var p = overlay(title,"Physical vocabulary mission · progress is saved")
	text(p,instruction,Rect2(30,170,680,90),25)
	text(p,"Target: "+entry.display_german+" · "+entry.english,Rect2(30,280,680,45),21,Color("8a5a35"))
	button(p,"▶ Hear the clue",Rect2(30,350,230,48),func(): speak(instruction))
	button(p,"Start exploring",Rect2(430,350,260,48),resume_game)

func portrait(parent: Control, id: String) -> void:
	var container = SubViewportContainer.new()
	parent.add_child(container)
	container.position = Vector2(22,24)
	container.size = Vector2(130,155)
	var viewport = SubViewport.new()
	container.add_child(viewport)
	viewport.size = Vector2i(130,155)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	var root = Node3D.new()
	viewport.add_child(root)
	var character: Node3D = actors[id].root.duplicate()
	root.add_child(character)
	character.position = Vector3.ZERO
	for label in character.find_children("*","Label3D",true,false):
		label.queue_free()
	for nameplate in character.find_children("Nameplate","MeshInstance3D",true,false):
		nameplate.queue_free()
	var animator = find_animator(character)
	if animator: animator.play("idle")
	var camera = Camera3D.new()
	root.add_child(camera)
	camera.fov = 39
	camera.position = Vector3(0,1.6,2.7)
	camera.look_at(Vector3(0,1.35,0))
	camera.current = true
	var light = DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees = Vector3(-30,-25,0)
	light.light_energy = 2
	var env = WorldEnvironment.new()
	root.add_child(env)
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_energy = 0.8

func dialogue(id: String, german: String, english: String, choices: Array) -> void:
	clear_overlay()
	screen = "dialogue"
	hud.show()
	prompt.text = ""
	hud.hide()
	modal = panel(ui,Rect2(170,360,940,320))
	portrait(modal,id)
	text(modal,actors[id].title.to_upper(),Rect2(178,19,730,28),16)
	text(modal,german,Rect2(178,58,725,83),25)
	if state.data.translation:
		text(modal,english,Rect2(178,147,725,78),17,Color("647260"))
	button(modal,"Listen",Rect2(22,207,130,44),func(): speak(german))
	for i in choices.size():
		var bounds := Rect2(178+i*360,248,345,48)
		if choices.size() > 2:
			bounds = Rect2(178+(i%2)*360,222+floori(i/2.0)*45,345,40)
		button(modal,choices[i][0],bounds,choices[i][1])

func bakery_lesson() -> void:
	react("joseph","interact-right")
	dialogue("joseph","Das Brot = bread. Das Brötchen = bread roll. Ein Brötchen kostet zwei Euro.","Ask politely: Ein Brötchen, bitte. = One bread roll, please. Joseph takes bread very seriously. His hat has its own postcode.",[["I'm ready to order >",bread_challenge]])

func bread_challenge() -> void:
	dialogue("joseph","Guten Morgen! Was möchtest du?","Good morning! What would you like? Order one bread roll politely.",[["Ein Brötchen, bitte.",func():
			state.learn("das Brötchen · bread roll")
			state.learn("das Brot · bread")
			if state.complete_objective("order-bread"):
				checkpoint()
			react("joseph","emote-yes")
			dialogue("joseph","Sehr gut! Ein Brötchen für dich. Willkommen in Wortopia!","Very good! A bread roll for you. Complete Monica, the apartment and Angel first to finish the chapter. Rewards are granted once.",[["Vielen Dank!",resume_game]])],
		["Ich bin ein Brötchen.",func():
			react("joseph","emote-no")
			state.data.mistakes.append("Order: Ein Brötchen, bitte. (I am not a bread roll!)")
			state.save()
			dialogue("joseph","Du BIST ein Brötchen?! Nein, nein! Ein Brötchen, BITTE!","You ARE a bread roll?! Joseph checks his oven, then your face. Try: Ein Brötchen, bitte.",[["Try again",bread_challenge]])]])

func speak(value: String) -> void:
	if OS.has_feature("web"):
		var script = "(()=>{if(!window.speechSynthesis)return false;const u=new SpeechSynthesisUtterance(%s);u.lang='de-DE';u.rate=0.82;speechSynthesis.cancel();speechSynthesis.speak(u);return true;})()" % JSON.stringify(value)
		if not JavaScriptBridge.eval(script): toast("Speech playback is unavailable in this browser.")
	else:
		var voices = DisplayServer.tts_get_voices_for_language("de")
		if voices.size()>0: DisplayServer.tts_speak(value,voices[0],70,1.0,0.85)
		else: toast("No German voice installed. The web edition uses browser speech playback.")

func overlay(title: String, subtitle: String = "") -> Panel:
	clear_overlay()
	screen = "overlay"
	modal = panel(ui,Rect2(270,75,740,570))
	text(modal,title,Rect2(30,24,680,56),34)
	text(modal,subtitle,Rect2(30,89,680,60),18)
	button(modal,"< Return",Rect2(30,496,180,48),resume_game if hud.visible else main_menu)
	return modal

func activity(mode: String) -> void:
	activity_mode = mode
	var titles = {"listening":"Hören · At the bakery","reading":"Lesen · A note from Monica","writing":"Schreiben · Meet Angel"}
	var p = overlay(titles[mode],"Learn first, then try it. No lives lost. Your adventure progress stays safe.")
	screen = "activity"
	var lessons = {"listening":"Learn: das Brot = bread · das Brötchen = bread roll.\nListen to the order, then choose what the customer wants.","reading":"Learn: der Schlüssel = key · der Tisch = table.\nMonica writes: Der Schlüssel liegt auf dem Tisch.\nThe key is on the table.","writing":"Learn: Ich heiße ... = My name is ...\nAngel asks: Wie heißt du? (What's your name?)\nWrite: Ich heiße Leo."}
	text(p,lessons[mode],Rect2(30,154,680,120),23)
	activity_feedback = text(p,"",Rect2(30,397,680,75),18)
	if mode=="listening":
		button(p,"Audio Play the order",Rect2(30,282,270,46),func():
			var audio = AudioStreamPlayer.new()
			add_child(audio)
			if ResourceLoader.exists("res://assets/audio/order.mp3"):
				audio.stream = load("res://assets/audio/order.mp3")
				audio.finished.connect(audio.queue_free)
				audio.play()
			else:
				audio.queue_free()
				speak("Ein Brötchen, bitte."))
		button(p,"A bread roll",Rect2(30,340,320,46),func(): mark_activity(true))
		button(p,"Three apples",Rect2(370,340,320,46),func(): mark_activity(false))
	elif mode=="reading":
		text(p,"Where is the key?",Rect2(30,278,660,40),24)
		button(p,"On the table",Rect2(30,340,320,46),func(): mark_activity(true))
		button(p,"In the fridge",Rect2(370,340,320,46),func(): mark_activity(false))
	else:
		input_answer = LineEdit.new()
		p.add_child(input_answer)
		input_answer.position = Vector2(30,294)
		input_answer.size = Vector2(450,52)
		input_answer.placeholder_text = "Ich heiße ..."
		input_answer.add_theme_font_size_override("font_size",22)
		button(p,"Check >",Rect2(500,294,190,52),check_writing)
		input_answer.text_submitted.connect(func(_value): check_writing())
	button(p,"Switch mode",Rect2(500,496,190,48),func(): session_kind="switch"; mood_screen())

func check_writing() -> void:
	var value = input_answer.text.strip_edges().to_lower().replace("ß","ss").trim_suffix(".")
	mark_activity(value == "ich heisse leo")

func mark_activity(correct: bool) -> void:
	if correct:
		var first = state.finish_activity(activity_mode)
		activity_feedback.text = "OK Sehr gut! +15 XP. Your progress is saved." if first else "OK Correct again! This activity's reward is already collected."
	else:
		activity_feedback.text = "Try again. Read the example above, or play the audio once more."
		var note = activity_mode+": review the lesson example"
		if note not in state.data.mistakes: state.data.mistakes.append(note)
		state.save()

func inventory() -> void:
	var p = overlay("Your travel bag","Little things, big beginnings.")
	for i in state.data.items.size():
		var card = panel(p,Rect2(30,155+i*100,680,86),Color("e2e5cf"))
		var icon = preload("res://scripts/LearningIcon.gd").new()
		icon.kind = [7,6,8][mini(i,2)]
		icon.position = Vector2(18,13)
		card.add_child(icon)
		text(card,state.data.items[i].get_slice(":",1).strip_edges(),Rect2(100,20,550,48),25)

func journal() -> void:
	var chapter: Dictionary = State.story.chapters[state.data.story.chapter_id]
	var p = overlay("Quest and discovery journal",chapter.title)
	var result = ""
	for objective in chapter.objectives:
		result += ("OK  " if objective.id in state.data.story.completed_objectives else "o  ")+objective.text+"\n"
	var history := ""
	for chapter_id in state.data.get("completed_chapters",[]):
		history += "Chapter %d completed\n" % int(chapter_id.get_slice("-",1))
	result = history + result
	var next: String = chapter.get("unlocks","")
	var can_start_next: bool = State.story.chapters.has(next) and next in state.data.story.unlocked_chapters
	if can_start_next:
		button(p,"Start Chapter %d" % int(next.get_slice("-",1)),Rect2(415,496,285,48),func():
			if state.activate_chapter(next):
				checkpoint()
				update_hud()
				journal())
	if state.data.story.chapter_id == "chapter-02":
		if not can_start_next:
			button(p,"Practice bakery listening",Rect2(395,496,305,48),func(): open_learning("listening","food"))
		if "chapter-02" in state.data.completed_chapters:
			result += "\nChapter 3 unlocked. Start whenever you are ready.\n"
		elif bakery_quest.step(self) >= 3:
			result += "\n" + bakery_quest.CUSTOMER + "\n" + bakery_quest.summary(state.data.bakery_quest.basket) + "\n"
		else:
			result += "\nReach Joseph through the expanded bakery entrance.\n"
	if state.data.story.chapter_id == "chapter-03":
		button(p,"Shopping practice",Rect2(220,496,170,48),func(): open_learning("mini_game","shopping"))
		if not can_start_next:
			button(p,"Food listening",Rect2(400,496,148,48),func(): open_learning("listening","food"))
			button(p,"Numbers",Rect2(558,496,142,48),func(): open_learning("vocabulary","numbers"))
		if shopping_quest.step(self) >= 3:
			result += "\nEinkaufsliste\n" + shopping_quest.LIST + "\n" + shopping_quest.summary(state.data.shopping_quest.basket) + "\n"
			button(p,"Listen to list",Rect2(490,90,210,39),func(): speak(shopping_quest.LIST))
		if "chapter-03" in state.data.completed_chapters:
			result += "\nChapter 4 unlocked · The Master.\n"
	if state.data.story.chapter_id=="chapter-04":
		button(p,"Wortopedia",Rect2(235,496,210,48),func(): open_learning("grammar"))
		if not can_start_next:
			button(p,"Ask John",Rect2(490,496,210,48),open_ask_john)
		if "chapter-04" in state.data.completed_chapters:
			result += "\nChapter 5 unlocked · The New Friends.\n"
		elif grammar_quest.step(self)==4 and state.data.grammar_quest.field_complete:
			result += "\nAngel answered. Return to John.\n"
	if state.data.story.chapter_id=="chapter-05":
		button(p,"Leisure practice",Rect2(230,496,220,48),func(): open_learning("vocabulary","hobbies"))
		if not can_start_next:
			button(p,"Ask John",Rect2(485,496,215,48),func():
				open_ask_john()
				modal.preset("When do I use am and um? What does halb vier mean?"))
		if not state.data.friendship_quest.meeting.is_empty():
			result += "\nCafé · %s · 15:30\n" % state.data.friendship_quest.meeting.day
		if "chapter-05" in state.data.completed_chapters:
			result += "\nChapter 6 unlocked · The Lost Postman.\n"
	if state.data.story.chapter_id == "chapter-06":
		button(p,"Public places",Rect2(230,496,220,48),func(): open_learning("vocabulary","public"))
		button(p,"Postal notes",Rect2(245,91,136,38),func(): postal_quest.field_notes(self))
		button(p,"Numbers",Rect2(390,91,136,38),func(): open_learning("vocabulary","numbers"))
		button(p,"Town listening",Rect2(535,91,165,38),func(): open_learning("listening","public"))
		if not can_start_next:
			button(p,"Ask John",Rect2(485,496,215,48),func():
				open_ask_john()
				modal.preset("How do I write a German address? What does geradeaus mean?"))
		if postal_quest.step(self) >= 4:
			result += "\nPOST · 00006 Lindenhof (fictional)\n"
			for mail in postal_quest.Route.NORMAL:
				var status := "Delivered" if mail in state.data.postal_quest.completed else "Pending"
				result += "%s · %s\n" % [postal_quest.description(mail),status]
			var postal_step: int = postal_quest.step(self)
			if postal_step == 5 and state.data.postal_quest.checkpoint == 1:
				result += "Pending · Das Paket ist für Victor. Er wartet im Park.\n"
			elif postal_step >= 6:
				result += "Delivered · das Paket · Victor · Parkweg 2\n"
		if "chapter-06" in state.data.completed_chapters:
			result += "\nChapter 7 unlocked · The Missing Train.\n"
	if state.data.story.chapter_id == "chapter-07":
		result += "\n"+train_quest.board(self)+"\n"
		for word in train_quest.WORDS:
			result += ("✓ " if word in state.data.train_quest.seen else "○ ")+word+"  "
		if train_quest.step(self) >= 4: result += "\nFahrkarte · 3 Personen · Bergdorf · Samstag · 13,50 €\n"
		result += "\nREISENOTIZEN\nDer Fahrgast wartet auf dem Bahnsteig. Der Zug steht auf dem Gleis. Der Schaffner kontrolliert die Fahrkarte (das Ticket). Der Fahrkartenautomat verkauft Fahrkarten. Der Bus hält an der Haltestelle.\n"
		result += "\nWann fährt der Zug ab? Wann kommt er an? Muss ich umsteigen? Hat der Zug Verspätung? Wie viel kostet die Fahrkarte?\n"
		result += "\n10:15 = Viertel nach zehn · 10:30 = halb elf · 10:45 = Viertel vor elf. 14:30 Uhr ist halb drei am Nachmittag.\n"
		result += "\nIch möchte eine Fahrkarte nach Bergdorf. Eine einfache Fahrt, bitte. Hin und zurück, bitte. Kann ich bar bezahlen? Mit Karte, bitte.\n"
		if state.data.translation:
			result += "\nA platform is where passengers wait. A track is where the train runs. A one-way ticket is for the outward journey. A return ticket covers both directions. In halb elf the named hour is the next one.\n"
		button(p,"Time",Rect2(340,91,130,38),func(): open_learning("vocabulary","numbers"))
		button(p,"Grammar",Rect2(480,91,180,38),func(): open_learning("grammar"))
		button(p,"Train listening",Rect2(220,496,185,48),func(): open_learning("listening","travel"))
		if not can_start_next:
			button(p,"Ask John",Rect2(485,496,215,48),func():
				open_ask_john()
				modal.preset("Why does abfahren become fährt ab?"))
	if state.data.story.chapter_id == "chapter-08":
		result += cooking_quest.journal(self,p,can_start_next)
	if state.data.story.chapter_id == "chapter-09":
		result += "\n"+investigation.notes(self)+"\n"
		button(p,"Wortopedia",Rect2(475,91,180,38),func(): open_learning("grammar"))
		if not can_start_next:
			button(p,"Ask John",Rect2(490,496,210,48),func():
				open_ask_john()
				modal.preset("How do I describe a cat in German?"))
	if festival.active(self):
		result += "\n"+festival.notes(self)+"\n"
		button(p,"Academy",Rect2(230,496,180,48),func(): open_learning())
		button(p,"Ask John",Rect2(480,496,215,48),func():
			open_ask_john()
			modal.preset("How do I invite someone to a festival?"))
		if festival.Tasks.campaign_complete(state.data.completed_chapters):
			result = "A1 Storyline Completed · Chapter 11 is a future update.\n"+result
	result += "\nLOCATION DISCOVERY\n"
	var journal_locations = ["apartment_living","apartment_bedroom","apartment_kitchen","apartment_bathroom","bakery","supermarket","railway_station"]
	journal_locations.append_array(WorldLearning.TOWN_INTERIORS.keys())
	for location in journal_locations:
		var found = state.data.location_discovery.get(location,[]).size()
		result += "%s  %d / %d\n" % [location.replace("_"," ").capitalize(),found,world_learning.location_counts.get(location,0)]
	var active: Dictionary = state.data.get("current_world_mission",{})
	if not active.is_empty(): result += "\nACTIVE: "+str(active.get("instruction",""))
	var scroll = ScrollContainer.new()
	p.add_child(scroll)
	scroll.position = Vector2(30,145)
	scroll.size = Vector2(680,330)
	var journal_text = text(scroll,result,Rect2(0,0,650,510),16)
	journal_text.custom_minimum_size = Vector2(650,510)

func town_map() -> void:
	var p = overlay("Around the neighbourhood","North is up · the station is south · follow the objective distance on your HUD.")
	text(p,"LINDENSTRASSE       │       GASTHOF\n\nLINDENHOF 4      ──  SQUARE  ──      BAKERY\nLeo's apartment       ⛲ Monica              Joseph\n       Angel               │\nREGINAS MARKT     │               TOWN PARK\n                              │\n                      BAHNHOF · MSD",Rect2(30,160,680,320),23)

func wortopedia() -> void:
	var p = overlay("Wortopedia","A1 field notes · Learn the noun together with its article.")
	var notes = RichTextLabel.new()
	p.add_child(notes)
	notes.position = Vector2(30,151)
	notes.size = Vector2(680,330)
	notes.add_theme_color_override("default_color",Color("24483d"))
	notes.add_theme_font_override("normal_font",ui.theme.default_font)
	notes.add_theme_font_size_override("normal_font_size",20)
	notes.selection_enabled = true
	notes.scroll_active = true
	notes.text = "DER · masculine        DIE · feminine        DAS · neuter\nder Tisch · table       die Tür · door           das Bett · bed\nder Schlüssel · key                             das Brot · bread\n\nHallo! · Hello!     Guten Tag! · Good day!\nIch heiße Leo. · My name is Leo.\nEin Brötchen, bitte. · One bread roll, please.\nEins, zwei, drei · one, two, three\n\nCollected story words: %d    Learning records: %d\nMistakes saved: %d" % [state.data.vocabulary.size(),state.data.learning.size(),state.data.mistakes.size()]
	if screen == "overlay" and not hud.visible:
		button(p,"Main menu",Rect2(500,496,190,48),main_menu)

func settings() -> void:
	var p = overlay("Make yourself comfortable","Camera and learning preferences are saved on this device.")
	text(p,"Graphics quality",Rect2(30,150,260,36),22)
	var quality = OptionButton.new()
	p.add_child(quality)
	quality.position = Vector2(300,145)
	quality.size = Vector2(380,46)
	for value in ["Low · 50% · AA off · 30 FPS","Medium · 75% · AA off","High · 87.5% · 2× MSAA + shadows"]:
		quality.add_item(value)
	quality.select(["Low","Medium","High"].find(str(state.data.get("graphics_quality","Medium"))))
	quality.item_selected.connect(func(index): apply_graphics_quality(["Low","Medium","High"][index]))
	text(p,"Web caps: 800×450 / 1280×720 / 1600×900. UI stays full resolution; TAA, FSR, motion blur and depth of field are off.",Rect2(30,194,660,44),14)
	text(p,"Mouse sensitivity",Rect2(30,238,660,36),22)
	var slider = HSlider.new()
	p.add_child(slider)
	slider.position = Vector2(30,276)
	slider.size = Vector2(650,40)
	slider.min_value = 0.001
	slider.max_value = 0.008
	slider.step = 0.0005
	slider.value = state.data.sensitivity
	slider.value_changed.connect(func(value): state.data.sensitivity=value; state.save())
	var toggle = CheckButton.new()
	p.add_child(toggle)
	toggle.position = Vector2(30,332)
	toggle.text = "Show English dialogue translations"
	toggle.button_pressed = state.data.translation
	toggle.toggled.connect(func(value): state.data.translation=value; state.save())
	var shadows = CheckButton.new()
	p.add_child(shadows)
	shadows.position = Vector2(30,382)
	shadows.text = "Detailed sun shadows (custom override)"
	shadows.button_pressed = bool(state.data.sun_shadows)
	shadows.toggled.connect(func(value):
		if is_instance_valid(sun_light): sun_light.shadow_enabled=value
		state.data.sun_shadows=value
		state.save())
	text(p,"Learning text size",Rect2(30,427,220,34),20)
	var text_size = HSlider.new()
	p.add_child(text_size)
	text_size.position = Vector2(260,424)
	text_size.size = Vector2(420,38)
	text_size.min_value = 0.85; text_size.max_value = 1.35; text_size.step = 0.05
	text_size.value = state.data.text_scale
	text_size.value_changed.connect(func(value): state.data.text_scale=value; state.save())
	button(p,"Main menu",Rect2(500,496,190,48),main_menu)

func credits() -> void:
	var p = overlay("A town made to be shared","Wortopia · German A1–A2 adventure  /  v"+VERSION)
	text(p,"3D assets: Kenney · Fantasy Town Kit 2.0\nCharacters: Kenney · Mini Characters 2.0\nBoth packs are CC0. Source and licence files are included.\n\nEngine: Godot 4.7.2 · MIT licence\nGerman audio: original Wortopia scripts rendered as reusable TTS assets.\n\nJohn presents a static reviewed grammar library, not an AI chatbot.\nSpeaking, Ask John AI tutoring and the remaining story chapters are future features.",Rect2(30,160,680,320),19)
	button(p,"Main menu",Rect2(500,496,190,48),main_menu)

func pause_menu() -> void:
	checkpoint()
	var p = overlay("A moment to breathe","Progress autosaves every ten seconds and at each story checkpoint.")
	button(p,"Save checkpoint",Rect2(30,170,320,50),func(): checkpoint(); toast("Checkpoint saved."))
	button(p,"Load checkpoint",Rect2(380,170,320,50),func(): if state.load_save(): await restore_position(); resume_game())
	button(p,"Learning modes",Rect2(30,240,320,50),func(): session_kind="switch"; mood_screen())
	button(p,"Wortopedia",Rect2(380,240,320,50),func(): open_learning("grammar"))
	button(p,"Settings",Rect2(30,310,320,50),settings)
	button(p,"Main menu",Rect2(380,310,320,50),main_menu)

func qa_capture(name: String) -> void:
	await get_tree().create_timer(0.35).timeout
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var path = ProjectSettings.globalize_path("res://../evidence/after-"+name+".png")
	get_viewport().get_texture().get_image().save_png(path)
	print("SCREENSHOT "+path)

func qa_learning_suite() -> void:
	await get_tree().create_timer(3).timeout
	open_learning()
	await qa_capture("academy-home")
	var learning = modal
	learning.start_session("listening","food",5)
	await qa_capture("academy-listening")
	learning.start_session("grammar","",10)
	await qa_capture("academy-grammar")
	learning.show_dashboard()
	await qa_capture("mein-deutsch")
	resume_game()
	player.position = Vector3(-3.8,0.2,4.2)
	player.yaw = 0
	player.set_camera_now()
	await get_tree().create_timer(0.5).timeout
	await qa_capture("readable-nameplate")
	print("QA_LEARNING_COMPLETE")
	get_tree().quit()

func qa_suite() -> void:
	await get_tree().create_timer(3).timeout
	await qa_capture("main-menu")
	mood_screen()
	await qa_capture("mood")
	resume_game()
	scene_camera.current = true
	scene_camera.position = Vector3(16,11,40)
	scene_camera.look_at(Vector3(0,1.5,29))
	await qa_capture("railway-station")
	resume_game()
	for shot in [["station",Vector3(0,0.2,18),0.0],["town-square",Vector3(0,0.2,8),0.0],["residential",Vector3(-13,0.2,0),0.0],["leo",Vector3(4,0.2,5),PI],["monica",Vector3(-3.8,0.2,5),0.0],["angel",Vector3(-9,0.2,2),0.0]]:
		player.position = shot[1]
		player.yaw = shot[2]
		player.set_camera_now()
		await get_tree().create_timer(0.5).timeout
		await qa_capture(shot[0])
	teleport(village.apartment_spawn,"home")
	await get_tree().create_timer(0.5).timeout
	await qa_capture("apartment")
	teleport(village.bakery_spawn,"bakery")
	await get_tree().create_timer(0.5).timeout
	await qa_capture("bakery")
	bakery_lesson()
	await qa_capture("joseph-dialogue")
	activity("listening")
	await qa_capture("listening")
	wortopedia()
	await qa_capture("wortopedia")
	print("QA_SCREENSHOTS_COMPLETE")
	get_tree().quit()

func qa_v031_suite() -> void:
	await get_tree().create_timer(3).timeout
	resume_game()
	for shot in [["v031-apartment",WorldLearning.APARTMENT+Vector3(0,0,9),"apartment_learning"],["v031-bakery",WorldLearning.BAKERY+Vector3(0,0,7),"bakery_learning"],["v031-supermarket",WorldLearning.SUPERMARKET+Vector3(0,0,9),"supermarket"],["v031-station",WorldLearning.STATION+Vector3(0,0,7),"railway_learning"]]:
		teleport(shot[1],shot[2])
		player.yaw=0; player.pitch=-0.42; player.set_camera_now()
		await get_tree().create_timer(0.7).timeout
		await qa_capture(shot[0])
	teleport(WorldLearning.APARTMENT+Vector3(-10,0,-6),"apartment_learning")
	await get_tree().create_timer(0.5).timeout
	if vocabulary_objects.size()>0:
		player.position=vocabulary_objects[0].global_position+Vector3(0,0,2)
		player.set_camera_now()
		await get_tree().create_timer(0.5).timeout
		await qa_capture("v031-object-prompt")
	if vocabulary_objects.size()>0: inspect_vocabulary_object(vocabulary_objects[0])
	await qa_capture("v031-discovery-card")
	print("QA_V031_COMPLETE objects=",vocabulary_objects.size())
	get_tree().quit()

func qa_v040_suite() -> void:
	await get_tree().create_timer(3).timeout
	resume_game()
	for location_id in WorldLearning.TOWN_INTERIORS:
		teleport(world_learning.interior_center(location_id)+Vector3(0,0,7),location_id)
		player.yaw=0; player.pitch=-0.42; player.set_camera_now()
		await get_tree().create_timer(0.55).timeout
		await qa_capture("v040-"+location_id)
	print("QA_V040_COMPLETE objects=",vocabulary_objects.size()," locations=",WorldLearning.TOWN_INTERIORS.size())
	get_tree().quit()
