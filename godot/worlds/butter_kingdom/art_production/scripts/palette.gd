extends RefCounted
## Shared texture and material cache, so repeated art assemblies reuse GPU resources.
const DIR := "res://worlds/butter_kingdom/art_production/textures/"
static var cache: Dictionary = {}

static func get_material(name: String) -> StandardMaterial3D:
	if cache.has(name): return cache[name]
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(DIR + name + "_albedo.png")
	material.normal_enabled = true
	material.normal_texture = load(DIR + name + "_normal.png")
	material.normal_scale = 0.45
	material.roughness_texture = load(DIR + name + "_roughness.png")
	material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	material.roughness = 1.0
	material.metallic = 0.55 if name == "metal" else 0.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	cache[name] = material
	return material
