class_name StageProps
extends RefCounted

## OverRushed — Interactive 3D Stations & Animal Village Landmarks Builder (Godot 4.4)
## Builds Berry/Chili Village Supply Stalls, Mountain Water Wells, Wok hearth stations,
## Twin Village Resonance Levers, Twin Village Bell Towers, Gold-and-Crimson Gem Slot Pavilions,
## Striped-Tent Lucky Arcade Houses, the 4-Rune Summoning Altar, and the Village Elder Great Oak Treehouse.

const StageTerrainRef = preload("res://src/world/stage_terrain.gd")


# === INTERACTIVE STATIONS ===
static func build_crate_dispenser(st: Dictionary, gives: String) -> Node3D:
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var wood_light: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_LIGHT)
	var wood_dark: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_DARK)
	var is_berry: bool = (gives == "raw_berry")
	var trim_col: Color = Color(0.52, 0.30, 0.94) if is_berry else StageTerrainRef.COL_CRIMSON
	var trim_mat: ShaderMaterial = StageTerrainRef._toon(trim_col, {
		"emission": trim_col,
		"emission_strength": 0.16,
		"outline": true,
		"outline_width": 0.015,
	})
	var cream_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.99, 0.95, 0.85))
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"specular_strength": 0.78,
		"specular_shininess": 56.0,
	})
	var leaf_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GRASS_LIGHT)

	# Bigger sturdy wooden village market crate base (unmistakable silhouette from 44m camera!)
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.48, 0.84, 1.48), wood_light, Vector3(0.0, 0.42, 0.0))
	var post_offsets: Array[float] = [-0.68, 0.68]
	for ox: float in post_offsets:
		for oz: float in post_offsets:
			StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.20, 0.96, 0.20), wood_dark, Vector3(ox, 0.48, oz))
			# Tall sturdy timber canopy posts rising over the market stall
			StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.068, 0.080, 1.32, 8), wood_dark, Vector3(ox, 1.42, oz))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.56, 0.22, 1.56), trim_mat, Vector3(0.0, 0.76, 0.0))

	# Horizontal timber awning eaves beams
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.56, 0.10, 0.11), wood_light, Vector3(0.0, 1.98, -0.68))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.56, 0.10, 0.11), wood_light, Vector3(0.0, 1.98, 0.68))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.11, 0.10, 1.52), wood_light, Vector3(-0.68, 1.98, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.11, 0.10, 1.52), wood_light, Vector3(0.68, 1.98, 0.0))

	# Bold colorful striped village stall canvas awning (5 alternating stripes, pitched roof)
	var stripe_w: float = 0.36
	for si: int in range(5):
		var sx: float = (float(si) - 2.0) * stripe_w
		var smat: ShaderMaterial = trim_mat if (si % 2 == 0) else cream_mat
		StageTerrainRef._add_mesh(g, StageTerrainRef._box(stripe_w * 0.96, 0.10, 1.02), smat, Vector3(sx, 2.24, -0.42), Vector3(0.42, 0.0, 0.0))
		StageTerrainRef._add_mesh(g, StageTerrainRef._box(stripe_w * 0.96, 0.10, 1.02), smat, Vector3(sx, 2.24, 0.42), Vector3(-0.42, 0.0, 0.0))
		# Scalloped front awning valance tab
		StageTerrainRef._add_mesh(g, StageTerrainRef._box(stripe_w * 0.88, 0.18, 0.08), smat, Vector3(sx, 1.96, 0.88), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.88, 0.12, 0.14), gold_mat, Vector3(0.0, 2.46, 0.0))

	# Giant iconic 3D Fruit Sign perched atop the awning ridge (100% readable with ZERO text!)
	var sign_grp: Node3D = Node3D.new()
	sign_grp.position = Vector3(0.0, 2.86, 0.0)
	g.add_child(sign_grp)
	StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._cyl(0.06, 0.08, 0.28, 8), gold_mat, Vector3(0.0, -0.26, 0.0))
	if is_berry:
		# Plump glossy 3-berry purple cluster + green crown leaves
		var berry_hi: ShaderMaterial = StageTerrainRef._toon(Color(0.62, 0.32, 0.98), {
			"specular_strength": 0.86,
			"specular_shininess": 68.0,
			"emission": Color(0.50, 0.22, 0.88),
			"emission_strength": 0.28,
			"outline": true,
			"outline_width": 0.016,
		})
		StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._sphere(0.30, 14, 10), berry_hi, Vector3(-0.20, 0.04, 0.08))
		StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._sphere(0.28, 14, 10), berry_hi, Vector3(0.22, 0.02, -0.06))
		StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._sphere(0.32, 14, 10), berry_hi, Vector3(0.0, 0.24, 0.0))
		StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._cone(0.24, 0.16, 6), leaf_mat, Vector3(0.0, 0.56, 0.0))
	else:
		# Giant fiery glossy curved red chili pepper + bright green stem
		var chili_hi: ShaderMaterial = StageTerrainRef._toon(Color(1.0, 0.18, 0.14), {
			"specular_strength": 0.88,
			"specular_shininess": 72.0,
			"emission": Color(0.95, 0.18, 0.08),
			"emission_strength": 0.34,
			"outline": true,
			"outline_width": 0.016,
		})
		StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._capsule(0.20, 0.54, 12), chili_hi, Vector3(0.0, 0.14, 0.0), Vector3(0.0, 0.0, -0.62))
		StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._cone(0.18, 0.42, 10), chili_hi, Vector3(0.36, -0.08, 0.0), Vector3(0.0, 0.0, -1.28))
		StageTerrainRef._add_mesh(sign_grp, StageTerrainRef._cyl(0.06, 0.14, 0.26, 8), leaf_mat, Vector3(-0.28, 0.42, 0.0), Vector3(0.0, 0.0, 0.52))

	# Overflowing pile of oversized 3D fruit items nestled on top of the crate
	var offsets: Array = [
		[Vector3(-0.34, 0.86, -0.24), 0.3],
		[Vector3(0.34, 0.86, -0.22), -0.4],
		[Vector3(0.0, 0.90, 0.26), 0.8],
		[Vector3(-0.24, 1.00, 0.08), 1.4],
		[Vector3(0.26, 0.98, 0.16), -1.1],
		[Vector3(0.0, 1.06, -0.06), 0.2],
	]
	for entry_v in offsets:
		var entry: Array = entry_v
		var item: Node3D = _create_item_mesh(gives)
		item.position = entry[0] as Vector3
		item.rotation.y = float(entry[1])
		item.scale = Vector3.ONE * 1.12
		g.add_child(item)

	var default_lbl: String = "浆果谷仓" if is_berry else "红椒库房"
	var lbl_col: Color = Color(0.86, 0.74, 1.0) if is_berry else Color(1.0, 0.76, 0.72)
	g.add_child(StageTerrainRef._make_label(str(st.get("label", default_lbl)), 2.52, lbl_col))
	return g


static func build_water_well(st: Dictionary, animated_props: Array) -> Node3D:
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var stone_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_LIGHT)
	var stone_dark: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_MID)
	var wood_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_DARK)
	var roof_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.16, 0.62, 0.56))
	var water_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_CYAN, {
		"emission": StageTerrainRef.COL_CYAN,
		"emission_strength": 0.40,
	})
	var ice_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_ICE_LIGHT)

	# Cobblestone well base + torus coping rim
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.68, 0.76, 0.68, 12), stone_mat, Vector3(0.0, 0.34, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._torus(0.56, 0.76, 16, 8), stone_dark, Vector3(0.0, 0.68, 0.0))

	# Sparkling blue water & floating ice cubes
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.57, 0.57, 0.06, 12), water_mat, Vector3(0.0, 0.62, 0.0), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.18, 0.14, 0.18), ice_mat, Vector3(-0.16, 0.68, 0.12), Vector3(0.2, 0.6, 0.1), Vector3.ONE, false)
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.14, 0.12, 0.14), ice_mat, Vector3(0.20, 0.68, -0.10), Vector3(-0.2, 0.3, 0.2), Vector3.ONE, false)

	# Wooden posts, winch bar & pitched roof
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.07, 0.08, 1.38, 8), wood_mat, Vector3(-0.60, 1.25, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.07, 0.08, 1.38, 8), wood_mat, Vector3(0.60, 1.25, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.055, 0.055, 1.30, 8), wood_mat, Vector3(0.0, 1.48, 0.0), Vector3(0.0, 0.0, PI * 0.5))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.56, 0.12, 0.74), roof_mat, Vector3(0.0, 2.02, -0.28), Vector3(0.48, 0.0, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.56, 0.12, 0.74), roof_mat, Vector3(0.0, 2.02, 0.28), Vector3(-0.48, 0.0, 0.0))

	# Hanging mini ice bucket
	var bucket: Node3D = _create_item_mesh("ice_water")
	bucket.position = Vector3(0.0, 0.92, 0.0)
	bucket.scale = Vector3.ONE * 0.75
	g.add_child(bucket)
	animated_props.append({ "type": "bob", "node": bucket, "base_y": 0.92, "amp": 0.06, "speed": 2.2, "phase": 0.4 })

	g.add_child(StageTerrainRef._make_label(str(st.get("label", "冰水井")), 2.68, Color(0.66, 0.95, 1.0)))
	return g


static func build_wok_station(st: Dictionary) -> Dictionary:
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var brick_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.78, 0.33, 0.24))
	var counter_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_LIGHT)
	var iron_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.17, 0.18, 0.26))
	var iron_double: StandardMaterial3D = StageTerrainRef._make_fx_mat(Color(0.15, 0.16, 0.24), false, true, true)
	var wood_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_LIGHT)

	# Brick hearth stove body + stone counter top + firebox recess
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.26, 0.76, 1.18), brick_mat, Vector3(0.0, 0.38, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.36, 0.12, 1.28), counter_mat, Vector3(0.0, 0.80, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.66, 0.38, 0.10), iron_mat, Vector3(0.0, 0.34, 0.56), Vector3.ZERO, Vector3.ONE, false)

	# Cast-iron Wok bowl (hemisphere flipped downward) + rim + wooden handles
	var bowl_mesh: SphereMesh = SphereMesh.new()
	bowl_mesh.radius = 0.56
	bowl_mesh.height = 0.56
	bowl_mesh.radial_segments = 16
	bowl_mesh.rings = 8
	bowl_mesh.is_hemisphere = true
	StageTerrainRef._add_mesh(g, bowl_mesh, iron_double, Vector3(0.0, 1.16, 0.0), Vector3(PI, 0.0, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._torus(0.51, 0.58, 18, 6), iron_mat, Vector3(0.0, 1.16, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.055, 0.055, 0.36, 8), wood_mat, Vector3(-0.66, 1.16, 0.0), Vector3(0.0, 0.0, PI * 0.5 - 0.25))
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.055, 0.055, 0.36, 8), wood_mat, Vector3(0.66, 1.16, 0.0), Vector3(0.0, 0.0, PI * 0.5 + 0.25))

	# Flickering burner flame mesh
	var flame_mesh: Node3D = Node3D.new()
	var flame_outer: ShaderMaterial = StageTerrainRef._toon(Color(1.0, 0.42, 0.0), { "emission": Color(1.0, 0.33, 0.0), "emission_strength": 0.90 })
	var flame_inner: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, { "emission": StageTerrainRef.COL_GOLD_EMIT, "emission_strength": 1.05 })
	StageTerrainRef._add_mesh(flame_mesh, StageTerrainRef._cone(0.28, 0.40, 7), flame_outer, Vector3(0.0, 0.90, 0.0), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(flame_mesh, StageTerrainRef._cone(0.16, 0.28, 6), flame_inner, Vector3(0.0, 0.90, 0.0), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(flame_mesh, StageTerrainRef._sphere(0.17, 8, 7), flame_inner, Vector3(0.0, 0.32, 0.58), Vector3.ZERO, Vector3(1.2, 0.8, 0.5), false)
	g.add_child(flame_mesh)

	# Content anchor inside the wok bowl
	var content_anchor: Node3D = Node3D.new()
	content_anchor.position = Vector3(0.0, 0.88, 0.0)
	g.add_child(content_anchor)

	# Progress ring around wok base
	var ring_col: Color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.90)
	var ring_info: Dictionary = StageTerrainRef._make_ground_ring(g, 0.76, 0.94, ring_col, 0.08)
	var progress_ring: MeshInstance3D = ring_info["node"]
	progress_ring.visible = false

	# Fire hazard mesh (big flames when wok catches fire!)
	var fire_mesh: Node3D = Node3D.new()
	fire_mesh.position = Vector3(0.0, 1.05, 0.0)
	var big_fire: ShaderMaterial = StageTerrainRef._toon(Color(1.0, 0.23, 0.12), { "emission": Color(1.0, 0.16, 0.0), "emission_strength": 1.05 })
	var hot_core: ShaderMaterial = StageTerrainRef._toon(Color(1.0, 0.88, 0.40), { "emission": Color(1.0, 0.80, 0.0), "emission_strength": 1.15 })
	StageTerrainRef._add_mesh(fire_mesh, StageTerrainRef._cone(0.48, 1.15, 7), big_fire, Vector3(0.0, 0.45, 0.0), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(fire_mesh, StageTerrainRef._cone(0.32, 0.85, 7), hot_core, Vector3(0.16, 0.35, 0.14), Vector3(0.12, 0.0, -0.18), Vector3.ONE, false)
	StageTerrainRef._add_mesh(fire_mesh, StageTerrainRef._cone(0.30, 0.78, 7), big_fire, Vector3(-0.18, 0.32, -0.10), Vector3(-0.10, 0.0, 0.22), Vector3.ONE, false)
	fire_mesh.visible = false
	g.add_child(fire_mesh)

	# Ice freeze hazard mesh (frost cube encasing wok!)
	var ice_mesh: Node3D = Node3D.new()
	var frost_mat: StandardMaterial3D = StageTerrainRef._make_fx_mat(Color(0.56, 0.88, 0.94, 0.70), false, false, false, 0.45)
	StageTerrainRef._add_mesh(ice_mesh, StageTerrainRef._box(1.48, 1.38, 1.40), frost_mat, Vector3(0.0, 0.72, 0.0), Vector3(0.0, 0.08, 0.0), Vector3.ONE, false)
	StageTerrainRef._add_mesh(ice_mesh, StageTerrainRef._cone(0.30, 0.65, 5), frost_mat, Vector3(0.48, 1.55, 0.32), Vector3(0.2, 0.4, -0.2), Vector3.ONE, false)
	StageTerrainRef._add_mesh(ice_mesh, StageTerrainRef._cone(0.24, 0.55, 5), frost_mat, Vector3(-0.45, 1.48, -0.28), Vector3(-0.2, 0.2, 0.2), Vector3.ONE, false)
	ice_mesh.visible = false
	g.add_child(ice_mesh)

	var base_label: String = str(st.get("label", "爆炒灶"))
	var tag: Label3D = StageTerrainRef._make_label(base_label, 2.30, Color(1.0, 0.95, 0.84))
	g.add_child(tag)

	return {
		"id": str(st.get("id", "wok")),
		"root": g,
		"flame_mesh": flame_mesh,
		"content_anchor": content_anchor,
		"progress_ring": progress_ring,
		"progress_mat": ring_info["mat"],
		"fire_mesh": fire_mesh,
		"ice_mesh": ice_mesh,
		"tag": tag,
		"base_label": base_label,
		"last_item_key": "",
	}


static func build_lever_station(st: Dictionary) -> Dictionary:
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var base_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_DARK)
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.28,
	})
	var knob_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_CRIMSON, {
		"emission": StageTerrainRef.COL_CRIMSON,
		"emission_strength": 0.28,
		"unique": true,
	})

	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.96, 0.36, 0.76), base_mat, Vector3(0.0, 0.18, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.04, 0.10, 0.84), gold_mat, Vector3(0.0, 0.38, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.62, 0.08, 0.18), StageTerrainRef._toon(StageTerrainRef.COL_INK), Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3.ONE, false)

	var handle_pivot: Node3D = Node3D.new()
	handle_pivot.position = Vector3(0.0, 0.40, 0.0)
	handle_pivot.rotation.z = 0.42
	StageTerrainRef._add_mesh(handle_pivot, StageTerrainRef._cyl(0.065, 0.08, 0.96, 8), gold_mat, Vector3(0.0, 0.48, 0.0))
	StageTerrainRef._add_mesh(handle_pivot, StageTerrainRef._sphere(0.22, 12, 10), knob_mat, Vector3(0.0, 1.02, 0.0))
	g.add_child(handle_pivot)

	var ring_col: Color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.72)
	var ring_info: Dictionary = StageTerrainRef._make_ground_ring(g, 0.64, 0.82, ring_col, 0.06)

	var side: String = _resolve_side(st)
	var base_label: String = str(st.get("label", "左合体杆" if side == "left" else "右合体杆"))
	var tag: Label3D = StageTerrainRef._make_label(base_label, 2.08, Color(1.0, 0.94, 0.80))
	g.add_child(tag)

	return {
		"id": str(st.get("id", "lever_" + side)),
		"side": side,
		"root": g,
		"handle_pivot": handle_pivot,
		"glow_ring": ring_info["node"],
		"glow_mat": ring_info["mat"],
		"knob_mat": knob_mat,
		"tag": tag,
		"base_label": base_label,
	}


static func build_coop_bell_station(st: Dictionary) -> Dictionary:
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var plinth_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_LIGHT)
	var pillar_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_CRIMSON)
	var roof_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.82, 0.22, 0.30), {
		"specular_strength": 0.45,
		"specular_shininess": 48.0,
		"outline": true,
		"outline_width": 0.014,
	})
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.35,
		"unique": true,
	})

	# Ornate octagonal stone plinth
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.76, 0.88, 0.24, 8), plinth_mat, Vector3(0.0, 0.12, 0.0))

	# Twin painted belfry pillars + crossbeam + temple spire cap
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.10, 0.12, 1.72, 8), pillar_mat, Vector3(-0.52, 1.04, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.10, 0.12, 1.72, 8), pillar_mat, Vector3(0.52, 1.04, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.42, 0.18, 0.34), pillar_mat, Vector3(0.0, 1.90, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._cone(0.95, 0.46, 4), roof_mat, Vector3(0.0, 2.22, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._sphere(0.14, 10, 8), gold_mat, Vector3(0.0, 2.50, 0.0))

	# Swinging Golden Bell Pivot
	var bell_pivot: Node3D = Node3D.new()
	bell_pivot.position = Vector3(0.0, 1.80, 0.0)
	StageTerrainRef._add_mesh(bell_pivot, StageTerrainRef._cyl(0.16, 0.36, 0.62, 14), gold_mat, Vector3(0.0, -0.44, 0.0))
	StageTerrainRef._add_mesh(bell_pivot, StageTerrainRef._torus(0.30, 0.42, 16, 8), gold_mat, Vector3(0.0, -0.74, 0.0))
	StageTerrainRef._add_mesh(bell_pivot, StageTerrainRef._sphere(0.11, 10, 8), StageTerrainRef._toon(Color(1.0, 0.62, 0.11)), Vector3(0.0, -0.82, 0.0))
	g.add_child(bell_pivot)

	# Floor resonance ring
	var ring_col: Color = Color(StageTerrainRef.COL_CYAN.r, StageTerrainRef.COL_CYAN.g, StageTerrainRef.COL_CYAN.b, 0.80)
	var ring_info: Dictionary = StageTerrainRef._make_ground_ring(g, 0.84, 1.08, ring_col, 0.06)

	var side: String = _resolve_side(st)
	var base_label: String = str(st.get("label", "🔔 双人共鸣钟"))
	if not base_label.begins_with("🔔"):
		base_label = "🔔 " + base_label
	var tag: Label3D = StageTerrainRef._make_label(base_label, 3.08, Color(1.0, 0.93, 0.72), 42)
	g.add_child(tag)

	return {
		"id": str(st.get("id", "bell_" + side)),
		"side": side,
		"root": g,
		"bell_pivot": bell_pivot,
		"glow_ring": ring_info["node"],
		"glow_mat": ring_info["mat"],
		"bell_mat": gold_mat,
		"tag": tag,
		"base_label": base_label,
	}


static func build_slot_house(st: Dictionary) -> Dictionary:
	# Charismatic Nintendo Gold-and-Crimson Village Slot Pavilion ("🎰 晶钻老虎机屋")
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var plinth_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_LIGHT)
	var cream_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.99, 0.94, 0.84), { "outline": true, "outline_width": 0.015 })
	var crimson_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_CRIMSON, {
		"specular_strength": 0.42,
		"specular_shininess": 44.0,
		"outline": true,
		"outline_width": 0.016,
	})
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"specular_strength": 0.85,
		"specular_shininess": 64.0,
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.28,
	})
	var wood_dark: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_DARK)
	var cyan_gem_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_CYAN, {
		"emission": StageTerrainRef.COL_CYAN,
		"emission_strength": 0.95,
		"specular_strength": 0.90,
		"specular_shininess": 72.0,
	})
	var win_mat: ShaderMaterial = StageTerrainRef._toon(Color(1.0, 0.90, 0.46), {
		"emission": Color(1.0, 0.82, 0.24),
		"emission_strength": 0.80,
	})

	# 1) Octagonal stone plinth (top at y = 0.16)
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.96, 1.06, 0.16, 8), plinth_mat, Vector3(0.0, 0.08, 0.0), Vector3(0.0, PI / 8.0, 0.0))

	# 2) Cream-and-crimson cottage walls + gold corner pilasters & cornice
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.48, 1.06, 1.30), cream_mat, Vector3(0.0, 0.69, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.54, 0.34, 1.36), crimson_mat, Vector3(0.0, 0.33, 0.0))
	var px_list: Array[float] = [-0.74, 0.74]
	var pz_list: Array[float] = [-0.65, 0.65]
	for px: float in px_list:
		for pz: float in pz_list:
			StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.14, 1.08, 0.14), gold_mat, Vector3(px, 0.70, pz))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.64, 0.12, 1.46), gold_mat, Vector3(0.0, 1.24, 0.0))

	# 3) Striped carnival canopy over front facade + glowing cyan diamond emblem
	for si: int in range(5):
		var sx: float = (float(si) - 2.0) * 0.28
		var smat: ShaderMaterial = crimson_mat if (si % 2 == 0) else cream_mat
		StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.265, 0.08, 0.46), smat, Vector3(sx, 1.06, 0.82), Vector3(0.40, 0.0, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.46, 0.08, 0.08), gold_mat, Vector3(0.0, 0.96, 1.02), Vector3.ZERO, Vector3.ONE, false)
	# Counter sill + glowing cyan diamond facade emblem with gold bezel
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.18, 0.10, 0.28), wood_dark, Vector3(0.0, 0.48, 0.72))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.42, 0.42, 0.08), gold_mat, Vector3(0.0, 0.76, 0.68), Vector3(0.0, 0.0, PI * 0.25))
	StageTerrainRef._add_mesh(g, StageTerrainRef._octa(0.20), cyan_gem_mat, Vector3(0.0, 0.76, 0.74), Vector3.ZERO, Vector3(0.95, 1.25, 0.45), false)
	# Warm glowing side parlor windows
	for sx: float in px_list:
		var dir: float = signf(sx)
		StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.06, 0.34, 0.38), gold_mat, Vector3(sx + dir * 0.01, 0.76, 0.0), Vector3.ZERO, Vector3.ONE, false)
		StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.04, 0.24, 0.28), win_mat, Vector3(sx + dir * 0.04, 0.76, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# 4) Gleaming crimson pavilion roof + gold eaves trim
	StageTerrainRef._add_mesh(g, StageTerrainRef._cone(1.24, 0.56, 4), crimson_mat, Vector3(0.0, 1.56, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.70, 0.09, 1.54), gold_mat, Vector3(0.0, 1.32, 0.0))

	# 5) Bold Roof Marquee Frame + 3 Large Spinning 3D Golden Slot-Reel Cylinders + Giant Cyan Diamond Sign!
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.76, 0.14, 0.68), crimson_mat, Vector3(0.0, 1.90, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.14, 0.74, 0.66), gold_mat, Vector3(-0.84, 2.28, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.14, 0.74, 0.66), gold_mat, Vector3(0.84, 2.28, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.82, 0.14, 0.68), gold_mat, Vector3(0.0, 2.66, 0.0))
	# Bold Slot pull-arm on right side of roof marquee
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.048, 0.048, 0.62, 8), gold_mat, Vector3(0.98, 2.44, 0.0), Vector3(0.0, 0.0, -0.26))
	StageTerrainRef._add_mesh(g, StageTerrainRef._sphere(0.15, 12, 10), crimson_mat, Vector3(1.08, 2.76, 0.0))

	# Giant Glowing Cyan Diamond Crest perched proudly atop the marquee (unmistakable at 44m!)
	StageTerrainRef._add_mesh(g, StageTerrainRef._torus(0.46, 0.56, 20, 8), gold_mat, Vector3(0.0, 3.24, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._octa(0.44), cyan_gem_mat, Vector3(0.0, 3.24, 0.0), Vector3.ZERO, Vector3(1.05, 1.42, 0.58), false)

	var reels_node: Node3D = Node3D.new()
	reels_node.position = Vector3(0.0, 2.28, 0.0)
	g.add_child(reels_node)

	var pip_mats: Array[ShaderMaterial] = [
		crimson_mat,
		cyan_gem_mat,
		StageTerrainRef._toon(StageTerrainRef.COL_PURPLE, { "emission": StageTerrainRef.COL_PURPLE, "emission_strength": 0.52 }),
		StageTerrainRef._toon(Color(0.32, 0.90, 0.50), { "emission": Color(0.24, 0.85, 0.42), "emission_strength": 0.52 }),
	]
	var reel_xs: Array[float] = [-0.48, 0.0, 0.48]
	var reel_cyls: Array = []
	for ri: int in range(reel_xs.size()):
		var r_pivot: Node3D = Node3D.new()
		r_pivot.position = Vector3(reel_xs[ri], 0.0, 0.0)
		r_pivot.rotation.x = float(ri) * 1.05
		reels_node.add_child(r_pivot)
		StageTerrainRef._add_mesh(r_pivot, StageTerrainRef._cyl(0.28, 0.28, 0.36, 16), gold_mat, Vector3.ZERO, Vector3(0.0, 0.0, PI * 0.5))
		# 4 oversized vivid emblem pips around each golden reel drum so spinning is unmistakably clear!
		for pi: int in range(4):
			var ang: float = float(pi) * PI * 0.5
			var py: float = sin(ang) * 0.288
			var pz: float = cos(ang) * 0.288
			StageTerrainRef._add_mesh(
				r_pivot,
				StageTerrainRef._box(0.22, 0.11, 0.11),
				pip_mats[(ri + pi) % pip_mats.size()],
				Vector3(0.0, py, pz),
				Vector3(ang, 0.0, 0.0),
				Vector3.ONE,
				false
			)
		reel_cyls.append(r_pivot)

	# 6) Floor resonance ring (y = 0.05) + Tag
	var ring_col: Color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.86)
	var ring_info: Dictionary = StageTerrainRef._make_ground_ring(g, 1.12, 1.36, ring_col, 0.05)

	var base_label: String = str(st.get("label", "🎰 晶钻老虎机屋"))
	var tag: Label3D = StageTerrainRef._make_label("🎰 晶钻老虎机 (需2💎)", 3.16, Color(1.0, 0.94, 0.72), 42)
	g.add_child(tag)

	return {
		"id": str(st.get("id", "slot_house")),
		"root": g,
		"reels_node": reels_node,
		"reel_cyls": reel_cyls,
		"glow_ring": ring_info["node"],
		"glow_mat": ring_info["mat"],
		"tag": tag,
		"base_label": base_label,
	}


static func build_arcade_house(st: Dictionary) -> Dictionary:
	# Festive Striped-Tent Lucky Arcade House ("🎲 幸运游艺屋") with Giant Floating Golden Die!
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var plinth_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_LIGHT)
	var wood_light: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_LIGHT, { "outline": true, "outline_width": 0.014 })
	var wood_dark: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_DARK)
	var purple_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_PURPLE, {
		"specular_strength": 0.38,
		"specular_shininess": 40.0,
		"outline": true,
		"outline_width": 0.016,
	})
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"specular_strength": 0.85,
		"specular_shininess": 64.0,
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.30,
	})
	var pip_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_INK)

	# 1) Octagonal festive plinth (top y = 0.14)
	StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.96, 1.06, 0.14, 8), plinth_mat, Vector3(0.0, 0.07, 0.0), Vector3(0.0, PI / 8.0, 0.0))

	# 2) Cheerful wooden booth counter + golden trim + 4 corner canopy posts
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.42, 0.68, 1.24), wood_light, Vector3(0.0, 0.48, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.56, 0.12, 0.38), wood_dark, Vector3(0.0, 0.84, 0.56))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.58, 0.08, 1.34), gold_mat, Vector3(0.0, 0.82, 0.0))
	# Decorative front carnival bunting diamonds
	for bi: int in range(5):
		var bx: float = (float(bi) - 2.0) * 0.28
		var bmat: ShaderMaterial = gold_mat if (bi % 2 == 0) else purple_mat
		StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.16, 0.16, 0.05), bmat, Vector3(bx, 0.56, 0.65), Vector3(0.0, 0.0, PI * 0.25), Vector3.ONE, false)
	var post_xs: Array[float] = [-0.66, 0.66]
	var post_zs: Array[float] = [-0.56, 0.56]
	for px: float in post_xs:
		for pz: float in post_zs:
			StageTerrainRef._add_mesh(g, StageTerrainRef._cyl(0.06, 0.07, 1.08, 8), wood_dark, Vector3(px, 1.04, pz))

	# 3) Purple-and-gold striped tent roof (8 alternating wedge ribs over octagonal canopy)
	StageTerrainRef._add_mesh(g, StageTerrainRef._cone(1.16, 0.72, 8), purple_mat, Vector3(0.0, 1.88, 0.0), Vector3(0.0, PI / 8.0, 0.0))
	for ti: int in range(8):
		var ang: float = float(ti) * PI * 0.25
		var tmat: ShaderMaterial = gold_mat if (ti % 2 == 0) else purple_mat
		var r_mid: float = 0.62
		var tx: float = sin(ang) * r_mid
		var tz: float = cos(ang) * r_mid
		# Alternating raised gold/purple tent canopy stripes + scalloped trim
		if ti % 2 == 0:
			StageTerrainRef._add_mesh(
				g,
				StageTerrainRef._box(0.36, 0.07, 1.12),
				gold_mat,
				Vector3(tx, 1.86, tz),
				Vector3(0.56, ang, 0.0)
			)
		StageTerrainRef._add_mesh(
			g,
			StageTerrainRef._box(0.42, 0.14, 0.08),
			tmat,
			Vector3(sin(ang) * 1.12, 1.48, cos(ang) * 1.12),
			Vector3(0.0, ang, 0.0),
			Vector3.ONE,
			false
		)
	StageTerrainRef._add_mesh(g, StageTerrainRef._torus(0.96, 1.14, 16, 6), gold_mat, Vector3(0.0, 1.54, 0.0))
	StageTerrainRef._add_mesh(g, StageTerrainRef._sphere(0.14, 10, 8), gold_mat, Vector3(0.0, 2.28, 0.0))

	# 4) Giant Unmistakable Floating/Spinning 3D Golden Die (dice_node) with bold dark recessed pips!
	StageTerrainRef._add_mesh(g, StageTerrainRef._torus(0.46, 0.56, 20, 8), gold_mat, Vector3(0.0, 2.48, 0.0), Vector3.ZERO, Vector3(1.0, 0.32, 1.0), false)
	var dice_node: Node3D = Node3D.new()
	dice_node.position = Vector3(0.0, 3.16, 0.0)
	g.add_child(dice_node)

	StageTerrainRef._add_mesh(dice_node, StageTerrainRef._box(0.84, 0.84, 0.84), gold_mat, Vector3.ZERO)
	# Crisp oversized dark ink pips on all 6 faces (offset ±0.432 strictly proud of ±0.42 cube faces!)
	var pip_r: float = 0.082
	var pip_h: float = 0.024
	var face_off: float = 0.432
	# Face +Z (2 pips)
	var pips_2: Array[Vector2] = [Vector2(-0.20, 0.20), Vector2(0.20, -0.20)]
	for p2: Vector2 in pips_2:
		StageTerrainRef._add_mesh(dice_node, StageTerrainRef._cyl(pip_r, pip_r, pip_h, 10), pip_mat, Vector3(p2.x, p2.y, face_off), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	# Face -Z (5 pips)
	var pips_5: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(-0.21, 0.21), Vector2(0.21, 0.21), Vector2(-0.21, -0.21), Vector2(0.21, -0.21)]
	for p5: Vector2 in pips_5:
		StageTerrainRef._add_mesh(dice_node, StageTerrainRef._cyl(pip_r, pip_r, pip_h, 10), pip_mat, Vector3(p5.x, p5.y, -face_off), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	# Face +X (3 pips)
	var pips_3: Array[Vector2] = [Vector2(-0.21, 0.21), Vector2(0.0, 0.0), Vector2(0.21, -0.21)]
	for p3: Vector2 in pips_3:
		StageTerrainRef._add_mesh(dice_node, StageTerrainRef._cyl(pip_r, pip_r, pip_h, 10), pip_mat, Vector3(face_off, p3.y, p3.x), Vector3(0.0, 0.0, PI * 0.5), Vector3.ONE, false)
	# Face -X (4 pips)
	var pips_4: Array[Vector2] = [Vector2(-0.20, 0.20), Vector2(0.20, 0.20), Vector2(-0.20, -0.20), Vector2(0.20, -0.20)]
	for p4: Vector2 in pips_4:
		StageTerrainRef._add_mesh(dice_node, StageTerrainRef._cyl(pip_r, pip_r, pip_h, 10), pip_mat, Vector3(-face_off, p4.y, p4.x), Vector3(0.0, 0.0, PI * 0.5), Vector3.ONE, false)
	# Face +Y (6 pips)
	var pips_6: Array[Vector2] = [Vector2(-0.20, -0.22), Vector2(-0.20, 0.0), Vector2(-0.20, 0.22), Vector2(0.20, -0.22), Vector2(0.20, 0.0), Vector2(0.20, 0.22)]
	for p6: Vector2 in pips_6:
		StageTerrainRef._add_mesh(dice_node, StageTerrainRef._cyl(pip_r, pip_r, pip_h, 10), pip_mat, Vector3(p6.x, face_off, p6.y), Vector3.ZERO, Vector3.ONE, false)
	# Face -Y (1 large pip)
	StageTerrainRef._add_mesh(dice_node, StageTerrainRef._cyl(pip_r * 1.40, pip_r * 1.40, pip_h, 10), pip_mat, Vector3(0.0, -face_off, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# 5) Glowing gold floor ring (y = 0.05) + Tag
	var ring_col: Color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.86)
	var ring_info: Dictionary = StageTerrainRef._make_ground_ring(g, 1.10, 1.34, ring_col, 0.05)

	var base_label: String = str(st.get("label", "🎲 幸运游艺屋"))
	var tag: Label3D = StageTerrainRef._make_label("🎲 幸运游艺屋 (50G · 按E/J博!)", 3.58, Color(1.0, 0.92, 0.52), 42)
	g.add_child(tag)

	return {
		"id": str(st.get("id", "arcade_house")),
		"root": g,
		"dice_node": dice_node,
		"glow_ring": ring_info["node"],
		"glow_mat": ring_info["mat"],
		"tag": tag,
		"base_label": base_label,
	}


# === GLOWING 4-RUNE SUMMONING ALTAR ===
static func build_summoning_altar(root: Node3D, stage: Dictionary, animated_props: Array) -> Array:
	var altar_rings: Array = []
	var ac_raw: Variant = StageTerrainRef.get_any(stage, ["altar_center", "altarCenter"], null)
	if ac_raw == null:
		return altar_rings
	var ac: Vector2 = StageTerrainRef.pt_xz(ac_raw)

	var stone_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_LIGHT)
	var purple_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_PURPLE, {
		"emission": StageTerrainRef.COL_PURPLE,
		"emission_strength": 0.55,
	})
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.38,
	})

	# Central altar dais
	var center_g: Node3D = Node3D.new()
	center_g.position = Vector3(ac.x, 0.0, ac.y)
	root.add_child(center_g)

	StageTerrainRef._add_mesh(center_g, StageTerrainRef._cyl(1.75, 1.92, 0.07, 24), stone_mat, Vector3(0.0, 0.035, 0.0), Vector3.ZERO, Vector3.ONE, false)
	var purple_ring_col: Color = Color(StageTerrainRef.COL_PURPLE.r, StageTerrainRef.COL_PURPLE.g, StageTerrainRef.COL_PURPLE.b, 0.78)
	var gold_ring_col: Color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.82)
	StageTerrainRef._make_ground_ring(center_g, 1.58, 1.74, purple_ring_col, 0.085)
	StageTerrainRef._make_ground_ring(center_g, 0.45, 0.56, gold_ring_col, 0.09)

	var center_crystal: MeshInstance3D = StageTerrainRef._add_mesh(center_g, StageTerrainRef._octa(0.28), purple_mat, Vector3(0.0, 0.68, 0.0), Vector3.ZERO, Vector3(0.85, 1.35, 0.85))
	animated_props.append({ "type": "float_spin", "node": center_crystal, "base_y": 0.68, "amp": 0.14, "speed": 2.4, "spin": 1.6, "phase": 0.0 })
	center_g.add_child(StageTerrainRef._make_label("✨ 萌宠召唤祭坛", 2.38, Color(1.0, 0.92, 0.62), 56))

	# 4 Individual Rune Pedestals
	var slots: Array = StageTerrainRef.get_any(stage, ["altar_slots", "altarSlots"], [])
	var slot_ring_col: Color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.86)
	for idx in range(slots.size()):
		var slot: Variant = slots[idx]
		var sp: Vector2 = StageTerrainRef.pt_xz(slot)
		var sg: Node3D = Node3D.new()
		sg.position = Vector3(sp.x, 0.0, sp.y)
		root.add_child(sg)

		var core_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_PURPLE, {
			"emission": StageTerrainRef.COL_PURPLE,
			"emission_strength": 0.45,
			"unique": true,
		})
		StageTerrainRef._add_mesh(sg, StageTerrainRef._cyl(0.62, 0.70, 0.10, 12), stone_mat, Vector3(0.0, 0.05, 0.0), Vector3.ZERO, Vector3.ONE, false)
		StageTerrainRef._add_mesh(sg, StageTerrainRef._cyl(0.48, 0.50, 0.12, 12), core_mat, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, Vector3.ONE, false)

		var ring_info: Dictionary = StageTerrainRef._make_ground_ring(sg, 0.54, 0.68, slot_ring_col, 0.14)
		var gem: MeshInstance3D = StageTerrainRef._add_mesh(sg, StageTerrainRef._octa(0.14), gold_mat, Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3(0.85, 1.25, 0.85), false)
		animated_props.append({
			"type": "float_spin",
			"node": gem,
			"base_y": 0.42,
			"amp": 0.09,
			"speed": 2.8,
			"spin": 2.2,
			"phase": float(idx) * 1.3,
		})

		var slot_idx: int = int((slot as Dictionary).get("idx", idx)) if (slot is Dictionary) else idx
		altar_rings.append({
			"idx": slot_idx,
			"root": sg,
			"ring": ring_info["node"],
			"ring_mat": ring_info["mat"],
			"core_mat": core_mat,
			"gem": gem,
			"data": slot,
		})

	return altar_rings


# === VILLAGE ELDER GREAT OAK TREEHOUSE (keeps build_baby_dragon & "baby_dragon" API!) ===
static func build_baby_dragon(root: Node3D, stage: Dictionary) -> Dictionary:
	var pos_raw: Variant = StageTerrainRef.get_any(stage, ["baby_dragon_pos", "babyDragonPos"], Vector3(18.4, 0.0, 0.0))
	var pos: Vector2 = StageTerrainRef.pt_xz(pos_raw)

	var group: Node3D = Node3D.new()
	group.position = Vector3(pos.x, 0.0, pos.y)
	# Local +Z front door faces West-Southwest toward incoming village lanes & camera
	group.rotation.y = -PI * 0.46
	group.scale = Vector3.ONE * 1.18
	root.add_child(group)

	var stone_mid: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_MID)
	var stone_light: ShaderMaterial = StageTerrainRef._toon(Color(0.84, 0.80, 0.72))
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"specular_strength": 0.85,
		"specular_shininess": 64.0,
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.35,
	})
	var bark_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.54, 0.34, 0.19), {
		"outline": true,
		"outline_width": 0.020,
	})
	var wood_dark: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_DARK)
	var wood_door: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_LIGHT)
	var leaf_dark: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GRASS_DARK, { "outline": true, "outline_width": 0.018 })
	var leaf_mid: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GRASS_MID, { "outline": true, "outline_width": 0.018 })
	var leaf_hi: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GRASS_LIGHT, { "outline": true, "outline_width": 0.016 })
	var leaf_gold: ShaderMaterial = StageTerrainRef._toon(Color(0.76, 0.86, 0.26), { "outline": true, "outline_width": 0.015 })
	var win_glow: ShaderMaterial = StageTerrainRef._toon(Color(1.0, 0.90, 0.42), {
		"emission": Color(1.0, 0.82, 0.22),
		"emission_strength": 0.95,
	})
	var blossom_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_PINK, {
		"emission": StageTerrainRef.COL_PINK,
		"emission_strength": 0.28,
	})
	var acorn_glow: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.78,
	})

	# 1) Raised cobblestone village plaza dais with glowing golden village crest ring
	StageTerrainRef._add_mesh(group, StageTerrainRef._cyl(1.86, 2.18, 1.95, 16), stone_mid, Vector3(0.0, -1.04, 0.0))
	StageTerrainRef._add_mesh(group, StageTerrainRef._cyl(1.96, 2.02, 0.24, 16), stone_light, Vector3(0.0, -0.02, 0.0))
	StageTerrainRef._add_mesh(group, StageTerrainRef._cyl(1.48, 1.56, 0.12, 16), stone_light, Vector3(0.0, 0.16, 0.0))
	var crest_col: Color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.90)
	StageTerrainRef._make_ground_ring(group, 1.62, 1.86, crest_col, 0.125)

	# 2) Thick sculpted warm-bark oak tree trunk (body_pivot)
	var body_pivot: Node3D = Node3D.new()
	body_pivot.position = Vector3(0.0, 0.22, 0.0)
	group.add_child(body_pivot)

	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(0.84, 1.12, 1.92, 14), bark_mat, Vector3(0.0, 0.96, 0.0))
	# Flared gnarled oak roots gripping the cobblestone dais
	for ri: int in range(5):
		var ra: float = float(ri) * (TAU / 5.0) + 0.35
		StageTerrainRef._add_mesh(
			body_pivot,
			StageTerrainRef._capsule(0.20, 0.56, 8),
			bark_mat,
			Vector3(sin(ra) * 0.92, 0.18, cos(ra) * 0.92),
			Vector3(0.0, ra, 0.0)
		)
	# Cozy treehouse wooden balcony deck & railing posts around upper trunk
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(1.36, 1.24, 0.14, 12), wood_dark, Vector3(0.0, 1.66, 0.0))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._torus(1.26, 1.38, 16, 6), wood_door, Vector3(0.0, 1.98, 0.0))
	for bi: int in range(8):
		var ba: float = float(bi) * (TAU / 8.0)
		StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(0.055, 0.060, 0.34, 6), wood_dark, Vector3(sin(ba) * 1.30, 1.84, cos(ba) * 1.30), Vector3.ZERO, Vector3.ONE, false)

	# Unmistakable cozy timber treehouse cabin perched on the oak balcony with pitched crimson roof!
	var cabin_wall: ShaderMaterial = StageTerrainRef._toon(Color(0.98, 0.93, 0.80), { "outline": true, "outline_width": 0.015 })
	var cabin_roof: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_CRIMSON, { "outline": true, "outline_width": 0.016 })
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(1.16, 0.72, 1.02), cabin_wall, Vector3(0.0, 2.04, 0.44))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(1.42, 0.14, 0.84), cabin_roof, Vector3(0.0, 2.58, 0.14), Vector3(0.52, 0.0, 0.0))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(1.42, 0.14, 0.84), cabin_roof, Vector3(0.0, 2.58, 0.74), Vector3(-0.52, 0.0, 0.0))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(1.48, 0.10, 0.12), gold_mat, Vector3(0.0, 2.82, 0.44))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.36, 0.34, 0.06), wood_dark, Vector3(0.0, 2.08, 0.97), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.26, 0.24, 0.05), win_glow, Vector3(0.0, 2.08, 1.00), Vector3.ZERO, Vector3.ONE, false)

	# Charming miniature wooden ladder climbing up the side of the oak trunk to the balcony
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(0.036, 0.036, 1.56, 6), wood_door, Vector3(0.58, 0.86, 0.88), Vector3(-0.18, 0.0, 0.0), Vector3.ONE, false)
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(0.036, 0.036, 1.56, 6), wood_door, Vector3(0.84, 0.86, 0.88), Vector3(-0.18, 0.0, 0.0), Vector3.ONE, false)
	for li: int in range(5):
		var ly: float = 0.28 + float(li) * 0.30
		var lz: float = 0.98 - float(li) * 0.055
		StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.30, 0.045, 0.045), wood_dark, Vector3(0.71, ly, lz), Vector3.ZERO, Vector3.ONE, false)

	# Charming arched wooden cottage front door + golden doorknob + eaves + doorstep
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.58, 0.62, 0.14), wood_dark, Vector3(0.0, 0.34, 0.96))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(0.29, 0.29, 0.14, 14), wood_dark, Vector3(0.0, 0.65, 0.96), Vector3(PI * 0.5, 0.0, 0.0))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.44, 0.56, 0.08), wood_door, Vector3(0.0, 0.32, 1.01))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(0.22, 0.22, 0.08, 12), wood_door, Vector3(0.0, 0.60, 1.01), Vector3(PI * 0.5, 0.0, 0.0))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._sphere(0.05, 8, 6), gold_mat, Vector3(0.14, 0.40, 1.08), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.76, 0.10, 0.34), wood_dark, Vector3(0.0, 0.98, 1.08), Vector3(0.28, 0.0, 0.0))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.72, 0.10, 0.30), stone_light, Vector3(0.0, 0.04, 1.18), Vector3.ZERO, Vector3.ONE, false)

	# Two warm glowing yellow round house windows flanking the trunk
	var win_sides: Array[float] = [-1.0, 1.0]
	for ws: float in win_sides:
		var wg: Node3D = Node3D.new()
		wg.position = Vector3(ws * 0.68, 1.14, 0.64)
		wg.rotation.y = ws * 0.72
		body_pivot.add_child(wg)
		StageTerrainRef._add_mesh(wg, StageTerrainRef._torus(0.18, 0.24, 14, 8), wood_dark, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
		StageTerrainRef._add_mesh(wg, StageTerrainRef._cyl(0.19, 0.19, 0.05, 14), win_glow, Vector3(0.0, 0.0, 0.02), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
		StageTerrainRef._add_mesh(wg, StageTerrainRef._box(0.36, 0.035, 0.04), wood_dark, Vector3(0.0, 0.0, 0.05), Vector3.ZERO, Vector3.ONE, false)
		StageTerrainRef._add_mesh(wg, StageTerrainRef._box(0.035, 0.36, 0.04), wood_dark, Vector3(0.0, 0.0, 0.05), Vector3.ZERO, Vector3.ONE, false)

	# Cozy glowing porch lantern beside the arched front door
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._box(0.24, 0.06, 0.06), wood_dark, Vector3(-0.44, 0.88, 1.04))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cyl(0.08, 0.10, 0.18, 8), win_glow, Vector3(-0.52, 0.72, 1.06), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cone(0.13, 0.10, 8), wood_dark, Vector3(-0.52, 0.84, 1.06))

	# 3) Swaying upper oak boughs (wing_l / wing_r) with hanging glowing golden acorns!
	var wing_l: Node3D = Node3D.new()
	wing_l.position = Vector3(-1.02, 2.22, -0.22)
	StageTerrainRef._add_mesh(wing_l, StageTerrainRef._capsule(0.14, 0.52, 8), bark_mat, Vector3(-0.26, 0.06, 0.0), Vector3(0.0, 0.0, 1.18))
	StageTerrainRef._add_mesh(wing_l, StageTerrainRef._sphere(0.68, 14, 10), leaf_mid, Vector3(-0.52, 0.34, 0.08), Vector3.ZERO, Vector3(1.12, 0.86, 1.05))
	StageTerrainRef._add_mesh(wing_l, StageTerrainRef._sphere(0.48, 12, 10), leaf_hi, Vector3(-0.74, 0.54, -0.12))
	StageTerrainRef._add_mesh(wing_l, StageTerrainRef._sphere(0.12, 10, 8), acorn_glow, Vector3(-0.56, -0.14, 0.24), Vector3.ZERO, Vector3(0.85, 1.25, 0.85), false)
	StageTerrainRef._add_mesh(wing_l, StageTerrainRef._cone(0.12, 0.10, 8), wood_dark, Vector3(-0.56, -0.02, 0.24), Vector3.ZERO, Vector3.ONE, false)
	body_pivot.add_child(wing_l)

	var wing_r: Node3D = Node3D.new()
	wing_r.position = Vector3(1.02, 2.22, -0.22)
	StageTerrainRef._add_mesh(wing_r, StageTerrainRef._capsule(0.14, 0.52, 8), bark_mat, Vector3(0.26, 0.06, 0.0), Vector3(0.0, 0.0, -1.18))
	StageTerrainRef._add_mesh(wing_r, StageTerrainRef._sphere(0.68, 14, 10), leaf_mid, Vector3(0.52, 0.34, 0.08), Vector3.ZERO, Vector3(1.12, 0.86, 1.05))
	StageTerrainRef._add_mesh(wing_r, StageTerrainRef._sphere(0.48, 12, 10), leaf_gold, Vector3(0.74, 0.54, -0.12))
	StageTerrainRef._add_mesh(wing_r, StageTerrainRef._sphere(0.12, 10, 8), acorn_glow, Vector3(0.56, -0.14, 0.24), Vector3.ZERO, Vector3(0.85, 1.25, 0.85), false)
	StageTerrainRef._add_mesh(wing_r, StageTerrainRef._cone(0.12, 0.10, 8), wood_dark, Vector3(0.56, -0.02, 0.24), Vector3.ZERO, Vector3.ONE, false)
	body_pivot.add_child(wing_r)

	# 4) Lush multi-sphere layered emerald-and-golden oak leaf canopy (head_group) towering cleanly above cabin roof!
	var head_group: Node3D = Node3D.new()
	head_group.position = Vector3(0.0, 2.74, -0.20)
	body_pivot.add_child(head_group)

	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(1.06, 16, 12), leaf_dark, Vector3(0.0, 0.14, -0.06), Vector3.ZERO, Vector3(1.24, 0.84, 1.18))
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.82, 16, 12), leaf_mid, Vector3(-0.46, 0.42, 0.44), Vector3.ZERO, Vector3(1.10, 0.88, 1.06))
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.80, 16, 12), leaf_mid, Vector3(0.48, 0.40, 0.40), Vector3.ZERO, Vector3(1.08, 0.88, 1.06))
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.76, 16, 12), leaf_hi, Vector3(0.0, 0.72, 0.14), Vector3.ZERO, Vector3(1.18, 0.86, 1.12))
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.60, 14, 10), leaf_gold, Vector3(0.14, 1.06, 0.04), Vector3.ZERO, Vector3(1.14, 0.82, 1.10))

	# Tiny glowing golden acorns & blossom dots nestled across the emerald canopy
	var acorn_pts: Array[Vector3] = [
		Vector3(-0.62, 0.34, 0.94),
		Vector3(0.68, 0.46, 0.86),
		Vector3(0.06, 0.84, 0.82),
	]
	for ap: Vector3 in acorn_pts:
		StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.11, 10, 8), acorn_glow, ap, Vector3.ZERO, Vector3(0.88, 1.24, 0.88), false)
		StageTerrainRef._add_mesh(head_group, StageTerrainRef._cone(0.11, 0.09, 8), wood_dark, ap + Vector3(0.0, 0.11, 0.0), Vector3.ZERO, Vector3.ONE, false)
	var blossom_pts: Array[Vector3] = [
		Vector3(-0.32, 0.76, 0.86),
		Vector3(0.42, 0.72, 0.78),
		Vector3(-0.78, 0.56, 0.48),
		Vector3(0.78, 0.52, 0.42),
		Vector3(-0.18, 1.22, 0.44),
	]
	for bp: Vector3 in blossom_pts:
		StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.09, 8, 7), blossom_mat, bp, Vector3.ZERO, Vector3.ONE, false)

	# 5) Golden radiant sanctuary shock-cone (sneeze_cone) for Twin Village Resonance Levers!
	var sneeze_cone: Node3D = Node3D.new()
	sneeze_cone.position = Vector3(0.0, -0.84, 1.18)
	var sneeze_outer_mat: StandardMaterial3D = StageTerrainRef._make_fx_mat(Color(1.0, 0.78, 0.22, 0.68), true, true, false, 1.1)
	var sneeze_core_mat: StandardMaterial3D = StageTerrainRef._make_fx_mat(Color(1.0, 0.97, 0.76, 0.88), true, true, false, 1.3)
	StageTerrainRef._add_mesh(sneeze_cone, StageTerrainRef._cyl(0.08, 1.08, 3.0, 16), sneeze_outer_mat, Vector3(0.0, 0.0, 1.5), Vector3(-PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	StageTerrainRef._add_mesh(sneeze_cone, StageTerrainRef._cyl(0.05, 0.58, 2.4, 12), sneeze_core_mat, Vector3(0.0, 0.0, 1.2), Vector3(-PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	StageTerrainRef._add_mesh(sneeze_cone, StageTerrainRef._torus(0.55, 0.72, 18, 6), sneeze_core_mat, Vector3(0.0, 0.0, 1.45), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	sneeze_cone.visible = false
	head_group.add_child(sneeze_cone)

	var tag: Label3D = StageTerrainRef._make_label("🌳 村长古橡树屋", 3.92, Color(1.0, 0.96, 0.82), 46)
	group.add_child(tag)

	return {
		"root": group,
		"body_pivot": body_pivot,
		"head_group": head_group,
		"wing_l": wing_l,
		"wing_r": wing_r,
		"sneeze_cone": sneeze_cone,
		"tag": tag,
		"head_base_z": -0.20,
	}


# === RUNTIME STATION & LANDMARK UPDATES ===
static func update_woks(
	wok_nodes: Dictionary,
	stage: Dictionary,
	state: Dictionary,
	t: float
) -> void:
	var st_woks: Variant = state.get("woks", null)
	var st_stations: Variant = state.get("stations", null)
	var lava_heat: bool = bool(StageTerrainRef.get_any(stage, ["lava_heat_south", "lavaHeatSouth"], false))

	for w_id_v in wok_nodes.keys():
		var w_id: String = str(w_id_v)
		var wm: Dictionary = wok_nodes[w_id_v]
		var ws: Dictionary = lookup_item(st_woks, w_id, "")
		if ws.is_empty():
			ws = lookup_item(st_stations, w_id, "")

		var w_state: String = str(ws.get("state", ""))
		var is_fire: bool = (
			bool(StageTerrainRef.get_any(ws, ["on_fire", "onFire", "burning"], false))
			or w_state == "fire"
			or float(StageTerrainRef.get_any(ws, ["fire_timer", "fireTimer"], 0.0)) > 0.0
		)
		var is_frozen: bool = (
			bool(ws.get("frozen", false))
			or w_state == "frozen"
			or float(StageTerrainRef.get_any(ws, ["ice_timer", "iceTimer", "freeze_timer", "freezeTimer"], 0.0)) > 0.0
		)
		var raw_prog: float = float(StageTerrainRef.get_any(ws, ["cook_progress", "cookProgress", "progress"], -1.0))
		if raw_prog < 0.0:
			var ct: float = float(StageTerrainRef.get_any(ws, ["cook_timer", "cookTimer"], 0.0))
			var cmax: float = float(StageTerrainRef.get_any(ws, ["cook_time", "cookTime", "cook_duration"], 3.0))
			raw_prog = clampf(ct / maxf(0.01, cmax), 0.0, 1.0) if ct > 0.0 else 0.0

		var item_str: String = str(StageTerrainRef.get_any(ws, ["item", "content", "output"], ""))
		var is_done: bool = not is_fire and not is_frozen and (
			bool(StageTerrainRef.get_any(ws, ["ready", "done"], false))
			or w_state == "done" or w_state == "ready"
			or item_str == "fried_chili"
			or raw_prog >= 1.0
		)
		var is_cooking: bool = not is_fire and not is_frozen and not is_done and (
			bool(ws.get("cooking", false))
			or w_state == "cooking"
			or (raw_prog > 0.0 and raw_prog < 1.0)
		)

		var w_root: Node3D = wm.get("root", null)
		var flame_mesh: Node3D = wm.get("flame_mesh", null)
		var fire_mesh: Node3D = wm.get("fire_mesh", null)
		var ice_mesh: Node3D = wm.get("ice_mesh", null)
		var prog_ring: Node3D = wm.get("progress_ring", null)
		var prog_mat: StandardMaterial3D = wm.get("progress_mat", null)
		var anchor: Node3D = wm.get("content_anchor", null)
		var w_tag: Label3D = wm.get("tag", null)

		if is_instance_valid(flame_mesh):
			var hot_mul: float = 1.22 if lava_heat else 1.0
			var wx: float = w_root.position.x if is_instance_valid(w_root) else 0.0
			var f_scale: float = (1.25 if is_cooking else 0.78) * hot_mul * (0.90 + sin(t * 14.0 + wx) * 0.14)
			flame_mesh.visible = not is_frozen
			if not is_frozen:
				flame_mesh.scale = Vector3(f_scale, f_scale * (0.95 + cos(t * 18.0 + wx) * 0.15), f_scale)

		if is_instance_valid(fire_mesh):
			fire_mesh.visible = is_fire
			if is_fire:
				var fs: float = 0.92 + sin(t * 16.0) * 0.15
				fire_mesh.scale = Vector3(fs, 0.90 + cos(t * 19.0) * 0.22, fs)
				fire_mesh.rotation.y = t * 4.5

		if is_instance_valid(ice_mesh):
			ice_mesh.visible = is_frozen
			if is_frozen:
				var isc: float = 0.98 + sin(t * 3.0) * 0.03
				ice_mesh.scale = Vector3(isc, isc, isc)

		if is_instance_valid(prog_ring):
			if is_cooking or is_done:
				prog_ring.visible = true
				var rs: float = 0.78 + clampf(1.0 if is_done else raw_prog, 0.15, 1.0) * 0.34
				prog_ring.scale = Vector3(rs, 0.12, rs)
				if prog_mat != null:
					var rc: Color = Color(0.50, 0.93, 0.60) if is_done else StageTerrainRef.COL_GOLD
					rc.a = (0.65 + 0.35 * sin(t * 8.0)) if is_done else 0.88
					prog_mat.albedo_color = rc
			else:
				prog_ring.visible = false

		var content_kind: String = ""
		if not ws.is_empty():
			if item_str != "":
				content_kind = item_str
			elif is_done:
				content_kind = "fried_chili"
			elif is_cooking:
				content_kind = str(StageTerrainRef.get_any(ws, ["cooking_item", "cookingItem"], "raw_chili"))
			elif bool(ws.get("burnt", false)):
				content_kind = "burnt"
		_sync_wok_content(wm, content_kind)

		if is_instance_valid(anchor):
			if anchor.get_child_count() > 0 and is_cooking:
				anchor.rotation.y = t * 3.2
				anchor.position.y = 0.88 + absf(sin(t * 7.5)) * 0.15
			elif anchor.get_child_count() > 0 and is_done:
				anchor.rotation.y = t * 1.4
				anchor.position.y = 0.92 + sin(t * 5.0) * 0.06
			else:
				anchor.position.y = 0.88

		if is_instance_valid(w_tag):
			if is_fire:
				_set_label_style(w_tag, "🔥 着火! 快浇冰水", Color(1.0, 0.42, 0.42))
			elif is_frozen:
				_set_label_style(w_tag, "❄️ 冰封! 按交互破冰", Color(0.55, 0.92, 1.0))
			elif is_done:
				_set_label_style(w_tag, "🌶️ 出锅! 快来取", Color(0.55, 0.98, 0.65))
			elif is_cooking:
				_set_label_style(w_tag, "🔥 爆炒 %d%%" % int(round(raw_prog * 100.0)), Color(1.0, 0.88, 0.42))
			else:
				_set_label_style(w_tag, str(wm.get("base_label", "爆炒灶")), Color(1.0, 0.95, 0.84))


static func update_levers(
	lever_nodes: Dictionary,
	state: Dictionary,
	dt: float,
	t: float
) -> void:
	var st_levers: Variant = state.get("levers", null)
	var st_stations: Variant = state.get("stations", null)
	var ult_energy: float = float(StageTerrainRef.get_any(state, ["ult_energy", "ultEnergy", "ult_charge", "ultCharge", "combo_charge", "comboCharge"], 0.0))
	var ult_ready: bool = bool(StageTerrainRef.get_any(state, ["ult_ready", "ultReady"], false)) or ult_energy >= 100.0

	for l_side_v in lever_nodes.keys():
		var lm: Dictionary = lever_nodes[l_side_v]
		var l_id: String = str(lm.get("id", ""))
		var side_str: String = str(lm.get("side", str(l_side_v)))
		var ls: Dictionary = lookup_item(st_levers, l_id, side_str)
		if ls.is_empty():
			ls = lookup_item(st_stations, l_id, side_str)

		var is_pulled: bool = false
		if not ls.is_empty():
			is_pulled = bool(StageTerrainRef.get_any(ls, ["pulled", "active"], false)) or float(StageTerrainRef.get_any(ls, ["pull_timer", "pullTimer", "timer"], 0.0)) > 0.0
		else:
			var side_timer: float = (
				float(StageTerrainRef.get_any(state, ["lever_left_timer", "leverLeftTimer"], 0.0))
				if side_str == "left"
				else float(StageTerrainRef.get_any(state, ["lever_right_timer", "leverRightTimer"], 0.0))
			)
			is_pulled = side_timer > 0.0

		var pivot: Node3D = lm.get("handle_pivot", null)
		if is_instance_valid(pivot):
			pivot.rotation.z = lerpf(pivot.rotation.z, -0.52 if is_pulled else 0.42, minf(1.0, dt * 12.0))

		var glow_mat: StandardMaterial3D = lm.get("glow_mat", null)
		if glow_mat != null:
			var lc: Color = Color(0.50, 0.93, 0.60) if is_pulled else (StageTerrainRef.COL_GOLD if ult_ready else StageTerrainRef.COL_STONE_MID)
			lc.a = (0.55 + 0.45 * sin(t * 7.5)) if (ult_ready or is_pulled) else 0.35
			glow_mat.albedo_color = lc

		var knob_mat: Material = lm.get("knob_mat", null)
		if knob_mat is ShaderMaterial:
			(knob_mat as ShaderMaterial).set_shader_parameter("emission_strength", (0.72 + 0.30 * sin(t * 7.5)) if (ult_ready or is_pulled) else 0.22)

		var l_tag: Label3D = lm.get("tag", null)
		if is_instance_valid(l_tag):
			if is_pulled:
				_set_label_style(l_tag, "⚡ 合体触发中!", Color(0.55, 0.98, 0.65))
			elif ult_ready:
				_set_label_style(l_tag, "⚡ 双人同拉大招!", Color(1.0, 0.90, 0.38))
			else:
				_set_label_style(l_tag, str(lm.get("base_label", "合体拉杆")), Color(1.0, 0.94, 0.80))


static func update_bells(
	bell_nodes: Dictionary,
	state: Dictionary,
	dt: float,
	t: float
) -> void:
	var st_bells: Variant = StageTerrainRef.get_any(state, ["bells", "coop_bells", "coopBells"], null)
	var st_stations: Variant = state.get("stations", null)
	var boss_shield_active: bool = _is_boss_shield_active(state)
	var coop_dict: Dictionary = state.get("coop", {}) if (state.get("coop", null) is Dictionary) else {}

	for b_side_v in bell_nodes.keys():
		var bm: Dictionary = bell_nodes[b_side_v]
		var b_id: String = str(bm.get("id", ""))
		var side_str: String = str(bm.get("side", str(b_side_v)))
		var bs: Dictionary = lookup_item(st_bells, b_id, side_str)
		if bs.is_empty():
			bs = lookup_item(st_stations, b_id, side_str)

		var ring_timer: float = 0.0
		var is_ringing: bool = false
		if not bs.is_empty():
			ring_timer = float(StageTerrainRef.get_any(bs, ["ring_timer", "ringTimer", "active_timer", "activeTimer", "timer"], 0.0))
			is_ringing = ring_timer > 0.0 or bool(StageTerrainRef.get_any(bs, ["rung", "active"], false))
		else:
			if side_str == "left":
				ring_timer = float(StageTerrainRef.get_any(coop_dict, ["bell_left_timer", "bellLeftTimer"], StageTerrainRef.get_any(state, ["bell_left_timer", "bellLeftTimer"], 0.0)))
			else:
				ring_timer = float(StageTerrainRef.get_any(coop_dict, ["bell_right_timer", "bellRightTimer"], StageTerrainRef.get_any(state, ["bell_right_timer", "bellRightTimer"], 0.0)))
			is_ringing = ring_timer > 0.0

		var bell_pivot: Node3D = bm.get("bell_pivot", null)
		if is_instance_valid(bell_pivot):
			if is_ringing:
				bell_pivot.rotation.z = sin(t * 22.0) * minf(0.68, 0.30 + ring_timer * 0.32)
			elif boss_shield_active:
				bell_pivot.rotation.z = sin(t * 7.2) * 0.16
			else:
				bell_pivot.rotation.z = lerpf(bell_pivot.rotation.z, 0.0, minf(1.0, dt * 6.0))

		var b_ring: Node3D = bm.get("glow_ring", null)
		var b_glow_mat: StandardMaterial3D = bm.get("glow_mat", null)
		if is_instance_valid(b_ring) and b_glow_mat != null:
			if is_ringing:
				var rs: float = 1.08 + sin(t * 14.0) * 0.08
				b_ring.scale = Vector3(rs, 0.12, rs)
				b_glow_mat.albedo_color = Color(0.50, 0.93, 0.60, 0.85 + 0.15 * sin(t * 14.0))
			elif boss_shield_active:
				var rs: float = 1.04 + sin(t * 9.5) * 0.14
				b_ring.scale = Vector3(rs, 0.12, rs)
				b_glow_mat.albedo_color = Color(1.0, 0.82, 0.25, 0.55 + 0.45 * sin(t * 9.5))
			else:
				b_ring.scale = Vector3(1.0, 0.12, 1.0)
				b_glow_mat.albedo_color = Color(0.30, 0.79, 0.94, 0.35 + 0.15 * sin(t * 2.5))

		var bell_mat: Material = bm.get("bell_mat", null)
		if bell_mat is ShaderMaterial:
			var em: float = 0.95 if is_ringing else ((0.60 + 0.35 * sin(t * 9.5)) if boss_shield_active else 0.28)
			(bell_mat as ShaderMaterial).set_shader_parameter("emission_strength", em)

		var bell_tag: Label3D = bm.get("tag", null)
		if is_instance_valid(bell_tag):
			if is_ringing:
				_set_label_style(bell_tag, "🔔 共鸣响起!", Color(0.55, 0.98, 0.65))
			elif boss_shield_active:
				_set_label_style(bell_tag, "🔔 双人同敲破盾!", Color(1.0, 0.86, 0.30))
			else:
				_set_label_style(bell_tag, str(bm.get("base_label", "🔔 双人共鸣钟")), Color(1.0, 0.93, 0.72))


static func update_altar(altar_rings: Array, state: Dictionary, t: float) -> void:
	var gold: float = float(state.get("gold", 0.0))
	var default_cost: float = float(StageTerrainRef.get_any(state, ["altar_cost", "altarCost", "summon_cost", "summonCost"], 60.0))
	var st_slots: Variant = StageTerrainRef.get_any(state, ["altar_slots", "altarSlots"], [])

	for i in range(altar_rings.size()):
		var sm: Dictionary = altar_rings[i]
		var slot_state: Dictionary = {}
		if st_slots is Array and i < (st_slots as Array).size() and (st_slots as Array)[i] is Dictionary:
			slot_state = (st_slots as Array)[i]
		var affordable: bool = false
		if not slot_state.is_empty():
			if slot_state.has("affordable"):
				affordable = bool(slot_state.get("affordable", false))
			elif slot_state.has("cost"):
				affordable = gold >= float(slot_state.get("cost", 9999.0))
		else:
			affordable = gold >= default_cost

		var pulse: float = 0.5 + 0.5 * sin(t * (5.6 if affordable else 2.2) + float(i) * 0.9)
		var ring_node: Node3D = sm.get("ring", null)
		var ring_mat: StandardMaterial3D = sm.get("ring_mat", null)
		var core_mat: Material = sm.get("core_mat", null)
		if is_instance_valid(ring_node) and ring_mat != null:
			var sc: float = (0.98 + pulse * 0.08) if affordable else 1.0
			ring_node.scale = Vector3(sc, 0.12, sc)
			var col: Color = StageTerrainRef.COL_GOLD if affordable else StageTerrainRef.COL_PURPLE
			col.a = (0.55 + pulse * 0.45) if affordable else (0.35 + pulse * 0.25)
			ring_mat.albedo_color = col
		if core_mat is ShaderMaterial:
			(core_mat as ShaderMaterial).set_shader_parameter("emission_strength", (0.48 + pulse * 0.45) if affordable else 0.25)


static func update_slot_houses(
	slot_nodes: Dictionary,
	state: Dictionary,
	dt: float,
	t: float
) -> void:
	if slot_nodes.is_empty():
		return
	var gems: int = int(StageTerrainRef.get_any(state, ["gems", "crystals", "gem_count", "gemCount"], 0))
	var casino_dict: Dictionary = state.get("casino", {}) if (state.get("casino", null) is Dictionary) else {}
	var global_spin: float = float(StageTerrainRef.get_any(
		casino_dict,
		["slot_spin_timer", "slotSpinTimer"],
		StageTerrainRef.get_any(state, ["slot_spin_timer", "slotSpinTimer"], 0.0)
	))
	var st_stations: Variant = state.get("stations", null)

	for s_id_v in slot_nodes.keys():
		var sm: Dictionary = slot_nodes[s_id_v]
		var s_id: String = str(sm.get("id", str(s_id_v)))
		var ss: Dictionary = lookup_item(st_stations, s_id, "")
		var spin_burst: float = maxf(
			global_spin,
			float(StageTerrainRef.get_any(ss, ["spin_timer", "spinTimer", "active_timer"], 0.0))
		)
		var can_spin: bool = gems >= 2

		var reels_node: Node3D = sm.get("reels_node", null)
		var reel_cyls: Array = sm.get("reel_cyls", [])
		var spin_spd: float = 18.0 if spin_burst > 0.0 else (6.4 if can_spin else 1.05)
		if not reel_cyls.is_empty():
			for ri: int in range(reel_cyls.size()):
				var rc: Node3D = reel_cyls[ri] as Node3D
				if is_instance_valid(rc):
					rc.rotation.x += dt * spin_spd * (1.0 + float(ri) * 0.22)
		elif is_instance_valid(reels_node):
			reels_node.rotation.x += dt * spin_spd

		var glow_ring: Node3D = sm.get("glow_ring", null)
		var glow_mat: StandardMaterial3D = sm.get("glow_mat", null)
		if is_instance_valid(glow_ring) and glow_mat != null:
			if can_spin or spin_burst > 0.0:
				var pulse: float = 0.5 + 0.5 * sin(t * (12.0 if spin_burst > 0.0 else 5.8))
				var sc: float = 1.0 + pulse * 0.10
				glow_ring.scale = Vector3(sc, 0.12, sc)
				var col: Color = StageTerrainRef.COL_GOLD.lerp(StageTerrainRef.COL_CYAN, pulse)
				col.a = 0.62 + pulse * 0.36
				glow_mat.albedo_color = col
			else:
				glow_ring.scale = Vector3(1.0, 0.12, 1.0)
				var dim_col: Color = StageTerrainRef.COL_GOLD
				dim_col.a = 0.30 + 0.10 * sin(t * 2.2)
				glow_mat.albedo_color = dim_col

		var s_tag: Label3D = sm.get("tag", null)
		if is_instance_valid(s_tag):
			if can_spin:
				_set_label_style(s_tag, "🎰 晶钻老虎机 (2💎 · 按E/J抽!)", Color(0.56, 0.96, 1.0))
			else:
				_set_label_style(s_tag, "🎰 晶钻老虎机 (需2💎)", Color(1.0, 0.92, 0.72))


static func update_arcade_houses(
	arcade_nodes: Dictionary,
	state: Dictionary,
	dt: float,
	t: float
) -> void:
	if arcade_nodes.is_empty():
		return
	var gold: float = float(state.get("gold", 0.0))
	var casino_dict: Dictionary = state.get("casino", {}) if (state.get("casino", null) is Dictionary) else {}
	var global_cd: float = float(StageTerrainRef.get_any(
		casino_dict,
		["arcade_cd", "arcadeCd", "arcade_cooldown", "arcadeCooldown"],
		StageTerrainRef.get_any(state, ["arcade_cd", "arcadeCd", "arcade_cooldown", "arcadeCooldown"], 0.0)
	))
	var st_stations: Variant = state.get("stations", null)

	for a_id_v in arcade_nodes.keys():
		var am: Dictionary = arcade_nodes[a_id_v]
		var a_id: String = str(am.get("id", str(a_id_v)))
		var as_st: Dictionary = lookup_item(st_stations, a_id, "")
		var cd: float = maxf(
			global_cd,
			float(StageTerrainRef.get_any(as_st, ["cd", "cooldown", "cooldown_timer", "arcade_cd"], 0.0))
		)
		var can_play: bool = (cd <= 0.0 and gold >= 50.0)

		var dice_node: Node3D = am.get("dice_node", null)
		if is_instance_valid(dice_node):
			var spin_spd: float = 11.5 if cd > 0.0 else (1.85 if can_play else 0.95)
			dice_node.position.y = 3.16 + sin(t * (6.0 if cd > 0.0 else 2.8)) * (0.18 if cd > 0.0 else 0.12)
			dice_node.rotation.y += dt * spin_spd
			dice_node.rotation.x += dt * spin_spd * 0.72
			dice_node.rotation.z += dt * spin_spd * 0.44

		var glow_ring: Node3D = am.get("glow_ring", null)
		var glow_mat: StandardMaterial3D = am.get("glow_mat", null)
		if is_instance_valid(glow_ring) and glow_mat != null:
			if cd > 0.0:
				var burst: float = 0.5 + 0.5 * sin(t * 10.0)
				glow_ring.scale = Vector3(1.0 + burst * 0.08, 0.12, 1.0 + burst * 0.08)
				glow_mat.albedo_color = Color(StageTerrainRef.COL_PURPLE.r, StageTerrainRef.COL_PURPLE.g, StageTerrainRef.COL_PURPLE.b, 0.50 + burst * 0.35)
			elif can_play:
				var pulse: float = 0.5 + 0.5 * sin(t * 5.2)
				glow_ring.scale = Vector3(1.0 + pulse * 0.10, 0.12, 1.0 + pulse * 0.10)
				glow_mat.albedo_color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.62 + pulse * 0.36)
			else:
				glow_ring.scale = Vector3(1.0, 0.12, 1.0)
				glow_mat.albedo_color = Color(StageTerrainRef.COL_GOLD.r, StageTerrainRef.COL_GOLD.g, StageTerrainRef.COL_GOLD.b, 0.28 + 0.10 * sin(t * 2.2))

		var a_tag: Label3D = am.get("tag", null)
		if is_instance_valid(a_tag):
			if cd > 0.0:
				_set_label_style(a_tag, "🎲 游艺冷却 %.1fs" % cd, Color(0.86, 0.74, 1.0))
			elif can_play:
				_set_label_style(a_tag, "🎲 幸运游艺屋 (50G · 按E/J博!)", Color(1.0, 0.90, 0.42))
			else:
				_set_label_style(a_tag, "🎲 幸运游艺屋 (需50G)", Color(1.0, 0.92, 0.76))


static func update_dragon(dragon: Dictionary, state: Dictionary, t: float) -> void:
	if dragon.is_empty():
		return
	var sneeze_timer: float = float(StageTerrainRef.get_any(state, ["dragon_sneeze_timer", "dragonSneezeTimer", "sneeze_timer", "sneezeTimer"], 0.0))
	var hurt_timer: float = float(StageTerrainRef.get_any(state, ["dragon_hurt_timer", "dragonHurtTimer"], 0.0))
	var is_sneezing: bool = sneeze_timer > 0.0

	var body_pivot: Node3D = dragon.get("body_pivot", null)
	var head_group: Node3D = dragon.get("head_group", null)
	var wing_l: Node3D = dragon.get("wing_l", null)
	var wing_r: Node3D = dragon.get("wing_r", null)
	var sneeze_cone: Node3D = dragon.get("sneeze_cone", null)
	var d_tag: Label3D = dragon.get("tag", null)
	var head_base_z: float = float(dragon.get("head_base_z", 0.0))

	if is_instance_valid(body_pivot):
		var breath: float = sin(t * 2.2)
		body_pivot.scale = Vector3(1.0 + breath * 0.025, 1.0 - breath * 0.020, 1.0 + breath * 0.025)

	if is_instance_valid(head_group):
		if is_sneezing:
			head_group.rotation.x = -0.06 + sin(t * 24.0) * 0.08
			head_group.rotation.z = sin(t * 20.0) * 0.08
			head_group.position.z = head_base_z + sin(t * 24.0) * 0.05
		elif hurt_timer > 0.0:
			head_group.rotation.x = 0.0
			head_group.rotation.z = sin(t * 24.0) * 0.16
			head_group.position.z = head_base_z
		else:
			head_group.rotation.x = sin(t * 1.9 - 0.5) * 0.04
			head_group.rotation.z = sin(t * 1.4) * 0.035
			head_group.position.z = head_base_z

	if is_instance_valid(wing_l) and is_instance_valid(wing_r):
		var sway: float = sin(t * 20.0) * 0.28 if is_sneezing else sin(t * 1.8) * 0.075
		wing_l.rotation.z = sway
		wing_r.rotation.z = -sway

	if is_instance_valid(sneeze_cone):
		sneeze_cone.visible = is_sneezing
		if is_sneezing:
			var ss: float = 0.88 + sin(t * 24.0) * 0.22
			sneeze_cone.scale = Vector3(ss, ss, 1.0 + cos(t * 20.0) * 0.18)
			sneeze_cone.rotation.z = t * 7.5

	if is_instance_valid(d_tag):
		if is_sneezing:
			_set_label_style(d_tag, "✨ 古树净世金光!!", Color(1.0, 0.90, 0.34))
		elif hurt_timer > 0.0:
			_set_label_style(d_tag, "💦 村庄遇袭!", Color(1.0, 0.52, 0.58))
		else:
			_set_label_style(d_tag, "🌳 村长古橡树屋", Color(1.0, 0.96, 0.82))


# === STATION CONTENT & LABEL HELPERS ===
static func lookup_item(collection: Variant, id: String, side: String) -> Dictionary:
	if collection == null:
		return {}
	if collection is Dictionary:
		var d: Dictionary = collection
		if id != "" and d.has(id) and d[id] is Dictionary:
			return d[id]
		if side != "" and d.has(side) and d[side] is Dictionary:
			return d[side]
		return {}
	if collection is Array:
		for item in (collection as Array):
			if item is Dictionary:
				var d_item: Dictionary = item
				if id != "" and str(d_item.get("id", "")) == id:
					return d_item
				if side != "" and str(d_item.get("side", "")) == side:
					return d_item
	return {}


static func _is_boss_shield_active(state: Dictionary) -> bool:
	if bool(StageTerrainRef.get_any(state, ["boss_shield_active", "bossShieldActive", "shield_active", "shieldActive"], false)):
		return true
	var boss: Variant = state.get("boss", null)
	if boss is Dictionary:
		var b_dict: Dictionary = boss
		if bool(StageTerrainRef.get_any(b_dict, ["shield_active", "shieldActive"], false)):
			return true
		if float(StageTerrainRef.get_any(b_dict, ["coop_shield_hp", "coopShieldHp", "shield", "shield_hp"], 0.0)) > 0.0:
			return true
	var enemies: Variant = state.get("enemies", null)
	if enemies is Array:
		for e in (enemies as Array):
			if e is Dictionary and bool(StageTerrainRef.get_any(e as Dictionary, ["is_boss", "isBoss"], false)):
				if float(StageTerrainRef.get_any(e as Dictionary, ["coop_shield_hp", "coopShieldHp", "shield", "shield_hp"], 0.0)) > 0.0:
					return true
	return false


static func _sync_wok_content(wm: Dictionary, item_kind: String) -> void:
	if str(wm.get("last_item_key", "")) == item_kind:
		return
	wm["last_item_key"] = item_kind
	var anchor: Node3D = wm.get("content_anchor", null)
	if not is_instance_valid(anchor):
		return
	for child in anchor.get_children():
		child.queue_free()
	if item_kind == "":
		return
	var mesh_node: Node3D = _create_item_mesh(item_kind)
	mesh_node.scale = Vector3.ONE * 1.08
	anchor.add_child(mesh_node)


static func _set_label_style(lbl: Label3D, text: String, col: Color) -> void:
	# Permanently keep all station Label3D nodes hidden (ZERO messy 3D billboards on the map!)
	lbl.visible = false
	var key: String = "%s|%s" % [text, col.to_html(false)]
	if lbl.has_meta("_last_lbl") and str(lbl.get_meta("_last_lbl")) == key:
		return
	lbl.set_meta("_last_lbl", key)
	lbl.text = text
	lbl.modulate = col


static func _create_item_mesh(kind: String) -> Node3D:
	if kind == "burnt" or kind == "charred":
		var bg: Node3D = Node3D.new()
		StageTerrainRef._add_mesh(bg, StageTerrainRef._octa(0.22), StageTerrainRef._toon(Color(0.16, 0.13, 0.18)), Vector3(0.0, 0.22, 0.0), Vector3(0.3, 0.5, 0.2))
		return bg
	if ModelFactory != null and ModelFactory.has_method("create_item_node"):
		var node: Variant = ModelFactory.create_item_node(kind)
		if node is Node3D:
			return node as Node3D
	var g: Node3D = Node3D.new()
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.75,
	})
	StageTerrainRef._add_mesh(g, StageTerrainRef._octa(0.22), gold_mat, Vector3(0.0, 0.28, 0.0))
	return g


static func _resolve_side(st: Dictionary) -> String:
	if st.has("side"):
		return str(st.get("side", "left"))
	var st_id: String = str(st.get("id", ""))
	if st_id.ends_with("_l") or st_id.ends_with("_left"):
		return "left"
	if st_id.ends_with("_r") or st_id.ends_with("_right"):
		return "right"
	var isl: String = str(st.get("island", ""))
	if isl in ["left", "north", "west"]:
		return "left"
	return "right"
