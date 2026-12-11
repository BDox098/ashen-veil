extends CharacterBody2D
class_name AshenPlayer

@export var move_speed: float = 185.0
@export var acceleration: float = 900.0
@export var friction: float = 1100.0

var facing := Vector2.DOWN
var walk_phase := 0.0
var touch_input := Vector2.ZERO

func set_touch_input(value: Vector2) -> void:
\ttouch_input = value

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
\tif touch_input.length_squared() > 0.01:
\t\tinput_vector = touch_input
	if input_vector.length_squared() > 0.001:
		facing = input_vector.normalized()
		velocity = velocity.move_toward(input_vector * move_speed, acceleration * delta)
		walk_phase += delta * 9.0
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()
	queue_redraw()

func _draw() -> void:
	# Temporary silhouette only: replace with layered hand-painted sprites.
	var step := sin(walk_phase) * 2.0 if velocity.length() > 8.0 else 0.0
	draw_circle(Vector2(0, 9), 10.0, Color(0.008, 0.012, 0.014, 0.55))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10, -9), Vector2(-14, 14 + step), Vector2(-5, 11),
		Vector2(0, 17 + step), Vector2(8, 11), Vector2(14, 14 - step),
		Vector2(10, -9)
	]), Color("#302b2a"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -17), Vector2(8, -17), Vector2(11, 0),
		Vector2(7, 11), Vector2(-7, 11), Vector2(-11, 0)
	]), Color("#55514b"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-7, -16), Vector2(0, -21), Vector2(7, -16),
		Vector2(6, -7), Vector2(-6, -7)
	]), Color("#777064"))
	draw_line(Vector2(9, -4), Vector2(18, 12), Color("#aaa69a"), 2.2)
