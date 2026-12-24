class_name StageProps
extends RefCounted

## OverRushed — Interactive 3D Stations & Stage Landmarks Builder (Godot 4.4)
## Builds Berry/Chili crate dispensers, Ice Water Wells, Wok hearth stations,
## Twin Ultimate Levers, Twin Golden Co-op Bell Towers, the 4-Rune Summoning Altar,
## and the Sleeping Baby Elder Dragon nest, plus wok-content & label-style helpers.

const StageTerrainRef = preload("res://src/world/stage_terrain.gd")


# === INTERACTIVE STATIONS ===
static func build_crate_dispenser(st: Dictionary, gives: String) -> Node3D:
	var g: Node3D = Node3D.new()
	var pv: Vector2 = StageTerrainRef.pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var wood_light: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_LIGHT)
	var wood_dark: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_WOOD_DARK)
	var trim_col: Color = Color(0.48, 0.30, 0.89) if gives == "raw_berry" else StageTerrainRef.COL_CRIMSON
	var trim_mat: ShaderMaterial = StageTerrainRef._toon(trim_col)

	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.18, 0.72, 1.18), wood_light, Vector3(0.0, 0.36, 0.0))
	var post_offsets: Array[float] = [-0.55, 0.55]
	for ox: float in post_offsets:
		for oz: float in post_offsets:
			StageTerrainRef._add_mesh(g, StageTerrainRef._box(0.16, 0.84, 0.16), wood_dark, Vector3(ox, 0.42, oz))
	StageTerrainRef._add_mesh(g, StageTerrainRef._box(1.24, 0.16, 1.24), trim_mat, Vector3(0.0, 0.64, 0.0))

	# Pile of 3D fruit items nestled on top of the crate
	var offsets: Array = [
		[Vector3(-0.24, 0.72, -0.18), 0.3],
		[Vector3(0.24, 0.72, -0.16), -0.4],
		[Vector3(0.0, 0.76, 0.18), 0.8],
		[Vector3(-0.18, 0.84, 0.04), 1.4],
		[Vector3(0.20, 0.82, 0.12), -1.1],
	]
	for entry_v in offsets:
		var entry: Array = entry_v
		var item: Node3D = _create_item_mesh(gives)
		item.position = entry[0] as Vector3
		item.rotation.y = float(entry[1])
		item.scale = Vector3.ONE * 0.86
		g.add_child(item)

	var default_lbl: String = "蓝莓箱" if gives == "raw_berry" else "辣椒箱"
	var lbl_col: Color = Color(0.86, 0.74, 1.0) if gives == "raw_berry" else Color(1.0, 0.76, 0.72)
	g.add_child(StageTerrainRef._make_label(str(st.get("label", default_lbl)), 1.85, lbl_col))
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


# === SLEEPING 3D BABY ELDER DRAGON ON GOLDEN CUSHION NEST ===
static func build_baby_dragon(root: Node3D, stage: Dictionary) -> Dictionary:
	var pos_raw: Variant = StageTerrainRef.get_any(stage, ["baby_dragon_pos", "babyDragonPos"], Vector3(14.2, 0.0, 0.0))
	var pos: Vector2 = StageTerrainRef.pt_xz(pos_raw)

	var group: Node3D = Node3D.new()
	group.position = Vector3(pos.x, 0.0, pos.y)
	# Local +Z snout faces West-Southwest toward incoming roads & camera
	group.rotation.y = -PI * 0.46
	root.add_child(group)

	var stone_mid: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_MID)
	var stone_light: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_STONE_LIGHT)
	var gold_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, {
		"emission": StageTerrainRef.COL_GOLD_EMIT,
		"emission_strength": 0.25,
	})
	var velvet_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.84, 0.16, 0.16))
	var body_mat: ShaderMaterial = StageTerrainRef._toon(Color(0.31, 0.80, 0.77), { "outline": true, "outline_width": 0.022 })
	var belly_mat: ShaderMaterial = StageTerrainRef._toon(Color(1.00, 0.95, 0.79))
	var horn_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_GOLD, { "outline": true, "outline_width": 0.016 })
	var wing_mat: ShaderMaterial = StageTerrainRef._toon(Color(1.00, 0.56, 0.67), { "outline": true, "outline_width": 0.016 })
	var eye_mat: ShaderMaterial = StageTerrainRef._toon(StageTerrainRef.COL_INK)

	# Sanctuary cliff pedestal supporting the golden nest
	StageTerrainRef._add_mesh(group, StageTerrainRef._cyl(1.75, 2.05, 1.95, 16), stone_mid, Vector3(0.0, -1.04, 0.0))
	StageTerrainRef._add_mesh(group, StageTerrainRef._cyl(1.85, 1.85, 0.22, 16), stone_light, Vector3(0.0, -0.06, 0.0))

	# Golden nest rim + plush crimson velvet cushion
	StageTerrainRef._add_mesh(group, StageTerrainRef._torus(1.08, 1.56, 24, 10), gold_mat, Vector3(0.0, 0.22, 0.0))
	StageTerrainRef._add_mesh(group, StageTerrainRef._cyl(1.20, 1.30, 0.28, 20), velvet_mat, Vector3(0.0, 0.19, 0.0))

	# Breathing body pivot
	var body_pivot: Node3D = Node3D.new()
	body_pivot.position = Vector3(0.0, 0.36, 0.0)
	group.add_child(body_pivot)

	# Chubby curled-up dragon torso & cream belly
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._sphere(0.76, 16, 12), body_mat, Vector3(0.0, 0.42, -0.10), Vector3.ZERO, Vector3(1.12, 0.78, 1.05))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._sphere(0.56, 14, 10), belly_mat, Vector3(0.0, 0.32, 0.24), Vector3.ZERO, Vector3(1.0, 0.72, 0.85))

	# Curled tail segments wrapping around cushion + golden spade tip
	for ti in range(7):
		var a: float = -0.4 + float(ti) * 0.46
		var tx: float = cos(a) * 0.74
		var tz: float = sin(a) * 0.74
		var tr: float = 0.18 - float(ti) * 0.014
		StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._sphere(tr, 10, 8), body_mat, Vector3(tx, 0.22, tz))
	StageTerrainRef._add_mesh(body_pivot, StageTerrainRef._cone(0.20, 0.34, 5), horn_mat, Vector3(0.66, 0.26, 0.48), Vector3(0.0, 0.0, -1.1))

	# Tiny adorable wings
	var wing_l: Node3D = Node3D.new()
	wing_l.position = Vector3(-0.68, 0.62, -0.12)
	StageTerrainRef._add_mesh(wing_l, StageTerrainRef._box(0.56, 0.08, 0.42), wing_mat, Vector3(-0.26, 0.08, 0.0), Vector3(0.15, 0.20, 0.45))
	body_pivot.add_child(wing_l)

	var wing_r: Node3D = Node3D.new()
	wing_r.position = Vector3(0.68, 0.62, -0.12)
	StageTerrainRef._add_mesh(wing_r, StageTerrainRef._box(0.56, 0.08, 0.42), wing_mat, Vector3(0.26, 0.08, 0.0), Vector3(0.15, -0.20, -0.45))
	body_pivot.add_child(wing_r)

	# Oversized chibi dragon head
	var head_group: Node3D = Node3D.new()
	head_group.position = Vector3(0.0, 0.78, 0.56)
	body_pivot.add_child(head_group)

	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.50, 16, 12), body_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.08, 0.94, 1.02))
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.26, 12, 10), belly_mat, Vector3(0.0, -0.10, 0.40), Vector3.ZERO, Vector3(1.22, 0.78, 0.95))

	# Tiny nostrils
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.04, 6, 6), eye_mat, Vector3(-0.10, -0.05, 0.62), Vector3.ZERO, Vector3.ONE, false)
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.04, 6, 6), eye_mat, Vector3(0.10, -0.05, 0.62), Vector3.ZERO, Vector3.ONE, false)

	# Sleepy closed eyes + rosy blush cheeks
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		StageTerrainRef._add_mesh(head_group, StageTerrainRef._capsule(0.028, 0.12, 6), eye_mat, Vector3(side * 0.22, 0.08, 0.45), Vector3(0.0, 0.0, PI * 0.5 + side * 0.14), Vector3.ONE, false)
		StageTerrainRef._add_mesh(head_group, StageTerrainRef._sphere(0.09, 8, 7), wing_mat, Vector3(side * 0.34, -0.04, 0.36), Vector3.ZERO, Vector3(1.15, 0.70, 0.42), false)

	# Twin golden baby horns
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._cone(0.11, 0.34, 8), horn_mat, Vector3(-0.24, 0.42, -0.06), Vector3(-0.25, 0.0, 0.38))
	StageTerrainRef._add_mesh(head_group, StageTerrainRef._cone(0.11, 0.34, 8), horn_mat, Vector3(0.24, 0.42, -0.06), Vector3(-0.25, 0.0, -0.38))

	# Golden Sneeze Flame Cone (apex at snout, wide flare toward +Z!)
	var sneeze_cone: Node3D = Node3D.new()
	sneeze_cone.position = Vector3(0.0, -0.06, 0.68)
	var sneeze_outer_mat: StandardMaterial3D = StageTerrainRef._make_fx_mat(Color(1.0, 0.62, 0.11, 0.66), true, true, false, 1.0)
	var sneeze_core_mat: StandardMaterial3D = StageTerrainRef._make_fx_mat(Color(1.0, 0.95, 0.69, 0.84), true, true, false, 1.2)
	StageTerrainRef._add_mesh(sneeze_cone, StageTerrainRef._cyl(0.06, 0.96, 2.8, 14), sneeze_outer_mat, Vector3(0.0, 0.0, 1.4), Vector3(-PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	StageTerrainRef._add_mesh(sneeze_cone, StageTerrainRef._cyl(0.04, 0.54, 2.2, 10), sneeze_core_mat, Vector3(0.0, 0.0, 1.1), Vector3(-PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	sneeze_cone.visible = false
	head_group.add_child(sneeze_cone)

	var tag: Label3D = StageTerrainRef._make_label("💤 幼年古龙", 2.48, Color(1.0, 0.96, 0.82), 44)
	group.add_child(tag)

	return {
		"root": group,
		"body_pivot": body_pivot,
		"head_group": head_group,
		"wing_l": wing_l,
		"wing_r": wing_r,
		"sneeze_cone": sneeze_cone,
		"tag": tag,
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

	if is_instance_valid(body_pivot):
		var breath: float = sin(t * 2.4)
		body_pivot.scale = Vector3(1.0 + breath * 0.045, 1.0 - breath * 0.04, 1.0 + breath * 0.045)

	if is_instance_valid(head_group):
		if is_sneezing:
			head_group.rotation.x = -0.22 + sin(t * 28.0) * 0.14
			head_group.rotation.z = 0.0
			head_group.position.z = 0.56 + sin(t * 28.0) * 0.06
		elif hurt_timer > 0.0:
			head_group.rotation.x = 0.0
			head_group.rotation.z = sin(t * 24.0) * 0.22
			head_group.position.z = 0.56
		else:
			head_group.rotation.x = sin(t * 2.4 - 0.5) * 0.08
			head_group.rotation.z = 0.0
			head_group.position.z = 0.56

	if is_instance_valid(wing_l) and is_instance_valid(wing_r):
		var flap: float = sin(t * 24.0) * 0.45 if is_sneezing else sin(t * 2.4) * 0.08
		wing_l.rotation.z = flap
		wing_r.rotation.z = -flap

	if is_instance_valid(sneeze_cone):
		sneeze_cone.visible = is_sneezing
		if is_sneezing:
			var ss: float = 0.85 + sin(t * 26.0) * 0.22
			sneeze_cone.scale = Vector3(ss, ss, 1.0 + cos(t * 22.0) * 0.18)
			sneeze_cone.rotation.z = t * 8.0

	if is_instance_valid(d_tag):
		if is_sneezing:
			_set_label_style(d_tag, "🔥 阿嚏!! 幼龙喷嚏!", Color(1.0, 0.86, 0.30))
		elif hurt_timer > 0.0:
			_set_label_style(d_tag, "💦 幼龙受惊!", Color(1.0, 0.52, 0.58))
		else:
			_set_label_style(d_tag, "💤 幼年古龙", Color(1.0, 0.96, 0.82))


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
