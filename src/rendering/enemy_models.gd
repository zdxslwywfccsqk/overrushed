class_name EnemyModels
extends RefCounted
## Procedural 3D model builders and animation controllers for all 10 Living Stone
## Spirit Army (成精石头军团) enemies and bosses in OverRushed v3.0.
## Covers Mossy Pebble Imp, Basalt Shield Golem, Obsidian Ember Spirit, Magnet
## Stone Imp, Floating Amethyst Crystal Sprite, Spiky Charging Boulder, Treasure
## Gem Pebble, Mossy Granite Golem King, Frost Crystal Stone Golem, and Radiant
## Sun-Stone Idol, plus the Co-op Shield Dome and status rings.

const MatLib = preload("res://src/rendering/material_library.gd")
const EnemyCatalogRef = preload("res://src/data/enemy_catalog.gd")
const AssetLib = preload("res://src/rendering/asset_library.gd")


# === PUBLIC API ===

## Builds the complete 3D rig for a Living Stone Spirit enemy or boss of `kind`.
static func create_enemy_node(kind: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Enemy_%s" % kind
	root.set_meta("kind", kind)

	var body_grp: Node3D = Node3D.new()
	body_grp.name = "BodyGroup"
	root.add_child(body_grp)

	var is_boss: bool = _is_boss_kind(kind)
	var shadow_r: float = 0.56
	var hp_y: float = 1.68
	var stun_y: float = 1.46
	var ring_r: float = 0.62
	var bar_w: float = 1.15
	var dome_r: float = 1.98
	var dome_col: Color = Color(0.32, 0.90, 0.72, 0.30)

	var built_cc0: bool = _build_cc0_enemy(kind, body_grp)
	match kind:
		"grunt":
			if not built_cc0:
				_build_enemy_grunt(body_grp)
			shadow_r = 0.54
			hp_y = 1.56
			stun_y = 1.34
		"iron_shield":
			if not built_cc0:
				_build_enemy_iron_shield(body_grp)
			shadow_r = 0.60
			hp_y = 1.72
			stun_y = 1.48
			ring_r = 0.68
		"splitter":
			if not built_cc0:
				_build_enemy_splitter(body_grp)
			shadow_r = 0.68
			hp_y = 1.84
			stun_y = 1.56
			ring_r = 0.76
		"burrower":
			if not built_cc0:
				_build_enemy_burrower(body_grp)
			shadow_r = 0.56
			hp_y = 1.62
			stun_y = 1.38
			ring_r = 0.64
		"moss_priest":
			if not built_cc0:
				_build_enemy_moss_priest(body_grp)
			shadow_r = 0.58
			hp_y = 1.92
			stun_y = 1.66
			ring_r = 0.66
		"vine_seal":
			if not built_cc0:
				_build_enemy_vine_seal(body_grp)
			shadow_r = 0.58
			hp_y = 1.86
			stun_y = 1.60
			ring_r = 0.66
		"nest_summoner":
			if not built_cc0:
				_build_enemy_nest_summoner(body_grp)
			shadow_r = 0.66
			hp_y = 2.02
			stun_y = 1.74
			ring_r = 0.74
		"hypno_chime":
			if not built_cc0:
				_build_enemy_hypno_chime(body_grp)
			body_grp.position.y = 2.0
			shadow_r = 0.54
			hp_y = 3.46
			stun_y = 3.16
			ring_r = 0.68
		"bomber_stone":
			if not built_cc0:
				_build_enemy_bomber_stone(body_grp)
			shadow_r = 0.56
			hp_y = 1.72
			stun_y = 1.48
			ring_r = 0.64
		"frost_runner":
			if not built_cc0:
				_build_enemy_frost_runner(body_grp)
			shadow_r = 0.52
			hp_y = 1.52
			stun_y = 1.30
			ring_r = 0.60
		"frost_mage":
			if not built_cc0:
				_build_enemy_frost_mage(body_grp)
			shadow_r = 0.60
			hp_y = 1.98
			stun_y = 1.70
			ring_r = 0.68
		"jade_stealth":
			if not built_cc0:
				_build_enemy_jade_stealth(body_grp)
			shadow_r = 0.52
			hp_y = 1.70
			stun_y = 1.46
			ring_r = 0.62
		"gravity_golem":
			if not built_cc0:
				_build_enemy_gravity_golem(body_grp)
			shadow_r = 0.74
			hp_y = 2.18
			stun_y = 1.88
			ring_r = 0.82
		"coffin_golem":
			if not built_cc0:
				_build_enemy_coffin_golem(body_grp)
			shadow_r = 0.72
			hp_y = 2.28
			stun_y = 1.96
			ring_r = 0.80
		"emp_imp":
			if not built_cc0:
				_build_enemy_emp_imp(body_grp)
			body_grp.position.y = 2.0
			shadow_r = 0.56
			hp_y = 3.48
			stun_y = 3.18
			ring_r = 0.70
		"aegis_guard":
			if not built_cc0:
				_build_enemy_aegis_guard(body_grp)
			shadow_r = 0.68
			hp_y = 2.16
			stun_y = 1.86
			ring_r = 0.76
		"magma_driller":
			if not built_cc0:
				_build_enemy_magma_driller(body_grp)
			shadow_r = 0.78
			hp_y = 2.24
			stun_y = 1.94
			ring_r = 0.86
		"knight":
			if not built_cc0:
				_build_enemy_knight(body_grp)
			shadow_r = 0.66
			hp_y = 1.94
			stun_y = 1.68
			ring_r = 0.74
		"arson":
			if not built_cc0:
				_build_enemy_arson(body_grp)
			shadow_r = 0.56
			hp_y = 1.72
			stun_y = 1.48
			ring_r = 0.64
		"poacher":
			if not built_cc0:
				_build_enemy_poacher(body_grp)
			shadow_r = 0.56
			hp_y = 1.84
			stun_y = 1.58
			ring_r = 0.64
		"balloon":
			if not built_cc0:
				_build_enemy_balloon(root, body_grp)
			body_grp.position.y = 2.0
			shadow_r = 0.58
			hp_y = 3.55
			stun_y = 3.22
			ring_r = 0.72
		"boar":
			if not built_cc0:
				_build_enemy_boar(body_grp)
			shadow_r = 0.72
			hp_y = 1.62
			stun_y = 1.38
			ring_r = 0.80
		"gem_pebble":
			if not built_cc0:
				_build_enemy_gem_pebble(body_grp)
			shadow_r = 0.54
			hp_y = 1.56
			stun_y = 1.34
			ring_r = 0.64
		"boss":
			if not built_cc0:
				_build_enemy_boss_granite(body_grp)
			shadow_r = 1.40
			hp_y = 2.92
			stun_y = 2.60
			ring_r = 1.48
			bar_w = 2.40
			dome_r = 1.98
			dome_col = Color(0.34, 0.92, 0.68, 0.30)
		"boss_frost":
			if not built_cc0:
				_build_enemy_boss_frost(body_grp)
			shadow_r = 1.42
			hp_y = 3.24
			stun_y = 2.90
			ring_r = 1.52
			bar_w = 2.48
			dome_r = 2.08
			dome_col = Color(0.42, 0.92, 1.0, 0.32)
		"boss_paladin":
			if not built_cc0:
				_build_enemy_boss_paladin(body_grp)
			shadow_r = 1.46
			hp_y = 3.56
			stun_y = 3.18
			ring_r = 1.56
			bar_w = 2.58
			dome_r = 2.22
			dome_col = Color(1.0, 0.86, 0.30, 0.30)
		_:
			if not built_cc0:
				_build_enemy_grunt(body_grp)
			shadow_r = 0.54
			hp_y = 1.56
			stun_y = 1.34

	# Contact shadow stays grounded at y = 0.015 (including for flying balloon!)
	MatLib.add_contact_shadow(root, shadow_r)

	# HP Bar
	var hp_bar: Node3D = MatLib.make_3d_bar(bar_w, 0.16 if is_boss else 0.13, Color(0.95, 0.28, 0.28))
	hp_bar.name = "HpBar"
	hp_bar.position = Vector3(0.0, hp_y, 0.0)
	root.add_child(hp_bar)

	# Hardcore 3-Type Resistance Visual Badges (Phys=Silver, Elem=Cyan, Blast=Crimson)
	var edef: Dictionary = EnemyCatalogRef.ENEMIES.get(kind, {})
	var res_badges: Node3D = Node3D.new()
	res_badges.name = "ResBadges"
	res_badges.position = Vector3(0.0, hp_y - 0.18, 0.0)
	var badge_specs: Array = []
	if float(edef.get("phys_res", 0.0)) >= 0.70:
		badge_specs.append(["phys", Color(0.86, 0.90, 0.96), Color(0.70, 0.80, 0.95)])
	if float(edef.get("elem_res", 0.0)) >= 0.70:
		badge_specs.append(["elem", Color(0.28, 0.94, 1.0), Color(0.24, 0.88, 1.0)])
	if float(edef.get("blast_res", 0.0)) >= 0.70:
		badge_specs.append(["blast", Color(1.0, 0.34, 0.24), Color(1.0, 0.36, 0.16)])
	for bi: int in range(badge_specs.size()):
		var bsp: Array = badge_specs[bi]
		var bx: float = (float(bi) - float(badge_specs.size() - 1) * 0.5) * 0.28
		var bmat: ShaderMaterial = MatLib.make_toon_mat(
			bsp[1] as Color,
			{"emission": bsp[2] as Color, "emission_strength": 1.15}
		)
		var btype: String = String(bsp[0])
		if btype == "phys":
			MatLib.add_mesh(res_badges, MatLib.octa(0.095), bmat, Vector3(bx, 0.0, 0.0), Vector3.ZERO, Vector3(0.9, 1.15, 0.55), false)
		elif btype == "elem":
			MatLib.add_mesh(res_badges, MatLib.sphere(0.088, -1.0, 8, 10), bmat, Vector3(bx, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, false)
		else:
			MatLib.add_mesh(res_badges, MatLib.box(Vector3(0.16, 0.16, 0.12)), bmat, Vector3(bx, 0.0, 0.0), Vector3(0.0, 0.0, PI * 0.25), Vector3.ONE, false)
	if not badge_specs.is_empty():
		root.add_child(res_badges)
	else:
		res_badges.free()

	# Burrow Dirt Mound (visible only while underground)
	if bool(edef.get("can_burrow", false)):
		var mound: Node3D = Node3D.new()
		mound.name = "BurrowMound"
		mound.visible = false
		var dirt_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.32, 0.20), {"outline": true, "outline_width": 0.018})
		var crack_mat: ShaderMaterial = MatLib.make_toon_mat(
			Color(1.0, 0.46, 0.14) if kind == "magma_driller" else Color(0.76, 0.62, 0.40),
			{"emission": Color(1.0, 0.40, 0.10) if kind == "magma_driller" else Color(0.55, 0.42, 0.22), "emission_strength": 0.9}
		)
		var m_sc: float = 1.35 if kind == "magma_driller" else 0.95
		MatLib.add_mesh(mound, MatLib.cyl(0.26 * m_sc, 0.68 * m_sc, 0.36 * m_sc, 10), dirt_mat, Vector3(0.0, 0.18 * m_sc, 0.0))
		for pi: int in range(5):
			var pang: float = float(pi) * TAU / 5.0
			MatLib.add_mesh(mound, MatLib.sphere(0.14 * m_sc, -1.0, 6, 8), dirt_mat, Vector3(cos(pang) * 0.56 * m_sc, 0.11 * m_sc, sin(pang) * 0.56 * m_sc))
		MatLib.add_mesh(mound, MatLib.octa(0.18 * m_sc), crack_mat, Vector3(0.0, 0.38 * m_sc, 0.0), Vector3.ZERO, Vector3(1.0, 0.7, 1.0), false)
		root.add_child(mound)

	# Stealth Mist Ring (jade_stealth)
	if bool(edef.get("stealth", false)):
		var st_ring: Node3D = MatLib.make_ground_ring(ring_r * 1.15, 0.11, Color(0.28, 0.98, 0.76, 0.72), 1.3)
		st_ring.name = "StealthRing"
		st_ring.position.y = 0.04
		st_ring.visible = true
		root.add_child(st_ring)

	# Gravity Mud Field Aura (gravity_golem)
	if bool(edef.get("gravity_aura", false)):
		var grav_ring: Node3D = MatLib.make_ground_ring(5.5 / 1.18, 0.16, Color(0.68, 0.32, 1.0, 0.48), 1.25)
		grav_ring.name = "GravityField"
		grav_ring.position.y = 0.03
		root.add_child(grav_ring)

	# Aegis Shield Aura Field (aegis_guard)
	if bool(edef.get("aegis_aura", false)):
		var aegis_field: Node3D = MatLib.make_ground_ring(4.8 / 1.18, 0.14, Color(1.0, 0.88, 0.34, 0.52), 1.3)
		aegis_field.name = "AegisField"
		aegis_field.position.y = 0.03
		root.add_child(aegis_field)

	# Aegis Buffed Ring (shown on allies protected by aegis_guard)
	var aegis_ring: Node3D = MatLib.make_ground_ring(ring_r * 1.32, 0.09, Color(1.0, 0.90, 0.36, 0.84), 1.2)
	aegis_ring.name = "AegisRing"
	aegis_ring.position.y = 0.04
	aegis_ring.visible = false
	root.add_child(aegis_ring)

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
	var s_rad: float = 0.64 if is_boss else 0.36
	for i: int in range(3):
		var ang: float = float(i) * TAU / 3.0
		MatLib.add_star_mesh(
			stun_grp,
			star_mat,
			Vector3(cos(ang) * s_rad, 0.0, sin(ang) * s_rad),
			0.12 if is_boss else 0.085
		)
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

	# Co-op Boss Shield Dome (for ALL 3 bosses!)
	if is_boss:
		var dome_grp: Node3D = _build_coop_shield_dome(dome_r, dome_col, hp_y)
		dome_grp.name = "CoopShieldDome"
		dome_grp.visible = false
		root.add_child(dome_grp)
		root.set_meta("shield_bar", dome_grp.get_node("ShieldBar"))
		root.set_meta("shield_tag", dome_grp.get_node("ShieldTag"))

	return root


## Animates movement, hit squash, spirit-specific motion, status rings, and boss shield dome.
static func animate_enemy(node: Node3D, e: Dictionary, dt: float, t: float) -> void:
	if node == null:
		return
	var body_grp: Node3D = node.get_node_or_null("BodyGroup") as Node3D
	if body_grp == null:
		return

	var kind: String = str(e.get("kind", e.get("type", node.get_meta("kind", "grunt"))))
	var id_val: Variant = e.get("id", 0)
	var seed_off: float = (
		float(id_val) * 0.93
		if (id_val is int or id_val is float)
		else float(absi(hash(str(id_val))) % 360) * 0.17
	)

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
	var walk_rate: float = 7.8
	if kind == "boar":
		walk_rate = 9.8
	elif kind == "gem_pebble":
		walk_rate = 9.2
	elif _is_boss_kind(kind):
		walk_rate = 4.6
	var walk_t: float = t * walk_rate * anim_spd + seed_off

	var is_flying: bool = (kind == "balloon" or kind == "hypno_chime" or kind == "emp_imp")
	var is_burrowed: bool = bool(e.get("burrowed", false))
	var is_stealthed: bool = bool(e.get("stealthed", false))
	var is_aegis_buffed: bool = bool(e.get("aegis_buffed", false))

	if is_burrowed:
		body_grp.visible = false
	else:
		body_grp.visible = true
		if is_flying:
			body_grp.position.y = 2.0 + sin(t * 2.8 + seed_off) * 0.22
			body_grp.rotation.z = sin(t * 2.0 + seed_off) * 0.08
			body_grp.rotation.x = cos(t * 1.7 + seed_off) * 0.05
		elif kind == "gem_pebble":
			body_grp.position.y = absf(sin(walk_t)) * 0.16 * anim_spd
			body_grp.rotation.z = sin(walk_t) * 0.13 * anim_spd
		else:
			var hop_amp: float = 0.14 if (kind == "boar" or kind == "frost_runner" or kind == "bomber_stone") else (0.08 if _is_boss_kind(kind) else 0.10)
			var sway_amp: float = 0.055 if _is_boss_kind(kind) else 0.10
			body_grp.position.y = absf(sin(walk_t)) * hop_amp * anim_spd
			body_grp.rotation.z = sin(walk_t) * sway_amp * anim_spd

	# Hit squash feedback + stealth mist shimmer
	var h_sq: float = hit_t * 0.18
	var st_mult: float = (0.76 + sin(t * 7.0 + seed_off) * 0.06) if is_stealthed else 1.0
	body_grp.scale = Vector3((1.0 + h_sq) * st_mult, (1.0 - h_sq * 0.85) * st_mult, (1.0 + h_sq) * st_mult)

	# Burrow Mound rumble
	var mound: Node3D = node.get_node_or_null("BurrowMound") as Node3D
	if mound != null:
		mound.visible = is_burrowed
		if is_burrowed:
			mound.rotation.y = t * 5.2 + seed_off
			var mp_s: float = 1.0 + sin(t * 14.0 + seed_off) * 0.10
			mound.scale = Vector3(mp_s, 1.0 + cos(t * 14.0) * 0.14, mp_s)

	var st_ring: Node3D = node.get_node_or_null("StealthRing") as Node3D
	if st_ring != null:
		st_ring.visible = is_stealthed
		if is_stealthed:
			st_ring.rotation.y = -t * 2.8

	var aegis_ring: Node3D = node.get_node_or_null("AegisRing") as Node3D
	if aegis_ring != null:
		aegis_ring.visible = is_aegis_buffed
		if is_aegis_buffed:
			aegis_ring.rotation.y = t * 2.0

	var grav_field: Node3D = node.get_node_or_null("GravityField") as Node3D
	if grav_field != null:
		grav_field.rotation.y = -t * 1.4

	var aegis_field: Node3D = node.get_node_or_null("AegisField") as Node3D
	if aegis_field != null:
		aegis_field.rotation.y = t * 1.2

	var res_badges: Node3D = node.get_node_or_null("ResBadges") as Node3D
	if res_badges != null:
		res_badges.rotation.y = -node.rotation.y
		res_badges.visible = not is_burrowed

	# Spirit & Boss special animations
	if kind == "balloon":
		var shard_orbit: Node3D = body_grp.get_node_or_null("ShardOrbit") as Node3D
		if shard_orbit != null:
			shard_orbit.rotation.y = t * (2.2 if not is_stunned else 0.45) + seed_off
			shard_orbit.rotation.x = sin(t * 1.5 + seed_off) * 0.16
			for idx: int in range(shard_orbit.get_child_count()):
				var shard: Node3D = shard_orbit.get_child(idx) as Node3D
				if shard != null:
					var base_sy: float = float(shard.get_meta("base_y", 0.0))
					shard.position.y = base_sy + sin(t * 3.8 + seed_off + float(idx) * 1.57) * 0.10
					shard.rotation.z = sin(t * 2.9 + float(idx) * 1.4) * 0.22
		var crystal_core: Node3D = body_grp.get_node_or_null("CrystalCore") as Node3D
		if crystal_core != null:
			var cp: float = 1.0 + sin(t * 4.4 + seed_off) * 0.045
			crystal_core.scale = Vector3(cp, 1.0 + sin(t * 4.4 + seed_off + 1.1) * 0.055, cp)
	elif kind == "gem_pebble":
		var sparkles: Node3D = body_grp.get_node_or_null("GemSparkles") as Node3D
		if sparkles != null:
			sparkles.rotation.y = t * 3.4 + seed_off
			sparkles.position.y = 0.72 + sin(t * 5.2 + seed_off) * 0.07
			for idx: int in range(sparkles.get_child_count()):
				var sp_star: Node3D = sparkles.get_child(idx) as Node3D
				if sp_star != null:
					var tw: float = 0.72 + 0.45 * absf(sin(t * 6.5 + seed_off + float(idx) * 2.1))
					sp_star.scale = Vector3(tw, tw, tw)
		var gem_cluster: Node3D = body_grp.get_node_or_null("GemCluster") as Node3D
		if gem_cluster != null:
			var gp: float = 1.0 + sin(t * 6.0 + seed_off) * 0.04
			gem_cluster.scale = Vector3(gp, gp, gp)
	elif kind == "arson":
		var ember_crown: Node3D = body_grp.get_node_or_null("EmberCrown") as Node3D
		if ember_crown != null:
			var flk: float = 1.0 + sin(t * 11.0 + seed_off) * 0.12
			ember_crown.scale = Vector3(1.0, flk, 1.0)
		var magma_orb: Node3D = body_grp.get_node_or_null("MagmaOrb") as Node3D
		if magma_orb != null:
			magma_orb.rotation.y = t * 2.8 + seed_off
			var mp: float = 1.0 + sin(t * 8.5 + seed_off) * 0.08
			magma_orb.scale = Vector3(mp, mp, mp)
	elif kind == "poacher":
		var sparks: Node3D = body_grp.get_node_or_null("MagnetSparks") as Node3D
		if sparks != null:
			sparks.rotation.z = sin(t * 16.0 + seed_off) * 0.35
			var zp: float = 0.75 + absf(sin(t * 14.0 + seed_off)) * 0.50
			sparks.scale = Vector3(zp, zp, zp)
	elif kind == "boss":
		var claw_l: Node3D = body_grp.get_node_or_null("ClawL") as Node3D
		var claw_r: Node3D = body_grp.get_node_or_null("ClawR") as Node3D
		var slam_l: float = sin(t * 4.4 + seed_off)
		var slam_r: float = sin(t * 4.4 + seed_off + PI)
		if claw_l != null:
			claw_l.rotation.x = (-0.20 + maxf(slam_l, 0.0) * 0.82) * anim_spd
			claw_l.rotation.y = (0.12 + slam_l * 0.22) * anim_spd
		if claw_r != null:
			claw_r.rotation.x = (-0.20 + maxf(slam_r, 0.0) * 0.82) * anim_spd
			claw_r.rotation.y = (-0.12 - slam_r * 0.22) * anim_spd
	elif kind == "boss_frost":
		var obelisk: Node3D = body_grp.get_node_or_null("FrostObelisk") as Node3D
		if obelisk != null:
			obelisk.rotation.z = -0.42 + sin(t * 2.8 + seed_off) * 0.05
			obelisk.rotation.x = 0.22 + cos(t * 2.4 + seed_off) * 0.04
	elif kind == "boss_paladin":
		var wing_l: Node3D = body_grp.get_node_or_null("WingL") as Node3D
		var wing_r: Node3D = body_grp.get_node_or_null("WingR") as Node3D
		var flap: float = sin(t * 3.8 + seed_off) * 0.32 * anim_spd
		if wing_l != null:
			wing_l.rotation.y = 0.24 + flap
		if wing_r != null:
			wing_r.rotation.y = -0.24 - flap
		var halo: Node3D = body_grp.get_node_or_null("Halo") as Node3D
		if halo != null:
			halo.rotation.z = t * 1.35 + seed_off
	elif kind == "hypno_chime" or kind == "emp_imp" or kind == "gravity_golem" or kind == "aegis_guard" or kind == "magma_driller":
		var spinner: Node3D = body_grp.get_node_or_null("Spinner") as Node3D
		if spinner != null:
			spinner.rotation.y = t * 3.6 + seed_off
			if kind == "magma_driller":
				spinner.rotation.z = t * 7.5 + seed_off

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

	# Boss Co-op Shield Dome (pulsing sphere + counter-rotating arcane rings)
	var dome: Node3D = node.get_node_or_null("CoopShieldDome") as Node3D
	if dome != null:
		var shield: float = float(e.get("shield", e.get("coop_shield", 0.0)))
		var shield_max: float = maxf(float(e.get("shield_max", e.get("max_shield", 100.0))), 1.0)
		var active: bool = shield > 0.01 or bool(e.get("shield_active", false))
		dome.visible = active
		if active:
			var sphere_mesh: Node3D = dome.get_node_or_null("ShieldSphere") as Node3D
			if sphere_mesh != null:
				var pulse: float = 1.0 + sin(t * 4.2 + seed_off) * 0.048
				sphere_mesh.scale = Vector3(pulse, pulse, pulse)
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
			if stag != null:
				stag.visible = false


# === INTERNAL HELPERS ===

static func _is_boss_kind(kind: String) -> bool:
	return kind == "boss" or kind == "boss_frost" or kind == "boss_paladin" or kind.begins_with("boss")


static func _build_coop_shield_dome(radius: float, col: Color, hp_y: float) -> Node3D:
	var g: Node3D = Node3D.new()
	var dome_mat: StandardMaterial3D = MatLib.make_alpha_mat(col, Color(col.r, col.g, col.b), 0.78, true, true)
	dome_mat.render_priority = 4
	var ring_a_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.38, 0.95, 1.0, 0.88), Color(0.35, 0.94, 1.0), 1.45, true, true)
	var ring_b_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.86, 0.28, 0.88), Color(1.0, 0.82, 0.24), 1.45, true, true)

	var shield_sphere: MeshInstance3D = MatLib.add_mesh(
		g,
		MatLib.sphere(radius, radius * 2.0, 16, 24),
		dome_mat,
		Vector3(0.0, radius * 0.62, 0.0),
		Vector3.ZERO,
		Vector3.ONE,
		false
	)
	shield_sphere.name = "ShieldSphere"
	var ring_a: MeshInstance3D = MatLib.add_mesh(
		g,
		MatLib.torus(radius * 0.96, radius * 1.05, 28, 8),
		ring_a_mat,
		Vector3(0.0, radius * 0.62, 0.0),
		Vector3(0.42, 0.0, 0.24),
		Vector3.ONE,
		false
	)
	ring_a.name = "ShieldRingA"
	var ring_b: MeshInstance3D = MatLib.add_mesh(
		g,
		MatLib.torus(radius * 0.94, radius * 1.03, 28, 8),
		ring_b_mat,
		Vector3(0.0, radius * 0.62, 0.0),
		Vector3(-0.48, 0.3, -0.28),
		Vector3.ONE,
		false
	)
	ring_b.name = "ShieldRingB"

	var shield_bar: Node3D = MatLib.make_3d_bar(2.45, 0.16, Color(0.32, 0.92, 1.0))
	shield_bar.name = "ShieldBar"
	shield_bar.position = Vector3(0.0, hp_y + 0.30, 0.0)
	g.add_child(shield_bar)

	var shield_tag: Label3D = MatLib.make_label3d("🛡️ 双人破盾! 敲双钟/合体弹!", Color(1.0, 0.94, 0.42), Color(0.14, 0.08, 0.20), 0.0092)
	shield_tag.name = "ShieldTag"
	shield_tag.position = Vector3(0.0, hp_y + 0.68, 0.0)
	shield_tag.visible = false
	g.add_child(shield_tag)
	return g


static func _add_angry_brows(
	parent: Node3D,
	x_sep: float,
	y_pos: float,
	z_pos: float,
	brow_size: Vector3,
	mat: Material,
	slant: float = 0.36
) -> void:
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(
			parent,
			MatLib.box(brow_size),
			mat,
			Vector3(side * x_sep, y_pos, z_pos),
			Vector3(0.0, -side * 0.14, side * slant),
			Vector3.ONE,
			false
		)


static func _add_carved_rune_eyes(
	parent: Node3D,
	x_sep: float,
	y_pos: float,
	z_pos: float,
	eye_r: float,
	eye_mat: Material,
	socket_mat: Material
) -> void:
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Recessed dark carved stone eye socket
		MatLib.add_mesh(
			parent,
			MatLib.box(Vector3(eye_r * 2.55, eye_r * 1.95, eye_r * 0.72)),
			socket_mat,
			Vector3(side * x_sep, y_pos, z_pos - eye_r * 0.18),
			Vector3(0.0, -side * 0.14, side * 0.12),
			Vector3.ONE,
			false
		)
		# Expressive glowing carved rune iris
		MatLib.add_mesh(
			parent,
			MatLib.octa(eye_r),
			eye_mat,
			Vector3(side * x_sep, y_pos, z_pos + eye_r * 0.16),
			Vector3(0.0, -side * 0.14, 0.0),
			Vector3(1.15, 0.92, 0.55),
			false
		)


static func _add_tiny_flower(
	parent: Node3D,
	pos: Vector3,
	rot: Vector3,
	petal_mat: Material,
	center_mat: Material,
	stem_mat: Material,
	scale_mult: float = 1.0
) -> void:
	var flw: Node3D = Node3D.new()
	flw.position = pos
	flw.rotation = rot
	flw.scale = Vector3(scale_mult, scale_mult, scale_mult)
	MatLib.add_mesh(flw, MatLib.cyl(0.014, 0.018, 0.14, 6), stem_mat, Vector3(0.0, 0.07, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(flw, MatLib.sphere(0.036, -1.0, 8, 10), center_mat, Vector3(0.0, 0.145, 0.0), Vector3.ZERO, Vector3.ONE, false)
	for i: int in range(5):
		var ang: float = float(i) * TAU / 5.0
		MatLib.add_mesh(
			flw,
			MatLib.sphere(0.030, -1.0, 8, 10),
			petal_mat,
			Vector3(cos(ang) * 0.048, 0.14, sin(ang) * 0.048),
			Vector3.ZERO,
			Vector3(1.0, 0.55, 1.0),
			false
		)
	parent.add_child(flw)


# === LIVING STONE SPIRIT BUILDERS (1-7) ===

## 1. grunt — 鹅卵石滚滚怪 (Mossy Pebble Imp)
static func _build_enemy_grunt(body_grp: Node3D) -> void:
	var pebble: ShaderMaterial = MatLib.make_toon_mat(Color(0.50, 0.54, 0.60), {
		"outline": true,
		"outline_width": 0.017,
		"sss_strength": 0.16,
		"rim_strength": 0.36,
		"specular_strength": 0.22,
		"specular_shininess": 34.0,
	})
	var pebble_facet: ShaderMaterial = MatLib.make_toon_mat(Color(0.62, 0.66, 0.72), {
		"outline": true,
		"outline_width": 0.013,
		"sss_strength": 0.14,
		"specular_strength": 0.26,
	})
	var pebble_dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.30, 0.34, 0.42), {
		"outline": true,
		"outline_width": 0.014,
		"sss_strength": 0.12,
		"specular_strength": 0.18,
	})
	var moss: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.74, 0.32), {
		"outline": true,
		"outline_width": 0.014,
		"sss_color": Color(0.62, 0.96, 0.42),
		"sss_strength": 0.34,
		"specular_strength": 0.10,
	})
	var moss_bright: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.86, 0.36), {
		"outline": true,
		"outline_width": 0.011,
		"sss_color": Color(0.72, 1.0, 0.48),
		"sss_strength": 0.34,
		"specular_strength": 0.10,
	})
	var flower_petal: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.88, 0.22), {
		"outline": true,
		"outline_width": 0.009,
		"emission": Color(1.0, 0.84, 0.16),
		"emission_strength": 0.25,
	})
	var flower_center: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.46, 0.14), {"outline": true, "outline_width": 0.008})
	var eye_amber: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.82, 0.20), {
		"emission": Color(1.0, 0.70, 0.10),
		"emission_strength": 1.45,
		"specular_strength": 0.82,
		"specular_shininess": 64.0,
	})
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.14, 0.20), {"specular_strength": 0.10})

	# Plump smooth river-pebble body + beveled stone facet plates
	MatLib.add_mesh(body_grp, MatLib.sphere(0.35, 0.62, 14, 18), pebble, Vector3(0.0, 0.52, 0.0), Vector3.ZERO, Vector3(1.08, 0.94, 0.98))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.32, 0.22, 0.10)), pebble_facet, Vector3(0.0, 0.44, 0.31), Vector3(0.18, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.16, 0.20, 0.12, 6), pebble_facet, Vector3(0.0, 0.56, -0.31), Vector3(PI * 0.5, 0.2, 0.0))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.10, 0.26, 0.24)), pebble_facet, Vector3(side * 0.34, 0.54, -0.02), Vector3(0.0, 0.0, side * 0.26))
		# Stubby chunky stone feet
		MatLib.add_mesh(body_grp, MatLib.cyl(0.095, 0.115, 0.22, 7), pebble_dark, Vector3(side * 0.16, 0.11, 0.04))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.15, 0.08, 0.18)), pebble, Vector3(side * 0.16, 0.05, 0.09))
		# Stubby rock arms with pebble fists
		MatLib.add_mesh(body_grp, MatLib.cap(0.072, 0.22, 8), pebble_dark, Vector3(side * 0.39, 0.46, 0.10), Vector3(-0.48, 0.0, -side * 0.32))
		MatLib.add_mesh(body_grp, MatLib.octa(0.085), pebble_facet, Vector3(side * 0.43, 0.38, 0.20), Vector3(0.2, 0.4, 0.0))

	# Lush velvety emerald moss cap + tiny sunny yellow wildflower on top!
	MatLib.add_mesh(body_grp, MatLib.sphere(0.30, 0.28, 12, 16), moss, Vector3(0.0, 0.79, -0.02), Vector3.ZERO, Vector3(1.12, 0.85, 1.06))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.16, 0.18, 10, 12), moss_bright, Vector3(-0.14, 0.86, 0.06), Vector3.ZERO, Vector3(1.05, 0.82, 0.98))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.14, 0.16, 10, 12), moss, Vector3(0.16, 0.84, -0.08), Vector3.ZERO, Vector3(1.0, 0.78, 1.02))
	_add_tiny_flower(body_grp, Vector3(0.09, 0.90, 0.04), Vector3(0.18, 0.3, -0.22), flower_petal, flower_center, moss_bright, 1.08)

	# Fierce glowing amber-gold carved rune eyes under thick stone brows
	_add_carved_rune_eyes(body_grp, 0.125, 0.58, 0.34, 0.052, eye_amber, socket)
	_add_angry_brows(body_grp, 0.125, 0.665, 0.355, Vector3(0.15, 0.050, 0.072), pebble_dark, 0.40)


## 2. knight — 玄武岩重盾石魔 (Basalt Shield Golem)
static func _build_enemy_knight(body_grp: Node3D) -> void:
	var basalt: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.27, 0.34), {
		"outline": true,
		"outline_width": 0.019,
		"sss_strength": 0.10,
		"rim_strength": 0.44,
		"specular_strength": 0.34,
		"specular_shininess": 46.0,
	})
	var basalt_trim: ShaderMaterial = MatLib.make_toon_mat(Color(0.36, 0.40, 0.49), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.10,
		"specular_strength": 0.40,
	})
	var basalt_dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.15, 0.17, 0.23), {
		"outline": true,
		"outline_width": 0.014,
	})
	var sapphire_rune: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.80, 1.0), {
		"emission": Color(0.16, 0.70, 1.0),
		"emission_strength": 1.50,
		"specular_strength": 0.82,
		"specular_shininess": 66.0,
	})
	var gold_clasp: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.74, 0.26), {
		"outline": true,
		"outline_width": 0.012,
		"specular_strength": 0.78,
		"specular_shininess": 62.0,
	})

	# Broad carved charcoal-basalt monolith torso + beveled armor slabs
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.64, 0.62, 0.46)), basalt, Vector3(0.0, 0.64, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.52, 0.34, 0.50)), basalt_trim, Vector3(0.0, 0.70, 0.01))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.42, 0.22, 0.42)), basalt_dark, Vector3(0.0, 0.34, 0.0))
	# Glowing sapphire rune lines inlaid across chest & back
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.06, 0.40, 0.53)), sapphire_rune, Vector3(0.0, 0.68, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.055, 0.53)), sapphire_rune, Vector3(0.0, 0.76, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.octa(0.085), sapphire_rune, Vector3(0.0, 0.76, 0.27), Vector3.ZERO, Vector3(1.0, 1.15, 0.45), false)

	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Pillar basalt legs + chunky stone boots
		MatLib.add_mesh(body_grp, MatLib.cyl(0.12, 0.145, 0.36, 6), basalt_dark, Vector3(side * 0.18, 0.18, 0.0))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.20, 0.11, 0.26)), basalt, Vector3(side * 0.18, 0.06, 0.05))
		# Heavy stone shoulder boulders ringed with sapphire energy
		MatLib.add_mesh(body_grp, MatLib.sphere(0.19, 0.34, 6, 8), basalt, Vector3(side * 0.42, 0.84, 0.0))
		MatLib.add_mesh(body_grp, MatLib.torus(0.13, 0.18, 12, 6), sapphire_rune, Vector3(side * 0.42, 0.76, 0.0), Vector3(0.0, 0.0, side * 0.28), Vector3.ONE, false)

	# Helmeted basalt monolith head + glowing cyan visor eyes + thick stone crest
	MatLib.add_mesh(body_grp, MatLib.cyl(0.23, 0.27, 0.44, 6), basalt, Vector3(0.0, 1.16, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.12, 0.20, 0.44)), basalt_trim, Vector3(0.0, 1.40, -0.02))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.04, 0.12, 0.46)), sapphire_rune, Vector3(0.0, 1.41, -0.02), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.11, 0.10)), basalt_dark, Vector3(0.0, 1.16, 0.22), Vector3.ZERO, Vector3.ONE, false)
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.11, 0.055, 0.07)), sapphire_rune, Vector3(side * 0.095, 1.16, 0.255), Vector3(0.0, 0.0, side * 0.16), Vector3.ONE, false)
	_add_angry_brows(body_grp, 0.105, 1.24, 0.265, Vector3(0.16, 0.055, 0.085), basalt_trim, 0.34)

	# Massive beveled basalt tower shield on left with glowing blue stone emblem
	var shield_grp: Node3D = Node3D.new()
	shield_grp.position = Vector3(-0.50, 0.62, 0.26)
	shield_grp.rotation = Vector3(0.0, 0.36, 0.0)
	MatLib.add_mesh(shield_grp, MatLib.box(Vector3(0.14, 0.88, 0.60)), basalt, Vector3.ZERO)
	MatLib.add_mesh(shield_grp, MatLib.box(Vector3(0.17, 0.72, 0.44)), basalt_trim, Vector3(-0.01, 0.0, 0.0))
	MatLib.add_mesh(shield_grp, MatLib.box(Vector3(0.18, 0.56, 0.055)), sapphire_rune, Vector3(-0.02, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(shield_grp, MatLib.box(Vector3(0.18, 0.055, 0.34)), sapphire_rune, Vector3(-0.02, 0.06, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(shield_grp, MatLib.octa(0.11), sapphire_rune, Vector3(-0.10, 0.06, 0.0), Vector3.ZERO, Vector3(0.45, 1.2, 0.95), false)
	MatLib.add_mesh(shield_grp, MatLib.box(Vector3(0.16, 0.09, 0.62)), gold_clasp, Vector3(0.0, 0.42, 0.0))
	MatLib.add_mesh(shield_grp, MatLib.box(Vector3(0.16, 0.09, 0.62)), gold_clasp, Vector3(0.0, -0.42, 0.0))
	body_grp.add_child(shield_grp)

	# Heavy carved stone war-club in right hand
	var club_grp: Node3D = Node3D.new()
	club_grp.position = Vector3(0.48, 0.74, 0.22)
	club_grp.rotation = Vector3(0.38, 0.0, -0.14)
	MatLib.add_mesh(club_grp, MatLib.cyl(0.045, 0.052, 0.46, 6), basalt_dark, Vector3(0.0, -0.10, 0.0))
	MatLib.add_mesh(club_grp, MatLib.cyl(0.135, 0.095, 0.40, 6), basalt, Vector3(0.0, 0.24, 0.0))
	MatLib.add_mesh(club_grp, MatLib.torus(0.10, 0.145, 12, 6), sapphire_rune, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(club_grp, MatLib.octa(0.11), basalt_trim, Vector3(0.0, 0.46, 0.0))
	body_grp.add_child(club_grp)


## 3. arson — 黑曜石火石精 (Obsidian Ember Spirit)
static func _build_enemy_arson(body_grp: Node3D) -> void:
	var obsidian: ShaderMaterial = MatLib.make_toon_mat(Color(0.16, 0.13, 0.21), {
		"outline": true,
		"outline_width": 0.018,
		"sss_strength": 0.10,
		"rim_color": Color(1.0, 0.52, 0.18),
		"rim_strength": 0.56,
		"specular_strength": 0.78,
		"specular_shininess": 68.0,
	})
	var ash_rock: ShaderMaterial = MatLib.make_toon_mat(Color(0.28, 0.21, 0.27), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.36,
	})
	var magma: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.44, 0.08), {
		"emission": Color(1.0, 0.36, 0.04),
		"emission_strength": 1.75,
		"specular_strength": 0.60,
	})
	var ember_hot: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.22), {
		"emission": Color(1.0, 0.72, 0.12),
		"emission_strength": 1.90,
	})
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.08, 0.05, 0.10))

	# Glowing molten inner magma core peeking between jagged volcanic obsidian plates
	MatLib.add_mesh(body_grp, MatLib.sphere(0.32, 0.62, 12, 14), magma, Vector3(0.0, 0.58, 0.0), Vector3.ZERO, Vector3(0.96, 1.06, 0.94), false)
	# Overlapping jagged obsidian crust plates creating fiery cracks across belly & back
	MatLib.add_mesh(body_grp, MatLib.octa(0.38), obsidian, Vector3(0.0, 0.60, 0.0), Vector3(0.0, 0.35, 0.0), Vector3(1.08, 1.24, 1.02))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.24, 0.16)), obsidian, Vector3(0.0, 0.76, 0.22), Vector3(-0.18, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.30, 0.22, 0.14)), ash_rock, Vector3(0.0, 0.40, 0.24), Vector3(0.20, 0.0, 0.0))
	# Glowing molten crack strips on belly & back
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.38, 0.045, 0.06)), ember_hot, Vector3(0.0, 0.56, 0.31), Vector3(0.0, 0.0, 0.24), Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.32, 0.040, 0.06)), magma, Vector3(0.0, 0.46, 0.30), Vector3(0.0, 0.0, -0.32), Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.050, 0.08)), magma, Vector3(0.0, 0.60, -0.31), Vector3(0.0, 0.0, -0.38), Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.050, 0.34, 0.08)), ember_hot, Vector3(0.0, 0.58, -0.32), Vector3(0.0, 0.0, 0.18), Vector3.ONE, false)

	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Jagged obsidian shoulder shards
		MatLib.add_mesh(body_grp, MatLib.cyl(0.015, 0.12, 0.34, 5), obsidian, Vector3(side * 0.34, 0.84, -0.06), Vector3(-0.22, 0.0, -side * 0.52))
		# Obsidian rock feet
		MatLib.add_mesh(body_grp, MatLib.cyl(0.085, 0.11, 0.24, 6), obsidian, Vector3(side * 0.16, 0.12, 0.02))
		# Jagged stone arms
		MatLib.add_mesh(body_grp, MatLib.cap(0.068, 0.24, 7), ash_rock, Vector3(side * 0.38, 0.58, 0.14), Vector3(-0.62, 0.0, -side * 0.26))

	# Blazing EmberCrown tuft erupting from top of head!
	var ember_crown: Node3D = Node3D.new()
	ember_crown.name = "EmberCrown"
	ember_crown.position = Vector3(0.0, 0.98, 0.0)
	MatLib.add_mesh(ember_crown, MatLib.cyl(0.015, 0.12, 0.34, 6), ember_hot, Vector3(0.0, 0.16, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(ember_crown, MatLib.cyl(0.012, 0.095, 0.26, 5), magma, Vector3(-0.11, 0.11, 0.03), Vector3(0.12, 0.0, 0.38), Vector3.ONE, false)
	MatLib.add_mesh(ember_crown, MatLib.cyl(0.012, 0.095, 0.26, 5), magma, Vector3(0.11, 0.11, -0.03), Vector3(-0.12, 0.0, -0.38), Vector3.ONE, false)
	MatLib.add_mesh(ember_crown, MatLib.cyl(0.012, 0.085, 0.22, 5), magma, Vector3(0.0, 0.10, -0.10), Vector3(-0.34, 0.0, 0.0), Vector3.ONE, false)
	body_grp.add_child(ember_crown)

	# Fiery-orange glowing eyes + jagged obsidian brows
	_add_carved_rune_eyes(body_grp, 0.115, 0.77, 0.305, 0.052, ember_hot, socket)
	_add_angry_brows(body_grp, 0.12, 0.855, 0.325, Vector3(0.155, 0.048, 0.070), obsidian, 0.44)

	# Held crackling magma fire-stone ready to toss!
	var magma_orb: Node3D = Node3D.new()
	magma_orb.name = "MagmaOrb"
	magma_orb.position = Vector3(0.46, 0.84, 0.30)
	MatLib.add_mesh(magma_orb, MatLib.sphere(0.145, -1.0, 10, 12), magma, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(magma_orb, MatLib.octa(0.17), ember_hot, Vector3.ZERO, Vector3(0.4, 0.6, 0.2), Vector3(0.85, 0.85, 0.85), false)
	MatLib.add_mesh(magma_orb, MatLib.box(Vector3(0.11, 0.09, 0.11)), obsidian, Vector3(0.09, 0.06, 0.05), Vector3(0.4, 0.5, 0.2))
	MatLib.add_mesh(magma_orb, MatLib.box(Vector3(0.10, 0.08, 0.10)), obsidian, Vector3(-0.08, -0.06, -0.06), Vector3(-0.3, 0.2, 0.5))
	body_grp.add_child(magma_orb)


## 4. poacher — 磁石偷料石精 (Magnet Stone Imp)
static func _build_enemy_poacher(body_grp: Node3D) -> void:
	var lodestone: ShaderMaterial = MatLib.make_toon_mat(Color(0.30, 0.33, 0.41), {
		"outline": true,
		"outline_width": 0.017,
		"sss_strength": 0.10,
		"rim_strength": 0.44,
		"specular_strength": 0.58,
		"specular_shininess": 52.0,
	})
	var lodestone_dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.19, 0.21, 0.28), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.46,
	})
	var mag_red: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.18, 0.22), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.72,
		"specular_shininess": 60.0,
	})
	var mag_silver: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.88, 0.95), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var magenta_eye: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.26, 0.84), {
		"emission": Color(0.96, 0.18, 0.80),
		"emission_strength": 1.60,
		"specular_strength": 0.80,
	})
	var spark_violet: ShaderMaterial = MatLib.make_toon_mat(Color(0.86, 0.34, 1.0), {
		"emission": Color(0.78, 0.24, 1.0),
		"emission_strength": 1.90,
	})
	var sack_stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.66, 0.56, 0.40), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.26,
		"specular_strength": 0.12,
	})
	var rope_stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.34, 0.26), {"outline": true, "outline_width": 0.012})
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.10, 0.08, 0.16))

	# Nimble hunched dark iron-gray lodestone rock body
	MatLib.add_mesh(body_grp, MatLib.sphere(0.30, 0.58, 10, 14), lodestone, Vector3(0.0, 0.54, 0.04), Vector3(0.16, 0.0, 0.0), Vector3(1.04, 1.02, 0.94))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.26, 0.18)), lodestone_dark, Vector3(0.0, 0.56, 0.20), Vector3(0.12, 0.0, 0.0))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.octa(0.15), lodestone_dark, Vector3(side * 0.28, 0.64, 0.0), Vector3(0.2, 0.3, side * 0.4))
		# Quick stone feet
		MatLib.add_mesh(body_grp, MatLib.cyl(0.075, 0.095, 0.24, 6), lodestone_dark, Vector3(side * 0.15, 0.12, 0.04))
		# Reaching sneaky stone arms
		MatLib.add_mesh(body_grp, MatLib.cap(0.062, 0.26, 7), lodestone, Vector3(side * 0.34, 0.48, 0.18), Vector3(-0.78, 0.0, -side * 0.18))
		MatLib.add_mesh(body_grp, MatLib.octa(0.072), mag_silver, Vector3(side * 0.34, 0.42, 0.34))

	# Sneaky glowing magenta eyes + mischievous slanted lodestone brows
	_add_carved_rune_eyes(body_grp, 0.11, 0.62, 0.31, 0.048, magenta_eye, socket)
	_add_angry_brows(body_grp, 0.115, 0.70, 0.33, Vector3(0.145, 0.042, 0.064), lodestone_dark, 0.44)

	# Giant iconic red-and-silver horseshoe magnet crown perched on top of head!
	var magnet: Node3D = Node3D.new()
	magnet.position = Vector3(0.0, 0.90, 0.04)
	# Bottom red arch of U-shaped horseshoe (poles pointing UP for iconic silhouette!)
	MatLib.add_mesh(magnet, MatLib.box(Vector3(0.46, 0.13, 0.14)), mag_red, Vector3(0.0, 0.06, 0.0))
	for side: float in sides:
		MatLib.add_mesh(magnet, MatLib.box(Vector3(0.13, 0.26, 0.14)), mag_red, Vector3(side * 0.20, 0.20, 0.0))
		MatLib.add_mesh(magnet, MatLib.box(Vector3(0.14, 0.15, 0.15)), mag_silver, Vector3(side * 0.20, 0.38, 0.0))
	body_grp.add_child(magnet)

	# Crackling glowing violet sparks leaping between the two magnet poles!
	var sparks: Node3D = Node3D.new()
	sparks.name = "MagnetSparks"
	sparks.position = Vector3(0.0, 1.28, 0.04)
	MatLib.add_mesh(sparks, MatLib.box(Vector3(0.16, 0.036, 0.036)), spark_violet, Vector3(-0.06, 0.03, 0.0), Vector3(0.0, 0.0, 0.38), Vector3.ONE, false)
	MatLib.add_mesh(sparks, MatLib.box(Vector3(0.16, 0.036, 0.036)), spark_violet, Vector3(0.06, -0.02, 0.0), Vector3(0.0, 0.0, -0.42), Vector3.ONE, false)
	MatLib.add_star_mesh(sparks, spark_violet, Vector3.ZERO, 0.075)
	body_grp.add_child(sparks)

	# Stone-woven loot sack strapped to back
	MatLib.add_mesh(body_grp, MatLib.sphere(0.24, 0.42, 10, 14), sack_stone, Vector3(0.0, 0.56, -0.34), Vector3(-0.18, 0.0, 0.0), Vector3(1.02, 1.08, 0.92))
	MatLib.add_mesh(body_grp, MatLib.torus(0.10, 0.14, 14, 6), rope_stone, Vector3(0.0, 0.76, -0.36), Vector3(-0.18, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.13, 0.07, 0.12, 8), sack_stone, Vector3(0.0, 0.83, -0.37), Vector3(-0.18, 0.0, 0.0))


## 5. balloon — 浮空水晶石灵 (Floating Amethyst Crystal Sprite)
static func _build_enemy_balloon(_root: Node3D, body_grp: Node3D) -> void:
	var amethyst_solid: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 0.22, 0.88), {
		"outline": true,
		"outline_width": 0.018,
		"emission": Color(0.46, 0.16, 0.84),
		"emission_strength": 0.58,
		"rim_color": Color(0.90, 0.64, 1.0),
		"rim_strength": 0.70,
		"specular_strength": 0.88,
		"specular_shininess": 72.0,
	})
	var amethyst_glass: StandardMaterial3D = MatLib.make_alpha_mat(
		Color(0.68, 0.30, 1.0, 0.78),
		Color(0.56, 0.22, 0.96),
		0.92,
		false,
		false
	)
	amethyst_glass.roughness = 0.06
	var rune_stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.32, 0.30, 0.44), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.30,
	})
	var cyan_glow: ShaderMaterial = MatLib.make_toon_mat(Color(0.34, 0.96, 1.0), {
		"emission": Color(0.24, 0.92, 1.0),
		"emission_strength": 1.85,
		"specular_strength": 0.86,
	})
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.12, 0.08, 0.22))

	# Translucent glowing faceted amethyst crystal core (hovering at local y = 0.0 -> world y = 2.0)
	var crystal_core: Node3D = Node3D.new()
	crystal_core.name = "CrystalCore"
	MatLib.add_mesh(crystal_core, MatLib.octa(0.38), amethyst_solid, Vector3(0.0, 0.10, 0.0), Vector3.ZERO, Vector3(0.92, 1.48, 0.92))
	MatLib.add_mesh(crystal_core, MatLib.octa(0.47), amethyst_glass, Vector3(0.0, 0.10, 0.0), Vector3(0.0, PI * 0.25, 0.0), Vector3(0.98, 1.54, 0.98), false)
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(crystal_core, MatLib.cyl(0.015, 0.11, 0.42, 6), amethyst_solid, Vector3(side * 0.22, 0.48, -0.04), Vector3(-0.14, 0.0, -side * 0.38))
	body_grp.add_child(crystal_core)

	# Carved floating stone brow-mask + expressive glowing cyan rune eyes
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.44, 0.14, 0.14)), rune_stone, Vector3(0.0, 0.22, 0.32))
	_add_carved_rune_eyes(body_grp, 0.12, 0.12, 0.35, 0.054, cyan_glow, socket)
	_add_angry_brows(body_grp, 0.125, 0.225, 0.385, Vector3(0.16, 0.050, 0.068), rune_stone, 0.38)

	# Levitating arcane ring beneath crystal
	var hover_ring_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.36, 0.94, 1.0, 0.72), Color(0.28, 0.90, 1.0), 1.35, true, true)
	MatLib.add_mesh(body_grp, MatLib.torus(0.32, 0.38, 22, 6), hover_ring_mat, Vector3(0.0, -0.52, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0), false)

	# 4 rotating floating stone-rune shards orbiting the crystal core!
	var shard_orbit: Node3D = Node3D.new()
	shard_orbit.name = "ShardOrbit"
	shard_orbit.position = Vector3(0.0, 0.08, 0.0)
	for i: int in range(4):
		var ang: float = float(i) * TAU / 4.0
		var shard: Node3D = Node3D.new()
		shard.name = "RuneShard_%d" % i
		var base_sy: float = 0.14 if (i % 2 == 0) else -0.14
		shard.position = Vector3(cos(ang) * 0.70, base_sy, sin(ang) * 0.70)
		shard.rotation = Vector3(0.18, -ang, 0.12)
		shard.set_meta("base_y", base_sy)
		MatLib.add_mesh(shard, MatLib.box(Vector3(0.15, 0.34, 0.11)), rune_stone, Vector3.ZERO)
		MatLib.add_mesh(shard, MatLib.octa(0.075), amethyst_solid, Vector3(0.0, 0.20, 0.0), Vector3.ZERO, Vector3(0.8, 1.4, 0.8))
		MatLib.add_mesh(shard, MatLib.box(Vector3(0.055, 0.18, 0.13)), cyan_glow, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
		shard_orbit.add_child(shard)
	body_grp.add_child(shard_orbit)


## 6. boar — 狂奔巨砾碾压石 (Spiky Charging Boulder)
static func _build_enemy_boar(body_grp: Node3D) -> void:
	var granite: ShaderMaterial = MatLib.make_toon_mat(Color(0.66, 0.36, 0.26), {
		"outline": true,
		"outline_width": 0.019,
		"sss_color": Color(0.94, 0.54, 0.36),
		"sss_strength": 0.22,
		"rim_strength": 0.38,
		"specular_strength": 0.24,
	})
	var granite_dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.40, 0.21, 0.17), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.16,
	})
	var quartz: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.93, 0.88), {
		"outline": true,
		"outline_width": 0.015,
		"rim_strength": 0.56,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var crimson_eye: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.20, 0.16), {
		"emission": Color(1.0, 0.14, 0.10),
		"emission_strength": 1.65,
		"specular_strength": 0.80,
	})
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.07, 0.08))

	# Wide heavy terracotta-granite charging boulder body + angular rock flank plates
	MatLib.add_mesh(body_grp, MatLib.sphere(0.48, 0.82, 10, 14), granite, Vector3(0.0, 0.50, 0.0), Vector3.ZERO, Vector3(1.14, 0.94, 1.38))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.44, 0.32, 0.22)), granite_dark, Vector3(0.0, 0.44, 0.60), Vector3(0.14, 0.0, 0.0))

	# Jagged rocky & quartz dorsal ridge spikes running along spine
	for i: int in range(4):
		var z_sp: float = 0.34 - float(i) * 0.26
		var h_sp: float = 0.34 - float(i) * 0.03
		var sp_mat: Material = quartz if (i % 2 == 0) else granite_dark
		MatLib.add_mesh(body_grp, MatLib.cyl(0.018, 0.11, h_sp, 5), sp_mat, Vector3(0.0, 0.92 - float(i) * 0.03, z_sp), Vector3(-0.24, 0.0, 0.0))

	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Jagged quartz-crystal charging tusks + secondary splinter tusks
		MatLib.add_mesh(body_grp, MatLib.cyl(0.018, 0.095, 0.48, 5), quartz, Vector3(side * 0.25, 0.44, 0.72), Vector3(0.86, 0.0, -side * 0.30))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.012, 0.055, 0.26, 5), quartz, Vector3(side * 0.34, 0.38, 0.62), Vector3(0.70, 0.0, -side * 0.52))
		# Heavy armored granite flank plates + shoulder quartz spikes
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.18, 0.34, 0.56)), granite_dark, Vector3(side * 0.48, 0.54, 0.08), Vector3(0.0, 0.0, side * 0.18))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.015, 0.08, 0.26, 5), quartz, Vector3(side * 0.50, 0.72, 0.18), Vector3(0.18, 0.0, -side * 0.68))
		# Thick stomping stone legs
		MatLib.add_mesh(body_grp, MatLib.cyl(0.11, 0.135, 0.32, 6), granite_dark, Vector3(side * 0.30, 0.16, 0.34))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.11, 0.135, 0.32, 6), granite_dark, Vector3(side * 0.30, 0.16, -0.34))

	# Glowing crimson eyes + heavy angled granite brow ridge
	_add_carved_rune_eyes(body_grp, 0.20, 0.60, 0.56, 0.058, crimson_eye, socket)
	_add_angry_brows(body_grp, 0.205, 0.685, 0.59, Vector3(0.20, 0.064, 0.088), granite_dark, 0.44)


## 7. gem_pebble — 送财宝石小石精 (Treasure Gem Pebble)
static func _build_enemy_gem_pebble(body_grp: Node3D) -> void:
	var geode_emerald: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.68, 0.48), {
		"outline": true,
		"outline_width": 0.017,
		"sss_color": Color(0.50, 1.0, 0.76),
		"sss_strength": 0.24,
		"rim_color": Color(0.76, 1.0, 0.86),
		"rim_strength": 0.56,
		"specular_strength": 0.48,
		"specular_shininess": 52.0,
	})
	var gold_nugget: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.82, 0.20), {
		"outline": true,
		"outline_width": 0.014,
		"emission": Color(0.96, 0.72, 0.10),
		"emission_strength": 0.40,
		"rim_strength": 0.64,
		"specular_strength": 0.88,
		"specular_shininess": 72.0,
	})
	var diamond_cyan: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.96, 1.0), {
		"outline": true,
		"outline_width": 0.012,
		"emission": Color(0.28, 0.92, 1.0),
		"emission_strength": 1.15,
		"rim_strength": 0.76,
		"specular_strength": 0.92,
		"specular_shininess": 78.0,
	})
	var gem_ruby: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.34, 0.72), {
		"outline": true,
		"outline_width": 0.012,
		"emission": Color(0.95, 0.24, 0.62),
		"emission_strength": 0.75,
		"specular_strength": 0.88,
		"specular_shininess": 74.0,
	})
	var twinkle_white: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.98, 0.78), {
		"emission": Color(1.0, 0.94, 0.56),
		"emission_strength": 1.85,
	})
	var geode_dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.11, 0.42, 0.32), {
		"outline": true,
		"outline_width": 0.014,
	})

	# Adorable plump golden-emerald geode pebble body + gleaming golden equatorial band
	MatLib.add_mesh(body_grp, MatLib.sphere(0.34, 0.58, 14, 18), geode_emerald, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, Vector3(1.12, 0.90, 1.06))
	MatLib.add_mesh(body_grp, MatLib.torus(0.29, 0.36, 18, 8), gold_nugget, Vector3(0.0, 0.44, 0.0), Vector3.ZERO, Vector3(1.06, 0.55, 1.02))

	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Stubby golden-trimmed stone feet + excited little stone arms
		MatLib.add_mesh(body_grp, MatLib.cyl(0.085, 0.10, 0.18, 8), geode_dark, Vector3(side * 0.15, 0.09, 0.04))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.075, -1.0, 8, 10), gold_nugget, Vector3(side * 0.15, 0.06, 0.08))
		MatLib.add_mesh(body_grp, MatLib.cap(0.062, 0.19, 8), geode_emerald, Vector3(side * 0.38, 0.48, 0.10), Vector3(-0.55, 0.0, -side * 0.55))

	# Overflowing cyan diamond crystals & gleaming gold nuggets bursting from its back & crown!
	var gem_cluster: Node3D = Node3D.new()
	gem_cluster.name = "GemCluster"
	gem_cluster.position = Vector3(0.0, 0.72, -0.06)
	# Hero central cyan diamond spire
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.18), diamond_cyan, Vector3(0.0, 0.18, 0.0), Vector3(-0.12, 0.3, 0.0), Vector3(0.86, 1.55, 0.86))
	# Flanking gleaming cyan diamond crystals
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.14), diamond_cyan, Vector3(-0.18, 0.10, -0.02), Vector3(-0.18, 0.2, 0.42), Vector3(0.82, 1.42, 0.82))
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.14), diamond_cyan, Vector3(0.18, 0.10, -0.02), Vector3(-0.18, -0.2, -0.42), Vector3(0.82, 1.42, 0.82))
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.13), gem_ruby, Vector3(0.0, 0.02, -0.22), Vector3(-0.58, 0.4, 0.0), Vector3(0.85, 1.35, 0.85))
	# Embedded chunky gold nuggets
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.105), gold_nugget, Vector3(-0.14, 0.02, 0.10), Vector3(0.3, 0.5, 0.2))
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.105), gold_nugget, Vector3(0.15, 0.03, 0.08), Vector3(-0.2, 0.4, 0.5))
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.115), gold_nugget, Vector3(-0.16, -0.10, -0.18), Vector3(0.4, 0.2, -0.3))
	MatLib.add_mesh(gem_cluster, MatLib.octa(0.115), gold_nugget, Vector3(0.16, -0.10, -0.18), Vector3(-0.4, 0.6, 0.3))
	body_grp.add_child(gem_cluster)

	# Happy twinkling eyes + cheerful raised brows + rosy golden cheek glints!
	MatLib.add_cute_eyes(body_grp, 0.34, 0.50, 0.125, 0.050, Color(1.0, 0.78, 0.36), false)
	for side: float in sides:
		MatLib.add_star_mesh(body_grp, twinkle_white, Vector3(side * 0.125, 0.515, 0.378), 0.032)
		# Cheerful upturned happy brows
		MatLib.add_mesh(
			body_grp,
			MatLib.cap(0.016, 0.095, 8),
			gold_nugget,
			Vector3(side * 0.125, 0.585, 0.345),
			Vector3(0.0, -side * 0.16, PI * 0.5 - side * 0.24),
			Vector3.ONE,
			false
		)

	# Orbiting golden-white treasure sparkle stars!
	var sparkles: Node3D = Node3D.new()
	sparkles.name = "GemSparkles"
	sparkles.position = Vector3(0.0, 0.72, 0.0)
	for i: int in range(3):
		var ang: float = float(i) * TAU / 3.0
		MatLib.add_star_mesh(sparkles, twinkle_white, Vector3(cos(ang) * 0.48, 0.14 * float(i - 1), sin(ang) * 0.48), 0.068)
	body_grp.add_child(sparkles)


# === LIVING STONE SPIRIT CO-OP BOSS BUILDERS (8-10) ===

## 8. boss — 🗿 苔藓花岗岩巨像王 (Mossy Granite Golem King)
static func _build_enemy_boss_granite(body_grp: Node3D) -> void:
	var granite: ShaderMaterial = MatLib.make_toon_mat(Color(0.64, 0.59, 0.52), {
		"outline": true,
		"outline_width": 0.028,
		"sss_color": Color(0.92, 0.74, 0.56),
		"sss_strength": 0.18,
		"rim_strength": 0.44,
		"specular_strength": 0.24,
	})
	var granite_dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.40, 0.37, 0.34), {
		"outline": true,
		"outline_width": 0.022,
		"specular_strength": 0.20,
	})
	var moss: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.72, 0.32), {
		"outline": true,
		"outline_width": 0.018,
		"sss_color": Color(0.62, 0.96, 0.42),
		"sss_strength": 0.34,
		"specular_strength": 0.10,
	})
	var moss_bright: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.86, 0.38), {
		"outline": true,
		"outline_width": 0.014,
		"sss_strength": 0.32,
	})
	var gold_ore: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.80, 0.20), {
		"outline": true,
		"outline_width": 0.018,
		"emission": Color(0.95, 0.68, 0.10),
		"emission_strength": 0.62,
		"rim_strength": 0.66,
		"specular_strength": 0.86,
		"specular_shininess": 68.0,
	})
	var amber_eye: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.78, 0.14), {
		"emission": Color(1.0, 0.66, 0.08),
		"emission_strength": 1.80,
		"specular_strength": 0.84,
	})
	var flower_gold: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.90, 0.24), {
		"outline": true,
		"outline_width": 0.010,
		"emission": Color(1.0, 0.82, 0.16),
		"emission_strength": 0.28,
	})
	var flower_center: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.46, 0.14))
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.11, 0.12))

	# Colossal charismatic warm-granite titan torso + carved stone waist
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.38, 1.24, 0.96)), granite, Vector3(0.0, 1.26, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.12, 0.92, 1.06)), granite, Vector3(0.0, 1.32, 0.02))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.56, 0.66, 0.44, 8), granite_dark, Vector3(0.0, 0.58, 0.0))

	# Etched glowing golden chest runes!
	MatLib.add_mesh(body_grp, MatLib.octa(0.24), gold_ore, Vector3(0.0, 1.36, 0.55), Vector3.ZERO, Vector3(1.1, 1.35, 0.36), false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.84, 0.08, 0.08)), gold_ore, Vector3(0.0, 1.36, 0.54), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.56, 0.07, 0.08)), gold_ore, Vector3(0.0, 1.06, 0.54), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.08, 0.52, 0.08)), gold_ore, Vector3(0.0, 1.22, 0.54), Vector3.ZERO, Vector3.ONE, false)

	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Massive granite pillar legs + broad stone feet
		MatLib.add_mesh(body_grp, MatLib.cyl(0.26, 0.30, 0.68, 7), granite_dark, Vector3(side * 0.46, 0.34, 0.0))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.42, 0.22, 0.54)), granite, Vector3(side * 0.46, 0.11, 0.08))
		# Broad mossy shoulder boulders + tiny golden wildflowers!
		MatLib.add_mesh(body_grp, MatLib.sphere(0.44, 0.72, 8, 10), granite, Vector3(side * 0.88, 1.66, 0.0))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.38, 0.32, 10, 14), moss, Vector3(side * 0.90, 1.94, 0.02), Vector3.ZERO, Vector3(1.14, 0.82, 1.08))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.22, 0.22, 8, 12), moss_bright, Vector3(side * 0.76, 2.02, -0.06))
		_add_tiny_flower(body_grp, Vector3(side * 0.96, 2.04, 0.10), Vector3(0.18, side * 0.4, -side * 0.22), flower_gold, flower_center, moss_bright, 1.35)
		_add_tiny_flower(body_grp, Vector3(side * 0.74, 2.08, -0.06), Vector3(-0.14, side * 0.9, side * 0.16), flower_gold, flower_center, moss_bright, 1.10)

	# Lush moss mantle across upper back
	MatLib.add_mesh(body_grp, MatLib.sphere(0.56, 0.42, 10, 14), moss, Vector3(0.0, 1.88, -0.34), Vector3.ZERO, Vector3(1.38, 0.85, 0.92))

	# Carved monolith head + heavy granite brow ridge + fierce amber eyes + jagged golden-ore rock crown!
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.78, 0.66, 0.68)), granite, Vector3(0.0, 2.12, 0.12))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.68, 0.20, 0.62)), granite_dark, Vector3(0.0, 1.82, 0.16))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.84, 0.16, 0.22)), granite_dark, Vector3(0.0, 2.30, 0.42))
	_add_carved_rune_eyes(body_grp, 0.21, 2.14, 0.465, 0.095, amber_eye, socket)
	_add_angry_brows(body_grp, 0.22, 2.27, 0.51, Vector3(0.32, 0.10, 0.14), granite, 0.36)

	# Jagged golden-ore rock crown
	MatLib.add_mesh(body_grp, MatLib.torus(0.32, 0.42, 14, 6), granite_dark, Vector3(0.0, 2.46, 0.10))
	for i: int in range(5):
		var ang: float = (float(i) - 2.0) * 0.52
		var spire_h: float = 0.46 if (i == 2) else (0.36 if (i == 1 or i == 3) else 0.28)
		MatLib.add_mesh(
			body_grp,
			MatLib.cyl(0.02, 0.11, spire_h, 5),
			gold_ore,
			Vector3(sin(ang) * 0.34, 2.48 + spire_h * 0.45, 0.10 + cos(ang) * 0.24),
			Vector3(0.12, 0.0, -sin(ang) * 0.28)
		)

	# TWO ENORMOUS articulated boulder fists (ClawL, ClawR — kept exact names for punch-slam animation!)
	var claw_pairs: Array[Array] = [["ClawL", -1.0], ["ClawR", 1.0]]
	for pair: Array in claw_pairs:
		var claw: Node3D = Node3D.new()
		claw.name = String(pair[0])
		var side: float = float(pair[1])
		claw.position = Vector3(side * 1.10, 1.42, 0.26)
		# Articulated mossy granite forearm connecting shoulder to boulder fist
		MatLib.add_mesh(claw, MatLib.cyl(0.22, 0.26, 0.66, 7), granite_dark, Vector3(side * 0.12, -0.22, 0.34), Vector3(2.04, 0.0, side * 0.22))
		# Golden rune bracer cuff
		MatLib.add_mesh(claw, MatLib.torus(0.22, 0.30, 14, 6), gold_ore, Vector3(side * 0.18, -0.34, 0.56), Vector3(2.04, 0.0, side * 0.22), Vector3.ONE, false)
		# Colossal faceted boulder fist + sculpted knuckle plates + moss patch
		MatLib.add_mesh(claw, MatLib.sphere(0.46, 0.78, 8, 10), granite, Vector3(side * 0.24, -0.46, 0.84), Vector3.ZERO, Vector3(1.02, 0.96, 1.12))
		MatLib.add_mesh(claw, MatLib.box(Vector3(0.56, 0.30, 0.34)), granite_dark, Vector3(side * 0.24, -0.46, 1.12))
		MatLib.add_mesh(claw, MatLib.octa(0.18), gold_ore, Vector3(side * 0.34, -0.22, 0.92), Vector3(0.3, 0.2, 0.4))
		MatLib.add_mesh(claw, MatLib.sphere(0.24, 0.20, 8, 10), moss, Vector3(side * 0.18, -0.12, 0.76))
		body_grp.add_child(claw)


## 9. boss_frost — 💎 寒晶符文冰岩巨像 (Frost Crystal Stone Golem)
static func _build_enemy_boss_frost(body_grp: Node3D) -> void:
	var glacial_slate: ShaderMaterial = MatLib.make_toon_mat(Color(0.68, 0.78, 0.88), {
		"outline": true,
		"outline_width": 0.028,
		"sss_color": Color(0.52, 0.84, 1.0),
		"sss_strength": 0.26,
		"rim_color": Color(0.84, 0.96, 1.0),
		"rim_strength": 0.50,
		"specular_strength": 0.34,
	})
	var slate_dark: ShaderMaterial = MatLib.make_toon_mat(Color(0.34, 0.44, 0.58), {
		"outline": true,
		"outline_width": 0.022,
		"specular_strength": 0.30,
	})
	var quartz_solid: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.94, 1.0), {
		"outline": true,
		"outline_width": 0.018,
		"emission": Color(0.24, 0.86, 1.0),
		"emission_strength": 0.72,
		"rim_strength": 0.72,
		"specular_strength": 0.88,
		"specular_shininess": 72.0,
	})
	var quartz_glass: StandardMaterial3D = MatLib.make_alpha_mat(
		Color(0.42, 0.94, 1.0, 0.76),
		Color(0.28, 0.88, 1.0),
		0.88,
		false,
		false
	)
	quartz_glass.roughness = 0.06
	var ice_eye: ShaderMaterial = MatLib.make_toon_mat(Color(0.48, 0.98, 1.0), {
		"emission": Color(0.32, 0.96, 1.0),
		"emission_strength": 1.85,
	})
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.12, 0.20, 0.32))

	# Colossal pale glacial-slate titan torso + faceted monolith chestplate
	MatLib.add_mesh(body_grp, MatLib.cyl(0.88, 0.64, 1.38, 8), glacial_slate, Vector3(0.0, 1.30, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.18, 0.92, 0.92)), glacial_slate, Vector3(0.0, 1.42, 0.04))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.76, 0.72, 0.98)), slate_dark, Vector3(0.0, 1.36, 0.06))
	# Glowing frost-rune core embedded in chest
	MatLib.add_mesh(body_grp, MatLib.octa(0.26), quartz_solid, Vector3(0.0, 1.40, 0.56), Vector3.ZERO, Vector3(0.95, 1.45, 0.42), false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.68, 0.075, 0.08)), ice_eye, Vector3(0.0, 1.40, 0.56), Vector3.ZERO, Vector3.ONE, false)

	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Arctic slate legs & stone feet
		MatLib.add_mesh(body_grp, MatLib.cyl(0.26, 0.30, 0.76, 6), slate_dark, Vector3(side * 0.48, 0.38, 0.0))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.42, 0.22, 0.52)), glacial_slate, Vector3(side * 0.48, 0.11, 0.08))
		# Massive faceted glacial arms & heavy stone fists
		MatLib.add_mesh(body_grp, MatLib.cap(0.26, 1.12, 8), glacial_slate, Vector3(side * 1.08, 1.24, 0.12), Vector3(-0.26, 0.0, -side * 0.22))
		MatLib.add_mesh(body_grp, MatLib.octa(0.34), slate_dark, Vector3(side * 1.18, 0.74, 0.30), Vector3(0.2, 0.4, 0.0))
		# Huge translucent & solid glowing cyan quartz crystals erupting from shoulders!
		MatLib.add_mesh(body_grp, MatLib.cyl(0.025, 0.22, 0.92, 6), quartz_glass, Vector3(side * 0.92, 2.08, -0.06), Vector3(-0.18, 0.0, -side * 0.36), Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.cyl(0.020, 0.16, 0.66, 6), quartz_solid, Vector3(side * 1.12, 1.88, 0.14), Vector3(0.16, 0.0, -side * 0.60))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.018, 0.14, 0.56, 6), quartz_glass, Vector3(side * 0.74, 2.02, -0.26), Vector3(-0.36, 0.0, -side * 0.22), Vector3.ONE, false)

	# Carved glacial-slate titan head + icy glowing eyes + quartz crystal crown!
	MatLib.add_mesh(body_grp, MatLib.cyl(0.44, 0.48, 0.64, 6), glacial_slate, Vector3(0.0, 2.18, 0.12))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.56, 0.24, 0.54)), slate_dark, Vector3(0.0, 1.94, 0.20))
	_add_carved_rune_eyes(body_grp, 0.19, 2.20, 0.52, 0.095, ice_eye, socket)
	_add_angry_brows(body_grp, 0.20, 2.34, 0.55, Vector3(0.32, 0.10, 0.14), glacial_slate, 0.40)

	# Crown of huge glowing translucent cyan quartz crystals
	MatLib.add_mesh(body_grp, MatLib.cyl(0.025, 0.16, 0.68, 6), quartz_glass, Vector3(0.0, 2.74, 0.08), Vector3(-0.10, 0.0, 0.0), Vector3.ONE, false)
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.02, 0.13, 0.54, 6), quartz_solid, Vector3(side * 0.26, 2.66, 0.06), Vector3(-0.14, 0.0, -side * 0.34))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.016, 0.10, 0.42, 6), quartz_glass, Vector3(side * 0.40, 2.52, -0.04), Vector3(-0.20, 0.0, -side * 0.56), Vector3.ONE, false)

	# Giant frost-rune carved stone obelisk hoisted on right shoulder!
	var obelisk: Node3D = Node3D.new()
	obelisk.name = "FrostObelisk"
	obelisk.position = Vector3(1.16, 2.22, 0.08)
	obelisk.rotation = Vector3(0.22, 0.0, -0.42)
	MatLib.add_mesh(obelisk, MatLib.cyl(0.26, 0.38, 1.32, 4), slate_dark, Vector3(0.0, 0.08, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	MatLib.add_mesh(obelisk, MatLib.cyl(0.20, 0.30, 1.18, 4), glacial_slate, Vector3(0.0, 0.10, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	# Glowing frost-rune rings & vertical carved rune inlay
	MatLib.add_mesh(obelisk, MatLib.torus(0.28, 0.35, 16, 6), ice_eye, Vector3(0.0, 0.36, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(obelisk, MatLib.torus(0.32, 0.39, 16, 6), ice_eye, Vector3(0.0, -0.22, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(obelisk, MatLib.box(Vector3(0.09, 0.96, 0.52)), ice_eye, Vector3(0.0, 0.08, 0.0), Vector3.ZERO, Vector3.ONE, false)
	# Floating radiant crystal apex atop the obelisk
	MatLib.add_mesh(obelisk, MatLib.octa(0.28), quartz_glass, Vector3(0.0, 0.92, 0.0), Vector3.ZERO, Vector3(0.95, 1.55, 0.95), false)
	MatLib.add_mesh(obelisk, MatLib.octa(0.18), quartz_solid, Vector3(0.0, 0.92, 0.0), Vector3(0.0, PI * 0.25, 0.0), Vector3(0.85, 1.45, 0.85))
	body_grp.add_child(obelisk)


## 10. boss_paladin — ☀️ 曜金太阳神石像 (Radiant Sun-Stone Idol)
static func _build_enemy_boss_paladin(body_grp: Node3D) -> void:
	var ivory_stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.90, 0.82), {
		"outline": true,
		"outline_width": 0.026,
		"sss_strength": 0.18,
		"rim_strength": 0.46,
		"specular_strength": 0.28,
	})
	var obsidian_temple: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.16, 0.24), {
		"outline": true,
		"outline_width": 0.024,
		"rim_color": Color(1.0, 0.84, 0.34),
		"rim_strength": 0.48,
		"specular_strength": 0.68,
		"specular_shininess": 60.0,
	})
	var brushed_gold: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.82, 0.24), {
		"outline": true,
		"outline_width": 0.020,
		"rim_strength": 0.68,
		"sss_strength": 0.10,
		"specular_strength": 0.86,
		"specular_shininess": 70.0,
	})
	var sun_radiant: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.94, 0.48), {
		"emission": Color(1.0, 0.84, 0.22),
		"emission_strength": 1.65,
		"specular_strength": 0.88,
		"specular_shininess": 72.0,
	})
	var socket: ShaderMaterial = MatLib.make_toon_mat(Color(0.10, 0.07, 0.14))

	# Towering ancient carved ivory-and-obsidian temple stone idol torso
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.16, 1.26, 0.82)), ivory_stone, Vector3(0.0, 1.34, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.74, 1.20, 0.88)), obsidian_temple, Vector3(0.0, 1.30, 0.01))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.24, 0.22, 0.90)), brushed_gold, Vector3(0.0, 0.78, 0.0))
	# Gleaming brushed-gold sun medallion inlaid on chest & belt
	MatLib.add_mesh(body_grp, MatLib.cyl(0.28, 0.28, 0.10, 16), brushed_gold, Vector3(0.0, 1.44, 0.44), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_star_mesh(body_grp, sun_radiant, Vector3(0.0, 1.44, 0.50), 0.22)
	MatLib.add_mesh(body_grp, MatLib.octa(0.14), sun_radiant, Vector3(0.0, 0.78, 0.47), Vector3.ZERO, Vector3(1.1, 1.1, 0.45), false)

	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Stepped temple-column obsidian & ivory legs
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.74, 0.42)), obsidian_temple, Vector3(side * 0.34, 0.37, 0.0))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.42, 0.18, 0.48)), ivory_stone, Vector3(side * 0.34, 0.10, 0.04))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.40, 0.10, 0.46)), brushed_gold, Vector3(side * 0.34, 0.58, 0.0))
		# Sculpted temple shoulder monoliths with brushed-gold sun medallions
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.44, 0.44, 0.56)), ivory_stone, Vector3(side * 0.78, 1.78, 0.0), Vector3(0.0, 0.0, -side * 0.16))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.18, 0.18, 0.10, 14), brushed_gold, Vector3(side * 0.99, 1.78, 0.0), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(body_grp, MatLib.octa(0.10), sun_radiant, Vector3(side * 1.05, 1.78, 0.0), Vector3.ZERO, Vector3(0.45, 1.0, 1.0), false)

	# Carved ancient stone mask head + stepped temple crown + blazing golden sun-eyes!
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.72, 0.78, 0.66)), obsidian_temple, Vector3(0.0, 2.30, 0.04))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.64, 0.68, 0.16)), ivory_stone, Vector3(0.0, 2.30, 0.34))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.84, 0.18, 0.70)), brushed_gold, Vector3(0.0, 2.74, 0.04))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.54, 0.18, 0.52)), ivory_stone, Vector3(0.0, 2.90, 0.04))
	MatLib.add_mesh(body_grp, MatLib.octa(0.16), sun_radiant, Vector3(0.0, 3.08, 0.06), Vector3.ZERO, Vector3(0.95, 1.35, 0.75), false)
	_add_carved_rune_eyes(body_grp, 0.18, 2.34, 0.44, 0.088, sun_radiant, socket)
	_add_angry_brows(body_grp, 0.19, 2.47, 0.47, Vector3(0.28, 0.085, 0.11), brushed_gold, 0.34)
	# Carved golden nose & chin plate on stone mask
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.09, 0.24, 0.12)), brushed_gold, Vector3(0.0, 2.24, 0.44))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.32, 0.10, 0.14)), brushed_gold, Vector3(0.0, 2.02, 0.42))

	# Floating segmented golden sun-stone Halo behind head (exact name "Halo" for rotation!)
	var halo: Node3D = Node3D.new()
	halo.name = "Halo"
	halo.position = Vector3(0.0, 2.58, -0.38)
	for i: int in range(8):
		var ang: float = float(i) * TAU / 8.0
		var seg_mat: Material = brushed_gold if (i % 2 == 0) else ivory_stone
		MatLib.add_mesh(
			halo,
			MatLib.box(Vector3(0.28, 0.11, 0.09)),
			seg_mat,
			Vector3(cos(ang) * 0.66, sin(ang) * 0.66, 0.0),
			Vector3(0.0, 0.0, ang + PI * 0.5)
		)
		MatLib.add_mesh(
			halo,
			MatLib.cyl(0.012, 0.065, 0.28, 4),
			sun_radiant,
			Vector3(cos(ang) * 0.88, sin(ang) * 0.88, 0.0),
			Vector3(0.0, 0.0, ang - PI * 0.5),
			Vector3.ONE,
			false
		)
	body_grp.add_child(halo)

	# Sculpted golden-tipped stone wings (WingL, WingR — exact names for wing-sweep animation!)
	var wing_pairs: Array[Array] = [["WingL", -1.0], ["WingR", 1.0]]
	for pair: Array in wing_pairs:
		var wing: Node3D = Node3D.new()
		wing.name = String(pair[0])
		var side: float = float(pair[1])
		wing.position = Vector3(side * 0.58, 1.68, -0.38)
		# Carved obsidian wing arch spine
		MatLib.add_mesh(wing, MatLib.box(Vector3(0.76, 0.20, 0.14)), obsidian_temple, Vector3(side * 0.34, 0.36, -0.04), Vector3(0.0, -side * 0.20, side * 0.42))
		# 5 layered sculpted stone feather-monoliths tipped with gleaming brushed/radiant gold!
		var feather_specs: Array[Array] = [
			[1.24, 0.24, 0.68, 0.52, 0.42, ivory_stone],
			[1.12, 0.23, 0.60, 0.24, 0.28, obsidian_temple],
			[0.98, 0.22, 0.52, -0.02, 0.14, ivory_stone],
			[0.84, 0.20, 0.44, -0.26, -0.02, obsidian_temple],
			[0.68, 0.18, 0.36, -0.46, -0.16, ivory_stone],
		]
		for spec: Array in feather_specs:
			var f_len: float = float(spec[0])
			var f_h: float = float(spec[1])
			var f_x: float = side * float(spec[2])
			var f_y: float = float(spec[3])
			var f_rz: float = side * float(spec[4])
			var f_mat: Material = spec[5] as Material
			var feather: Node3D = Node3D.new()
			feather.position = Vector3(f_x, f_y, -0.10)
			feather.rotation = Vector3(0.0, -side * 0.22, f_rz)
			MatLib.add_mesh(feather, MatLib.box(Vector3(f_len, f_h, 0.095)), f_mat, Vector3.ZERO)
			# Gleaming golden tip cap flush on the tip of every stone wing pinion!
			MatLib.add_mesh(feather, MatLib.box(Vector3(0.28, f_h * 0.92, 0.105)), brushed_gold, Vector3(side * f_len * 0.48, 0.0, 0.0))
			MatLib.add_mesh(feather, MatLib.octa(0.095), sun_radiant, Vector3(side * (f_len * 0.48 + 0.14), 0.0, 0.0), Vector3.ZERO, Vector3(1.15, 0.72, 0.45), false)
			wing.add_child(feather)
		body_grp.add_child(wing)

	# Carved sun-stone temple shield (left) + colossal radiant golden sun-stone greatsword (right)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.20, 1.46, 0.94)), obsidian_temple, Vector3(-0.96, 1.28, 0.42), Vector3(0.0, 0.35, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.22, 1.20, 0.68)), ivory_stone, Vector3(-0.97, 1.28, 0.43), Vector3(0.0, 0.35, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.28, 0.28, 0.08, 16), brushed_gold, Vector3(-1.08, 1.30, 0.47), Vector3(0.0, 0.35, PI * 0.5))
	MatLib.add_star_mesh(body_grp, sun_radiant, Vector3(-1.14, 1.30, 0.49), 0.26)

	# Colossal radiant golden sun-stone greatsword
	var sword: Node3D = Node3D.new()
	sword.position = Vector3(0.98, 1.32, 0.34)
	sword.rotation = Vector3(0.32, 0.0, -0.06)
	MatLib.add_mesh(sword, MatLib.cyl(0.065, 0.065, 0.52, 8), obsidian_temple, Vector3(0.0, -0.28, 0.0))
	MatLib.add_mesh(sword, MatLib.sphere(0.12, -1.0, 10, 12), sun_radiant, Vector3(0.0, -0.56, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(sword, MatLib.box(Vector3(0.62, 0.16, 0.22)), brushed_gold, Vector3(0.0, 0.0, 0.0))
	MatLib.add_mesh(sword, MatLib.octa(0.13), sun_radiant, Vector3(0.0, 0.0, 0.12), Vector3.ZERO, Vector3(1.0, 1.0, 0.45), false)
	MatLib.add_mesh(sword, MatLib.box(Vector3(0.20, 1.72, 0.36)), obsidian_temple, Vector3(0.0, 0.92, 0.0))
	MatLib.add_mesh(sword, MatLib.box(Vector3(0.23, 1.66, 0.18)), brushed_gold, Vector3(0.0, 0.90, 0.0))
	MatLib.add_mesh(sword, MatLib.box(Vector3(0.25, 1.54, 0.09)), sun_radiant, Vector3(0.0, 0.92, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(sword, MatLib.cyl(0.015, 0.22, 0.44, 4), sun_radiant, Vector3(0.0, 1.98, 0.0), Vector3(0.0, PI * 0.25, 0.0), Vector3(0.65, 1.0, 1.0), false)
	body_grp.add_child(sword)


# ============================================================================
# 16 NEW OVERRUSHED v5.0 LIVING STONE SPIRITS
# ============================================================================

static func _build_enemy_iron_shield(body_grp: Node3D) -> void:
	var stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.50, 0.58), {"outline": true, "outline_width": 0.018})
	var steel: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.88, 0.94), {"outline": true, "outline_width": 0.018, "specular_strength": 0.85, "specular_shininess": 64.0})
	var rivet: ShaderMaterial = MatLib.make_toon_mat(Color(0.32, 0.36, 0.44))
	var eye_m: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.86, 0.26), {"emission": Color(1.0, 0.80, 0.16), "emission_strength": 1.3})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.10, 0.12, 0.16))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.46, -1.0, 6, 8), stone, Vector3(0.0, 0.62, 0.0), Vector3.ZERO, Vector3(1.05, 1.15, 0.95))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.34, 0.40, 0.28, 10), steel, Vector3(0.0, 1.06, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.12, 0.18, 0.34)), steel, Vector3(0.0, 1.24, 0.0))
	_add_carved_rune_eyes(body_grp, 0.14, 0.72, 0.42, 0.055, eye_m, sock)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.74, 0.94, 0.14)), steel, Vector3(-0.34, 0.62, 0.34), Vector3(0.0, 0.28, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.54, 0.72, 0.16)), rivet, Vector3(-0.35, 0.62, 0.35), Vector3(0.0, 0.28, 0.0))
	MatLib.add_mesh(body_grp, MatLib.octa(0.12), eye_m, Vector3(-0.38, 0.62, 0.44), Vector3.ZERO, Vector3(1.0, 1.0, 0.45), false)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.20, 0.28, 0.24)), stone, Vector3(side * 0.20, 0.14, 0.0))


static func _build_enemy_splitter(body_grp: Node3D) -> void:
	var rock: ShaderMaterial = MatLib.make_toon_mat(Color(0.62, 0.46, 0.34), {"outline": true, "outline_width": 0.020})
	var crack: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.66, 0.20), {"emission": Color(1.0, 0.56, 0.14), "emission_strength": 1.45})
	var baby: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 0.58, 0.54), {"outline": true, "outline_width": 0.014})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.08, 0.06))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.60, -1.0, 6, 8), rock, Vector3(0.0, 0.74, 0.0), Vector3.ZERO, Vector3(1.18, 1.04, 1.10))
	# Glowing orange fracture seams
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.22, 0.09, 0.16)), crack, Vector3(0.0, 0.76, 0.0), Vector3(0.0, 0.3, 0.22), Vector3.ONE, false)
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 1.06, 0.16)), crack, Vector3(0.0, 0.76, 0.0), Vector3(0.2, 0.0, -0.18), Vector3.ONE, false)
	# 3 embedded mini pebbles ready to burst out
	MatLib.add_mesh(body_grp, MatLib.sphere(0.20, -1.0, 6, 8), baby, Vector3(-0.44, 1.08, 0.12))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.18, -1.0, 6, 8), baby, Vector3(0.46, 1.02, -0.08))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.19, -1.0, 6, 8), baby, Vector3(0.02, 1.24, -0.14))
	_add_carved_rune_eyes(body_grp, 0.18, 0.72, 0.56, 0.064, crack, sock)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.28, 0.28)), rock, Vector3(side * 0.26, 0.14, 0.0))


static func _build_enemy_burrower(body_grp: Node3D) -> void:
	var dirt_stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.34, 0.24), {"outline": true, "outline_width": 0.018})
	var claw: ShaderMaterial = MatLib.make_toon_mat(Color(0.90, 0.72, 0.42), {"outline": true, "outline_width": 0.015})
	var helm: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.76, 0.20), {"outline": true, "outline_width": 0.016})
	var lamp: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.96, 0.58), {"emission": Color(1.0, 0.90, 0.32), "emission_strength": 1.6})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.12, 0.08, 0.06))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.44, -1.0, 6, 8), dirt_stone, Vector3(0.0, 0.52, 0.0), Vector3.ZERO, Vector3(1.08, 0.95, 1.18))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.06, 0.24, 0.38, 8), claw, Vector3(0.0, 0.50, 0.58), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.32, 0.28, 10, 12), helm, Vector3(0.0, 0.88, 0.04))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.09, 0.09, 0.12, 10), lamp, Vector3(0.0, 0.92, 0.34), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	_add_carved_rune_eyes(body_grp, 0.14, 0.64, 0.42, 0.050, lamp, sock)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.18, 0.14, 0.34)), claw, Vector3(side * 0.46, 0.42, 0.28), Vector3(0.2, -side * 0.3, 0.0))


static func _build_enemy_moss_priest(body_grp: Node3D) -> void:
	var stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.48, 0.44), {"outline": true, "outline_width": 0.018})
	var moss: ShaderMaterial = MatLib.make_toon_mat(Color(0.30, 0.72, 0.36), {"outline": true, "outline_width": 0.016})
	var heal_glow: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 1.0, 0.46), {"emission": Color(0.42, 0.98, 0.34), "emission_strength": 1.65})
	var wood: ShaderMaterial = MatLib.make_toon_mat(Color(0.48, 0.30, 0.16), {"outline": true, "outline_width": 0.014})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.08, 0.14, 0.08))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.32, 0.46, 0.92, 10), stone, Vector3(0.0, 0.50, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.12, 0.44, 0.56, 10), moss, Vector3(0.0, 1.18, -0.04))
	_add_carved_rune_eyes(body_grp, 0.12, 0.84, 0.36, 0.052, heal_glow, sock)
	# Healing druid staff
	MatLib.add_mesh(body_grp, MatLib.cyl(0.045, 0.055, 1.48, 8), wood, Vector3(0.44, 0.78, 0.22), Vector3(0.12, 0.0, -0.08))
	MatLib.add_mesh(body_grp, MatLib.octa(0.18), heal_glow, Vector3(0.49, 1.54, 0.30), Vector3.ZERO, Vector3.ONE, false)


static func _build_enemy_vine_seal(body_grp: Node3D) -> void:
	var dark_jade: ShaderMaterial = MatLib.make_toon_mat(Color(0.26, 0.42, 0.30), {"outline": true, "outline_width": 0.018})
	var vine: ShaderMaterial = MatLib.make_toon_mat(Color(0.36, 0.86, 0.28), {"emission": Color(0.28, 0.84, 0.20), "emission_strength": 0.85, "outline": true, "outline_width": 0.014})
	var eye_m: ShaderMaterial = MatLib.make_toon_mat(Color(0.68, 1.0, 0.32), {"emission": Color(0.56, 1.0, 0.22), "emission_strength": 1.6})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.08, 0.14, 0.08))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.46, -1.0, 6, 8), dark_jade, Vector3(0.0, 0.68, 0.0), Vector3.ZERO, Vector3(0.95, 1.32, 0.95))
	for i: int in range(3):
		MatLib.add_mesh(body_grp, MatLib.torus(0.40, 0.49, 14, 6), vine, Vector3(0.0, 0.38 + float(i) * 0.30, 0.0), Vector3(0.32, float(i) * 0.8, 0.24))
	_add_carved_rune_eyes(body_grp, 0.14, 0.86, 0.42, 0.056, eye_m, sock)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.05, 0.08, 0.65, 8), vine, Vector3(side * 0.48, 0.72, 0.24), Vector3(0.85, 0.0, -side * 0.35))


static func _build_enemy_nest_summoner(body_grp: Node3D) -> void:
	var hive: ShaderMaterial = MatLib.make_toon_mat(Color(0.48, 0.36, 0.56), {"outline": true, "outline_width": 0.020})
	var egg: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.48, 0.84), {"emission": Color(0.92, 0.36, 0.76), "emission_strength": 1.35})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.06, 0.18))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.42, 0.56, 1.12, 10), hive, Vector3(0.0, 0.62, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.34, 0.44, 10, 12), egg, Vector3(0.0, 1.28, 0.0), Vector3.ZERO, Vector3.ONE, false)
	for i: int in range(4):
		var a: float = float(i) * TAU / 4.0
		MatLib.add_mesh(body_grp, MatLib.sphere(0.16, 0.22, 8, 10), egg, Vector3(cos(a) * 0.46, 0.72, sin(a) * 0.46), Vector3.ZERO, Vector3.ONE, false)
	_add_carved_rune_eyes(body_grp, 0.16, 0.84, 0.48, 0.060, egg, sock)


static func _build_enemy_hypno_chime(body_grp: Node3D) -> void:
	var bell_stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.52, 0.36, 0.84), {"outline": true, "outline_width": 0.018})
	var chime_glow: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.70, 1.0), {"emission": Color(0.90, 0.48, 1.0), "emission_strength": 1.6})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.12, 0.06, 0.20))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.18, 0.46, 0.74, 12), bell_stone, Vector3(0.0, 0.38, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.16, -1.0, 10, 12), chime_glow, Vector3(0.0, -0.08, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_carved_rune_eyes(body_grp, 0.14, 0.42, 0.36, 0.056, chime_glow, sock)
	var sp: Node3D = Node3D.new()
	sp.name = "Spinner"
	sp.position = Vector3(0.0, 0.36, 0.0)
	for i: int in range(3):
		var a: float = float(i) * TAU / 3.0
		MatLib.add_mesh(sp, MatLib.octa(0.11), chime_glow, Vector3(cos(a) * 0.64, 0.0, sin(a) * 0.64), Vector3.ZERO, Vector3(0.7, 1.4, 0.7), false)
	body_grp.add_child(sp)


static func _build_enemy_bomber_stone(body_grp: Node3D) -> void:
	var bomb: ShaderMaterial = MatLib.make_toon_mat(Color(0.20, 0.18, 0.24), {"outline": true, "outline_width": 0.020})
	var stripe: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.24, 0.18), {"emission": Color(1.0, 0.22, 0.14), "emission_strength": 1.2})
	var spark: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.90, 0.26), {"emission": Color(1.0, 0.74, 0.12), "emission_strength": 1.85})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.06, 0.04, 0.08))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.48, -1.0, 12, 14), bomb, Vector3(0.0, 0.58, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.42, 0.50, 16, 6), stripe, Vector3(0.0, 0.58, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.08, 0.12, 0.22, 8), bomb, Vector3(0.0, 1.08, 0.0))
	MatLib.add_star_mesh(body_grp, spark, Vector3(0.0, 1.26, 0.0), 0.16)
	_add_carved_rune_eyes(body_grp, 0.15, 0.62, 0.44, 0.056, stripe, sock)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.18, 0.22, 0.22)), bomb, Vector3(side * 0.20, 0.11, 0.0))


static func _build_enemy_frost_runner(body_grp: Node3D) -> void:
	var ice: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.84, 1.0), {"outline": true, "outline_width": 0.016, "specular_strength": 0.88, "specular_shininess": 68.0})
	var crest: ShaderMaterial = MatLib.make_toon_mat(Color(0.88, 0.98, 1.0), {"emission": Color(0.56, 0.92, 1.0), "emission_strength": 1.3})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.08, 0.18, 0.28))
	MatLib.add_mesh(body_grp, MatLib.octa(0.44), ice, Vector3(0.0, 0.52, 0.0), Vector3(0.24, 0.0, 0.0), Vector3(0.88, 0.92, 1.32))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.02, 0.14, 0.46, 5), crest, Vector3(0.0, 0.84, -0.22), Vector3(-0.72, 0.0, 0.0), Vector3.ONE, false)
	_add_carved_rune_eyes(body_grp, 0.12, 0.56, 0.42, 0.048, crest, sock)


static func _build_enemy_frost_mage(body_grp: Node3D) -> void:
	var robe: ShaderMaterial = MatLib.make_toon_mat(Color(0.26, 0.54, 0.86), {"outline": true, "outline_width": 0.018})
	var frost: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.96, 1.0), {"emission": Color(0.48, 0.90, 1.0), "emission_strength": 1.6})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.06, 0.14, 0.26))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.30, 0.48, 0.96, 10), robe, Vector3(0.0, 0.52, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.04, 0.44, 0.66, 8), robe, Vector3(0.0, 1.24, 0.0))
	_add_carved_rune_eyes(body_grp, 0.13, 0.88, 0.36, 0.052, frost, sock)
	MatLib.add_mesh(body_grp, MatLib.cyl(0.04, 0.05, 1.44, 8), frost, Vector3(-0.44, 0.82, 0.22), Vector3(0.10, 0.0, 0.08))
	MatLib.add_mesh(body_grp, MatLib.octa(0.18), frost, Vector3(-0.49, 1.56, 0.28), Vector3.ZERO, Vector3(0.85, 1.35, 0.85), false)


static func _build_enemy_jade_stealth(body_grp: Node3D) -> void:
	var jade: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.26, 0.90, 0.72, 0.68), Color(0.24, 0.96, 0.78), 0.95, true, true)
	var eye_m: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 1.0, 0.92), {"emission": Color(0.42, 1.0, 0.80), "emission_strength": 1.75})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.04, 0.18, 0.14))
	MatLib.add_mesh(body_grp, MatLib.octa(0.46), jade, Vector3(0.0, 0.68, 0.0), Vector3.ZERO, Vector3(0.88, 1.32, 0.88), false)
	MatLib.add_mesh(body_grp, MatLib.cyl(0.04, 0.32, 0.42, 8), jade, Vector3(0.0, 1.18, -0.06), Vector3(-0.18, 0.0, 0.0), Vector3.ONE, false)
	_add_carved_rune_eyes(body_grp, 0.12, 0.74, 0.34, 0.052, eye_m, sock)


static func _build_enemy_gravity_golem(body_grp: Node3D) -> void:
	var mono: ShaderMaterial = MatLib.make_toon_mat(Color(0.34, 0.24, 0.48), {"outline": true, "outline_width": 0.020})
	var rune: ShaderMaterial = MatLib.make_toon_mat(Color(0.80, 0.44, 1.0), {"emission": Color(0.74, 0.32, 1.0), "emission_strength": 1.65})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.10, 0.04, 0.16))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.86, 1.24, 0.72)), mono, Vector3(0.0, 0.84, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.56, 0.46, 0.56)), mono, Vector3(0.0, 1.56, 0.04))
	_add_carved_rune_eyes(body_grp, 0.15, 1.56, 0.34, 0.060, rune, sock)
	var sp: Node3D = Node3D.new()
	sp.name = "Spinner"
	sp.position = Vector3(0.0, 0.92, 0.0)
	MatLib.add_mesh(sp, MatLib.torus(0.72, 0.80, 18, 6), rune, Vector3.ZERO, Vector3(0.45, 0.0, 0.25), Vector3.ONE, false)
	body_grp.add_child(sp)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.26, 0.34, 0.30)), mono, Vector3(side * 0.26, 0.17, 0.0))


static func _build_enemy_coffin_golem(body_grp: Node3D) -> void:
	var tomb: ShaderMaterial = MatLib.make_toon_mat(Color(0.32, 0.28, 0.38), {"outline": true, "outline_width": 0.020})
	var trim: ShaderMaterial = MatLib.make_toon_mat(Color(0.78, 0.68, 0.44), {"outline": true, "outline_width": 0.015})
	var seam: ShaderMaterial = MatLib.make_toon_mat(Color(0.44, 0.90, 1.0), {"emission": Color(0.34, 0.84, 1.0), "emission_strength": 1.6})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.08, 0.06, 0.12))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.84, 1.48, 0.66)), tomb, Vector3(0.0, 0.94, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.92, 0.14, 0.74)), trim, Vector3(0.0, 1.68, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.92, 0.14, 0.74)), trim, Vector3(0.0, 0.28, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 1.24, 0.70)), seam, Vector3(0.0, 0.94, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_carved_rune_eyes(body_grp, 0.16, 1.26, 0.36, 0.062, seam, sock)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.28, 0.28)), tomb, Vector3(side * 0.24, 0.14, 0.0))


static func _build_enemy_emp_imp(body_grp: Node3D) -> void:
	var core: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.42, 0.64), {"outline": true, "outline_width": 0.018})
	var volt: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.90, 0.22), {"emission": Color(1.0, 0.84, 0.14), "emission_strength": 1.75})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.06, 0.10, 0.18))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.40, -1.0, 12, 14), core, Vector3(0.0, 0.36, 0.0))
	_add_carved_rune_eyes(body_grp, 0.14, 0.40, 0.36, 0.056, volt, sock)
	var sp: Node3D = Node3D.new()
	sp.name = "Spinner"
	sp.position = Vector3(0.0, 0.36, 0.0)
	MatLib.add_mesh(sp, MatLib.torus(0.54, 0.62, 16, 6), volt, Vector3.ZERO, Vector3(0.55, 0.0, 0.35), Vector3.ONE, false)
	MatLib.add_mesh(sp, MatLib.torus(0.54, 0.62, 16, 6), volt, Vector3.ZERO, Vector3(-0.55, 0.5, -0.35), Vector3.ONE, false)
	body_grp.add_child(sp)


static func _build_enemy_aegis_guard(body_grp: Node3D) -> void:
	var gold_stone: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.74, 0.42), {"outline": true, "outline_width": 0.020, "specular_strength": 0.80})
	var halo_m: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.96, 0.60), {"emission": Color(1.0, 0.88, 0.32), "emission_strength": 1.6})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.14, 0.06))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.78, 1.12, 0.64)), gold_stone, Vector3(0.0, 0.82, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.36, -1.0, 10, 12), gold_stone, Vector3(0.0, 1.52, 0.02))
	_add_carved_rune_eyes(body_grp, 0.14, 1.54, 0.34, 0.056, halo_m, sock)
	var sp: Node3D = Node3D.new()
	sp.name = "Spinner"
	sp.position = Vector3(0.0, 1.02, 0.0)
	for i: int in range(3):
		var a: float = float(i) * TAU / 3.0
		MatLib.add_mesh(sp, MatLib.box(Vector3(0.28, 0.52, 0.08)), halo_m, Vector3(cos(a) * 0.72, 0.0, sin(a) * 0.72), Vector3(0.0, -a + PI * 0.5, 0.0), Vector3.ONE, false)
	body_grp.add_child(sp)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.32, 0.28)), gold_stone, Vector3(side * 0.24, 0.16, 0.0))


static func _build_enemy_magma_driller(body_grp: Node3D) -> void:
	var obsi: ShaderMaterial = MatLib.make_toon_mat(Color(0.26, 0.14, 0.14), {"outline": true, "outline_width": 0.022})
	var magma: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.44, 0.12), {"emission": Color(1.0, 0.36, 0.08), "emission_strength": 1.7})
	var steel: ShaderMaterial = MatLib.make_toon_mat(Color(0.78, 0.72, 0.64), {"outline": true, "outline_width": 0.018})
	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.10, 0.04, 0.04))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.68, -1.0, 6, 8), obsi, Vector3(0.0, 0.84, -0.10), Vector3.ZERO, Vector3(1.18, 1.15, 1.18))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.96, 0.16, 0.96)), magma, Vector3(0.0, 0.86, -0.10), Vector3(0.0, 0.4, 0.18), Vector3.ONE, false)
	_add_carved_rune_eyes(body_grp, 0.20, 1.06, 0.56, 0.068, magma, sock)
	var sp: Node3D = Node3D.new()
	sp.name = "Spinner"
	sp.position = Vector3(0.0, 0.66, 0.78)
	MatLib.add_mesh(sp, MatLib.cyl(0.04, 0.38, 0.92, 8), steel, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(sp, MatLib.torus(0.24, 0.32, 12, 6), magma, Vector3(0.0, 0.0, -0.14), Vector3.ZERO, Vector3.ONE, false)
	body_grp.add_child(sp)
	for side: float in [-1.0, 1.0]:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.30, 0.36, 0.34)), obsi, Vector3(side * 0.34, 0.18, -0.06))


# ============================================================================
# v6.0 CC0 SCULPTED 3D STONE SPIRIT BUILDERS (KayKit + Kenney CC0)
# ============================================================================

static func _build_cc0_enemy(kind: String, body_grp: Node3D) -> bool:
	if not AssetLib.has_model("rock_a"):
		return false

	var sock: ShaderMaterial = MatLib.make_toon_mat(Color(0.08, 0.08, 0.12))
	var eye_amber: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.22), {"emission": Color(1.0, 0.74, 0.14), "emission_strength": 1.65})
	var eye_cyan: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.96, 1.0), {"emission": Color(0.28, 0.92, 1.0), "emission_strength": 1.75})
	var eye_red: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.30, 0.18), {"emission": Color(1.0, 0.24, 0.10), "emission_strength": 1.75})
	var eye_green: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 1.0, 0.42), {"emission": Color(0.32, 0.98, 0.28), "emission_strength": 1.65})
	var eye_violet: ShaderMaterial = MatLib.make_toon_mat(Color(0.90, 0.54, 1.0), {"emission": Color(0.84, 0.38, 1.0), "emission_strength": 1.70})

	match kind:
		"grunt":
			var m: Node3D = AssetLib.spawn("rock_a", 0.92, {"tint": Color(0.76, 0.84, 0.82)})
			if m == null:
				return false
			body_grp.add_child(m)
			var flw: Node3D = AssetLib.spawn("flower_yellow", 0.36)
			if flw != null:
				flw.position = Vector3(0.06, 0.80, -0.04)
				body_grp.add_child(flw)
			_add_carved_rune_eyes(body_grp, 0.14, 0.52, 0.42, 0.056, eye_amber, sock)
			return true

		"iron_shield":
			var m: Node3D = AssetLib.spawn("rock_b", 1.12, {"tint": Color(0.68, 0.74, 0.86)})
			if m == null:
				return false
			body_grp.add_child(m)
			var sh: Node3D = AssetLib.spawn("gravestone", 1.05, {"tint": Color(0.92, 0.96, 1.05)})
			if sh != null:
				sh.position = Vector3(-0.34, 0.08, 0.42)
				sh.rotation.y = 0.28
				body_grp.add_child(sh)
			_add_carved_rune_eyes(body_grp, 0.15, 0.68, 0.46, 0.058, eye_amber, sock)
			return true

		"splitter":
			var m: Node3D = AssetLib.spawn("td_rocks_large", 1.24, {"tint": Color(1.05, 0.72, 0.54), "emission": Color(1.0, 0.48, 0.14), "emission_energy": 0.28})
			if m == null:
				return false
			body_grp.add_child(m)
			var mini: Node3D = AssetLib.spawn("rock_c", 0.46, {"tint": Color(0.86, 0.82, 0.76)})
			if mini != null:
				mini.position = Vector3(0.0, 1.06, -0.05)
				body_grp.add_child(mini)
			_add_carved_rune_eyes(body_grp, 0.18, 0.70, 0.54, 0.064, eye_amber, sock)
			return true

		"burrower":
			var m: Node3D = AssetLib.spawn("rock_d", 0.98, {"tint": Color(0.76, 0.58, 0.42)})
			if m == null:
				return false
			body_grp.add_child(m)
			var drill_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.76, 0.36), {"outline": true, "outline_width": 0.014, "specular_strength": 0.80})
			MatLib.add_mesh(body_grp, MatLib.cyl(0.05, 0.26, 0.46, 8), drill_mat, Vector3(0.0, 0.46, 0.56), Vector3(PI * 0.5, 0.0, 0.0))
			_add_carved_rune_eyes(body_grp, 0.14, 0.62, 0.44, 0.054, eye_amber, sock)
			return true

		"moss_priest":
			var m: Node3D = AssetLib.spawn("stone_column", 1.38, {"tint": Color(0.56, 0.84, 0.58)})
			if m == null:
				return false
			body_grp.add_child(m)
			var mush: Node3D = AssetLib.spawn("mushroom_red", 0.42)
			if mush != null:
				mush.position = Vector3(0.0, 1.28, 0.0)
				body_grp.add_child(mush)
			MatLib.add_mesh(body_grp, MatLib.octa(0.18), eye_green, Vector3(0.46, 1.46, 0.24), Vector3.ZERO, Vector3.ONE, false)
			_add_carved_rune_eyes(body_grp, 0.14, 0.88, 0.38, 0.056, eye_green, sock)
			return true

		"vine_seal":
			var m: Node3D = AssetLib.spawn("nature_rock_tall_a", 1.36, {"tint": Color(0.42, 0.74, 0.48)})
			if m == null:
				return false
			body_grp.add_child(m)
			var vine_m: ShaderMaterial = MatLib.make_toon_mat(Color(0.38, 0.92, 0.28), {"emission": Color(0.28, 0.86, 0.20), "emission_strength": 0.90})
			for i: int in range(3):
				MatLib.add_mesh(body_grp, MatLib.torus(0.38, 0.46, 14, 6), vine_m, Vector3(0.0, 0.36 + float(i) * 0.32, 0.0), Vector3(0.28, float(i) * 0.8, 0.22))
			_add_carved_rune_eyes(body_grp, 0.15, 0.84, 0.44, 0.058, eye_green, sock)
			return true

		"nest_summoner":
			var m: Node3D = AssetLib.spawn("nature_rock_c", 1.34, {"tint": Color(0.74, 0.52, 0.88)})
			if m == null:
				return false
			body_grp.add_child(m)
			var cr: Node3D = AssetLib.spawn("crystal_large", 0.72, {"tint": Color(1.0, 0.46, 0.86), "emission": Color(0.95, 0.36, 0.80), "emission_energy": 0.65})
			if cr != null:
				cr.position = Vector3(0.0, 1.05, 0.0)
				body_grp.add_child(cr)
			_add_carved_rune_eyes(body_grp, 0.16, 0.82, 0.48, 0.060, eye_violet, sock)
			return true

		"hypno_chime":
			var m: Node3D = AssetLib.spawn("ufo_a", 0.92, {"tint": Color(0.84, 0.56, 1.05), "emission": Color(0.76, 0.38, 1.0), "emission_energy": 0.36})
			if m == null:
				return false
			body_grp.add_child(m)
			_add_carved_rune_eyes(body_grp, 0.16, 0.46, 0.42, 0.058, eye_violet, sock)
			var sp: Node3D = Node3D.new()
			sp.name = "Spinner"
			sp.position = Vector3(0.0, 0.42, 0.0)
			for i: int in range(3):
				var a: float = float(i) * TAU / 3.0
				MatLib.add_mesh(sp, MatLib.octa(0.11), eye_violet, Vector3(cos(a) * 0.68, 0.0, sin(a) * 0.68), Vector3.ZERO, Vector3(0.75, 1.4, 0.75), false)
			body_grp.add_child(sp)
			return true

		"bomber_stone":
			var m: Node3D = AssetLib.spawn("boulder_ammo", 1.04, {"tint": Color(0.32, 0.28, 0.36)})
			if m == null:
				return false
			body_grp.add_child(m)
			var fuse: Node3D = AssetLib.spawn("fire_basket", 0.54, {"tint": Color(1.0, 0.52, 0.22), "emission": Color(1.0, 0.40, 0.12), "emission_energy": 0.75})
			if fuse != null:
				fuse.position = Vector3(0.0, 0.88, 0.0)
				body_grp.add_child(fuse)
			MatLib.add_mesh(body_grp, MatLib.torus(0.44, 0.52, 16, 6), eye_red, Vector3(0.0, 0.54, 0.0), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
			_add_carved_rune_eyes(body_grp, 0.16, 0.58, 0.48, 0.058, eye_red, sock)
			return true

		"frost_runner":
			var m: Node3D = AssetLib.spawn("snow_crystal_large", 1.02, {"tint": Color(0.46, 0.80, 0.96), "emission": Color(0.20, 0.64, 0.88), "emission_energy": 0.28})
			if m == null:
				return false
			body_grp.add_child(m)
			_add_carved_rune_eyes(body_grp, 0.13, 0.56, 0.38, 0.052, eye_cyan, sock)
			return true

		"frost_mage":
			var m: Node3D = AssetLib.spawn("snow_rocks_large", 1.24, {"tint": Color(0.46, 0.68, 0.92)})
			if m == null:
				return false
			body_grp.add_child(m)
			var spire: Node3D = AssetLib.spawn("snow_crystal_large", 0.68, {"tint": Color(0.52, 0.84, 0.98), "emission": Color(0.24, 0.72, 0.92), "emission_energy": 0.35})
			if spire != null:
				spire.position = Vector3(-0.42, 0.88, 0.22)
				body_grp.add_child(spire)
			_add_carved_rune_eyes(body_grp, 0.15, 0.78, 0.48, 0.056, eye_cyan, sock)
			return true

		"jade_stealth":
			var m: Node3D = AssetLib.spawn("crystal_large", 1.18, {"tint": Color(0.32, 0.98, 0.78), "emission": Color(0.24, 0.94, 0.72), "emission_energy": 0.52})
			if m == null:
				return false
			body_grp.add_child(m)
			_add_carved_rune_eyes(body_grp, 0.13, 0.68, 0.38, 0.054, eye_green, sock)
			return true

		"gravity_golem":
			var m: Node3D = AssetLib.spawn("altar_stone", 1.56, {"tint": Color(0.52, 0.36, 0.74)})
			if m == null:
				return false
			body_grp.add_child(m)
			_add_carved_rune_eyes(body_grp, 0.18, 1.24, 0.46, 0.064, eye_violet, sock)
			var sp: Node3D = Node3D.new()
			sp.name = "Spinner"
			sp.position = Vector3(0.0, 0.92, 0.0)
			MatLib.add_mesh(sp, MatLib.torus(0.74, 0.82, 18, 6), eye_violet, Vector3.ZERO, Vector3(0.45, 0.0, 0.25), Vector3.ONE, false)
			body_grp.add_child(sp)
			return true

		"coffin_golem":
			var m: Node3D = AssetLib.spawn("coffin", 1.66, {"tint": Color(0.52, 0.48, 0.64)})
			if m == null:
				return false
			# Stand coffin upright as a walking stone sarcophagus
			m.rotation.x = -PI * 0.5
			m.position = Vector3(0.0, 0.86, 0.0)
			body_grp.add_child(m)
			MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 1.18, 0.56)), eye_cyan, Vector3(0.0, 0.92, 0.06), Vector3.ZERO, Vector3.ONE, false)
			_add_carved_rune_eyes(body_grp, 0.16, 1.22, 0.40, 0.064, eye_cyan, sock)
			return true

		"emp_imp":
			var m: Node3D = AssetLib.spawn("ufo_b", 0.96, {"tint": Color(0.46, 0.72, 1.05), "emission": Color(1.0, 0.84, 0.18), "emission_energy": 0.35})
			if m == null:
				return false
			body_grp.add_child(m)
			_add_carved_rune_eyes(body_grp, 0.15, 0.44, 0.42, 0.058, eye_amber, sock)
			var sp: Node3D = Node3D.new()
			sp.name = "Spinner"
			sp.position = Vector3(0.0, 0.42, 0.0)
			MatLib.add_mesh(sp, MatLib.torus(0.56, 0.64, 16, 6), eye_amber, Vector3.ZERO, Vector3(0.55, 0.0, 0.35), Vector3.ONE, false)
			MatLib.add_mesh(sp, MatLib.torus(0.56, 0.64, 16, 6), eye_cyan, Vector3.ZERO, Vector3(-0.55, 0.5, -0.35), Vector3.ONE, false)
			body_grp.add_child(sp)
			return true

		"aegis_guard":
			var m: Node3D = AssetLib.spawn("altar_stone", 1.54, {"tint": Color(1.08, 0.94, 0.56), "emission": Color(1.0, 0.82, 0.24), "emission_energy": 0.22})
			if m == null:
				return false
			body_grp.add_child(m)
			_add_carved_rune_eyes(body_grp, 0.16, 1.22, 0.46, 0.060, eye_amber, sock)
			var sp: Node3D = Node3D.new()
			sp.name = "Spinner"
			sp.position = Vector3(0.0, 0.98, 0.0)
			for i: int in range(3):
				var a: float = float(i) * TAU / 3.0
				MatLib.add_mesh(sp, MatLib.box(Vector3(0.28, 0.52, 0.08)), eye_amber, Vector3(cos(a) * 0.74, 0.0, sin(a) * 0.74), Vector3(0.0, -a + PI * 0.5, 0.0), Vector3.ONE, false)
			body_grp.add_child(sp)
			return true

		"magma_driller":
			var m: Node3D = AssetLib.spawn("nature_rock_tall_c", 1.62, {"tint": Color(0.46, 0.24, 0.24), "emission": Color(1.0, 0.36, 0.08), "emission_energy": 0.45})
			if m == null:
				return false
			body_grp.add_child(m)
			_add_carved_rune_eyes(body_grp, 0.20, 1.12, 0.54, 0.068, eye_red, sock)
			var sp: Node3D = Node3D.new()
			sp.name = "Spinner"
			sp.position = Vector3(0.0, 0.68, 0.76)
			var steel_m: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.80, 0.74), {"outline": true, "outline_width": 0.016})
			MatLib.add_mesh(sp, MatLib.cyl(0.04, 0.38, 0.92, 8), steel_m, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
			MatLib.add_mesh(sp, MatLib.torus(0.24, 0.32, 12, 6), eye_red, Vector3(0.0, 0.0, -0.14), Vector3.ZERO, Vector3.ONE, false)
			body_grp.add_child(sp)
			return true

		"knight":
			var m: Node3D = AssetLib.spawn("tower_base_yellow", 1.42, {"tint": Color(0.36, 0.38, 0.46)})
			if m == null:
				return false
			body_grp.add_child(m)
			var sh: Node3D = AssetLib.spawn("gravestone", 1.24, {"tint": Color(0.54, 0.58, 0.68)})
			if sh != null:
				sh.position = Vector3(-0.42, 0.06, 0.46)
				sh.rotation.y = 0.25
				body_grp.add_child(sh)
			var br: Node3D = AssetLib.spawn("fire_basket", 0.50, {"emission": Color(1.0, 0.42, 0.12), "emission_energy": 0.60})
			if br != null:
				br.position = Vector3(0.0, 1.32, 0.0)
				body_grp.add_child(br)
			_add_carved_rune_eyes(body_grp, 0.18, 0.96, 0.52, 0.064, eye_red, sock)
			return true

		"arson":
			var m: Node3D = AssetLib.spawn("rock_e", 1.10, {"tint": Color(0.36, 0.22, 0.22), "emission": Color(1.0, 0.34, 0.08), "emission_energy": 0.42})
			if m == null:
				return false
			body_grp.add_child(m)
			var crown: Node3D = AssetLib.spawn("fire_basket", 0.62, {"emission": Color(1.0, 0.48, 0.12), "emission_energy": 0.85})
			if crown != null:
				crown.name = "EmberCrown"
				crown.position = Vector3(0.0, 0.92, 0.0)
				body_grp.add_child(crown)
			var orb: Node3D = Node3D.new()
			orb.name = "MagmaOrb"
			orb.position = Vector3(0.46, 0.72, 0.26)
			MatLib.add_mesh(orb, MatLib.octa(0.18), eye_red, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
			body_grp.add_child(orb)
			_add_carved_rune_eyes(body_grp, 0.15, 0.66, 0.46, 0.056, eye_red, sock)
			return true

		"poacher":
			var m: Node3D = AssetLib.spawn("rock_c", 1.12, {"tint": Color(0.46, 0.62, 0.96)})
			if m == null:
				return false
			body_grp.add_child(m)
			var red_m: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.22, 0.22), {"outline": true, "outline_width": 0.014})
			var blue_m: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.54, 1.0), {"outline": true, "outline_width": 0.014})
			MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.16, 0.42, 0.16)), red_m, Vector3(-0.22, 1.18, 0.0))
			MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.16, 0.42, 0.16)), blue_m, Vector3(0.22, 1.18, 0.0))
			var spk: Node3D = Node3D.new()
			spk.name = "MagnetSparks"
			spk.position = Vector3(0.0, 1.38, 0.0)
			MatLib.add_mesh(spk, MatLib.octa(0.14), eye_cyan, Vector3.ZERO, Vector3.ZERO, Vector3(1.6, 0.6, 0.6), false)
			body_grp.add_child(spk)
			_add_carved_rune_eyes(body_grp, 0.15, 0.68, 0.46, 0.056, eye_cyan, sock)
			return true

		"balloon":
			var m: Node3D = AssetLib.spawn("ufo_c", 0.96, {"tint": Color(0.86, 0.52, 1.05), "emission": Color(0.76, 0.34, 1.0), "emission_energy": 0.38})
			if m == null:
				return false
			body_grp.add_child(m)
			var core: Node3D = AssetLib.spawn("crystal_large", 0.72, {"tint": Color(0.94, 0.62, 1.05), "emission": Color(0.84, 0.42, 1.0), "emission_energy": 0.55})
			if core != null:
				core.name = "CrystalCore"
				core.position = Vector3(0.0, 0.52, 0.0)
				body_grp.add_child(core)
			var orbit: Node3D = Node3D.new()
			orbit.name = "ShardOrbit"
			orbit.position = Vector3(0.0, 0.52, 0.0)
			for i: int in range(4):
				var a: float = float(i) * TAU / 4.0
				var sh_n: Node3D = Node3D.new()
				sh_n.position = Vector3(cos(a) * 0.74, 0.0, sin(a) * 0.74)
				sh_n.set_meta("base_y", 0.0)
				MatLib.add_mesh(sh_n, MatLib.octa(0.13), eye_violet, Vector3.ZERO, Vector3.ZERO, Vector3(0.7, 1.45, 0.7), false)
				orbit.add_child(sh_n)
			body_grp.add_child(orbit)
			_add_carved_rune_eyes(body_grp, 0.16, 0.48, 0.44, 0.058, eye_violet, sock)
			return true

		"boar":
			var m: Node3D = AssetLib.spawn("boulder_ammo", 1.24, {"tint": Color(0.72, 0.66, 0.62), "scale_vec": Vector3(1.12, 0.94, 1.24)})
			if m == null:
				return false
			body_grp.add_child(m)
			var tusk_m: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.92, 0.80), {"outline": true, "outline_width": 0.014})
			for side: float in [-1.0, 1.0]:
				MatLib.add_mesh(body_grp, MatLib.cyl(0.02, 0.13, 0.52, 6), tusk_m, Vector3(side * 0.38, 0.42, 0.62), Vector3(1.05, side * 0.25, 0.0))
			_add_carved_rune_eyes(body_grp, 0.20, 0.68, 0.62, 0.066, eye_red, sock)
			return true

		"gem_pebble":
			var m: Node3D = AssetLib.spawn("crystal_large", 1.06, {"tint": Color(0.42, 0.94, 1.08), "emission": Color(0.28, 0.88, 1.0), "emission_energy": 0.75})
			if m == null:
				return false
			m.name = "GemCluster"
			body_grp.add_child(m)
			var spks: Node3D = Node3D.new()
			spks.name = "GemSparkles"
			spks.position = Vector3(0.0, 0.72, 0.0)
			for i: int in range(3):
				var a: float = float(i) * TAU / 3.0
				var st_n: Node3D = Node3D.new()
				st_n.position = Vector3(cos(a) * 0.58, 0.0, sin(a) * 0.58)
				MatLib.add_star_mesh(st_n, eye_amber, Vector3.ZERO, 0.11)
				spks.add_child(st_n)
			body_grp.add_child(spks)
			_add_carved_rune_eyes(body_grp, 0.14, 0.54, 0.36, 0.054, eye_amber, sock)
			return true

		"boss":
			var m: Node3D = AssetLib.spawn("mountain_trees", 2.38, {"tint": Color(0.84, 0.90, 0.82)})
			if m == null:
				return false
			body_grp.add_child(m)
			var crown_r: Node3D = AssetLib.spawn("td_rocks_large", 1.15, {"tint": Color(0.76, 0.74, 0.64)})
			if crown_r != null:
				crown_r.position = Vector3(0.0, 1.25, 0.18)
				body_grp.add_child(crown_r)
			for pair: Array in [["ClawL", -1.0], ["ClawR", 1.0]]:
				var claw: Node3D = Node3D.new()
				claw.name = String(pair[0])
				var side: float = float(pair[1])
				claw.position = Vector3(side * 1.12, 1.26, 0.24)
				var fist: Node3D = AssetLib.spawn("boulder_ammo", 0.88, {"tint": Color(0.68, 0.74, 0.68)})
				if fist != null:
					fist.position = Vector3(side * 0.14, -0.58, 0.62)
					claw.add_child(fist)
				body_grp.add_child(claw)
			_add_carved_rune_eyes(body_grp, 0.30, 1.66, 0.88, 0.11, eye_amber, sock)
			return true

		"boss_frost":
			var m: Node3D = AssetLib.spawn("snow_rocks_large", 2.48, {"tint": Color(0.56, 0.74, 0.92), "max_width": 2.45})
			if m == null:
				return false
			body_grp.add_child(m)
			for side: float in [-1.0, 1.0]:
				var sh_c: Node3D = AssetLib.spawn("snow_crystal_large", 1.18, {"tint": Color(0.42, 0.82, 0.96), "emission": Color(0.18, 0.62, 0.88), "emission_energy": 0.32, "max_width": 1.15})
				if sh_c != null:
					sh_c.position = Vector3(side * 0.96, 1.38, -0.04)
					sh_c.rotation.z = -side * 0.34
					body_grp.add_child(sh_c)
			var obelisk: Node3D = Node3D.new()
			obelisk.name = "FrostObelisk"
			obelisk.position = Vector3(1.16, 2.02, 0.08)
			obelisk.rotation = Vector3(0.22, 0.0, -0.42)
			var col_m: Node3D = AssetLib.spawn("stone_column", 1.48, {"tint": Color(0.62, 0.86, 1.08), "emission": Color(0.28, 0.86, 1.0), "emission_energy": 0.35})
			if col_m != null:
				obelisk.add_child(col_m)
			body_grp.add_child(obelisk)
			_add_carved_rune_eyes(body_grp, 0.28, 1.88, 0.88, 0.11, eye_cyan, sock)
			return true

		"boss_paladin":
			var m: Node3D = AssetLib.spawn("church_blue", 2.74, {"tint": Color(1.08, 0.98, 0.78), "emission": Color(1.0, 0.84, 0.28), "emission_energy": 0.24})
			if m == null:
				return false
			body_grp.add_child(m)
			var halo: Node3D = Node3D.new()
			halo.name = "Halo"
			halo.position = Vector3(0.0, 2.52, -0.42)
			for i: int in range(8):
				var ang: float = float(i) * TAU / 8.0
				MatLib.add_mesh(halo, MatLib.box(Vector3(0.30, 0.12, 0.09)), eye_amber, Vector3(cos(ang) * 0.72, sin(ang) * 0.72, 0.0), Vector3(0.0, 0.0, ang + PI * 0.5), Vector3.ONE, false)
			body_grp.add_child(halo)
			for pair: Array in [["WingL", -1.0], ["WingR", 1.0]]:
				var wing: Node3D = Node3D.new()
				wing.name = String(pair[0])
				var side: float = float(pair[1])
				wing.position = Vector3(side * 0.72, 1.62, -0.36)
				for fi: int in range(4):
					var flen: float = 1.25 - float(fi) * 0.18
					MatLib.add_mesh(wing, MatLib.box(Vector3(flen, 0.22, 0.10)), eye_amber, Vector3(side * flen * 0.52, 0.42 - float(fi) * 0.26, -0.06), Vector3(0.0, -side * 0.20, side * (0.36 - float(fi) * 0.14)))
				body_grp.add_child(wing)
			_add_carved_rune_eyes(body_grp, 0.28, 2.02, 0.90, 0.11, eye_amber, sock)
			return true

	return false
