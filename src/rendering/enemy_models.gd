class_name EnemyModels
extends RefCounted
## Procedural 3D model builders and animation controllers for all 9 enemies and bosses.
## Covers Grunt, Knight, Arson, Poacher, Balloon, Boar, Boss Crab, Frost Boss,
## Paladin Boss, plus the Co-op Shield Dome and status rings.

const MatLib = preload("res://src/rendering/material_library.gd")


# === PUBLIC API ===

static func create_enemy_node(kind: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Enemy_%s" % kind
	root.set_meta("kind", kind)

	var body_grp: Node3D = Node3D.new()
	body_grp.name = "BodyGroup"
	root.add_child(body_grp)

	var is_boss: bool = _is_boss_kind(kind)
	var hp_y: float = 1.68
	var stun_y: float = 1.46
	var ring_r: float = 0.62
	var bar_w: float = 1.15
	var dome_r: float = 1.90
	var dome_col: Color = Color(0.28, 0.86, 1.0, 0.32)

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
	var hp_bar: Node3D = MatLib.make_3d_bar(bar_w, 0.16 if is_boss else 0.13, Color(0.95, 0.28, 0.28))
	hp_bar.name = "HpBar"
	hp_bar.position = Vector3(0.0, hp_y, 0.0)
	root.add_child(hp_bar)

	# StunGroup (3 orbiting golden 3D stars)
	var stun_grp: Node3D = Node3D.new()
	stun_grp.name = "StunGroup"
	stun_grp.position = Vector3(0.0, stun_y, 0.0)
	stun_grp.set_meta("base_y", stun_y)
	stun_grp.visible = false
	var star_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.90, 0.22),
		{"emission": Color(1.0, 0.84, 0.18), "emission_strength": 1.4}
	)
	var s_rad: float = 0.62 if is_boss else 0.36
	for i: int in range(3):
		var ang: float = float(i) * TAU / 3.0
		MatLib.add_star_mesh(stun_grp, star_mat, Vector3(cos(ang) * s_rad, 0.0, sin(ang) * s_rad), 0.12 if is_boss else 0.085)
	root.add_child(stun_grp)

	# Status Rings: SlowRing (frost blue), AcidRing (toxic lime), VulnRing (crimson-magenta)
	var slow_ring: Node3D = MatLib.make_ground_ring(ring_r, 0.09, Color(0.32, 0.88, 1.0, 0.82), 1.0)
	slow_ring.name = "SlowRing"
	slow_ring.visible = false
	root.add_child(slow_ring)

	var acid_ring: Node3D = MatLib.make_ground_ring(ring_r * 1.12, 0.09, Color(0.54, 0.98, 0.22, 0.82), 1.05)
	acid_ring.name = "AcidRing"
	acid_ring.position.y = 0.02
	acid_ring.visible = false
	root.add_child(acid_ring)

	var vuln_ring: Node3D = MatLib.make_ground_ring(ring_r * 1.24, 0.10, Color(1.0, 0.24, 0.56, 0.86), 1.25)
	vuln_ring.name = "VulnRing"
	vuln_ring.position.y = 0.03
	vuln_ring.visible = false
	root.add_child(vuln_ring)

	# Co-op Boss Shield Dome (for ALL bosses!)
	if is_boss:
		var dome_grp: Node3D = _build_coop_shield_dome(dome_r, dome_col, hp_y)
		dome_grp.name = "CoopShieldDome"
		dome_grp.visible = false
		root.add_child(dome_grp)
		root.set_meta("shield_bar", dome_grp.get_node("ShieldBar"))
		root.set_meta("shield_tag", dome_grp.get_node("ShieldTag"))

	return root


static func animate_enemy(node: Node3D, e: Dictionary, dt: float, t: float) -> void:
	if node == null:
		return
	var body_grp: Node3D = node.get_node_or_null("BodyGroup") as Node3D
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
		var claw_l: Node3D = body_grp.get_node_or_null("ClawL") as Node3D
		var claw_r: Node3D = body_grp.get_node_or_null("ClawR") as Node3D
		var snap: float = sin(t * 5.2 + seed_off) * 0.28 * anim_spd
		if claw_l != null:
			claw_l.rotation.y = snap
			claw_l.rotation.x = absf(snap) * 0.45
		if claw_r != null:
			claw_r.rotation.y = -snap
			claw_r.rotation.x = absf(snap) * 0.45
	elif kind == "boss_paladin":
		var wing_l: Node3D = body_grp.get_node_or_null("WingL") as Node3D
		var wing_r: Node3D = body_grp.get_node_or_null("WingR") as Node3D
		var flap: float = sin(t * 4.2 + seed_off) * 0.34
		if wing_l != null:
			wing_l.rotation.y = 0.22 + flap
		if wing_r != null:
			wing_r.rotation.y = -0.22 - flap
		var halo: Node3D = body_grp.get_node_or_null("Halo") as Node3D
		if halo != null:
			halo.rotation.z = t * 1.4

	# HP Bar
	var hp_bar: Node3D = node.get_node_or_null("HpBar") as Node3D
	if hp_bar != null:
		hp_bar.rotation.y = -node.rotation.y
		var hp: float = float(e.get("hp", 100.0))
		var max_hp: float = maxf(float(e.get("max_hp", 100.0)), 1.0)
		var r: float = clampf(hp / max_hp, 0.0, 1.0)
		var hp_col: Color = (
			Color(0.42, 0.94, 0.50)
			if r > 0.55
			else (Color(1.0, 0.76, 0.22) if r > 0.25 else Color(0.98, 0.24, 0.24))
		)
		MatLib.update_bar(hp_bar, r, hp_col)

	# Stun stars + status rings
	var stun_grp: Node3D = node.get_node_or_null("StunGroup") as Node3D
	if stun_grp != null:
		stun_grp.visible = is_stunned
		if is_stunned:
			stun_grp.rotation.y = t * 5.2
			var base_y: float = float(stun_grp.get_meta("base_y", stun_grp.position.y))
			stun_grp.position.y = base_y + sin(t * 7.5) * 0.06

	var slow_ring: Node3D = node.get_node_or_null("SlowRing") as Node3D
	if slow_ring != null:
		slow_ring.visible = is_slowed
		if is_slowed:
			slow_ring.rotation.y = t * 1.6

	var acid_ring: Node3D = node.get_node_or_null("AcidRing") as Node3D
	if acid_ring != null:
		acid_ring.visible = is_acid
		if is_acid:
			var ap: float = 0.95 + sin(t * 8.0) * 0.07
			acid_ring.scale = Vector3(ap, 1.0, ap)

	var vuln_ring: Node3D = node.get_node_or_null("VulnRing") as Node3D
	if vuln_ring != null:
		vuln_ring.visible = is_vuln
		if is_vuln:
			var vp: float = 0.92 + sin(t * 11.0) * 0.10
			vuln_ring.scale = Vector3(vp, 1.0, vp)

	# Boss Co-op Shield Dome
	var dome: Node3D = node.get_node_or_null("CoopShieldDome") as Node3D
	if dome != null:
		var shield: float = float(e.get("shield", e.get("coop_shield", 0.0)))
		var shield_max: float = maxf(float(e.get("shield_max", e.get("max_shield", 100.0))), 1.0)
		var active: bool = shield > 0.01 or bool(e.get("shield_active", false))
		dome.visible = active
		if active:
			var ring_a: Node3D = dome.get_node_or_null("ShieldRingA") as Node3D
			var ring_b: Node3D = dome.get_node_or_null("ShieldRingB") as Node3D
			if ring_a != null:
				ring_a.rotation.y = t * 1.8
				ring_a.rotation.x = 0.42 + sin(t * 1.4) * 0.18
			if ring_b != null:
				ring_b.rotation.y = -t * 2.2
				ring_b.rotation.z = -0.28 + cos(t * 1.6) * 0.22
			var sbar: Node3D = dome.get_node_or_null("ShieldBar") as Node3D
			if sbar != null:
				sbar.rotation.y = -node.rotation.y
				var sr: float = clampf(shield / shield_max, 0.0, 1.0) if shield > 0.0 else 1.0
				MatLib.update_bar(sbar, sr, Color(0.32, 0.94, 1.0))
			var stag: Label3D = dome.get_node_or_null("ShieldTag") as Label3D
			if stag != null and e.has("shield_text"):
				stag.text = str(e["shield_text"])


# === INTERNAL HELPERS ===

static func _is_boss_kind(kind: String) -> bool:
	return kind == "boss" or kind == "boss_frost" or kind == "boss_paladin" or kind.begins_with("boss")


static func _build_coop_shield_dome(radius: float, col: Color, hp_y: float) -> Node3D:
	var g: Node3D = Node3D.new()
	var dome_mat: StandardMaterial3D = MatLib.make_alpha_mat(col, Color(col.r, col.g, col.b), 0.75, true, true)
	dome_mat.render_priority = 4
	var ring_a_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.38, 0.95, 1.0, 0.88), Color(0.35, 0.94, 1.0), 1.45, true, true)
	var ring_b_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.86, 0.28, 0.88), Color(1.0, 0.82, 0.24), 1.45, true, true)

	MatLib.add_mesh(g, MatLib.sphere(radius, radius * 2.0, 16, 24), dome_mat, Vector3(0.0, radius * 0.62, 0.0), Vector3.ZERO, Vector3.ONE, false)
	var ring_a: MeshInstance3D = MatLib.add_mesh(g, MatLib.torus(radius * 0.96, radius * 1.05, 28, 8), ring_a_mat, Vector3(0.0, radius * 0.62, 0.0), Vector3(0.42, 0.0, 0.24), Vector3.ONE, false)
	ring_a.name = "ShieldRingA"
	var ring_b: MeshInstance3D = MatLib.add_mesh(g, MatLib.torus(radius * 0.94, radius * 1.03, 28, 8), ring_b_mat, Vector3(0.0, radius * 0.62, 0.0), Vector3(-0.48, 0.3, -0.28), Vector3.ONE, false)
	ring_b.name = "ShieldRingB"

	var shield_bar: Node3D = MatLib.make_3d_bar(2.45, 0.16, Color(0.32, 0.92, 1.0))
	shield_bar.name = "ShieldBar"
	shield_bar.position = Vector3(0.0, hp_y + 0.30, 0.0)
	g.add_child(shield_bar)

	var shield_tag: Label3D = MatLib.make_label3d("🛡️ 双人破盾! 敲双钟/合体弹!", Color(1.0, 0.94, 0.42), Color(0.14, 0.08, 0.20), 0.0092)
	shield_tag.name = "ShieldTag"
	shield_tag.position = Vector3(0.0, hp_y + 0.68, 0.0)
	g.add_child(shield_tag)
	return g


# === ENEMY MODEL BUILDERS ===

static func _build_enemy_grunt(body_grp: Node3D) -> void:
	var skin: ShaderMaterial = MatLib.make_toon_mat(Color(0.38, 0.72, 0.28), {"outline": true})
	var tunic: ShaderMaterial = MatLib.make_toon_mat(Color(0.54, 0.34, 0.18), {"outline": true})
	var wood: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.26, 0.12), {"outline": true, "outline_width": 0.016})
	var iron: ShaderMaterial = MatLib.make_toon_mat(Color(0.44, 0.48, 0.56), {"outline": true, "outline_width": 0.015})
	var eye: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.86, 0.22),
		{"emission": Color(1.0, 0.76, 0.12), "emission_strength": 0.55}
	)
	var red: ShaderMaterial = MatLib.make_toon_mat(Color(0.86, 0.20, 0.22), {"outline": true, "outline_width": 0.015})

	MatLib.add_mesh(body_grp, MatLib.sphere(0.26, 0.48, 10, 14), tunic, Vector3(0.0, 0.42, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.24, 0.44, 12, 16), skin, Vector3(0.0, 0.84, 0.02))
	# Pointy goblin ears
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.012, 0.075, 0.26, 8), skin, Vector3(side * 0.28, 0.88, 0.0), Vector3(0.0, 0.0, -side * 1.25))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.050, -1.0, 8, 10), eye, Vector3(side * 0.10, 0.87, 0.22), Vector3.ZERO, Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.cap(0.070, 0.22, 8), skin, Vector3(side * 0.14, 0.14, 0.0))
	# Red headband + spiked club
	MatLib.add_mesh(body_grp, MatLib.torus(0.20, 0.25, 16, 8), red, Vector3(0.0, 0.96, 0.02))
	MatLib.add_mesh(body_grp, MatLib.cap(0.068, 0.24, 8), skin, Vector3(-0.30, 0.52, 0.08), Vector3(-0.35, 0.0, 0.2))
	MatLib.add_mesh(body_grp, MatLib.cap(0.068, 0.24, 8), skin, Vector3(0.30, 0.56, 0.14), Vector3(-0.65, 0.0, -0.2))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.095, 0.042, 0.48, 10), wood, Vector3(0.36, 0.72, 0.28), Vector3(0.35, 0.0, -0.15))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.045, -1.0, 6, 8), iron, Vector3(0.36, 0.88, 0.39))


static func _build_enemy_knight(body_grp: Node3D) -> void:
	var steel: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 0.60, 0.68), {"outline": true, "rim_strength": 0.48})
	var dark_steel: ShaderMaterial = MatLib.make_toon_mat(Color(0.28, 0.30, 0.38), {"outline": true, "outline_width": 0.016})
	var blue: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.40, 0.82), {"outline": true})
	var plume: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.18, 0.24), {"outline": true, "outline_width": 0.016})
	var gold: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.80, 0.24), {"outline": true, "outline_width": 0.014})

	# Armored torso + blue tabard + armored legs
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.56, 0.56, 0.44)), steel, Vector3(0.0, 0.58, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.34, 0.52, 0.48)), blue, Vector3(0.0, 0.52, 0.01))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.11, 0.12, 0.34, 10), dark_steel, Vector3(side * 0.16, 0.17, 0.0))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.15, -1.0, 8, 12), steel, Vector3(side * 0.36, 0.76, 0.0))
	# Tin-can bucket helmet + visor slit + crimson plume
	MatLib.add_mesh(body_grp, MatLib.cyl(0.25, 0.27, 0.44, 14), steel, Vector3(0.0, 1.06, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.34, 0.08, 0.08)), dark_steel, Vector3(0.0, 1.08, 0.24), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.sphere(0.16, 0.26, 10, 12), plume, Vector3(0.0, 1.38, -0.04), Vector3(-0.3, 0.0, 0.0), Vector3(0.65, 1.1, 1.35))
	# Tower shield on left + broad sword on right
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.12, 0.76, 0.54)), steel, Vector3(-0.46, 0.58, 0.22), Vector3(0.0, 0.35, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 0.56, 0.36)), blue, Vector3(-0.47, 0.58, 0.23), Vector3(0.0, 0.35, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.09, 0.68, 0.16)), steel, Vector3(0.46, 0.86, 0.24), Vector3(0.35, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.07, 0.09)), gold, Vector3(0.46, 0.54, 0.14))


static func _build_enemy_arson(body_grp: Node3D) -> void:
	var soot: ShaderMaterial = MatLib.make_toon_mat(Color(0.30, 0.18, 0.24), {"outline": true})
	var crimson: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.22, 0.18), {"outline": true})
	var brass: ShaderMaterial = MatLib.make_toon_mat(Color(0.88, 0.64, 0.22), {"outline": true, "outline_width": 0.016})
	var goggle: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.66, 0.14),
		{"emission": Color(1.0, 0.58, 0.10), "emission_strength": 0.95}
	)
	var flame: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.54, 0.10),
		{"emission": Color(1.0, 0.44, 0.06), "emission_strength": 1.55}
	)

	MatLib.add_mesh(body_grp, MatLib.sphere(0.28, 0.52, 10, 14), crimson, Vector3(0.0, 0.44, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.24, 0.44, 12, 16), soot, Vector3(0.0, 0.88, 0.02))
	# Glowing orange fire goggles
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.078, 0.078, 0.07, 12), brass, Vector3(side * 0.10, 0.90, 0.22), Vector3(PI * 0.5, 0.0, 0.0))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.058, 0.058, 0.08, 12), goggle, Vector3(side * 0.10, 0.90, 0.23), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.cap(0.070, 0.22, 8), soot, Vector3(side * 0.14, 0.14, 0.0))
	# Blazing brass fuel tank on back
	MatLib.add_mesh(body_grp, MatLib.cyl(0.17, 0.17, 0.52, 12), brass, Vector3(0.0, 0.62, -0.32))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.02, 0.12, 0.30, 8), flame, Vector3(0.0, 0.98, -0.32), Vector3.ZERO, Vector3.ONE, false)
	# Held flaming torch
	MatLib.add_mesh(body_grp, MatLib.cyl(0.042, 0.032, 0.48, 8), brass, Vector3(0.36, 0.72, 0.24), Vector3(0.25, 0.0, -0.15))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.14, 0.24, 8, 10), flame, Vector3(0.40, 1.00, 0.32), Vector3.ZERO, Vector3.ONE, false)


static func _build_enemy_poacher(body_grp: Node3D) -> void:
	var cloak: ShaderMaterial = MatLib.make_toon_mat(Color(0.32, 0.22, 0.46), {"outline": true})
	var skin: ShaderMaterial = MatLib.make_toon_mat(Color(0.88, 0.72, 0.58), {"outline": true, "outline_width": 0.016})
	var mask: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.10, 0.18))
	var sack: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.60, 0.38), {"outline": true, "outline_width": 0.016})
	var wood: ShaderMaterial = MatLib.make_toon_mat(Color(0.52, 0.30, 0.14), {"outline": true, "outline_width": 0.015})
	var net_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.92, 0.94, 0.98, 0.58), Color.BLACK, 0.0, false, true)

	MatLib.add_mesh(body_grp, MatLib.cyl(0.24, 0.36, 0.62, 12), cloak, Vector3(0.0, 0.42, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.22, 0.42, 12, 14), skin, Vector3(0.0, 0.92, 0.02))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.34, 0.10, 0.12)), mask, Vector3(0.0, 0.94, 0.18), Vector3.ZERO, Vector3.ONE, false)
	# Wide bandit hat
	MatLib.add_mesh(body_grp, MatLib.cyl(0.38, 0.40, 0.045, 16), cloak, Vector3(0.0, 1.12, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.18, 0.23, 0.22, 14), cloak, Vector3(0.0, 1.24, 0.0))
	# Canvas critter-sack on back
	MatLib.add_mesh(body_grp, MatLib.sphere(0.24, 0.42, 10, 12), sack, Vector3(0.0, 0.56, -0.34))
	# Long capture net pole in right hand
	MatLib.add_mesh(body_grp, MatLib.cyl(0.032, 0.032, 1.15, 8), wood, Vector3(0.40, 0.76, 0.28), Vector3(0.42, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.22, 0.27, 16, 8), wood, Vector3(0.40, 1.24, 0.60), Vector3(0.42, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.22, 0.08, 0.36, 12), net_mat, Vector3(0.40, 1.06, 0.56), Vector3(0.42, 0.0, 0.0), Vector3.ONE, false)


static func _build_enemy_balloon(root: Node3D, body_grp: Node3D) -> void:
	var red: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.22, 0.22), {"outline": true})
	var cream: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.93, 0.80), {"outline": true, "outline_width": 0.016})
	var wicker: ShaderMaterial = MatLib.make_toon_mat(Color(0.68, 0.46, 0.22), {"outline": true, "outline_width": 0.016})
	var rope: ShaderMaterial = MatLib.make_toon_mat(Color(0.48, 0.32, 0.16))
	var goblin: ShaderMaterial = MatLib.make_toon_mat(Color(0.38, 0.74, 0.28), {"outline": true, "outline_width": 0.015})
	var shadow_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.10, 0.06, 0.16, 0.38), Color.BLACK, 0.0, true, false)

	# Ground footprint shadow disc so airborne position is unmistakable
	MatLib.add_mesh(root, MatLib.cyl(0.52, 0.52, 0.02, 16), shadow_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# Big striped balloon canopy (centered around local y=+0.55 -> world y=2.55)
	MatLib.add_mesh(body_grp, MatLib.sphere(0.56, 1.06, 14, 20), red, Vector3(0.0, 0.58, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.46, 0.59, 20, 8), cream, Vector3(0.0, 0.58, 0.0), Vector3.ZERO, Vector3(1.0, 0.72, 1.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.24, 0.18, 0.18, 12), cream, Vector3(0.0, 0.04, 0.0))
	# Ropes + wicker bomber basket + goblin rider
	var offsets: Array[float] = [-0.18, 0.18]
	for sx: float in offsets:
		for sz: float in offsets:
			MatLib.add_mesh(body_grp, MatLib.cyl(0.016, 0.016, 0.42, 6), rope, Vector3(sx, -0.22, sz))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.46, 0.32, 0.46)), wicker, Vector3(0.0, -0.52, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.18, 0.34, 10, 12), goblin, Vector3(0.0, -0.26, 0.04))


static func _build_enemy_boar(body_grp: Node3D) -> void:
	var hide: ShaderMaterial = MatLib.make_toon_mat(Color(0.52, 0.28, 0.18), {"outline": true})
	var dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.14, 0.12), {"outline": true, "outline_width": 0.016})
	var tusk: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.94, 0.80), {"outline": true, "outline_width": 0.016})
	var iron: ShaderMaterial = MatLib.make_toon_mat(Color(0.50, 0.54, 0.62), {"outline": true, "outline_width": 0.016})
	var eye: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.26, 0.18),
		{"emission": Color(1.0, 0.22, 0.14), "emission_strength": 0.95}
	)

	# Wide muscular barrel boar body + mohawk ridge + armored pauldrons
	MatLib.add_mesh(body_grp, MatLib.sphere(0.46, 0.78, 12, 16), hide, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, Vector3(1.06, 0.92, 1.38))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 0.22, 0.84)), dark, Vector3(0.0, 0.82, -0.02))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.18, 0.22, 0.20, 12), dark, Vector3(0.0, 0.42, 0.64), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.08, 0.11, 12, 6), iron, Vector3(0.0, 0.34, 0.74), Vector3(0.3, 0.0, 0.0))
	# Huge curved ivory tusks + angry glowing red eyes
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.018, 0.082, 0.42, 10), tusk, Vector3(side * 0.22, 0.44, 0.68), Vector3(0.75, 0.0, -side * 0.32))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.058, -1.0, 8, 10), eye, Vector3(side * 0.20, 0.58, 0.50), Vector3.ZERO, Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.sphere(0.20, 0.24, 8, 12), iron, Vector3(side * 0.44, 0.54, 0.22))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.09, 0.10, 0.30, 8), dark, Vector3(side * 0.28, 0.15, 0.32))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.09, 0.10, 0.30, 8), dark, Vector3(side * 0.28, 0.15, -0.34))


# === CO-OP BOSS MODEL BUILDERS ===

static func _build_enemy_boss_crab(body_grp: Node3D) -> void:
	var shell: ShaderMaterial = MatLib.make_toon_mat(Color(0.90, 0.16, 0.16), {"outline": true, "outline_width": 0.028})
	var dark_red: ShaderMaterial = MatLib.make_toon_mat(Color(0.64, 0.10, 0.14), {"outline": true, "outline_width": 0.022})
	var gold: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.80, 0.22), {"outline": true, "outline_width": 0.020})
	var cream: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.90, 0.72), {"outline": true, "outline_width": 0.018})
	var dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.08, 0.14))

	# Giant scarlet crab carapace + belly + dorsal spikes
	MatLib.add_mesh(body_grp, MatLib.sphere(1.02, 1.32, 14, 22), shell, Vector3(0.0, 0.92, 0.0), Vector3.ZERO, Vector3(1.24, 0.86, 1.04))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.84, 0.72, 12, 18), cream, Vector3(0.0, 0.66, 0.24), Vector3.ZERO, Vector3(1.10, 0.78, 0.88))
	for i: int in range(5):
		var x_s: float = (float(i) - 2.0) * 0.42
		MatLib.add_mesh(body_grp, MatLib.cyl(0.02, 0.14, 0.36, 8), gold, Vector3(x_s, 1.54 - absf(x_s) * 0.18, -0.10))
	# Grumpy stalk eyes
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.07, 0.08, 0.42, 10), shell, Vector3(side * 0.36, 1.54, 0.54), Vector3(0.22, 0.0, -side * 0.14))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.16, -1.0, 10, 12), gold, Vector3(side * 0.39, 1.76, 0.62))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.08, -1.0, 8, 10), dark, Vector3(side * 0.39, 1.76, 0.76), Vector3.ZERO, Vector3.ONE, false)
	# 6 chunky articulated crab legs
	for side: float in sides:
		for k: int in range(3):
			var z_leg: float = (float(k) - 1.0) * 0.46
			MatLib.add_mesh(body_grp, MatLib.cap(0.12, 0.72, 10), dark_red, Vector3(side * 1.18, 0.42, z_leg), Vector3(0.0, 0.0, side * 0.62))
	# Twin COLOSSAL scissor pincers (ClawL, ClawR for snappy animation!)
	var claw_pairs: Array[Array] = [["ClawL", -1.0], ["ClawR", 1.0]]
	for pair: Array in claw_pairs:
		var claw: Node3D = Node3D.new()
		claw.name = String(pair[0])
		var side: float = float(pair[1])
		claw.position = Vector3(side * 1.08, 0.92, 0.56)
		MatLib.add_mesh(claw, MatLib.cap(0.18, 0.56, 10), dark_red, Vector3(side * 0.14, 0.0, 0.24), Vector3(PI * 0.5, -side * 0.35, 0.0))
		MatLib.add_mesh(claw, MatLib.sphere(0.42, 0.58, 12, 16), shell, Vector3(side * 0.24, 0.06, 0.68), Vector3.ZERO, Vector3(0.95, 0.85, 1.28))
		MatLib.add_mesh(claw, MatLib.cyl(0.04, 0.18, 0.54, 8), gold, Vector3(side * 0.08, 0.14, 1.12), Vector3(PI * 0.46, side * 0.22, 0.0))
		MatLib.add_mesh(claw, MatLib.cyl(0.04, 0.16, 0.48, 8), gold, Vector3(side * 0.34, -0.06, 1.08), Vector3(PI * 0.54, -side * 0.22, 0.0))
		body_grp.add_child(claw)


static func _build_enemy_boss_frost(body_grp: Node3D) -> void:
	var fur: ShaderMaterial = MatLib.make_toon_mat(Color(0.88, 0.95, 1.0), {"outline": true, "outline_width": 0.028})
	var skin: ShaderMaterial = MatLib.make_toon_mat(Color(0.36, 0.60, 0.82), {"outline": true, "outline_width": 0.022})
	var ice: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.45, 0.92, 1.0, 0.82), Color(0.35, 0.88, 1.0), 0.72, false, false)
	var horn: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.34, 0.52), {"outline": true, "outline_width": 0.020})
	var eye: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.38, 0.96, 1.0),
		{"emission": Color(0.32, 0.94, 1.0), "emission_strength": 1.6}
	)
	var wood: ShaderMaterial = MatLib.make_toon_mat(Color(0.44, 0.32, 0.26), {"outline": true, "outline_width": 0.022})
	var rune: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.36, 0.94, 1.0),
		{"emission": Color(0.28, 0.92, 1.0), "emission_strength": 1.55}
	)

	# Colossal broad-shouldered frost yeti torso & limbs
	MatLib.add_mesh(body_grp, MatLib.sphere(0.96, 1.65, 14, 20), fur, Vector3(0.0, 1.24, 0.0), Vector3.ZERO, Vector3(1.16, 1.0, 0.98))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.62, 0.96, 12, 16), skin, Vector3(0.0, 1.18, 0.42), Vector3.ZERO, Vector3(1.0, 0.95, 0.65))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cap(0.28, 0.84, 12), fur, Vector3(side * 0.48, 0.42, 0.0))
		MatLib.add_mesh(body_grp, MatLib.cap(0.28, 1.18, 12), fur, Vector3(side * 1.08, 1.24, 0.14), Vector3(-0.28, 0.0, -side * 0.24))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.30, -1.0, 10, 12), skin, Vector3(side * 1.18, 0.72, 0.34))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.02, 0.22, 0.68, 6), ice, Vector3(side * 0.92, 1.98, -0.04), Vector3(-0.15, 0.0, -side * 0.42), Vector3.ONE, false)
	# Fierce yeti head + thick curving horns + glowing cyan eyes
	MatLib.add_mesh(body_grp, MatLib.sphere(0.54, 0.92, 12, 18), fur, Vector3(0.0, 2.08, 0.18))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.38, 0.56, 10, 14), skin, Vector3(0.0, 2.02, 0.44))
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.03, 0.14, 0.56, 10), horn, Vector3(side * 0.42, 2.44, 0.12), Vector3(-0.2, 0.0, -side * 0.65))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.095, -1.0, 8, 10), eye, Vector3(side * 0.18, 2.10, 0.72), Vector3.ZERO, Vector3.ONE, false)
	# Enormous Frost Rune Keg hoisted on right shoulder!
	var keg: Node3D = Node3D.new()
	keg.name = "RuneKeg"
	keg.position = Vector3(1.12, 2.12, 0.06)
	keg.rotation = Vector3(0.24, 0.0, -0.45)
	MatLib.add_mesh(keg, MatLib.cyl(0.42, 0.42, 0.92, 14), wood)
	MatLib.add_mesh(keg, MatLib.torus(0.39, 0.47, 18, 8), rune, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(keg, MatLib.torus(0.39, 0.47, 18, 8), rune, Vector3(0.0, -0.24, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(keg, MatLib.octa(0.22), ice, Vector3(0.0, 0.54, 0.0), Vector3.ZERO, Vector3.ONE, false)
	body_grp.add_child(keg)


static func _build_enemy_boss_paladin(body_grp: Node3D) -> void:
	var gold: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.80, 0.22), {"outline": true, "outline_width": 0.028, "rim_strength": 0.62})
	var ivory: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.96, 0.90), {"outline": true, "outline_width": 0.022})
	var crimson: ShaderMaterial = MatLib.make_toon_mat(Color(0.90, 0.16, 0.24), {"outline": true, "outline_width": 0.020})
	var radiant: ShaderMaterial = MatLib.make_toon_mat(
		Color(1.0, 0.94, 0.46),
		{"emission": Color(1.0, 0.86, 0.28), "emission_strength": 1.45}
	)
	var dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.12, 0.22))

	# Towering radiant celestial knight armor + ivory cloak
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.10, 1.18, 0.78)), gold, Vector3(0.0, 1.32, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.68, 1.12, 0.84)), ivory, Vector3(0.0, 1.24, 0.02))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.96, 1.38, 0.14)), crimson, Vector3(0.0, 1.08, -0.48), Vector3(0.14, 0.0, 0.0))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.22, 0.24, 0.74, 12), gold, Vector3(side * 0.32, 0.37, 0.0))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.34, -1.0, 10, 14), gold, Vector3(side * 0.76, 1.76, 0.0))
	# Great paladin helm + crimson plume + floating celestial halo
	MatLib.add_mesh(body_grp, MatLib.cyl(0.42, 0.46, 0.74, 16), gold, Vector3(0.0, 2.26, 0.02))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.56, 0.14, 0.12)), dark, Vector3(0.0, 2.28, 0.42), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.42, 0.07, 0.14)), radiant, Vector3(0.0, 2.28, 0.44), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.sphere(0.26, 0.46, 10, 12), crimson, Vector3(0.0, 2.78, -0.06), Vector3(-0.32, 0.0, 0.0), Vector3(0.62, 1.1, 1.45))
	var halo: MeshInstance3D = MatLib.add_mesh(body_grp, MatLib.torus(0.52, 0.62, 24, 8), radiant, Vector3(0.0, 2.52, -0.36), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	halo.name = "Halo"

	# Grand sweeping golden-light feathered wings (WingL, WingR)
	var wing_pairs: Array[Array] = [["WingL", -1.0], ["WingR", 1.0]]
	for pair: Array in wing_pairs:
		var wing: Node3D = Node3D.new()
		wing.name = String(pair[0])
		var side: float = float(pair[1])
		wing.position = Vector3(side * 0.56, 1.66, -0.38)
		MatLib.add_mesh(wing, MatLib.box(Vector3(1.15, 0.32, 0.09)), radiant, Vector3(side * 0.58, 0.42, -0.10), Vector3(0.0, -side * 0.25, side * 0.38), Vector3.ONE, false)
		MatLib.add_mesh(wing, MatLib.box(Vector3(1.02, 0.26, 0.08)), ivory, Vector3(side * 0.50, 0.08, -0.12), Vector3(0.0, -side * 0.22, side * 0.18))
		MatLib.add_mesh(wing, MatLib.box(Vector3(0.84, 0.22, 0.08)), gold, Vector3(side * 0.42, -0.22, -0.12), Vector3(0.0, -side * 0.18, -side * 0.06))
		body_grp.add_child(wing)

	# Sunburst tower shield (left) + colossal radiant sun-greatsword (right)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.20, 1.48, 0.96)), gold, Vector3(-0.92, 1.24, 0.42), Vector3(0.0, 0.35, 0.0))
	MatLib.add_star_mesh(body_grp, radiant, Vector3(-1.04, 1.26, 0.46), 0.28)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.16, 1.75, 0.32)), radiant, Vector3(0.94, 1.88, 0.48), Vector3(0.32, 0.0, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.54, 0.14, 0.18)), gold, Vector3(0.94, 1.08, 0.22))
