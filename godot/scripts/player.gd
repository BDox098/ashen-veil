extends CharacterBody2D
class_name AshenPlayer

@export var move_speed: float = 185.0
@export var acceleration: float = 900.0
@export var friction: float = 1100.0

var facing := Vector2(0.0, 1.0)
var walk_phase := 0.0
var touch_input := Vector2.ZERO\nvar visual_sprite: Sprite2D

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
		walk_phase += delta * 8.5
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()
	queue_redraw()

func _ready() -> void:
	# Illustrated knight sprite replaces the temporary polygon-built figure.
	visual_sprite = Sprite2D.new()\n\tvar visual := visual_sprite
	visual.texture = preload("res://art/ashen_knight.svg")
	visual.position = Vector2(0, -25)
	visual.scale = Vector2(0.38, 0.38)
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visual.z_index = 1
	add_child(visual)

func _process(_delta: float) -> void:
	# Keep the sprite grounded and readable; no exaggerated bobbing.
	if visual_sprite and absf(facing.x) > 0.15:\n\t\tvisual_sprite.flip_h = facing.x < 0.0
