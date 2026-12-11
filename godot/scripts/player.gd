extends CharacterBody2D
class_name AshenPlayer

@export var move_speed: float = 185.0
@export var acceleration: float = 900.0
@export var friction: float = 1100.0

var facing := Vector2(0.0, 1.0)
var walk_phase := 0.0
var touch_input := Vector2.ZERO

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

func _draw() -> void:
	# Temporary layered 2.5D knight silhouette; replace with directional sprite sheets later.
	var moving := velocity.length() > 8.0
	var step := sin(walk_phase) * 2.2 if moving else 0.0
	var side := signf(facing.x)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-13, 9), Vector2(-3, 2), Vector2(17, 7),
		Vector2(9, 17), Vector2(-9, 16)
	]), Color(0.005, 0.008, 0.009, 0.58))
	# Boots and greaves.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, 4 + step), Vector2(-5, 16 + step), Vector2(-1, 17 + step),
		Vector2(1, 4 + step)
	]), Color("#292b2a"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(2, 4 - step), Vector2(5, 16 - step), Vector2(10, 17 - step),
		Vector2(9, 4 - step)
	]), Color("#343330"))
	# Heavy split cloak, shaded on its far edge.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -10), Vector2(-13, 1), Vector2(-12, 13 + step),
		Vector2(-3, 9), Vector2(4, 15 - step), Vector2(11, 1),
		Vector2(7, -11)
	]), Color("#292321"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -9), Vector2(-12, 1), Vector2(-8, 10),
		Vector2(-2, 5), Vector2(1, -8)
	]), Color("#49342f"))
	# Breastplate and shoulder plates.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -15), Vector2(-5, -20), Vector2(5, -20),
		Vector2(10, -14), Vector2(8, -2), Vector2(0, 2), Vector2(-8, -3)
	]), Color("#57564f"))
	draw_line(Vector2(-5, -15), Vector2(5, -15), Color("#858074"), 1.5)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10, -15), Vector2(-7, -20), Vector2(-3, -17), Vector2(-4, -10)
	]), Color("#777166"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(5, -18), Vector2(9, -18), Vector2(12, -12), Vector2(7, -9)
	]), Color("#3d403e"))
	# Closed helmet with a narrow visor.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-6, -21), Vector2(-5, -29), Vector2(0, -33),
		Vector2(6, -29), Vector2(7, -21), Vector2(2, -18), Vector2(-4, -19)
	]), Color("#777469"))
	draw_line(Vector2(-4, -25), Vector2(5, -25), Color("#242927"), 2.0)
	draw_line(Vector2(0, -31), Vector2(0, -20), Color("#a49b88"), 1.0)
	# Sword and pommel change sides with facing.
	var sword_start := Vector2(9.0 * side, -7)
	var sword_end := sword_start + Vector2(7.0 * side, 19)
	draw_line(sword_start, sword_end, Color("#b5b3a8"), 2.4)
	draw_line(sword_start + Vector2(-3.0 * side, 1), sword_start + Vector2(3.0 * side, -1), Color("#806b4e"), 2.0)
	draw_circle(sword_start, 1.8, Color("#b59a6b"))
