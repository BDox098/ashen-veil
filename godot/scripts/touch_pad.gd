extends Control
signal move_changed(value: Vector2)

const RADIUS := 62.0
const DEADZONE := 0.12
var active := false
var knob := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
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
	draw_circle(center, RADIUS + 8.0, Color(0.02, 0.025, 0.025, 0.48))
	draw_arc(center, RADIUS, 0.0, TAU, 64, Color("#77766d"), 2.0, true)
	draw_circle(center, 30.0, Color(0.15, 0.16, 0.15, 0.8))
	draw_circle(center + knob, 25.0, Color("#aaa493"))
	draw_arc(center + knob, 25.0, 0.0, TAU, 48, Color("#d0c8b7"), 1.5, true)
