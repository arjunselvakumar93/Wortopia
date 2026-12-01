extends CharacterBody3D

@export var speed = 5.0
@export var sprint_speed = 8.0
@export var rotation_speed = 8.0
@export var animation_blend_position = 0.0

@onready var animation_player = $AnimationPlayer
@onready var animation_tree = $AnimationTree
@onready var animation_state = animation_tree.get("parameters/playback")

var current_speed = speed
var is_moving = false
var facing_direction = Vector3.FORWARD

func _ready():
	if animation_tree:
		animation_tree.active = true

func _physics_process(delta):
	# Get input
	var input_vector = Vector3.ZERO

	if Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_w"):
		input_vector.z -= 1
	if Input.is_action_pressed("ui_down") or Input.is_action_pressed("ui_s"):
		input_vector.z += 1
	if Input.is_action_pressed("ui_left") or Input.is_action_pressed("ui_a"):
		input_vector.x -= 1
	if Input.is_action_pressed("ui_right") or Input.is_action_pressed("ui_d"):
		input_vector.x += 1

	input_vector = input_vector.normalized()

	# Check if sprinting
	var is_sprinting = Input.is_action_pressed("ui_shift")
	current_speed = sprint_speed if is_sprinting else speed

	# Calculate velocity
	is_moving = input_vector.length() > 0

	if is_moving:
		facing_direction = input_vector
		velocity.x = input_vector.x * current_speed
		velocity.z = input_vector.z * current_speed

		# Smooth rotation towards movement direction
		var target_angle = atan2(input_vector.x, input_vector.z)
		var current_angle = atan2(transform.basis.z.x, transform.basis.z.z)
		var angle_diff = angle_difference(current_angle, target_angle)
		rotate_y(angle_diff * rotation_speed * delta)

		# Update animation
		if animation_state:
			animation_state.travel("Walk" if not is_sprinting else "Run")
			animation_blend_position = 1.0 if is_sprinting else 0.5
	else:
		velocity.x = 0
		velocity.z = 0
		if animation_state:
			animation_state.travel("Idle")

	# Keep Y velocity for gravity
	velocity.y -= 9.8 * delta
	move_and_slide()

func angle_difference(from: float, to: float) -> float:
	var diff = fmod(to - from, TAU)
	if diff > PI:
		diff -= TAU
	elif diff < -PI:
		diff += TAU
	return diff

func interact():
	# Raycast in front of player for NPCs/objects
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(
		global_position + Vector3(0, 1, 0),
		global_position + (transform.basis.z * 3.0) + Vector3(0, 1, 0)
	)
	var result = space_state.intersect_ray(query)

	if result:
		if "interact" in result.collider:
			result.collider.interact()
