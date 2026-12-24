class_name StageTerrain
extends RefCounted

## OverRushed — Stage Terrain, Biome Islands, Viaduct Roads, Pads & Dynamic Bridges (Godot 4.4)
## Provides the shared Nintendo Toybox palette, toon/FX material builders, primitive mesh helpers,
## geometry utilities, and static builders for chasms, islands, outer scenery, roads, pads, and bridges.

# === MARIO PARTY / NINTENDO TOYBOX PALETTE (Value-Balanced for Crystal Clarity) ===
const COL_INK: Color = Color(0.14, 0.08, 0.20)
const COL_GRASS_LIGHT: Color = Color(0.32, 0.72, 0.29)
const COL_GRASS_A: Color = COL_GRASS_LIGHT
const COL_GRASS_MID: Color = Color(0.22, 0.58, 0.23)
const COL_GRASS_DARK: Color = Color(0.14, 0.42, 0.18)
const COL_DIRT_ROAD: Color = Color(0.76, 0.54, 0.32)
const COL_DIRT_ROAD_ALT: Color = Color(0.66, 0.44, 0.25)
const COL_DIRT_EDGE: Color = Color(0.54, 0.34, 0.18)
const COL_WOOD_LIGHT: Color = Color(0.78, 0.52, 0.26)
const COL_WOOD_MID: Color = Color(0.66, 0.41, 0.20)
const COL_WOOD_DARK: Color = Color(0.45, 0.25, 0.12)
const COL_STONE_LIGHT: Color = Color(0.76, 0.78, 0.84)
const COL_STONE_MID: Color = Color(0.50, 0.54, 0.64)
const COL_STONE_DARK: Color = Color(0.28, 0.31, 0.40)
const COL_WATER_DEEP: Color = Color(0.05, 0.32, 0.58)
const COL_WATER_TOP: Color = Color(0.09, 0.50, 0.78)
const COL_WATER_FOAM: Color = Color(0.38, 0.80, 0.96)
const COL_LAVA_BED: Color = Color(0.15, 0.04, 0.06)
const COL_LAVA_CRUST: Color = Color(0.19, 0.07, 0.11)
const COL_LAVA_ROCK: Color = COL_LAVA_CRUST
const COL_LAVA_VEIN: Color = Color(0.96, 0.32, 0.08)
const COL_LAVA_BRIGHT: Color = Color(1.00, 0.72, 0.05)
const COL_ICE_LIGHT: Color = Color(0.76, 0.95, 1.00)
const COL_FROST_A: Color = COL_ICE_LIGHT
const COL_ICE_MID: Color = Color(0.52, 0.84, 0.96)
const COL_CANYON_LIGHT: Color = Color(0.91, 0.55, 0.33)
const COL_CANYON: Color = COL_CANYON_LIGHT
const COL_CANYON_MID: Color = Color(0.78, 0.39, 0.22)
const COL_CANYON_DARK: Color = Color(0.49, 0.21, 0.13)
const COL_GOLD: Color = Color(1.00, 0.82, 0.36)
const COL_GOLD_EMIT: Color = Color(1.00, 0.72, 0.02)
const COL_PINK: Color = Color(0.98, 0.72, 0.82)
const COL_PURPLE: Color = Color(0.62, 0.31, 0.87)
const COL_CYAN: Color = Color(0.30, 0.79, 0.94)
const COL_CRIMSON: Color = Color(0.90, 0.22, 0.27)


# === MATERIAL, MESH & LABEL HELPERS ===
static func _toon(col: Color, opts: Dictionary = {}) -> ShaderMaterial:
	return ModelFactory.make_toon_mat(col, opts)


static func _make_fx_mat(
	col: Color,
	unshaded: bool = true,
	double_sided: bool = true,
	depth_write: bool = false,
	emit_energy: float = 0.0
) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	if col.a < 0.999:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
		mat.roughness = 0.72
	if double_sided:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if not depth_write:
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if emit_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = Color(col.r, col.g, col.b)
		mat.emission_energy_multiplier = emit_energy
	return mat


static func _add_mesh(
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


static func _box(w: float, h: float, d: float) -> BoxMesh:
	var m: BoxMesh = BoxMesh.new()
	m.size = Vector3(w, h, d)
	return m


static func _cyl(top_r: float, bot_r: float, h: float, segs: int = 12) -> CylinderMesh:
	var m: CylinderMesh = CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = segs
	m.rings = 1
	return m


static func _cone(r: float, h: float, segs: int = 8) -> CylinderMesh:
	return _cyl(0.0, r, h, segs)


static func _sphere(r: float, segs: int = 14, rings: int = 10) -> SphereMesh:
	var m: SphereMesh = SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = segs
	m.rings = rings
	return m


static func _capsule(r: float, mid_h: float, segs: int = 10) -> CapsuleMesh:
	var m: CapsuleMesh = CapsuleMesh.new()
	m.radius = r
	m.height = maxf(r * 2.0 + 0.02, mid_h + r * 2.0)
	m.radial_segments = segs
	m.rings = 4
	return m


static func _torus(inner_r: float, outer_r: float, rings: int = 18, ring_segs: int = 8) -> TorusMesh:
	var m: TorusMesh = TorusMesh.new()
	m.inner_radius = maxf(0.01, inner_r)
	m.outer_radius = maxf(inner_r + 0.02, outer_r)
	m.rings = rings
	m.ring_segments = ring_segs
	return m


static func _octa(r: float) -> SphereMesh:
	var m: SphereMesh = SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 4
	m.rings = 1
	return m


static func _make_ground_ring(
	parent: Node3D,
	inner_r: float,
	outer_r: float,
	col: Color,
	y_pos: float
) -> Dictionary:
	var mat: StandardMaterial3D = _make_fx_mat(col, true, true, false, 0.0)
	var mi: MeshInstance3D = _add_mesh(
		parent,
		_torus(inner_r, outer_r, 28, 6),
		mat,
		Vector3(0.0, y_pos, 0.0),
		Vector3.ZERO,
		Vector3(1.0, 0.12, 1.0),
		false
	)
	return { "node": mi, "mat": mat }


static func _make_label(
	text: String,
	y_pos: float,
	color: Color = Color(1.0, 0.96, 0.88),
	font_size: int = 54
) -> Label3D:
	var lbl: Label3D = Label3D.new()
	lbl.text = text
	lbl.position = Vector3(0.0, y_pos, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.pixel_size = 0.0058
	lbl.font_size = font_size
	lbl.outline_size = 16
	lbl.modulate = color
	lbl.outline_modulate = COL_INK
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.visible = false
	lbl.set_meta("_last_lbl", text)
	return lbl


static func _resolve_biome(stage: Dictionary) -> String:
	var theme: String = str(stage.get("theme", "")).to_lower()
	if theme.contains("onsen") or theme.contains("autumn") or theme.contains("maple") or theme.contains("frost"):
		return "onsen"
	if theme.contains("windmill") or theme.contains("plateau") or theme.contains("canyon"):
		return "windmill"
	if theme.contains("meadow") or theme.contains("oak") or theme.contains("village_meadow"):
		return "meadow"
	var chasm_type: String = str(get_any(stage, ["chasm_type", "chasmType"], "water")).to_lower()
	if chasm_type == "lava":
		return "onsen"
	if chasm_type == "canyon":
		return "windmill"
	return "meadow"


# === SHARED GEOMETRY & LOOKUP UTILITIES ===
static func get_any(dict: Dictionary, keys: Array, default_val: Variant) -> Variant:
	for k in keys:
		if dict.has(k):
			return dict[k]
	return default_val


static func pt_xz(v: Variant) -> Vector2:
	if v is Vector2:
		return v
	if v is Vector3:
		return Vector2((v as Vector3).x, (v as Vector3).z)
	if v is Dictionary:
		var d: Dictionary = v
		if d.has("pos"):
			return pt_xz(d["pos"])
		var x: float = float(d.get("x", 0.0))
		var z: float = float(d.get("z", d.get("y", 0.0)))
		return Vector2(x, z)
	return Vector2.ZERO


static func rect_bounds(r: Variant) -> Array[float]:
	var out: Array[float] = [0.0, 0.0, 1.0, 1.0]
	if r is Rect2:
		var rc: Rect2 = r
		out = [rc.position.x, rc.position.y, rc.position.x + rc.size.x, rc.position.y + rc.size.y]
		return out
	if r is Dictionary:
		var d: Dictionary = r
		if d.has("min_x"):
			out = [
				float(d.get("min_x", 0.0)),
				float(d.get("min_z", 0.0)),
				float(d.get("max_x", 1.0)),
				float(d.get("max_z", 1.0)),
			]
			return out
		out = [
			float(d.get("x1", 0.0)),
			float(d.get("z1", 0.0)),
			float(d.get("x2", 1.0)),
			float(d.get("z2", 1.0)),
		]
		return out
	return out


static func point_in_any_rect(pt: Vector2, rects: Array, margin: float = 0.0) -> bool:
	for r in rects:
		var b: Array[float] = rect_bounds(r)
		if pt.x >= b[0] - margin and pt.x <= b[2] + margin and pt.y >= b[1] - margin and pt.y <= b[3] + margin:
			return true
	return false


# === OUTER COUNTRYSIDE BACKDROP (Continuous 62x36 KR Village) OR CHASM BED ===
## Builds either the lush 220 x 165 rolling countryside surround for continuous KR Animal Village
## stages (when chasm_zones is empty), or the deep chasm bed + animated water/lava/canyon surface.
static func build_chasm_and_surface(
	root: Node3D,
	stage: Dictionary,
	animated_props: Array
) -> MeshInstance3D:
	var chasms: Array = stage.get("chasm_zones", [])
	var biome: String = _resolve_biome(stage)

	if chasms.is_empty():
		# Continuous 62 x 36 KR Animal Village: lush 220 x 165 outer countryside backdrop at y = -0.36
		var bg_mesh: PlaneMesh = PlaneMesh.new()
		bg_mesh.size = Vector2(220.0, 165.0)
		bg_mesh.subdivide_width = 18
		bg_mesh.subdivide_depth = 14

		var bg_mat: ShaderMaterial
		var hill_a_col: Color = Color(0.26, 0.64, 0.30)
		var hill_b_col: Color = Color(0.20, 0.54, 0.25)
		if biome == "onsen":
			# Autumn red-leaf highland countryside
			bg_mat = _toon(Color(0.42, 0.50, 0.24), {
				"secondary": Color(0.58, 0.37, 0.19),
				"pattern_mode": 1,
				"pattern_scale": 0.16,
				"rim_strength": 0.08,
			})
			hill_a_col = Color(0.56, 0.42, 0.22)
			hill_b_col = Color(0.74, 0.34, 0.18)
		elif biome == "windmill":
			# Plateau sandstone countryside
			bg_mat = _toon(Color(0.84, 0.56, 0.34), {
				"secondary": Color(0.74, 0.45, 0.25),
				"pattern_mode": 4,
				"pattern_scale": 0.18,
				"rim_strength": 0.08,
			})
			hill_a_col = Color(0.80, 0.48, 0.27)
			hill_b_col = Color(0.66, 0.35, 0.19)
		else:
			# Lush rolling emerald meadow countryside
			bg_mat = _toon(Color(0.23, 0.60, 0.28), {
				"secondary": Color(0.17, 0.49, 0.23),
				"pattern_mode": 1,
				"pattern_scale": 0.16,
				"rim_strength": 0.08,
			})

		_add_mesh(root, bg_mesh, bg_mat, Vector3(0.0, -0.36, 0.0), Vector3.ZERO, Vector3.ONE, false)

		# Gentle rolling distant countryside hills well outside the playable 62 x 36 village
		var hill_mat_a: ShaderMaterial = _toon(hill_a_col, { "rim_strength": 0.08 })
		var hill_mat_b: ShaderMaterial = _toon(hill_b_col, { "rim_strength": 0.08 })
		var hills: Array = [
			[Vector3(-42.0, -1.6, -30.5), Vector3(14.0, 2.5, 9.0), 0],
			[Vector3(-14.0, -1.8, -32.5), Vector3(17.0, 2.7, 9.5), 1],
			[Vector3(16.0, -1.7, -32.0), Vector3(16.5, 2.6, 9.2), 0],
			[Vector3(43.0, -1.6, -29.5), Vector3(14.5, 2.5, 9.0), 1],
			[Vector3(-46.5, -1.7, -4.0), Vector3(11.0, 2.3, 15.0), 1],
			[Vector3(46.5, -1.7, -3.0), Vector3(11.0, 2.3, 15.0), 0],
			[Vector3(-42.0, -1.8, 28.5), Vector3(14.0, 2.3, 8.5), 0],
			[Vector3(42.0, -1.8, 28.5), Vector3(14.0, 2.3, 8.5), 1],
		]
		for h_entry_v in hills:
			var h_entry: Array = h_entry_v
			var hmat: ShaderMaterial = hill_mat_a if int(h_entry[2]) == 0 else hill_mat_b
			_add_mesh(root, _sphere(1.0, 14, 10), hmat, h_entry[0] as Vector3, Vector3.ZERO, h_entry[1] as Vector3, false)

		# Return null so StageBuilder does not bob/snap the solid countryside plane to y = -1.55
		return null

	var chasm_type: String = str(get_any(stage, ["chasm_type", "chasmType"], "water"))

	var bed_col: Color = COL_WATER_DEEP
	if chasm_type == "lava":
		bed_col = COL_LAVA_BED
	elif chasm_type == "canyon":
		bed_col = Color(0.36, 0.15, 0.09)

	# Deep chasm under-bed strictly at y = -2.2 (covers 220 x 165 1080p frustum seamlessly)
	var bed_mesh: PlaneMesh = PlaneMesh.new()
	bed_mesh.size = Vector2(220.0, 165.0)
	_add_mesh(root, bed_mesh, _toon(bed_col, { "rim_strength": 0.0 }), Vector3(0.0, -2.2, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# Surface plane strictly at y = -1.55
	var surf_mesh: PlaneMesh = PlaneMesh.new()
	surf_mesh.size = Vector2(220.0, 165.0)
	surf_mesh.subdivide_width = 26
	surf_mesh.subdivide_depth = 20

	var surf_mat: Material
	if chasm_type == "lava":
		# Stage 2: Deep volcanic obsidian crust + glowing molten orange veins (pattern_mode = 7)
		surf_mat = _toon(COL_LAVA_CRUST, {
			"secondary": COL_LAVA_VEIN,
			"pattern_mode": 7,
			"pattern_scale": 0.30,
			"flow_speed": 0.45,
			"rim_strength": 0.14,
		})
	elif chasm_type == "canyon":
		# Stage 3: Warm sandy sandstone canyon floor (pattern_mode = 4)
		surf_mat = _toon(Color(0.86, 0.56, 0.34), {
			"secondary": Color(0.75, 0.44, 0.25),
			"pattern_mode": 4,
			"pattern_scale": 0.26,
			"rim_strength": 0.12,
		})
	else:
		# Stage 1: Flowing turquoise cartoon water waves (pattern_mode = 6)
		surf_mat = _toon(COL_WATER_TOP, {
			"secondary": COL_WATER_FOAM,
			"pattern_mode": 6,
			"pattern_scale": 0.34,
			"flow_speed": 0.72,
			"rim_strength": 0.20,
		})

	var water_mi: MeshInstance3D = _add_mesh(root, surf_mesh, surf_mat, Vector3(0.0, -1.55, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# Surface ambient details (well separated vertically from y = -1.55)
	if chasm_type == "water":
		var river_cx: float = 0.0
		if not chasms.is_empty():
			var rb: Array[float] = rect_bounds(chasms[0])
			river_cx = (rb[0] + rb[2]) * 0.5
		var foam_mat: StandardMaterial3D = _make_fx_mat(Color(0.88, 0.98, 1.0, 0.62), true, true, false)
		var lily_mat: ShaderMaterial = _toon(Color(0.32, 0.72, 0.53))
		for i: int in range(14):
			var z: float = -10.5 + float(i) * 1.6
			var x: float = river_cx + (-0.85 if i % 2 == 0 else 0.85) + sin(float(i) * 2.1) * 0.45
			var streak: MeshInstance3D = _add_mesh(root, _box(0.18, 0.025, 0.85), foam_mat, Vector3(x, -1.50, z), Vector3.ZERO, Vector3.ONE, false)
			animated_props.append({
				"type": "water_streak",
				"node": streak,
				"min_z": -11.5,
				"max_z": 11.5,
				"speed": 0.70 + float(i % 3) * 0.20,
				"phase": float(i) * 0.8,
			})
		var lily_spots: Array[Vector2] = [
			Vector2(river_cx - 1.2, -5.2),
			Vector2(river_cx + 1.1, 4.9),
			Vector2(river_cx - 1.0, 3.1),
			Vector2(river_cx + 1.2, -3.2),
		]
		for idx: int in range(lily_spots.size()):
			var lp: Vector2 = lily_spots[idx]
			var pad: MeshInstance3D = _add_mesh(root, _cyl(0.36, 0.36, 0.04, 12), lily_mat, Vector3(lp.x, -1.49, lp.y), Vector3(0.0, float(idx) * 1.4, 0.0), Vector3.ONE, false)
			animated_props.append({ "type": "bob", "node": pad, "base_y": -1.49, "amp": 0.035, "speed": 2.1, "phase": float(idx) })
	elif chasm_type == "lava":
		var bubble_mat: ShaderMaterial = _toon(COL_LAVA_BRIGHT, { "emission": Color(1.0, 0.62, 0.05), "emission_strength": 0.95 })
		var crust_mat: ShaderMaterial = _toon(Color(0.22, 0.14, 0.20))
		for i: int in range(20):
			var x: float = -18.0 + float(i) * 1.9
			var z: float = sin(float(i) * 1.7) * 0.72
			var is_bubble: bool = (i % 2 == 0)
			var mesh: Mesh = _sphere(0.20, 8, 7) if is_bubble else _box(0.75, 0.07, 0.42)
			var mat: Material = bubble_mat if is_bubble else crust_mat
			var scl: Vector3 = Vector3(1.0, 0.65, 1.0) if is_bubble else Vector3.ONE
			var m: MeshInstance3D = _add_mesh(root, mesh, mat, Vector3(x, -1.50, z), Vector3(0.0, float(i) * 0.4, 0.0), scl, false)
			animated_props.append({
				"type": "lava_bubble" if is_bubble else "lava_drift",
				"node": m,
				"base_x": x,
				"base_y": -1.50,
				"phase": float(i) * 0.9,
			})
	else:
		# Canyon golden mist puffs drifting through ravines
		var mist_mat: StandardMaterial3D = _make_fx_mat(Color(1.0, 0.90, 0.72, 0.30), true, true, false)
		var gx_list: Array[float] = []
		for ch_v: Variant in chasms:
			var cb: Array[float] = rect_bounds(ch_v)
			gx_list.append((cb[0] + cb[2]) * 0.5)
		if gx_list.is_empty():
			gx_list = [-5.5, 5.5]
		for g_idx: int in range(gx_list.size()):
			var gx: float = gx_list[g_idx]
			for i: int in range(9):
				var z: float = -10.0 + float(i) * 2.5
				var px: float = gx + (-0.35 if i % 2 == 0 else 0.35)
				var puff: MeshInstance3D = _add_mesh(
					root,
					_sphere(0.65 + float(i % 2) * 0.22, 10, 7),
					mist_mat,
					Vector3(px, -1.36, z),
					Vector3.ZERO,
					Vector3(1.3, 0.32, 1.5),
					false
				)
				animated_props.append({
					"type": "canyon_mist",
					"node": puff,
					"min_z": -11.5,
					"max_z": 11.5,
					"speed": 0.55 + float(g_idx) * 0.15,
					"phase": float(i) * 1.1 + float(g_idx),
				})

	return water_mi


# === RAISED BEVELED 3D ISLANDS / CONTINUOUS 60x35 KR VILLAGE & OUTER PERIMETER SCENERY ===
static func build_islands(root: Node3D, stage: Dictionary, animated_props: Array) -> void:
	var chasms: Array = stage.get("chasm_zones", [])
	var islands: Array = stage.get("islands", [])
	var biome: String = _resolve_biome(stage)

	if chasms.is_empty():
		# Continuous 62 x 36 KR Animal Village: single grand 60 x 35 ground slab + border wall
		var min_x: float = -30.0
		var max_x: float = 30.0
		var min_z: float = -17.5
		var max_z: float = 17.5
		for isl_v in islands:
			var b: Array[float] = rect_bounds(isl_v)
			min_x = minf(min_x, b[0])
			min_z = minf(min_z, b[1])
			max_x = maxf(max_x, b[2])
			max_z = maxf(max_z, b[3])

		var w: float = max_x - min_x
		var d: float = max_z - min_z
		var cx: float = (min_x + max_x) * 0.5
		var cz: float = (min_z + max_z) * 0.5

		var vg: Node3D = Node3D.new()
		vg.name = "VillageGroundSlab"
		vg.position = Vector3(cx, 0.0, cz)
		root.add_child(vg)

		var top_mat: ShaderMaterial
		var trim_col: Color = COL_GRASS_DARK
		var skirt_col: Color = COL_DIRT_EDGE
		if biome == "onsen":
			top_mat = _toon(Color(0.56, 0.62, 0.28), {
				"secondary": Color(0.46, 0.50, 0.22),
				"pattern_mode": 1,
				"pattern_scale": 0.44,
			})
			trim_col = Color(0.42, 0.34, 0.20)
			skirt_col = Color(0.32, 0.24, 0.16)
		elif biome == "windmill":
			top_mat = _toon(Color(0.88, 0.62, 0.36), {
				"secondary": Color(0.80, 0.52, 0.28),
				"pattern_mode": 4,
				"pattern_scale": 0.46,
			})
			trim_col = COL_CANYON_MID
			skirt_col = COL_CANYON_DARK
		else:
			top_mat = _toon(COL_GRASS_LIGHT, {
				"secondary": COL_GRASS_MID,
				"pattern_mode": 1,
				"pattern_scale": 0.44,
			})

		# Village ground slab (top flush at y = 0.0!) + beveled stone/earth trim down into y = -0.36 countryside
		_add_mesh(vg, _box(w, 0.30, d), top_mat, Vector3(0.0, -0.15, 0.0))
		_add_mesh(vg, _box(w + 0.42, 0.22, d + 0.42), _toon(trim_col), Vector3(0.0, -0.34, 0.0), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(vg, _box(w + 0.86, 0.18, d + 0.86), _toon(skirt_col), Vector3(0.0, -0.44, 0.0), Vector3.ZERO, Vector3.ONE, false)

		# Optional Stage 2 frost-flagstone patch if stage defines an ice_zone (flush at y = 0.007, cleanly below roads y = 0.025)
		var ice_raw: Variant = stage.get("ice_zone", null)
		if ice_raw is Dictionary:
			var ib: Array[float] = rect_bounds(ice_raw)
			var iw: float = maxf(0.5, ib[2] - ib[0])
			var id: float = maxf(0.5, ib[3] - ib[1])
			var icx: float = (ib[0] + ib[2]) * 0.5
			var icz: float = (ib[1] + ib[3]) * 0.5
			var ice_mat: ShaderMaterial = _toon(COL_ICE_LIGHT, {
				"secondary": COL_ICE_MID,
				"pattern_mode": 2,
				"pattern_scale": 0.48,
				"rim_color": Color(0.86, 0.98, 1.0),
				"rim_strength": 0.38,
			})
			_add_mesh(root, _box(iw, 0.006, id), ice_mat, Vector3(icx, 0.004, icz), Vector3.ZERO, Vector3.ONE, false)

		# Charming wooden-and-stone village border wall around the full 60 x 35 perimeter
		_build_village_border_wall(root, min_x, min_z, max_x, max_z, stage, biome)
		_build_outer_scenery(root, stage, animated_props)
		return

	var chasm_type: String = str(get_any(stage, ["chasm_type", "chasmType"], "water"))

	for idx in range(islands.size()):
		var bounds: Array[float] = rect_bounds(islands[idx])
		var x1: float = bounds[0]
		var z1: float = bounds[1]
		var x2: float = bounds[2]
		var z2: float = bounds[3]
		var w: float = x2 - x1
		var d: float = z2 - z1
		var cx: float = (x1 + x2) * 0.5
		var cz: float = (z1 + z2) * 0.5

		var ig: Node3D = Node3D.new()
		ig.position = Vector3(cx, 0.0, cz)
		root.add_child(ig)

		# Select procedural world-space shader pattern + biome cliff colors
		var top_mat: Material
		var trim_col: Color = COL_GRASS_DARK
		var cliff_top_col: Color = COL_DIRT_EDGE
		var cliff_deep_col: Color = COL_WOOD_DARK
		var corner_col: Color = COL_STONE_LIGHT

		if chasm_type == "lava":
			if cz < 0.0:
				# Stage 2 North Frost Island (pattern_mode = 2: ice flags)
				top_mat = _toon(COL_ICE_LIGHT, {
					"secondary": COL_ICE_MID,
					"pattern_mode": 2,
					"pattern_scale": 0.50,
					"rim_color": Color(0.85, 0.98, 1.0),
					"rim_strength": 0.42,
				})
				trim_col = COL_ICE_MID
				cliff_top_col = COL_STONE_MID
				cliff_deep_col = COL_STONE_DARK
				corner_col = COL_ICE_MID
			else:
				# Stage 2 South Lava Tavern Island (pattern_mode = 3: honey-oak tavern planks)
				top_mat = _toon(Color(0.80, 0.54, 0.31), {
					"secondary": Color(0.67, 0.42, 0.22),
					"pattern_mode": 3,
					"pattern_scale": 0.52,
				})
				trim_col = COL_WOOD_DARK
				cliff_top_col = Color(0.29, 0.21, 0.31)
				cliff_deep_col = Color(0.17, 0.12, 0.19)
				corner_col = Color(0.42, 0.35, 0.43)
		elif chasm_type == "canyon":
			# Stage 3 Red-Rock Canyon Mesa (pattern_mode = 4: terracotta sandstone)
			top_mat = _toon(COL_CANYON_LIGHT, {
				"secondary": Color(0.81, 0.45, 0.25),
				"pattern_mode": 4,
				"pattern_scale": 0.50,
			})
			trim_col = COL_CANYON_MID
			cliff_top_col = COL_CANYON_MID
			cliff_deep_col = COL_CANYON_DARK
			corner_col = Color(0.92, 0.82, 0.69)
		else:
			# Stage 1 Lush Nintendo Meadow (pattern_mode = 1: checkered grass + clover)
			top_mat = _toon(COL_GRASS_LIGHT, {
				"secondary": COL_GRASS_MID,
				"pattern_mode": 1,
				"pattern_scale": 0.48,
			})

		# 1) Island top slab: BoxMesh(w, 0.30, d) centered at y = -0.15 (top flush at y = 0.0!)
		_add_mesh(ig, _box(w, 0.30, d), top_mat, Vector3(0.0, -0.15, 0.0))

		# 2) Beveled trim rim directly underneath (y: -0.44 to -0.30)
		_add_mesh(ig, _box(w + 0.16, 0.14, d + 0.16), _toon(trim_col), Vector3(0.0, -0.37, 0.0))

		# 3) Stepped toybox cliff body down to y = -2.07
		_add_mesh(ig, _box(w - 0.16, 0.56, d - 0.16), _toon(cliff_top_col), Vector3(0.0, -0.72, 0.0))
		_add_mesh(ig, _box(w - 0.52, 1.10, d - 0.52), _toon(cliff_deep_col), Vector3(0.0, -1.52, 0.0))

		# 4) Cute rounded corner cliff stones (recessed cleanly below y = 0.0!)
		var corner_mat: ShaderMaterial = _toon(corner_col)
		var corner_offsets: Array[Vector2] = [
			Vector2(-w * 0.5 + 0.10, -d * 0.5 + 0.10),
			Vector2(w * 0.5 - 0.10, -d * 0.5 + 0.10),
			Vector2(-w * 0.5 + 0.10, d * 0.5 - 0.10),
			Vector2(w * 0.5 - 0.10, d * 0.5 - 0.10),
		]
		for co: Vector2 in corner_offsets:
			_add_mesh(ig, _cyl(0.28, 0.34, 0.26, 8), corner_mat, Vector3(co.x, -0.17, co.y), Vector3.ZERO, Vector3.ONE, false)

		# Stage 2 Island Specials: North ice crystals / South magma cliff cracks & lanterns
		if chasm_type == "lava":
			if cz < 0.0:
				var crys_spots: Array[Vector2] = [
					Vector2(-w * 0.5 - 0.26, -d * 0.5 + 0.22),
					Vector2(w * 0.5 + 0.26, -d * 0.5 + 0.22),
					Vector2(-w * 0.5 - 0.26, d * 0.5 - 0.22),
					Vector2(w * 0.5 + 0.26, d * 0.5 - 0.22),
				]
				for ci in range(crys_spots.size()):
					var cs: Vector2 = crys_spots[ci]
					var crys: Node3D = _create_ice_crystal_cluster(0.75 + float(ci % 2) * 0.18, animated_props, float(ci) * 1.1)
					crys.position = Vector3(cs.x, -0.34, cs.y)
					ig.add_child(crys)
			else:
				var vein_mat: ShaderMaterial = _toon(COL_LAVA_BRIGHT, { "emission": Color(1.0, 0.42, 0.0), "emission_strength": 0.95 })
				var vx: float = -w * 0.5 + 2.0
				while vx <= w * 0.5 - 2.0:
					_add_mesh(ig, _box(1.15, 0.14, 0.08), vein_mat, Vector3(vx, -0.78, -d * 0.5 + 0.04), Vector3(0.0, 0.0, 0.14), Vector3.ONE, false)
					_add_mesh(ig, _box(1.05, 0.14, 0.08), vein_mat, Vector3(vx + 0.8, -0.82, d * 0.5 - 0.04), Vector3(0.0, 0.0, -0.14), Vector3.ONE, false)
					vx += 3.8
				var lamp_spots: Array[Vector2] = [
					Vector2(-w * 0.5 - 0.30, d * 0.5 - 0.30),
					Vector2(w * 0.5 + 0.30, d * 0.5 - 0.30),
				]
				for ls: Vector2 in lamp_spots:
					var lamp: Node3D = _create_tavern_lantern_post(0.88)
					lamp.position = Vector3(ls.x, -0.26, ls.y)
					if ls.x > 0.0:
						lamp.rotation.y = PI
					ig.add_child(lamp)

		# Stage 3 Center Command Mesa: Royal Castle Battlements + Waving Red Banners
		if chasm_type == "canyon" and idx == 1:
			var wall_mat: ShaderMaterial = _toon(Color(0.86, 0.80, 0.71))
			var cap_mat: ShaderMaterial = _toon(COL_CANYON_DARK)
			var bx_list: Array[float] = [-2.2, 2.2]
			var bz_list: Array[float] = [-d * 0.5 - 0.14, d * 0.5 + 0.14]
			for bx: float in bx_list:
				for bz: float in bz_list:
					_add_mesh(ig, _box(1.15, 0.42, 0.26), wall_mat, Vector3(bx, 0.21, bz))
					_add_mesh(ig, _box(0.32, 0.22, 0.28), cap_mat, Vector3(bx - 0.34, 0.53, bz))
					_add_mesh(ig, _box(0.32, 0.22, 0.28), cap_mat, Vector3(bx + 0.34, 0.53, bz))
			var banner_spots: Array[Vector2] = [
				Vector2(-w * 0.5 - 0.14, -d * 0.5 - 0.14),
				Vector2(w * 0.5 + 0.14, -d * 0.5 - 0.14),
				Vector2(-w * 0.5 - 0.14, d * 0.5 + 0.14),
				Vector2(w * 0.5 + 0.14, d * 0.5 + 0.14),
			]
			for bi in range(banner_spots.size()):
				var bs: Vector2 = banner_spots[bi]
				var banner: Node3D = _create_royal_banner(animated_props, float(bi) * 1.4)
				banner.position = Vector3(bs.x, -0.10, bs.y)
				ig.add_child(banner)

	_build_outer_scenery(root, stage, animated_props)


## Builds a charming wooden-and-stone village border wall around the continuous 60 x 35 island,
## leaving clean openings wherever roads or spawn entrances cross the perimeter.
static func _build_village_border_wall(
	root: Node3D,
	min_x: float,
	min_z: float,
	max_x: float,
	max_z: float,
	stage: Dictionary,
	biome: String
) -> void:
	var wall_root: Node3D = Node3D.new()
	wall_root.name = "VillageBorderWall"
	root.add_child(wall_root)

	var stone_col: Color = Color(0.74, 0.72, 0.68)
	var cap_col: Color = Color(0.86, 0.83, 0.77)
	if biome == "windmill":
		stone_col = Color(0.80, 0.54, 0.34)
		cap_col = Color(0.92, 0.76, 0.54)
	elif biome == "onsen":
		stone_col = Color(0.60, 0.62, 0.68)
		cap_col = Color(0.78, 0.80, 0.86)

	var stone_mat: ShaderMaterial = _toon(stone_col)
	var cap_mat: ShaderMaterial = _toon(cap_col)
	var wood_post: ShaderMaterial = _toon(COL_WOOD_DARK)
	var wood_rail: ShaderMaterial = _toon(COL_WOOD_LIGHT)
	var lamp_glow: ShaderMaterial = _toon(Color(1.0, 0.90, 0.44), {
		"emission": Color(1.0, 0.80, 0.22),
		"emission_strength": 0.90,
	})

	# Collect road entry points & endpoints so border wall never blocks an entrance or the treehouse
	var openings: Array[Vector2] = []
	for sp_v in stage.get("spawns", []):
		openings.append(pt_xz(sp_v))
	var pkeys: Array[String] = ["path_top", "path_mid", "path_bot"]
	for pkey: String in pkeys:
		var pv: Variant = stage.get(pkey, [])
		if pv is Array and not (pv as Array).is_empty():
			var pa: Array = pv
			openings.append(pt_xz(pa[0]))
			openings.append(pt_xz(pa[pa.size() - 1]))
	var extra_p_v: Variant = stage.get("extra_paths", null)
	if extra_p_v is Dictionary:
		for ep_v: Variant in (extra_p_v as Dictionary).values():
			if ep_v is Array and not (ep_v as Array).is_empty():
				var epa: Array = ep_v
				openings.append(pt_xz(epa[0]))
				openings.append(pt_xz(epa[epa.size() - 1]))
	var bd_raw: Variant = get_any(stage, ["baby_dragon_pos", "babyDragonPos"], null)
	if bd_raw != null:
		openings.append(pt_xz(bd_raw))

	var step: float = 2.50
	var gap_r: float = 2.45

	# North (min_z) & South (max_z) horizontal walls
	var h_zs: Array[float] = [min_z - 0.14, max_z + 0.14]
	for wz: float in h_zs:
		var x_cur: float = min_x + 0.5
		while x_cur < max_x - 0.5:
			var x_next: float = minf(max_x - 0.5, x_cur + step)
			var mx: float = (x_cur + x_next) * 0.5
			var seg_w: float = x_next - x_cur
			if not _is_near_any_pt(Vector2(mx, wz), openings, gap_r):
				_add_mesh(wall_root, _box(seg_w, 0.42, 0.34), stone_mat, Vector3(mx, 0.21, wz))
				_add_mesh(wall_root, _box(seg_w + 0.04, 0.09, 0.42), cap_mat, Vector3(mx, 0.455, wz))
				_add_mesh(wall_root, _box(seg_w, 0.08, 0.09), wood_rail, Vector3(mx, 0.72, wz), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(wall_root, _box(seg_w, 0.07, 0.08), wood_rail, Vector3(mx, 0.92, wz), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(wall_root, _box(0.20, 0.98, 0.20), wood_post, Vector3(x_cur, 0.52, wz))
				_add_mesh(wall_root, _box(0.20, 0.98, 0.20), wood_post, Vector3(x_next, 0.52, wz))
			x_cur = x_next

	# West (min_x) & East (max_x) vertical walls
	var v_xs: Array[float] = [min_x - 0.14, max_x + 0.14]
	for wx: float in v_xs:
		var z_cur: float = min_z + 0.5
		while z_cur < max_z - 0.5:
			var z_next: float = minf(max_z - 0.5, z_cur + step)
			var mz: float = (z_cur + z_next) * 0.5
			var seg_d: float = z_next - z_cur
			if not _is_near_any_pt(Vector2(wx, mz), openings, gap_r):
				_add_mesh(wall_root, _box(0.34, 0.42, seg_d), stone_mat, Vector3(wx, 0.21, mz))
				_add_mesh(wall_root, _box(0.42, 0.09, seg_d + 0.04), cap_mat, Vector3(wx, 0.455, mz))
				_add_mesh(wall_root, _box(0.09, 0.08, seg_d), wood_rail, Vector3(wx, 0.72, mz), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(wall_root, _box(0.08, 0.07, seg_d), wood_rail, Vector3(wx, 0.92, mz), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(wall_root, _box(0.20, 0.98, 0.20), wood_post, Vector3(wx, 0.52, z_cur))
				_add_mesh(wall_root, _box(0.20, 0.98, 0.20), wood_post, Vector3(wx, 0.52, z_next))
			z_cur = z_next

	# 4 Charming corner stone pillars with warm glowing village lanterns
	var corners: Array[Vector2] = [
		Vector2(min_x - 0.14, min_z - 0.14),
		Vector2(max_x + 0.14, min_z - 0.14),
		Vector2(min_x - 0.14, max_z + 0.14),
		Vector2(max_x + 0.14, max_z + 0.14),
	]
	for co: Vector2 in corners:
		_add_mesh(wall_root, _box(0.56, 1.04, 0.56), stone_mat, Vector3(co.x, 0.52, co.y))
		_add_mesh(wall_root, _box(0.66, 0.12, 0.66), cap_mat, Vector3(co.x, 1.08, co.y))
		_add_mesh(wall_root, _cyl(0.14, 0.17, 0.26, 6), lamp_glow, Vector3(co.x, 1.28, co.y), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(wall_root, _cone(0.26, 0.20, 6), wood_post, Vector3(co.x, 1.48, co.y))


static func _is_near_any_pt(pt: Vector2, pts: Array[Vector2], radius: float) -> bool:
	for p: Vector2 in pts:
		if pt.distance_to(p) <= radius:
			return true
	return false


## Places lush outer Animal Village cottages, rounded apple/maple/pine trees, white village fences,
## colorful flower beds, and Stage 3 spinning windmills strictly outside the 60 x 35 village border
## (|x| >= 32.0 or |z| >= 19.2).
static func _build_outer_scenery(root: Node3D, stage: Dictionary, animated_props: Array) -> void:
	var prop_root: Node3D = Node3D.new()
	prop_root.name = "OuterScenery"
	root.add_child(prop_root)

	var biome: String = _resolve_biome(stage)
	var chasms: Array = stage.get("chasm_zones", [])
	var ground_y: float = -0.36 if chasms.is_empty() else -0.05
	var need_islets: bool = not chasms.is_empty()

	var spawns: Array[Vector2] = []
	for sp_v in stage.get("spawns", []):
		spawns.append(pt_xz(sp_v))

	var roof_red: Color = COL_CRIMSON
	var roof_teal: Color = Color(0.18, 0.66, 0.62)
	var roof_amber: Color = Color(0.92, 0.60, 0.18)
	var roof_ice: Color = Color(0.28, 0.62, 0.84)

	var islet_col: Color = COL_GRASS_MID
	if biome == "onsen":
		islet_col = Color(0.46, 0.50, 0.24)
	elif biome == "windmill":
		islet_col = COL_CANYON_MID
	var islet_mat: ShaderMaterial = _toon(islet_col)

	# Perimeter props strictly at |x| >= 32.0 or |z| >= 19.2 (framing the grand 62 x 36 KR village!)
	# Each entry: [x, z, kind, yaw]
	var spots: Array = [
		# --- North Rim (z = -19.6 .. -21.4) ---
		[-34.2, -20.6, "tree", 0.0],
		[-28.0, -21.2, "cottage_red", 0.16],
		[-22.6, -20.0, "flower_bed", 0.0],
		[-17.6, -20.8, "tree", 0.0],
		[-11.4, -21.4, "windmill_or_cottage_teal", 0.08],
		[-5.4, -19.6, "fence_h", 0.0],
		[0.0, -21.4, "cottage_amber", 0.0],
		[5.4, -19.6, "fence_h", 0.0],
		[11.4, -21.4, "windmill_or_cottage_red", -0.08],
		[17.6, -20.8, "tree", 0.0],
		[22.8, -20.0, "flower_bed", 0.0],
		[28.2, -21.2, "cottage_teal", -0.16],
		[34.2, -20.6, "tree", 0.0],
		# --- South Rim (z = 19.6 .. 20.8) ---
		[-33.8, 20.2, "tree", 0.0],
		[-26.8, 20.8, "cottage_amber", 0.18],
		[-20.2, 19.8, "flower_bed", 0.0],
		[-13.6, 20.4, "tree", 0.0],
		[-6.8, 19.6, "fence_h", 0.0],
		[0.0, 20.4, "flower_bed", 0.0],
		[6.8, 19.6, "fence_h", 0.0],
		[13.8, 20.6, "cottage_red", -0.14],
		[20.4, 19.8, "flower_bed", 0.0],
		[27.0, 20.6, "tree", 0.0],
		[33.8, 20.2, "cottage_teal", -0.18],
		# --- West Flank (x = -32.4 .. -33.8) ---
		[-33.8, -14.2, "cottage_teal", 1.38],
		[-32.8, -8.2, "tree", 0.0],
		[-33.2, -2.0, "flower_bed", PI * 0.5],
		[-32.4, 4.2, "fence_v", 0.0],
		[-33.8, 10.4, "windmill_or_cottage_amber", 1.50],
		[-32.8, 15.6, "tree", 0.0],
		# --- East Flank (x = 32.4 .. 33.8) ---
		[33.8, -14.2, "windmill_or_cottage_amber", -1.42],
		[32.8, -8.0, "tree", 0.0],
		[33.2, -1.6, "flower_bed", PI * 0.5],
		[32.4, 4.6, "fence_v", 0.0],
		[33.8, 10.6, "cottage_red", -1.48],
		[32.8, 15.8, "tree", 0.0],
	]

	for i: int in range(spots.size()):
		var sp: Array = spots[i]
		var px: float = float(sp[0])
		var pz: float = float(sp[1])
		var kind: String = str(sp[2])
		var yaw: float = float(sp[3])

		# Never obstruct an incoming spawn lane approach!
		if _is_near_any_pt(Vector2(px, pz), spawns, 3.6):
			continue

		var is_large: bool = kind.contains("cottage") or kind.contains("windmill")
		if need_islets:
			var r_top: float = 1.65 if is_large else 1.12
			var r_bot: float = 1.90 if is_large else 1.35
			_add_mesh(prop_root, _cyl(r_top, r_bot, 1.55, 10), islet_mat, Vector3(px, -0.82, pz))

		var obj: Node3D
		if kind == "windmill_or_cottage_teal":
			if biome == "windmill":
				obj = _create_windmill(animated_props, float(i) * 1.1)
				obj.scale = Vector3.ONE * 1.25
			else:
				obj = _create_village_cottage(roof_ice if biome == "onsen" else roof_teal, 1.18)
		elif kind == "windmill_or_cottage_red":
			if biome == "windmill":
				obj = _create_windmill(animated_props, float(i) * 1.3 + 0.9)
				obj.scale = Vector3.ONE * 1.25
			else:
				obj = _create_village_cottage(roof_red, 1.18)
		elif kind == "windmill_or_cottage_amber":
			if biome == "windmill":
				obj = _create_windmill(animated_props, float(i) * 0.9 + 1.8)
				obj.scale = Vector3.ONE * 1.22
			else:
				obj = _create_village_cottage(roof_amber, 1.16)
		elif kind == "cottage_red":
			obj = _create_village_cottage(roof_red, 1.16)
		elif kind == "cottage_teal":
			obj = _create_village_cottage(roof_ice if (biome == "onsen" and pz < 0.0) else roof_teal, 1.16)
		elif kind == "cottage_amber":
			obj = _create_village_cottage(roof_amber, 1.15)
		elif kind == "fence_h":
			obj = _create_white_village_fence(4.4)
		elif kind == "fence_v":
			obj = _create_white_village_fence(4.2)
			yaw = PI * 0.5
		elif kind == "flower_bed":
			obj = _create_flower_bed(1.22, i)
		else:
			# Biome-themed rounded apple / autumn maple / frosted pine / plateau tree
			var t_scale: float = 1.12 + float(i % 3) * 0.14
			if biome == "onsen":
				obj = _create_frosted_pine_tree(t_scale) if (pz < -6.0 and i % 2 == 0) else _create_autumn_maple_tree(t_scale)
			elif biome == "windmill":
				obj = _create_autumn_maple_tree(t_scale * 0.95) if (i % 2 == 0) else _create_cactus(t_scale)
			else:
				obj = _create_toy_pine_tree(t_scale)

		obj.position = Vector3(px, ground_y, pz)
		obj.rotation.y = yaw
		prop_root.add_child(obj)


# === KR COBBLESTONE VILLAGE ROADS (path_top, path_mid, path_bot) + SPAWN ARCHWAYS ===
static func build_roads(root: Node3D, stage: Dictionary) -> void:
	var biome: String = _resolve_biome(stage)
	var road_width: float = 2.55
	var road_h: float = 0.24

	var road_col: Color = Color(0.84, 0.72, 0.50)
	var road_sec: Color = Color(0.73, 0.59, 0.38)
	var curb_stone_col: Color = Color(0.64, 0.56, 0.44)
	var curb_trim_col: Color = COL_WOOD_MID
	var corner_col: Color = Color(0.78, 0.65, 0.44)
	var arrow_col: Color = Color(0.99, 0.93, 0.72)
	var pillar_col: Color = COL_STONE_DARK

	if biome == "onsen":
		road_col = Color(0.62, 0.64, 0.72)
		road_sec = Color(0.50, 0.52, 0.62)
		curb_stone_col = Color(0.42, 0.42, 0.52)
		curb_trim_col = COL_WOOD_DARK
		corner_col = Color(0.55, 0.57, 0.66)
		arrow_col = Color(0.96, 0.93, 0.80)
	elif biome == "windmill":
		road_col = Color(0.92, 0.79, 0.57)
		road_sec = Color(0.82, 0.65, 0.43)
		curb_stone_col = Color(0.66, 0.38, 0.24)
		curb_trim_col = COL_CANYON_DARK
		corner_col = Color(0.86, 0.70, 0.48)
		arrow_col = Color(1.0, 0.95, 0.76)
		pillar_col = COL_CANYON_DARK

	var road_mat: ShaderMaterial = _toon(road_col, {
		"secondary": road_sec,
		"pattern_mode": 5,
		"pattern_scale": 0.50,
	})
	var curb_stone_mat: ShaderMaterial = _toon(curb_stone_col)
	var curb_trim_mat: ShaderMaterial = _toon(curb_trim_col)
	var corner_mat: ShaderMaterial = _toon(corner_col)
	var arrow_mat: ShaderMaterial = _toon(arrow_col, {
		"emission": arrow_col,
		"emission_strength": 0.16,
	})
	var arrow_base_mat: ShaderMaterial = _toon(curb_stone_col)
	var pillar_mat: ShaderMaterial = _toon(pillar_col)

	var road_root: Node3D = Node3D.new()
	road_root.name = "VillageCobbleRoads"
	root.add_child(road_root)

	var islands: Array = stage.get("islands", [])
	var chasms: Array = stage.get("chasm_zones", [])
	var bridges: Array = stage.get("bridges", [])
	var path_top: Array = get_any(stage, ["path_top", "pathTop"], [])
	var path_mid: Array = get_any(stage, ["path_mid", "pathMid"], [])
	var path_bot: Array = get_any(stage, ["path_bot", "pathBot"], [])
	var all_paths: Array = [path_top, path_mid, path_bot]
	var extra_paths_v: Variant = stage.get("extra_paths", null)
	if extra_paths_v is Dictionary:
		for ep_v: Variant in (extra_paths_v as Dictionary).values():
			if ep_v is Array and not (ep_v as Array).is_empty():
				all_paths.append(ep_v)
	var continuous_ground: bool = chasms.is_empty()

	for path_v in all_paths:
		if not (path_v is Array):
			continue
		var path: Array = path_v
		if path.size() < 2:
			continue
		for i in range(path.size() - 1):
			var a: Vector2 = pt_xz(path[i])
			var b: Vector2 = pt_xz(path[i + 1])
			var dx: float = b.x - a.x
			var dz: float = b.y - a.y
			var seg_len: float = Vector2(dx, dz).length()
			if seg_len < 0.05:
				continue

			var mx: float = (a.x + b.x) * 0.5
			var mz: float = (a.y + b.y) * 0.5
			var mid: Vector2 = Vector2(mx, mz)

			# Do not build permanent solid road spans inside dynamic breakable bridges!
			if point_in_any_rect(mid, bridges, 0.05):
				continue

			var on_island: bool = continuous_ground or point_in_any_rect(mid, islands, -0.05)
			var angle: float = -atan2(dz, dx)

			var seg: Node3D = Node3D.new()
			seg.position = Vector3(mx, 0.0, mz)
			seg.rotation.y = angle
			road_root.add_child(seg)

			if on_island:
				# Smooth connected KR cobblestone road slab (top flush at y = 0.025, zero Z-fighting with y = 0.0 ground!)
				_add_mesh(seg, _box(seg_len + 0.04, 0.022, road_width), road_mat, Vector3(0.0, 0.014, 0.0), Vector3.ZERO, Vector3.ONE, false)
				# Beveled stone/timber curbs along both edges of the cobblestone road
				var curb_z: float = road_width * 0.5 + 0.12
				_add_mesh(seg, _box(seg_len + 0.04, 0.068, 0.24), curb_stone_mat, Vector3(0.0, 0.034, -curb_z), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(seg, _box(seg_len + 0.04, 0.068, 0.24), curb_stone_mat, Vector3(0.0, 0.034, curb_z), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(seg, _box(seg_len + 0.02, 0.036, 0.14), curb_trim_mat, Vector3(0.0, 0.078, -curb_z), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(seg, _box(seg_len + 0.02, 0.036, 0.14), curb_trim_mat, Vector3(0.0, 0.078, curb_z), Vector3.ZERO, Vector3.ONE, false)
				# Crisp inlaid directional arrow stones pointing along a -> b (+X in local space)
				if seg_len >= 2.8:
					var arrow_count: int = maxi(1, int(floor(seg_len / 4.8)))
					for ai: int in range(arrow_count):
						var ax: float = -seg_len * 0.5 + ((float(ai) + 0.5) / float(arrow_count)) * seg_len
						_add_road_arrow_stone(seg, ax, 0.030, arrow_mat, arrow_base_mat)
			else:
				# Full Viaduct Road Slab across chasms (width = 2.55, top at y = -0.04)
				_add_mesh(seg, _box(seg_len, road_h, road_width), road_mat, Vector3(0.0, -0.16, 0.0))
				var curb_z: float = road_width * 0.5 + 0.10
				_add_mesh(seg, _box(seg_len, 0.14, 0.20), curb_stone_mat, Vector3(0.0, -0.02, -curb_z), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(seg, _box(seg_len, 0.14, 0.20), curb_stone_mat, Vector3(0.0, -0.02, curb_z), Vector3.ZERO, Vector3.ONE, false)
				var piers: int = maxi(1, int(floor(seg_len / 4.2)))
				for p in range(piers):
					var px: float = -seg_len * 0.5 + ((float(p) + 0.5) / float(piers)) * seg_len
					_add_mesh(seg, _cyl(0.30, 0.38, 1.85, 8), pillar_mat, Vector3(px, -1.20, 0.0), Vector3.ZERO, Vector3.ONE, false)

		# Smooth rounded waypoint corner joints (recessed cleanly below segment top so ZERO Z-fighting!)
		for pt in path:
			var pv: Vector2 = pt_xz(pt)
			if point_in_any_rect(pv, bridges, 0.0):
				continue
			if continuous_ground or point_in_any_rect(pv, islands, -0.05):
				# Outer rounded stone curb collar (top at 0.018) + inner cobble joint (top at 0.022 < 0.025!)
				_add_mesh(road_root, _cyl(road_width * 0.5 + 0.22, road_width * 0.5 + 0.25, 0.014, 18), curb_stone_mat, Vector3(pv.x, 0.008, pv.y), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(road_root, _cyl(road_width * 0.50, road_width * 0.52, 0.018, 18), corner_mat, Vector3(pv.x, 0.011, pv.y), Vector3.ZERO, Vector3.ONE, false)
			else:
				_add_mesh(road_root, _cyl(road_width * 0.5 + 0.05, road_width * 0.5 + 0.10, 0.23, 16), corner_mat, Vector3(pv.x, -0.175, pv.y), Vector3.ZERO, Vector3.ONE, false)

	# Entrance Archways at EVERY unique spawn entrance in stage["spawns"] (fallback: first point of each path)
	var unique_spawns: Array[Vector2] = []
	var raw_spawns: Array = stage.get("spawns", [])
	for sp_v in raw_spawns:
		var sp: Vector2 = pt_xz(sp_v)
		if not _is_near_any_pt(sp, unique_spawns, 0.85):
			unique_spawns.append(sp)
	if unique_spawns.is_empty():
		for path_v in all_paths:
			if path_v is Array and not (path_v as Array).is_empty():
				var sp: Vector2 = pt_xz((path_v as Array)[0])
				if not _is_near_any_pt(sp, unique_spawns, 0.85):
					unique_spawns.append(sp)

	for sp: Vector2 in unique_spawns:
		var dir: Vector2 = _resolve_spawn_dir(sp, all_paths)
		var gate: Node3D = _create_spawn_archway(road_width, biome)
		gate.position = Vector3(sp.x - dir.x * 0.35, 0.0, sp.y - dir.y * 0.35)
		gate.rotation.y = -atan2(dir.y, dir.x)
		road_root.add_child(gate)


static func _add_road_arrow_stone(
	seg: Node3D,
	x_pos: float,
	y_pos: float,
	arrow_mat: ShaderMaterial,
	base_mat: ShaderMaterial
) -> void:
	# Recessed dark stone chevron border + crisp bright directional chevron pointing strictly +X
	var ag: Node3D = Node3D.new()
	ag.position = Vector3(x_pos, y_pos, 0.0)
	seg.add_child(ag)
	_add_mesh(ag, _box(0.46, 0.008, 0.16), base_mat, Vector3(0.02, -0.002, -0.16), Vector3(0.0, -0.68, 0.0), Vector3.ONE, false)
	_add_mesh(ag, _box(0.46, 0.008, 0.16), base_mat, Vector3(0.02, -0.002, 0.16), Vector3(0.0, 0.68, 0.0), Vector3.ONE, false)
	_add_mesh(ag, _box(0.42, 0.012, 0.11), arrow_mat, Vector3(0.04, 0.003, -0.15), Vector3(0.0, -0.68, 0.0), Vector3.ONE, false)
	_add_mesh(ag, _box(0.42, 0.012, 0.11), arrow_mat, Vector3(0.04, 0.003, 0.15), Vector3(0.0, 0.68, 0.0), Vector3.ONE, false)
	_add_mesh(ag, _box(0.28, 0.012, 0.09), arrow_mat, Vector3(-0.22, 0.003, -0.13), Vector3(0.0, -0.68, 0.0), Vector3.ONE, false)
	_add_mesh(ag, _box(0.28, 0.012, 0.09), arrow_mat, Vector3(-0.22, 0.003, 0.13), Vector3(0.0, 0.68, 0.0), Vector3.ONE, false)


static func _resolve_spawn_dir(sp: Vector2, all_paths: Array) -> Vector2:
	var best_d: float = 99999.0
	var best_dir: Vector2 = Vector2(1.0, 0.0)
	for path_v in all_paths:
		if not (path_v is Array):
			continue
		var path: Array = path_v
		if path.size() < 2:
			continue
		var p0: Vector2 = pt_xz(path[0])
		var d: float = sp.distance_to(p0)
		if d < best_d:
			var delta: Vector2 = pt_xz(path[1]) - p0
			if delta.length_squared() > 0.001:
				best_d = d
				best_dir = delta.normalized()
	return best_dir


static func _create_spawn_archway(road_width: float, biome: String) -> Node3D:
	var gate: Node3D = Node3D.new()
	var post_z: float = road_width * 0.5 + 0.30
	var span: float = post_z * 2.0 + 0.72

	var post_mat: ShaderMaterial = _toon(COL_STONE_DARK if biome != "windmill" else COL_CANYON_DARK)
	var stone_cap: ShaderMaterial = _toon(COL_STONE_LIGHT)
	var wood_mat: ShaderMaterial = _toon(COL_WOOD_DARK)
	var arch_mat: ShaderMaterial = _toon(COL_CRIMSON, { "outline": true, "outline_width": 0.015 })
	var trim_gold: ShaderMaterial = _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.24 })
	var lantern_mat: ShaderMaterial = _toon(Color(1.0, 0.90, 0.44), {
		"emission": Color(1.0, 0.78, 0.20),
		"emission_strength": 0.95,
	})

	var arch_sides: Array[float] = [-1.0, 1.0]
	for side: float in arch_sides:
		var pz: float = side * post_z
		_add_mesh(gate, _box(0.62, 0.36, 0.62), stone_cap, Vector3(0.0, 0.18, pz))
		_add_mesh(gate, _box(0.46, 1.96, 0.46), post_mat, Vector3(0.0, 1.16, pz))
		_add_mesh(gate, _box(0.56, 0.14, 0.56), stone_cap, Vector3(0.0, 2.16, pz))
		# Warm glowing gatehouse lantern sconce facing inward
		_add_mesh(gate, _box(0.10, 0.08, 0.34), wood_mat, Vector3(0.0, 1.82, pz - side * 0.28), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(gate, _cyl(0.10, 0.12, 0.22, 6), lantern_mat, Vector3(0.0, 1.66, pz - side * 0.38), Vector3.ZERO, Vector3.ONE, false)

	# Crimson-and-gold tiled village gatehouse arch header + golden crest shield
	_add_mesh(gate, _box(0.64, 0.42, span), arch_mat, Vector3(0.0, 2.38, 0.0))
	_add_mesh(gate, _box(0.76, 0.12, span + 0.16), wood_mat, Vector3(0.0, 2.64, 0.0))
	_add_mesh(gate, _box(0.54, 0.12, span - 0.18), trim_gold, Vector3(0.0, 2.74, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(gate, _box(0.68, 0.36, 0.42), trim_gold, Vector3(0.0, 2.40, 0.0), Vector3(PI * 0.25, 0.0, 0.0), Vector3.ONE, false)
	return gate


# === VILLAGE COTTAGE BUILD PLOTS & GREEN DASHED ROAD-BLOCK PADS ===
static func build_pads(root: Node3D, stage: Dictionary, animated_props: Array) -> void:
	var hearth_top_mat: ShaderMaterial = _toon(Color(0.87, 0.82, 0.74))
	var hearth_rim_mat: ShaderMaterial = _toon(Color(0.64, 0.56, 0.48))
	var stake_mat: ShaderMaterial = _toon(COL_WOOD_MID)
	var stake_cap_mat: ShaderMaterial = _toon(COL_WOOD_LIGHT)
	var cord_mat: ShaderMaterial = _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.28 })

	# 1) Compact KR Roadside House Foundations (turret_pads, scaled ~28% down for 62 x 36 map):
	#    warm stone hearth plinth (top_r=0.52, bot_r=0.58, top y = 0.10), 4 corner pegs at radius 0.50,
	#    glowing golden blueprint ring (0.40..0.50 at y = 0.125), crisp cyan center crest (r = 0.11)
	var turret_pads: Array = get_any(stage, ["turret_pads", "turretPads", "build_pads", "buildPads"], [])
	var stake_corners: Array[Vector2] = [
		Vector2(-0.354, -0.354),
		Vector2(0.354, -0.354),
		Vector2(-0.354, 0.354),
		Vector2(0.354, 0.354),
	]
	for idx in range(turret_pads.size()):
		var pv: Vector2 = pt_xz(turret_pads[idx])
		var g: Node3D = Node3D.new()
		g.position = Vector3(pv.x, 0.0, pv.y)
		root.add_child(g)

		# Compact cobblestone hearth plinth (strict vertical layers above island y = 0.0)
		_add_mesh(g, _cyl(0.58, 0.64, 0.055, 8), hearth_rim_mat, Vector3(0.0, 0.0275, 0.0), Vector3(0.0, PI / 8.0, 0.0), Vector3.ONE, false)
		_add_mesh(g, _cyl(0.52, 0.58, 0.10, 8), hearth_top_mat, Vector3(0.0, 0.05, 0.0), Vector3(0.0, PI / 8.0, 0.0), Vector3.ONE, false)

		# 4 sleek wooden survey corner pegs at radius 0.50 around the octagon foundation
		for sc: Vector2 in stake_corners:
			_add_mesh(g, _cyl(0.038, 0.048, 0.21, 6), stake_mat, Vector3(sc.x, 0.105, sc.y), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _cone(0.050, 0.06, 6), stake_cap_mat, Vector3(sc.x, 0.24, sc.y), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _torus(0.036, 0.052, 8, 5), cord_mat, Vector3(sc.x, 0.165, sc.y), Vector3.ZERO, Vector3.ONE, false)

		# Crisp glowing golden blueprint ring (0.40..0.50 at y = 0.125, zero Z-fighting with plinth y = 0.10)
		var ring_info: Dictionary = _make_ground_ring(g, 0.40, 0.50, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.92), 0.125)

		# Sleek glowing cyan center crest (r = 0.11 disc at y = 0.132 + diamond crest at y = 0.141)
		var dot_mat: StandardMaterial3D = _make_fx_mat(Color(COL_CYAN.r, COL_CYAN.g, COL_CYAN.b, 0.88), true, true, false, 0.55)
		var crest_mat: StandardMaterial3D = _make_fx_mat(Color(0.76, 0.97, 1.0, 0.96), true, true, false, 0.75)
		_add_mesh(g, _cyl(0.11, 0.11, 0.010, 16), dot_mat, Vector3(0.0, 0.132, 0.0), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _box(0.08, 0.008, 0.08), crest_mat, Vector3(0.0, 0.141, 0.0), Vector3(0.0, PI * 0.25, 0.0), Vector3.ONE, false)

		animated_props.append({
			"type": "pad_pulse",
			"node": ring_info["node"],
			"mat": ring_info["mat"],
			"base_alpha": 0.86,
			"phase": float(idx) * 0.65,
		})

	# 2) Green Road-Block Pads: cleanly above KR cobblestone road top (y = 0.025)
	var dash_mat: StandardMaterial3D = _make_fx_mat(Color(0.32, 0.90, 0.55, 0.86), true, true, false)
	var fill_mat: StandardMaterial3D = _make_fx_mat(Color(0.18, 0.77, 0.71, 0.28), true, true, false)
	var fill_plane: PlaneMesh = PlaneMesh.new()
	fill_plane.size = Vector2(1.48, 1.48)

	var road_pads: Array = get_any(stage, ["road_pads", "roadPads"], [])
	var dash_offsets: Array[float] = [-0.36, 0.36]
	for idx in range(road_pads.size()):
		var pv: Vector2 = pt_xz(road_pads[idx])
		var g: Node3D = Node3D.new()
		g.position = Vector3(pv.x, 0.0, pv.y)
		root.add_child(g)

		_add_mesh(g, fill_plane, fill_mat, Vector3(0.0, 0.036, 0.0), Vector3.ZERO, Vector3.ONE, false)

		var half: float = 0.78
		for offset: float in dash_offsets:
			_add_mesh(g, _box(0.44, 0.02, 0.09), dash_mat, Vector3(offset, 0.044, -half), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.44, 0.02, 0.09), dash_mat, Vector3(offset, 0.044, half), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.09, 0.02, 0.44), dash_mat, Vector3(-half, 0.044, offset), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.09, 0.02, 0.44), dash_mat, Vector3(half, 0.044, offset), Vector3.ZERO, Vector3.ONE, false)

		var ring_info: Dictionary = _make_ground_ring(g, 0.22, 0.34, Color(0.50, 0.93, 0.60, 0.84), 0.058)
		animated_props.append({
			"type": "pad_pulse",
			"node": ring_info["node"],
			"mat": ring_info["mat"],
			"base_alpha": 0.78,
			"phase": float(idx) * 0.9 + 1.2,
		})


# === ANCHORED MARIO PARTY 3D BRIDGES (Stone Abutments, Pilings, Solid Sub-Deck & Ramps) ===
## Builds grounded, Mario-Party-style wooden bridges with carved stone cliff abutments,
## deep timber pilings + water-splash foam collars, solid sub-deck slab, tightly fitted
## beveled planks, sloped entry ramps, chamfered corner posts with golden finials, and double rails.
static func build_bridges(root: Node3D, stage: Dictionary) -> Dictionary:
	var bridge_nodes: Dictionary = {}
	var chasm_type: String = str(get_any(stage, ["chasm_type", "chasmType"], "water"))

	var beam_mat: ShaderMaterial = _toon(COL_WOOD_DARK)
	var plank_a: ShaderMaterial = _toon(COL_WOOD_LIGHT)
	var plank_b: ShaderMaterial = _toon(COL_WOOD_MID)
	var post_mat: ShaderMaterial = _toon(Color(0.44, 0.25, 0.12))
	var gold_mat: ShaderMaterial = _toon(COL_GOLD, { "specular_strength": 0.85, "specular_shininess": 64.0 })
	var iron_mat: ShaderMaterial = _toon(COL_STONE_DARK)
	var warn_mat: ShaderMaterial = _toon(COL_CRIMSON, { "emission": COL_CRIMSON, "emission_strength": 0.48 })

	var abut_col: Color = COL_STONE_MID
	var abut_dark_col: Color = COL_STONE_DARK
	var abut_cap_col: Color = COL_STONE_LIGHT
	if chasm_type == "lava":
		abut_col = Color(0.28, 0.21, 0.30)
		abut_dark_col = Color(0.18, 0.13, 0.21)
		abut_cap_col = Color(0.42, 0.35, 0.44)
	elif chasm_type == "canyon":
		abut_col = COL_CANYON_MID
		abut_dark_col = COL_CANYON_DARK
		abut_cap_col = Color(0.90, 0.78, 0.62)

	var abut_mat: ShaderMaterial = _toon(abut_col)
	var abut_foot_mat: ShaderMaterial = _toon(abut_dark_col)
	var abut_cap_mat: ShaderMaterial = _toon(abut_cap_col)
	var foam_collar_mat: StandardMaterial3D = _make_fx_mat(Color(0.94, 0.99, 1.0, 0.78), true, true, false)
	var foam_ripple_mat: StandardMaterial3D = _make_fx_mat(Color(0.84, 0.96, 1.0, 0.46), true, true, false)

	var bridges: Array = stage.get("bridges", [])
	for b_v: Variant in bridges:
		if not (b_v is Dictionary):
			continue
		var b: Dictionary = b_v
		var bounds: Array[float] = rect_bounds(b)
		var x1: float = bounds[0]
		var z1: float = bounds[1]
		var x2: float = bounds[2]
		var z2: float = bounds[3]
		var cx: float = (x1 + x2) * 0.5
		var cz: float = (z1 + z2) * 0.5
		var dir_str: String = str(get_any(b, ["dir", "orientation"], "h"))
		var is_v: bool = (dir_str == "v")
		var span_len: float = (z2 - z1) if is_v else (x2 - x1)
		var width: float = (x2 - x1) if is_v else (z2 - z1)

		var group: Node3D = Node3D.new()
		group.position = Vector3(cx, 0.0, cz)
		if is_v:
			group.rotation.y = PI * 0.5
		root.add_child(group)

		# 1) Permanent Carved Stone Cliff Abutments at BOTH ends (y = -2.10 to +0.02, wider than deck!)
		var end_dirs: Array[float] = [-1.0, 1.0]
		for end_dir: float in end_dirs:
			var ax: float = end_dir * (span_len * 0.5 - 0.15)
			# Main masonry pier locked solidly into the island cliff
			_add_mesh(group, _box(0.64, 2.12, width + 0.52), abut_mat, Vector3(ax, -1.04, 0.0))
			# Stepped wider stone footing down to chasm bed
			_add_mesh(group, _box(0.82, 0.84, width + 0.72), abut_foot_mat, Vector3(ax, -1.68, 0.0))
			# Carved stone coping cap ledge flush at y = +0.02
			_add_mesh(group, _box(0.72, 0.14, width + 0.58), abut_cap_mat, Vector3(ax, -0.05, 0.0))
			# Twin stone side buttress cheek blocks framing the entry posts
			var cheek_zs: Array[float] = [-(width * 0.5 + 0.18), width * 0.5 + 0.18]
			for cz_off: float in cheek_zs:
				_add_mesh(group, _box(0.56, 0.24, 0.24), abut_cap_mat, Vector3(ax, 0.12, cz_off))

		# 2) Permanent 4 Sturdy Dark-Timber Vertical Pilings (y = -2.20 to -0.05) + Water-Splash Foam Collars
		var piling_xs: Array[float] = [-span_len * 0.26, span_len * 0.26]
		var piling_zs: Array[float] = [-width * 0.36, width * 0.36]
		for px: float in piling_xs:
			# Cross-bracing horizontal timber tie uniting each front/back piling pair
			_add_mesh(group, _box(0.14, 0.14, width * 0.76), beam_mat, Vector3(px, -0.58, 0.0))
			for pz: float in piling_zs:
				_add_mesh(group, _cyl(0.16, 0.21, 2.15, 10), beam_mat, Vector3(px, -1.125, pz))
				# Iron collar band near piling head
				_add_mesh(group, _cyl(0.185, 0.185, 0.10, 10), iron_mat, Vector3(px, -0.22, pz), Vector3.ZERO, Vector3.ONE, false)
				# Crisp translucent white water-splash foam collars right at water surface (y = -1.50 above -1.55 plane)
				if chasm_type == "water":
					_add_mesh(
						group,
						_torus(0.20, 0.34, 16, 6),
						foam_collar_mat,
						Vector3(px, -1.50, pz),
						Vector3.ZERO,
						Vector3(1.0, 0.22, 1.0),
						false
					)
					_add_mesh(
						group,
						_torus(0.36, 0.48, 18, 6),
						foam_ripple_mat,
						Vector3(px, -1.51, pz),
						Vector3.ZERO,
						Vector3(1.0, 0.14, 1.0),
						false
					)

		# 3) Intact Bridge Superstructure
		var intact_group: Node3D = Node3D.new()
		group.add_child(intact_group)

		# Twin longitudinal dark-oak under-beams resting directly atop pilings (y: -0.21 to -0.05)
		_add_mesh(intact_group, _box(span_len - 0.08, 0.16, 0.22), beam_mat, Vector3(0.0, -0.13, -width * 0.34))
		_add_mesh(intact_group, _box(span_len - 0.08, 0.16, 0.22), beam_mat, Vector3(0.0, -0.13, width * 0.34))

		# Continuous solid dark-oak timber sub-deck slab (centered y = 0.00, top at +0.05 -> zero see-through gaps!)
		_add_mesh(intact_group, _box(span_len - 0.15, 0.10, width - 0.14), beam_mat, Vector3(0.0, 0.00, 0.0))

		# Tightly fitted beveled wooden planks (height 0.06 centered at y = 0.07 -> top flush at +0.10!)
		var deck_len: float = maxf(0.8, span_len - 0.16)
		var plank_step: float = 0.42
		var count: int = maxi(4, int(round(deck_len / plank_step)))
		var actual_step: float = deck_len / float(count)
		for i: int in range(count):
			var px: float = -deck_len * 0.5 + (float(i) + 0.5) * actual_step
			var pmat: ShaderMaterial = plank_a if (i % 2 == 0) else plank_b
			_add_mesh(intact_group, _box(actual_step * 0.94, 0.06, width - 0.06), pmat, Vector3(px, 0.07, 0.0))
			_add_mesh(intact_group, _box(0.065, 0.024, 0.065), iron_mat, Vector3(px, 0.112, -width * 0.38), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(intact_group, _box(0.065, 0.024, 0.065), iron_mat, Vector3(px, 0.112, width * 0.38), Vector3.ZERO, Vector3.ONE, false)

		# Smooth sloped wooden entry ramps at BOTH ends (island y = 0.0 -> deck y = +0.10)
		for end_dir: float in end_dirs:
			var ramp_x: float = end_dir * (span_len * 0.5 + 0.12)
			var ramp_tilt: float = -end_dir * 0.17
			_add_mesh(
				intact_group,
				_box(0.56, 0.08, width - 0.08),
				plank_b,
				Vector3(ramp_x, 0.015, 0.0),
				Vector3(0.0, 0.0, ramp_tilt)
			)
			# Solid wedge support strip under ramp lip
			_add_mesh(
				intact_group,
				_box(0.46, 0.08, width - 0.18),
				beam_mat,
				Vector3(end_dir * (span_len * 0.5 + 0.06), -0.02, 0.0),
				Vector3(0.0, 0.0, ramp_tilt * 0.8),
				Vector3.ONE,
				false
			)

		# Sturdy chamfered corner posts with golden cap finials + double wooden side rails (top & middle)
		var post_count: int = maxi(3, int(round(span_len / 1.4)) + 1)
		var rail_zs: Array[float] = [-width * 0.5 + 0.06, width * 0.5 - 0.06]
		for rz: float in rail_zs:
			for p: int in range(post_count):
				var px: float = -span_len * 0.5 + 0.16 + (float(p) / float(post_count - 1)) * (span_len - 0.32)
				var is_corner: bool = (p == 0 or p == post_count - 1)
				if is_corner:
					# Beefy chamfered corner post + base plinth + wood collar + golden cap finial
					_add_mesh(intact_group, _box(0.22, 0.10, 0.22), post_mat, Vector3(px, 0.13, rz))
					_add_mesh(intact_group, _cyl(0.105, 0.118, 0.62, 8), post_mat, Vector3(px, 0.44, rz), Vector3(0.0, PI / 8.0, 0.0))
					_add_mesh(intact_group, _box(0.22, 0.07, 0.22), plank_a, Vector3(px, 0.76, rz))
					_add_mesh(intact_group, _cyl(0.055, 0.075, 0.07, 8), gold_mat, Vector3(px, 0.82, rz))
					_add_mesh(intact_group, _sphere(0.095, 12, 10), gold_mat, Vector3(px, 0.90, rz))
				else:
					# Intermediate chamfered post + cap + gold accent stud
					_add_mesh(intact_group, _cyl(0.085, 0.095, 0.56, 8), post_mat, Vector3(px, 0.38, rz), Vector3(0.0, PI / 8.0, 0.0))
					_add_mesh(intact_group, _box(0.17, 0.06, 0.17), plank_a, Vector3(px, 0.68, rz))
					_add_mesh(intact_group, _sphere(0.055, 8, 6), gold_mat, Vector3(px, 0.74, rz), Vector3.ZERO, Vector3.ONE, false)
			# Double wooden side rails (top handrail + middle rail) + lower timber toe-curb
			_add_mesh(intact_group, _box(span_len - 0.26, 0.09, 0.11), plank_a, Vector3(0.0, 0.62, rz))
			_add_mesh(intact_group, _box(span_len - 0.28, 0.07, 0.08), plank_b, Vector3(0.0, 0.36, rz))
			_add_mesh(intact_group, _box(span_len - 0.20, 0.08, 0.10), beam_mat, Vector3(0.0, 0.13, rz))

		# 4) Broken Bridge State (abutments & pilings remain grounded in cliffs & water!)
		var broken_group: Node3D = Node3D.new()
		broken_group.visible = false
		group.add_child(broken_group)

		for dir: float in end_dirs:
			var end_x: float = dir * (span_len * 0.5 - 0.42)
			_add_mesh(broken_group, _box(0.75, 0.09, width * 0.42), plank_a, Vector3(end_x, 0.02, -width * 0.24), Vector3(0.06, 0.15 * dir, -0.22 * dir))
			_add_mesh(broken_group, _box(0.68, 0.09, width * 0.38), plank_b, Vector3(end_x - dir * 0.08, -0.02, width * 0.24), Vector3(-0.08, -0.18 * dir, -0.28 * dir))
			_add_mesh(broken_group, _box(0.15, 0.50, 0.15), post_mat, Vector3(dir * (span_len * 0.5 - 0.18), 0.22, -width * 0.5 + 0.06), Vector3(0.0, 0.0, -0.35 * dir))
			_add_mesh(broken_group, _box(0.15, 0.50, 0.15), post_mat, Vector3(dir * (span_len * 0.5 - 0.18), 0.22, width * 0.5 - 0.06), Vector3(0.0, 0.0, -0.25 * dir))

		var warn_group: Node3D = Node3D.new()
		warn_group.position = Vector3(0.0, 0.24, 0.0)
		_add_mesh(warn_group, _box(0.88, 0.11, 0.17), warn_mat, Vector3.ZERO, Vector3(0.0, PI * 0.25, 0.0), Vector3.ONE, false)
		_add_mesh(warn_group, _box(0.88, 0.11, 0.17), warn_mat, Vector3.ZERO, Vector3(0.0, -PI * 0.25, 0.0), Vector3.ONE, false)
		broken_group.add_child(warn_group)

		var tag: Label3D = _make_label("🔧 断桥! 按交互抢修", 1.45, Color(1.0, 0.55, 0.62), 42)
		broken_group.add_child(tag)

		var bid: String = str(b.get("id", "bridge"))
		bridge_nodes[bid] = {
			"id": bid,
			"root": group,
			"intact_group": intact_group,
			"broken_group": broken_group,
			"warn_group": warn_group,
			"tag": tag,
			"data": b,
		}

	return bridge_nodes


# === DECORATIVE BIOME EDGE PROPS (Strictly Outside Walkable Play Zones) ===
static func _create_toy_pine_tree(scale_val: float = 1.0) -> Node3D:
	# Plush Mario Party rounded cloud-canopy tree with wooden trunk & glossy apples!
	var g: Node3D = Node3D.new()
	var trunk_mat: ShaderMaterial = _toon(COL_WOOD_DARK, { "outline": true, "outline_width": 0.014 })
	var leaf_dark: ShaderMaterial = _toon(COL_GRASS_DARK, { "outline": true, "outline_width": 0.015 })
	var leaf_mid: ShaderMaterial = _toon(COL_GRASS_MID, { "outline": true, "outline_width": 0.015 })
	var leaf_top: ShaderMaterial = _toon(COL_GRASS_LIGHT, { "outline": true, "outline_width": 0.014 })
	var apple_mat: ShaderMaterial = _toon(COL_CRIMSON, { "specular_strength": 0.80, "specular_shininess": 64.0 })
	_add_mesh(g, _cyl(0.22, 0.30, 0.92, 12), trunk_mat, Vector3(0.0, 0.46, 0.0))
	_add_mesh(g, _sphere(0.76, 16, 12), leaf_dark, Vector3(0.0, 1.24, 0.0), Vector3.ZERO, Vector3(1.12, 0.88, 1.12))
	_add_mesh(g, _sphere(0.56, 14, 10), leaf_mid, Vector3(-0.44, 1.38, 0.24))
	_add_mesh(g, _sphere(0.54, 14, 10), leaf_mid, Vector3(0.44, 1.34, -0.18))
	_add_mesh(g, _sphere(0.58, 16, 12), leaf_top, Vector3(0.04, 1.82, 0.06), Vector3.ZERO, Vector3(1.06, 0.92, 1.06))
	_add_mesh(g, _sphere(0.11, 10, 8), apple_mat, Vector3(-0.56, 1.32, 0.56), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _sphere(0.11, 10, 8), apple_mat, Vector3(0.52, 1.56, 0.32), Vector3.ZERO, Vector3.ONE, false)
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_shrub(scale_val: float = 1.0, has_flowers: bool = true) -> Node3D:
	var g: Node3D = Node3D.new()
	var bush_mat: ShaderMaterial = _toon(COL_GRASS_MID)
	var bush_hi: ShaderMaterial = _toon(COL_GRASS_LIGHT)
	_add_mesh(g, _sphere(0.42, 10, 8), bush_mat, Vector3(0.0, 0.28, 0.0))
	_add_mesh(g, _sphere(0.32, 10, 8), bush_hi, Vector3(-0.28, 0.22, 0.14))
	_add_mesh(g, _sphere(0.30, 10, 8), bush_hi, Vector3(0.28, 0.24, -0.10))
	if has_flowers:
		var f1: ShaderMaterial = _toon(COL_GOLD)
		var f2: ShaderMaterial = _toon(COL_PINK)
		_add_mesh(g, _sphere(0.08, 7, 6), f1, Vector3(-0.22, 0.48, 0.22), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _sphere(0.08, 7, 6), f2, Vector3(0.20, 0.52, 0.14), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _sphere(0.07, 7, 6), f1, Vector3(0.05, 0.65, -0.05), Vector3.ZERO, Vector3.ONE, false)
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_ice_crystal_cluster(
	scale_val: float,
	animated_props: Array,
	phase: float
) -> Node3D:
	var g: Node3D = Node3D.new()
	var ice_mat: ShaderMaterial = _toon(COL_ICE_MID, {
		"emission": COL_CYAN,
		"emission_strength": 0.48,
		"rim_color": Color(0.85, 0.98, 1.0),
		"rim_strength": 0.65,
		"unique": true,
	})
	var tip_mat: ShaderMaterial = _toon(COL_ICE_LIGHT, {
		"emission": Color(0.55, 0.90, 1.0),
		"emission_strength": 0.42,
	})
	_add_mesh(g, _cone(0.28, 1.35, 6), ice_mat, Vector3(0.0, 0.65, 0.0), Vector3(0.05, 0.2, -0.08))
	_add_mesh(g, _cone(0.20, 0.92, 6), tip_mat, Vector3(-0.26, 0.42, 0.14), Vector3(0.22, 0.4, 0.34))
	_add_mesh(g, _cone(0.18, 0.80, 6), ice_mat, Vector3(0.24, 0.36, -0.10), Vector3(-0.18, 0.1, -0.32))
	animated_props.append({ "type": "crystal_pulse", "node": g, "mat": ice_mat, "base_em": 0.48, "phase": phase })
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_tavern_lantern_post(scale_val: float = 1.0) -> Node3D:
	var g: Node3D = Node3D.new()
	var wood_mat: ShaderMaterial = _toon(COL_WOOD_DARK)
	var iron_mat: ShaderMaterial = _toon(COL_STONE_DARK)
	var glow_mat: ShaderMaterial = _toon(COL_LAVA_BRIGHT, { "emission": Color(1.0, 0.62, 0.10), "emission_strength": 0.95 })
	_add_mesh(g, _cyl(0.08, 0.11, 1.65, 8), wood_mat, Vector3(0.0, 0.82, 0.0))
	_add_mesh(g, _box(0.55, 0.09, 0.09), wood_mat, Vector3(0.22, 1.58, 0.0))
	_add_mesh(g, _cyl(0.14, 0.18, 0.30, 6), glow_mat, Vector3(0.42, 1.32, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _cone(0.22, 0.16, 6), iron_mat, Vector3(0.42, 1.50, 0.0))
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_cactus(scale_val: float = 1.0) -> Node3D:
	var g: Node3D = Node3D.new()
	var c_mat: ShaderMaterial = _toon(Color(0.30, 0.62, 0.35))
	var fl_mat: ShaderMaterial = _toon(Color(1.0, 0.42, 0.55))
	_add_mesh(g, _capsule(0.20, 0.92, 10), c_mat, Vector3(0.0, 0.66, 0.0))
	_add_mesh(g, _capsule(0.13, 0.40, 8), c_mat, Vector3(-0.30, 0.72, 0.0), Vector3(0.0, 0.0, 0.45))
	_add_mesh(g, _capsule(0.13, 0.34, 8), c_mat, Vector3(0.28, 0.84, 0.04), Vector3(0.0, 0.0, -0.45))
	_add_mesh(g, _sphere(0.10, 8, 7), fl_mat, Vector3(0.0, 1.34, 0.0), Vector3.ZERO, Vector3(1.0, 0.8, 1.0), false)
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_red_rock_pillar(scale_val: float = 1.0, phase: float = 0.0) -> Node3D:
	var g: Node3D = Node3D.new()
	var rock_mid: ShaderMaterial = _toon(COL_CANYON_MID)
	var rock_light: ShaderMaterial = _toon(COL_CANYON_LIGHT)
	var rock_dark: ShaderMaterial = _toon(COL_CANYON_DARK)
	_add_mesh(g, _cyl(0.55, 0.72, 0.95, 7), rock_dark, Vector3(0.0, 0.47, 0.0), Vector3(0.0, phase, 0.0))
	_add_mesh(g, _cyl(0.42, 0.56, 0.70, 7), rock_mid, Vector3(0.04, 1.15, -0.02), Vector3(0.0, phase + 0.5, 0.0))
	_add_mesh(g, _cyl(0.52, 0.38, 0.28, 7), rock_light, Vector3(0.0, 1.56, 0.0), Vector3(0.0, phase + 1.0, 0.0))
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_royal_banner(animated_props: Array, phase: float) -> Node3D:
	var g: Node3D = Node3D.new()
	var pole_mat: ShaderMaterial = _toon(COL_STONE_LIGHT)
	var gold_mat: ShaderMaterial = _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.25 })
	var flag_mat: ShaderMaterial = _toon(COL_CRIMSON)

	_add_mesh(g, _cyl(0.055, 0.07, 1.92, 8), pole_mat, Vector3(0.0, 0.96, 0.0))
	_add_mesh(g, _sphere(0.11, 8, 8), gold_mat, Vector3(0.0, 1.96, 0.0))

	var flag_pivot: Node3D = Node3D.new()
	flag_pivot.position = Vector3(0.0, 1.56, 0.0)
	g.add_child(flag_pivot)

	# Thin solid 3D pennant + gold emblem stripe (works cleanly with cull_back toon shader!)
	_add_mesh(flag_pivot, _box(0.84, 0.46, 0.045), flag_mat, Vector3(0.42, 0.0, 0.0))
	_add_mesh(flag_pivot, _box(0.78, 0.09, 0.06), gold_mat, Vector3(0.42, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, false)

	animated_props.append({ "type": "banner", "node": flag_pivot, "phase": phase })
	return g


static func _create_village_cottage(roof_col: Color, scale_val: float = 1.0) -> Node3D:
	# Cozy Animal Crossing-style miniature cottage with cream plaster walls, pitched tiled roof,
	# chimney with smoke puffs, wooden front door, and warm glowing yellow windows!
	var g: Node3D = Node3D.new()
	var stone_mat: ShaderMaterial = _toon(COL_STONE_LIGHT)
	var plaster_mat: ShaderMaterial = _toon(Color(0.98, 0.94, 0.84), { "outline": true, "outline_width": 0.014 })
	var wood_dark: ShaderMaterial = _toon(COL_WOOD_DARK)
	var wood_door: ShaderMaterial = _toon(COL_WOOD_LIGHT)
	var roof_mat: ShaderMaterial = _toon(roof_col, {
		"specular_strength": 0.35,
		"specular_shininess": 36.0,
		"outline": true,
		"outline_width": 0.016,
	})
	var ridge_mat: ShaderMaterial = _toon(COL_GOLD)
	var brick_mat: ShaderMaterial = _toon(Color(0.76, 0.36, 0.26))
	var smoke_mat: ShaderMaterial = _toon(Color(0.97, 0.97, 1.0))
	var glow_win_mat: ShaderMaterial = _toon(Color(1.0, 0.90, 0.44), {
		"emission": Color(1.0, 0.82, 0.24),
		"emission_strength": 0.88,
	})

	# Stone foundation plinth (top at y = 0.22)
	_add_mesh(g, _box(1.56, 0.22, 1.38), stone_mat, Vector3(0.0, 0.11, 0.0))

	# Warm cream plaster cottage walls (y = 0.22..1.18) + timber corner posts
	_add_mesh(g, _box(1.42, 0.96, 1.24), plaster_mat, Vector3(0.0, 0.70, 0.0))
	var corner_xs: Array[float] = [-0.69, 0.69]
	var corner_zs: Array[float] = [-0.60, 0.60]
	for cx: float in corner_xs:
		for cz: float in corner_zs:
			_add_mesh(g, _box(0.14, 0.98, 0.14), wood_dark, Vector3(cx, 0.71, cz))

	# Recessed gable attic fill strictly inside pitched roof eaves
	_add_mesh(g, _box(1.34, 0.30, 0.86), plaster_mat, Vector3(0.0, 1.33, 0.0))
	_add_mesh(g, _box(1.32, 0.22, 0.42), plaster_mat, Vector3(0.0, 1.56, 0.0))

	# Pitched colorful tiled roof + golden wood ridge beam
	_add_mesh(g, _box(1.74, 0.14, 0.98), roof_mat, Vector3(0.0, 1.48, -0.38), Vector3(0.54, 0.0, 0.0))
	_add_mesh(g, _box(1.74, 0.14, 0.98), roof_mat, Vector3(0.0, 1.48, 0.38), Vector3(-0.54, 0.0, 0.0))
	_add_mesh(g, _box(1.80, 0.12, 0.14), ridge_mat, Vector3(0.0, 1.75, 0.0))

	# Cute brick chimney + floating white smoke puffs
	_add_mesh(g, _box(0.28, 0.72, 0.28), brick_mat, Vector3(0.48, 1.66, -0.22))
	_add_mesh(g, _box(0.36, 0.10, 0.36), stone_mat, Vector3(0.48, 2.04, -0.22))
	_add_mesh(g, _sphere(0.12, 8, 7), smoke_mat, Vector3(0.48, 2.26, -0.22), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _sphere(0.16, 8, 7), smoke_mat, Vector3(0.56, 2.48, -0.18), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _sphere(0.11, 8, 7), smoke_mat, Vector3(0.66, 2.70, -0.12), Vector3.ZERO, Vector3.ONE, false)

	# Wooden front door + golden doorknob + stone welcome step (strictly proud of front wall z = +0.62)
	_add_mesh(g, _box(0.42, 0.62, 0.06), wood_dark, Vector3(0.0, 0.53, 0.645))
	_add_mesh(g, _box(0.32, 0.54, 0.05), wood_door, Vector3(0.0, 0.52, 0.675))
	_add_mesh(g, _sphere(0.04, 8, 6), ridge_mat, Vector3(0.10, 0.52, 0.715), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _box(0.54, 0.10, 0.24), stone_mat, Vector3(0.0, 0.06, 0.78), Vector3.ZERO, Vector3.ONE, false)

	# Warm glowing yellow windows (front pair + side pair)
	var win_xs: Array[float] = [-0.44, 0.44]
	for wx: float in win_xs:
		_add_mesh(g, _box(0.30, 0.30, 0.05), wood_dark, Vector3(wx, 0.80, 0.64), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _box(0.22, 0.22, 0.04), glow_win_mat, Vector3(wx, 0.80, 0.66), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _box(0.24, 0.035, 0.03), wood_dark, Vector3(wx, 0.80, 0.68), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _box(0.035, 0.24, 0.03), wood_dark, Vector3(wx, 0.80, 0.68), Vector3.ZERO, Vector3.ONE, false)
	var side_xs: Array[float] = [-0.72, 0.72]
	for sx: float in side_xs:
		var dir: float = signf(sx)
		_add_mesh(g, _box(0.05, 0.30, 0.32), wood_dark, Vector3(sx, 0.80, 0.0), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _box(0.04, 0.22, 0.24), glow_win_mat, Vector3(sx + dir * 0.02, 0.80, 0.0), Vector3.ZERO, Vector3.ONE, false)

	g.scale = Vector3.ONE * scale_val
	return g


static func _create_autumn_maple_tree(scale_val: float = 1.0) -> Node3D:
	# Vibrant crimson, burnt-orange, and golden-amber autumn maple tree for Stage 2 South Hot-Spring side!
	var g: Node3D = Node3D.new()
	var trunk_mat: ShaderMaterial = _toon(COL_WOOD_DARK, { "outline": true, "outline_width": 0.014 })
	var maple_deep: ShaderMaterial = _toon(Color(0.84, 0.20, 0.16), { "outline": true, "outline_width": 0.015 })
	var maple_orange: ShaderMaterial = _toon(Color(0.95, 0.46, 0.16), { "outline": true, "outline_width": 0.015 })
	var maple_gold: ShaderMaterial = _toon(Color(0.98, 0.74, 0.22), { "outline": true, "outline_width": 0.014 })
	_add_mesh(g, _cyl(0.22, 0.30, 0.96, 12), trunk_mat, Vector3(0.0, 0.48, 0.0))
	_add_mesh(g, _sphere(0.76, 16, 12), maple_deep, Vector3(0.0, 1.28, 0.0), Vector3.ZERO, Vector3(1.14, 0.86, 1.14))
	_add_mesh(g, _sphere(0.56, 14, 10), maple_orange, Vector3(-0.46, 1.42, 0.22))
	_add_mesh(g, _sphere(0.54, 14, 10), maple_orange, Vector3(0.46, 1.38, -0.18))
	_add_mesh(g, _sphere(0.58, 16, 12), maple_gold, Vector3(0.04, 1.84, 0.08), Vector3.ZERO, Vector3(1.06, 0.90, 1.06))
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_frosted_pine_tree(scale_val: float = 1.0) -> Node3D:
	# Crisp snow-dusted evergreen pine tree for Stage 2 North Frost side!
	var g: Node3D = Node3D.new()
	var trunk_mat: ShaderMaterial = _toon(COL_WOOD_DARK)
	var pine_mat: ShaderMaterial = _toon(Color(0.18, 0.46, 0.45), { "outline": true, "outline_width": 0.014 })
	var snow_mat: ShaderMaterial = _toon(COL_ICE_LIGHT, { "rim_color": Color(0.90, 0.98, 1.0), "rim_strength": 0.45 })
	_add_mesh(g, _cyl(0.18, 0.26, 0.74, 10), trunk_mat, Vector3(0.0, 0.37, 0.0))
	_add_mesh(g, _cone(0.84, 0.96, 10), pine_mat, Vector3(0.0, 1.06, 0.0))
	_add_mesh(g, _cone(0.66, 0.84, 10), pine_mat, Vector3(0.0, 1.56, 0.0))
	_add_mesh(g, _cone(0.48, 0.72, 10), snow_mat, Vector3(0.0, 2.02, 0.0))
	_add_mesh(g, _torus(0.42, 0.62, 14, 6), snow_mat, Vector3(0.0, 1.24, 0.0), Vector3.ZERO, Vector3(1.0, 0.42, 1.0), false)
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_windmill(animated_props: Array, phase: float) -> Node3D:
	# Charming tall stone-and-wood Spinning Village Windmill with 4 wooden cloth-sail blades!
	var g: Node3D = Node3D.new()
	var stone_mat: ShaderMaterial = _toon(Color(0.74, 0.68, 0.60), { "outline": true, "outline_width": 0.015 })
	var plaster_mat: ShaderMaterial = _toon(Color(0.97, 0.93, 0.83), { "outline": true, "outline_width": 0.015 })
	var wood_dark: ShaderMaterial = _toon(COL_WOOD_DARK)
	var wood_light: ShaderMaterial = _toon(COL_WOOD_LIGHT)
	var roof_mat: ShaderMaterial = _toon(COL_CRIMSON, { "outline": true, "outline_width": 0.016 })
	var sail_mat: ShaderMaterial = _toon(Color(0.99, 0.96, 0.86))
	var sail_trim: ShaderMaterial = _toon(Color(0.92, 0.62, 0.22))
	var gold_mat: ShaderMaterial = _toon(COL_GOLD)
	var win_mat: ShaderMaterial = _toon(Color(1.0, 0.90, 0.44), {
		"emission": Color(1.0, 0.82, 0.24),
		"emission_strength": 0.85,
	})

	# Tapered stone base + cream plaster upper tower + timber belt collar
	_add_mesh(g, _cyl(0.68, 0.94, 1.34, 10), stone_mat, Vector3(0.0, 0.67, 0.0))
	_add_mesh(g, _cyl(0.52, 0.70, 1.34, 10), plaster_mat, Vector3(0.0, 1.98, 0.0))
	_add_mesh(g, _torus(0.58, 0.74, 14, 6), wood_dark, Vector3(0.0, 1.34, 0.0))

	# Conical tiled windmill cap + golden finial
	_add_mesh(g, _cone(0.76, 0.80, 10), roof_mat, Vector3(0.0, 3.04, 0.0))
	_add_mesh(g, _sphere(0.11, 10, 8), gold_mat, Vector3(0.0, 3.48, 0.0))

	# Cute front doorway + warm glowing tower window
	_add_mesh(g, _box(0.42, 0.64, 0.14), wood_dark, Vector3(0.0, 0.34, 0.84))
	_add_mesh(g, _box(0.32, 0.56, 0.08), wood_light, Vector3(0.0, 0.34, 0.89))
	_add_mesh(g, _box(0.28, 0.28, 0.10), wood_dark, Vector3(0.0, 1.82, 0.62), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _box(0.20, 0.20, 0.06), win_mat, Vector3(0.0, 1.82, 0.66), Vector3.ZERO, Vector3.ONE, false)

	# Rotor shaft housing protruding cleanly out the front
	_add_mesh(g, _box(0.30, 0.30, 0.42), wood_dark, Vector3(0.0, 2.46, 0.54))

	# Spinning 4-blade cloth-sail windmill rotor
	var blades_pivot: Node3D = Node3D.new()
	blades_pivot.position = Vector3(0.0, 2.46, 0.78)
	blades_pivot.rotation.z = phase
	g.add_child(blades_pivot)

	_add_mesh(blades_pivot, _cyl(0.15, 0.18, 0.22, 10), wood_dark, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
	_add_mesh(blades_pivot, _sphere(0.10, 10, 8), gold_mat, Vector3(0.0, 0.0, 0.12), Vector3.ZERO, Vector3.ONE, false)

	for bi: int in range(4):
		var arm: Node3D = Node3D.new()
		arm.rotation.z = float(bi) * PI * 0.5
		blades_pivot.add_child(arm)
		# Wooden main spar + cross-battens
		_add_mesh(arm, _box(0.09, 1.50, 0.06), wood_dark, Vector3(0.0, 0.78, 0.0))
		_add_mesh(arm, _box(0.46, 0.05, 0.04), wood_light, Vector3(0.20, 0.52, -0.01), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(arm, _box(0.46, 0.05, 0.04), wood_light, Vector3(0.20, 0.96, -0.01), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(arm, _box(0.46, 0.05, 0.04), wood_light, Vector3(0.20, 1.38, -0.01), Vector3.ZERO, Vector3.ONE, false)
		# Cream canvas sailcloth panel + warm amber border strip (offset cleanly in Z for zero Z-fighting)
		_add_mesh(arm, _box(0.38, 1.06, 0.032), sail_mat, Vector3(0.22, 0.94, 0.03))
		_add_mesh(arm, _box(0.06, 1.06, 0.038), sail_trim, Vector3(0.40, 0.94, 0.032), Vector3.ZERO, Vector3.ONE, false)

	animated_props.append({
		"type": "windmill_blades",
		"node": blades_pivot,
		"speed": 1.35,
		"phase": phase,
	})
	return g


static func _create_white_village_fence(length: float = 4.2) -> Node3D:
	# Charming crisp white painted Animal Village picket fence!
	var g: Node3D = Node3D.new()
	var white_mat: ShaderMaterial = _toon(Color(0.97, 0.97, 0.99), { "outline": true, "outline_width": 0.012 })
	var cap_mat: ShaderMaterial = _toon(COL_WOOD_LIGHT)
	var picket_count: int = maxi(5, int(round(length / 0.52)))
	var step: float = length / float(picket_count - 1)
	for i: int in range(picket_count):
		var px: float = -length * 0.5 + float(i) * step
		var is_end: bool = (i == 0 or i == picket_count - 1)
		var h: float = 0.90 if is_end else 0.76
		var w: float = 0.16 if is_end else 0.11
		_add_mesh(g, _box(w, h, 0.10), white_mat, Vector3(px, h * 0.5, 0.0))
		if is_end:
			_add_mesh(g, _box(0.20, 0.08, 0.16), cap_mat, Vector3(px, h + 0.04, 0.0), Vector3.ZERO, Vector3.ONE, false)
		else:
			_add_mesh(g, _cone(0.075, 0.12, 4), white_mat, Vector3(px, h + 0.06, 0.0), Vector3(0.0, PI * 0.25, 0.0), Vector3.ONE, false)
	_add_mesh(g, _box(length + 0.08, 0.09, 0.07), white_mat, Vector3(0.0, 0.56, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _box(length + 0.08, 0.09, 0.07), white_mat, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3.ONE, false)
	return g


static func _create_flower_bed(scale_val: float = 1.0, seed_idx: int = 0) -> Node3D:
	# Timber-bordered village flower planter overflowing with bright tulips & blossoms!
	var g: Node3D = Node3D.new()
	var wood_mat: ShaderMaterial = _toon(COL_WOOD_MID)
	var soil_mat: ShaderMaterial = _toon(Color(0.38, 0.24, 0.14))
	var leaf_mat: ShaderMaterial = _toon(COL_GRASS_LIGHT)
	var fl_mats: Array[ShaderMaterial] = [
		_toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.18 }),
		_toon(COL_PINK),
		_toon(COL_CRIMSON),
		_toon(COL_CYAN),
	]
	_add_mesh(g, _box(2.10, 0.26, 1.12), wood_mat, Vector3(0.0, 0.13, 0.0))
	_add_mesh(g, _box(1.90, 0.28, 0.92), soil_mat, Vector3(0.0, 0.15, 0.0), Vector3.ZERO, Vector3.ONE, false)
	var bush_xs: Array[float] = [-0.62, 0.0, 0.62]
	for bi: int in range(bush_xs.size()):
		var bx: float = bush_xs[bi]
		_add_mesh(g, _sphere(0.32, 10, 8), leaf_mat, Vector3(bx, 0.36, 0.0), Vector3.ZERO, Vector3(1.15, 0.72, 1.05))
		var fmat: ShaderMaterial = fl_mats[(seed_idx + bi) % fl_mats.size()]
		var fmat2: ShaderMaterial = fl_mats[(seed_idx + bi + 1) % fl_mats.size()]
		_add_mesh(g, _sphere(0.11, 8, 7), fmat, Vector3(bx - 0.14, 0.56, 0.12), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _sphere(0.10, 8, 7), fmat2, Vector3(bx + 0.14, 0.58, -0.10), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _sphere(0.095, 8, 7), fmat, Vector3(bx, 0.64, 0.02), Vector3.ZERO, Vector3.ONE, false)
	g.scale = Vector3.ONE * scale_val
	return g
