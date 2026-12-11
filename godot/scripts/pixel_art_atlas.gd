extends RefCounted

const ATLAS_TEXTURE: Texture2D = preload("res://art/pixel_world_atlas.png")

static func create_atlas() -> Texture2D:
	return ATLAS_TEXTURE
