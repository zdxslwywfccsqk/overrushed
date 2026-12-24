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
	lbl.set_meta("_last_lbl", text)
	return lbl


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


# === CHASM BED (y = -2.2) & WATER / LAVA / CANYON SURFACE (y = -1.55) ===
## Builds the expanded deep chasm bed and animated water/lava/canyon surface planes
## sized to frame the 37 x 14.4 stages seamlessly.
static func build_chasm_and_surface(
	root: Node3D,
	stage: Dictionary,
	animated_props: Array
) -> MeshInstance3D:
	var chasm_type: String = str(get_any(stage, ["chasm_type", "chasmType"], "water"))

	var bed_col: Color = COL_WATER_DEEP
	if chasm_type == "lava":
		bed_col = COL_LAVA_BED
	elif chasm_type == "canyon":
		bed_col = Color(0.36, 0.15, 0.09)

	# Deep chasm under-bed strictly at y = -2.2 (covers expanded 37 x 14.4 stages & camera frustum)
	var bed_mesh: PlaneMesh = PlaneMesh.new()
	bed_mesh.size = Vector2(134.0, 98.0)
	_add_mesh(root, bed_mesh, _toon(bed_col, { "rim_strength": 0.0 }), Vector3(0.0, -2.2, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# Surface plane strictly at y = -1.55
	var surf_mesh: PlaneMesh = PlaneMesh.new()
	surf_mesh.size = Vector2(130.0, 95.0)
	surf_mesh.subdivide_width = 24
	surf_mesh.subdivide_depth = 18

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
	var chasms: Array = stage.get("chasm_zones", [])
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


# === RAISED BEVELED 3D ISLANDS & OUTER PERIMETER SCENERY ===
static func build_islands(root: Node3D, stage: Dictionary, animated_props: Array) -> void:
	var chasm_type: String = str(get_any(stage, ["chasm_type", "chasmType"], "water"))
	var islands: Array = stage.get("islands", [])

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

	_build_outer_scenery(root, chasm_type, animated_props)


## Places outer Animal Village scenery strictly outside expanded walkable islands (|z| >= 10.6, |x| <= 21.0).
static func _build_outer_scenery(root: Node3D, chasm_type: String, animated_props: Array) -> void:
	# Strictly outside expanded walkable play rectangles (|z| >= 10.6, |x| <= 21.0)
	var prop_root: Node3D = Node3D.new()
	prop_root.name = "OuterScenery"
	root.add_child(prop_root)

	var roof_red: Color = COL_CRIMSON
	var roof_teal: Color = Color(0.18, 0.66, 0.62)
	var roof_amber: Color = Color(0.92, 0.60, 0.18)
	var roof_ice: Color = Color(0.28, 0.62, 0.84)

	if chasm_type == "water":
		# Stage 1: 青草橡树村 — cozy Animal Village cottages alongside rounded apple trees & flower shrubs
		var islet_mat: ShaderMaterial = _toon(COL_GRASS_MID)
		var edge_spots: Array = [
			[-20.2, -10.8, "tree", 0.0],
			[-15.4, -11.3, "cottage_red", 0.14],
			[-10.2, -10.9, "tree", 0.0],
			[-5.0, -11.2, "shrub", 0.0],
			[4.8, -11.3, "cottage_teal", -0.12],
			[10.4, -10.9, "tree", 0.0],
			[15.6, -11.3, "cottage_amber", -0.16],
			[20.4, -10.8, "tree", 0.0],
			[-20.2, 10.8, "tree", 0.0],
			[-15.2, 11.2, "shrub", 0.0],
			[-10.0, 11.3, "cottage_amber", 0.18],
			[-4.6, 11.1, "shrub", 0.0],
			[5.0, 11.1, "tree", 0.0],
			[10.6, 11.3, "cottage_red", -0.15],
			[15.4, 11.2, "shrub", 0.0],
			[20.4, 10.8, "tree", 0.0],
		]
		for i: int in range(edge_spots.size()):
			var sp: Array = edge_spots[i]
			var px: float = float(sp[0])
			var pz: float = float(sp[1])
			var kind: String = str(sp[2])
			var yaw: float = float(sp[3])
			var is_cottage: bool = kind.begins_with("cottage_")
			var r_top: float = 1.38 if is_cottage else 0.95
			var r_bot: float = 1.58 if is_cottage else 1.15
			_add_mesh(prop_root, _cyl(r_top, r_bot, 1.55, 10), islet_mat, Vector3(px, -0.82, pz))
			var obj: Node3D
			if kind == "cottage_red":
				obj = _create_village_cottage(roof_red, 0.96)
			elif kind == "cottage_teal":
				obj = _create_village_cottage(roof_teal, 0.98)
			elif kind == "cottage_amber":
				obj = _create_village_cottage(roof_amber, 0.94)
			elif kind == "tree":
				obj = _create_toy_pine_tree(0.90 + float(i % 3) * 0.12)
			else:
				obj = _create_shrub(1.02, true)
			obj.position = Vector3(px, -0.05, pz)
			obj.rotation.y = yaw
			prop_root.add_child(obj)
	elif chasm_type == "lava":
		# Stage 2: 温泉红叶村 — North Frost side (frosted pines, snowy cottages, ice crystals)
		# & South Hot-Spring side (autumn maple-red trees, warm onsen cottages, tavern lanterns)
		var ice_islet_mat: ShaderMaterial = _toon(COL_ICE_MID)
		var basalt_mat: ShaderMaterial = _toon(Color(0.29, 0.21, 0.28))
		var xs: Array[float] = [-20.2, -14.8, -9.2, -3.4, 2.6, 8.6, 14.4, 20.0]
		for i: int in range(xs.size()):
			var px: float = xs[i]
			# North Frost Rim (z = -11.1)
			var n_is_cottage: bool = (i == 1 or i == 5)
			var nr_top: float = 1.36 if n_is_cottage else 0.96
			var nr_bot: float = 1.56 if n_is_cottage else 1.16
			_add_mesh(prop_root, _cyl(nr_top, nr_bot, 1.50, 10), ice_islet_mat, Vector3(px, -0.84, -11.1))
			var n_obj: Node3D
			if n_is_cottage:
				n_obj = _create_village_cottage(roof_ice if i == 1 else roof_teal, 0.95)
				n_obj.rotation.y = 0.14 if i == 1 else -0.14
			elif i % 2 == 0:
				n_obj = _create_frosted_pine_tree(0.92 + float(i % 3) * 0.10)
			else:
				n_obj = _create_ice_crystal_cluster(0.92 + float(i % 2) * 0.22, animated_props, float(i) * 0.9)
			n_obj.position = Vector3(px, -0.10, -11.1)
			prop_root.add_child(n_obj)

			# South Hot-Spring Maple Rim (z = +11.1)
			var s_is_cottage: bool = (i == 2 or i == 6)
			var sr_top: float = 1.36 if s_is_cottage else 0.96
			var sr_bot: float = 1.56 if s_is_cottage else 1.16
			_add_mesh(prop_root, _cyl(sr_top, sr_bot, 1.50, 10), basalt_mat, Vector3(px, -0.84, 11.1))
			var s_obj: Node3D
			if s_is_cottage:
				s_obj = _create_village_cottage(roof_red if i == 2 else roof_amber, 0.95)
				s_obj.rotation.y = 0.16 if i == 2 else -0.16
			elif i % 2 == 0 or i == 1 or i == 5:
				s_obj = _create_autumn_maple_tree(0.92 + float(i % 3) * 0.10)
			else:
				s_obj = _create_tavern_lantern_post(0.92)
			s_obj.position = Vector3(px, -0.10, 11.1)
			prop_root.add_child(s_obj)
	else:
		# Stage 3: 风车高原古村 — Spinning Village Windmills, plateau cottages, cacti & red-rock mesas
		var mesa_mat: ShaderMaterial = _toon(COL_CANYON_MID)
		var xs: Array[float] = [-20.2, -14.8, -9.0, -3.0, 3.0, 9.0, 14.8, 20.2]
		for i: int in range(xs.size()):
			var px: float = xs[i]
			for s_idx: int in range(2):
				var pz: float = -11.2 if s_idx == 0 else 11.2
				var is_windmill: bool = (
					(s_idx == 0 and (i == 1 or i == 3 or i == 6))
					or (s_idx == 1 and (i == 2 or i == 5))
				)
				var is_cottage: bool = (
					(s_idx == 0 and (i == 4))
					or (s_idx == 1 and (i == 1 or i == 6))
				)
				var mr_top: float = 1.44 if (is_windmill or is_cottage) else 1.02
				var mr_bot: float = 1.66 if (is_windmill or is_cottage) else 1.26
				_add_mesh(prop_root, _cyl(mr_top, mr_bot, 1.50, 8), mesa_mat, Vector3(px, -0.84, pz))
				if is_windmill:
					var wm: Node3D = _create_windmill(animated_props, float(i) * 1.1 + float(s_idx) * 2.3)
					wm.position = Vector3(px, -0.10, pz)
					wm.rotation.y = 0.12 if px < 0.0 else -0.12
					prop_root.add_child(wm)
				elif is_cottage:
					var cot: Node3D = _create_village_cottage(roof_amber if (i + s_idx) % 2 == 0 else roof_red, 0.96)
					cot.position = Vector3(px, -0.10, pz)
					cot.rotation.y = 0.14 if px < 0.0 else -0.14
					prop_root.add_child(cot)
				elif (i + s_idx) % 2 == 0:
					var cac: Node3D = _create_cactus(0.92 + float(i % 2) * 0.18)
					cac.position = Vector3(px, -0.10, pz)
					prop_root.add_child(cac)
				else:
					var pillar: Node3D = _create_red_rock_pillar(0.86 + float(i % 2) * 0.18, float(i) * 0.7)
					pillar.position = Vector3(px, -0.10, pz)
					prop_root.add_child(pillar)


# === VIADUCT & PAVED COBBLESTONE ROADS (pattern_mode = 5) + SPAWN ARCHWAYS ===
static func build_roads(root: Node3D, stage: Dictionary) -> void:
	var chasm_type: String = str(get_any(stage, ["chasm_type", "chasmType"], "water"))
	var road_width: float = 1.90
	var road_h: float = 0.24

	var road_col: Color = COL_DIRT_ROAD
	var road_sec: Color = COL_DIRT_ROAD_ALT
	var curb_col: Color = COL_DIRT_EDGE
	var corner_col: Color = Color(0.76, 0.56, 0.35)
	var pillar_col: Color = COL_STONE_DARK

	if chasm_type == "lava":
		road_col = Color(0.50, 0.52, 0.62)
		road_sec = Color(0.41, 0.43, 0.53)
		curb_col = Color(0.32, 0.30, 0.39)
		corner_col = Color(0.38, 0.40, 0.50)
	elif chasm_type == "canyon":
		road_col = Color(0.92, 0.77, 0.55)
		road_sec = Color(0.83, 0.65, 0.42)
		curb_col = COL_CANYON_DARK
		corner_col = Color(0.80, 0.62, 0.39)
		pillar_col = COL_CANYON_DARK

	var road_mat: ShaderMaterial = _toon(road_col, {
		"secondary": road_sec,
		"pattern_mode": 5,
		"pattern_scale": 0.55,
	})
	var curb_mat: ShaderMaterial = _toon(curb_col)
	var corner_mat: ShaderMaterial = _toon(corner_col)
	var pillar_mat: ShaderMaterial = _toon(pillar_col)

	var road_root: Node3D = Node3D.new()
	road_root.name = "ViaductRoads"
	root.add_child(road_root)

	var islands: Array = stage.get("islands", [])
	var bridges: Array = stage.get("bridges", [])
	var path_top: Array = get_any(stage, ["path_top", "pathTop"], [])
	var path_bot: Array = get_any(stage, ["path_bot", "pathBot"], [])
	var all_paths: Array = [path_top, path_bot]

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

			var on_island: bool = point_in_any_rect(mid, islands, -0.05)
			var angle: float = -atan2(dz, dx)

			var seg: Node3D = Node3D.new()
			seg.position = Vector3(mx, 0.0, mz)
			seg.rotation.y = angle
			road_root.add_child(seg)

			if on_island:
				# Thin flush cobblestone paving strip cleanly ABOVE island top y = 0.0 and BELOW road pads y = 0.02!
				_add_mesh(seg, _box(seg_len, 0.012, road_width * 0.88), road_mat, Vector3(0.0, 0.008, 0.0), Vector3.ZERO, Vector3.ONE, false)
			else:
				# Full Viaduct Road Slab: BoxMesh(len, 0.24, 1.9) centered at y = -0.16 (top at y = -0.04!)
				_add_mesh(seg, _box(seg_len, road_h, road_width), road_mat, Vector3(0.0, -0.16, 0.0))
				# Side curbs placed cleanly outside the 1.9m slab edges
				_add_mesh(seg, _box(seg_len, 0.14, 0.16), curb_mat, Vector3(0.0, -0.02, -road_width * 0.5 - 0.08), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(seg, _box(seg_len, 0.14, 0.16), curb_mat, Vector3(0.0, -0.02, road_width * 0.5 + 0.08), Vector3.ZERO, Vector3.ONE, false)
				# Stone support viaduct piers down to chasm bed
				var piers: int = maxi(1, int(floor(seg_len / 4.2)))
				for p in range(piers):
					var px: float = -seg_len * 0.5 + ((float(p) + 0.5) / float(piers)) * seg_len
					_add_mesh(seg, _cyl(0.28, 0.36, 1.85, 8), pillar_mat, Vector3(px, -1.20, 0.0), Vector3.ZERO, Vector3.ONE, false)

		# Corner joint cylinders (slightly below segment top so ZERO Z-fighting!)
		for pt in path:
			var pv: Vector2 = pt_xz(pt)
			if point_in_any_rect(pv, bridges, 0.0):
				continue
			if point_in_any_rect(pv, islands, -0.05):
				# On-island recessed cobble joint (top at +0.011, cleanly below paving top +0.014!)
				_add_mesh(road_root, _cyl(road_width * 0.44, road_width * 0.46, 0.010, 14), corner_mat, Vector3(pv.x, 0.006, pv.y), Vector3.ZERO, Vector3.ONE, false)
			else:
				# Viaduct corner cylinder centered at y = -0.175 (height 0.23 -> top at -0.06, below -0.04!)
				_add_mesh(road_root, _cyl(road_width * 0.5 + 0.05, road_width * 0.5 + 0.10, 0.23, 14), corner_mat, Vector3(pv.x, -0.175, pv.y), Vector3.ZERO, Vector3.ONE, false)

	# West Enemy Spawn Archways framing each lane entrance
	var post_mat: ShaderMaterial = _toon(COL_STONE_DARK)
	var arch_mat: ShaderMaterial = _toon(COL_CRIMSON)
	var trim_gold: ShaderMaterial = _toon(COL_GOLD)
	for path_v in all_paths:
		if not (path_v is Array):
			continue
		var path: Array = path_v
		if path.is_empty():
			continue
		var start_pt: Vector2 = pt_xz(path[0])
		var gate_x: float = start_pt.x - 0.35
		var gate: Node3D = Node3D.new()
		gate.position = Vector3(gate_x, 0.0, start_pt.y)
		_add_mesh(gate, _box(0.38, 1.65, 0.38), post_mat, Vector3(0.0, 0.72, -1.08))
		_add_mesh(gate, _box(0.38, 1.65, 0.38), post_mat, Vector3(0.0, 0.72, 1.08))
		_add_mesh(gate, _box(0.46, 0.34, 2.62), arch_mat, Vector3(0.0, 1.60, 0.0))
		_add_mesh(gate, _box(0.50, 0.08, 2.48), trim_gold, Vector3(0.0, 1.79, 0.0), Vector3.ZERO, Vector3.ONE, false)
		road_root.add_child(gate)


# === VILLAGE COTTAGE BUILD PLOTS & GREEN DASHED ROAD-BLOCK PADS ===
static func build_pads(root: Node3D, stage: Dictionary, animated_props: Array) -> void:
	var hearth_top_mat: ShaderMaterial = _toon(Color(0.87, 0.82, 0.74))
	var hearth_rim_mat: ShaderMaterial = _toon(Color(0.64, 0.56, 0.48))
	var stake_mat: ShaderMaterial = _toon(COL_WOOD_MID)
	var stake_cap_mat: ShaderMaterial = _toon(COL_WOOD_LIGHT)
	var cord_mat: ShaderMaterial = _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.28 })

	# 1) Animal Village House Foundations (turret_pads): warm stone hearth plinth (top y = 0.11),
	#    4 wooden corner stakes, glowing golden blueprint ring (y = 0.138), tiny cyan center emblem (y = 0.145)
	var turret_pads: Array = get_any(stage, ["turret_pads", "turretPads", "build_pads", "buildPads"], [])
	var stake_corners: Array[Vector2] = [
		Vector2(-0.62, -0.62),
		Vector2(0.62, -0.62),
		Vector2(-0.62, 0.62),
		Vector2(0.62, 0.62),
	]
	for idx in range(turret_pads.size()):
		var pv: Vector2 = pt_xz(turret_pads[idx])
		var g: Node3D = Node3D.new()
		g.position = Vector3(pv.x, 0.0, pv.y)
		root.add_child(g)

		# Warm cobblestone hearth plinth (strict vertical layers above island y = 0.0)
		_add_mesh(g, _cyl(0.80, 0.88, 0.07, 8), hearth_rim_mat, Vector3(0.0, 0.035, 0.0), Vector3(0.0, PI / 8.0, 0.0), Vector3.ONE, false)
		_add_mesh(g, _cyl(0.66, 0.70, 0.11, 8), hearth_top_mat, Vector3(0.0, 0.055, 0.0), Vector3(0.0, PI / 8.0, 0.0), Vector3.ONE, false)

		# 4 adorable wooden survey corner stakes around the octagon foundation
		for sc: Vector2 in stake_corners:
			_add_mesh(g, _cyl(0.052, 0.064, 0.28, 6), stake_mat, Vector3(sc.x, 0.14, sc.y), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _cone(0.066, 0.08, 6), stake_cap_mat, Vector3(sc.x, 0.32, sc.y), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _torus(0.048, 0.070, 8, 5), cord_mat, Vector3(sc.x, 0.22, sc.y), Vector3.ZERO, Vector3.ONE, false)

		# Crisp glowing golden blueprint ring (strictly at y = 0.138, zero Z-fighting with plinth y = 0.11)
		var ring_info: Dictionary = _make_ground_ring(g, 0.56, 0.70, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.92), 0.138)

		# Tiny glowing cyan center emblem (y = 0.144 disc + y = 0.154 diamond crest)
		var dot_mat: StandardMaterial3D = _make_fx_mat(Color(COL_CYAN.r, COL_CYAN.g, COL_CYAN.b, 0.88), true, true, false, 0.55)
		var crest_mat: StandardMaterial3D = _make_fx_mat(Color(0.76, 0.97, 1.0, 0.96), true, true, false, 0.75)
		_add_mesh(g, _cyl(0.16, 0.16, 0.012, 16), dot_mat, Vector3(0.0, 0.144, 0.0), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _box(0.11, 0.010, 0.11), crest_mat, Vector3(0.0, 0.154, 0.0), Vector3(0.0, PI * 0.25, 0.0), Vector3.ONE, false)

		animated_props.append({
			"type": "pad_pulse",
			"node": ring_info["node"],
			"mat": ring_info["mat"],
			"base_alpha": 0.86,
			"phase": float(idx) * 0.65,
		})

	# 2) Green Road-Block Pads: translucent marker cleanly at y = 0.02, ring at y = 0.045
	var dash_mat: StandardMaterial3D = _make_fx_mat(Color(0.32, 0.90, 0.55, 0.86), true, true, false)
	var fill_mat: StandardMaterial3D = _make_fx_mat(Color(0.18, 0.77, 0.71, 0.28), true, true, false)
	var fill_plane: PlaneMesh = PlaneMesh.new()
	fill_plane.size = Vector2(1.36, 1.36)

	var road_pads: Array = get_any(stage, ["road_pads", "roadPads"], [])
	var dash_offsets: Array[float] = [-0.32, 0.32]
	for idx in range(road_pads.size()):
		var pv: Vector2 = pt_xz(road_pads[idx])
		var g: Node3D = Node3D.new()
		g.position = Vector3(pv.x, 0.0, pv.y)
		root.add_child(g)

		_add_mesh(g, fill_plane, fill_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3.ONE, false)

		var half: float = 0.72
		for offset: float in dash_offsets:
			_add_mesh(g, _box(0.42, 0.02, 0.09), dash_mat, Vector3(offset, 0.03, -half), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.42, 0.02, 0.09), dash_mat, Vector3(offset, 0.03, half), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.09, 0.02, 0.42), dash_mat, Vector3(-half, 0.03, offset), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.09, 0.02, 0.42), dash_mat, Vector3(half, 0.03, offset), Vector3.ZERO, Vector3.ONE, false)

		var ring_info: Dictionary = _make_ground_ring(g, 0.20, 0.31, Color(0.50, 0.93, 0.60, 0.84), 0.045)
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
