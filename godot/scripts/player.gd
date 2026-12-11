extends CharacterBody2D
class_name AshenPlayer

@export var move_speed: float = 185.0
@export var acceleration: float = 900.0
@export var friction: float = 1100.0

var facing := Vector2(0.0, 1.0)
var touch_input := Vector2.ZERO
var visual_sprite: Sprite2D

func set_touch_input(value: Vector2) -> void:
	touch_input = value

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_input.length_squared() > 0.01:
		input_vector = touch_input
	# Convert the four-way input into an isometric screen-space direction.
	var iso_input := Vector2((input_vector.x - input_vector.y) * 0.72, (input_vector.x + input_vector.y) * 0.36)
	if iso_input.length_squared() > 0.001:
		facing = iso_input.normalized()
		velocity = velocity.move_toward(iso_input.normalized() * move_speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()

func _ready() -> void:
	# Illustrated knight sprite replaces the temporary polygon-built figure.
	visual_sprite = Sprite2D.new()
	visual_sprite.texture = preload("res://art/ashen_knight.svg")
	visual_sprite.position = Vector2(0, -34)
	visual_sprite.scale = Vector2(0.52, 0.52)
	visual_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visual_sprite.z_index = 1
	add_child(visual_sprite)

func _process(_delta: float) -> void:
	# Mirror the knight when moving to the opposite side.
	if visual_sprite and absf(facing.x) > 0.15:
		visual_sprite.flip_h = facing.x < 0.0
