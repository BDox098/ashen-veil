extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const PIXEL_ATLAS_SCRIPT = preload("res://scripts/pixel_art_atlas.gd")
const PLAYER_START := Vector2(0, 0)
const FOREST_TILESET: Texture2D = preload("res://art/forest_tiles.png")
const FOREST_TREE_TEXTURES: Array[Texture2D] = [
	preload("res://art/foliage_004.png"),
	preload("res://art/foliage_006.png"),
	preload("res://art/foliage_008.png"),
	preload("res://art/foliage_010.png")
]
const GROUND_DETAIL_ATLAS: Texture2D = preload("res://art/ground_details.png")
const DEAD_TREE_TEXTURES: Array[Texture2D] = [
	preload("res://art/foliage_022.png"),
	preload("res://art/foliage_024.png"),
	preload("res://art/foliage_026.png")
]

var player: CharacterBody2D
var pixel_atlas: Texture2D
var mobile_hint: Label
var interaction_hint: Label
var dialogue_label: Label
var objective_label: Label
var interact_button: Button
var interactables: Array[Dictionary] = []
var nearby_interactable: Dictionary = {}
var quest_stage := 0
var quest_marker: Node2D
var quest_marker_base := Vector2.ZERO
var touch_pad_script = preload("res://scripts/touch_pad.gd")
var fog_layers: Array[Sprite2D] = []
var brazier_lights: Array[PointLight2D] = []
var ash_motes: Array[Sprite2D] = []
var ash_drift: Array[Vector2] = []
var atmosphere_clock := 0.0

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#101416"))
	# Load resources and create the player before the touch UI connects to it.
	pixel_atlas = PIXEL_ATLAS_SCRIPT.create_atlas()
	if pixel_atlas == null:
		push_error("ASHEN VEIL: pixel atlas resource is missing")
		return
	InputMap.add_action("interact")
	var interact_key := InputEventKey.new()
	interact_key.physical_keycode = KEY_E
	InputMap.action_add_event("interact", interact_key)
	_build_player()
	_build_ui()
	y_sort_enabled = true
	_build_ground()
	_build_ground_cover()
	_build_atmosphere()
	_build_forest()
	_build_graveyard()
	_build_village()
	_build_branch_paths()
	_build_village_square()
	_build_landmarks()
	_build_abandoned_stall()
	_build_npc()
	_build_pilgrim()
	_register_location_interactions()
	_build_quest_marker()
	_build_rubble()
	_build_environment_details()

# Logical map coordinates are projected onto an isometric 2:1 plane.
func _iso(x: float, y: float) -> Vector2:
	return Vector2((x - y) * 0.72, (x + y) * 0.44)

func _atlas_region(index: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = pixel_atlas
	atlas.region = Rect2(index * 32, 0, 32, 32)
	return atlas

func _build_ground() -> void:
	var ground := Polygon2D.new()
	ground.z_index = -100
	ground.color = Color("#343a34")
	ground.polygon = PackedVector2Array([
		_iso(-1450, -900), _iso(1450, -900),
		_iso(1450, 900), _iso(-1450, 900)
	])
	add_child(ground)
	_build_worn_path()

	var rng := RandomNumberGenerator.new()
	rng.seed = 24117

	# Winding trail made of individual raised-looking stones.
	for i in range(31):
		var gx := -900.0 + float(i) * 60.0
		var gy := 210.0 + sin(float(i) * 0.23) * 85.0
		var p := _iso(gx, gy)
		var stone := Node2D.new()
		stone.position = p
		stone.z_index = 0
		add_child(stone)
		_add_diamond(stone, Vector2(1, 4), Vector2(24, 9), Color("#151b19"))
		_add_diamond(stone, Vector2.ZERO, Vector2(22, 8), Color("#454740") if i % 4 else Color("#383d39"))


	# Clustered ground details create natural patches instead of an even scatter.
	var detail_centers := [
		Vector2(-1120, -430), Vector2(-820, 180), Vector2(-470, -520),
		Vector2(-180, 520), Vector2(260, -360), Vector2(650, 420),
		Vector2(1030, -120), Vector2(1120, 610), Vector2(-1320, 260),
		Vector2(420, 40), Vector2(-40, -700), Vector2(900, -610)
	]
	for i in range(420):
		var detail := Sprite2D.new()
		var roll := rng.randf()
		var tile_index := 0
		if roll < 0.22:
			tile_index = 0
		elif roll < 0.39:
			tile_index = 1
		elif roll < 0.56:
			tile_index = 2
		elif roll < 0.77:
			tile_index = 3
		elif roll < 0.86:
			tile_index = 4
		elif roll < 0.91:
			tile_index = 5
		elif roll < 0.96:
			tile_index = 6
		else:
			tile_index = 7
		var atlas := AtlasTexture.new()
		atlas.atlas = GROUND_DETAIL_ATLAS
		atlas.region = Rect2(tile_index * 32, 0, 32, 32)
		detail.texture = atlas
		var logical_pos: Vector2
		if rng.randf() < 0.78:
			var center: Vector2 = detail_centers[rng.randi_range(0, detail_centers.size() - 1)]
			logical_pos = center + Vector2(rng.randfn() * 105.0, rng.randfn() * 82.0)
		else:
			logical_pos = Vector2(rng.randf_range(-1330, 1330), rng.randf_range(-790, 790))
		# Keep the main worn trail readable rather than burying it under foliage.
		if logical_pos.x > -900.0 and logical_pos.x < 900.0:
			var trail_y := 210.0 + sin((logical_pos.x + 900.0) / 60.0 * 0.23) * 85.0
			if absf(logical_pos.y - trail_y) < 48.0:
				logical_pos.y += 105.0 if logical_pos.y < trail_y else -105.0
		detail.position = _iso(logical_pos.x, logical_pos.y)
		detail.scale = Vector2.ONE * rng.randf_range(0.62, 1.08)
		detail.rotation = rng.randf_range(-0.12, 0.12)
		detail.flip_h = rng.randf() < 0.5
		detail.modulate = Color(0.88, 0.91, 0.84, rng.randf_range(0.78, 1.0))
		detail.z_index = -88
		detail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(detail)

func _build_ground_cover() -> void:
	# Moss grows in broken pockets at the forest edge, not as a uniform green overlay.
	var rng := RandomNumberGenerator.new()
	rng.seed = 63821
	var moss_centers := [
		Vector2(-1260, -590), Vector2(-980, 520), Vector2(-620, -650),
		Vector2(-360, 690), Vector2(120, -650), Vector2(520, 650),
		Vector2(900, -520), Vector2(1210, 360), Vector2(-1320, 80),
		Vector2(1120, 650), Vector2(-760, 350), Vector2(700, -680)
	]
	for center: Vector2 in moss_centers:
		var pieces := rng.randi_range(4, 7)
		for i in range(pieces):
			var logical: Vector2 = center + Vector2(rng.randfn() * 48.0, rng.randfn() * 34.0)
			# Keep the village clearing, graveyard and worn path visually legible.
			if absf(logical.x) < 560.0 and absf(logical.y) < 390.0:
				continue
			if logical.x > -940.0 and logical.x < 940.0:
				var path_y := 210.0 + sin((logical.x + 900.0) / 60.0 * 0.23) * 85.0
				if absf(logical.y - path_y) < 72.0:
					continue
			var tile := Sprite2D.new()
			var atlas := AtlasTexture.new()
			atlas.atlas = GROUND_DETAIL_ATLAS
			atlas.region = Rect2((1 if rng.randf() < 0.72 else 2) * 32, 0, 32, 32)
			tile.texture = atlas
			tile.position = _iso(logical.x, logical.y)
			var size := rng.randf_range(0.72, 1.28)
			tile.scale = Vector2(size * rng.randf_range(1.0, 1.7), size)
			tile.modulate = Color(0.72, 0.78, 0.69, rng.randf_range(0.22, 0.38))
			tile.z_index = -89
			tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			add_child(tile)

	# Gravel gathers along the shoulders of the old track, leaving its center readable.
	var gravel_rng := RandomNumberGenerator.new()
	gravel_rng.seed = 92017
	for i in range(56):
		var gx := gravel_rng.randf_range(-860.0, 860.0)
		var gy := 210.0 + sin((gx + 900.0) / 60.0 * 0.23) * 85.0
		var side := -1.0 if gravel_rng.randf() < 0.5 else 1.0
		gy += side * gravel_rng.randf_range(34.0, 61.0)
		var pebble := Sprite2D.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = GROUND_DETAIL_ATLAS
		atlas.region = Rect2((2 if gravel_rng.randf() < 0.65 else 3) * 32, 0, 32, 32)
		pebble.texture = atlas
		pebble.position = _iso(gx, gy)
		var pebble_scale := gravel_rng.randf_range(0.28, 0.48)
		pebble.scale = Vector2(pebble_scale * 1.35, pebble_scale)
		pebble.modulate = Color(0.78, 0.79, 0.73, gravel_rng.randf_range(0.35, 0.58))
		pebble.z_index = -87
		pebble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(pebble)

func _build_worn_path() -> void:
	# A continuous, slightly ragged earth track sits beneath the individual stones.
	# Its stepped outline is sampled in short sections to retain the pixel-art feel.
	var outer_edge := PackedVector2Array()
	var inner_edge := PackedVector2Array()
	var path_rng := RandomNumberGenerator.new()
	path_rng.seed = 31807
	for i in range(31):
		var gx := -900.0 + float(i) * 60.0
		var gy := 210.0 + sin(float(i) * 0.23) * 85.0
		var here := _iso(gx, gy)
		var prev_x := maxf(-900.0, gx - 12.0)
		var next_x := minf(900.0, gx + 12.0)
		var prev_y := 210.0 + sin(((prev_x + 900.0) / 60.0) * 0.23) * 85.0
		var next_y := 210.0 + sin(((next_x + 900.0) / 60.0) * 0.23) * 85.0
		var tangent := (_iso(next_x, next_y) - _iso(prev_x, prev_y)).normalized()
		var normal := Vector2(-tangent.y, tangent.x)
		var roughness := path_rng.randf_range(-3.0, 3.0)
		var half_width := 23.0 + path_rng.randf_range(-2.5, 2.5)
		outer_edge.append(here + normal * (half_width + roughness))
		inner_edge.append(here - normal * (half_width - roughness))
	var outline := outer_edge.duplicate()
	for i in range(inner_edge.size() - 1, -1, -1):
		outline.append(inner_edge[i])
	var path_shadow := Polygon2D.new()
	path_shadow.polygon = outline
	path_shadow.color = Color("#252b28")
	path_shadow.z_index = -97
	add_child(path_shadow)

	var worn_surface := Polygon2D.new()
	var surface_points := PackedVector2Array()
	for i in range(31):
		var gx := -900.0 + float(i) * 60.0
		var gy := 210.0 + sin(float(i) * 0.23) * 85.0
		var here := _iso(gx, gy)
		var prev_x := maxf(-900.0, gx - 12.0)
		var next_x := minf(900.0, gx + 12.0)
		var prev_y := 210.0 + sin(((prev_x + 900.0) / 60.0) * 0.23) * 85.0
		var next_y := 210.0 + sin(((next_x + 900.0) / 60.0) * 0.23) * 85.0
		var tangent := (_iso(next_x, next_y) - _iso(prev_x, prev_y)).normalized()
		var normal := Vector2(-tangent.y, tangent.x)
		var half_width := 16.0 + sin(float(i) * 1.7) * 1.8
		surface_points.append(here + normal * half_width)
	for i in range(30, -1, -1):
		var gx := -900.0 + float(i) * 60.0
		var gy := 210.0 + sin(float(i) * 0.23) * 85.0
		var here := _iso(gx, gy)
		var prev_x := maxf(-900.0, gx - 12.0)
		var next_x := minf(900.0, gx + 12.0)
		var prev_y := 210.0 + sin(((prev_x + 900.0) / 60.0) * 0.23) * 85.0
		var next_y := 210.0 + sin(((next_x + 900.0) / 60.0) * 0.23) * 85.0
		var tangent := (_iso(next_x, next_y) - _iso(prev_x, prev_y)).normalized()
		var normal := Vector2(-tangent.y, tangent.x)
		var half_width := 16.0 + sin(float(i) * 1.7) * 1.8
		surface_points.append(here - normal * half_width)
	worn_surface.polygon = surface_points
	worn_surface.color = Color("#393a34")
	worn_surface.z_index = -96
	add_child(worn_surface)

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
	scrub.z_index = 0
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

func _build_atmosphere() -> void:
	# Cool, restrained ambient light keeps the scene in the old-school gothic palette.
	var ambient := CanvasModulate.new()
	ambient.color = Color("#aeb2ba")
	add_child(ambient)
	var fog_texture := _make_fog_texture()
	var fog_banks := [
		[_iso(-520, -80), 5.2, 0.11],
		[_iso(360, -360), 4.4, 0.09],
		[_iso(760, 420), 5.8, 0.10],
		[_iso(-1080, 360), 4.8, 0.08]
	]
	for bank in fog_banks:
		var fog := Sprite2D.new()
		fog.texture = fog_texture
		fog.position = bank[0]
		fog.scale = Vector2.ONE * bank[1]
		fog.modulate = Color("#aab2b8", bank[2])
		fog.z_index = -70
		fog.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(fog)
		fog_layers.append(fog)

	# Sparse drifting ash gives the ruined settlement a little depth and motion.
	var ash_rng := RandomNumberGenerator.new()
	ash_rng.seed = 55109
	var ash_texture := _make_ash_texture()
	for i in range(32):
		var mote := Sprite2D.new()
		mote.texture = ash_texture
		mote.position = _iso(ash_rng.randf_range(-900.0, 900.0), ash_rng.randf_range(-620.0, 620.0))
		var mote_scale := ash_rng.randf_range(0.65, 1.35)
		mote.scale = Vector2(mote_scale, mote_scale)
		mote.modulate = Color("#d0c8ae", ash_rng.randf_range(0.16, 0.34))
		mote.z_index = -62
		mote.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(mote)
		ash_motes.append(mote)
		ash_drift.append(Vector2(ash_rng.randf_range(-3.0, 3.0), ash_rng.randf_range(-5.0, -1.0)))

func _make_ash_texture() -> Texture2D:
	var image := Image.create(3, 3, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	image.set_pixel(1, 0, Color(0.78, 0.75, 0.67, 0.42))
	image.set_pixel(0, 1, Color(0.78, 0.75, 0.67, 0.68))
	image.set_pixel(1, 1, Color(0.88, 0.84, 0.74, 0.92))
	image.set_pixel(2, 1, Color(0.78, 0.75, 0.67, 0.48))
	image.set_pixel(1, 2, Color(0.78, 0.75, 0.67, 0.36))
	return ImageTexture.create_from_image(image)

func _make_fog_texture() -> Texture2D:
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in range(32):
		for x in range(32):
			var p := Vector2((x - 15.5) / 15.5, (y - 15.5) / 15.5)
			var d := p.length()
			# Stepped alpha keeps fog consistent with the low-resolution pixel grid.
			var raw_alpha := pow(maxf(0.0, 1.0 - d), 1.7) * 0.42
			var alpha: float = round(raw_alpha * 5.0) / 5.0
			image.set_pixel(x, y, Color(0.72, 0.76, 0.80, alpha))
	return ImageTexture.create_from_image(image)

func _build_forest() -> void:
	# Dense, layered evergreen forest: keep the central route open for navigation.
	var pines := [
		[-1180, -720, 0.78], [-920, -680, 0.66], [-650, -760, 0.82],
		[-330, -720, 0.62], [40, -760, 0.72], [410, -760, 0.84],
		[780, -720, 0.68], [1120, -650, 0.82], [1320, -340, 0.74],
		[1280, 40, 0.66], [1200, 430, 0.86], [920, 680, 0.72],
		[580, 760, 0.82], [180, 700, 0.68], [-250, 760, 0.82],
		[-650, 720, 0.72], [-1050, 650, 0.84], [-1320, 320, 0.68],
		[-1350, -100, 0.82], [-1120, -330, 0.62], [980, -260, 0.72],
		[760, 520, 0.62], [-820, 300, 0.66], [420, -430, 0.58]
	]
	for item in pines:
		_add_pine_tree(_iso(float(item[0]), float(item[1])), float(item[2]))

	# Dead trees punctuate the living pines and preserve the ruined-world mood.
	_add_dead_tree(_iso(-560, -280), 1.55)
	_add_dead_tree(_iso(580, -430), 1.75)
	_add_dead_tree(_iso(760, 300), 1.45)
	_add_dead_tree(_iso(-820, 420), 1.4)
	_add_dead_tree(_iso(1030, -40), 1.25)
	_add_dead_tree(_iso(-1050, -520), 1.2)

	var shrubs := [
		[-1080, -560], [-780, -650], [-440, -620], [-80, -650],
		[280, -610], [660, -620], [1020, -520], [1160, -120],
		[1080, 280], [820, 610], [420, 650], [40, 610],
		[-360, 640], [-760, 560], [-1120, 430], [-1240, 20],
		[-980, -220], [900, 120], [560, -300], [-520, 220]
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 72631
	for item in shrubs:
		_add_forest_bush(_iso(float(item[0]), float(item[1])), rng.randf_range(0.42, 0.66))

	# Deterministic outer woodland fill: keep the chapel, village and worn trail readable.
	var scatter := RandomNumberGenerator.new()
	scatter.seed = 19043
	var placed := 0
	var attempts := 0
	while placed < 34 and attempts < 180:
		attempts += 1
		var lx := scatter.randf_range(-1370.0, 1370.0)
		var ly := scatter.randf_range(-760.0, 760.0)
		if absf(lx) < 610.0 and absf(ly) < 410.0:
			continue
		if lx > -930.0 and lx < 930.0:
			var path_y := 210.0 + sin((lx + 900.0) / 60.0 * 0.23) * 85.0
			if absf(ly - path_y) < 95.0:
				continue
		if Vector2(lx - 280.0, ly + 110.0).length() < 210.0:
			continue
		if Vector2(lx + 460.0, ly - 40.0).length() < 190.0:
			continue
		_add_pine_tree(_iso(lx, ly), scatter.randf_range(0.58, 0.88))
		placed += 1

func _add_pine_tree(at: Vector2, scale_factor: float) -> void:
	var tree := Node2D.new()
	tree.position = at
	tree.z_index = 0
	add_child(tree)
	_add_circle_obstacle(tree, 11.0)
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-62, 3), Vector2(-4, -13), Vector2(66, 4),
		Vector2(7, 23), Vector2(-52, 16)
	])
	shadow.color = Color(0.002, 0.005, 0.004, 0.72)
	tree.add_child(shadow)
	# Imported Kenney CC0 foliage sprites, with several distinct silhouettes.
	var variant := int(absf(at.x * 0.37 + at.y * 0.61)) % FOREST_TREE_TEXTURES.size()
	var sprite := Sprite2D.new()
	sprite.texture = FOREST_TREE_TEXTURES[variant]
	var visual_scale := scale_factor * 1.08
	sprite.position = Vector2(0, -float(sprite.texture.get_height()) * visual_scale * 0.5)
	sprite.scale = Vector2.ONE * visual_scale
	sprite.modulate = Color("#697363")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tree.add_child(sprite)

func _add_forest_bush(at: Vector2, scale_factor: float) -> void:
	var bush := Sprite2D.new()
	bush.texture = preload("res://art/forest_bush.svg")
	bush.position = at + Vector2(0, -10 * scale_factor)
	bush.scale = Vector2.ONE * scale_factor
	bush.z_index = 0
	bush.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bush)

func _add_dead_tree(at: Vector2, scale_factor: float) -> void:
	var tree := Node2D.new()
	tree.position = at
	tree.z_index = 0
	add_child(tree)
	_add_circle_obstacle(tree, 9.0)
	var variant := int(absf(at.x * 0.29 + at.y * 0.47)) % DEAD_TREE_TEXTURES.size()
	var sprite := Sprite2D.new()
	sprite.texture = DEAD_TREE_TEXTURES[variant]
	var visual_scale := scale_factor * 0.86
	sprite.position = Vector2(0, -float(sprite.texture.get_height()) * visual_scale * 0.5)
	sprite.scale = Vector2.ONE * visual_scale
	sprite.modulate = Color("#8b8576")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tree.add_child(sprite)

func _build_graveyard() -> void:
	# A small, uneven burial ground beside the ruined chapel.
	_add_gravestone(_iso(-1010, -430), 0.72, -8.0)
	_add_gravestone(_iso(-900, -350), 0.88, 7.0)
	_add_gravestone(_iso(-1080, -260), 0.78, -4.0)
	_add_gravestone(_iso(-790, -300), 0.66, 11.0)
	_add_gravestone(_iso(-960, -160), 0.82, -6.0)
	_add_gravestone(_iso(-1130, -80), 0.70, 5.0)
	var boundary := Line2D.new()
	boundary.points = PackedVector2Array([
		_iso(-1190, -500), _iso(-820, -500), _iso(-735, -250),
		_iso(-790, -40), _iso(-1160, -20), _iso(-1240, -250),
		_iso(-1190, -500)
	])
	boundary.width = 4.0
	boundary.default_color = Color("#37342e")
	boundary.z_index = -1
	add_child(boundary)
	for logical in [Vector2(-1190, -500), Vector2(-820, -500), Vector2(-735, -250), Vector2(-790, -40), Vector2(-1160, -20), Vector2(-1240, -250)]:
		var post := Polygon2D.new()
		post.position = _iso(logical.x, logical.y)
		post.polygon = PackedVector2Array([
			Vector2(-3, 0), Vector2(-2, -19), Vector2(3, -21), Vector2(4, 0)
		])
		post.color = Color("#49453b")
		post.z_index = 0
		add_child(post)

func _add_gravestone(at: Vector2, scale_factor: float, lean: float) -> void:
	var grave := Node2D.new()
	grave.position = at
	grave.z_index = 0
	grave.rotation_degrees = lean
	grave.scale = Vector2.ONE * scale_factor
	add_child(grave)
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/old_gravestone.svg")
	sprite.position = Vector2(0, -50)
	sprite.scale = Vector2.ONE * 0.5
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	grave.add_child(sprite)

func _build_branch_paths() -> void:
	_add_stone_trail(Vector2(-180, -150), Vector2(-760, -560), 26, 18.0, 4101)
	_add_stone_trail(Vector2(160, -70), Vector2(-460, 40), 20, 15.0, 4102)

func _add_stone_trail(start: Vector2, finish: Vector2, count: int, width: float, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var left_edge := PackedVector2Array()
	var right_edge := PackedVector2Array()
	for i in range(count + 1):
		var t := float(i) / float(count)
		var logical := start.lerp(finish, t)
		var center := _iso(logical.x, logical.y)
		var before := _iso(lerpf(start.x, finish.x, maxf(0.0, t - 0.02)), lerpf(start.y, finish.y, maxf(0.0, t - 0.02)))
		var after := _iso(lerpf(start.x, finish.x, minf(1.0, t + 0.02)), lerpf(start.y, finish.y, minf(1.0, t + 0.02)))
		var normal := Vector2(-(after - before).normalized().y, (after - before).normalized().x)
		var half_width := width + rng.randf_range(-2.0, 2.0)
		left_edge.append(center + normal * half_width)
		right_edge.append(center - normal * half_width)
		var stone := Node2D.new()
		stone.position = center + normal * rng.randf_range(-5.0, 5.0)
		stone.z_index = -1
		add_child(stone)
		var stone_size := Vector2(rng.randf_range(8.0, 14.0), rng.randf_range(3.0, 6.0))
		_add_diamond(stone, Vector2(1, 2), stone_size + Vector2(2, 1), Color("#1d2421"))
		_add_diamond(stone, Vector2.ZERO, stone_size, Color("#484940") if i % 3 else Color("#555247"))
	var underlay := Polygon2D.new()
	var outline := left_edge.duplicate()
	for i in range(right_edge.size() - 1, -1, -1):
		outline.append(right_edge[i])
	underlay.polygon = outline
	underlay.color = Color("#2c322e")
	underlay.z_index = -98
	add_child(underlay)
	underlay.move_to_front()
	underlay.z_index = -98

func _build_quest_marker() -> void:
	quest_marker = Node2D.new()
	quest_marker.z_index = 5
	add_child(quest_marker)
	var stem := Line2D.new()
	stem.points = PackedVector2Array([Vector2(0, 5), Vector2(0, 15)])
	stem.width = 1.5
	stem.default_color = Color("#8d7955")
	quest_marker.add_child(stem)
	var diamond := Polygon2D.new()
	diamond.polygon = PackedVector2Array([
		Vector2(0, -8), Vector2(6, 0), Vector2(0, 8), Vector2(-6, 0)
	])
	diamond.color = Color("#d1b77e")
	quest_marker.add_child(diamond)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([
		Vector2(0, -3), Vector2(2, 0), Vector2(0, 3), Vector2(-2, 0)
	])
	core.color = Color("#fff0c8")
	quest_marker.add_child(core)

func _update_quest_marker() -> void:
	if quest_marker == null:
		return
	if quest_stage >= 4:
		quest_marker.visible = false
		return
	quest_marker.visible = true
	var target := Vector2.ZERO
	match quest_stage:
		0, 3:
			target = _iso(-20, -60) + Vector2(0, -82)
		1:
			target = _iso(-90, -180) + Vector2(0, -58)
		2:
			target = _iso(-760, -560) + Vector2(0, -138)
	quest_marker_base = target
	quest_marker.position = quest_marker_base + Vector2(0, sin(atmosphere_clock * 2.2) * 3.0)

func _build_landmarks() -> void:
	# A carved memorial gives the square a clear focal point.
	var memorial := Node2D.new()
	memorial.position = _iso(440, 230)
	memorial.z_index = 0
	add_child(memorial)
	_add_circle_obstacle(memorial, 13.0)
	_add_diamond(memorial, Vector2(0, 7), Vector2(28, 10), Color(0.0, 0.0, 0.0, 0.55))
	var plinth := Polygon2D.new()
	plinth.polygon = PackedVector2Array([
		Vector2(-19, 0), Vector2(-15, -12), Vector2(15, -12),
		Vector2(19, 0), Vector2(14, 8), Vector2(-14, 8)
	])
	plinth.color = Color("#4b4a40")
	memorial.add_child(plinth)
	var stone := Polygon2D.new()
	stone.position = Vector2(0, -26)
	stone.polygon = PackedVector2Array([
		Vector2(-12, 12), Vector2(-10, -14), Vector2(-4, -22),
		Vector2(7, -21), Vector2(12, -12), Vector2(10, 12)
	])
	stone.color = Color("#777263")
	memorial.add_child(stone)
	var inscription := Line2D.new()
	inscription.points = PackedVector2Array([Vector2(-5, -31), Vector2(4, -31), Vector2(0, -24)])
	inscription.width = 1.5
	inscription.default_color = Color("#282d29")
	memorial.add_child(inscription)

	# The leaning sign marks the only safe road through the forest.
	var sign := Node2D.new()
	sign.position = _iso(760, 260)
	sign.rotation_degrees = -4.0
	sign.z_index = 0
	add_child(sign)
	var post := Polygon2D.new()
	post.polygon = PackedVector2Array([
		Vector2(-3, 0), Vector2(-2, -60), Vector2(3, -62), Vector2(4, 0)
	])
	post.color = Color("#40372e")
	sign.add_child(post)
	var board := Polygon2D.new()
	board.position = Vector2(0, -46)
	board.polygon = PackedVector2Array([
		Vector2(-27, -10), Vector2(25, -10), Vector2(29, 1),
		Vector2(23, 12), Vector2(-28, 10), Vector2(-31, 0)
	])
	board.color = Color("#5b4938")
	sign.add_child(board)
	var sign_text := Label.new()
	sign_text.text = "ПРИСТАНЬ"
	sign_text.position = Vector2(-25, -53)
	sign_text.add_theme_font_size_override("font_size", 5)
	sign_text.add_theme_color_override("font_color", Color("#d0c3a8"))
	sign.add_child(sign_text)

func _add_circle_obstacle(parent: Node2D, radius: float, offset: Vector2 = Vector2.ZERO) -> void:
	var body := StaticBody2D.new()
	body.position = offset
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = radius
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _add_rectangle_obstacle(parent: Node2D, dimensions: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	var body := StaticBody2D.new()
	body.position = offset
	body.collision_layer = 1
	body.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)

func _build_abandoned_stall() -> void:
	var stall := Node2D.new()
	stall.position = _iso(100, -200)
	stall.z_index = 0
	add_child(stall)
	_add_rectangle_obstacle(stall, Vector2(48, 24), Vector2(0, 5))
	_add_diamond(stall, Vector2(0, 8), Vector2(38, 12), Color(0.0, 0.0, 0.0, 0.48))
	for x in [-23.0, 23.0]:
		var leg := Polygon2D.new()
		leg.position = Vector2(x, -3)
		leg.polygon = PackedVector2Array([Vector2(-3, -15), Vector2(3, -15), Vector2(4, 8), Vector2(-4, 8)])
		leg.color = Color("#49392d")
		stall.add_child(leg)
	var counter := Polygon2D.new()
	counter.position = Vector2(0, -16)
	counter.polygon = PackedVector2Array([
		Vector2(-34, -5), Vector2(0, -15), Vector2(34, -5),
		Vector2(0, 5)
	])
	counter.color = Color("#594635")
	stall.add_child(counter)
	var cloth := Polygon2D.new()
	cloth.position = Vector2(0, -38)
	cloth.polygon = PackedVector2Array([
		Vector2(-40, -8), Vector2(-4, -18), Vector2(38, -7),
		Vector2(32, 4), Vector2(-35, 4)
	])
	cloth.color = Color("#5b5142")
	stall.add_child(cloth)
	var torn_edge := Line2D.new()
	torn_edge.points = PackedVector2Array([Vector2(-35, 4), Vector2(-20, 10), Vector2(-8, 3), Vector2(7, 11), Vector2(20, 3), Vector2(32, 4)])
	torn_edge.width = 2.0
	torn_edge.default_color = Color("#40372e")
	stall.add_child(torn_edge)
	for i in range(2):
		var crate := Polygon2D.new()
		crate.position = Vector2(-19.0 + float(i) * 38.0, 8)
		crate.polygon = PackedVector2Array([
			Vector2(-9, -9), Vector2(8, -9), Vector2(10, 7),
			Vector2(-8, 7)
		])
		crate.color = Color("#514234")
		stall.add_child(crate)
		var slat := Line2D.new()
		slat.points = PackedVector2Array([Vector2(-7, -6), Vector2(7, 4)])
		slat.width = 1.5
		slat.default_color = Color("#292722")
		crate.add_child(slat)

func _build_pilgrim() -> void:
	var pilgrim := Node2D.new()
	pilgrim.position = _iso(620, 320)
	pilgrim.z_index = 0
	add_child(pilgrim)
	_add_circle_obstacle(pilgrim, 8.0)
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-11, 1), Vector2(-7, -3), Vector2(7, -3),
		Vector2(12, 1), Vector2(6, 4), Vector2(-7, 4)
	])
	shadow.color = Color(0.0, 0.0, 0.0, 0.5)
	pilgrim.add_child(shadow)
	var robe := Polygon2D.new()
	robe.position = Vector2(0, -17)
	robe.polygon = PackedVector2Array([
		Vector2(0, -22), Vector2(9, -15), Vector2(12, 8),
		Vector2(7, 10), Vector2(-8, 10), Vector2(-12, 5), Vector2(-8, -15)
	])
	robe.color = Color("#4c5149")
	pilgrim.add_child(robe)
	var hood := Polygon2D.new()
	hood.position = Vector2(0, -37)
	hood.polygon = PackedVector2Array([
		Vector2(-9, -3), Vector2(-5, -12), Vector2(5, -12),
		Vector2(10, -3), Vector2(7, 7), Vector2(-7, 7)
	])
	hood.color = Color("#716b58")
	pilgrim.add_child(hood)
	var face := Polygon2D.new()
	face.position = Vector2(0, -35)
	face.polygon = PackedVector2Array([
		Vector2(-4, -2), Vector2(4, -2), Vector2(4, 4), Vector2(-4, 4)
	])
	face.color = Color("#9b876e")
	pilgrim.add_child(face)
	var satchel := Polygon2D.new()
	satchel.position = Vector2(-9, -15)
	satchel.polygon = PackedVector2Array([
		Vector2(-5, -5), Vector2(4, -7), Vector2(7, 5),
		Vector2(-4, 7)
	])
	satchel.color = Color("#67533c")
	pilgrim.add_child(satchel)
	var name_label := Label.new()
	name_label.text = "ПАЛОМНИК"
	name_label.position = Vector2(-29, -61)
	name_label.add_theme_font_size_override("font_size", 6)
	name_label.add_theme_color_override("font_color", Color("#bcb39e"))
	pilgrim.add_child(name_label)

func _build_village_square() -> void:
	# A broken paved court ties the chapel, well and surviving houses into one place.
	var plaza := Polygon2D.new()
	plaza.polygon = PackedVector2Array([
		_iso(-250, -310), _iso(210, -330), _iso(360, -80),
		_iso(210, 190), _iso(-250, 170), _iso(-390, -80)
	])
	plaza.color = Color("#343832")
	plaza.z_index = -94
	add_child(plaza)
	var rng := RandomNumberGenerator.new()
	rng.seed = 78112
	for i in range(72):
		var lx := rng.randf_range(-310.0, 300.0)
		var ly := rng.randf_range(-300.0, 160.0)
		var center := _iso(lx, ly)
		var tile := Polygon2D.new()
		var w := rng.randf_range(5.0, 13.0)
		var h := rng.randf_range(2.5, 6.0)
		tile.polygon = PackedVector2Array([
			Vector2(-w, 0), Vector2(-w * 0.45, -h),
			Vector2(w * 0.72, -h * 0.65), Vector2(w, h * 0.25),
			Vector2(-w * 0.35, h)
		])
		tile.position = center
		tile.color = [Color("#484940"), Color("#3d4039"), Color("#555247"), Color("#303731")][rng.randi_range(0, 3)]
		tile.z_index = -92
		add_child(tile)
	# A low, broken curb defines the old gathering place without blocking movement.
	for i in range(9):
		var post := Polygon2D.new()
		var at := _iso(-280.0 + float(i) * 67.0, 165.0)
		post.position = at
		post.polygon = PackedVector2Array([
			Vector2(-5, 0), Vector2(-4, -12), Vector2(4, -14),
			Vector2(6, 0), Vector2(0, 3)
		])
		post.color = Color("#4b493f")
		post.z_index = -1
		add_child(post)

func _build_npc() -> void:
	# The village keeper is an environmental character, not a combat actor.
	var npc := Node2D.new()
	npc.position = _iso(-20, -60)
	npc.z_index = 0
	add_child(npc)
	_add_circle_obstacle(npc, 8.0)
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-13, 1), Vector2(-8, -4), Vector2(8, -4),
		Vector2(14, 1), Vector2(7, 5), Vector2(-8, 5)
	])
	shadow.color = Color(0.0, 0.0, 0.0, 0.55)
	npc.add_child(shadow)
	var cloak := Polygon2D.new()
	cloak.position = Vector2(0, -18)
	cloak.polygon = PackedVector2Array([
		Vector2(0, -23), Vector2(10, -17), Vector2(13, 2),
		Vector2(8, 9), Vector2(-9, 9), Vector2(-13, 2), Vector2(-9, -17)
	])
	cloak.color = Color("#39332f")
	npc.add_child(cloak)
	var hood := Polygon2D.new()
	hood.position = Vector2(0, -37)
	hood.polygon = PackedVector2Array([
		Vector2(-9, -2), Vector2(-5, -12), Vector2(4, -13),
		Vector2(10, -4), Vector2(8, 7), Vector2(-8, 7)
	])
	hood.color = Color("#65594a")
	npc.add_child(hood)
	var face := Polygon2D.new()
	face.position = Vector2(0, -35)
	face.polygon = PackedVector2Array([
		Vector2(-4, -3), Vector2(4, -3), Vector2(5, 4), Vector2(-5, 4)
	])
	face.color = Color("#a18b70")
	npc.add_child(face)
	var shawl := Polygon2D.new()
	shawl.position = Vector2(0, -19)
	shawl.polygon = PackedVector2Array([
		Vector2(-10, -12), Vector2(0, -5), Vector2(10, -12),
		Vector2(7, -3), Vector2(-7, -3)
	])
	shawl.color = Color("#75644e")
	npc.add_child(shawl)
	var lantern := Polygon2D.new()
	lantern.position = Vector2(12, -20)
	lantern.polygon = PackedVector2Array([
		Vector2(-4, -7), Vector2(4, -7), Vector2(5, 5),
		Vector2(-5, 5)
	])
	lantern.color = Color("#9a7950")
	npc.add_child(lantern)
	var lantern_glass := Polygon2D.new()
	lantern_glass.position = Vector2(12, -20)
	lantern_glass.polygon = PackedVector2Array([
		Vector2(-2, -4), Vector2(2, -4), Vector2(2, 3), Vector2(-2, 3)
	])
	lantern_glass.color = Color("#c18b4e")
	npc.add_child(lantern_glass)
	var lantern_light := PointLight2D.new()
	lantern_light.position = Vector2(12, -22)
	lantern_light.color = Color("#c18b62")
	lantern_light.energy = 0.24
	lantern_light.texture = _make_light_texture()
	lantern_light.texture_scale = 0.65
	npc.add_child(lantern_light)
	brazier_lights.append(lantern_light)
	var name_label := Label.new()
	name_label.text = "ЭЙРА"
	name_label.position = Vector2(-20, -62)
	name_label.add_theme_color_override("font_color", Color("#c8bda7"))
	name_label.add_theme_font_size_override("font_size", 7)
	npc.add_child(name_label)

func _register_location_interactions() -> void:
	interactables = [
		{"id": "keeper", "name": "Смотрительница Эйра", "position": _iso(-20, -60)},
		{"id": "well", "name": "Старый колодец", "position": _iso(-90, -180)},
		{"id": "chapel", "name": "Разрушенная часовня", "position": _iso(-760, -560)},
		{"id": "house", "name": "Пепелище у дома", "position": _iso(280, -110)},
		{"id": "memorial", "name": "Камень памяти", "position": _iso(440, 230)},
		{"id": "pilgrim", "name": "Старый паломник", "position": _iso(620, 320)},
		{"id": "stall", "name": "Заброшенная лавка", "position": _iso(100, -200)}
	]

func _update_interaction_target() -> void:
	nearby_interactable = {}
	var nearest_distance := 72.0
	for point in interactables:
		var distance: float = player.global_position.distance_to(point["position"])
		if distance < nearest_distance:
			nearest_distance = distance
			nearby_interactable = point
	var can_interact := not nearby_interactable.is_empty()
	interact_button.visible = can_interact
	if can_interact:
		interaction_hint.text = "E  •  " + str(nearby_interactable["name"])
	else:
		interaction_hint.text = "Исследуйте Пепельную Пристань"

func _interact() -> void:
	if nearby_interactable.is_empty():
		return
	var point_id: String = nearby_interactable["id"]
	var message := ""
	var dialogue_panel_node := get_tree().get_first_node_in_group("dialogue_panel")
	match point_id:
		"keeper":
			if quest_stage == 0:
				message = "Эйра: «Ты пришёл не вовремя. Пепел снова падает с неба, а колодец поёт под землёй. Найди, откуда идёт этот звук»."
				quest_stage = 1
				objective_label.text = "ЗАДАНИЕ  •  Осмотреть старый колодец"
			else:
				message = "Эйра: «Не задерживайся у часовни после сумерек. Камни там помнят больше живых»."
		"well":
			if quest_stage <= 1:
				message = "Вода давно ушла. На внутреннем камне выцарапан знак часовни. Под ним видны свежие следы золы."
				quest_stage = 2
				objective_label.text = "ЗАДАНИЕ  •  Проверить разрушенную часовню"
			else:
				message = "Из глубины доносится глухой звон. На поверхности воды нет — только холодный пепел."
		"chapel":
			if quest_stage >= 2:
				message = "Под осыпавшейся плитой обнаруживается старая запись: «Когда последний огонь погаснет, память останется в камне»."
				quest_stage = 3
				objective_label.text = "ЗАДАНИЕ  •  Вернуться к Эйре"
			else:
				message = "Дверь часовни завалена. На камне у входа виден почти стёртый знак."
		"house":
			message = "В очаге лежит слой серого пепла. Среди углей сохранилась детская деревянная фигурка."
		"memorial":
			message = "Имена на камне почти стёрты дождём. Одно место оставлено пустым — будто кого-то ещё ждут."
		"pilgrim":
			message = "Паломник: «Я пришёл сюда за именем, которого больше нет. Но камень всё ещё тёплый. Значит, кто-то помнит»."
		"stall":
			message = "Под истлевшей тканью лежит пустая мерная чаша и несколько засохших трав. Торговцы ушли, не забрав даже свои записи."
	if quest_stage == 3 and point_id == "keeper":
		message = "Эйра долго молчит. «Значит, память ещё жива. Теперь я могу оставить деревню». Впервые за много лет она гасит фонарь."
		quest_stage = 4
		objective_label.text = "ЗАДАНИЕ ВЫПОЛНЕНО  •  Пепел и память"
	dialogue_label.text = message
	dialogue_label.visible = true
	if dialogue_panel_node:
		dialogue_panel_node.visible = true


func _build_environment_details() -> void:
	# A final environmental pass: landmarks, weathering and readable foreground
	# silhouettes make the clearing feel inhabited long before the player arrived.
	var rng := RandomNumberGenerator.new()
	rng.seed = 604211

	# Broken low walls frame the abandoned settlement and guide the eye toward
	# the open routes. Their gaps are intentional so they never become barriers.
	var wall_runs := [
		[Vector2(-610, 190), Vector2(-390, 240), 7],
		[Vector2(520, -300), Vector2(760, -250), 6],
		[Vector2(-1160, 170), Vector2(-980, 230), 5]
	]
	for run in wall_runs:
		var a: Vector2 = run[0]
		var b: Vector2 = run[1]
		var count: int = run[2]
		for i in range(count):
			if i == 2 or (i == 4 and count > 5):
				continue
			var t := float(i) / float(count - 1)
			var logical: Vector2 = a.lerp(b, t)
			var block := Node2D.new()
			block.position = _iso(logical.x, logical.y)
			block.z_index = 0
			add_child(block)
			var w := rng.randf_range(11.0, 17.0)
			var h := rng.randf_range(5.0, 9.0)
			_add_diamond(block, Vector2(2, 4), Vector2(w + 2, h + 2), Color(0.0, 0.0, 0.0, 0.35))
			var stone := Polygon2D.new()
			stone.polygon = PackedVector2Array([
				Vector2(-w, 0), Vector2(-w * 0.72, -h),
				Vector2(w * 0.65, -h * 0.8), Vector2(w, 0),
				Vector2(w * 0.72, h * 0.45), Vector2(-w * 0.7, h * 0.5)
			])
			stone.color = [Color("#45463f"), Color("#383d39"), Color("#555044")][rng.randi_range(0, 2)]
			block.add_child(stone)
			var crack := Line2D.new()
			crack.points = PackedVector2Array([Vector2(-2, -h + 1), Vector2(1, -2), Vector2(-1, 1)])
			crack.width = 1.0
			crack.default_color = Color("#252b28", 0.8)
			block.add_child(crack)

	# Fallen trunks and snapped stumps add a second, lower silhouette layer.
	_add_fallen_trunk(_iso(-1120, 80), 0.92, -0.22)
	_add_fallen_trunk(_iso(1080, 520), 1.12, 0.18)
	_add_fallen_trunk(_iso(860, -520), 0.78, -0.12)
	for logical in [Vector2(-1280, -360), Vector2(-690, 590), Vector2(1120, -300), Vector2(1320, 180), Vector2(650, 720)]:
		_add_stump(_iso(logical.x, logical.y), rng.randf_range(0.72, 1.18))

	# Weathered standing stones act as distant, memorable navigation markers.
	_add_waystone(_iso(-1280, -610), 0.88)
	_add_waystone(_iso(1260, 610), 1.05)
	_add_waystone(_iso(1010, -660), 0.72)

	# Scorched earth and shallow, cold puddles break up broad flat ground.
	for i in range(24):
		var logical := Vector2(rng.randf_range(-1260.0, 1260.0), rng.randf_range(-690.0, 690.0))
		if absf(logical.x) < 480.0 and absf(logical.y) < 330.0:
			continue
		var scar := Polygon2D.new()
		var center := _iso(logical.x, logical.y)
		var rx := rng.randf_range(8.0, 22.0)
		var ry := rng.randf_range(3.0, 7.0)
		scar.position = center
		scar.polygon = PackedVector2Array([
			Vector2(-rx, 0), Vector2(-rx * 0.45, -ry),
			Vector2(rx * 0.65, -ry * 0.7), Vector2(rx, 0),
			Vector2(rx * 0.3, ry), Vector2(-rx * 0.7, ry * 0.6)
		])
		scar.color = Color("#252a26", rng.randf_range(0.18, 0.34))
		scar.z_index = -86
		add_child(scar)

	for logical in [Vector2(-620, -420), Vector2(560, 510), Vector2(1160, -120), Vector2(-1260, 480)]:
		var pool := Polygon2D.new()
		pool.position = _iso(logical.x, logical.y)
		pool.polygon = PackedVector2Array([
			Vector2(-20, 0), Vector2(-10, -5), Vector2(13, -4),
			Vector2(22, 0), Vector2(8, 5), Vector2(-13, 4)
		])
		pool.color = Color("#202b2c", 0.58)
		pool.z_index = -85
		add_child(pool)
		var glint := Line2D.new()
		glint.points = PackedVector2Array([Vector2(-8, -1), Vector2(1, -2), Vector2(8, -1)])
		glint.width = 1.0
		glint.default_color = Color("#7d8983", 0.24)
		pool.add_child(glint)


func _add_fallen_trunk(at: Vector2, size: float, angle: float) -> void:
	var trunk := Node2D.new()
	trunk.position = at
	trunk.rotation = angle
	trunk.scale = Vector2.ONE * size
	trunk.z_index = 0
	add_child(trunk)
	_add_diamond(trunk, Vector2(3, 5), Vector2(42, 9), Color(0.0, 0.0, 0.0, 0.42))
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-42, -4), Vector2(-34, -10), Vector2(29, -8),
		Vector2(43, -2), Vector2(36, 7), Vector2(-31, 8)
	])
	body.color = Color("#39352d")
	trunk.add_child(body)
	for i in range(5):
		var bark := Line2D.new()
		var x := -25.0 + float(i) * 12.0
		bark.points = PackedVector2Array([Vector2(x, -6), Vector2(x + 4, 1), Vector2(x + 1, 6)])
		bark.width = 1.4
		bark.default_color = Color("#242923")
		trunk.add_child(bark)
	var end := Polygon2D.new()
	end.position = Vector2(40, -1)
	end.polygon = PackedVector2Array([Vector2(-4, -5), Vector2(3, -4), Vector2(5, 2), Vector2(-2, 5)])
	end.color = Color("#71634d")
	trunk.add_child(end)


func _add_stump(at: Vector2, size: float) -> void:
	var stump := Node2D.new()
	stump.position = at
	stump.scale = Vector2.ONE * size
	stump.z_index = 0
	add_child(stump)
	_add_diamond(stump, Vector2(2, 4), Vector2(12, 5), Color(0.0, 0.0, 0.0, 0.4))
	var base := Polygon2D.new()
	base.polygon = PackedVector2Array([
		Vector2(-9, 0), Vector2(-7, -15), Vector2(-3, -19),
		Vector2(6, -17), Vector2(9, 0), Vector2(5, 3), Vector2(-6, 3)
	])
	base.color = Color("#39362e")
	stump.add_child(base)
	var cut := Polygon2D.new()
	cut.position = Vector2(0, -17)
	cut.polygon = PackedVector2Array([
		Vector2(-6, 0), Vector2(-3, -3), Vector2(4, -3),
		Vector2(7, 0), Vector2(3, 3), Vector2(-4, 3)
	])
	cut.color = Color("#75664f")
	stump.add_child(cut)


func _add_waystone(at: Vector2, size: float) -> void:
	var marker := Node2D.new()
	marker.position = at
	marker.scale = Vector2.ONE * size
	marker.z_index = 0
	add_child(marker)
	_add_diamond(marker, Vector2(3, 5), Vector2(17, 7), Color(0.0, 0.0, 0.0, 0.45))
	var stone := Polygon2D.new()
	stone.polygon = PackedVector2Array([
		Vector2(-10, 0), Vector2(-9, -34), Vector2(-4, -43),
		Vector2(5, -40), Vector2(11, -30), Vector2(9, 0),
		Vector2(2, 4), Vector2(-7, 3)
	])
	stone.color = Color("#55564e")
	marker.add_child(stone)
	var face := Polygon2D.new()
	face.polygon = PackedVector2Array([
		Vector2(-5, -30), Vector2(-2, -36), Vector2(4, -34),
		Vector2(5, -5), Vector2(-3, -4)
	])
	face.color = Color("#777365", 0.72)
	marker.add_child(face)
	var rune := Line2D.new()
	rune.points = PackedVector2Array([Vector2(0, -28), Vector2(-3, -21), Vector2(2, -16), Vector2(-1, -9)])
	rune.width = 1.5
	rune.default_color = Color("#292f2b")
	marker.add_child(rune)

func _build_rubble() -> void:
	# Small, irregular debris clusters break up the empty ground around ruined structures.
	var rng := RandomNumberGenerator.new()
	rng.seed = 88421
	var sites := [
		_iso(360, -70), _iso(220, -190), _iso(-520, 80),
		_iso(-720, -470), _iso(680, 170), _iso(-870, 210),
		_iso(470, 260), _iso(-120, -230), _iso(810, 80)
	]
	for site in sites:
		var cluster := Node2D.new()
		cluster.position = site
		cluster.z_index = 0
		add_child(cluster)
		for i in range(rng.randi_range(4, 8)):
			var rock := Polygon2D.new()
			var w := rng.randf_range(4.0, 12.0)
			var h := rng.randf_range(2.0, 6.0)
			var offset := Vector2(rng.randf_range(-32.0, 32.0), rng.randf_range(-13.0, 13.0))
			rock.position = offset
			rock.polygon = PackedVector2Array([
				Vector2(-w, 0), Vector2(-w * 0.35, -h),
				Vector2(w * 0.75, -h * 0.7), Vector2(w, h * 0.2),
				Vector2(-w * 0.45, h)
			])
			rock.color = [Color("#30332f"), Color("#41413a"), Color("#252b29"), Color("#555148")][rng.randi_range(0, 3)]
			cluster.add_child(rock)
			var shadow := Polygon2D.new()
			shadow.position = offset + Vector2(2.0, 3.0)
			shadow.polygon = rock.polygon
			shadow.color = Color(0.0, 0.0, 0.0, 0.28)
			cluster.add_child(shadow)
			cluster.move_child(shadow, 0)

func _build_village() -> void:
	_add_ruined_house(_iso(280, -110), 1.0)
	_add_ruined_house(_iso(-460, 40), 0.82)
	_add_ruined_chapel(_iso(-760, -560), 0.78)
	_add_well(_iso(-90, -180))
	_add_broken_fence(_iso(440, 230))
	_add_brazier(_iso(-300, 330))
	_add_brazier(_iso(320, -10))
	_add_imported_ruin(_iso(720, 140), 2.35, 0.0, false)
	_add_imported_ruin(_iso(-920, 180), 1.85, -8.0, true)

func _add_ruined_house(at: Vector2, scale_factor: float) -> void:
	var house := Node2D.new()
	house.position = at
	house.scale = Vector2.ONE * scale_factor
	house.z_index = 0
	add_child(house)
	_add_rectangle_obstacle(house, Vector2(104, 38), Vector2(0, 9))
	# A single illustrated sprite replaces the old blocky polygon placeholder.
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-150, 12), Vector2(0, -42), Vector2(160, 12),
		Vector2(0, 68)
	])
	shadow.color = Color(0.005, 0.008, 0.007, 0.62)
	house.add_child(shadow)
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/ruined_house.svg")
	sprite.position = Vector2(0, -96)
	sprite.scale = Vector2.ONE * 0.43
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	house.add_child(sprite)


func _add_ruined_chapel(at: Vector2, scale_factor: float) -> void:
	var chapel := Node2D.new()
	chapel.position = at
	chapel.scale = Vector2.ONE * scale_factor
	chapel.z_index = 0
	add_child(chapel)
	_add_rectangle_obstacle(chapel, Vector2(122, 42), Vector2(0, 10))
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-150, 18), Vector2(0, -42), Vector2(170, 18),
		Vector2(0, 76)
	])
	shadow.color = Color(0.003, 0.006, 0.006, 0.68)
	chapel.add_child(shadow)
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/ruined_chapel.svg")
	sprite.position = Vector2(0, -104)
	sprite.scale = Vector2.ONE * 0.40
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	chapel.add_child(sprite)

func _add_imported_ruin(at: Vector2, scale_factor: float, angle: float = 0.0, mirrored: bool = false) -> void:
	# Original CC0 ruin illustration; use the actual ruin texture, not a terrain-atlas tile.
	var ruin := Node2D.new()
	ruin.position = at
	ruin.rotation_degrees = angle
	ruin.z_index = 0
	add_child(ruin)
	var shadow := Polygon2D.new()
	shadow.polygon = PackedVector2Array([
		Vector2(-78, 4), Vector2(-4, -26), Vector2(82, 6),
		Vector2(4, 34)
	])
	shadow.color = Color(0.002, 0.004, 0.004, 0.62)
	ruin.add_child(shadow)
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/imported_ruins_cc0.svg")
	sprite.position = Vector2(0, -54)
	var ruin_scale := scale_factor * 0.60
	sprite.scale = Vector2(-ruin_scale if mirrored else ruin_scale, ruin_scale)
	sprite.modulate = Color("#a5a394")
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ruin.add_child(sprite)


func _add_well(at: Vector2) -> void:
	var well := Node2D.new()
	well.position = at
	well.z_index = 0
	add_child(well)
	_add_circle_obstacle(well, 23.0)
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
	fence.z_index = 0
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
	brazier.z_index = 0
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
	brazier_lights.append(light)

func _make_light_texture() -> Texture2D:
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in range(64):
		for x in range(64):
			var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
			var raw_alpha := pow(maxf(0.0, 1.0 - d), 2.4) * 0.75
			# Four broad light steps avoid a soft, modern bloom look.
			var a: float = round(raw_alpha * 4.0) / 4.0
			image.set_pixel(x, y, Color(1.0, 0.72, 0.42, a))
	return ImageTexture.create_from_image(image)

func _build_player() -> void:
	player = PLAYER_SCRIPT.new()
	player.position = PLAYER_START
	player.z_index = 0
	player.y_sort_enabled = true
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
	camera.zoom = Vector2(0.91, 0.91)
	player.add_child(camera)
	camera.make_current()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# A restrained screen-space vignette unifies the scene and gives the ruined
	# settlement a deeper, more cinematic frame without hiding gameplay details.
	var vignette := ColorRect.new()
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vignette_shader := Shader.new()
	vignette_shader.code = """
shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 p = UV - vec2(0.5);
	float distance_from_center = length(p * vec2(1.0, 0.78));
	float edge = smoothstep(0.30, 0.78, distance_from_center);
	vec2 pixel = floor(UV * vec2(480.0, 270.0));
	float grain = fract(sin(dot(pixel, vec2(12.9898, 78.233))) * 43758.5453);
	float alpha = edge * 0.43 + grain * 0.018;
	COLOR = vec4(vec3(0.008, 0.012, 0.012), alpha);
}
"""
	var vignette_material := ShaderMaterial.new()
	vignette_material.shader = vignette_shader
	vignette.material = vignette_material
	layer.add_child(vignette)
	mobile_hint = Label.new()
	mobile_hint.text = "ASHEN VEIL  •  ПЕПЕЛЬНАЯ ПРИСТАНЬ"
	mobile_hint.position = Vector2(14, 10)
	mobile_hint.add_theme_color_override("font_color", Color("#c2bba9"))
	mobile_hint.add_theme_font_size_override("font_size", 9)
	layer.add_child(mobile_hint)

	objective_label = Label.new()
	objective_label.text = "ЗАДАНИЕ  •  Поговорить со смотрительницей"
	objective_label.position = Vector2(14, 27)
	objective_label.size = Vector2(300, 22)
	objective_label.add_theme_color_override("font_color", Color("#a69d87"))
	objective_label.add_theme_font_size_override("font_size", 7)
	layer.add_child(objective_label)

	var dialogue_panel := Panel.new()
	dialogue_panel.position = Vector2(10, 45)
	dialogue_panel.size = Vector2(338, 64)
	var dialogue_style := StyleBoxFlat.new()
	dialogue_style.bg_color = Color(0.035, 0.045, 0.043, 0.91)
	dialogue_style.border_color = Color("#706958")
	dialogue_style.set_border_width_all(1)
	dialogue_style.set_corner_radius_all(2)
	dialogue_style.content_margin_left = 7
	dialogue_style.content_margin_right = 7
	dialogue_style.content_margin_top = 5
	dialogue_style.content_margin_bottom = 5
	dialogue_panel.add_theme_stylebox_override("panel", dialogue_style)
	dialogue_panel.visible = false
	dialogue_panel.add_to_group("dialogue_panel")
	layer.add_child(dialogue_panel)

	dialogue_label = Label.new()
	dialogue_label.position = Vector2(18, 50)
	dialogue_label.size = Vector2(322, 54)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_color_override("font_color", Color("#e0d9c8"))
	dialogue_label.add_theme_font_size_override("font_size", 8)
	dialogue_label.add_theme_color_override("font_shadow_color", Color("#090d0d"))
	dialogue_label.add_theme_constant_override("shadow_offset_x", 1)
	dialogue_label.add_theme_constant_override("shadow_offset_y", 1)
	dialogue_label.visible = false
	layer.add_child(dialogue_label)

	interaction_hint = Label.new()
	interaction_hint.position = Vector2(132, 235)
	interaction_hint.size = Vector2(210, 20)
	interaction_hint.add_theme_color_override("font_color", Color("#d0c7b2"))
	interaction_hint.add_theme_font_size_override("font_size", 7)
	layer.add_child(interaction_hint)

	var pad = touch_pad_script.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	pad.offset_left = 15
	pad.offset_top = -110
	pad.offset_right = 110
	pad.offset_bottom = -15
	pad.custom_minimum_size = Vector2(95, 95)
	layer.add_child(pad)
	pad.move_changed.connect(Callable(player, "set_touch_input"))

	interact_button = Button.new()
	interact_button.text = "ОСМОТРЕТЬ"
	interact_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	interact_button.offset_left = -112
	interact_button.offset_top = -68
	interact_button.offset_right = -14
	interact_button.offset_bottom = -17
	interact_button.add_theme_font_size_override("font_size", 8)
	interact_button.modulate = Color("#d0c8b7")
	interact_button.visible = false
	layer.add_child(interact_button)
	interact_button.pressed.connect(_interact)

func _process(delta: float) -> void:
	atmosphere_clock += delta
	_update_interaction_target()
	_update_quest_marker()
	if Input.is_action_just_pressed("interact"):
		_interact()
	# Slow, subtle fog drift gives the world motion without making the camera or scene shake.
	for i in range(fog_layers.size()):
		var fog := fog_layers[i]
		fog.position.x += sin(atmosphere_clock * 0.11 + float(i) * 1.7) * delta * 3.0
		fog.position.y += cos(atmosphere_clock * 0.08 + float(i) * 1.3) * delta * 1.2
	# Ash drifts slowly through the air; wrap it around the playable clearing.
	for i in range(ash_motes.size()):
		var mote := ash_motes[i]
		mote.position += ash_drift[i] * delta
		var mote_tint := mote.modulate
		mote_tint.a = 0.22 + sin(atmosphere_clock * 0.7 + float(i) * 1.9) * 0.08
		mote.modulate = mote_tint
		if mote.position.y < -700.0:
			mote.position.y = 700.0
			mote.position.x = fposmod(mote.position.x + 180.0, 1500.0) - 750.0
	# Braziers breathe gently; the light never pulses hard enough to distract from movement.
	for i in range(brazier_lights.size()):
		var light := brazier_lights[i]
		light.energy = 0.52 + sin(atmosphere_clock * 2.1 + float(i) * 2.4) * 0.035
		light.texture_scale = 1.68 + sin(atmosphere_clock * 1.6 + float(i)) * 0.045
	if mobile_hint:
		mobile_hint.visible = true
