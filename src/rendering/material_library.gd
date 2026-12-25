class_name MaterialLibrary
extends RefCounted
## Static material, primitive mesh, 3D bar, label, and visual helper library.
## Provides cached Nintendo Toybox cel-shaded materials and chunky geometry
## builders shared across heroes, critters, enemies, items, and world props.

const TOON_SHADER_PATH: String = "res://src/rendering/shaders/nintendo_toon.gdshader"
const OUTLINE_SHADER_PATH: String = "res://src/rendering/shaders/ink_outline.gdshader"

static var _toon_shader: Shader = null
static var _outline_shader: Shader = null
static var _mat_cache: Dictionary = {}
static var _outline_cache: Dictionary = {}
static var _octa_cache: Dictionary = {}


# === SHADER LOADING & CACHING ===

static func _get_toon_shader() -> Shader:
	if _toon_shader == null:
		_toon_shader = load(TOON_SHADER_PATH) as Shader
	return _toon_shader


static func _get_outline_shader() -> Shader:
	if _outline_shader == null:
		_outline_shader = load(OUTLINE_SHADER_PATH) as Shader
	return _outline_shader


static func _get_outline_mat(outline_col: Color, outline_width: float) -> ShaderMaterial:
	var key: String = "%s_%.4f" % [outline_col.to_html(true), outline_width]
	if _outline_cache.has(key):
		return _outline_cache[key] as ShaderMaterial
	var om: ShaderMaterial = ShaderMaterial.new()
	om.shader = _get_outline_shader()
	om.set_shader_parameter("outline_color", outline_col)
	# Keep ink outlines razor-thin at 1080p/2K so distant 2.5D silhouettes never blur!
	om.set_shader_parameter("outline_width", outline_width * 0.48)
	_outline_cache[key] = om
	return om


# === MATERIAL FACTORIES ===

static func make_toon_mat(albedo: Color, opts: Dictionary = {}) -> ShaderMaterial:
	var secondary: Color = opts.get("secondary", albedo.darkened(0.14)) as Color
	var shadow_tint: Color = opts.get("shadow_tint", Color(0.32, 0.26, 0.52, 1.0)) as Color
	var sss_color: Color = opts.get("sss_color", Color(1.0, 0.58, 0.46, 1.0)) as Color
	var sss_strength: float = float(opts.get("sss_strength", 0.22))
	var rim_color: Color = opts.get("rim_color", Color(1.0, 0.96, 0.88, 1.0)) as Color
	var rim_strength: float = float(opts.get("rim_strength", 0.30))
	var rim_power: float = float(opts.get("rim_power", 3.4))
	var specular_strength: float = float(opts.get("specular_strength", 0.22))
	var specular_shininess: float = float(opts.get("specular_shininess", 42.0))
	var emission: Color = opts.get("emission", Color(0.0, 0.0, 0.0, 1.0)) as Color
	var emission_strength: float = float(opts.get("emission_strength", 0.0))
	var pattern_mode: int = int(opts.get("pattern_mode", 0))
	var pattern_scale: float = float(opts.get("pattern_scale", 0.5))
	var flow_speed: float = float(opts.get("flow_speed", 0.0))
	var use_outline: bool = bool(opts.get("outline", false))
	var outline_width: float = float(opts.get("outline_width", 0.015))
	var outline_col: Color = opts.get("outline_color", Color(0.14, 0.08, 0.20, 1.0)) as Color
	var unique: bool = bool(opts.get("unique", false))

	var cache_key: String = ""
	if not unique:
		cache_key = "%s|%s|%s|%s|%.2f|%s|%.2f|%.2f|%.2f|%.1f|%s|%.2f|%d|%.2f|%.2f|%d|%s|%.3f" % [
			albedo.to_html(true),
			secondary.to_html(true),
			shadow_tint.to_html(true),
			sss_color.to_html(true),
			sss_strength,
			rim_color.to_html(true),
			rim_strength,
			rim_power,
			specular_strength,
			specular_shininess,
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
			return _mat_cache[cache_key] as ShaderMaterial

	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = _get_toon_shader()
	mat.set_shader_parameter("albedo_color", albedo)
	mat.set_shader_parameter("secondary_color", secondary)
	mat.set_shader_parameter("shadow_tint", shadow_tint)
	mat.set_shader_parameter("sss_color", sss_color)
	mat.set_shader_parameter("sss_strength", sss_strength)
	mat.set_shader_parameter("rim_color", rim_color)
	mat.set_shader_parameter("rim_strength", rim_strength)
	mat.set_shader_parameter("rim_power", rim_power)
	mat.set_shader_parameter("specular_strength", specular_strength)
	mat.set_shader_parameter("specular_shininess", specular_shininess)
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


static func make_alpha_mat(
	albedo: Color,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	unshaded: bool = false,
	cull_disabled: bool = false,
	no_depth_test: bool = false
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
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


# === MESH ATTACHMENT & WORLD UI HELPERS ===

static func add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	cast_shadow: bool = true
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if cast_shadow
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	parent.add_child(mi)
	return mi


static func make_label3d(
	text: String,
	color: Color = Color(1.0, 0.96, 0.86),
	outline_col: Color = Color(0.14, 0.08, 0.20),
	pixel_size: float = 0.0085
) -> Label3D:
	var lbl: Label3D = Label3D.new()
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


static func make_3d_bar(
	width: float = 1.15,
	height: float = 0.14,
	fill_col: Color = Color(0.50, 0.93, 0.60)
) -> Node3D:
	var bar: Node3D = Node3D.new()
	bar.rotation.x = -0.68

	var border_mat: StandardMaterial3D = StandardMaterial3D.new()
	border_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	border_mat.albedo_color = Color(0.14, 0.08, 0.22, 0.95)
	border_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	border_mat.no_depth_test = true
	border_mat.render_priority = 8

	var bg_mat: StandardMaterial3D = StandardMaterial3D.new()
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bg_mat.albedo_color = Color(0.22, 0.16, 0.30, 0.92)
	bg_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bg_mat.no_depth_test = true
	bg_mat.render_priority = 9

	var fill_mat: StandardMaterial3D = StandardMaterial3D.new()
	fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fill_mat.albedo_color = fill_col
	fill_mat.no_depth_test = true
	fill_mat.render_priority = 10

	add_mesh(bar, box(Vector3(width + 0.09, height + 0.08, 0.024)), border_mat, Vector3(0.0, 0.0, -0.012), Vector3.ZERO, Vector3.ONE, false)
	add_mesh(bar, box(Vector3(width, height, 0.028)), bg_mat, Vector3(0.0, 0.0, -0.004), Vector3.ZERO, Vector3.ONE, false)
	var fill_mesh: MeshInstance3D = add_mesh(bar, box(Vector3(width, height * 0.84, 0.036)), fill_mat, Vector3(0.0, 0.0, 0.006), Vector3.ZERO, Vector3.ONE, false)
	fill_mesh.name = "FillMesh"

	bar.set_meta("fill_mesh", fill_mesh)
	bar.set_meta("width", width)
	return bar


static func update_bar(bar: Node3D, ratio: float, col: Variant = null) -> void:
	if bar == null or not bar.has_meta("fill_mesh"):
		return
	var fill_mesh: MeshInstance3D = bar.get_meta("fill_mesh") as MeshInstance3D
	if fill_mesh == null:
		return
	var width: float = float(bar.get_meta("width", 1.15))
	var r: float = clampf(ratio, 0.0, 1.0)
	fill_mesh.visible = r > 0.005
	fill_mesh.scale.x = maxf(r, 0.001)
	fill_mesh.position.x = -width * 0.5 * (1.0 - r)
	if col is Color and fill_mesh.material_override is StandardMaterial3D:
		(fill_mesh.material_override as StandardMaterial3D).albedo_color = col as Color


# === SHARED DECORATIVE PRIMITIVES ===

static func make_ground_ring(
	radius: float,
	thickness: float,
	col: Color,
	emission_energy: float = 0.65
) -> Node3D:
	var g: Node3D = Node3D.new()
	var mat: StandardMaterial3D = make_alpha_mat(col, Color(col.r, col.g, col.b, 1.0), emission_energy, true, true)
	mat.render_priority = 2
	add_mesh(
		g,
		torus(maxf(radius - thickness, 0.05), radius, 26, 8),
		mat,
		Vector3(0.0, 0.04, 0.0),
		Vector3.ZERO,
		Vector3(1.0, 0.16, 1.0),
		false
	)
	return g


static func add_star_mesh(
	parent: Node3D,
	mat: Material,
	pos: Vector3,
	radius: float = 0.085
) -> Node3D:
	var s: Node3D = Node3D.new()
	s.position = pos
	add_mesh(s, octa(radius), mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.15, 0.42), false)
	add_mesh(s, octa(radius * 0.85), mat, Vector3.ZERO, Vector3(0.0, 0.0, PI * 0.25), Vector3(1.0, 1.0, 0.40), false)
	parent.add_child(s)
	return s


static func add_contact_shadow(parent: Node3D, radius: float = 0.56) -> MeshInstance3D:
	var outer_mat: StandardMaterial3D = make_alpha_mat(Color(0.16, 0.09, 0.26, 0.28), Color.BLACK, 0.0, true, false)
	outer_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	outer_mat.render_priority = 0
	var disc: MeshInstance3D = add_mesh(
		parent,
		cyl(radius, radius, 0.006, 24),
		outer_mat,
		Vector3(0.0, 0.015, 0.0),
		Vector3.ZERO,
		Vector3.ONE,
		false
	)
	disc.name = "ContactShadow"

	var inner_mat: StandardMaterial3D = make_alpha_mat(Color(0.11, 0.06, 0.20, 0.28), Color.BLACK, 0.0, true, false)
	inner_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	inner_mat.render_priority = 1
	add_mesh(
		disc,
		cyl(radius * 0.68, radius * 0.68, 0.006, 20),
		inner_mat,
		Vector3(0.0, 0.002, 0.0),
		Vector3.ZERO,
		Vector3.ONE,
		false
	)
	return disc


static func add_cute_eyes(
	head: Node3D,
	z_off: float,
	y_off: float,
	x_sep: float,
	eye_r: float = 0.048,
	blush_col: Color = Color(0.98, 0.56, 0.64),
	show_brows: bool = true
) -> void:
	# Nintendo Double-Catchlight Glossy Eyes (dark espresso-indigo iris + dual catchlights + rosy blushes)
	var eye_mat: ShaderMaterial = make_toon_mat(Color(0.09, 0.06, 0.16), {
		"sss_strength": 0.08,
		"rim_strength": 0.16,
		"specular_strength": 0.72,
		"specular_shininess": 64.0,
	})
	var shine_mat: ShaderMaterial = make_toon_mat(Color(1.0, 1.0, 1.0), {
		"emission": Color(1.0, 1.0, 1.0),
		"emission_strength": 0.95,
		"rim_strength": 0.0,
		"sss_strength": 0.0,
		"specular_strength": 0.0,
	})
	var blush_mat: ShaderMaterial = make_toon_mat(blush_col, {
		"sss_strength": 0.34,
		"rim_strength": 0.10,
		"specular_strength": 0.08,
	})
	var brow_mat: ShaderMaterial = make_toon_mat(Color(0.22, 0.14, 0.22), {
		"sss_strength": 0.16,
		"rim_strength": 0.14,
		"specular_strength": 0.12,
	})
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		var cx: float = side * x_sep
		# Glossy dark espresso-indigo iris sphere
		add_mesh(head, sphere(eye_r, eye_r * 2.2, 10, 14), eye_mat, Vector3(cx, y_off, z_off), Vector3.ZERO, Vector3(0.96, 1.12, 0.68), false)
		# Large bright white upper-left catchlight
		add_mesh(
			head,
			sphere(eye_r * 0.36, -1.0, 8, 10),
			shine_mat,
			Vector3(cx + eye_r * 0.28, y_off + eye_r * 0.36, z_off + eye_r * 0.56),
			Vector3.ZERO,
			Vector3(1.0, 1.08, 0.72),
			false
		)
		# Tiny secondary lower-right catchlight
		add_mesh(
			head,
			sphere(eye_r * 0.18, -1.0, 6, 8),
			shine_mat,
			Vector3(cx - eye_r * 0.26, y_off - eye_r * 0.30, z_off + eye_r * 0.54),
			Vector3.ZERO,
			Vector3(1.0, 1.0, 0.72),
			false
		)
		# Soft rosy oval cheek blush
		add_mesh(
			head,
			sphere(eye_r * 0.94, eye_r * 1.16, 8, 12),
			blush_mat,
			Vector3(side * (x_sep + eye_r * 1.35), y_off - eye_r * 1.15, z_off - eye_r * 0.45),
			Vector3.ZERO,
			Vector3(1.20, 0.62, 0.44),
			false
		)
		# Subtle cute curved eyebrow arch
		if show_brows:
			add_mesh(
				head,
				cap(eye_r * 0.18, eye_r * 1.12, 8),
				brow_mat,
				Vector3(cx, y_off + eye_r * 1.56, z_off - eye_r * 0.08),
				Vector3(0.0, -side * 0.18, PI * 0.5 - side * 0.22),
				Vector3(1.0, 1.0, 0.65),
				false
			)


# === PRIMITIVE MESH FACTORIES ===

static func box(size: Vector3) -> BoxMesh:
	var m: BoxMesh = BoxMesh.new()
	m.size = size
	return m


static func sphere(radius: float, height: float = -1.0, rings: int = 14, radial: int = 20) -> SphereMesh:
	var m: SphereMesh = SphereMesh.new()
	m.radius = radius
	m.height = height if height > 0.0 else radius * 2.0
	m.rings = rings
	m.radial_segments = radial
	return m


static func cyl(top_r: float, bot_r: float, height: float, radial: int = 14) -> CylinderMesh:
	var m: CylinderMesh = CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = height
	m.radial_segments = radial
	return m


static func cap(radius: float, height: float, radial: int = 14) -> CapsuleMesh:
	var m: CapsuleMesh = CapsuleMesh.new()
	m.radius = radius
	m.height = maxf(height, radius * 2.02)
	m.radial_segments = radial
	return m


static func torus(inner_r: float, outer_r: float, rings: int = 20, ring_seg: int = 10) -> TorusMesh:
	var m: TorusMesh = TorusMesh.new()
	m.inner_radius = minf(inner_r, outer_r - 0.005)
	m.outer_radius = outer_r
	m.rings = rings
	m.ring_segments = ring_seg
	return m


static func prism(size: Vector3) -> PrismMesh:
	var m: PrismMesh = PrismMesh.new()
	m.size = size
	return m


static func octa(radius: float) -> ArrayMesh:
	var key: String = "%.3f" % radius
	if _octa_cache.has(key):
		return _octa_cache[key] as ArrayMesh
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top: Vector3 = Vector3(0.0, radius, 0.0)
	var bot: Vector3 = Vector3(0.0, -radius, 0.0)
	var rgt: Vector3 = Vector3(radius, 0.0, 0.0)
	var lft: Vector3 = Vector3(-radius, 0.0, 0.0)
	var fwd: Vector3 = Vector3(0.0, 0.0, radius)
	var bck: Vector3 = Vector3(0.0, 0.0, -radius)
	var tris: Array[Array] = [
		[top, rgt, fwd],
		[top, fwd, lft],
		[top, lft, bck],
		[top, bck, rgt],
		[bot, fwd, rgt],
		[bot, lft, fwd],
		[bot, bck, lft],
		[bot, rgt, bck],
	]
	for tri: Array in tris:
		var a: Vector3 = tri[0] as Vector3
		var b: Vector3 = tri[1] as Vector3
		var c: Vector3 = tri[2] as Vector3
		var center: Vector3 = (a + b + c) / 3.0
		var n: Vector3 = (c - a).cross(b - a).normalized()
		if n.dot(center) < 0.0:
			var tmp: Vector3 = b
			b = c
			c = tmp
			n = -n
		st.set_normal(n)
		st.add_vertex(a)
		st.set_normal(n)
		st.add_vertex(b)
		st.set_normal(n)
		st.add_vertex(c)
	var mesh: ArrayMesh = st.commit()
	_octa_cache[key] = mesh
	return mesh
