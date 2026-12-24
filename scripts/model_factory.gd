extends Node

# OverRushed v1.0 — Nintendo Toybox 3D Character, Critter, Enemy & Item Modeler (Godot 4.4)
# Autoload singleton (ModelFactory) — builds chunky outlined cel-shaded Q-version 3D models.

const TOON_SHADER := preload("res://shaders/nintendo_toon.gdshader")
const OUTLINE_SHADER := preload("res://shaders/ink_outline.gdshader")

var _mat_cache: Dictionary = {}
var _outline_cache: Dictionary = {}
var _octa_cache: Dictionary = {}
var _seen_zero_player: bool = false

# ==============================================================================
# CORE MATERIAL, MESH, LABEL & 3D BAR HELPERS
# ==============================================================================

func _get_outline_mat(outline_col: Color, outline_width: float) -> ShaderMaterial:
	var key := "%s_%.4f" % [outline_col.to_html(true), outline_width]
	if _outline_cache.has(key):
		return _outline_cache[key]
	var om := ShaderMaterial.new()
	om.shader = OUTLINE_SHADER
	om.set_shader_parameter("outline_color", outline_col)
	om.set_shader_parameter("outline_width", outline_width)
	_outline_cache[key] = om
	return om


func make_toon_mat(albedo: Color, opts: Dictionary = {}) -> ShaderMaterial:
	var secondary: Color = opts.get("secondary", albedo.darkened(0.14))
	var shadow_tint: Color = opts.get("shadow_tint", Color(0.30, 0.24, 0.48, 1.0))
	var rim_color: Color = opts.get("rim_color", Color(1.0, 0.96, 0.86, 1.0))
	var rim_strength: float = float(opts.get("rim_strength", 0.32))
	var rim_power: float = float(opts.get("rim_power", 3.2))
	var emission: Color = opts.get("emission", Color(0.0, 0.0, 0.0, 1.0))
	var emission_strength: float = float(opts.get("emission_strength", 0.0))
	var pattern_mode: int = int(opts.get("pattern_mode", 0))
	var pattern_scale: float = float(opts.get("pattern_scale", 0.5))
	var flow_speed: float = float(opts.get("flow_speed", 0.0))
	var use_outline: bool = bool(opts.get("outline", false))
	var outline_width: float = float(opts.get("outline_width", 0.022))
	var outline_col: Color = opts.get("outline_color", Color(0.14, 0.08, 0.20, 1.0))
	var unique: bool = bool(opts.get("unique", false))

	var cache_key := ""
	if not unique:
		cache_key = "%s|%s|%s|%s|%.2f|%.2f|%s|%.2f|%d|%.2f|%.2f|%d|%s|%.3f" % [
			albedo.to_html(true),
			secondary.to_html(true),
			shadow_tint.to_html(true),
			rim_color.to_html(true),
			rim_strength,
			rim_power,
			emission.to_html(true),
			emission_strength,
			pattern_mode,
			pattern_scale,
			flow_speed,
			1 if use_outline else 0,
			outline_col.to_html(true),
			outline_width,
		]
		if _mat_cache.has(cache_key):
			return _mat_cache[cache_key]

	var mat := ShaderMaterial.new()
	mat.shader = TOON_SHADER
	mat.set_shader_parameter("albedo_color", albedo)
	mat.set_shader_parameter("secondary_color", secondary)
	mat.set_shader_parameter("shadow_tint", shadow_tint)
	mat.set_shader_parameter("rim_color", rim_color)
	mat.set_shader_parameter("rim_strength", rim_strength)
	mat.set_shader_parameter("rim_power", rim_power)
	mat.set_shader_parameter("emission_color", emission)
	mat.set_shader_parameter("emission_strength", emission_strength)
	mat.set_shader_parameter("pattern_mode", pattern_mode)
	mat.set_shader_parameter("pattern_scale", pattern_scale)
	mat.set_shader_parameter("flow_speed", flow_speed)
	if use_outline:
		mat.next_pass = _get_outline_mat(outline_col, outline_width)

	if not unique:
		_mat_cache[cache_key] = mat
	return mat


func make_alpha_mat(
	albedo: Color,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	unshaded: bool = false,
	cull_disabled: bool = false,
	no_depth_test: bool = false
) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = albedo
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
		mat.roughness = 0.25
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	if cull_disabled:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if no_depth_test:
		mat.no_depth_test = true
	return mat


func add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	cast_shadow: bool = true
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func make_label3d(
	text: String,
	color: Color = Color(1.0, 0.96, 0.86),
	outline_col: Color = Color(0.14, 0.08, 0.20),
	pixel_size: float = 0.0085
) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = text
	lbl.modulate = color
	lbl.outline_modulate = outline_col
	lbl.pixel_size = pixel_size
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.outline_size = 10
	lbl.font_size = 34
	lbl.render_priority = 12
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return lbl


func make_3d_bar(width: float = 1.15, height: float = 0.14, fill_col: Color = Color(0.50, 0.93, 0.60)) -> Node3D:
	var bar := Node3D.new()
	bar.rotation.x = -0.68

	var border_mat := StandardMaterial3D.new()
	border_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	border_mat.albedo_color = Color(0.14, 0.08, 0.22, 0.95)
	border_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	border_mat.no_depth_test = true
	border_mat.render_priority = 8

	var bg_mat := StandardMaterial3D.new()
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bg_mat.albedo_color = Color(0.22, 0.16, 0.30, 0.92)
	bg_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bg_mat.no_depth_test = true
	bg_mat.render_priority = 9

	var fill_mat := StandardMaterial3D.new()
	fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fill_mat.albedo_color = fill_col
	fill_mat.no_depth_test = true
	fill_mat.render_priority = 10

	add_mesh(bar, _box(Vector3(width + 0.09, height + 0.08, 0.024)), border_mat, Vector3(0.0, 0.0, -0.012), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(bar, _box(Vector3(width, height, 0.028)), bg_mat, Vector3(0.0, 0.0, -0.004), Vector3.ZERO, Vector3.ONE, false)
	var fill_mesh := add_mesh(bar, _box(Vector3(width, height * 0.84, 0.036)), fill_mat, Vector3(0.0, 0.0, 0.006), Vector3.ZERO, Vector3.ONE, false)
	fill_mesh.name = "FillMesh"

	bar.set_meta("fill_mesh", fill_mesh)
	bar.set_meta("width", width)
	return bar


func update_bar(bar: Node3D, ratio: float, col: Variant = null) -> void:
	if bar == null or not bar.has_meta("fill_mesh"):
		return
	var fill_mesh: MeshInstance3D = bar.get_meta("fill_mesh")
	if fill_mesh == null:
		return
	var width: float = float(bar.get_meta("width", 1.15))
	var r: float = clampf(ratio, 0.0, 1.0)
	fill_mesh.visible = r > 0.005
	fill_mesh.scale.x = maxf(r, 0.001)
	fill_mesh.position.x = -width * 0.5 * (1.0 - r)
	if col is Color and fill_mesh.material_override is StandardMaterial3D:
		(fill_mesh.material_override as StandardMaterial3D).albedo_color = col


# ==============================================================================
# PRIMITIVE MESH CONSTRUCTORS
# ==============================================================================

func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


func _sphere(radius: float, height: float = -1.0, rings: int = 12, radial: int = 18) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = height if height > 0.0 else radius * 2.0
	m.rings = rings
	m.radial_segments = radial
	return m


func _cyl(top_r: float, bot_r: float, height: float, radial: int = 14) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = height
	m.radial_segments = radial
	return m


func _cap(radius: float, height: float, radial: int = 14) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = maxf(height, radius * 2.02)
	m.radial_segments = radial
	return m


func _torus(inner_r: float, outer_r: float, rings: int = 20, ring_seg: int = 10) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = minf(inner_r, outer_r - 0.005)
	m.outer_radius = outer_r
	m.rings = rings
	m.ring_segments = ring_seg
	return m


func _prism(size: Vector3) -> PrismMesh:
	var m := PrismMesh.new()
	m.size = size
	return m


func _octa(radius: float) -> ArrayMesh:
	var key := "%.3f" % radius
	if _octa_cache.has(key):
		return _octa_cache[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3(0.0, radius, 0.0)
	var bot := Vector3(0.0, -radius, 0.0)
	var rgt := Vector3(radius, 0.0, 0.0)
	var lft := Vector3(-radius, 0.0, 0.0)
	var fwd := Vector3(0.0, 0.0, radius)
	var bck := Vector3(0.0, 0.0, -radius)
	var tris := [
		[top, rgt, fwd],
		[top, fwd, lft],
		[top, lft, bck],
		[top, bck, rgt],
		[bot, fwd, rgt],
		[bot, lft, fwd],
		[bot, bck, lft],
		[bot, rgt, bck],
	]
	for tri in tris:
		var a: Vector3 = tri[0]
		var b: Vector3 = tri[1]
		var c: Vector3 = tri[2]
		var center := (a + b + c) / 3.0
		var n := (c - a).cross(b - a).normalized()
		if n.dot(center) < 0.0:
			var tmp := b
			b = c
			c = tmp
			n = -n
		st.set_normal(n)
		st.add_vertex(a)
		st.set_normal(n)
		st.add_vertex(b)
		st.set_normal(n)
		st.add_vertex(c)
	var mesh := st.commit()
	_octa_cache[key] = mesh
	return mesh


func _make_ground_ring(radius: float, thickness: float, col: Color, emission_energy: float = 0.65) -> Node3D:
	var g := Node3D.new()
	var mat := make_alpha_mat(col, Color(col.r, col.g, col.b, 1.0), emission_energy, true, true)
	mat.render_priority = 2
	add_mesh(g, _torus(maxf(radius - thickness, 0.05), radius, 26, 8), mat, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, Vector3(1.0, 0.16, 1.0), false)
	return g


func _add_cute_eyes(
	head: Node3D,
	z_off: float,
	y_off: float,
	x_sep: float,
	eye_r: float = 0.048,
	blush_col: Color = Color(0.98, 0.56, 0.64)
) -> void:
	var eye_mat := make_toon_mat(Color(0.10, 0.06, 0.15), {"rim_strength": 0.12})
	var shine_mat := make_toon_mat(Color(1.0, 1.0, 1.0), {"emission": Color(1.0, 1.0, 1.0), "emission_strength": 0.65, "rim_strength": 0.0})
	var blush_mat := make_toon_mat(blush_col, {"rim_strength": 0.10})
	for side in [-1.0, 1.0]:
		add_mesh(head, _sphere(eye_r, eye_r * 2.2, 8, 12), eye_mat, Vector3(side * x_sep, y_off, z_off), Vector3.ZERO, Vector3(0.95, 1.10, 0.65), false)
		add_mesh(head, _sphere(eye_r * 0.36, -1.0, 6, 8), shine_mat, Vector3(side * x_sep + 0.015, y_off + eye_r * 0.35, z_off + eye_r * 0.52), Vector3.ZERO, Vector3.ONE, false)
		add_mesh(head, _sphere(eye_r * 0.92, eye_r * 1.15, 6, 10), blush_mat, Vector3(side * (x_sep + 0.065), y_off - 0.055, z_off - 0.025), Vector3.ZERO, Vector3(1.15, 0.65, 0.45), false)


func _add_lifting_handles(parent: Node3D, half_w: float, y_pos: float) -> void:
	var brass_mat := make_toon_mat(Color(0.88, 0.68, 0.24), {"outline": true, "outline_width": 0.018, "rim_strength": 0.55})
	var wood_mat := make_toon_mat(Color(0.56, 0.32, 0.14), {"outline": true, "outline_width": 0.018})
	for side in [-1.0, 1.0]:
		var x_base: float = side * half_w
		var x_bar: float = side * (half_w + 0.15)
		add_mesh(parent, _cyl(0.036, 0.036, 0.20, 10), brass_mat, Vector3(x_base + side * 0.07, y_pos, 0.15), Vector3(0.0, 0.0, PI * 0.5))
		add_mesh(parent, _cyl(0.036, 0.036, 0.20, 10), brass_mat, Vector3(x_base + side * 0.07, y_pos, -0.15), Vector3(0.0, 0.0, PI * 0.5))
		add_mesh(parent, _cyl(0.048, 0.048, 0.44, 12), wood_mat, Vector3(x_bar, y_pos, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
		add_mesh(parent, _sphere(0.058, -1.0, 8, 10), brass_mat, Vector3(x_bar, y_pos, 0.21))
		add_mesh(parent, _sphere(0.058, -1.0, 8, 10), brass_mat, Vector3(x_bar, y_pos, -0.21))


func _add_star_mesh(parent: Node3D, mat: Material, pos: Vector3, radius: float = 0.085) -> Node3D:
	var s := Node3D.new()
	s.position = pos
	add_mesh(s, _octa(radius), mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.15, 0.42), false)
	add_mesh(s, _octa(radius * 0.85), mat, Vector3.ZERO, Vector3(0.0, 0.0, PI * 0.25), Vector3(1.0, 1.0, 0.40), false)
	parent.add_child(s)
	return s


# ==============================================================================
# 1. ITEMS: create_item_node(kind)
# ==============================================================================

func create_item_node(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Item_%s" % kind

	match kind:
		"raw_berry":
			var berry_mat := make_toon_mat(Color(0.56, 0.22, 0.86), {"outline": true, "outline_width": 0.020, "rim_strength": 0.52, "rim_color": Color(0.95, 0.80, 1.0)})
			var shine_mat := make_toon_mat(Color(1.0, 0.94, 1.0), {"emission": Color(1.0, 0.90, 1.0), "emission_strength": 0.5})
			var leaf_mat := make_toon_mat(Color(0.24, 0.78, 0.32), {"outline": true, "outline_width": 0.016})
			var stem_mat := make_toon_mat(Color(0.46, 0.28, 0.14), {"outline": true, "outline_width": 0.014})

			var positions := [
				Vector3(-0.11, 0.13, 0.06),
				Vector3(0.11, 0.13, 0.06),
				Vector3(0.0, 0.16, -0.09),
			]
			for bp in positions:
				add_mesh(root, _sphere(0.135, -1.0, 10, 14), berry_mat, bp)
				add_mesh(root, _sphere(0.036, -1.0, 6, 8), shine_mat, bp + Vector3(-0.04, 0.06, 0.09), Vector3.ZERO, Vector3.ONE, false)
			add_mesh(root, _cyl(0.022, 0.026, 0.16, 8), stem_mat, Vector3(0.0, 0.30, 0.0), Vector3(0.0, 0.0, 0.12))
			add_mesh(root, _sphere(0.11, 0.05, 8, 12), leaf_mat, Vector3(0.11, 0.32, 0.02), Vector3(0.2, 0.3, -0.35), Vector3(1.35, 0.42, 0.78))
			add_mesh(root, _sphere(0.09, 0.045, 8, 12), leaf_mat, Vector3(-0.09, 0.30, -0.03), Vector3(-0.15, -0.4, 0.38), Vector3(1.15, 0.40, 0.72))

		"raw_chili":
			var chili_mat := make_toon_mat(Color(0.95, 0.16, 0.16), {"outline": true, "outline_width": 0.020, "rim_strength": 0.45})
			var cap_mat := make_toon_mat(Color(0.24, 0.74, 0.26), {"outline": true, "outline_width": 0.016})
			add_mesh(root, _cap(0.105, 0.30, 12), chili_mat, Vector3(0.0, 0.20, 0.0), Vector3(0.0, 0.0, -0.32))
			add_mesh(root, _cyl(0.088, 0.042, 0.22, 12), chili_mat, Vector3(0.10, 0.11, 0.02), Vector3(0.0, 0.0, -0.95))
			add_mesh(root, _cyl(0.042, 0.008, 0.14, 10), chili_mat, Vector3(0.22, 0.07, 0.03), Vector3(0.0, 0.0, -1.35))
			add_mesh(root, _cyl(0.055, 0.095, 0.08, 10), cap_mat, Vector3(-0.06, 0.34, 0.0), Vector3(0.0, 0.0, 0.25))
			add_mesh(root, _cyl(0.020, 0.026, 0.14, 8), cap_mat, Vector3(-0.11, 0.42, 0.0), Vector3(0.0, 0.0, 0.58))

		"fried_chili":
			var hot_mat := make_toon_mat(Color(1.0, 0.30, 0.06), {
				"outline": true,
				"outline_width": 0.022,
				"emission": Color(1.0, 0.38, 0.06),
				"emission_strength": 0.78,
				"rim_strength": 0.60,
			})
			var sear_mat := make_toon_mat(Color(0.28, 0.10, 0.06))
			var flame_mat := make_toon_mat(Color(1.0, 0.80, 0.18), {
				"emission": Color(1.0, 0.68, 0.12),
				"emission_strength": 1.35,
				"rim_strength": 0.3,
			})
			var cap_mat := make_toon_mat(Color(0.56, 0.76, 0.18), {"outline": true, "outline_width": 0.015})
			add_mesh(root, _cap(0.115, 0.32, 12), hot_mat, Vector3(0.0, 0.22, 0.0), Vector3(0.0, 0.0, -0.30))
			add_mesh(root, _cyl(0.092, 0.044, 0.22, 12), hot_mat, Vector3(0.11, 0.12, 0.02), Vector3(0.0, 0.0, -0.92))
			add_mesh(root, _cyl(0.044, 0.010, 0.14, 10), hot_mat, Vector3(0.23, 0.08, 0.03), Vector3(0.0, 0.0, -1.32))
			# Grill sear marks
			add_mesh(root, _box(Vector3(0.18, 0.022, 0.19)), sear_mat, Vector3(0.02, 0.22, 0.0), Vector3(0.0, 0.0, -0.30), Vector3.ONE, false)
			add_mesh(root, _box(Vector3(0.15, 0.022, 0.17)), sear_mat, Vector3(0.08, 0.14, 0.01), Vector3(0.0, 0.0, -0.75), Vector3.ONE, false)
			add_mesh(root, _cyl(0.055, 0.095, 0.08, 10), cap_mat, Vector3(-0.06, 0.36, 0.0), Vector3(0.0, 0.0, 0.25))
			# Blazing golden flames
			for i in range(4):
				var ang: float = float(i) * PI * 0.5 + 0.35
				var fp := Vector3(cos(ang) * 0.15, 0.33 + float(i % 2) * 0.08, sin(ang) * 0.13)
				add_mesh(root, _cyl(0.008, 0.068, 0.24, 8), flame_mat, fp, Vector3(sin(ang) * 0.24, 0.0, -cos(ang) * 0.24), Vector3.ONE, false)
			add_mesh(root, _cyl(0.01, 0.08, 0.28, 8), flame_mat, Vector3(0.04, 0.42, 0.0), Vector3(0.0, 0.0, -0.15), Vector3.ONE, false)

		"ice_water":
			var wood_mat := make_toon_mat(Color(0.68, 0.44, 0.22), {"outline": true, "outline_width": 0.020, "secondary": Color(0.54, 0.33, 0.15)})
			var iron_mat := make_toon_mat(Color(0.32, 0.35, 0.42), {"outline": true, "outline_width": 0.016})
			var water_mat := make_alpha_mat(Color(0.28, 0.88, 1.0, 0.82), Color(0.24, 0.82, 1.0), 0.45, false, false)
			var ice_mat := make_alpha_mat(Color(0.76, 0.96, 1.0, 0.80), Color(0.50, 0.90, 1.0), 0.55, false, false)

			add_mesh(root, _cyl(0.20, 0.15, 0.32, 14), wood_mat, Vector3(0.0, 0.17, 0.0))
			add_mesh(root, _torus(0.165, 0.195, 16, 8), iron_mat, Vector3(0.0, 0.10, 0.0), Vector3.ZERO, Vector3(1.0, 0.65, 1.0))
			add_mesh(root, _torus(0.185, 0.215, 16, 8), iron_mat, Vector3(0.0, 0.26, 0.0), Vector3.ZERO, Vector3(1.0, 0.65, 1.0))
			# Bucket handle arch
			add_mesh(root, _torus(0.185, 0.210, 18, 8), iron_mat, Vector3(0.0, 0.32, 0.0), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.0, 1.0, 0.85))
			# Sparkling cyan water surface + 3 translucent ice cubes
			add_mesh(root, _cyl(0.175, 0.175, 0.04, 14), water_mat, Vector3(0.0, 0.31, 0.0), Vector3.ZERO, Vector3.ONE, false)
			add_mesh(root, _box(Vector3(0.11, 0.11, 0.11)), ice_mat, Vector3(-0.06, 0.35, 0.04), Vector3(0.35, 0.45, 0.20), Vector3.ONE, false)
			add_mesh(root, _box(Vector3(0.095, 0.095, 0.095)), ice_mat, Vector3(0.07, 0.34, -0.03), Vector3(-0.25, 0.80, 0.35), Vector3.ONE, false)
			add_mesh(root, _box(Vector3(0.085, 0.085, 0.085)), ice_mat, Vector3(0.01, 0.38, -0.05), Vector3(0.55, 0.20, -0.40), Vector3.ONE, false)

		"combo_core":
			var gold_mat := make_toon_mat(Color(1.0, 0.86, 0.22), {
				"outline": true,
				"outline_width": 0.018,
				"emission": Color(1.0, 0.78, 0.16),
				"emission_strength": 1.15,
				"rim_strength": 0.85,
			})
			var cyan_mat := make_alpha_mat(Color(0.24, 0.94, 1.0, 0.90), Color(0.24, 0.94, 1.0), 1.4, true, true)
			var pink_mat := make_alpha_mat(Color(1.0, 0.34, 0.74, 0.90), Color(1.0, 0.34, 0.74), 1.4, true, true)

			var core := add_mesh(root, _octa(0.19), gold_mat, Vector3(0.0, 0.26, 0.0))
			core.name = "SpinCore"
			var ring_a := add_mesh(root, _torus(0.24, 0.28, 22, 8), cyan_mat, Vector3(0.0, 0.26, 0.0), Vector3(0.65, 0.0, 0.45), Vector3.ONE, false)
			ring_a.name = "RingA"
			var ring_b := add_mesh(root, _torus(0.24, 0.28, 22, 8), pink_mat, Vector3(0.0, 0.26, 0.0), Vector3(-0.65, 0.4, -0.45), Vector3.ONE, false)
			ring_b.name = "RingB"
			for i in range(4):
				var ang: float = float(i) * PI * 0.5
				add_mesh(root, _octa(0.045), gold_mat, Vector3(cos(ang) * 0.30, 0.26 + sin(ang * 2.0) * 0.06, sin(ang) * 0.30), Vector3.ZERO, Vector3.ONE, false)
			root.set_meta("spin_core", core)
			root.set_meta("ring_a", ring_a)
			root.set_meta("ring_b", ring_b)

		_:
			var box_mat := make_toon_mat(Color(0.95, 0.76, 0.34), {"outline": true})
			add_mesh(root, _box(Vector3(0.28, 0.28, 0.28)), box_mat, Vector3(0.0, 0.16, 0.0))

	return root


# ==============================================================================
# 2. HEROES: create_hero_node(hero_id, player_id) & animate_hero
# ==============================================================================

func _resolve_is_p1(player_id: int) -> bool:
	if player_id == 0:
		_seen_zero_player = true
		return true
	if player_id == 1:
		return not _seen_zero_player
	if player_id == 2:
		return false
	return (player_id % 2) == 1


func create_hero_node(hero_id: String, player_id: int) -> Node3D:
	var root := Node3D.new()
	root.name = "Hero_%s_P%d" % [hero_id, player_id]
	root.set_meta("hero_id", hero_id)
	root.set_meta("player_id", player_id)

	var is_p1 := _resolve_is_p1(player_id)
	var ring_col := Color(0.20, 0.90, 1.0, 0.88) if is_p1 else Color(1.0, 0.42, 0.74, 0.88)
	var player_ring := _make_ground_ring(0.56, 0.085, ring_col, 0.95)
	player_ring.name = "PlayerRing"
	root.add_child(player_ring)

	# Awake rig hierarchy
	var awake := Node3D.new()
	awake.name = "AwakeGroup"
	root.add_child(awake)

	var body := Node3D.new()
	body.name = "Body"
	body.position = Vector3(0.0, 0.54, 0.0)
	awake.add_child(body)

	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.98, 0.02)
	awake.add_child(head)

	var arm_l := Node3D.new()
	arm_l.name = "ArmL"
	arm_l.position = Vector3(-0.30, 0.70, 0.02)
	awake.add_child(arm_l)

	var arm_r := Node3D.new()
	arm_r.name = "ArmR"
	arm_r.position = Vector3(0.30, 0.70, 0.02)
	awake.add_child(arm_r)

	var leg_l := Node3D.new()
	leg_l.name = "LegL"
	leg_l.position = Vector3(-0.15, 0.28, 0.0)
	awake.add_child(leg_l)

	var leg_r := Node3D.new()
	leg_r.name = "LegR"
	leg_r.position = Vector3(0.15, 0.28, 0.0)
	awake.add_child(leg_r)

	var hold_anchor := Node3D.new()
	hold_anchor.name = "HoldAnchor"
	hold_anchor.position = Vector3(0.0, 0.74, 0.62)
	awake.add_child(hold_anchor)

	var pouch_anchor := Node3D.new()
	pouch_anchor.name = "PouchAnchor"
	pouch_anchor.position = Vector3(0.0, 0.56, 0.36)
	awake.add_child(pouch_anchor)

	match hero_id:
		"koala":
			_build_hero_koala(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"kangaroo":
			_build_hero_kangaroo(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"rabbit":
			_build_hero_rabbit(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"capybara":
			_build_hero_capybara(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"platypus":
			_build_hero_platypus(root, body, head, arm_l, arm_r, leg_l, leg_r)
		_:
			_build_hero_koala(root, body, head, arm_l, arm_r, leg_l, leg_r)

	# Crisp crescent melee swing swoosh arc
	var swing_arc := Node3D.new()
	swing_arc.name = "SwingArc"
	swing_arc.position = Vector3(0.0, 0.68, 0.0)
	swing_arc.visible = false
	var arc_mat := make_alpha_mat(Color(1.0, 0.96, 0.72, 0.85), Color(1.0, 0.86, 0.36), 1.4, true, true)
	var arc_outer := make_alpha_mat(Color(1.0, 0.74, 0.22, 0.55), Color(1.0, 0.62, 0.16), 1.1, true, true)
	add_mesh(swing_arc, _torus(0.55, 0.84, 20, 8), arc_mat, Vector3(0.0, 0.0, 0.26), Vector3(0.0, 0.0, 0.14), Vector3(1.05, 0.12, 0.72), false)
	add_mesh(swing_arc, _torus(0.68, 0.94, 20, 8), arc_outer, Vector3(0.0, 0.02, 0.30), Vector3(0.0, 0.0, -0.10), Vector3(1.10, 0.10, 0.76), false)
	root.add_child(swing_arc)

	# Status label above head
	var status_tag := make_label3d("", Color(1.0, 0.97, 0.88), Color(0.14, 0.08, 0.20), 0.0085)
	status_tag.name = "StatusTag"
	status_tag.position = Vector3(0.0, 1.92, 0.0)
	status_tag.visible = false
	root.add_child(status_tag)

	# Drowsy bar for Koala (also harmlessly attached as hidden on koala until drowsy)
	if hero_id == "koala":
		var drowsy_bar := make_3d_bar(1.08, 0.13, Color(0.52, 0.84, 1.0))
		drowsy_bar.name = "DrowsyBar"
		drowsy_bar.position = Vector3(0.0, 1.66, 0.0)
		drowsy_bar.visible = false
		root.add_child(drowsy_bar)

	return root


func _build_hero_koala(root: Node3D, body: Node3D, head: Node3D, arm_l: Node3D, arm_r: Node3D, leg_l: Node3D, leg_r: Node3D) -> void:
	# Cool dove-grey koala fur + light cool pastel sakura-pink cable-knit sweater (ZERO orange tint!)
	var fur_mat := make_toon_mat(Color(0.68, 0.70, 0.75), {"outline": true, "rim_color": Color(0.95, 0.97, 1.0)})
	var cream_mat := make_toon_mat(Color(0.94, 0.94, 0.97), {"outline": true, "outline_width": 0.016, "rim_color": Color(1.0, 0.98, 1.0)})
	var sweater_mat := make_toon_mat(Color(0.98, 0.78, 0.86), {
		"outline": true,
		"secondary": Color(0.94, 0.69, 0.80),
		"shadow_tint": Color(0.46, 0.34, 0.56),
		"rim_color": Color(1.0, 0.94, 0.98),
		"rim_strength": 0.30,
	})
	var knit_ridge_mat := make_toon_mat(Color(0.94, 0.69, 0.80), {
		"outline": true,
		"outline_width": 0.013,
		"shadow_tint": Color(0.44, 0.32, 0.54),
		"rim_color": Color(1.0, 0.94, 0.98),
		"rim_strength": 0.24,
	})
	var hat_mat := make_toon_mat(Color(0.42, 0.24, 0.68), {"outline": true, "rim_color": Color(0.86, 0.76, 1.0)})
	var gold_mat := make_toon_mat(Color(1.0, 0.84, 0.24), {"outline": true, "outline_width": 0.016, "emission": Color(1.0, 0.80, 0.20), "emission_strength": 0.35})
	var nose_mat := make_toon_mat(Color(0.20, 0.19, 0.25), {"outline": true, "outline_width": 0.014})
	var leaf_mat := make_toon_mat(Color(0.32, 0.86, 0.58), {"outline": true, "outline_width": 0.014, "emission": Color(0.24, 0.76, 0.50), "emission_strength": 0.45})

	# Plump cable-knit sakura-pink sweater torso
	add_mesh(body, _sphere(0.28, 0.54, 12, 16), sweater_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3(1.05, 1.0, 0.96))
	# Knit turtleneck collar & waist hem rib
	add_mesh(body, _torus(0.14, 0.22, 16, 8), knit_ridge_mat, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3(1.0, 0.92, 0.95))
	add_mesh(body, _torus(0.21, 0.285, 18, 8), knit_ridge_mat, Vector3(0.0, -0.18, 0.0), Vector3.ZERO, Vector3(1.03, 0.88, 0.95))
	# Sculpted vertical cable-knit braids across sweater front & back
	for x_off in [-0.14, 0.0, 0.14]:
		add_mesh(body, _cap(0.032, 0.38, 10), knit_ridge_mat, Vector3(x_off, 0.02, 0.235 - absf(x_off) * 0.22), Vector3(0.08, 0.0, 0.0))
		add_mesh(body, _cap(0.030, 0.36, 10), knit_ridge_mat, Vector3(x_off, 0.02, -0.225 + absf(x_off) * 0.22), Vector3(-0.08, 0.0, 0.0))
	# Cozy horizontal sweater knit band
	add_mesh(body, _torus(0.23, 0.292, 18, 8), knit_ridge_mat, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, Vector3(1.04, 0.58, 0.96))

	# Arms in sakura-pink knit sleeves + grey koala paws
	for pair in [[arm_l, -1.0], [arm_r, 1.0]]:
		var arm: Node3D = pair[0]
		var side: float = pair[1]
		add_mesh(arm, _cap(0.088, 0.24, 10), sweater_mat, Vector3(side * 0.03, -0.10, 0.0), Vector3(0.0, 0.0, -side * 0.18))
		add_mesh(arm, _torus(0.062, 0.098, 12, 8), knit_ridge_mat, Vector3(side * 0.05, -0.19, 0.01), Vector3(0.0, 0.0, -side * 0.18))
		add_mesh(arm, _sphere(0.082, -1.0, 10, 12), fur_mat, Vector3(side * 0.06, -0.25, 0.03))

	# Golden eucalyptus wand held in ArmR
	var wand := Node3D.new()
	wand.position = Vector3(0.08, -0.24, 0.12)
	wand.rotation = Vector3(0.65, 0.0, -0.22)
	add_mesh(wand, _cyl(0.020, 0.026, 0.48, 10), gold_mat, Vector3(0.0, 0.18, 0.0))
	_add_star_mesh(wand, gold_mat, Vector3(0.0, 0.44, 0.0), 0.085)
	add_mesh(wand, _sphere(0.075, 0.035, 8, 10), leaf_mat, Vector3(-0.07, 0.36, 0.02), Vector3(0.2, 0.0, 0.55), Vector3(1.25, 0.45, 0.85))
	add_mesh(wand, _sphere(0.070, 0.035, 8, 10), leaf_mat, Vector3(0.07, 0.33, -0.01), Vector3(-0.15, 0.0, -0.55), Vector3(1.20, 0.45, 0.82))
	arm_r.add_child(wand)

	# Stubby grey koala legs
	for leg in [leg_l, leg_r]:
		add_mesh(leg, _cap(0.085, 0.22, 10), fur_mat, Vector3(0.0, -0.13, 0.0))
		add_mesh(leg, _sphere(0.092, 0.12, 8, 12), fur_mat, Vector3(0.0, -0.22, 0.045), Vector3.ZERO, Vector3(1.0, 0.72, 1.25))

	# Head: round fluffy koala head + big side ears + charcoal oval nose + starry purple wizard hat
	add_mesh(head, _sphere(0.265, 0.49, 12, 18), fur_mat, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 0.98))
	for side in [-1.0, 1.0]:
		add_mesh(head, _sphere(0.145, -1.0, 10, 14), fur_mat, Vector3(side * 0.27, 0.11, -0.02), Vector3.ZERO, Vector3(1.0, 1.05, 0.62))
		add_mesh(head, _sphere(0.095, -1.0, 8, 12), cream_mat, Vector3(side * 0.265, 0.10, 0.045), Vector3.ZERO, Vector3(0.95, 1.0, 0.45))
	add_mesh(head, _sphere(0.068, 0.165, 10, 12), nose_mat, Vector3(0.0, 0.02, 0.265), Vector3(0.08, 0.0, 0.0), Vector3(0.88, 1.05, 0.68))
	_add_cute_eyes(head, 0.232, 0.065, 0.118, 0.046, Color(0.98, 0.60, 0.74))

	# Purple starry wizard hat
	var hat := Node3D.new()
	hat.position = Vector3(-0.02, 0.25, -0.02)
	hat.rotation = Vector3(-0.14, 0.0, 0.12)
	add_mesh(hat, _cyl(0.32, 0.34, 0.045, 18), hat_mat, Vector3(0.0, 0.0, 0.0))
	add_mesh(hat, _cyl(0.19, 0.21, 0.075, 16), gold_mat, Vector3(0.0, 0.045, 0.0))
	add_mesh(hat, _cyl(0.095, 0.195, 0.24, 14), hat_mat, Vector3(0.0, 0.17, 0.0))
	add_mesh(hat, _cyl(0.015, 0.098, 0.22, 12), hat_mat, Vector3(0.04, 0.35, -0.04), Vector3(-0.32, 0.0, -0.35))
	_add_star_mesh(hat, gold_mat, Vector3(0.0, 0.13, 0.18), 0.065)
	_add_star_mesh(hat, gold_mat, Vector3(-0.14, 0.20, 0.08), 0.045)
	_add_star_mesh(hat, gold_mat, Vector3(0.13, 0.22, 0.06), 0.045)
	head.add_child(hat)

	# Separate curled-up SleepGroup in the EXACT same cool light sakura-pink knit sweater!
	var sleep_grp := Node3D.new()
	sleep_grp.name = "SleepGroup"
	sleep_grp.visible = false
	root.add_child(sleep_grp)

	# Curled knit-sweater torso ball
	add_mesh(sleep_grp, _sphere(0.32, 0.44, 12, 16), sweater_mat, Vector3(-0.06, 0.24, -0.04), Vector3(0.0, 0.2, 0.0), Vector3(1.15, 0.88, 1.05))
	add_mesh(sleep_grp, _torus(0.24, 0.33, 18, 8), knit_ridge_mat, Vector3(-0.06, 0.24, -0.04), Vector3(0.22, 0.0, 0.35), Vector3(1.05, 0.65, 1.0))
	add_mesh(sleep_grp, _torus(0.22, 0.30, 18, 8), knit_ridge_mat, Vector3(-0.04, 0.31, -0.02), Vector3(-0.18, 0.2, -0.25), Vector3(1.02, 0.62, 0.96))
	# Tucked sleeves & paws
	add_mesh(sleep_grp, _cap(0.085, 0.24, 10), sweater_mat, Vector3(0.14, 0.16, 0.18), Vector3(0.2, 0.4, 1.25))
	add_mesh(sleep_grp, _sphere(0.082, -1.0, 8, 12), fur_mat, Vector3(0.24, 0.13, 0.22))
	add_mesh(sleep_grp, _sphere(0.085, -1.0, 8, 12), fur_mat, Vector3(-0.22, 0.12, 0.22))
	# Resting koala head tilted sideways
	var shead := Node3D.new()
	shead.position = Vector3(0.16, 0.26, 0.14)
	shead.rotation = Vector3(0.28, 0.24, -0.34)
	add_mesh(shead, _sphere(0.25, 0.46, 12, 16), fur_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.08, 0.98, 0.96))
	for side in [-1.0, 1.0]:
		add_mesh(shead, _sphere(0.135, -1.0, 10, 12), fur_mat, Vector3(side * 0.25, 0.09, -0.02), Vector3.ZERO, Vector3(1.0, 1.05, 0.58))
		add_mesh(shead, _sphere(0.088, -1.0, 8, 10), cream_mat, Vector3(side * 0.245, 0.08, 0.04), Vector3.ZERO, Vector3(0.95, 1.0, 0.42))
	add_mesh(shead, _sphere(0.064, 0.15, 8, 12), nose_mat, Vector3(0.0, -0.01, 0.245), Vector3.ZERO, Vector3(0.88, 1.02, 0.65))
	# Closed-eye sleeping lashes
	var lash_mat := make_toon_mat(Color(0.14, 0.08, 0.20))
	var sblush_mat := make_toon_mat(Color(0.98, 0.60, 0.74))
	for side in [-1.0, 1.0]:
		add_mesh(shead, _box(Vector3(0.085, 0.020, 0.025)), lash_mat, Vector3(side * 0.11, 0.04, 0.23), Vector3(0.0, 0.0, -side * 0.18), Vector3.ONE, false)
		add_mesh(shead, _box(Vector3(0.032, 0.016, 0.022)), lash_mat, Vector3(side * 0.145, 0.028, 0.225), Vector3(0.0, 0.0, side * 0.45), Vector3.ONE, false)
		add_mesh(shead, _sphere(0.045, 0.055, 6, 8), sblush_mat, Vector3(side * 0.165, -0.015, 0.205), Vector3.ZERO, Vector3(1.15, 0.65, 0.45), false)
	# Tilted wizard hat on sleeping head
	var shat := Node3D.new()
	shat.position = Vector3(-0.08, 0.21, -0.04)
	shat.rotation = Vector3(-0.22, 0.0, 0.42)
	add_mesh(shat, _cyl(0.28, 0.30, 0.04, 16), hat_mat)
	add_mesh(shat, _cyl(0.16, 0.18, 0.06, 14), gold_mat, Vector3(0.0, 0.04, 0.0))
	add_mesh(shat, _cyl(0.02, 0.17, 0.32, 12), hat_mat, Vector3(0.02, 0.20, -0.02), Vector3(-0.18, 0.0, -0.22))
	shead.add_child(shat)
	sleep_grp.add_child(shead)

	# Pulsing translucent cyan SleepBubble
	var bubble := Node3D.new()
	bubble.name = "SleepBubble"
	bubble.position = Vector3(0.24, 0.25, 0.42)
	var bubble_mat := make_alpha_mat(Color(0.58, 0.92, 1.0, 0.62), Color(0.45, 0.88, 1.0), 0.55, false, false)
	var glint_mat := make_toon_mat(Color(1.0, 1.0, 1.0), {"emission": Color(1.0, 1.0, 1.0), "emission_strength": 0.95})
	add_mesh(bubble, _sphere(0.145, -1.0, 12, 16), bubble_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
	add_mesh(bubble, _sphere(0.038, -1.0, 6, 8), glint_mat, Vector3(-0.05, 0.06, 0.095), Vector3.ZERO, Vector3.ONE, false)
	sleep_grp.add_child(bubble)


func _build_hero_kangaroo(_root: Node3D, body: Node3D, head: Node3D, arm_l: Node3D, arm_r: Node3D, leg_l: Node3D, leg_r: Node3D) -> void:
	var amber_mat := make_toon_mat(Color(0.85, 0.56, 0.24), {"outline": true})
	var cream_mat := make_toon_mat(Color(0.97, 0.90, 0.74), {"outline": true, "outline_width": 0.016})
	var glove_mat := make_toon_mat(Color(0.92, 0.16, 0.20), {"outline": true, "rim_strength": 0.45})
	var white_mat := make_toon_mat(Color(0.98, 0.97, 0.95), {"outline": true, "outline_width": 0.015})
	var dark_mat := make_toon_mat(Color(0.22, 0.14, 0.10), {"outline": true, "outline_width": 0.014})

	# Athletic torso + cream belly + sculpted 3D belly pouch
	add_mesh(body, _sphere(0.265, 0.54, 12, 16), amber_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3(1.0, 1.04, 0.96))
	add_mesh(body, _sphere(0.20, 0.38, 10, 14), cream_mat, Vector3(0.0, 0.04, 0.12), Vector3.ZERO, Vector3(0.95, 1.0, 0.65))
	# 3D Belly Pouch around PouchAnchor (y=0.56 -> local y=0.02, z=0.36)
	add_mesh(body, _sphere(0.185, 0.26, 10, 14), amber_mat, Vector3(0.0, -0.05, 0.23), Vector3(0.18, 0.0, 0.0), Vector3(1.12, 0.95, 0.68))
	add_mesh(body, _torus(0.115, 0.168, 16, 8), cream_mat, Vector3(0.0, 0.05, 0.25), Vector3(0.32, 0.0, 0.0), Vector3(1.10, 0.72, 0.72))
	add_mesh(body, _cyl(0.11, 0.11, 0.05, 12), dark_mat, Vector3(0.0, 0.04, 0.24), Vector3(0.32, 0.0, 0.0), Vector3(1.05, 1.0, 0.55), false)

	# Long bouncy kangaroo tail extending behind (-Z)
	var tail := Node3D.new()
	tail.name = "Tail"
	tail.position = Vector3(0.0, -0.14, -0.22)
	add_mesh(tail, _cyl(0.075, 0.115, 0.34, 10), amber_mat, Vector3(0.0, -0.02, -0.14), Vector3(1.32, 0.0, 0.0))
	add_mesh(tail, _cyl(0.048, 0.075, 0.32, 10), amber_mat, Vector3(0.0, -0.05, -0.40), Vector3(1.52, 0.0, 0.0))
	add_mesh(tail, _sphere(0.055, -1.0, 8, 10), cream_mat, Vector3(0.0, -0.03, -0.56))
	body.add_child(tail)

	# Arms with OVERSIZED red boxing gloves!
	for pair in [[arm_l, -1.0], [arm_r, 1.0]]:
		var arm: Node3D = pair[0]
		var side: float = pair[1]
		add_mesh(arm, _cap(0.072, 0.22, 10), amber_mat, Vector3(side * 0.03, -0.09, 0.05), Vector3(-0.35, 0.0, -side * 0.15))
		add_mesh(arm, _cyl(0.078, 0.078, 0.075, 12), white_mat, Vector3(side * 0.05, -0.17, 0.12), Vector3(1.15, 0.0, -side * 0.12))
		# Chunky boxing glove + thumb
		add_mesh(arm, _sphere(0.145, 0.26, 10, 14), glove_mat, Vector3(side * 0.06, -0.21, 0.23), Vector3.ZERO, Vector3(1.02, 0.96, 1.18))
		add_mesh(arm, _sphere(0.068, -1.0, 8, 10), glove_mat, Vector3(side * 0.01 - side * 0.06, -0.16, 0.22))

	# Strong springy legs & long kangaroo feet
	for leg in [leg_l, leg_r]:
		add_mesh(leg, _cap(0.088, 0.24, 10), amber_mat, Vector3(0.0, -0.12, -0.02))
		add_mesh(leg, _sphere(0.085, 0.11, 8, 12), amber_mat, Vector3(0.0, -0.22, 0.08), Vector3.ZERO, Vector3(0.95, 0.65, 1.55))

	# Head: snout, tall ears, red athletic headband with tails
	add_mesh(head, _sphere(0.24, 0.45, 12, 16), amber_mat, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 1.05))
	add_mesh(head, _sphere(0.14, 0.22, 10, 14), cream_mat, Vector3(0.0, -0.02, 0.21), Vector3.ZERO, Vector3(1.05, 0.85, 1.15))
	add_mesh(head, _sphere(0.048, -1.0, 8, 10), dark_mat, Vector3(0.0, 0.02, 0.34), Vector3.ZERO, Vector3(1.1, 0.78, 0.8))
	_add_cute_eyes(head, 0.215, 0.075, 0.105, 0.044)
	for side in [-1.0, 1.0]:
		add_mesh(head, _cap(0.068, 0.32, 10), amber_mat, Vector3(side * 0.13, 0.30, -0.02), Vector3(-0.12, 0.0, -side * 0.22))
		add_mesh(head, _cap(0.040, 0.24, 8), cream_mat, Vector3(side * 0.13, 0.29, 0.025), Vector3(-0.12, 0.0, -side * 0.22))
	# Red athletic headband
	add_mesh(head, _torus(0.20, 0.258, 18, 8), glove_mat, Vector3(0.0, 0.15, 0.0), Vector3(0.06, 0.0, 0.0), Vector3(1.02, 0.92, 1.06))
	add_mesh(head, _box(Vector3(0.07, 0.03, 0.22)), glove_mat, Vector3(-0.06, 0.13, -0.32), Vector3(-0.35, -0.25, 0.12))
	add_mesh(head, _box(Vector3(0.07, 0.03, 0.20)), glove_mat, Vector3(0.06, 0.11, -0.31), Vector3(-0.45, 0.28, -0.15))


func _build_hero_rabbit(_root: Node3D, body: Node3D, head: Node3D, arm_l: Node3D, arm_r: Node3D, leg_l: Node3D, leg_r: Node3D) -> void:
	var fur_mat := make_toon_mat(Color(0.97, 0.94, 0.88), {"outline": true})
	var ear_pink_mat := make_toon_mat(Color(0.98, 0.72, 0.78), {"outline": true, "outline_width": 0.014})
	var vest_mat := make_toon_mat(Color(0.44, 0.20, 0.72), {"outline": true})
	var gold_mat := make_toon_mat(Color(1.0, 0.84, 0.22), {"outline": true, "outline_width": 0.015, "emission": Color(1.0, 0.78, 0.18), "emission_strength": 0.35})
	var red_mat := make_toon_mat(Color(0.92, 0.18, 0.24), {"outline": true, "outline_width": 0.015})
	var dark_mat := make_toon_mat(Color(0.16, 0.12, 0.22), {"outline": true, "outline_width": 0.014})

	# Plump magician-vest bunny body + cotton puff tail + red bowtie
	add_mesh(body, _sphere(0.26, 0.50, 12, 16), vest_mat, Vector3(0.0, 0.01, 0.0), Vector3.ZERO, Vector3(1.02, 1.0, 0.95))
	add_mesh(body, _sphere(0.16, 0.34, 10, 12), fur_mat, Vector3(0.0, 0.04, 0.15), Vector3.ZERO, Vector3(0.85, 0.98, 0.55))
	# Gold vest buttons
	add_mesh(body, _sphere(0.032, -1.0, 6, 8), gold_mat, Vector3(0.0, 0.06, 0.245))
	add_mesh(body, _sphere(0.032, -1.0, 6, 8), gold_mat, Vector3(0.0, -0.04, 0.245))
	# Red bowtie
	add_mesh(body, _prism(Vector3(0.11, 0.11, 0.05)), red_mat, Vector3(-0.065, 0.20, 0.23), Vector3(0.0, 0.0, -PI * 0.5))
	add_mesh(body, _prism(Vector3(0.11, 0.11, 0.05)), red_mat, Vector3(0.065, 0.20, 0.23), Vector3(0.0, 0.0, PI * 0.5))
	add_mesh(body, _sphere(0.042, -1.0, 6, 8), red_mat, Vector3(0.0, 0.20, 0.24))
	# Fluffy cotton tail
	add_mesh(body, _sphere(0.125, -1.0, 10, 12), fur_mat, Vector3(0.0, -0.10, -0.27))

	# Arms + magician's wand in ArmR
	for pair in [[arm_l, -1.0], [arm_r, 1.0]]:
		var arm: Node3D = pair[0]
		var side: float = pair[1]
		add_mesh(arm, _cap(0.074, 0.22, 10), vest_mat, Vector3(side * 0.03, -0.09, 0.0), Vector3(0.0, 0.0, -side * 0.16))
		add_mesh(arm, _sphere(0.080, -1.0, 8, 12), fur_mat, Vector3(side * 0.05, -0.23, 0.03))
	var wand := Node3D.new()
	wand.position = Vector3(0.07, -0.22, 0.10)
	wand.rotation = Vector3(0.68, 0.0, -0.18)
	add_mesh(wand, _cyl(0.020, 0.022, 0.36, 10), dark_mat, Vector3(0.0, 0.14, 0.0))
	add_mesh(wand, _cyl(0.022, 0.022, 0.11, 10), fur_mat, Vector3(0.0, 0.36, 0.0))
	_add_star_mesh(wand, gold_mat, Vector3(0.0, 0.44, 0.0), 0.078)
	arm_r.add_child(wand)

	# Bunny feet
	for leg in [leg_l, leg_r]:
		add_mesh(leg, _cap(0.080, 0.20, 10), fur_mat, Vector3(0.0, -0.12, 0.0))
		add_mesh(leg, _sphere(0.092, 0.12, 8, 12), fur_mat, Vector3(0.0, -0.22, 0.065), Vector3.ZERO, Vector3(1.0, 0.68, 1.42))

	# Round bunny head + pink nose + twitching ears + tall purple-gold magician top hat
	add_mesh(head, _sphere(0.255, 0.46, 12, 16), fur_mat, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, Vector3(1.08, 0.96, 0.98))
	add_mesh(head, _sphere(0.042, 0.065, 8, 10), ear_pink_mat, Vector3(0.0, 0.01, 0.255), Vector3.ZERO, Vector3(1.15, 0.78, 0.72))
	_add_cute_eyes(head, 0.225, 0.065, 0.112, 0.046)

	# Long twitching ears (named EarL, EarR for animate_hero)
	for pair in [["EarL", -1.0], ["EarR", 1.0]]:
		var ear := Node3D.new()
		ear.name = pair[0]
		var side: float = pair[1]
		ear.position = Vector3(side * 0.17, 0.22, -0.02)
		ear.rotation = Vector3(-0.08, 0.0, -side * 0.28)
		add_mesh(ear, _cap(0.062, 0.42, 10), fur_mat, Vector3(0.0, 0.18, 0.0), Vector3.ZERO, Vector3(0.95, 1.0, 0.56))
		add_mesh(ear, _cap(0.038, 0.32, 8), ear_pink_mat, Vector3(0.0, 0.17, 0.024), Vector3.ZERO, Vector3(0.90, 1.0, 0.42))
		head.add_child(ear)

	# Tall purple-gold magician top hat
	var hat := Node3D.new()
	hat.position = Vector3(0.0, 0.24, 0.0)
	hat.rotation = Vector3(-0.08, 0.0, 0.06)
	add_mesh(hat, _cyl(0.28, 0.29, 0.042, 18), vest_mat)
	add_mesh(hat, _cyl(0.185, 0.185, 0.075, 16), gold_mat, Vector3(0.0, 0.055, 0.0))
	add_mesh(hat, _cyl(0.215, 0.180, 0.30, 16), vest_mat, Vector3(0.0, 0.22, 0.0))
	_add_star_mesh(hat, gold_mat, Vector3(0.0, 0.16, 0.20), 0.068)
	head.add_child(hat)


func _build_hero_capybara(root: Node3D, body: Node3D, head: Node3D, arm_l: Node3D, arm_r: Node3D, leg_l: Node3D, leg_r: Node3D) -> void:
	var fur_mat := make_toon_mat(Color(0.62, 0.42, 0.25), {"outline": true})
	var dark_fur_mat := make_toon_mat(Color(0.45, 0.29, 0.17), {"outline": true, "outline_width": 0.016})
	var scarf_mat := make_toon_mat(Color(0.95, 0.91, 0.80), {"outline": true, "outline_width": 0.016})
	var bead_mat := make_toon_mat(Color(0.50, 0.27, 0.12), {"outline": true, "outline_width": 0.012})
	var orange_mat := make_toon_mat(Color(0.99, 0.54, 0.08), {"outline": true, "outline_width": 0.018, "rim_strength": 0.55})
	var leaf_mat := make_toon_mat(Color(0.22, 0.78, 0.30), {"outline": true, "outline_width": 0.014})
	var cup_mat := make_toon_mat(Color(0.92, 0.88, 0.80), {"outline": true, "outline_width": 0.014})
	var matcha_mat := make_toon_mat(Color(0.44, 0.80, 0.28), {"emission": Color(0.32, 0.72, 0.22), "emission_strength": 0.35})
	var steam_mat := make_alpha_mat(Color(1.0, 1.0, 1.0, 0.55), Color(1.0, 1.0, 1.0), 0.35, true, false)

	# Extra-plump zen barrel torso
	add_mesh(body, _sphere(0.31, 0.54, 12, 16), fur_mat, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 1.04))
	# Cream zen scarf + hanging tail
	add_mesh(body, _torus(0.18, 0.275, 18, 8), scarf_mat, Vector3(0.0, 0.21, 0.0), Vector3.ZERO, Vector3(1.05, 0.88, 1.02))
	add_mesh(body, _box(Vector3(0.11, 0.24, 0.045)), scarf_mat, Vector3(-0.10, 0.08, 0.28), Vector3(-0.18, 0.12, 0.08))
	# Wooden prayer beads necklace
	for i in range(10):
		var ang: float = float(i) * TAU / 10.0
		add_mesh(body, _sphere(0.044, -1.0, 8, 10), bead_mat, Vector3(cos(ang) * 0.27, 0.12 + sin(ang) * 0.02, sin(ang) * 0.27))

	# Stubby paws + steaming matcha cup in ArmR
	for pair in [[arm_l, -1.0], [arm_r, 1.0]]:
		var arm: Node3D = pair[0]
		var side: float = pair[1]
		add_mesh(arm, _cap(0.082, 0.22, 10), fur_mat, Vector3(side * 0.04, -0.10, 0.04), Vector3(-0.22, 0.0, -side * 0.15))
		add_mesh(arm, _sphere(0.075, -1.0, 8, 10), dark_fur_mat, Vector3(side * 0.06, -0.22, 0.08))
	var cup := Node3D.new()
	cup.position = Vector3(0.06, -0.18, 0.20)
	add_mesh(cup, _cyl(0.085, 0.068, 0.12, 12), cup_mat)
	add_mesh(cup, _cyl(0.072, 0.072, 0.02, 12), matcha_mat, Vector3(0.0, 0.052, 0.0), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(cup, _sphere(0.036, -1.0, 6, 8), steam_mat, Vector3(0.0, 0.13, 0.0), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(cup, _sphere(0.046, -1.0, 6, 8), steam_mat, Vector3(0.02, 0.21, -0.01), Vector3.ZERO, Vector3.ONE, false)
	arm_r.add_child(cup)

	# Sturdy little capybara feet
	for leg in [leg_l, leg_r]:
		add_mesh(leg, _cap(0.086, 0.20, 10), fur_mat, Vector3(0.0, -0.12, 0.0))
		add_mesh(leg, _sphere(0.088, 0.11, 8, 10), dark_fur_mat, Vector3(0.0, -0.22, 0.04), Vector3.ZERO, Vector3(1.0, 0.72, 1.25))

	# Iconic chunky boxy-round capybara head + chill zen half-lidded eyes + mandarin orange on top!
	add_mesh(head, _sphere(0.245, 0.44, 12, 16), fur_mat, Vector3(0.0, 0.02, 0.03), Vector3.ZERO, Vector3(1.02, 0.96, 1.28))
	add_mesh(head, _box(Vector3(0.26, 0.21, 0.24)), dark_fur_mat, Vector3(0.0, -0.02, 0.23))
	# Tiny rounded ears
	for side in [-1.0, 1.0]:
		add_mesh(head, _sphere(0.068, -1.0, 8, 10), dark_fur_mat, Vector3(side * 0.22, 0.18, -0.08), Vector3.ZERO, Vector3(0.85, 1.0, 0.55))
	# Serene chill zen closed/half-lidded eyes
	var lid_mat := make_toon_mat(Color(0.14, 0.09, 0.12))
	var blush_mat := make_toon_mat(Color(0.96, 0.58, 0.56))
	for side in [-1.0, 1.0]:
		add_mesh(head, _box(Vector3(0.082, 0.024, 0.025)), lid_mat, Vector3(side * 0.13, 0.085, 0.255), Vector3(0.0, side * 0.22, 0.0), Vector3.ONE, false)
		add_mesh(head, _sphere(0.042, 0.05, 6, 8), blush_mat, Vector3(side * 0.17, 0.02, 0.24), Vector3.ZERO, Vector3(1.1, 0.65, 0.45), false)
	# Glossy 3D orange mandarin + emerald leaf balanced on top of head!
	add_mesh(head, _sphere(0.125, 0.21, 10, 14), orange_mat, Vector3(0.0, 0.30, 0.04), Vector3.ZERO, Vector3(1.06, 0.92, 1.06))
	add_mesh(head, _sphere(0.08, 0.035, 8, 10), leaf_mat, Vector3(0.07, 0.40, 0.05), Vector3(0.15, 0.2, -0.35), Vector3(1.3, 0.42, 0.78))

	# Golden ZenRing aura at ground level
	var zen_ring := _make_ground_ring(0.86, 0.08, Color(1.0, 0.84, 0.24, 0.55), 0.90)
	zen_ring.name = "ZenRing"
	zen_ring.position.y = 0.03
	root.add_child(zen_ring)


func _build_hero_platypus(root: Node3D, body: Node3D, head: Node3D, arm_l: Node3D, arm_r: Node3D, leg_l: Node3D, leg_r: Node3D) -> void:
	var teal_mat := make_toon_mat(Color(0.20, 0.54, 0.56), {"outline": true})
	var belly_mat := make_toon_mat(Color(0.36, 0.66, 0.64), {"outline": true, "outline_width": 0.015})
	var bill_mat := make_toon_mat(Color(0.98, 0.56, 0.14), {"outline": true, "rim_strength": 0.42})
	var hat_mat := make_toon_mat(Color(0.42, 0.26, 0.14), {"outline": true})
	var band_mat := make_toon_mat(Color(0.16, 0.11, 0.16), {"outline": true, "outline_width": 0.014})
	var red_mat := make_toon_mat(Color(0.90, 0.20, 0.22), {"outline": true, "outline_width": 0.016})
	var brass_mat := make_toon_mat(Color(0.86, 0.68, 0.24), {"outline": true, "outline_width": 0.014})
	var tail_mat := make_toon_mat(Color(0.46, 0.30, 0.18), {"outline": true})
	var flask_mat := make_alpha_mat(Color(0.22, 0.94, 1.0, 0.88), Color(0.22, 0.94, 1.0), 1.35, false, false)

	# Plump teal-brown body + red bandana + brass utility belt + glowing cyan potion flask + beaver tail
	add_mesh(body, _sphere(0.28, 0.52, 12, 16), teal_mat, Vector3(0.0, 0.01, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.98))
	add_mesh(body, _sphere(0.19, 0.35, 10, 12), belly_mat, Vector3(0.0, -0.02, 0.14), Vector3.ZERO, Vector3(0.95, 0.95, 0.62))
	# Red bandana around neck
	add_mesh(body, _torus(0.16, 0.245, 16, 8), red_mat, Vector3(0.0, 0.21, 0.0), Vector3(0.08, 0.0, 0.0), Vector3(1.02, 0.82, 1.02))
	add_mesh(body, _prism(Vector3(0.22, 0.18, 0.05)), red_mat, Vector3(0.0, 0.10, 0.25), Vector3(0.20, 0.0, PI))
	# Brass utility belt + glowing cyan potion flask at right hip
	add_mesh(body, _torus(0.23, 0.295, 18, 8), brass_mat, Vector3(0.0, -0.10, 0.0), Vector3.ZERO, Vector3(1.06, 0.72, 1.0))
	add_mesh(body, _box(Vector3(0.10, 0.09, 0.05)), brass_mat, Vector3(0.0, -0.10, 0.285))
	add_mesh(body, _sphere(0.082, -1.0, 10, 12), flask_mat, Vector3(0.28, -0.12, 0.08), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(body, _cyl(0.032, 0.036, 0.07, 8), brass_mat, Vector3(0.28, -0.02, 0.08))
	# Flat paddle beaver tail
	add_mesh(body, _sphere(0.17, 0.08, 10, 14), tail_mat, Vector3(0.0, -0.13, -0.37), Vector3(-0.22, 0.0, 0.0), Vector3(1.05, 0.45, 1.65))

	# Flipper-like arms
	for pair in [[arm_l, -1.0], [arm_r, 1.0]]:
		var arm: Node3D = pair[0]
		var side: float = pair[1]
		add_mesh(arm, _cap(0.076, 0.23, 10), teal_mat, Vector3(side * 0.04, -0.10, 0.0), Vector3(0.0, 0.0, -side * 0.20))
		add_mesh(arm, _sphere(0.075, 0.07, 8, 10), bill_mat, Vector3(side * 0.06, -0.22, 0.04), Vector3.ZERO, Vector3(1.15, 0.55, 1.25))

	# Bright orange webbed duck feet
	for leg in [leg_l, leg_r]:
		add_mesh(leg, _cap(0.076, 0.18, 10), teal_mat, Vector3(0.0, -0.11, 0.0))
		add_mesh(leg, _sphere(0.10, 0.07, 8, 12), bill_mat, Vector3(0.0, -0.22, 0.075), Vector3.ZERO, Vector3(1.22, 0.45, 1.48))

	# Head: round teal head + iconic wide bright orange duck bill + brown detective fedora
	add_mesh(head, _sphere(0.245, 0.44, 12, 16), teal_mat, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, Vector3(1.08, 0.96, 1.0))
	add_mesh(head, _sphere(0.155, 0.085, 10, 14), bill_mat, Vector3(0.0, -0.02, 0.275), Vector3(0.08, 0.0, 0.0), Vector3(1.15, 0.55, 1.25))
	add_mesh(head, _box(Vector3(0.24, 0.045, 0.18)), bill_mat, Vector3(0.0, -0.02, 0.235))
	_add_cute_eyes(head, 0.215, 0.085, 0.115, 0.044)

	# Detective brown fedora
	var fedora := Node3D.new()
	fedora.position = Vector3(0.0, 0.22, 0.0)
	fedora.rotation = Vector3(-0.06, 0.0, -0.05)
	add_mesh(fedora, _cyl(0.32, 0.34, 0.038, 18), hat_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.02, 1.0, 1.12))
	add_mesh(fedora, _cyl(0.19, 0.21, 0.065, 16), band_mat, Vector3(0.0, 0.045, 0.0))
	add_mesh(fedora, _cyl(0.165, 0.195, 0.18, 16), hat_mat, Vector3(0.0, 0.135, 0.0), Vector3.ZERO, Vector3(0.95, 1.0, 1.10))
	head.add_child(fedora)

	# Sparkling cyan SwimRing (visible when swimming/in water)
	var swim_ring := _make_ground_ring(0.72, 0.10, Color(0.22, 0.90, 1.0, 0.78), 1.1)
	swim_ring.name = "SwimRing"
	swim_ring.position.y = 0.04
	swim_ring.visible = false
	root.add_child(swim_ring)


func animate_hero(node: Node3D, p: Dictionary, dt: float, t: float) -> void:
	if node == null:
		return
	var awake: Node3D = node.get_node_or_null("AwakeGroup")
	if awake == null:
		return

	var hero_id: String = str(p.get("hero", p.get("hero_id", node.get_meta("hero_id", "koala"))))

	# Facing direction -> smooth yaw rotation
	var fx: float = float(p.get("fx", p.get("dir_x", 0.0)))
	var fz: float = float(p.get("fz", p.get("dir_z", 1.0)))
	if p.has("facing"):
		var fval: Variant = p["facing"]
		if fval is Vector2:
			fx = (fval as Vector2).x
			fz = (fval as Vector2).y
		elif fval is Vector3:
			fx = (fval as Vector3).x
			fz = (fval as Vector3).z
	if absf(fx) + absf(fz) > 0.01:
		var target_yaw: float = atan2(fx, fz)
		awake.rotation.y = lerp_angle(awake.rotation.y, target_yaw, clampf(dt * 15.0, 0.0, 1.0))

	# Movement speed & walk cycle
	var vx: float = float(p.get("vx", 0.0))
	var vz: float = float(p.get("vz", 0.0))
	var spd: float = Vector2(vx, vz).length()
	if p.has("speed") and spd < 0.01:
		spd = float(p.get("speed", 0.0))
	if bool(p.get("moving", false)) and spd < 0.5:
		spd = 3.5
	var move_amt: float = clampf(spd / 3.8, 0.0, 1.25)

	var hop_arc: float = maxf(0.0, float(p.get("hop_arc", p.get("hop", 0.0))))
	var sleeping: bool = bool(p.get("sleeping", p.get("asleep", false)))
	var holding: bool = (p.get("holding", null) != null) or (p.get("hold", null) != null) or (p.get("carrying", null) != null) or bool(p.get("is_holding", false))

	# Koala SleepGroup toggle + SleepBubble pulse + DrowsyBar
	var sleep_grp: Node3D = node.get_node_or_null("SleepGroup")
	if sleep_grp != null:
		awake.visible = not sleeping
		sleep_grp.visible = sleeping
		if sleeping:
			sleep_grp.rotation.y = awake.rotation.y
			var breath: float = 1.0 + sin(t * 2.5) * 0.045
			sleep_grp.scale = Vector3(1.0 + (1.0 - breath) * 0.5, breath, 1.0 + (1.0 - breath) * 0.5)
			var bubble: Node3D = sleep_grp.get_node_or_null("SleepBubble")
			if bubble != null:
				var bs: float = 0.80 + (sin(t * 2.5) * 0.5 + 0.5) * 0.65
				bubble.scale = Vector3.ONE * bs

	var drowsy_ratio: float = 0.0
	var drowsy_bar: Node3D = node.get_node_or_null("DrowsyBar")
	if drowsy_bar != null:
		var raw_d: float = float(p.get("drowsy", p.get("sleep_meter", p.get("drowsy_ratio", 0.0))))
		var max_d: float = float(p.get("drowsy_max", 100.0 if raw_d > 1.0 else 1.0))
		drowsy_ratio = clampf(raw_d / maxf(max_d, 0.001), 0.0, 1.0)
		drowsy_bar.visible = sleeping or drowsy_ratio > 0.02
		if drowsy_bar.visible:
			var bar_col := Color(0.76, 0.56, 1.0) if sleeping else (Color(1.0, 0.58, 0.72) if drowsy_ratio > 0.72 else Color(0.50, 0.86, 1.0))
			update_bar(drowsy_bar, 1.0 if sleeping else drowsy_ratio, bar_col)
			drowsy_bar.rotation.y = -node.rotation.y

	# Bouncy Nintendo walk waddle + limb swing + squash-stretch
	var arm_l: Node3D = awake.get_node_or_null("ArmL")
	var arm_r: Node3D = awake.get_node_or_null("ArmR")
	var leg_l: Node3D = awake.get_node_or_null("LegL")
	var leg_r: Node3D = awake.get_node_or_null("LegR")
	var head: Node3D = awake.get_node_or_null("Head")

	var phase: float = t * 13.5 + float(node.get_meta("player_id", 1)) * 1.4
	if not sleeping:
		if move_amt > 0.05:
			var sw: float = sin(phase) * move_amt
			var bounce: float = absf(sin(phase)) * 0.11 * minf(move_amt, 1.0)
			awake.position.y = bounce + hop_arc
			awake.rotation.z = sw * 0.095
			var sq: float = sin(phase * 2.0) * 0.065 * minf(move_amt, 1.0)
			var hop_stretch: float = clampf(hop_arc * 0.24, 0.0, 0.22)
			awake.scale = Vector3(1.0 - sq * 0.5 - hop_stretch * 0.35, 1.0 + sq + hop_stretch, 1.0 - sq * 0.5 - hop_stretch * 0.35)
			if leg_l != null:
				leg_l.rotation.x = sw * 0.76
			if leg_r != null:
				leg_r.rotation.x = -sw * 0.76
			if arm_l != null:
				arm_l.rotation.x = -1.18 if holding else -sw * 0.64
			if arm_r != null:
				arm_r.rotation.x = -1.18 if holding else sw * 0.64
		else:
			var idle_b: float = sin(t * 3.4 + float(node.get_meta("player_id", 1))) * 0.025
			awake.position.y = lerpf(awake.position.y, hop_arc, clampf(dt * 12.0, 0.0, 1.0))
			awake.rotation.z = lerpf(awake.rotation.z, 0.0, clampf(dt * 10.0, 0.0, 1.0))
			var hop_stretch: float = clampf(hop_arc * 0.24, 0.0, 0.22)
			awake.scale = Vector3(1.0 - idle_b * 0.45 - hop_stretch * 0.35, 1.0 + idle_b + hop_stretch, 1.0 - idle_b * 0.45 - hop_stretch * 0.35)
			if leg_l != null:
				leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.0, clampf(dt * 12.0, 0.0, 1.0))
			if leg_r != null:
				leg_r.rotation.x = lerpf(leg_r.rotation.x, 0.0, clampf(dt * 12.0, 0.0, 1.0))
			if arm_l != null:
				arm_l.rotation.x = lerpf(arm_l.rotation.x, -1.18 if holding else 0.0, clampf(dt * 12.0, 0.0, 1.0))
			if arm_r != null:
				arm_r.rotation.x = lerpf(arm_r.rotation.x, -1.18 if holding else 0.0, clampf(dt * 12.0, 0.0, 1.0))

		# Rabbit twitching ears
		if hero_id == "rabbit" and head != null:
			var ear_l: Node3D = head.get_node_or_null("EarL")
			var ear_r: Node3D = head.get_node_or_null("EarR")
			var twitch: float = pow(maxf(0.0, sin(t * 3.1)), 12.0) * 0.26
			if ear_l != null:
				ear_l.rotation.z = 0.28 + twitch
			if ear_r != null:
				ear_r.rotation.z = -0.28 - twitch * 0.65

	# SwingArc flash & punch
	var swing_t: float = float(p.get("swing_t", p.get("swing_timer", p.get("attack_t", 0.0))))
	var swing_arc: Node3D = node.get_node_or_null("SwingArc")
	if swing_arc != null:
		if swing_t > 0.001 and not sleeping:
			swing_arc.visible = true
			var prog: float = clampf(swing_t / 0.22, 0.0, 1.0)
			swing_arc.rotation.y = awake.rotation.y + (prog - 0.5) * 1.35
			swing_arc.scale = Vector3.ONE * (0.78 + (1.0 - prog) * 0.42)
			if arm_r != null:
				arm_r.rotation.x = -1.55 * prog
		else:
			swing_arc.visible = false

	# Hero-specific rings (Capybara ZenRing / Platypus SwimRing)
	var zen_ring: Node3D = node.get_node_or_null("ZenRing")
	if zen_ring != null:
		var zen_on: bool = bool(p.get("zen_active", p.get("aura_active", true)))
		zen_ring.visible = zen_on
		if zen_on:
			zen_ring.rotation.y = t * 0.9
			var zp: float = 0.96 + sin(t * 3.2) * 0.08
			zen_ring.scale = Vector3(zp, 1.0, zp)

	var swim_ring: Node3D = node.get_node_or_null("SwimRing")
	var in_water: bool = bool(p.get("in_water", p.get("swimming", false)))
	if swim_ring != null:
		swim_ring.visible = in_water
		if in_water:
			swim_ring.rotation.y = -t * 2.4
			var sp: float = 0.92 + sin(t * 6.0) * 0.10
			swim_ring.scale = Vector3(sp, 1.0, sp)
			awake.position.y = maxf(awake.position.y - 0.14, -0.16)

	# Crisp Chinese StatusTag
	var tag: Label3D = node.get_node_or_null("StatusTag")
	if tag != null:
		var explicit_txt: String = str(p.get("status_text", p.get("tag", "")))
		if explicit_txt != "":
			tag.text = explicit_txt
			tag.modulate = p.get("status_color", Color(1.0, 0.96, 0.86))
			tag.visible = true
		elif sleeping:
			tag.text = "💤 呼呼大睡... 快拍醒!"
			tag.modulate = Color(0.76, 0.90, 1.0)
			tag.visible = true
		elif bool(p.get("coop_carry", p.get("carrying_coop", false))):
			tag.text = "🤝 双人合抬中!"
			tag.modulate = Color(1.0, 0.90, 0.42)
			tag.visible = true
		elif in_water:
			tag.text = "🌊 鸭嘴潜泳!"
			tag.modulate = Color(0.42, 0.96, 1.0)
			tag.visible = true
		elif float(p.get("stun_t", 0.0)) > 0.0 or bool(p.get("stunned", false)):
			tag.text = "💫 眩晕!"
			tag.modulate = Color(1.0, 0.88, 0.34)
			tag.visible = true
		elif hero_id == "koala" and drowsy_ratio >= 0.72:
			tag.text = "😪 好困...快睡着了!"
			tag.modulate = Color(1.0, 0.80, 0.88)
			tag.visible = true
		else:
			tag.visible = false


# ==============================================================================
# 3. LIVING CRITTERS: create_critter_node(kind) & animate_critter
# ==============================================================================

func create_critter_node(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Critter_%s" % kind
	root.set_meta("kind", kind)

	var body_grp := Node3D.new()
	body_grp.name = "BodyGroup"
	root.add_child(body_grp)

	var crown_y: float = 1.05
	var bar_y: float = 1.62
	var tag_y: float = 1.94

	match kind:
		"frog":
			_build_critter_frog(body_grp)
			crown_y = 0.98
		"dragon":
			_build_critter_dragon(body_grp)
			crown_y = 1.24
			bar_y = 1.82
			tag_y = 2.15
		"slime":
			_build_critter_slime(root, body_grp)
			crown_y = 1.08
		"hedgehog":
			_build_critter_hedgehog(body_grp)
			crown_y = 1.04
		"greedfrog":
			_build_critter_greedfrog(body_grp)
			crown_y = 1.24
			bar_y = 1.82
			tag_y = 2.15
		"turtle":
			_build_critter_turtle(root, body_grp)
			crown_y = 1.22
			bar_y = 1.78
			tag_y = 2.10
		_:
			_build_critter_frog(body_grp)

	# Upgrade Crowns (Lv.2 Silver-Gold / Lv.3 Grand Royal Ruby-Gold)
	var crown2 := _build_crown_lv2()
	crown2.name = "CrownLv2"
	crown2.position = Vector3(0.0, crown_y, 0.0)
	crown2.visible = false
	body_grp.add_child(crown2)

	var crown3 := _build_crown_lv3()
	crown3.name = "CrownLv3"
	crown3.position = Vector3(0.0, crown_y + 0.04, 0.0)
	crown3.visible = false
	body_grp.add_child(crown3)

	# FireGroup (burning hazard VFX)
	var fire_grp := Node3D.new()
	fire_grp.name = "FireGroup"
	fire_grp.visible = false
	var f_outer := make_toon_mat(Color(1.0, 0.36, 0.08), {"emission": Color(1.0, 0.32, 0.05), "emission_strength": 1.35})
	var f_inner := make_toon_mat(Color(1.0, 0.86, 0.22), {"emission": Color(1.0, 0.80, 0.16), "emission_strength": 1.65})
	for i in range(6):
		var ang: float = float(i) * TAU / 6.0
		var r: float = 0.42
		add_mesh(fire_grp, _cyl(0.015, 0.12, 0.48, 8), f_outer, Vector3(cos(ang) * r, 0.56, sin(ang) * r), Vector3(sin(ang) * 0.18, 0.0, -cos(ang) * 0.18), Vector3.ONE, false)
		add_mesh(fire_grp, _cyl(0.010, 0.075, 0.34, 8), f_inner, Vector3(cos(ang) * (r * 0.72), 0.62, sin(ang) * (r * 0.72)), Vector3.ZERO, Vector3.ONE, false)
	root.add_child(fire_grp)

	# IceCube (frozen hazard VFX — translucent glossy block)
	var ice_cube := Node3D.new()
	ice_cube.name = "IceCube"
	ice_cube.visible = false
	var ice_mat := make_alpha_mat(Color(0.58, 0.92, 1.0, 0.54), Color(0.36, 0.84, 1.0), 0.45, false, true)
	var ice_rim := make_alpha_mat(Color(0.86, 0.98, 1.0, 0.82), Color(0.70, 0.96, 1.0), 0.85, true, false)
	add_mesh(ice_cube, _box(Vector3(1.18, 1.18, 1.18)), ice_mat, Vector3(0.0, 0.59, 0.0), Vector3(0.0, 0.12, 0.0), Vector3.ONE, false)
	add_mesh(ice_cube, _box(Vector3(0.36, 0.36, 0.36)), ice_rim, Vector3(-0.38, 1.08, 0.32), Vector3(0.4, 0.5, 0.3), Vector3.ONE, false)
	add_mesh(ice_cube, _box(Vector3(0.28, 0.28, 0.28)), ice_rim, Vector3(0.40, 0.22, -0.36), Vector3(-0.3, 0.4, 0.2), Vector3.ONE, false)
	root.add_child(ice_cube)

	# ComboAura (overdrive swirling rings + floating star gems)
	var combo_aura := Node3D.new()
	combo_aura.name = "ComboAura"
	combo_aura.visible = false
	var ca_gold := make_alpha_mat(Color(1.0, 0.84, 0.20, 0.82), Color(1.0, 0.82, 0.18), 1.45, true, true)
	var ca_pink := make_alpha_mat(Color(1.0, 0.36, 0.78, 0.78), Color(1.0, 0.32, 0.76), 1.35, true, true)
	var ca_star := make_toon_mat(Color(1.0, 0.92, 0.34), {"emission": Color(1.0, 0.86, 0.24), "emission_strength": 1.6})
	add_mesh(combo_aura, _torus(0.68, 0.78, 24, 8), ca_gold, Vector3(0.0, 0.16, 0.0), Vector3(0.18, 0.0, 0.0), Vector3.ONE, false)
	add_mesh(combo_aura, _torus(0.64, 0.73, 24, 8), ca_pink, Vector3(0.0, 0.52, 0.0), Vector3(-0.35, 0.0, 0.25), Vector3.ONE, false)
	for i in range(4):
		var ang: float = float(i) * PI * 0.5
		_add_star_mesh(combo_aura, ca_star, Vector3(cos(ang) * 0.74, 0.58 + float(i % 2) * 0.26, sin(ang) * 0.74), 0.095)
	root.add_child(combo_aura)

	# AimRing (ground targeting / selection ring)
	var aim_ring := _make_ground_ring(0.76, 0.09, Color(1.0, 0.88, 0.30, 0.85), 1.0)
	aim_ring.name = "AimRing"
	aim_ring.visible = false
	root.add_child(aim_ring)

	# Bar + crisp Chinese Tag
	var bar := make_3d_bar(1.15, 0.14, Color(0.46, 0.92, 0.58))
	bar.name = "Bar"
	bar.position = Vector3(0.0, bar_y, 0.0)
	root.add_child(bar)

	var tag := make_label3d("", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 0.0085)
	tag.name = "Tag"
	tag.position = Vector3(0.0, tag_y, 0.0)
	tag.visible = false
	root.add_child(tag)

	return root


func _build_crown_lv2() -> Node3D:
	var c := Node3D.new()
	var mat := make_toon_mat(Color(0.96, 0.84, 0.36), {"outline": true, "outline_width": 0.014, "emission": Color(1.0, 0.82, 0.25), "emission_strength": 0.35})
	add_mesh(c, _torus(0.14, 0.20, 14, 8), mat)
	for i in range(4):
		var ang: float = float(i) * PI * 0.5
		add_mesh(c, _cyl(0.008, 0.055, 0.16, 6), mat, Vector3(cos(ang) * 0.17, 0.09, sin(ang) * 0.17))
	return c


func _build_crown_lv3() -> Node3D:
	var c := Node3D.new()
	var gold := make_toon_mat(Color(1.0, 0.84, 0.20), {"outline": true, "outline_width": 0.015, "emission": Color(1.0, 0.78, 0.16), "emission_strength": 0.55})
	var ruby := make_toon_mat(Color(0.98, 0.18, 0.32), {"emission": Color(1.0, 0.20, 0.36), "emission_strength": 0.90})
	add_mesh(c, _torus(0.17, 0.24, 16, 8), gold)
	add_mesh(c, _sphere(0.17, 0.18, 8, 12), ruby, Vector3(0.0, 0.06, 0.0))
	for i in range(6):
		var ang: float = float(i) * TAU / 6.0
		add_mesh(c, _cyl(0.010, 0.062, 0.22, 6), gold, Vector3(cos(ang) * 0.20, 0.12, sin(ang) * 0.20))
		add_mesh(c, _sphere(0.036, -1.0, 6, 8), ruby, Vector3(cos(ang) * 0.20, 0.24, sin(ang) * 0.20))
	return c


func _build_critter_frog(body_grp: Node3D) -> void:
	var green_mat := make_toon_mat(Color(0.24, 0.78, 0.36), {"outline": true})
	var cheek_mat := make_toon_mat(Color(0.46, 0.90, 0.44), {"outline": true, "outline_width": 0.016})
	var belly_mat := make_toon_mat(Color(0.96, 0.93, 0.66), {"outline": true, "outline_width": 0.016})
	var dark_mat := make_toon_mat(Color(0.14, 0.06, 0.16))
	var white_mat := make_toon_mat(Color(1.0, 1.0, 1.0), {"outline": true, "outline_width": 0.015})
	var gold_mat := make_toon_mat(Color(1.0, 0.82, 0.24), {"outline": true, "outline_width": 0.015})
	var sprout_mat := make_toon_mat(Color(0.40, 0.92, 0.26), {"outline": true, "outline_width": 0.014})

	# Plump squatting toad body + cream belly
	add_mesh(body_grp, _sphere(0.44, 0.74, 12, 18), green_mat, Vector3(0.0, 0.38, 0.0), Vector3.ZERO, Vector3(1.12, 0.92, 1.08))
	add_mesh(body_grp, _sphere(0.32, 0.46, 10, 14), belly_mat, Vector3(0.0, 0.28, 0.22), Vector3.ZERO, Vector3(1.0, 0.95, 0.65))
	# Puffy inflatable cannon cheeks
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _sphere(0.20, -1.0, 10, 12), cheek_mat, Vector3(side * 0.38, 0.42, 0.22))
		# Hind legs & front stubby hands
		add_mesh(body_grp, _sphere(0.18, 0.24, 8, 12), green_mat, Vector3(side * 0.42, 0.15, -0.14), Vector3.ZERO, Vector3(0.95, 0.75, 1.25))
		add_mesh(body_grp, _sphere(0.12, 0.16, 8, 10), green_mat, Vector3(side * 0.30, 0.11, 0.34), Vector3.ZERO, Vector3(1.1, 0.6, 1.2))
	# Cannon-mouth nozzle facing +Z
	add_mesh(body_grp, _cyl(0.20, 0.24, 0.26, 16), green_mat, Vector3(0.0, 0.46, 0.45), Vector3(PI * 0.5, 0.0, 0.0))
	add_mesh(body_grp, _torus(0.16, 0.22, 16, 8), gold_mat, Vector3(0.0, 0.46, 0.57), Vector3(PI * 0.5, 0.0, 0.0))
	add_mesh(body_grp, _cyl(0.15, 0.15, 0.08, 14), dark_mat, Vector3(0.0, 0.46, 0.56), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	# Big bulging frog eyes on top
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _sphere(0.155, -1.0, 10, 14), green_mat, Vector3(side * 0.22, 0.76, 0.14))
		add_mesh(body_grp, _sphere(0.115, -1.0, 8, 12), white_mat, Vector3(side * 0.22, 0.77, 0.23))
		add_mesh(body_grp, _sphere(0.058, -1.0, 8, 10), dark_mat, Vector3(side * 0.22, 0.77, 0.32), Vector3.ZERO, Vector3.ONE, false)
	# Sprout crown between eyes
	add_mesh(body_grp, _cyl(0.022, 0.028, 0.18, 8), sprout_mat, Vector3(0.0, 0.84, 0.06))
	add_mesh(body_grp, _sphere(0.10, 0.04, 8, 10), sprout_mat, Vector3(-0.09, 0.94, 0.06), Vector3(0.0, 0.0, 0.42), Vector3(1.25, 0.42, 0.75))
	add_mesh(body_grp, _sphere(0.10, 0.04, 8, 10), sprout_mat, Vector3(0.09, 0.94, 0.06), Vector3(0.0, 0.0, -0.42), Vector3(1.25, 0.42, 0.75))


func _build_critter_dragon(body_grp: Node3D) -> void:
	var red_mat := make_toon_mat(Color(0.88, 0.18, 0.18), {"outline": true})
	var gold_mat := make_toon_mat(Color(0.98, 0.82, 0.28), {"outline": true, "outline_width": 0.016})
	var furnace_mat := make_toon_mat(Color(1.0, 0.52, 0.08), {"emission": Color(1.0, 0.46, 0.06), "emission_strength": 1.35})
	var dark_mat := make_toon_mat(Color(0.20, 0.14, 0.18), {"outline": true, "outline_width": 0.014})
	var eye_mat := make_toon_mat(Color(1.0, 0.92, 0.26), {"emission": Color(1.0, 0.86, 0.20), "emission_strength": 0.75})

	# Chunky heavy dragon body + glowing furnace belly grate
	add_mesh(body_grp, _sphere(0.48, 0.86, 12, 18), red_mat, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 1.08))
	add_mesh(body_grp, _sphere(0.34, 0.56, 10, 14), gold_mat, Vector3(0.0, 0.40, 0.25), Vector3.ZERO, Vector3(0.95, 0.92, 0.65))
	# Molten furnace belly bars
	add_mesh(body_grp, _box(Vector3(0.32, 0.26, 0.08)), furnace_mat, Vector3(0.0, 0.38, 0.47), Vector3.ZERO, Vector3.ONE, false)
	for x_bar in [-0.09, 0.0, 0.09]:
		add_mesh(body_grp, _box(Vector3(0.032, 0.28, 0.10)), dark_mat, Vector3(x_bar, 0.38, 0.48), Vector3.ZERO, Vector3.ONE, false)

	# Dragon head + snout + horns + fierce golden eyes
	add_mesh(body_grp, _sphere(0.30, 0.50, 12, 16), red_mat, Vector3(0.0, 0.88, 0.18), Vector3.ZERO, Vector3(1.06, 0.92, 1.12))
	add_mesh(body_grp, _box(Vector3(0.32, 0.22, 0.32)), red_mat, Vector3(0.0, 0.84, 0.46))
	add_mesh(body_grp, _box(Vector3(0.24, 0.09, 0.14)), furnace_mat, Vector3(0.0, 0.78, 0.58), Vector3.ZERO, Vector3.ONE, false)
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.018, 0.075, 0.28, 10), gold_mat, Vector3(side * 0.20, 1.12, 0.08), Vector3(-0.35, 0.0, -side * 0.35))
		add_mesh(body_grp, _sphere(0.062, -1.0, 8, 10), eye_mat, Vector3(side * 0.15, 0.93, 0.42), Vector3.ZERO, Vector3.ONE, false)
		# Chunky dragon wings
		add_mesh(body_grp, _box(Vector3(0.36, 0.28, 0.06)), red_mat, Vector3(side * 0.52, 0.68, -0.22), Vector3(0.18, -side * 0.42, side * 0.26))
		add_mesh(body_grp, _box(Vector3(0.26, 0.18, 0.07)), gold_mat, Vector3(side * 0.48, 0.65, -0.21), Vector3(0.18, -side * 0.42, side * 0.26), Vector3.ONE, false)
		# Feet
		add_mesh(body_grp, _sphere(0.16, 0.20, 8, 12), red_mat, Vector3(side * 0.32, 0.12, 0.14), Vector3.ZERO, Vector3(1.0, 0.7, 1.35))

	# Flame tail
	add_mesh(body_grp, _cyl(0.06, 0.14, 0.46, 10), red_mat, Vector3(0.0, 0.24, -0.58), Vector3(1.25, 0.0, 0.0))
	add_mesh(body_grp, _cyl(0.015, 0.10, 0.26, 8), furnace_mat, Vector3(0.0, 0.34, -0.82), Vector3(-0.35, 0.0, 0.0), Vector3.ONE, false)

	# Twin brass side lifting handles (双人抬杠!)
	_add_lifting_handles(body_grp, 0.54, 0.46)


func _build_critter_slime(root: Node3D, body_grp: Node3D) -> void:
	var jelly_mat := make_alpha_mat(Color(0.28, 0.88, 1.0, 0.74), Color(0.20, 0.82, 1.0), 0.42, false, false)
	var core_mat := make_alpha_mat(Color(0.68, 0.96, 1.0, 0.68), Color(0.55, 0.94, 1.0), 0.72, false, false)
	var bubble_mat := make_alpha_mat(Color(0.92, 0.99, 1.0, 0.75), Color(0.85, 0.98, 1.0), 0.60, true, false)
	var cork_mat := make_toon_mat(Color(0.76, 0.54, 0.32), {"outline": true, "outline_width": 0.018})
	var brass_mat := make_toon_mat(Color(0.88, 0.68, 0.24), {"outline": true, "outline_width": 0.014})

	# Glossy translucent dome + inner core + suspended bubbles
	var dome := add_mesh(body_grp, _sphere(0.52, 0.92, 16, 22), jelly_mat, Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3(1.08, 0.94, 1.08))
	dome.name = "SlimeDome"
	var core := add_mesh(body_grp, _sphere(0.28, 0.48, 10, 14), core_mat, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, Vector3.ONE, false)
	core.name = "SlimeCore"
	for bp in [
		Vector3(-0.20, 0.30, 0.14),
		Vector3(0.22, 0.48, -0.08),
		Vector3(-0.12, 0.58, -0.14),
		Vector3(0.16, 0.24, 0.18),
		Vector3(0.02, 0.52, 0.18),
	]:
		add_mesh(body_grp, _sphere(0.062, -1.0, 8, 10), bubble_mat, bp, Vector3.ZERO, Vector3.ONE, false)

	_add_cute_eyes(body_grp, 0.44, 0.44, 0.165, 0.062, Color(1.0, 0.62, 0.76))

	# Wooden cork hat perched on top!
	add_mesh(body_grp, _cyl(0.21, 0.16, 0.22, 14), cork_mat, Vector3(0.0, 0.92, 0.0), Vector3(0.0, 0.0, 0.08))
	add_mesh(body_grp, _torus(0.055, 0.082, 12, 6), brass_mat, Vector3(-0.02, 1.07, 0.0), Vector3(PI * 0.5, 0.0, 0.08))

	root.set_meta("slime_mat", jelly_mat)
	root.set_meta("slime_core_mat", core_mat)


func _build_critter_hedgehog(body_grp: Node3D) -> void:
	var cream_mat := make_toon_mat(Color(0.95, 0.85, 0.62), {"outline": true})
	var blue_quill := make_toon_mat(Color(0.24, 0.82, 1.0), {"outline": true, "outline_width": 0.018, "emission": Color(0.20, 0.78, 1.0), "emission_strength": 0.55})
	var gold_quill := make_toon_mat(Color(1.0, 0.84, 0.20), {"outline": true, "outline_width": 0.018, "emission": Color(1.0, 0.78, 0.16), "emission_strength": 0.48})
	var copper_mat := make_toon_mat(Color(0.86, 0.48, 0.22), {"outline": true, "outline_width": 0.016})
	var plasma_mat := make_toon_mat(Color(0.55, 0.97, 1.0), {"emission": Color(0.35, 0.94, 1.0), "emission_strength": 1.6})
	var dark_mat := make_toon_mat(Color(0.18, 0.12, 0.16))

	# Round cozy body + pointed cute snout + feet
	add_mesh(body_grp, _sphere(0.42, 0.72, 12, 18), cream_mat, Vector3(0.0, 0.36, 0.04), Vector3.ZERO, Vector3(1.06, 0.92, 1.12))
	add_mesh(body_grp, _cyl(0.05, 0.16, 0.24, 12), cream_mat, Vector3(0.0, 0.34, 0.52), Vector3(PI * 0.5, 0.0, 0.0))
	add_mesh(body_grp, _sphere(0.055, -1.0, 8, 10), dark_mat, Vector3(0.0, 0.35, 0.64))
	_add_cute_eyes(body_grp, 0.43, 0.45, 0.145, 0.052)
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _sphere(0.075, -1.0, 8, 10), cream_mat, Vector3(side * 0.24, 0.58, 0.22), Vector3.ZERO, Vector3(0.9, 1.0, 0.5))
		add_mesh(body_grp, _sphere(0.11, 0.14, 8, 10), cream_mat, Vector3(side * 0.24, 0.09, 0.20), Vector3.ZERO, Vector3(1.0, 0.7, 1.25))
		add_mesh(body_grp, _sphere(0.11, 0.14, 8, 10), cream_mat, Vector3(side * 0.24, 0.09, -0.20), Vector3.ZERO, Vector3(1.0, 0.7, 1.25))

	# Radial fan of electric-blue & golden quills
	for i in range(11):
		var frac: float = float(i) / 10.0
		var ang: float = lerpf(-1.25, 1.25, frac)
		var row_z: float = -0.14 - absf(ang) * 0.10
		var q_mat := blue_quill if (i % 2 == 0) else gold_quill
		add_mesh(body_grp, _cyl(0.012, 0.088, 0.44, 8), q_mat, Vector3(sin(ang) * 0.44, 0.52 + cos(ang) * 0.18, row_z), Vector3(-0.62, 0.0, -ang * 0.85))
		if i % 2 == 1:
			add_mesh(body_grp, _cyl(0.012, 0.078, 0.38, 8), gold_quill if (i % 4 == 1) else blue_quill, Vector3(sin(ang) * 0.34, 0.62, -0.34), Vector3(-0.98, 0.0, -ang * 0.65))

	# Copper Tesla coil ring + plasma orb on back crown
	add_mesh(body_grp, _cyl(0.06, 0.08, 0.28, 10), copper_mat, Vector3(0.0, 0.78, -0.08))
	add_mesh(body_grp, _torus(0.16, 0.23, 18, 8), copper_mat, Vector3(0.0, 0.84, -0.08))
	add_mesh(body_grp, _torus(0.12, 0.18, 16, 8), copper_mat, Vector3(0.0, 0.74, -0.08))
	var orb := add_mesh(body_grp, _sphere(0.115, -1.0, 10, 14), plasma_mat, Vector3(0.0, 0.96, -0.08), Vector3.ZERO, Vector3.ONE, false)
	orb.name = "TeslaOrb"


func _build_critter_greedfrog(body_grp: Node3D) -> void:
	var jade_mat := make_toon_mat(Color(0.14, 0.62, 0.44), {"outline": true})
	var belly_mat := make_toon_mat(Color(0.96, 0.90, 0.64), {"outline": true, "outline_width": 0.016})
	var gold_mat := make_toon_mat(Color(1.0, 0.84, 0.20), {"outline": true, "outline_width": 0.018, "emission": Color(1.0, 0.76, 0.14), "emission_strength": 0.35})
	var velvet_mat := make_toon_mat(Color(0.84, 0.14, 0.24), {"outline": true, "outline_width": 0.016})
	var gem_mat := make_toon_mat(Color(0.24, 0.95, 0.56), {"emission": Color(0.20, 0.92, 0.52), "emission_strength": 0.85})
	var dark_mat := make_toon_mat(Color(0.16, 0.10, 0.14))

	# Extra-wide regal giant frog body
	add_mesh(body_grp, _sphere(0.54, 0.84, 14, 20), jade_mat, Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3(1.18, 0.92, 1.12))
	add_mesh(body_grp, _sphere(0.40, 0.56, 10, 16), belly_mat, Vector3(0.0, 0.32, 0.26), Vector3.ZERO, Vector3(1.05, 0.94, 0.65))
	# Huge bulging greed cheeks
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _sphere(0.26, -1.0, 10, 14), jade_mat, Vector3(side * 0.46, 0.44, 0.24))
		add_mesh(body_grp, _sphere(0.21, 0.24, 8, 12), jade_mat, Vector3(side * 0.50, 0.15, -0.14), Vector3.ZERO, Vector3(1.0, 0.72, 1.3))
		add_mesh(body_grp, _sphere(0.14, 0.18, 8, 10), jade_mat, Vector3(side * 0.34, 0.11, 0.38))

	# Giant golden coin medallion on chest (with dark square center hole)
	add_mesh(body_grp, _cyl(0.22, 0.22, 0.055, 18), gold_mat, Vector3(0.0, 0.34, 0.56), Vector3(PI * 0.5, 0.0, 0.0))
	add_mesh(body_grp, _box(Vector3(0.11, 0.11, 0.07)), dark_mat, Vector3(0.0, 0.34, 0.57), Vector3.ZERO, Vector3.ONE, false)
	# Wide gold-rimmed greed mouth
	add_mesh(body_grp, _torus(0.18, 0.24, 16, 8), gold_mat, Vector3(0.0, 0.55, 0.55), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.25, 0.85, 1.0))

	# Smug golden eyes
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _sphere(0.16, -1.0, 10, 14), jade_mat, Vector3(side * 0.26, 0.84, 0.16))
		add_mesh(body_grp, _sphere(0.115, -1.0, 8, 12), gold_mat, Vector3(side * 0.26, 0.84, 0.26))
		add_mesh(body_grp, _sphere(0.055, -1.0, 6, 8), dark_mat, Vector3(side * 0.26, 0.84, 0.35), Vector3.ZERO, Vector3.ONE, false)

	# Merchant crown perched on head
	add_mesh(body_grp, _torus(0.18, 0.25, 16, 8), gold_mat, Vector3(0.0, 0.90, 0.04))
	add_mesh(body_grp, _sphere(0.19, 0.22, 10, 12), velvet_mat, Vector3(0.0, 0.98, 0.04))
	add_mesh(body_grp, _octa(0.095), gem_mat, Vector3(0.0, 1.02, 0.24))

	# Twin brass lifting handles (双人抬杠!)
	_add_lifting_handles(body_grp, 0.62, 0.44)


func _build_critter_turtle(root: Node3D, body_grp: Node3D) -> void:
	var shell_mat := make_toon_mat(Color(0.46, 0.52, 0.48), {"outline": true})
	var plate_mat := make_toon_mat(Color(0.58, 0.64, 0.58), {"outline": true, "outline_width": 0.015})
	var moss_mat := make_toon_mat(Color(0.32, 0.78, 0.30), {"outline": true, "outline_width": 0.014})
	var skin_mat := make_toon_mat(Color(0.42, 0.68, 0.44), {"outline": true})
	var gold_mat := make_toon_mat(Color(1.0, 0.82, 0.22), {"outline": true, "outline_width": 0.016, "emission": Color(1.0, 0.78, 0.16), "emission_strength": 0.35})
	var wood_mat := make_toon_mat(Color(0.54, 0.32, 0.15), {"outline": true, "outline_width": 0.015})
	var lid_mat := make_toon_mat(Color(0.14, 0.10, 0.16))

	# Heavy mossy hex-stone dome shell (6-sided cylinder rim + faceted dome + hex stone plates + moss!)
	add_mesh(body_grp, _cyl(0.58, 0.64, 0.26, 6), shell_mat, Vector3(0.0, 0.26, 0.0))
	add_mesh(body_grp, _cyl(0.42, 0.56, 0.30, 6), plate_mat, Vector3(0.0, 0.52, 0.0))
	add_mesh(body_grp, _cyl(0.28, 0.42, 0.14, 6), shell_mat, Vector3(0.0, 0.72, 0.0))
	# Mossy tufts around shell rim
	for mp in [
		Vector3(-0.34, 0.54, 0.26),
		Vector3(0.36, 0.46, -0.24),
		Vector3(-0.22, 0.68, -0.26),
		Vector3(0.24, 0.66, 0.22),
	]:
		add_mesh(body_grp, _sphere(0.13, 0.09, 8, 10), moss_mat, mp, Vector3.ZERO, Vector3(1.25, 0.65, 1.1))

	# Sturdy turtle legs
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			add_mesh(body_grp, _cyl(0.11, 0.13, 0.22, 10), skin_mat, Vector3(sx * 0.42, 0.11, sz * 0.34))

	# Sleepy head poking out +Z
	add_mesh(body_grp, _sphere(0.21, 0.36, 10, 14), skin_mat, Vector3(0.0, 0.30, 0.64), Vector3.ZERO, Vector3(1.0, 0.92, 1.15))
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _box(Vector3(0.08, 0.022, 0.025)), lid_mat, Vector3(side * 0.10, 0.34, 0.82), Vector3(0.0, side * 0.2, 0.0), Vector3.ONE, false)

	# Shell-top golden alarm bell on wooden yoke
	var bell := Node3D.new()
	bell.name = "AlarmBell"
	bell.position = Vector3(0.0, 0.80, 0.0)
	add_mesh(bell, _box(Vector3(0.06, 0.34, 0.06)), wood_mat, Vector3(-0.22, 0.16, 0.0))
	add_mesh(bell, _box(Vector3(0.06, 0.34, 0.06)), wood_mat, Vector3(0.22, 0.16, 0.0))
	add_mesh(bell, _box(Vector3(0.52, 0.06, 0.08)), wood_mat, Vector3(0.0, 0.34, 0.0))
	var bell_cup := Node3D.new()
	bell_cup.name = "BellCup"
	bell_cup.position = Vector3(0.0, 0.30, 0.0)
	add_mesh(bell_cup, _cyl(0.08, 0.18, 0.24, 14), gold_mat, Vector3(0.0, -0.14, 0.0))
	add_mesh(bell_cup, _torus(0.15, 0.20, 14, 8), gold_mat, Vector3(0.0, -0.25, 0.0))
	add_mesh(bell_cup, _sphere(0.055, -1.0, 8, 10), gold_mat, Vector3(0.0, -0.29, 0.0))
	bell.add_child(bell_cup)
	body_grp.add_child(bell)
	root.set_meta("bell_cup", bell_cup)


func animate_critter(node: Node3D, c: Dictionary, dt: float, t: float, upgrade_cost: int) -> void:
	if node == null:
		return
	var body_grp: Node3D = node.get_node_or_null("BodyGroup")
	if body_grp == null:
		return

	var kind: String = str(c.get("kind", c.get("type", node.get_meta("kind", "frog"))))
	var lv: int = int(c.get("level", c.get("lv", 1)))

	# Lv.1 / 2 / 3 scale & crowns
	var lv_scale: float = 1.0 + clampi(lv - 1, 0, 2) * 0.11
	var crown2: Node3D = body_grp.get_node_or_null("CrownLv2")
	var crown3: Node3D = body_grp.get_node_or_null("CrownLv3")
	if crown2 != null:
		crown2.visible = (lv == 2)
	if crown3 != null:
		crown3.visible = (lv >= 3)

	# Aim yaw rotation
	var has_aim := false
	var target_yaw: float = body_grp.rotation.y
	if c.has("aim_yaw"):
		target_yaw = float(c["aim_yaw"])
		has_aim = true
	elif c.has("angle"):
		target_yaw = float(c["angle"])
		has_aim = true
	elif c.has("yaw"):
		target_yaw = float(c["yaw"])
		has_aim = true
	elif c.has("fx") or c.has("fz"):
		var fx: float = float(c.get("fx", 0.0))
		var fz: float = float(c.get("fz", 1.0))
		if absf(fx) + absf(fz) > 0.01:
			target_yaw = atan2(fx, fz)
			has_aim = true
	if has_aim:
		body_grp.rotation.y = lerp_angle(body_grp.rotation.y, target_yaw, clampf(dt * 12.0, 0.0, 1.0))

	# Recoil squash-stretch + lively idle breathing
	var recoil: float = clampf(float(c.get("recoil", c.get("fire_anim", 0.0))), 0.0, 1.0)
	var idle_b: float = sin(t * 4.0 + float(c.get("id", 0)) * 0.7) * 0.035
	var sx: float = lv_scale * (1.0 + recoil * 0.16 - idle_b * 0.4)
	var sy: float = lv_scale * (1.0 + recoil * 0.12 + idle_b)
	var sz: float = lv_scale * (1.0 - recoil * 0.24 - idle_b * 0.4)
	body_grp.scale = Vector3(sx, sy, sz)
	body_grp.position.z = -recoil * 0.16

	# Slime dynamic jelly color shift (Frost cyan / Acid lime / Combo purple-gold!)
	if kind == "slime" and node.has_meta("slime_mat"):
		var smat: StandardMaterial3D = node.get_meta("slime_mat")
		var cmat: StandardMaterial3D = node.get_meta("slime_core_mat")
		var mode: String = str(c.get("mode", c.get("element", c.get("ammo_type", "frost")))).to_lower()
		var is_combo_s: bool = bool(c.get("combo", c.get("overdrive", float(c.get("combo_t", 0.0)) > 0.0))) or mode == "combo"
		if is_combo_s:
			smat.albedo_color = Color(0.76, 0.34, 1.0, 0.78)
			smat.emission = Color(1.0, 0.76, 0.24)
			smat.emission_energy_multiplier = 0.85
			cmat.albedo_color = Color(1.0, 0.86, 0.28, 0.78)
		elif mode.contains("acid") or mode.contains("berry") or mode.contains("poison"):
			smat.albedo_color = Color(0.50, 0.96, 0.24, 0.76)
			smat.emission = Color(0.45, 0.92, 0.20)
			smat.emission_energy_multiplier = 0.55
			cmat.albedo_color = Color(0.80, 1.0, 0.42, 0.74)
		else:
			smat.albedo_color = Color(0.28, 0.88, 1.0, 0.74)
			smat.emission = Color(0.22, 0.82, 1.0)
			smat.emission_energy_multiplier = 0.45
			cmat.albedo_color = Color(0.70, 0.96, 1.0, 0.70)

	# Turtle alarm bell jiggle
	if kind == "turtle" and node.has_meta("bell_cup"):
		var bell_cup: Node3D = node.get_meta("bell_cup")
		var ring_t: float = float(c.get("ring_t", c.get("bell_t", 0.0)))
		if ring_t > 0.01:
			bell_cup.rotation.z = sin(t * 36.0) * 0.48
		else:
			bell_cup.rotation.z = lerpf(bell_cup.rotation.z, 0.0, clampf(dt * 10.0, 0.0, 1.0))

	# Fire, Ice, Combo, AimRing VFX
	var on_fire: bool = bool(c.get("on_fire", c.get("burning", float(c.get("fire_t", 0.0)) > 0.0)))
	var frozen: bool = bool(c.get("frozen", float(c.get("freeze_t", c.get("ice_t", 0.0))) > 0.0))
	var combo: bool = bool(c.get("combo", c.get("overdrive", float(c.get("combo_t", 0.0)) > 0.0)))
	var aim_on: bool = bool(c.get("aim_ring", c.get("show_aim", c.get("selected", c.get("highlight", false)))))

	var fire_grp: Node3D = node.get_node_or_null("FireGroup")
	if fire_grp != null:
		fire_grp.visible = on_fire
		if on_fire:
			fire_grp.rotation.y = t * 4.5
			var fs: float = 0.92 + sin(t * 18.0) * 0.14
			fire_grp.scale = Vector3(fs, 0.95 + cos(t * 14.0) * 0.18, fs)

	var ice_cube: Node3D = node.get_node_or_null("IceCube")
	if ice_cube != null:
		ice_cube.visible = frozen
		if frozen:
			ice_cube.scale = Vector3.ONE * (0.98 + sin(t * 6.0) * 0.025)

	var combo_aura: Node3D = node.get_node_or_null("ComboAura")
	if combo_aura != null:
		combo_aura.visible = combo
		if combo:
			combo_aura.rotation.y = t * 2.8
			var cs: float = 0.96 + sin(t * 5.0) * 0.07
			combo_aura.scale = Vector3(cs, 1.0, cs)

	var aim_ring: Node3D = node.get_node_or_null("AimRing")
	if aim_ring != null:
		aim_ring.visible = aim_on
		if aim_on:
			aim_ring.rotation.y = t * 1.4
			var ap: float = 0.95 + sin(t * 6.5) * 0.06
			aim_ring.scale = Vector3(ap, 1.0, ap)

	# Progress / Ammo / Hazard Bar
	var bar: Node3D = node.get_node_or_null("Bar")
	if bar != null:
		bar.rotation.y = -node.rotation.y
		var ratio: float = -1.0
		var bar_col := Color(0.46, 0.92, 0.58)
		if c.has("bar_ratio"):
			ratio = float(c["bar_ratio"])
			bar_col = c.get("bar_color", bar_col)
		elif on_fire:
			ratio = clampf(float(c.get("fire_t", 1.0)) / maxf(float(c.get("fire_max", 5.0)), 0.1), 0.0, 1.0)
			bar_col = Color(1.0, 0.42, 0.14)
		elif frozen:
			ratio = clampf(float(c.get("freeze_t", c.get("ice_t", 1.0))) / maxf(float(c.get("freeze_max", 5.0)), 0.1), 0.0, 1.0)
			bar_col = Color(0.42, 0.92, 1.0)
		elif combo:
			ratio = clampf(float(c.get("combo_t", 1.0)) / maxf(float(c.get("combo_max", 8.0)), 0.1), 0.0, 1.0)
			bar_col = Color(1.0, 0.84, 0.20)
		elif c.has("ammo") and c.has("max_ammo"):
			var max_a: float = maxf(float(c["max_ammo"]), 1.0)
			ratio = clampf(float(c["ammo"]) / max_a, 0.0, 1.0)
			bar_col = Color(0.46, 0.94, 0.58) if ratio > 0.3 else Color(1.0, 0.68, 0.22)
		elif c.has("charge"):
			ratio = clampf(float(c["charge"]), 0.0, 1.0)
			bar_col = Color(0.36, 0.86, 1.0)
		elif c.has("hp") and c.has("max_hp"):
			ratio = clampf(float(c["hp"]) / maxf(float(c["max_hp"]), 1.0), 0.0, 1.0)
			bar_col = Color(0.46, 0.92, 0.58) if ratio > 0.45 else Color(0.98, 0.34, 0.26)

		if ratio >= 0.0:
			bar.visible = true
			update_bar(bar, ratio, bar_col)
		else:
			bar.visible = false

	# Crisp Chinese Tag
	var tag: Label3D = node.get_node_or_null("Tag")
	if tag != null:
		var custom_txt: String = str(c.get("tag_text", c.get("tag", "")))
		var ammo_val: int = int(c.get("ammo", -1))
		var has_loaded_flag: bool = c.has("loaded")
		var is_loaded: bool = bool(c.get("loaded", ammo_val > 0))
		var needs_coop: bool = bool(c.get("coop_lift", c.get("needs_coop", c.get("show_coop_tag", false))))
		var can_upg: bool = bool(c.get("can_upgrade", c.get("upgrade_prompt", false)))

		if custom_txt != "":
			tag.text = custom_txt
			tag.modulate = c.get("tag_color", Color(1.0, 0.96, 0.86))
			tag.visible = true
		elif on_fire:
			tag.text = "🔥 着火! 快泼冰水!"
			tag.modulate = Color(1.0, 0.48, 0.22)
			tag.visible = true
		elif frozen:
			tag.text = "🧊 冰封! 快破冰!"
			tag.modulate = Color(0.54, 0.94, 1.0)
			tag.visible = true
		elif combo:
			tag.text = "🔥超载合体!"
			tag.modulate = Color(1.0, 0.88, 0.24)
			tag.visible = true
		elif needs_coop:
			tag.text = "🤝 双人合抬"
			tag.modulate = Color(1.0, 0.88, 0.42)
			tag.visible = true
		elif can_upg and upgrade_cost > 0:
			tag.text = "⬆ 升级 %dG (E/J)" % upgrade_cost
			tag.modulate = Color(0.68, 1.0, 0.58)
			tag.visible = true
		elif has_loaded_flag or (ammo_val >= 0 and int(c.get("max_ammo", 1)) > 0):
			if is_loaded:
				tag.text = "已装弹"
				tag.modulate = Color(0.56, 0.96, 0.68)
				tag.visible = true
			else:
				tag.text = "待装弹!"
				tag.modulate = Color(1.0, 0.84, 0.36)
				tag.visible = true
		else:
			tag.visible = false


# ==============================================================================
# 4. ENEMIES & CO-OP BOSSES: create_enemy_node(kind) & animate_enemy
# ==============================================================================

func _is_boss_kind(kind: String) -> bool:
	return kind == "boss" or kind == "boss_frost" or kind == "boss_paladin" or kind.begins_with("boss")


func create_enemy_node(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Enemy_%s" % kind
	root.set_meta("kind", kind)

	var body_grp := Node3D.new()
	body_grp.name = "BodyGroup"
	root.add_child(body_grp)

	var is_boss := _is_boss_kind(kind)
	var hp_y: float = 1.68
	var stun_y: float = 1.46
	var ring_r: float = 0.62
	var bar_w: float = 1.15
	var dome_r: float = 1.90
	var dome_col := Color(0.28, 0.86, 1.0, 0.32)

	match kind:
		"grunt":
			_build_enemy_grunt(body_grp)
			hp_y = 1.56
			stun_y = 1.34
		"knight":
			_build_enemy_knight(body_grp)
			hp_y = 1.88
			stun_y = 1.62
			ring_r = 0.72
		"arson":
			_build_enemy_arson(body_grp)
			hp_y = 1.68
			stun_y = 1.44
		"poacher":
			_build_enemy_poacher(body_grp)
			hp_y = 1.78
			stun_y = 1.52
		"balloon":
			_build_enemy_balloon(root, body_grp)
			body_grp.position.y = 2.0
			hp_y = 3.55
			stun_y = 3.22
			ring_r = 0.72
		"boar":
			_build_enemy_boar(body_grp)
			hp_y = 1.58
			stun_y = 1.36
			ring_r = 0.78
		"boss":
			_build_enemy_boss_crab(body_grp)
			hp_y = 2.75
			stun_y = 2.45
			ring_r = 1.45
			bar_w = 2.35
			dome_r = 1.88
			dome_col = Color(0.28, 0.88, 1.0, 0.30)
		"boss_frost":
			_build_enemy_boss_frost(body_grp)
			hp_y = 3.15
			stun_y = 2.82
			ring_r = 1.50
			bar_w = 2.45
			dome_r = 2.02
			dome_col = Color(0.45, 0.92, 1.0, 0.32)
		"boss_paladin":
			_build_enemy_boss_paladin(body_grp)
			hp_y = 3.45
			stun_y = 3.10
			ring_r = 1.55
			bar_w = 2.55
			dome_r = 2.15
			dome_col = Color(1.0, 0.86, 0.32, 0.30)
		_:
			_build_enemy_grunt(body_grp)

	# HP Bar
	var hp_bar := make_3d_bar(bar_w, 0.16 if is_boss else 0.13, Color(0.95, 0.28, 0.28))
	hp_bar.name = "HpBar"
	hp_bar.position = Vector3(0.0, hp_y, 0.0)
	root.add_child(hp_bar)

	# StunGroup (3 orbiting golden 3D stars)
	var stun_grp := Node3D.new()
	stun_grp.name = "StunGroup"
	stun_grp.position = Vector3(0.0, stun_y, 0.0)
	stun_grp.set_meta("base_y", stun_y)
	stun_grp.visible = false
	var star_mat := make_toon_mat(Color(1.0, 0.90, 0.22), {"emission": Color(1.0, 0.84, 0.18), "emission_strength": 1.4})
	var s_rad: float = 0.62 if is_boss else 0.36
	for i in range(3):
		var ang: float = float(i) * TAU / 3.0
		_add_star_mesh(stun_grp, star_mat, Vector3(cos(ang) * s_rad, 0.0, sin(ang) * s_rad), 0.12 if is_boss else 0.085)
	root.add_child(stun_grp)

	# Status Rings: SlowRing (frost blue), AcidRing (toxic lime), VulnRing (crimson-magenta)
	var slow_ring := _make_ground_ring(ring_r, 0.09, Color(0.32, 0.88, 1.0, 0.82), 1.0)
	slow_ring.name = "SlowRing"
	slow_ring.visible = false
	root.add_child(slow_ring)

	var acid_ring := _make_ground_ring(ring_r * 1.12, 0.09, Color(0.54, 0.98, 0.22, 0.82), 1.05)
	acid_ring.name = "AcidRing"
	acid_ring.position.y = 0.02
	acid_ring.visible = false
	root.add_child(acid_ring)

	var vuln_ring := _make_ground_ring(ring_r * 1.24, 0.10, Color(1.0, 0.24, 0.56, 0.86), 1.25)
	vuln_ring.name = "VulnRing"
	vuln_ring.position.y = 0.03
	vuln_ring.visible = false
	root.add_child(vuln_ring)

	# Co-op Boss Shield Dome (for ALL bosses!)
	if is_boss:
		var dome_grp := _build_coop_shield_dome(dome_r, dome_col, hp_y)
		dome_grp.name = "CoopShieldDome"
		dome_grp.visible = false
		root.add_child(dome_grp)
		root.set_meta("shield_bar", dome_grp.get_node("ShieldBar"))
		root.set_meta("shield_tag", dome_grp.get_node("ShieldTag"))

	return root


func _build_coop_shield_dome(radius: float, col: Color, hp_y: float) -> Node3D:
	var g := Node3D.new()
	var dome_mat := make_alpha_mat(col, Color(col.r, col.g, col.b), 0.75, true, true)
	dome_mat.render_priority = 4
	var ring_a_mat := make_alpha_mat(Color(0.38, 0.95, 1.0, 0.88), Color(0.35, 0.94, 1.0), 1.45, true, true)
	var ring_b_mat := make_alpha_mat(Color(1.0, 0.86, 0.28, 0.88), Color(1.0, 0.82, 0.24), 1.45, true, true)

	add_mesh(g, _sphere(radius, radius * 2.0, 16, 24), dome_mat, Vector3(0.0, radius * 0.62, 0.0), Vector3.ZERO, Vector3.ONE, false)
	var ring_a := add_mesh(g, _torus(radius * 0.96, radius * 1.05, 28, 8), ring_a_mat, Vector3(0.0, radius * 0.62, 0.0), Vector3(0.42, 0.0, 0.24), Vector3.ONE, false)
	ring_a.name = "ShieldRingA"
	var ring_b := add_mesh(g, _torus(radius * 0.94, radius * 1.03, 28, 8), ring_b_mat, Vector3(0.0, radius * 0.62, 0.0), Vector3(-0.48, 0.3, -0.28), Vector3.ONE, false)
	ring_b.name = "ShieldRingB"

	var shield_bar := make_3d_bar(2.45, 0.16, Color(0.32, 0.92, 1.0))
	shield_bar.name = "ShieldBar"
	shield_bar.position = Vector3(0.0, hp_y + 0.30, 0.0)
	g.add_child(shield_bar)

	var shield_tag := make_label3d("🛡️ 双人破盾! 敲双钟/合体弹!", Color(1.0, 0.94, 0.42), Color(0.14, 0.08, 0.20), 0.0092)
	shield_tag.name = "ShieldTag"
	shield_tag.position = Vector3(0.0, hp_y + 0.68, 0.0)
	g.add_child(shield_tag)
	return g


func _build_enemy_grunt(body_grp: Node3D) -> void:
	var skin := make_toon_mat(Color(0.38, 0.72, 0.28), {"outline": true})
	var tunic := make_toon_mat(Color(0.54, 0.34, 0.18), {"outline": true})
	var wood := make_toon_mat(Color(0.46, 0.26, 0.12), {"outline": true, "outline_width": 0.016})
	var iron := make_toon_mat(Color(0.44, 0.48, 0.56), {"outline": true, "outline_width": 0.015})
	var eye := make_toon_mat(Color(1.0, 0.86, 0.22), {"emission": Color(1.0, 0.76, 0.12), "emission_strength": 0.55})
	var red := make_toon_mat(Color(0.86, 0.20, 0.22), {"outline": true, "outline_width": 0.015})

	add_mesh(body_grp, _sphere(0.26, 0.48, 10, 14), tunic, Vector3(0.0, 0.42, 0.0))
	add_mesh(body_grp, _sphere(0.24, 0.44, 12, 16), skin, Vector3(0.0, 0.84, 0.02))
	# Pointy goblin ears
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.012, 0.075, 0.26, 8), skin, Vector3(side * 0.28, 0.88, 0.0), Vector3(0.0, 0.0, -side * 1.25))
		add_mesh(body_grp, _sphere(0.050, -1.0, 8, 10), eye, Vector3(side * 0.10, 0.87, 0.22), Vector3.ZERO, Vector3.ONE, false)
		add_mesh(body_grp, _cap(0.070, 0.22, 8), skin, Vector3(side * 0.14, 0.14, 0.0))
	# Red headband + spiked club
	add_mesh(body_grp, _torus(0.20, 0.25, 16, 8), red, Vector3(0.0, 0.96, 0.02))
	add_mesh(body_grp, _cap(0.068, 0.24, 8), skin, Vector3(-0.30, 0.52, 0.08), Vector3(-0.35, 0.0, 0.2))
	add_mesh(body_grp, _cap(0.068, 0.24, 8), skin, Vector3(0.30, 0.56, 0.14), Vector3(-0.65, 0.0, -0.2))
	add_mesh(body_grp, _cyl(0.095, 0.042, 0.48, 10), wood, Vector3(0.36, 0.72, 0.28), Vector3(0.35, 0.0, -0.15))
	add_mesh(body_grp, _sphere(0.045, -1.0, 6, 8), iron, Vector3(0.36, 0.88, 0.39))


func _build_enemy_knight(body_grp: Node3D) -> void:
	var steel := make_toon_mat(Color(0.56, 0.60, 0.68), {"outline": true, "rim_strength": 0.48})
	var dark_steel := make_toon_mat(Color(0.28, 0.30, 0.38), {"outline": true, "outline_width": 0.016})
	var blue := make_toon_mat(Color(0.22, 0.40, 0.82), {"outline": true})
	var plume := make_toon_mat(Color(0.92, 0.18, 0.24), {"outline": true, "outline_width": 0.016})
	var gold := make_toon_mat(Color(0.96, 0.80, 0.24), {"outline": true, "outline_width": 0.014})

	# Armored torso + blue tabard + armored legs
	add_mesh(body_grp, _box(Vector3(0.56, 0.56, 0.44)), steel, Vector3(0.0, 0.58, 0.0))
	add_mesh(body_grp, _box(Vector3(0.34, 0.52, 0.48)), blue, Vector3(0.0, 0.52, 0.01))
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.11, 0.12, 0.34, 10), dark_steel, Vector3(side * 0.16, 0.17, 0.0))
		add_mesh(body_grp, _sphere(0.15, -1.0, 8, 12), steel, Vector3(side * 0.36, 0.76, 0.0))
	# Tin-can bucket helmet + visor slit + crimson plume
	add_mesh(body_grp, _cyl(0.25, 0.27, 0.44, 14), steel, Vector3(0.0, 1.06, 0.0))
	add_mesh(body_grp, _box(Vector3(0.34, 0.08, 0.08)), dark_steel, Vector3(0.0, 1.08, 0.24), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(body_grp, _sphere(0.16, 0.26, 10, 12), plume, Vector3(0.0, 1.38, -0.04), Vector3(-0.3, 0.0, 0.0), Vector3(0.65, 1.1, 1.35))
	# Tower shield on left + broad sword on right
	add_mesh(body_grp, _box(Vector3(0.12, 0.76, 0.54)), steel, Vector3(-0.46, 0.58, 0.22), Vector3(0.0, 0.35, 0.0))
	add_mesh(body_grp, _box(Vector3(0.14, 0.56, 0.36)), blue, Vector3(-0.47, 0.58, 0.23), Vector3(0.0, 0.35, 0.0), Vector3.ONE, false)
	add_mesh(body_grp, _box(Vector3(0.09, 0.68, 0.16)), steel, Vector3(0.46, 0.86, 0.24), Vector3(0.35, 0.0, 0.0))
	add_mesh(body_grp, _box(Vector3(0.24, 0.07, 0.09)), gold, Vector3(0.46, 0.54, 0.14))


func _build_enemy_arson(body_grp: Node3D) -> void:
	var soot := make_toon_mat(Color(0.30, 0.18, 0.24), {"outline": true})
	var crimson := make_toon_mat(Color(0.84, 0.22, 0.18), {"outline": true})
	var brass := make_toon_mat(Color(0.88, 0.64, 0.22), {"outline": true, "outline_width": 0.016})
	var goggle := make_toon_mat(Color(1.0, 0.66, 0.14), {"emission": Color(1.0, 0.58, 0.10), "emission_strength": 0.95})
	var flame := make_toon_mat(Color(1.0, 0.54, 0.10), {"emission": Color(1.0, 0.44, 0.06), "emission_strength": 1.55})

	add_mesh(body_grp, _sphere(0.28, 0.52, 10, 14), crimson, Vector3(0.0, 0.44, 0.0))
	add_mesh(body_grp, _sphere(0.24, 0.44, 12, 16), soot, Vector3(0.0, 0.88, 0.02))
	# Glowing orange fire goggles
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.078, 0.078, 0.07, 12), brass, Vector3(side * 0.10, 0.90, 0.22), Vector3(PI * 0.5, 0.0, 0.0))
		add_mesh(body_grp, _cyl(0.058, 0.058, 0.08, 12), goggle, Vector3(side * 0.10, 0.90, 0.23), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
		add_mesh(body_grp, _cap(0.070, 0.22, 8), soot, Vector3(side * 0.14, 0.14, 0.0))
	# Blazing brass fuel tank on back
	add_mesh(body_grp, _cyl(0.17, 0.17, 0.52, 12), brass, Vector3(0.0, 0.62, -0.32))
	add_mesh(body_grp, _cyl(0.02, 0.12, 0.30, 8), flame, Vector3(0.0, 0.98, -0.32), Vector3.ZERO, Vector3.ONE, false)
	# Held flaming torch
	add_mesh(body_grp, _cyl(0.042, 0.032, 0.48, 8), brass, Vector3(0.36, 0.72, 0.24), Vector3(0.25, 0.0, -0.15))
	add_mesh(body_grp, _sphere(0.14, 0.24, 8, 10), flame, Vector3(0.40, 1.00, 0.32), Vector3.ZERO, Vector3.ONE, false)


func _build_enemy_poacher(body_grp: Node3D) -> void:
	var cloak := make_toon_mat(Color(0.32, 0.22, 0.46), {"outline": true})
	var skin := make_toon_mat(Color(0.88, 0.72, 0.58), {"outline": true, "outline_width": 0.016})
	var mask := make_toon_mat(Color(0.14, 0.10, 0.18))
	var sack := make_toon_mat(Color(0.76, 0.60, 0.38), {"outline": true, "outline_width": 0.016})
	var wood := make_toon_mat(Color(0.52, 0.30, 0.14), {"outline": true, "outline_width": 0.015})
	var net_mat := make_alpha_mat(Color(0.92, 0.94, 0.98, 0.58), Color.BLACK, 0.0, false, true)

	add_mesh(body_grp, _cyl(0.24, 0.36, 0.62, 12), cloak, Vector3(0.0, 0.42, 0.0))
	add_mesh(body_grp, _sphere(0.22, 0.42, 12, 14), skin, Vector3(0.0, 0.92, 0.02))
	add_mesh(body_grp, _box(Vector3(0.34, 0.10, 0.12)), mask, Vector3(0.0, 0.94, 0.18), Vector3.ZERO, Vector3.ONE, false)
	# Wide bandit hat
	add_mesh(body_grp, _cyl(0.38, 0.40, 0.045, 16), cloak, Vector3(0.0, 1.12, 0.0))
	add_mesh(body_grp, _cyl(0.18, 0.23, 0.22, 14), cloak, Vector3(0.0, 1.24, 0.0))
	# Canvas critter-sack on back
	add_mesh(body_grp, _sphere(0.24, 0.42, 10, 12), sack, Vector3(0.0, 0.56, -0.34))
	# Long capture net pole in right hand
	add_mesh(body_grp, _cyl(0.032, 0.032, 1.15, 8), wood, Vector3(0.40, 0.76, 0.28), Vector3(0.42, 0.0, 0.0))
	add_mesh(body_grp, _torus(0.22, 0.27, 16, 8), wood, Vector3(0.40, 1.24, 0.60), Vector3(0.42, 0.0, 0.0))
	add_mesh(body_grp, _cyl(0.22, 0.08, 0.36, 12), net_mat, Vector3(0.40, 1.06, 0.56), Vector3(0.42, 0.0, 0.0), Vector3.ONE, false)


func _build_enemy_balloon(root: Node3D, body_grp: Node3D) -> void:
	var red := make_toon_mat(Color(0.94, 0.22, 0.22), {"outline": true})
	var cream := make_toon_mat(Color(0.98, 0.93, 0.80), {"outline": true, "outline_width": 0.016})
	var wicker := make_toon_mat(Color(0.68, 0.46, 0.22), {"outline": true, "outline_width": 0.016})
	var rope := make_toon_mat(Color(0.48, 0.32, 0.16))
	var goblin := make_toon_mat(Color(0.38, 0.74, 0.28), {"outline": true, "outline_width": 0.015})
	var shadow_mat := make_alpha_mat(Color(0.10, 0.06, 0.16, 0.38), Color.BLACK, 0.0, true, false)

	# Ground footprint shadow disc so airborne position is unmistakable
	add_mesh(root, _cyl(0.52, 0.52, 0.02, 16), shadow_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# Big striped balloon canopy (centered around local y=+0.55 -> world y=2.55)
	add_mesh(body_grp, _sphere(0.56, 1.06, 14, 20), red, Vector3(0.0, 0.58, 0.0))
	add_mesh(body_grp, _torus(0.46, 0.59, 20, 8), cream, Vector3(0.0, 0.58, 0.0), Vector3.ZERO, Vector3(1.0, 0.72, 1.0))
	add_mesh(body_grp, _cyl(0.24, 0.18, 0.18, 12), cream, Vector3(0.0, 0.04, 0.0))
	# Ropes + wicker bomber basket + goblin rider
	for sx in [-0.18, 0.18]:
		for sz in [-0.18, 0.18]:
			add_mesh(body_grp, _cyl(0.016, 0.016, 0.42, 6), rope, Vector3(sx, -0.22, sz))
	add_mesh(body_grp, _box(Vector3(0.46, 0.32, 0.46)), wicker, Vector3(0.0, -0.52, 0.0))
	add_mesh(body_grp, _sphere(0.18, 0.34, 10, 12), goblin, Vector3(0.0, -0.26, 0.04))


func _build_enemy_boar(body_grp: Node3D) -> void:
	var hide := make_toon_mat(Color(0.52, 0.28, 0.18), {"outline": true})
	var dark := make_toon_mat(Color(0.24, 0.14, 0.12), {"outline": true, "outline_width": 0.016})
	var tusk := make_toon_mat(Color(0.98, 0.94, 0.80), {"outline": true, "outline_width": 0.016})
	var iron := make_toon_mat(Color(0.50, 0.54, 0.62), {"outline": true, "outline_width": 0.016})
	var eye := make_toon_mat(Color(1.0, 0.26, 0.18), {"emission": Color(1.0, 0.22, 0.14), "emission_strength": 0.95})

	# Wide muscular barrel boar body + mohawk ridge + armored pauldrons
	add_mesh(body_grp, _sphere(0.46, 0.78, 12, 16), hide, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, Vector3(1.06, 0.92, 1.38))
	add_mesh(body_grp, _box(Vector3(0.14, 0.22, 0.84)), dark, Vector3(0.0, 0.82, -0.02))
	add_mesh(body_grp, _cyl(0.18, 0.22, 0.20, 12), dark, Vector3(0.0, 0.42, 0.64), Vector3(PI * 0.5, 0.0, 0.0))
	add_mesh(body_grp, _torus(0.08, 0.11, 12, 6), iron, Vector3(0.0, 0.34, 0.74), Vector3(0.3, 0.0, 0.0))
	# Huge curved ivory tusks + angry glowing red eyes
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.018, 0.082, 0.42, 10), tusk, Vector3(side * 0.22, 0.44, 0.68), Vector3(0.75, 0.0, -side * 0.32))
		add_mesh(body_grp, _sphere(0.058, -1.0, 8, 10), eye, Vector3(side * 0.20, 0.58, 0.50), Vector3.ZERO, Vector3.ONE, false)
		add_mesh(body_grp, _sphere(0.20, 0.24, 8, 12), iron, Vector3(side * 0.44, 0.54, 0.22))
		add_mesh(body_grp, _cyl(0.09, 0.10, 0.30, 8), dark, Vector3(side * 0.28, 0.15, 0.32))
		add_mesh(body_grp, _cyl(0.09, 0.10, 0.30, 8), dark, Vector3(side * 0.28, 0.15, -0.34))


func _build_enemy_boss_crab(body_grp: Node3D) -> void:
	var shell := make_toon_mat(Color(0.90, 0.16, 0.16), {"outline": true, "outline_width": 0.028})
	var dark_red := make_toon_mat(Color(0.64, 0.10, 0.14), {"outline": true, "outline_width": 0.022})
	var gold := make_toon_mat(Color(1.0, 0.80, 0.22), {"outline": true, "outline_width": 0.020})
	var cream := make_toon_mat(Color(0.98, 0.90, 0.72), {"outline": true, "outline_width": 0.018})
	var dark := make_toon_mat(Color(0.14, 0.08, 0.14))

	# Giant scarlet crab carapace + belly + dorsal spikes
	add_mesh(body_grp, _sphere(1.02, 1.32, 14, 22), shell, Vector3(0.0, 0.92, 0.0), Vector3.ZERO, Vector3(1.24, 0.86, 1.04))
	add_mesh(body_grp, _sphere(0.84, 0.72, 12, 18), cream, Vector3(0.0, 0.66, 0.24), Vector3.ZERO, Vector3(1.10, 0.78, 0.88))
	for i in range(5):
		var x_s: float = (float(i) - 2.0) * 0.42
		add_mesh(body_grp, _cyl(0.02, 0.14, 0.36, 8), gold, Vector3(x_s, 1.54 - absf(x_s) * 0.18, -0.10))
	# Grumpy stalk eyes
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.07, 0.08, 0.42, 10), shell, Vector3(side * 0.36, 1.54, 0.54), Vector3(0.22, 0.0, -side * 0.14))
		add_mesh(body_grp, _sphere(0.16, -1.0, 10, 12), gold, Vector3(side * 0.39, 1.76, 0.62))
		add_mesh(body_grp, _sphere(0.08, -1.0, 8, 10), dark, Vector3(side * 0.39, 1.76, 0.76), Vector3.ZERO, Vector3.ONE, false)
	# 6 chunky articulated crab legs
	for side in [-1.0, 1.0]:
		for k in range(3):
			var z_leg: float = (float(k) - 1.0) * 0.46
			add_mesh(body_grp, _cap(0.12, 0.72, 10), dark_red, Vector3(side * 1.18, 0.42, z_leg), Vector3(0.0, 0.0, side * 0.62))
	# Twin COLOSSAL scissor pincers (ClawL, ClawR for snappy animation!)
	for pair in [["ClawL", -1.0], ["ClawR", 1.0]]:
		var claw := Node3D.new()
		claw.name = pair[0]
		var side: float = pair[1]
		claw.position = Vector3(side * 1.08, 0.92, 0.56)
		add_mesh(claw, _cap(0.18, 0.56, 10), dark_red, Vector3(side * 0.14, 0.0, 0.24), Vector3(PI * 0.5, -side * 0.35, 0.0))
		add_mesh(claw, _sphere(0.42, 0.58, 12, 16), shell, Vector3(side * 0.24, 0.06, 0.68), Vector3.ZERO, Vector3(0.95, 0.85, 1.28))
		add_mesh(claw, _cyl(0.04, 0.18, 0.54, 8), gold, Vector3(side * 0.08, 0.14, 1.12), Vector3(PI * 0.46, side * 0.22, 0.0))
		add_mesh(claw, _cyl(0.04, 0.16, 0.48, 8), gold, Vector3(side * 0.34, -0.06, 1.08), Vector3(PI * 0.54, -side * 0.22, 0.0))
		body_grp.add_child(claw)


func _build_enemy_boss_frost(body_grp: Node3D) -> void:
	var fur := make_toon_mat(Color(0.88, 0.95, 1.0), {"outline": true, "outline_width": 0.028})
	var skin := make_toon_mat(Color(0.36, 0.60, 0.82), {"outline": true, "outline_width": 0.022})
	var ice := make_alpha_mat(Color(0.45, 0.92, 1.0, 0.82), Color(0.35, 0.88, 1.0), 0.72, false, false)
	var horn := make_toon_mat(Color(0.24, 0.34, 0.52), {"outline": true, "outline_width": 0.020})
	var eye := make_toon_mat(Color(0.38, 0.96, 1.0), {"emission": Color(0.32, 0.94, 1.0), "emission_strength": 1.6})
	var wood := make_toon_mat(Color(0.44, 0.32, 0.26), {"outline": true, "outline_width": 0.022})
	var rune := make_toon_mat(Color(0.36, 0.94, 1.0), {"emission": Color(0.28, 0.92, 1.0), "emission_strength": 1.55})

	# Colossal broad-shouldered frost yeti torso & limbs
	add_mesh(body_grp, _sphere(0.96, 1.65, 14, 20), fur, Vector3(0.0, 1.24, 0.0), Vector3.ZERO, Vector3(1.16, 1.0, 0.98))
	add_mesh(body_grp, _sphere(0.62, 0.96, 12, 16), skin, Vector3(0.0, 1.18, 0.42), Vector3.ZERO, Vector3(1.0, 0.95, 0.65))
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cap(0.28, 0.84, 12), fur, Vector3(side * 0.48, 0.42, 0.0))
		add_mesh(body_grp, _cap(0.28, 1.18, 12), fur, Vector3(side * 1.08, 1.24, 0.14), Vector3(-0.28, 0.0, -side * 0.24))
		add_mesh(body_grp, _sphere(0.30, -1.0, 10, 12), skin, Vector3(side * 1.18, 0.72, 0.34))
		# Translucent shoulder ice crystals
		add_mesh(body_grp, _cyl(0.02, 0.22, 0.68, 6), ice, Vector3(side * 0.92, 1.98, -0.04), Vector3(-0.15, 0.0, -side * 0.42), Vector3.ONE, false)
	# Fierce yeti head + thick curving horns + glowing cyan eyes
	add_mesh(body_grp, _sphere(0.54, 0.92, 12, 18), fur, Vector3(0.0, 2.08, 0.18))
	add_mesh(body_grp, _sphere(0.38, 0.56, 10, 14), skin, Vector3(0.0, 2.02, 0.44))
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.03, 0.14, 0.56, 10), horn, Vector3(side * 0.42, 2.44, 0.12), Vector3(-0.2, 0.0, -side * 0.65))
		add_mesh(body_grp, _sphere(0.095, -1.0, 8, 10), eye, Vector3(side * 0.18, 2.10, 0.72), Vector3.ZERO, Vector3.ONE, false)
	# Enormous Frost Rune Keg hoisted on right shoulder!
	var keg := Node3D.new()
	keg.name = "RuneKeg"
	keg.position = Vector3(1.12, 2.12, 0.06)
	keg.rotation = Vector3(0.24, 0.0, -0.45)
	add_mesh(keg, _cyl(0.42, 0.42, 0.92, 14), wood)
	add_mesh(keg, _torus(0.39, 0.47, 18, 8), rune, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(keg, _torus(0.39, 0.47, 18, 8), rune, Vector3(0.0, -0.24, 0.0), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(keg, _octa(0.22), ice, Vector3(0.0, 0.54, 0.0), Vector3.ZERO, Vector3.ONE, false)
	body_grp.add_child(keg)


func _build_enemy_boss_paladin(body_grp: Node3D) -> void:
	var gold := make_toon_mat(Color(0.98, 0.80, 0.22), {"outline": true, "outline_width": 0.028, "rim_strength": 0.62})
	var ivory := make_toon_mat(Color(0.98, 0.96, 0.90), {"outline": true, "outline_width": 0.022})
	var crimson := make_toon_mat(Color(0.90, 0.16, 0.24), {"outline": true, "outline_width": 0.020})
	var radiant := make_toon_mat(Color(1.0, 0.94, 0.46), {"emission": Color(1.0, 0.86, 0.28), "emission_strength": 1.45})
	var dark := make_toon_mat(Color(0.18, 0.12, 0.22))

	# Towering radiant celestial knight armor + ivory cloak
	add_mesh(body_grp, _box(Vector3(1.10, 1.18, 0.78)), gold, Vector3(0.0, 1.32, 0.0))
	add_mesh(body_grp, _box(Vector3(0.68, 1.12, 0.84)), ivory, Vector3(0.0, 1.24, 0.02))
	add_mesh(body_grp, _box(Vector3(0.96, 1.38, 0.14)), crimson, Vector3(0.0, 1.08, -0.48), Vector3(0.14, 0.0, 0.0))
	for side in [-1.0, 1.0]:
		add_mesh(body_grp, _cyl(0.22, 0.24, 0.74, 12), gold, Vector3(side * 0.32, 0.37, 0.0))
		add_mesh(body_grp, _sphere(0.34, -1.0, 10, 14), gold, Vector3(side * 0.76, 1.76, 0.0))
	# Great paladin helm + crimson plume + floating celestial halo
	add_mesh(body_grp, _cyl(0.42, 0.46, 0.74, 16), gold, Vector3(0.0, 2.26, 0.02))
	add_mesh(body_grp, _box(Vector3(0.56, 0.14, 0.12)), dark, Vector3(0.0, 2.28, 0.42), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(body_grp, _box(Vector3(0.42, 0.07, 0.14)), radiant, Vector3(0.0, 2.28, 0.44), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(body_grp, _sphere(0.26, 0.46, 10, 12), crimson, Vector3(0.0, 2.78, -0.06), Vector3(-0.32, 0.0, 0.0), Vector3(0.62, 1.1, 1.45))
	var halo := add_mesh(body_grp, _torus(0.52, 0.62, 24, 8), radiant, Vector3(0.0, 2.52, -0.36), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	halo.name = "Halo"

	# Grand sweeping golden-light feathered wings (WingL, WingR)
	for pair in [["WingL", -1.0], ["WingR", 1.0]]:
		var wing := Node3D.new()
		wing.name = pair[0]
		var side: float = pair[1]
		wing.position = Vector3(side * 0.56, 1.66, -0.38)
		add_mesh(wing, _box(Vector3(1.15, 0.32, 0.09)), radiant, Vector3(side * 0.58, 0.42, -0.10), Vector3(0.0, -side * 0.25, side * 0.38), Vector3.ONE, false)
		add_mesh(wing, _box(Vector3(1.02, 0.26, 0.08)), ivory, Vector3(side * 0.50, 0.08, -0.12), Vector3(0.0, -side * 0.22, side * 0.18))
		add_mesh(wing, _box(Vector3(0.84, 0.22, 0.08)), gold, Vector3(side * 0.42, -0.22, -0.12), Vector3(0.0, -side * 0.18, -side * 0.06))
		body_grp.add_child(wing)

	# Sunburst tower shield (left) + colossal radiant sun-greatsword (right)
	add_mesh(body_grp, _box(Vector3(0.20, 1.48, 0.96)), gold, Vector3(-0.92, 1.24, 0.42), Vector3(0.0, 0.35, 0.0))
	_add_star_mesh(body_grp, radiant, Vector3(-1.04, 1.26, 0.46), 0.28)
	add_mesh(body_grp, _box(Vector3(0.16, 1.75, 0.32)), radiant, Vector3(0.94, 1.88, 0.48), Vector3(0.32, 0.0, 0.0), Vector3.ONE, false)
	add_mesh(body_grp, _box(Vector3(0.54, 0.14, 0.18)), gold, Vector3(0.94, 1.08, 0.22))


func animate_enemy(node: Node3D, e: Dictionary, dt: float, t: float) -> void:
	if node == null:
		return
	var body_grp: Node3D = node.get_node_or_null("BodyGroup")
	if body_grp == null:
		return

	var kind: String = str(e.get("kind", e.get("type", node.get_meta("kind", "grunt"))))
	var seed_off: float = float(e.get("id", 0)) * 0.93

	# Facing rotation
	var fx: float = float(e.get("fx", e.get("vx", 0.0)))
	var fz: float = float(e.get("fz", e.get("vz", 1.0)))
	if e.has("angle"):
		body_grp.rotation.y = lerp_angle(body_grp.rotation.y, float(e["angle"]), clampf(dt * 12.0, 0.0, 1.0))
	elif absf(fx) + absf(fz) > 0.01:
		body_grp.rotation.y = lerp_angle(body_grp.rotation.y, atan2(fx, fz), clampf(dt * 12.0, 0.0, 1.0))

	var is_stunned: bool = float(e.get("stun_t", e.get("stun", 0.0))) > 0.0 or bool(e.get("stunned", false))
	var is_slowed: bool = float(e.get("slow_t", e.get("slow", 0.0))) > 0.0 or bool(e.get("slowed", false))
	var is_acid: bool = float(e.get("acid_t", e.get("poison_t", 0.0))) > 0.0 or bool(e.get("acid", false))
	var is_vuln: bool = float(e.get("vuln_t", e.get("vulnerable_t", 0.0))) > 0.0 or bool(e.get("vuln", e.get("vulnerable", false)))
	var hit_t: float = clampf(float(e.get("hit_t", e.get("flash_t", 0.0))), 0.0, 1.0)

	var anim_spd: float = 0.0 if is_stunned else (0.55 if is_slowed else 1.0)
	var walk_t: float = t * (9.5 if kind == "boar" else (4.8 if _is_boss_kind(kind) else 7.8)) * anim_spd + seed_off

	if kind == "balloon":
		body_grp.position.y = 2.0 + sin(t * 2.8 + seed_off) * 0.22
		body_grp.rotation.z = sin(t * 2.0 + seed_off) * 0.09
	else:
		body_grp.position.y = absf(sin(walk_t)) * (0.14 if kind == "boar" else 0.10) * anim_spd
		body_grp.rotation.z = sin(walk_t) * (0.06 if _is_boss_kind(kind) else 0.10) * anim_spd

	# Hit squash feedback
	var h_sq: float = hit_t * 0.18
	body_grp.scale = Vector3(1.0 + h_sq, 1.0 - h_sq * 0.85, 1.0 + h_sq)

	# Boss special animations
	if kind == "boss":
		var claw_l: Node3D = body_grp.get_node_or_null("ClawL")
		var claw_r: Node3D = body_grp.get_node_or_null("ClawR")
		var snap: float = sin(t * 5.2 + seed_off) * 0.28 * anim_spd
		if claw_l != null:
			claw_l.rotation.y = snap
			claw_l.rotation.x = absf(snap) * 0.45
		if claw_r != null:
			claw_r.rotation.y = -snap
			claw_r.rotation.x = absf(snap) * 0.45
	elif kind == "boss_paladin":
		var wing_l: Node3D = body_grp.get_node_or_null("WingL")
		var wing_r: Node3D = body_grp.get_node_or_null("WingR")
		var flap: float = sin(t * 4.2 + seed_off) * 0.34
		if wing_l != null:
			wing_l.rotation.y = 0.22 + flap
		if wing_r != null:
			wing_r.rotation.y = -0.22 - flap
		var halo: Node3D = body_grp.get_node_or_null("Halo")
		if halo != null:
			halo.rotation.z = t * 1.4

	# HP Bar
	var hp_bar: Node3D = node.get_node_or_null("HpBar")
	if hp_bar != null:
		hp_bar.rotation.y = -node.rotation.y
		var hp: float = float(e.get("hp", 100.0))
		var max_hp: float = maxf(float(e.get("max_hp", 100.0)), 1.0)
		var r: float = clampf(hp / max_hp, 0.0, 1.0)
		var hp_col := Color(0.42, 0.94, 0.50) if r > 0.55 else (Color(1.0, 0.76, 0.22) if r > 0.25 else Color(0.98, 0.24, 0.24))
		update_bar(hp_bar, r, hp_col)

	# Stun stars + status rings
	var stun_grp: Node3D = node.get_node_or_null("StunGroup")
	if stun_grp != null:
		stun_grp.visible = is_stunned
		if is_stunned:
			stun_grp.rotation.y = t * 5.2
			var base_y: float = float(stun_grp.get_meta("base_y", stun_grp.position.y))
			stun_grp.position.y = base_y + sin(t * 7.5) * 0.06

	var slow_ring: Node3D = node.get_node_or_null("SlowRing")
	if slow_ring != null:
		slow_ring.visible = is_slowed
		if is_slowed:
			slow_ring.rotation.y = t * 1.6

	var acid_ring: Node3D = node.get_node_or_null("AcidRing")
	if acid_ring != null:
		acid_ring.visible = is_acid
		if is_acid:
			var ap: float = 0.95 + sin(t * 8.0) * 0.07
			acid_ring.scale = Vector3(ap, 1.0, ap)

	var vuln_ring: Node3D = node.get_node_or_null("VulnRing")
	if vuln_ring != null:
		vuln_ring.visible = is_vuln
		if is_vuln:
			var vp: float = 0.92 + sin(t * 11.0) * 0.10
			vuln_ring.scale = Vector3(vp, 1.0, vp)

	# Boss Co-op Shield Dome
	var dome: Node3D = node.get_node_or_null("CoopShieldDome")
	if dome != null:
		var shield: float = float(e.get("shield", e.get("coop_shield", 0.0)))
		var shield_max: float = maxf(float(e.get("shield_max", e.get("max_shield", 100.0))), 1.0)
		var active: bool = shield > 0.01 or bool(e.get("shield_active", false))
		dome.visible = active
		if active:
			var ring_a: Node3D = dome.get_node_or_null("ShieldRingA")
			var ring_b: Node3D = dome.get_node_or_null("ShieldRingB")
			if ring_a != null:
				ring_a.rotation.y = t * 1.8
				ring_a.rotation.x = 0.42 + sin(t * 1.4) * 0.18
			if ring_b != null:
				ring_b.rotation.y = -t * 2.2
				ring_b.rotation.z = -0.28 + cos(t * 1.6) * 0.22
			var sbar: Node3D = dome.get_node_or_null("ShieldBar")
			if sbar != null:
				sbar.rotation.y = -node.rotation.y
				var sr: float = clampf(shield / shield_max, 0.0, 1.0) if shield > 0.0 else 1.0
				update_bar(sbar, sr, Color(0.32, 0.94, 1.0))
			var stag: Label3D = dome.get_node_or_null("ShieldTag")
			if stag != null and e.has("shield_text"):
				stag.text = str(e["shield_text"])
