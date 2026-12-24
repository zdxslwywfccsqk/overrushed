class_name CritterModels
extends RefCounted
## Procedural 3D model builders and animation controllers for all 6 living defense critters.
## Includes Frog, Dragon, Slime, Hedgehog, Greed Frog, Turtle, Lv.2/Lv.3 upgrade
## crowns, co-op lifting handles, and elemental hazard/overdrive VFX attachments.

const MatLib = preload("res://src/rendering/material_library.gd")


# === PUBLIC API ===

static func create_critter_node(kind: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Critter_%s" % kind
	root.set_meta("kind", kind)

	var body_grp: Node3D = Node3D.new()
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
	var crown2: Node3D = _build_crown_lv2()
	crown2.name = "CrownLv2"
	crown2.position = Vector3(0.0, crown_y, 0.0)
	crown2.visible = false
	body_grp.add_child(crown2)

	var crown3: Node3D = _build_crown_lv3()
	crown3.name = "CrownLv3"
	crown3.position = Vector3(0.0, crown_y + 0.04, 0.0)
	crown3.visible = false
	body_grp.add_child(crown3)

	# FireGroup (burning hazard VFX)
	var fire_grp: Node3D = Node3D.new()
	fire_grp.name = "FireGroup"
	fire_grp.visible = false
	var f_outer: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.36, 0.08),
		{"emission": Color(1.0, 0.32, 0.05), "emission_strength": 1.35}
	)
	var f_inner: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.86, 0.22),
		{"emission": Color(1.0, 0.80, 0.16), "emission_strength": 1.65}
	)
	for i: int in range(6):
		var ang: float = float(i) * TAU / 6.0
		var r: float = 0.42
		MatLib.add_mesh(fire_grp, MatLib.cyl(0.015, 0.12, 0.48, 8), f_outer, Vector3(cos(ang) * r, 0.56, sin(ang) * r), Vector3(sin(ang) * 0.18, 0.0, -cos(ang) * 0.18), Vector3.ONE, false)
		MatLib.add_mesh(fire_grp, MatLib.cyl(0.010, 0.075, 0.34, 8), f_inner, Vector3(cos(ang) * (r * 0.72), 0.62, sin(ang) * (r * 0.72)), Vector3.ZERO, Vector3.ONE, false)
	root.add_child(fire_grp)

	# IceCube (frozen hazard VFX — translucent glossy block)
	var ice_cube: Node3D = Node3D.new()
	ice_cube.name = "IceCube"
	ice_cube.visible = false
	var ice_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.58, 0.92, 1.0, 0.54), Color(0.36, 0.84, 1.0), 0.45, false, true)
	var ice_rim: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.86, 0.98, 1.0, 0.82), Color(0.70, 0.96, 1.0), 0.85, true, false)
	MatLib.add_mesh(ice_cube, MatLib.box(Vector3(1.18, 1.18, 1.18)), ice_mat, Vector3(0.0, 0.59, 0.0), Vector3(0.0, 0.12, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(ice_cube, MatLib.box(Vector3(0.36, 0.36, 0.36)), ice_rim, Vector3(-0.38, 1.08, 0.32), Vector3(0.4, 0.5, 0.3), Vector3.ONE, false)
	MatLib.add_mesh(ice_cube, MatLib.box(Vector3(0.28, 0.28, 0.28)), ice_rim, Vector3(0.40, 0.22, -0.36), Vector3(-0.3, 0.4, 0.2), Vector3.ONE, false)
	root.add_child(ice_cube)

	# ComboAura (overdrive swirling rings + floating star gems)
	var combo_aura: Node3D = Node3D.new()
	combo_aura.name = "ComboAura"
	combo_aura.visible = false
	var ca_gold: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.84, 0.20, 0.82), Color(1.0, 0.82, 0.18), 1.45, true, true)
	var ca_pink: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.36, 0.78, 0.78), Color(1.0, 0.32, 0.76), 1.35, true, true)
	var ca_star: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.92, 0.34),
		{"emission": Color(1.0, 0.86, 0.24), "emission_strength": 1.6}
	)
	MatLib.add_mesh(combo_aura, MatLib.torus(0.68, 0.78, 24, 8), ca_gold, Vector3(0.0, 0.16, 0.0), Vector3(0.18, 0.0, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(combo_aura, MatLib.torus(0.64, 0.73, 24, 8), ca_pink, Vector3(0.0, 0.52, 0.0), Vector3(-0.35, 0.0, 0.25), Vector3.ONE, false)
	for i: int in range(4):
		var ang: float = float(i) * PI * 0.5
		MatLib.add_star_mesh(combo_aura, ca_star, Vector3(cos(ang) * 0.74, 0.58 + float(i % 2) * 0.26, sin(ang) * 0.74), 0.095)
	root.add_child(combo_aura)

	# AimRing (ground targeting / selection ring)
	var aim_ring: Node3D = MatLib.make_ground_ring(0.76, 0.09, Color(1.0, 0.88, 0.30, 0.85), 1.0)
	aim_ring.name = "AimRing"
	aim_ring.visible = false
	root.add_child(aim_ring)

	# Bar + crisp Chinese Tag
	var bar: Node3D = MatLib.make_3d_bar(1.15, 0.14, Color(0.46, 0.92, 0.58))
	bar.name = "Bar"
	bar.position = Vector3(0.0, bar_y, 0.0)
	root.add_child(bar)

	var tag: Label3D = MatLib.make_label3d("", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 0.0085)
	tag.name = "Tag"
	tag.position = Vector3(0.0, tag_y, 0.0)
	tag.visible = false
	root.add_child(tag)

	return root


static func animate_critter(node: Node3D, c: Dictionary, dt: float, t: float, upgrade_cost: int) -> void:
	if node == null:
		return
	var body_grp: Node3D = node.get_node_or_null("BodyGroup") as Node3D
	if body_grp == null:
		return

	var kind: String = str(c.get("kind", c.get("type", node.get_meta("kind", "frog"))))
	var lv: int = int(c.get("level", c.get("lv", 1)))

	# Lv.1 / 2 / 3 scale & crowns
	var lv_scale: float = 1.0 + clampi(lv - 1, 0, 2) * 0.11
	var crown2: Node3D = body_grp.get_node_or_null("CrownLv2") as Node3D
	var crown3: Node3D = body_grp.get_node_or_null("CrownLv3") as Node3D
	if crown2 != null:
		crown2.visible = (lv == 2)
	if crown3 != null:
		crown3.visible = (lv >= 3)

	# Aim yaw rotation
	var has_aim: bool = false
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
		var smat: StandardMaterial3D = node.get_meta("slime_mat") as StandardMaterial3D
		var cmat: StandardMaterial3D = node.get_meta("slime_core_mat") as StandardMaterial3D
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
		var bell_cup: Node3D = node.get_meta("bell_cup") as Node3D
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

	var fire_grp: Node3D = node.get_node_or_null("FireGroup") as Node3D
	if fire_grp != null:
		fire_grp.visible = on_fire
		if on_fire:
			fire_grp.rotation.y = t * 4.5
			var fs: float = 0.92 + sin(t * 18.0) * 0.14
			fire_grp.scale = Vector3(fs, 0.95 + cos(t * 14.0) * 0.18, fs)

	var ice_cube: Node3D = node.get_node_or_null("IceCube") as Node3D
	if ice_cube != null:
		ice_cube.visible = frozen
		if frozen:
			ice_cube.scale = Vector3.ONE * (0.98 + sin(t * 6.0) * 0.025)

	var combo_aura: Node3D = node.get_node_or_null("ComboAura") as Node3D
	if combo_aura != null:
		combo_aura.visible = combo
		if combo:
			combo_aura.rotation.y = t * 2.8
			var cs: float = 0.96 + sin(t * 5.0) * 0.07
			combo_aura.scale = Vector3(cs, 1.0, cs)

	var aim_ring: Node3D = node.get_node_or_null("AimRing") as Node3D
	if aim_ring != null:
		aim_ring.visible = aim_on
		if aim_on:
			aim_ring.rotation.y = t * 1.4
			var ap: float = 0.95 + sin(t * 6.5) * 0.06
			aim_ring.scale = Vector3(ap, 1.0, ap)

	# Progress / Ammo / Hazard Bar
	var bar: Node3D = node.get_node_or_null("Bar") as Node3D
	if bar != null:
		bar.rotation.y = -node.rotation.y
		var ratio: float = -1.0
		var bar_col: Color = Color(0.46, 0.92, 0.58)
		if c.has("bar_ratio"):
			ratio = float(c["bar_ratio"])
			bar_col = c.get("bar_color", bar_col) as Color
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
			MatLib.update_bar(bar, ratio, bar_col)
		else:
			bar.visible = false

	# Crisp Chinese Tag
	var tag: Label3D = node.get_node_or_null("Tag") as Label3D
	if tag != null:
		var custom_txt: String = str(c.get("tag_text", c.get("tag", "")))
		var ammo_val: int = int(c.get("ammo", -1))
		var has_loaded_flag: bool = c.has("loaded")
		var is_loaded: bool = bool(c.get("loaded", ammo_val > 0))
		var needs_coop: bool = bool(c.get("coop_lift", c.get("needs_coop", c.get("show_coop_tag", false))))
		var can_upg: bool = bool(c.get("can_upgrade", c.get("upgrade_prompt", false)))

		if custom_txt != "":
			tag.text = custom_txt
			tag.modulate = c.get("tag_color", Color(1.0, 0.96, 0.86)) as Color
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


# === CROWNS & LIFTING HANDLES ===

static func _build_crown_lv2() -> Node3D:
	var c: Node3D = Node3D.new()
	var mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.96, 0.84, 0.36),
		{"outline": true, "outline_width": 0.014, "emission": Color(1.0, 0.82, 0.25), "emission_strength": 0.35}
	)
	MatLib.add_mesh(c, MatLib.torus(0.14, 0.20, 14, 8), mat)
	for i: int in range(4):
		var ang: float = float(i) * PI * 0.5
		MatLib.add_mesh(c, MatLib.cyl(0.008, 0.055, 0.16, 6), mat, Vector3(cos(ang) * 0.17, 0.09, sin(ang) * 0.17))
	return c


static func _build_crown_lv3() -> Node3D:
	var c: Node3D = Node3D.new()
	var gold: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.84, 0.20),
		{"outline": true, "outline_width": 0.015, "emission": Color(1.0, 0.78, 0.16), "emission_strength": 0.55}
	)
	var ruby: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.98, 0.18, 0.32),
		{"emission": Color(1.0, 0.20, 0.36), "emission_strength": 0.90}
	)
	MatLib.add_mesh(c, MatLib.torus(0.17, 0.24, 16, 8), gold)
	MatLib.add_mesh(c, MatLib.sphere(0.17, 0.18, 8, 12), ruby, Vector3(0.0, 0.06, 0.0))
	for i: int in range(6):
		var ang: float = float(i) * TAU / 6.0
		MatLib.add_mesh(c, MatLib.cyl(0.010, 0.062, 0.22, 6), gold, Vector3(cos(ang) * 0.20, 0.12, sin(ang) * 0.20))
		MatLib.add_mesh(c, MatLib.sphere(0.036, -1.0, 6, 8), ruby, Vector3(cos(ang) * 0.20, 0.24, sin(ang) * 0.20))
	return c


static func _add_lifting_handles(parent: Node3D, half_w: float, y_pos: float) -> void:
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.88, 0.68, 0.24), {"outline": true, "outline_width": 0.018, "rim_strength": 0.55})
	var wood_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 0.32, 0.14), {"outline": true, "outline_width": 0.018})
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		var x_base: float = side * half_w
		var x_bar: float = side * (half_w + 0.15)
		MatLib.add_mesh(parent, MatLib.cyl(0.036, 0.036, 0.20, 10), brass_mat, Vector3(x_base + side * 0.07, y_pos, 0.15), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(parent, MatLib.cyl(0.036, 0.036, 0.20, 10), brass_mat, Vector3(x_base + side * 0.07, y_pos, -0.15), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(parent, MatLib.cyl(0.048, 0.048, 0.44, 12), wood_mat, Vector3(x_bar, y_pos, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
		MatLib.add_mesh(parent, MatLib.sphere(0.058, -1.0, 8, 10), brass_mat, Vector3(x_bar, y_pos, 0.21))
		MatLib.add_mesh(parent, MatLib.sphere(0.058, -1.0, 8, 10), brass_mat, Vector3(x_bar, y_pos, -0.21))


# === CRITTER MODEL BUILDERS ===

static func _build_critter_frog(body_grp: Node3D) -> void:
	var green_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.78, 0.36), {"outline": true})
	var cheek_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.90, 0.44), {"outline": true, "outline_width": 0.016})
	var belly_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.93, 0.66), {"outline": true, "outline_width": 0.016})
	var dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.06, 0.16))
	var white_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 1.0, 1.0), {"outline": true, "outline_width": 0.015})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.82, 0.24), {"outline": true, "outline_width": 0.015})
	var sprout_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.40, 0.92, 0.26), {"outline": true, "outline_width": 0.014})

	# Plump squatting toad body + cream belly
	MatLib.add_mesh(body_grp, MatLib.sphere(0.44, 0.74, 12, 18), green_mat, Vector3(0.0, 0.38, 0.0), Vector3.ZERO, Vector3(1.12, 0.92, 1.08))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.32, 0.46, 10, 14), belly_mat, Vector3(0.0, 0.28, 0.22), Vector3.ZERO, Vector3(1.0, 0.95, 0.65))
	# Puffy inflatable cannon cheeks
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.sphere(0.20, -1.0, 10, 12), cheek_mat, Vector3(side * 0.38, 0.42, 0.22))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.18, 0.24, 8, 12), green_mat, Vector3(side * 0.42, 0.15, -0.14), Vector3.ZERO, Vector3(0.95, 0.75, 1.25))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.12, 0.16, 8, 10), green_mat, Vector3(side * 0.30, 0.11, 0.34), Vector3.ZERO, Vector3(1.1, 0.6, 1.2))
	# Cannon-mouth nozzle facing +Z
	MatLib.add_mesh(body_grp, MatLib.cyl(0.20, 0.24, 0.26, 16), green_mat, Vector3(0.0, 0.46, 0.45), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.16, 0.22, 16, 8), gold_mat, Vector3(0.0, 0.46, 0.57), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.15, 0.15, 0.08, 14), dark_mat, Vector3(0.0, 0.46, 0.56), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	# Big bulging frog eyes on top
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.sphere(0.155, -1.0, 10, 14), green_mat, Vector3(side * 0.22, 0.76, 0.14))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.115, -1.0, 8, 12), white_mat, Vector3(side * 0.22, 0.77, 0.23))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.058, -1.0, 8, 10), dark_mat, Vector3(side * 0.22, 0.77, 0.32), Vector3.ZERO, Vector3.ONE, false)
	# Sprout crown between eyes
	MatLib.add_mesh(body_grp, MatLib.cyl(0.022, 0.028, 0.18, 8), sprout_mat, Vector3(0.0, 0.84, 0.06))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.10, 0.04, 8, 10), sprout_mat, Vector3(-0.09, 0.94, 0.06), Vector3(0.0, 0.0, 0.42), Vector3(1.25, 0.42, 0.75))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.10, 0.04, 8, 10), sprout_mat, Vector3(0.09, 0.94, 0.06), Vector3(0.0, 0.0, -0.42), Vector3(1.25, 0.42, 0.75))


static func _build_critter_dragon(body_grp: Node3D) -> void:
	var red_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.88, 0.18, 0.18), {"outline": true})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.82, 0.28), {"outline": true, "outline_width": 0.016})
	var furnace_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.52, 0.08),
		{"emission": Color(1.0, 0.46, 0.06), "emission_strength": 1.35}
	)
	var dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.20, 0.14, 0.18), {"outline": true, "outline_width": 0.014})
	var eye_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.92, 0.26),
		{"emission": Color(1.0, 0.86, 0.20), "emission_strength": 0.75}
	)

	# Chunky heavy dragon body + glowing furnace belly grate
	MatLib.add_mesh(body_grp, MatLib.sphere(0.48, 0.86, 12, 18), red_mat, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, Vector3(1.12, 1.0, 1.08))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.34, 0.56, 10, 14), gold_mat, Vector3(0.0, 0.40, 0.25), Vector3.ZERO, Vector3(0.95, 0.92, 0.65))
	# Molten furnace belly bars
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.32, 0.26, 0.08)), furnace_mat, Vector3(0.0, 0.38, 0.47), Vector3.ZERO, Vector3.ONE, false)
	var grate_xs: Array[float] = [-0.09, 0.0, 0.09]
	for x_bar: float in grate_xs:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.032, 0.28, 0.10)), dark_mat, Vector3(x_bar, 0.38, 0.48), Vector3.ZERO, Vector3.ONE, false)

	# Dragon head + snout + horns + fierce golden eyes
	MatLib.add_mesh(body_grp, MatLib.sphere(0.30, 0.50, 12, 16), red_mat, Vector3(0.0, 0.88, 0.18), Vector3.ZERO, Vector3(1.06, 0.92, 1.12))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.32, 0.22, 0.32)), red_mat, Vector3(0.0, 0.84, 0.46))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.09, 0.14)), furnace_mat, Vector3(0.0, 0.78, 0.58), Vector3.ZERO, Vector3.ONE, false)
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.018, 0.075, 0.28, 10), gold_mat, Vector3(side * 0.20, 1.12, 0.08), Vector3(-0.35, 0.0, -side * 0.35))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.062, -1.0, 8, 10), eye_mat, Vector3(side * 0.15, 0.93, 0.42), Vector3.ZERO, Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.28, 0.06)), red_mat, Vector3(side * 0.52, 0.68, -0.22), Vector3(0.18, -side * 0.42, side * 0.26))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.26, 0.18, 0.07)), gold_mat, Vector3(side * 0.48, 0.65, -0.21), Vector3(0.18, -side * 0.42, side * 0.26), Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.sphere(0.16, 0.20, 8, 12), red_mat, Vector3(side * 0.32, 0.12, 0.14), Vector3.ZERO, Vector3(1.0, 0.7, 1.35))

	# Flame tail
	MatLib.add_mesh(body_grp, MatLib.cyl(0.06, 0.14, 0.46, 10), red_mat, Vector3(0.0, 0.24, -0.58), Vector3(1.25, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.015, 0.10, 0.26, 8), furnace_mat, Vector3(0.0, 0.34, -0.82), Vector3(-0.35, 0.0, 0.0), Vector3.ONE, false)

	# Twin brass side lifting handles (双人抬杠!)
	_add_lifting_handles(body_grp, 0.54, 0.46)


static func _build_critter_slime(root: Node3D, body_grp: Node3D) -> void:
	var jelly_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.28, 0.88, 1.0, 0.74), Color(0.20, 0.82, 1.0), 0.42, false, false)
	var core_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.68, 0.96, 1.0, 0.68), Color(0.55, 0.94, 1.0), 0.72, false, false)
	var bubble_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.92, 0.99, 1.0, 0.75), Color(0.85, 0.98, 1.0), 0.60, true, false)
	var cork_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.54, 0.32), {"outline": true, "outline_width": 0.018})
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.88, 0.68, 0.24), {"outline": true, "outline_width": 0.014})

	# Glossy translucent dome + inner core + suspended bubbles
	var dome: MeshInstance3D = MatLib.add_mesh(body_grp, MatLib.sphere(0.52, 0.92, 16, 22), jelly_mat, Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3(1.08, 0.94, 1.08))
	dome.name = "SlimeDome"
	var core: MeshInstance3D = MatLib.add_mesh(body_grp, MatLib.sphere(0.28, 0.48, 10, 14), core_mat, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, Vector3.ONE, false)
	core.name = "SlimeCore"
	var bubble_positions: Array[Vector3] = [
		Vector3(-0.20, 0.30, 0.14),
		Vector3(0.22, 0.48, -0.08),
		Vector3(-0.12, 0.58, -0.14),
		Vector3(0.16, 0.24, 0.18),
		Vector3(0.02, 0.52, 0.18),
	]
	for bp: Vector3 in bubble_positions:
		MatLib.add_mesh(body_grp, MatLib.sphere(0.062, -1.0, 8, 10), bubble_mat, bp, Vector3.ZERO, Vector3.ONE, false)

	MatLib.add_cute_eyes(body_grp, 0.44, 0.44, 0.165, 0.062, Color(1.0, 0.62, 0.76))

	# Wooden cork hat perched on top!
	MatLib.add_mesh(body_grp, MatLib.cyl(0.21, 0.16, 0.22, 14), cork_mat, Vector3(0.0, 0.92, 0.0), Vector3(0.0, 0.0, 0.08))
	MatLib.add_mesh(body_grp, MatLib.torus(0.055, 0.082, 12, 6), brass_mat, Vector3(-0.02, 1.07, 0.0), Vector3(PI * 0.5, 0.0, 0.08))

	root.set_meta("slime_mat", jelly_mat)
	root.set_meta("slime_core_mat", core_mat)


static func _build_critter_hedgehog(body_grp: Node3D) -> void:
	var cream_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.95, 0.85, 0.62), {"outline": true})
	var blue_quill: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.24, 0.82, 1.0),
		{"outline": true, "outline_width": 0.018, "emission": Color(0.20, 0.78, 1.0), "emission_strength": 0.55}
	)
	var gold_quill: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.84, 0.20),
		{"outline": true, "outline_width": 0.018, "emission": Color(1.0, 0.78, 0.16), "emission_strength": 0.48}
	)
	var copper_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.86, 0.48, 0.22), {"outline": true, "outline_width": 0.016})
	var plasma_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.55, 0.97, 1.0),
		{"emission": Color(0.35, 0.94, 1.0), "emission_strength": 1.6}
	)
	var dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.12, 0.16))

	# Round cozy body + pointed cute snout + feet
	MatLib.add_mesh(body_grp, MatLib.sphere(0.42, 0.72, 12, 18), cream_mat, Vector3(0.0, 0.36, 0.04), Vector3.ZERO, Vector3(1.06, 0.92, 1.12))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.05, 0.16, 0.24, 12), cream_mat, Vector3(0.0, 0.34, 0.52), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.055, -1.0, 8, 10), dark_mat, Vector3(0.0, 0.35, 0.64))
	MatLib.add_cute_eyes(body_grp, 0.43, 0.45, 0.145, 0.052)
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.sphere(0.075, -1.0, 8, 10), cream_mat, Vector3(side * 0.24, 0.58, 0.22), Vector3.ZERO, Vector3(0.9, 1.0, 0.5))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.11, 0.14, 8, 10), cream_mat, Vector3(side * 0.24, 0.09, 0.20), Vector3.ZERO, Vector3(1.0, 0.7, 1.25))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.11, 0.14, 8, 10), cream_mat, Vector3(side * 0.24, 0.09, -0.20), Vector3.ZERO, Vector3(1.0, 0.7, 1.25))

	# Radial fan of electric-blue & golden quills
	for i: int in range(11):
		var frac: float = float(i) / 10.0
		var ang: float = lerpf(-1.25, 1.25, frac)
		var row_z: float = -0.14 - absf(ang) * 0.10
		var q_mat: ShaderMaterial = blue_quill if (i % 2 == 0) else gold_quill
		MatLib.add_mesh(body_grp, MatLib.cyl(0.012, 0.088, 0.44, 8), q_mat, Vector3(sin(ang) * 0.44, 0.52 + cos(ang) * 0.18, row_z), Vector3(-0.62, 0.0, -ang * 0.85))
		if i % 2 == 1:
			var q2_mat: ShaderMaterial = gold_quill if (i % 4 == 1) else blue_quill
			MatLib.add_mesh(body_grp, MatLib.cyl(0.012, 0.078, 0.38, 8), q2_mat, Vector3(sin(ang) * 0.34, 0.62, -0.34), Vector3(-0.98, 0.0, -ang * 0.65))

	# Copper Tesla coil ring + plasma orb on back crown
	MatLib.add_mesh(body_grp, MatLib.cyl(0.06, 0.08, 0.28, 10), copper_mat, Vector3(0.0, 0.78, -0.08))
	MatLib.add_mesh(body_grp, MatLib.torus(0.16, 0.23, 18, 8), copper_mat, Vector3(0.0, 0.84, -0.08))
	MatLib.add_mesh(body_grp, MatLib.torus(0.12, 0.18, 16, 8), copper_mat, Vector3(0.0, 0.74, -0.08))
	var orb: MeshInstance3D = MatLib.add_mesh(body_grp, MatLib.sphere(0.115, -1.0, 10, 14), plasma_mat, Vector3(0.0, 0.96, -0.08), Vector3.ZERO, Vector3.ONE, false)
	orb.name = "TeslaOrb"


static func _build_critter_greedfrog(body_grp: Node3D) -> void:
	var jade_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.62, 0.44), {"outline": true})
	var belly_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.90, 0.64), {"outline": true, "outline_width": 0.016})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.84, 0.20),
		{"outline": true, "outline_width": 0.018, "emission": Color(1.0, 0.76, 0.14), "emission_strength": 0.35}
	)
	var velvet_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.14, 0.24), {"outline": true, "outline_width": 0.016})
	var gem_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.24, 0.95, 0.56),
		{"emission": Color(0.20, 0.92, 0.52), "emission_strength": 0.85}
	)
	var dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.16, 0.10, 0.14))

	# Extra-wide regal giant frog body
	MatLib.add_mesh(body_grp, MatLib.sphere(0.54, 0.84, 14, 20), jade_mat, Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3(1.18, 0.92, 1.12))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.40, 0.56, 10, 16), belly_mat, Vector3(0.0, 0.32, 0.26), Vector3.ZERO, Vector3(1.05, 0.94, 0.65))
	# Huge bulging greed cheeks
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.sphere(0.26, -1.0, 10, 14), jade_mat, Vector3(side * 0.46, 0.44, 0.24))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.21, 0.24, 8, 12), jade_mat, Vector3(side * 0.50, 0.15, -0.14), Vector3.ZERO, Vector3(1.0, 0.72, 1.3))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.14, 0.18, 8, 10), jade_mat, Vector3(side * 0.34, 0.11, 0.38))

	# Giant golden coin medallion on chest (with dark square center hole)
	MatLib.add_mesh(body_grp, MatLib.cyl(0.22, 0.22, 0.055, 18), gold_mat, Vector3(0.0, 0.34, 0.56), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.11, 0.11, 0.07)), dark_mat, Vector3(0.0, 0.34, 0.57), Vector3.ZERO, Vector3.ONE, false)
	# Wide gold-rimmed greed mouth
	MatLib.add_mesh(body_grp, MatLib.torus(0.18, 0.24, 16, 8), gold_mat, Vector3(0.0, 0.55, 0.55), Vector3(PI * 0.5, 0.0, 0.0), Vector3(1.25, 0.85, 1.0))

	# Smug golden eyes
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.sphere(0.16, -1.0, 10, 14), jade_mat, Vector3(side * 0.26, 0.84, 0.16))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.115, -1.0, 8, 12), gold_mat, Vector3(side * 0.26, 0.84, 0.26))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.055, -1.0, 6, 8), dark_mat, Vector3(side * 0.26, 0.84, 0.35), Vector3.ZERO, Vector3.ONE, false)

	# Merchant crown perched on head
	MatLib.add_mesh(body_grp, MatLib.torus(0.18, 0.25, 16, 8), gold_mat, Vector3(0.0, 0.90, 0.04))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.19, 0.22, 10, 12), velvet_mat, Vector3(0.0, 0.98, 0.04))
	MatLib.add_mesh(body_grp, MatLib.octa(0.095), gem_mat, Vector3(0.0, 1.02, 0.24))

	# Twin brass lifting handles (双人抬杠!)
	_add_lifting_handles(body_grp, 0.62, 0.44)


static func _build_critter_turtle(root: Node3D, body_grp: Node3D) -> void:
	var shell_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.52, 0.48), {"outline": true})
	var plate_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.58, 0.64, 0.58), {"outline": true, "outline_width": 0.015})
	var moss_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.32, 0.78, 0.30), {"outline": true, "outline_width": 0.014})
	var skin_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.68, 0.44), {"outline": true})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.82, 0.22),
		{"outline": true, "outline_width": 0.016, "emission": Color(1.0, 0.78, 0.16), "emission_strength": 0.35}
	)
	var wood_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.54, 0.32, 0.15), {"outline": true, "outline_width": 0.015})
	var lid_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.10, 0.16))

	# Heavy mossy hex-stone dome shell
	MatLib.add_mesh(body_grp, MatLib.cyl(0.58, 0.64, 0.26, 6), shell_mat, Vector3(0.0, 0.26, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.42, 0.56, 0.30, 6), plate_mat, Vector3(0.0, 0.52, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.28, 0.42, 0.14, 6), shell_mat, Vector3(0.0, 0.72, 0.0))
	# Mossy tufts around shell rim
	var moss_positions: Array[Vector3] = [
		Vector3(-0.34, 0.54, 0.26),
		Vector3(0.36, 0.46, -0.24),
		Vector3(-0.22, 0.68, -0.26),
		Vector3(0.24, 0.66, 0.22),
	]
	for mp: Vector3 in moss_positions:
		MatLib.add_mesh(body_grp, MatLib.sphere(0.13, 0.09, 8, 10), moss_mat, mp, Vector3.ZERO, Vector3(1.25, 0.65, 1.1))

	# Sturdy turtle legs
	var sides: Array[float] = [-1.0, 1.0]
	for sx: float in sides:
		for sz: float in sides:
			MatLib.add_mesh(body_grp, MatLib.cyl(0.11, 0.13, 0.22, 10), skin_mat, Vector3(sx * 0.42, 0.11, sz * 0.34))

	# Sleepy head poking out +Z
	MatLib.add_mesh(body_grp, MatLib.sphere(0.21, 0.36, 10, 14), skin_mat, Vector3(0.0, 0.30, 0.64), Vector3.ZERO, Vector3(1.0, 0.92, 1.15))
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.08, 0.022, 0.025)), lid_mat, Vector3(side * 0.10, 0.34, 0.82), Vector3(0.0, side * 0.2, 0.0), Vector3.ONE, false)

	# Shell-top golden alarm bell on wooden yoke
	var bell: Node3D = Node3D.new()
	bell.name = "AlarmBell"
	bell.position = Vector3(0.0, 0.80, 0.0)
	MatLib.add_mesh(bell, MatLib.box(Vector3(0.06, 0.34, 0.06)), wood_mat, Vector3(-0.22, 0.16, 0.0))
	MatLib.add_mesh(bell, MatLib.box(Vector3(0.06, 0.34, 0.06)), wood_mat, Vector3(0.22, 0.16, 0.0))
	MatLib.add_mesh(bell, MatLib.box(Vector3(0.52, 0.06, 0.08)), wood_mat, Vector3(0.0, 0.34, 0.0))
	var bell_cup: Node3D = Node3D.new()
	bell_cup.name = "BellCup"
	bell_cup.position = Vector3(0.0, 0.30, 0.0)
	MatLib.add_mesh(bell_cup, MatLib.cyl(0.08, 0.18, 0.24, 14), gold_mat, Vector3(0.0, -0.14, 0.0))
	MatLib.add_mesh(bell_cup, MatLib.torus(0.15, 0.20, 14, 8), gold_mat, Vector3(0.0, -0.25, 0.0))
	MatLib.add_mesh(bell_cup, MatLib.sphere(0.055, -1.0, 8, 10), gold_mat, Vector3(0.0, -0.29, 0.0))
	bell.add_child(bell_cup)
	body_grp.add_child(bell)
	root.set_meta("bell_cup", bell_cup)
