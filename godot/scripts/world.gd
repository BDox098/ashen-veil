extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const PLAYER_START := Vector2(0, 0)

var player: CharacterBody2D
var mobile_hint: Label
var touch_pad_script = preload("res://scripts/touch_pad.gd")

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#101416"))
	y_sort_enabled = true
	_build_ground()
	_build_forest()
	_build_village()
	_build_player()
	_build_ui()

# Logical map coordinates are projected onto an isometric 2:1 plane.
func _iso(x: float, y: float) -> Vector2:
	return Vector2((x - y) * 0.72, (x + y) * 0.36)

func _build_ground() -> void:
	var ground := Polygon2D.new()
	ground.z_index = -100
	ground.polygon = PackedVector2Array([
		_iso(-1450, -900), _iso(1450, -900),
		_iso(1450, 900), _iso(-1450, 900)
	])
	ground.color = Color("#202724")
	add_child(ground)

	var rng := RandomNumberGenerator.new()
	rng.seed = 24117
	for i in range(310):
		var gx := rng.randf_range(-1350, 1350)
		var gy := rng.randf_range(-820, 820)
		var p := _iso(gx, gy)
		var fleck := Polygon2D.new()
		fleck.position = p
		fleck.z_index = -90
		var w := rng.randf_range(3.0, 12.0)
		var h := rng.randf_range(1.5, 4.5)
		fleck.polygon = PackedVector2Array([
			Vector2(-w, 0), Vector2(-w * 0.25, -h),
			Vector2(w, -h * 0.2), Vector2(w * 0.55, h),
			Vector2(-w * 0.7, h * 0.6)
		])
		fleck.color = [Color("#303632"), Color("#292f2c"), Color("#252b28"), Color("#383a34")][rng.randi_range(0, 3)]
		add_child(fleck)

	# Winding trail made of individual raised-looking stones.
	for i in range(31):
		var gx := -900.0 + float(i) * 60.0
		var gy := 210.0 + sin(float(i) * 0.23) * 85.0
		var p := _iso(gx, gy)
		var stone := Node2D.new()
		stone.position = p
		stone.z_index = int(p.y) - 2
		add_child(stone)
		_add_diamond(stone, Vector2(1, 4), Vector2(24, 9), Color("#151b19"))
		_add_diamond(stone, Vector2.ZERO, Vector2(22, 8), Color("#454740") if i % 4 else Color("#383d39"))

	for i in range(48):
		var p := _iso(rng.randf_range(-1250, 1250), rng.randf_range(-760, 760))
		_add_scrub(p, rng.randf_range(0.65, 1.25), rng)

func _add_diamond(parent: Node2D, offset: Vector2, size: Vector2, tint: Color) -> void:
	var shape := Polygon2D.new()
	shape.position = offset
	shape.polygon = PackedVector2Array([
		Vector2(0, -size.y), Vector2(size.x, 0),
		Vector2(0, size.y), Vector2(-size.x, 0)
	])
	shape.color = tint
	parent.add_child(shape)

func _add_scrub(at: Vector2, scale_factor: float, rng: RandomNumberGenerator) -> void:
	var scrub := Node2D.new()
	scrub.position = at
	scrub.scale = Vector2.ONE * scale_factor
	scrub.z_index = int(at.y)
	add_child(scrub)
	_add_diamond(scrub, Vector2(0, 2), Vector2(12, 4), Color(0.005, 0.008, 0.007, 0.5))
	for n in range(3):
		var blade := Polygon2D.new()
		var x := float(n - 1) * 4.0
		blade.polygon = PackedVector2Array([
			Vector2(x - 3, 0), Vector2(x, -rng.randf_range(7, 14)), Vector2(x + 3, 0)
		])
		blade.color = Color("#45483c") if n % 2 == 0 else Color("#353d35")
		scrub.add_child(blade)

func _build_forest() -> void:
	_add_dead_tree(_iso(-560, -280), 1.55)
	_add_dead_tree(_iso(580, -430), 1.75)
	_add_dead_tree(_iso(760, 300), 1.45)
	_add_dead_tree(_iso(-820, 420), 1.4)
	_add_dead_tree(_iso(1030, -40), 1.25)
	_add_dead_tree(_iso(-1050, -520), 1.2)

func _add_dead_tree(at: Vector2, scale_factor: float) -> void:
	var tree := Node2D.new()
	tree.position = at
	tree.scale = Vector2.ONE * scale_factor
	tree.z_index = int(at.y)
	add_child(tree)
	_add_diamond(tree, Vector2(9, 12), Vector2(47, 16), Color(0.004, 0.007, 0.007, 0.62))
	var trunk := Polygon2D.new()
	trunk.polygon = PackedVector2Array([
		Vector2(-10, 5), Vector2(-7, -54), Vector2(-18, -103),
		Vector2(-8, -91), Vector2(-1, -143), Vector2(5, -91),
		Vector2(23, -69), Vector2(8, -72), Vector2(12, 5)
	])
	trunk.color = Color("#302e29")
	tree.add_child(trunk)
	var lit_edge := Polygon2D.new()
	lit_edge.polygon = PackedVector2Array([
		Vector2(-7, -53), Vector2(-13, -99), Vector2(-5, -91),
		Vector2(1, -137), Vector2(2, -79), Vector2(5, 2), Vector2(-2, 4)
	])
	lit_edge.color = Color("#494238")
	tree.add_child(lit_edge)
	var branches := [
		PackedVector2Array([Vector2(-8, -67), Vector2(-49, -105), Vector2(-78, -113), Vector2(-45, -101), Vector2(-4, -57)]),
		PackedVector2Array([Vector2(3, -91), Vector2(40, -132), Vector2(72, -143), Vector2(43, -124), Vector2(0, -82)]),
		PackedVector2Array([Vector2(-1, -111), Vector2(-26, -151), Vector2(-19, -181), Vector2(-12, -148), Vector2(5, -109)]),
		PackedVector2Array([Vector2(12, -69), Vector2(49, -91), Vector2(68, -87), Vector2(45, -83), Vector2(8, -59)])
	]
	for points in branches:
		var branch := Polygon2D.new()
		branch.polygon = points
		branch.color = Color("#39332d")
		tree.add_child(branch)

func _build_village() -> void:
	_add_ruined_house(_iso(280, -110), 1.0)
	_add_ruined_house(_iso(-460, 40), 0.82)
	_add_well(_iso(-90, -180))
	_add_broken_fence(_iso(440, 230))
	_add_brazier(_iso(-300, 330))

func _add_ruined_house(at: Vector2, scale_factor: float) -> void:
	var house := Node2D.new()
	house.position = at
	house.scale = Vector2.ONE * scale_factor
	house.z_index = int(at.y)
	add_child(house)
	# Footprint shadow and two masonry walls give the structure visible height.
	_add_diamond(house, Vector2(15, 21), Vector2(151, 48), Color(0.003, 0.006, 0.007, 0.68))
	var left_wall := Polygon2D.new()
	left_wall.polygon = PackedVector2Array([
		Vector2(-112, -5), Vector2(-112, -105), Vector2(-24, -151),
		Vector2(-24, -48), Vector2(-24, 28), Vector2(-112, 7)
	])
	left_wall.color = Color("#4b4840")
	house.add_child(left_wall)
	var right_wall := Polygon2D.new()
	right_wall.polygon = PackedVector2Array([
		Vector2(-24, -48), Vector2(76, -97), Vector2(112, -74),
		Vector2(112, 25), Vector2(-24, 28)
	])
	right_wall.color = Color("#343934")
	house.add_child(right_wall)
	# Broken roof planes: dark underside, slate top and exposed rafters.
	var roof_side := Polygon2D.new()
	roof_side.polygon = PackedVector2Array([
		Vector2(-133, -108), Vector2(-23, -170), Vector2(126, -105),
		Vector2(76, -82), Vector2(-24, -132), Vector2(-112, -82)
	])
	roof_side.color = Color("#211f1d")
	house.add_child(roof_side)
	var roof_top := Polygon2D.new()
	roof_top.polygon = PackedVector2Array([
		Vector2(-133, -108), Vector2(-23, -180), Vector2(126, -105),
		Vector2(75, -96), Vector2(-24, -145), Vector2(-112, -91)
	])
	roof_top.color = Color("#45423b")
	house.add_child(roof_top)
	var roof_break := Polygon2D.new()
	roof_break.polygon = PackedVector2Array([
		Vector2(-40, -169), Vector2(-19, -184), Vector2(8, -167),
		Vector2(24, -151), Vector2(3, -158), Vector2(-14, -146)
	])
	roof_break.color = Color("#171a18")
	house.add_child(roof_break)
	# Doorway and a narrow cold window.
	var doorway := Polygon2D.new()
	doorway.polygon = PackedVector2Array([
		Vector2(-12, 26), Vector2(-12, -34), Vector2(10, -48),
		Vector2(31, -34), Vector2(31, 26)
	])
	doorway.color = Color("#151918")
	house.add_child(doorway)
	var window := Polygon2D.new()
	window.position = Vector2(70, -51)
	window.polygon = PackedVector2Array([
		Vector2(-8, -13), Vector2(0, -19), Vector2(8, -13), Vector2(8, 8), Vector2(-8, 8)
	])
	window.color = Color("#171f20")
	house.add_child(window)
	var lintel := Line2D.new()
	lintel.points = PackedVector2Array([Vector2(-17, -35), Vector2(10, -53), Vector2(36, -36)])
	lintel.width = 5.0
	lintel.default_color = Color("#686052")
	house.add_child(lintel)

func _add_well(at: Vector2) -> void:
	var well := Node2D.new()
	well.position = at
	well.z_index = int(at.y)
	add_child(well)
	_add_diamond(well, Vector2(0, 8), Vector2(42, 14), Color(0.003, 0.006, 0.006, 0.65))
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-31, -2), Vector2(-25, -25), Vector2(25, -25),
		Vector2(31, -2), Vector2(23, 16), Vector2(-23, 16)
	])
	body.color = Color("#45443d")
	well.add_child(body)
	var opening := Polygon2D.new()
	opening.polygon = PackedVector2Array([
		Vector2(-22, -24), Vector2(0, -35), Vector2(22, -24), Vector2(0, -14)
	])
	opening.color = Color("#101514")
	well.add_child(opening)

func _add_broken_fence(at: Vector2) -> void:
	var fence := Node2D.new()
	fence.position = at
	fence.z_index = int(at.y)
	add_child(fence)
	for i in range(5):
		var post := Polygon2D.new()
		var x := float(i) * 34.0
		post.polygon = PackedVector2Array([
			Vector2(x - 4, 0), Vector2(x - 3, -42), Vector2(x + 3, -49),
			Vector2(x + 5, 0)
		])
		post.color = Color("#40372e")
		fence.add_child(post)
	var rail := Line2D.new()
	rail.points = PackedVector2Array([Vector2(-6, -24), Vector2(60, -35), Vector2(130, -18)])
	rail.width = 6.0
	rail.default_color = Color("#332e28")
	fence.add_child(rail)

func _add_brazier(at: Vector2) -> void:
	var brazier := Node2D.new()
	brazier.position = at
	brazier.z_index = int(at.y)
	add_child(brazier)
	_add_diamond(brazier, Vector2(0, 4), Vector2(22, 8), Color(0.003, 0.005, 0.005, 0.6))
	var bowl := Polygon2D.new()
	bowl.polygon = PackedVector2Array([
		Vector2(-13, -3), Vector2(-8, -13), Vector2(8, -13),
		Vector2(13, -3), Vector2(8, 3), Vector2(-8, 3)
	])
	bowl.color = Color("#51483b")
	brazier.add_child(bowl)
	var flame := Polygon2D.new()
	flame.position = Vector2(0, -16)
	flame.polygon = PackedVector2Array([
		Vector2(0, -20), Vector2(-7, -7), Vector2(-4, 3),
		Vector2(4, 3), Vector2(8, -8)
	])
	flame.color = Color("#8d5734")
	brazier.add_child(flame)
	var light := PointLight2D.new()
	light.position = Vector2(0, -18)
	light.color = Color("#b87543")
	light.energy = 0.55
	light.texture = _make_light_texture()
	light.texture_scale = 1.7
	brazier.add_child(light)

func _make_light_texture() -> Texture2D:
	var image := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in range(128):
		for x in range(128):
			var d := Vector2(x - 63.5, y - 63.5).length() / 63.5
			var a := pow(maxf(0.0, 1.0 - d), 2.4) * 0.75
			image.set_pixel(x, y, Color(1.0, 0.72, 0.42, a))
	return ImageTexture.create_from_image(image)

func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.position = PLAYER_START
	player.z_index = 100
	add_child(player)
	var collision := CollisionShape2D.new()
	var shape := CapsuleShape2D.new()
	shape.radius = 9.0
	shape.height = 25.0
	collision.shape = shape
	player.add_child(collision)
	var camera := Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 4.0
	camera.zoom = Vector2(1.05, 1.05)
	player.add_child(camera)
	camera.make_current()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	mobile_hint = Label.new()
	mobile_hint.text = "ASHEN VEIL  •  ЗАБРОШЕННАЯ ДЕРЕВНЯ"
	mobile_hint.position = Vector2(22, 18)
	mobile_hint.add_theme_color_override("font_color", Color("#b7b3a8"))
	mobile_hint.add_theme_font_size_override("font_size", 15)
	layer.add_child(mobile_hint)
	var note := Label.new()
	note.text = "ИЗОМЕТРИЧЕСКИЙ МИР • GODOT 4"
	note.position = Vector2(22, 43)
	note.add_theme_color_override("font_color", Color("#777d78"))
	note.add_theme_font_size_override("font_size", 11)
	layer.add_child(note)
	var pad = touch_pad_script.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	pad.offset_left = 24
	pad.offset_top = -194
	pad.offset_right = 194
	pad.offset_bottom = -24
	pad.custom_minimum_size = Vector2(170, 170)
	layer.add_child(pad)
	pad.move_changed.connect(player.set_touch_input)

func _process(_delta: float) -> void:
	if mobile_hint:
		mobile_hint.visible = true
