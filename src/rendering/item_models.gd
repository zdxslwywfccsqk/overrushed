class_name ItemModels
extends RefCounted
## Procedural 3D model builders for all 5 carryable kitchen & ammo items.
## Includes raw berries, raw/fried chili peppers, ice water buckets, and the
## radiant 2P relay Combo Core star gem.

const MatLib = preload("res://src/rendering/material_library.gd")


# === PUBLIC FACTORY ===

static func create_item_node(kind: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Item_%s" % kind

	match kind:
		"raw_berry":
			_build_raw_berry(root)
		"raw_chili":
			_build_raw_chili(root)
		"fried_chili":
			_build_fried_chili(root)
		"ice_water":
			_build_ice_water(root)
		"combo_core":
			_build_combo_core(root)
		_:
			var box_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.95, 0.76, 0.34), {"outline": true})
			MatLib.add_mesh(root, MatLib.box(Vector3(0.28, 0.28, 0.28)), box_mat, Vector3(0.0, 0.16, 0.0))

	root.scale = Vector3.ONE * 1.70
	return root


# === ITEM BUILDERS ===

static func _build_raw_berry(root: Node3D) -> void:
	var berry_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.56, 0.22, 0.86),
		{"outline": true, "outline_width": 0.020, "rim_strength": 0.52, "rim_color": Color(0.95, 0.80, 1.0)}
	)
	var shine_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.94, 1.0),
		{"emission": Color(1.0, 0.90, 1.0), "emission_strength": 0.5}
	)
	var leaf_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.78, 0.32), {"outline": true, "outline_width": 0.016})
	var stem_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.28, 0.14), {"outline": true, "outline_width": 0.014})

	var positions: Array[Vector3] = [
		Vector3(-0.11, 0.13, 0.06),
		Vector3(0.11, 0.13, 0.06),
		Vector3(0.0, 0.16, -0.09),
	]
	for bp: Vector3 in positions:
		MatLib.add_mesh(root, MatLib.sphere(0.135, -1.0, 10, 14), berry_mat, bp)
		MatLib.add_mesh(root, MatLib.sphere(0.036, -1.0, 6, 8), shine_mat, bp + Vector3(-0.04, 0.06, 0.09), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(root, MatLib.cyl(0.022, 0.026, 0.16, 8), stem_mat, Vector3(0.0, 0.30, 0.0), Vector3(0.0, 0.0, 0.12))
	MatLib.add_mesh(root, MatLib.sphere(0.11, 0.05, 8, 12), leaf_mat, Vector3(0.11, 0.32, 0.02), Vector3(0.2, 0.3, -0.35), Vector3(1.35, 0.42, 0.78))
	MatLib.add_mesh(root, MatLib.sphere(0.09, 0.045, 8, 12), leaf_mat, Vector3(-0.09, 0.30, -0.03), Vector3(-0.15, -0.4, 0.38), Vector3(1.15, 0.40, 0.72))


static func _build_raw_chili(root: Node3D) -> void:
	var chili_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.95, 0.16, 0.16), {"outline": true, "outline_width": 0.020, "rim_strength": 0.45})
	var cap_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.74, 0.26), {"outline": true, "outline_width": 0.016})
	MatLib.add_mesh(root, MatLib.cap(0.105, 0.30, 12), chili_mat, Vector3(0.0, 0.20, 0.0), Vector3(0.0, 0.0, -0.32))
	MatLib.add_mesh(root, MatLib.cyl(0.088, 0.042, 0.22, 12), chili_mat, Vector3(0.10, 0.11, 0.02), Vector3(0.0, 0.0, -0.95))
	MatLib.add_mesh(root, MatLib.cyl(0.042, 0.008, 0.14, 10), chili_mat, Vector3(0.22, 0.07, 0.03), Vector3(0.0, 0.0, -1.35))
	MatLib.add_mesh(root, MatLib.cyl(0.055, 0.095, 0.08, 10), cap_mat, Vector3(-0.06, 0.34, 0.0), Vector3(0.0, 0.0, 0.25))
	MatLib.add_mesh(root, MatLib.cyl(0.020, 0.026, 0.14, 8), cap_mat, Vector3(-0.11, 0.42, 0.0), Vector3(0.0, 0.0, 0.58))


static func _build_fried_chili(root: Node3D) -> void:
	var hot_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.30, 0.06), {
		"outline": true,
		"outline_width": 0.022,
		"emission": Color(1.0, 0.38, 0.06),
		"emission_strength": 0.78,
		"rim_strength": 0.60,
	})
	var sear_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.28, 0.10, 0.06))
	var flame_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.80, 0.18), {
		"emission": Color(1.0, 0.68, 0.12),
		"emission_strength": 1.35,
		"rim_strength": 0.3,
	})
	var cap_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 0.76, 0.18), {"outline": true, "outline_width": 0.015})

	MatLib.add_mesh(root, MatLib.cap(0.115, 0.32, 12), hot_mat, Vector3(0.0, 0.22, 0.0), Vector3(0.0, 0.0, -0.30))
	MatLib.add_mesh(root, MatLib.cyl(0.092, 0.044, 0.22, 12), hot_mat, Vector3(0.11, 0.12, 0.02), Vector3(0.0, 0.0, -0.92))
	MatLib.add_mesh(root, MatLib.cyl(0.044, 0.010, 0.14, 10), hot_mat, Vector3(0.23, 0.08, 0.03), Vector3(0.0, 0.0, -1.32))
	# Grill sear marks
	MatLib.add_mesh(root, MatLib.box(Vector3(0.18, 0.022, 0.19)), sear_mat, Vector3(0.02, 0.22, 0.0), Vector3(0.0, 0.0, -0.30), Vector3.ONE, false)
	MatLib.add_mesh(root, MatLib.box(Vector3(0.15, 0.022, 0.17)), sear_mat, Vector3(0.08, 0.14, 0.01), Vector3(0.0, 0.0, -0.75), Vector3.ONE, false)
	MatLib.add_mesh(root, MatLib.cyl(0.055, 0.095, 0.08, 10), cap_mat, Vector3(-0.06, 0.36, 0.0), Vector3(0.0, 0.0, 0.25))
	# Blazing golden flames
	for i: int in range(4):
		var ang: float = float(i) * PI * 0.5 + 0.35
		var fp: Vector3 = Vector3(cos(ang) * 0.15, 0.33 + float(i % 2) * 0.08, sin(ang) * 0.13)
		MatLib.add_mesh(root, MatLib.cyl(0.008, 0.068, 0.24, 8), flame_mat, fp, Vector3(sin(ang) * 0.24, 0.0, -cos(ang) * 0.24), Vector3.ONE, false)
	MatLib.add_mesh(root, MatLib.cyl(0.01, 0.08, 0.28, 8), flame_mat, Vector3(0.04, 0.42, 0.0), Vector3(0.0, 0.0, -0.15), Vector3.ONE, false)


static func _build_ice_water(root: Node3D) -> void:
	var wood_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.68, 0.44, 0.22),
		{"outline": true, "outline_width": 0.020, "secondary": Color(0.54, 0.33, 0.15)}
	)
	var iron_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.32, 0.35, 0.42), {"outline": true, "outline_width": 0.016})
	var water_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.28, 0.88, 1.0, 0.82), Color(0.24, 0.82, 1.0), 0.45, false, false)
	var ice_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.76, 0.96, 1.0, 0.80), Color(0.50, 0.90, 1.0), 0.55, false, false)

	MatLib.add_mesh(root, MatLib.cyl(0.20, 0.15, 0.32, 14), wood_mat, Vector3(0.0, 0.17, 0.0))
	MatLib.add_mesh(root, MatLib.torus(0.165, 0.195, 16, 8), iron_mat, Vector3(0.0, 0.10, 0.0), Vector3.ZERO, Vector3(1.0, 0.65, 1.0))
	MatLib.add_mesh(root, MatLib.torus(0.185, 0.215, 16, 8), iron_mat, Vector3(0.0, 0.26, 0.0), Vector3.ZERO, Vector3(1.0, 0.65, 1.0))
	# Bucket handle arch
	MatLib.add_mesh(root, MatLib.torus(0.185, 0.210, 18, 8), iron_mat, Vector3(0.0, 0.32, 0.0), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.0, 1.0, 0.85))
	# Sparkling cyan water surface + 3 translucent ice cubes
	MatLib.add_mesh(root, MatLib.cyl(0.175, 0.175, 0.04, 14), water_mat, Vector3(0.0, 0.31, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(root, MatLib.box(Vector3(0.11, 0.11, 0.11)), ice_mat, Vector3(-0.06, 0.35, 0.04), Vector3(0.35, 0.45, 0.20), Vector3.ONE, false)
	MatLib.add_mesh(root, MatLib.box(Vector3(0.095, 0.095, 0.095)), ice_mat, Vector3(0.07, 0.34, -0.03), Vector3(-0.25, 0.80, 0.35), Vector3.ONE, false)
	MatLib.add_mesh(root, MatLib.box(Vector3(0.085, 0.085, 0.085)), ice_mat, Vector3(0.01, 0.38, -0.05), Vector3(0.55, 0.20, -0.40), Vector3.ONE, false)


static func _build_combo_core(root: Node3D) -> void:
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.86, 0.22), {
		"outline": true,
		"outline_width": 0.018,
		"emission": Color(1.0, 0.78, 0.16),
		"emission_strength": 1.15,
		"rim_strength": 0.85,
	})
	var cyan_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.24, 0.94, 1.0, 0.90), Color(0.24, 0.94, 1.0), 1.4, true, true)
	var pink_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.34, 0.74, 0.90), Color(1.0, 0.34, 0.74), 1.4, true, true)

	var core: MeshInstance3D = MatLib.add_mesh(root, MatLib.octa(0.19), gold_mat, Vector3(0.0, 0.26, 0.0))
	core.name = "SpinCore"
	var ring_a: MeshInstance3D = MatLib.add_mesh(root, MatLib.torus(0.24, 0.28, 22, 8), cyan_mat, Vector3(0.0, 0.26, 0.0), Vector3(0.65, 0.0, 0.45), Vector3.ONE, false)
	ring_a.name = "RingA"
	var ring_b: MeshInstance3D = MatLib.add_mesh(root, MatLib.torus(0.24, 0.28, 22, 8), pink_mat, Vector3(0.0, 0.26, 0.0), Vector3(-0.65, 0.4, -0.45), Vector3.ONE, false)
	ring_b.name = "RingB"
	for i: int in range(4):
		var ang: float = float(i) * PI * 0.5
		MatLib.add_mesh(
			root,
			MatLib.octa(0.045),
			gold_mat,
			Vector3(cos(ang) * 0.30, 0.26 + sin(ang * 2.0) * 0.06, sin(ang) * 0.30),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
	root.set_meta("spin_core", core)
	root.set_meta("ring_a", ring_a)
	root.set_meta("ring_b", ring_b)
