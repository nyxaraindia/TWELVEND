class_name Mats
extends RefCounted
## Shared material library. Triplanar mapping keeps 1-unit box primitives from
## stretching their textures on long walls and floors.

const TEX := "res://assets/generated/textures/"

static var _cache: Dictionary = {}

static func _t(name: String) -> Texture2D:
	var p := TEX + name + ".png"
	if not ResourceLoader.exists(p):
		return null
	return load(p) as Texture2D

static func _base(name: String, tri: bool = true, scale: float = 0.5) -> StandardMaterial3D:
	var key := "%s_%s_%s" % [name, tri, scale]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = _t(name)
	m.normal_enabled = true
	m.normal_texture = _t(name + "_normal")
	m.normal_scale = 1.0
	m.roughness = 0.9
	m.uv1_triplanar = tri
	m.uv1_world_triplanar = tri
	m.uv1_scale = Vector3(scale, scale, scale)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_cache[key] = m
	return m

static func get_material(name: String) -> Material:
	if _cache.has(name):
		return _cache[name]
	var m: StandardMaterial3D
	match name:
		"plaster":
			m = _base("plaster", true, 0.48)
			m.albedo_color = Color(0.86, 0.82, 0.74)
			m.roughness = 0.95
		"plaster_dark":
			m = _base("plaster", true, 0.48)
			m.albedo_color = Color(0.52, 0.48, 0.42)
			m.roughness = 0.98
		"laterite":
			m = _base("laterite", true, 0.42)
			m.albedo_color = Color(0.82, 0.64, 0.55)
			m.roughness = 1.0
		"teak":
			m = _base("teak", true, 0.55)
			m.albedo_color = Color(0.72, 0.60, 0.48)
			m.roughness = 0.72
		"darkwood":
			m = _base("darkwood", true, 0.6)
			m.albedo_color = Color(0.62, 0.55, 0.48)
			m.roughness = 0.6
		"floor":
			m = _base("floorstone", true, 0.30)
			m.albedo_color = Color(0.72, 0.72, 0.68)
			m.roughness = 0.55
			m.metallic = 0.08
		"courtyard":
			m = _base("courtyardstone", true, 0.24)
			m.albedo_color = Color(0.54, 0.58, 0.54)
			m.roughness = 0.18
			m.metallic = 0.12
		"woodfloor":
			m = _base("woodfloor", true, 0.55)
			m.albedo_color = Color(0.66, 0.54, 0.42)
			m.roughness = 0.5
		"fabric_red":
			m = _base("fabric_red", true, 1.2)
			m.roughness = 1.0
		"fabric_cream":
			m = _base("fabric_cream", true, 1.2)
			m.roughness = 1.0
		"fabric_teal":
			m = _base("fabric_teal", true, 1.2)
			m.roughness = 1.0
		"paper":
			m = _base("paper", false, 1.0)
			m.roughness = 0.95
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"brass":
			m = _base("brass", true, 1.6)
			m.metallic = 0.85
			m.roughness = 0.28
		"roof":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.23, 0.085, 0.055)
			m.roughness = 0.92
		"roof_edge":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.11, 0.075, 0.055)
			m.roughness = 0.9
		"stone":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.28, 0.27, 0.24)
			m.roughness = 0.95
		"black":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.012, 0.011, 0.013)
			m.roughness = 1.0
		"black_cloth":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.04, 0.04, 0.046)
			m.roughness = 1.0
		"white_cloth":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.62, 0.59, 0.51)
			m.roughness = 0.95
		"skin":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.36, 0.255, 0.19)
			m.roughness = 0.8
		"skin_pale":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.46, 0.38, 0.31)
			m.roughness = 0.85
		"grey_hair":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.55, 0.53, 0.48)
			m.roughness = 0.9
		"water":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.012, 0.035, 0.04)
			m.metallic = 0.55
			m.roughness = 0.06
			m.normal_enabled = true
			m.normal_texture = _t("water_normal")
			m.normal_scale = 0.55
			m.uv1_scale = Vector3(6, 6, 1)
		"window":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.02, 0.03, 0.045)
			m.emission_enabled = true
			m.emission = Color(0.055, 0.085, 0.115)
			m.emission_energy_multiplier = 0.55
			m.roughness = 0.15
			m.metallic = 0.3
		"window_warm":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.10, 0.06, 0.03)
			m.emission_enabled = true
			m.emission = Color(0.95, 0.58, 0.24)
			m.emission_energy_multiplier = 0.9
		"flame":
			m = StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(1.0, 0.66, 0.26)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.55, 0.16)
			m.emission_energy_multiplier = 3.5
		"moonlight":
			m = StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(0.45, 0.58, 0.72, 0.16)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"mirror":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.02, 0.025, 0.03)
			m.metallic = 1.0
			m.roughness = 0.05
		"rain":
			m = StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(0.55, 0.64, 0.72, 0.30)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"glow_red":
			m = StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = Color(0.55, 0.05, 0.04)
			m.emission_enabled = true
			m.emission = Color(0.7, 0.05, 0.03)
			m.emission_energy_multiplier = 2.0
		"mud":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.115, 0.085, 0.062)
			m.roughness = 0.35
			m.metallic = 0.05
		"clay":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.30, 0.135, 0.078)
			m.roughness = 0.95
		"clay_dark":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.18, 0.085, 0.052)
			m.roughness = 1.0
		"iron":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.055, 0.06, 0.06)
			m.roughness = 0.42
			m.metallic = 0.8
		"brick":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.20, 0.075, 0.048)
			m.roughness = 1.0
		"bark":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.055, 0.042, 0.032)
			m.roughness = 1.0
		"bamboo":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.28, 0.25, 0.14)
			m.roughness = 0.85
		"leaf":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.032, 0.07, 0.038)
			m.roughness = 0.95
		"silhouette":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.018, 0.017, 0.02)
			m.roughness = 1.0
		"water_red":
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.045, 0.012, 0.012)
			m.metallic = 0.6
			m.roughness = 0.08
			m.normal_enabled = true
			m.normal_texture = _t("water_normal")
			m.normal_scale = 0.5
			m.uv1_scale = Vector3(6, 6, 1)
		"book_a":
			m = color(Color(0.22, 0.09, 0.06), 0.9)
		"book_b":
			m = color(Color(0.12, 0.16, 0.10), 0.9)
		"book_c":
			m = color(Color(0.10, 0.10, 0.15), 0.9)
		"book_d":
			m = color(Color(0.30, 0.22, 0.11), 0.9)
		"book_e":
			m = color(Color(0.18, 0.13, 0.14), 0.9)
		_:
			m = StandardMaterial3D.new()
			m.albedo_color = Color(0.5, 0.5, 0.5)
	if not _cache.has(name):
		_cache[name] = m
	return m

static func photo(path: String, emission: float = 0.22) -> StandardMaterial3D:
	var key := "photo_" + path + str(emission)
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path) as Texture2D
	m.emission_enabled = true
	m.emission_texture = m.albedo_texture
	m.emission_energy_multiplier = emission
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cache[key] = m
	return m

static func color(c: Color, rough: float = 0.9, metal: float = 0.0) -> StandardMaterial3D:
	var key := "color_%s_%s_%s" % [c.to_html(), rough, metal]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	_cache[key] = m
	return m
