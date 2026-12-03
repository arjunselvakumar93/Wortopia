extends CharacterBody3D

var game: Node3D
var visual: Node3D
var animator: AnimationPlayer
var pivot: Node3D
var arm: SpringArm3D
var camera: Camera3D
var yaw = 0.0
var pitch = -0.32
var enabled = false
var sensitivity = 0.003
var last_animation = ""

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape = CollisionShape3D.new()
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.65
	shape.shape = capsule
	shape.position.y = 0.85
	add_child(shape)
	visual = game.make_character("character-male-d",self,Vector3.ZERO,1.9)
	visual.rotation.y = PI
	# Recolour the imported outfit and soften facial hair for Leo's younger
	# adventurer design, retaining the source rig and all animation clips.
	for part in visual.find_children("*","MeshInstance3D",true,false):
		var shader = Shader.new()
		var body = part.mesh.resource_name.contains("body") or part.name.to_lower().contains("body")
		shader.code = "shader_type spatial; uniform sampler2D atlas : source_color, filter_nearest; varying vec3 local_p; void vertex(){local_p=VERTEX;} void fragment(){vec3 c=texture(atlas,UV).rgb; " + ("if(c.r<0.35 && c.g<0.35 && c.b<0.35 && local_p.y>0.09){c=local_p.y>0.19?vec3(0.13,0.43,0.65):vec3(0.18,0.27,0.38);}" if body else "if(c.r<0.35 && c.g<0.35 && c.b<0.35 && local_p.y<0.49 && local_p.z>0.10 && abs(local_p.x)<0.14){c=texture(atlas,vec2(0.1875,0.5625)).rgb;}") + " ALBEDO=c; ROUGHNESS=0.9;}"
		var costume = ShaderMaterial.new()
		costume.shader = shader
		costume.set_shader_parameter("atlas",load("res://assets/kenney/characters/Textures/colormap.png"))
		part.material_override = costume
	game.village.contact_shadow(self,Vector3(0,0.13,0),0.48)
	# A small canvas backpack and shoulder straps distinguish Leo's silhouette.
	game.village.box(visual,Vector3(0,0.42,-0.22),Vector3(0.28,0.32,0.15),Color("a46a42"))
	game.village.box(visual,Vector3(0.43,0.2,0),Vector3(0.25,0.3,0.15),Color("b5844d"))
	for x in [0.37,0.49]:
		game.village.box(visual,Vector3(x,0.38,0),Vector3(0.025,0.08,0.025),Color("6c5948"))
	game.village.box(visual,Vector3(0.43,0.42,0),Vector3(0.14,0.025,0.025),Color("6c5948"))
	animator = game.find_animator(visual)
	pivot = Node3D.new()
	game.add_child(pivot)
	arm = SpringArm3D.new()
	arm.spring_length = 6.5
	arm.margin = 0.25
	arm.collision_mask = 1
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	camera = Camera3D.new()
	camera.fov = 58
	camera.near = 0.08
	camera.far = 180.0
	arm.add_child(camera)
	# Large floor bodies can collapse a downward-facing SpringArm and place the
	# camera inside the terrain. Walls remain collision obstacles; floors are
	# explicitly excluded by Village to prevent the green-viewport obstruction.
	for body in game.get_tree().get_nodes_in_group("camera_floor"):
		if body is CollisionObject3D: arm.add_excluded_object(body.get_rid())
	# Baked scenes predate the group metadata. Detect only broad, thin floor
	# shapes; ordinary walls and furniture remain valid camera obstacles.
	for body in game.find_children("*","StaticBody3D",true,false):
		for collision in body.find_children("*","CollisionShape3D",true,false):
			if collision.shape is BoxShape3D:
				var size: Vector3 = collision.shape.size
				if size.y <= 0.8 and size.x >= 10.0 and size.z >= 10.0:
					arm.add_excluded_object(body.get_rid())
					break
	set_camera_now()

func set_camera_now() -> void:
	if pivot:
		pivot.global_position = global_position + Vector3(0,2.1,0)
		pivot.rotation = Vector3(pitch,yaw,0)

func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if event.pressed else Input.MOUSE_MODE_VISIBLE
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			arm.spring_length = maxf(3.0,arm.spring_length-0.5)
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			arm.spring_length = minf(10.0,arm.spring_length+0.5)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * sensitivity
		pitch = clampf(pitch-event.relative.y*sensitivity,-0.85,0.12)

func animate(anim: String) -> void:
	if animator and anim != last_animation and animator.has_animation(anim):
		animator.play(anim,0.18)
		last_animation = anim

func _physics_process(delta: float) -> void:
	var direction = Vector3.ZERO
	var running = false
	if enabled:
		var horizontal = float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
		var vertical = float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
		direction = Vector3(horizontal,0,vertical).rotated(Vector3.UP,yaw).normalized()
		running = Input.is_physical_key_pressed(KEY_SHIFT)
	var speed = 5.3 if running else 3.2
	velocity.x = move_toward(velocity.x,direction.x*speed,14*delta) if enabled else 0.0
	velocity.z = move_toward(velocity.z,direction.z*speed,14*delta) if enabled else 0.0
	velocity.y = -0.2 if is_on_floor() else velocity.y-20*delta
	move_and_slide()
	if direction.length_squared() > 0.01:
		visual.rotation.y = lerp_angle(visual.rotation.y,atan2(direction.x,direction.z),1-exp(-12*delta))
		animate("sprint" if running else "walk")
	else:
		if game.screen != "cinema":
			animate("idle")
	pivot.global_position = pivot.global_position.lerp(global_position+Vector3(0,2.1,0),1-exp(-9*delta))
	pivot.rotation = Vector3(pitch,yaw,0)
	# Last-resort recovery for corrupted/saved views that place the camera
	# beneath the walkable surface. The next frame restores normal collision.
	arm.collision_mask = 0 if camera.global_position.y < 0.12 else 1
	if global_position.y < -10:
		game.teleport(Vector3(0,1,15),"town")
