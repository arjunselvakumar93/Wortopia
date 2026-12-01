extends SpringArm3D

@export var follow_distance = 5.0
@export var height_offset = 2.0
@export var look_ahead = 1.5
@export var rotation_speed = 8.0
@export var smooth_distance = 0.1

@onready var camera = $Camera3D
var target_player: CharacterBody3D
var mouse_sensitivity = 0.003

func _ready():
	# Find the player
	target_player = get_tree().root.get_child(0).get_node_or_null("Town/Leo")
	if not target_player:
		push_error("Could not find player node")

	# Set initial position
	spring_length = follow_distance
	top_level = true

func _physics_process(delta):
	if not target_player:
		return

	# Update camera position based on player
	var target_pos = target_player.global_position + Vector3(0, height_offset, 0)
	global_position = global_position.lerp(target_pos, smooth_distance)

	# Handle mouse input for camera rotation
	if Input.is_action_pressed("ui_right_click"):
		var mouse_delta = get_viewport().get_mouse_velocity()
		rotation.y -= mouse_delta.x * mouse_sensitivity * delta
		rotation.x -= mouse_delta.y * mouse_sensitivity * delta
		rotation.x = clamp(rotation.x, -PI/4, PI/3)
	else:
		# Auto-orient behind player
		var target_rotation = atan2(target_player.transform.basis.z.x, target_player.transform.basis.z.z)
		rotation.y = lerp_angle(rotation.y, target_rotation + PI, rotation_speed * delta)

func focus_on(node: Node3D, duration: float = 1.0):
	# Cinematic camera focus (for cutscenes)
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_INOUT)
	tween.tween_property(self, "global_position", node.global_position + Vector3(0, height_offset, 3), duration)
