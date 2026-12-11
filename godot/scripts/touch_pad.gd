extends Control
signal move_changed(value: Vector2)

const RADIUS := 54.0
const DEADZONE := 0.13
var active := false
var knob := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(140.0, 140.0)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		active = event.pressed
		_update_knob(event.position if active else size * 0.5)
	elif event is InputEventScreenDrag and active:
		_update_knob(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		active = event.pressed
		_update_knob(event.position if active else size * 0.5)
	elif event is InputEventMouseMotion and active and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_update_knob(event.position)

func _update_knob(point: Vector2) -> void:
	var center := size * 0.5
	var offset := point - center
	if offset.length() > RADIUS:
		offset = offset.normalized() * RADIUS
	knob = offset
	var direction := offset / RADIUS
	if direction.length() < DEADZONE:
		direction = Vector2.ZERO
	emit_signal("move_changed", direction)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS + 12.0, Color(0.015, 0.02, 0.02, 0.58))
	draw_arc(center, RADIUS + 5.0, 0.0, TAU, 64, Color("#77766d"), 2.0, true)
	draw_circle(center, 29.0, Color(0.12, 0.135, 0.13, 0.9))
	draw_circle(center + knob, 23.0, Color("#aaa493"))
	draw_arc(center + knob, 23.0, 0.0, TAU, 48, Color("#d0c8b7"), 1.5, true)
