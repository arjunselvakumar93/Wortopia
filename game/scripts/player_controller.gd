extends CharacterBody2D

## Player movement and animation controller
class_name PlayerController

@export var speed: float = 100.0
@export var animation_speed: float = 10.0

var is_moving: bool = false
var last_direction: Vector2 = Vector2(0, -1)

@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D

func _ready() -> void:
	if not animated_sprite:
		animated_sprite = AnimatedSprite2D.new()
		add_child(animated_sprite)
	if not collision_shape:
		collision_shape = CollisionShape2D.new()
		add_child(collision_shape)

func _physics_process(delta: float) -> void:
	var input_vector = Vector2.ZERO
	input_vector.x = Input.get_axis("ui_left", "ui_right")
	input_vector.y = Input.get_axis("ui_up", "ui_down")

	if input_vector != Vector2.ZERO:
		is_moving = true
		last_direction = input_vector.normalized()
		play_animation(last_direction)
	else:
		is_moving = false
		play_idle_animation(last_direction)

	velocity = input_vector.normalized() * speed
	move_and_slide()

func play_animation(direction: Vector2) -> void:
	if direction.length() == 0:
		return

	# Determine animation based on direction
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			if animated_sprite:
				animated_sprite.animation = "walk_right"
		else:
			if animated_sprite:
				animated_sprite.animation = "walk_left"
	else:
		if direction.y > 0:
			if animated_sprite:
				animated_sprite.animation = "walk_down"
		else:
			if animated_sprite:
				animated_sprite.animation = "walk_up"

func play_idle_animation(direction: Vector2) -> void:
	if direction.length() == 0:
		direction = Vector2(0, -1)

	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			if animated_sprite:
				animated_sprite.animation = "idle_right"
		else:
			if animated_sprite:
				animated_sprite.animation = "idle_left"
	else:
		if direction.y > 0:
			if animated_sprite:
				animated_sprite.animation = "idle_down"
		else:
			if animated_sprite:
				animated_sprite.animation = "idle_up"
