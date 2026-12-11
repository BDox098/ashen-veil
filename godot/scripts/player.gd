extends CharacterBody2D
class_name AshenPlayer

@export var move_speed: float = 178.0
@export var acceleration: float = 1050.0
@export var friction: float = 1250.0

var facing := Vector2(0.0, 1.0)
var touch_input := Vector2.ZERO
var visual_sprite: Sprite2D
var ground_shadow: Polygon2D
var animation_clock: float = 0.0
var step_phase: float = 0.0
var is_moving: bool = false
# Keep the sprite's feet aligned with the CharacterBody2D ground point.
var base_sprite_position := Vector2(0.0, -46.5)
var base_sprite_scale := Vector2(0.58, 0.58)

func set_touch_input(value: Vector2) -> void:
	touch_input = value.limit_length(1.0)

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_input.length_squared() > 0.001:
		input_vector = touch_input
	input_vector = input_vector.limit_length(1.0)
	var iso_input := Vector2((input_vector.x - input_vector.y) * 0.72, (input_vector.x + input_vector.y) * 0.36)
	is_moving = iso_input.length_squared() > 0.001
	if is_moving:
		facing = iso_input.normalized()
		velocity = velocity.move_toward(facing * move_speed, acceleration * delta)
		step_phase += delta * (8.5 + velocity.length() * 0.012)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		step_phase = move_toward(step_phase, 0.0, delta * 5.0)
	move_and_slide()

func _ready() -> void:
	# A compact stepped shadow anchors the enlarged character to the terrain.
	ground_shadow = Polygon2D.new()
	ground_shadow.polygon = PackedVector2Array([
		Vector2(-12, 0), Vector2(-9, -3), Vector2(-4, -4),
		Vector2(4, -4), Vector2(9, -3), Vector2(12, 0),
		Vector2(8, 3), Vector2(3, 4), Vector2(-4, 4), Vector2(-9, 3)
	])
	ground_shadow.position = Vector2(0, 1.5)
	ground_shadow.color = Color(0.008, 0.012, 0.012, 0.72)
	ground_shadow.z_index = -1
	add_child(ground_shadow)

	visual_sprite = Sprite2D.new()
	visual_sprite.texture = preload("res://art/ashen_knight.svg")
	visual_sprite.position = base_sprite_position
	visual_sprite.scale = base_sprite_scale
	visual_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visual_sprite.z_index = 1
	add_child(visual_sprite)

func _process(delta: float) -> void:
	animation_clock += delta
	if visual_sprite == null:
		return
	if absf(facing.x) > 0.15:
		visual_sprite.flip_h = facing.x < 0.0

	var bob: float = 0.0
	var lean: float = 0.0
	var squash: float = 1.0
	if is_moving and velocity.length() > 8.0:
		# Restrained gait: the feet stay close to the ground instead of hovering.
		bob = absf(sin(step_phase)) * 1.35
		lean = sin(step_phase) * 0.018
		squash = 1.0 + cos(step_phase * 2.0) * 0.006
	else:
		bob = sin(animation_clock * 1.8) * 0.28
		lean = sin(animation_clock * 1.2) * 0.004

	visual_sprite.position = base_sprite_position + Vector2(0.0, -bob)
	visual_sprite.rotation = lean
	visual_sprite.scale = Vector2(base_sprite_scale.x / squash, base_sprite_scale.y * squash)
	if ground_shadow:
		ground_shadow.scale = Vector2(1.0 + bob * 0.025, 1.0 - bob * 0.045)
