extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const WORLD_LIMIT := Vector2(1700, 1100)

var player: CharacterBody2D
var mobile_hint: Label
var touch_pad_script = preload("res://scripts/touch_pad.gd")

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#101518"))
	_build_world()
	_build_player()
	_build_ui()

func _build_world() -> void:
	# Large muted ground plane with a restrained isometric diamond pattern.
	var ground := Polygon2D.new()
	ground.polygon = PackedVector2Array([
		Vector2(-WORLD_LIMIT.x, 0), Vector2(0, -WORLD_LIMIT.y * 0.55),
		Vector2(WORLD_LIMIT.x, 0), Vector2(0, WORLD_LIMIT.y * 0.55)
	])
	ground.color = Color("#252b29")
	add_child(ground)

	var rng := RandomNumberGenerator.new()
	rng.seed = 24117
	for i in range(150):
		var p := Vector2(rng.randf_range(-1450, 1450), rng.randf_range(-680, 680))
		var pebble := Polygon2D.new()
		var w := rng.randf_range(3.0, 13.0)
		var h := rng.randf_range(2.0, 6.0)
		pebble.position = p
		pebble.polygon = PackedVector2Array([
			Vector2(-w, 0), Vector2(-w * 0.3, -h), Vector2(w, -h * 0.35),
			Vector2(w * 0.55, h), Vector2(-w * 0.7, h * 0.8)
		])
		pebble.color = [Color("#303633"), Color("#343936"), Color("#202725")][rng.randi_range(0, 2)]
		add_child(pebble)

	# Broken stone path leading into the ruined settlement.
	for i in range(17):
		var slab := Polygon2D.new()
		var x := -510.0 + float(i) * 62.0
		var y := 100.0 + sin(float(i) * 0.45) * 26.0
		slab.position = Vector2(x, y)
		slab.polygon = PackedVector2Array([
			Vector2(-29, -11), Vector2(18, -17), Vector2(34, 1),
			Vector2(8, 15), Vector2(-31, 8)
		])
		slab.color = Color("#41433e") if i % 3 else Color("#353a37")
		add_child(slab)

	_add_dead_tree(Vector2(-330, -180), 1.25)
	_add_dead_tree(Vector2(420, -240), 1.45)
	_add_dead_tree(Vector2(610, 190), 1.1)
	_add_ruin(Vector2(210, -40))

func _add_dead_tree(at: Vector2, scale_factor: float) -> void:
	var tree := Node2D.new()
	tree.position = at
	tree.scale = Vector2.ONE * scale_factor
	tree.z_index = int(at.y)
	add_child(tree)
	var shadow := Polygon2D.new()
	shadow.position = Vector2(0, 9)
	shadow.polygon = PackedVector2Array([
		Vector2(-42, 0), Vector2(-8, -15), Vector2(48, 0), Vector2(8, 18)
	])
	shadow.color = Color(0.015, 0.02, 0.02, 0.5)
	tree.add_child(shadow)
	var trunk := Polygon2D.new()
	trunk.polygon = PackedVector2Array([
		Vector2(-8, 7), Vector2(-4, -42), Vector2(-12, -77),
		Vector2(-5, -70), Vector2(2, -105), Vector2(5, -69),
		Vector2(14, -52), Vector2(5, -57), Vector2(7, 7)
	])
	trunk.color = Color("#34302b")
	tree.add_child(trunk)
	for branch_points in [
		PackedVector2Array([Vector2(-7, -52), Vector2(-36, -84), Vector2(-55, -91), Vector2(-30, -80), Vector2(-5, -44)]),
		PackedVector2Array([Vector2(2, -72), Vector2(28, -105), Vector2(49, -112), Vector2(24, -98), Vector2(-1, -64)]),
		PackedVector2Array([Vector2(-3, -89), Vector2(-18, -119), Vector2(-14, -139), Vector2(-8, -116), Vector2(4, -91)])
	]:
		var branch := Polygon2D.new()
		branch.polygon = branch_points
		branch.color = Color("#40372f")
		tree.add_child(branch)

func _add_ruin(at: Vector2) -> void:
	var ruin := Node2D.new()
	ruin.position = at
	ruin.z_index = int(at.y)
	add_child(ruin)
	var shadow := Polygon2D.new()
	shadow.position = Vector2(8, 15)
	shadow.polygon = PackedVector2Array([
		Vector2(-145, 5), Vector2(-70, -44), Vector2(135, -22),
		Vector2(162, 26), Vector2(20, 66)
	])
	shadow.color = Color(0.008, 0.012, 0.014, 0.6)
	ruin.add_child(shadow)
	var wall := Polygon2D.new()
	wall.polygon = PackedVector2Array([
		Vector2(-110, -8), Vector2(-110, -112), Vector2(-48, -150),
		Vector2(75, -134), Vector2(105, -89), Vector2(105, 12),
		Vector2(52, 34), Vector2(-54, 22)
	])
	wall.color = Color("#555047")
	ruin.add_child(wall)
	var dark_opening := Polygon2D.new()
	dark_opening.position = Vector2(-8, -20)
	dark_opening.polygon = PackedVector2Array([
		Vector2(-22, 20), Vector2(-22, -43), Vector2(0, -62),
		Vector2(23, -42), Vector2(23, 20)
	])
	dark_opening.color = Color("#171b1b")
	ruin.add_child(dark_opening)
	var broken_top := Polygon2D.new()
	broken_top.polygon = PackedVector2Array([
		Vector2(-110, -112), Vector2(-85, -141), Vector2(-65, -126),
		Vector2(-48, -150), Vector2(-22, -128), Vector2(8, -144),
		Vector2(75, -134), Vector2(105, -89), Vector2(76, -108),
		Vector2(52, -101), Vector2(20, -122), Vector2(-18, -111)
	])
	broken_top.color = Color("#35332f")
	ruin.add_child(broken_top)

func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.position = Vector2(-120, 35)
	player.z_index = 100
	add_child(player)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 9.0
	shape.height = 27.0
	collision.shape = shape
	player.add_child(collision)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.zoom = Vector2(1.0, 1.0)
	player.add_child(camera)
	camera.make_current()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	mobile_hint = Label.new()
	mobile_hint.text = "ASHEN VEIL   •   УПРАВЛЕНИЕ: ДЖОЙСТИК / WASD"
	mobile_hint.position = Vector2(22, 18)
	mobile_hint.add_theme_color_override("font_color", Color("#b7b3a8"))
	mobile_hint.add_theme_font_size_override("font_size", 15)
	layer.add_child(mobile_hint)
	var note := Label.new()
	note.text = "GODOT 4 — ПЕРВЫЙ СБОР МИРА"
	note.position = Vector2(22, 43)
	note.add_theme_color_override("font_color", Color("#777d78"))
	note.add_theme_font_size_override("font_size", 11)
	layer.add_child(note)
\tvar pad = touch_pad_script.new()
\tpad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
\tpad.offset_left = 24
\tpad.offset_top = -194
\tpad.offset_right = 194
\tpad.offset_bottom = -24
\tpad.custom_minimum_size = Vector2(170, 170)
\tlayer.add_child(pad)
\tpad.move_changed.connect(player.set_touch_input)

func _process(_delta: float) -> void:
	if mobile_hint:
		mobile_hint.visible = true
