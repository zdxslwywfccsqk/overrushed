class_name CritterModels
extends RefCounted
## Procedural 3D model builders and animation controllers for all 6 Nintendo
## Kingdom Rush miniature village architectural defense towers.
## Includes Acorn Slingshot Watchtower (frog), Chili Mortar Hearth Cannon (dragon),
## Frost-Acid Alchemy Tower (slime), Windmill Tesla Spire (hedgehog), Royal Coin
## Vault Cannon (greedfrog), Oak Palisade Barricade (turtle), Lv.2/Lv.3 upgrade
## crowns, heavy co-op lifting handles, and elemental hazard/overdrive VFX.

const MatLib = preload("res://src/rendering/material_library.gd")
const AssetLib = preload("res://src/rendering/asset_library.gd")


# === PUBLIC API ===

## Builds a complete 3D architectural defense tower node for `kind` with all
## required gameplay child nodes (`BodyGroup`, `CrownLv2`, `CrownLv3`,
## `FireGroup`, `IceCube`, `ComboAura`, `AimRing`, `Bar`, `Tag`).
static func create_critter_node(kind: String) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Critter_%s" % kind
	root.set_meta("kind", kind)

	MatLib.add_contact_shadow(root, 0.62)

	# Miniature color-coded cobblestone-and-brass village turf plinth for pad-mounted towers
	if kind != "turtle":
		var base_r: float = 0.78 if (kind == "dragon" or kind == "greedfrog") else 0.70
		var base_col: Color = _tower_signature_color(kind)
		var base_trim: Node3D = _build_base_trim(base_r, base_col)
		base_trim.name = "BaseTrim"
		root.add_child(base_trim)

	var body_grp: Node3D = Node3D.new()
	body_grp.name = "BodyGroup"
	root.add_child(body_grp)

	var crown_y: float = 1.50
	var bar_y: float = 2.00
	var tag_y: float = 2.30

	match kind:
		"frog":
			if not _build_cc0_tower(root, body_grp, "frog"):
				_build_tower_slingshot(body_grp)
			crown_y = 2.32
			bar_y = 2.72
			tag_y = 2.98
		"dragon":
			if not _build_cc0_tower(root, body_grp, "dragon"):
				_build_tower_mortar(body_grp)
			crown_y = 2.24
			bar_y = 2.66
			tag_y = 2.92
		"slime":
			if not _build_cc0_tower(root, body_grp, "slime"):
				_build_tower_alchemy(root, body_grp)
			crown_y = 2.34
			bar_y = 2.74
			tag_y = 2.98
		"hedgehog":
			if not _build_cc0_tower(root, body_grp, "hedgehog"):
				_build_tower_tesla(body_grp)
			crown_y = 2.66
			bar_y = 3.04
			tag_y = 3.30
		"greedfrog":
			if not _build_cc0_tower(root, body_grp, "greedfrog"):
				_build_tower_vault_cannon(body_grp)
			crown_y = 2.24
			bar_y = 2.66
			tag_y = 2.92
		"turtle":
			if not _build_cc0_tower(root, body_grp, "turtle"):
				_build_tower_palisade(root, body_grp)
			crown_y = 2.18
			bar_y = 2.58
			tag_y = 2.86
		_:
			if not _build_cc0_tower(root, body_grp, "frog"):
				_build_tower_slingshot(body_grp)

	# Upgrade Crowns (Lv.2 Silver-Gold Pennant & Star Ring / Lv.3 Grand Royal Golden Crown & Ruby Finial)
	var crown2: Node3D = _build_crown_lv2()
	crown2.name = "CrownLv2"
	crown2.position = Vector3(0.0, crown_y, 0.0)
	crown2.set_meta("base_y", crown_y)
	crown2.visible = false
	body_grp.add_child(crown2)

	var crown3: Node3D = _build_crown_lv3()
	crown3.name = "CrownLv3"
	crown3.position = Vector3(0.0, crown_y + 0.04, 0.0)
	crown3.set_meta("base_y", crown_y + 0.04)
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
		var r: float = 0.44
		MatLib.add_mesh(
			fire_grp,
			MatLib.cyl(0.015, 0.12, 0.52, 8),
			f_outer,
			Vector3(cos(ang) * r, 0.62, sin(ang) * r),
			Vector3(sin(ang) * 0.18, 0.0, -cos(ang) * 0.18),
			Vector3.ONE,
			false
		)
		MatLib.add_mesh(
			fire_grp,
			MatLib.cyl(0.010, 0.075, 0.36, 8),
			f_inner,
			Vector3(cos(ang) * (r * 0.72), 0.68, sin(ang) * (r * 0.72)),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
	root.add_child(fire_grp)

	# IceCube (frozen hazard VFX — translucent glossy crystal encasement)
	var ice_cube: Node3D = Node3D.new()
	ice_cube.name = "IceCube"
	ice_cube.visible = false
	var ice_mat: StandardMaterial3D = MatLib.make_alpha_mat(
		Color(0.58, 0.92, 1.0, 0.54),
		Color(0.36, 0.84, 1.0),
		0.45,
		false,
		true
	)
	var ice_rim: StandardMaterial3D = MatLib.make_alpha_mat(
		Color(0.86, 0.98, 1.0, 0.82),
		Color(0.70, 0.96, 1.0),
		0.85,
		true,
		false
	)
	MatLib.add_mesh(ice_cube, MatLib.box(Vector3(1.22, 1.38, 1.22)), ice_mat, Vector3(0.0, 0.69, 0.0), Vector3(0.0, 0.12, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(ice_cube, MatLib.box(Vector3(0.36, 0.36, 0.36)), ice_rim, Vector3(-0.38, 1.24, 0.32), Vector3(0.4, 0.5, 0.3), Vector3.ONE, false)
	MatLib.add_mesh(ice_cube, MatLib.box(Vector3(0.28, 0.28, 0.28)), ice_rim, Vector3(0.40, 0.26, -0.36), Vector3(-0.3, 0.4, 0.2), Vector3.ONE, false)
	root.add_child(ice_cube)

	# SealGroup (Stone Vine seal VFX — glowing emerald-moss stone vines entangling the tower!)
	var seal_grp: Node3D = Node3D.new()
	seal_grp.name = "SealGroup"
	seal_grp.visible = false
	var vine_mat: ShaderMaterial = MatLib.make_toon_mat(
		Color(0.24, 0.78, 0.28),
		{"outline": true, "outline_width": 0.014, "emission": Color(0.20, 0.72, 0.24), "emission_strength": 0.65}
	)
	MatLib.add_mesh(seal_grp, MatLib.torus(0.56, 0.66, 20, 8), vine_mat, Vector3(0.0, 0.42, 0.0), Vector3(0.28, 0.0, 0.18), Vector3.ONE, false)
	MatLib.add_mesh(seal_grp, MatLib.torus(0.50, 0.60, 20, 8), vine_mat, Vector3(0.0, 0.86, 0.0), Vector3(-0.30, 0.4, -0.22), Vector3.ONE, false)
	MatLib.add_mesh(seal_grp, MatLib.torus(0.42, 0.52, 18, 8), vine_mat, Vector3(0.0, 1.22, 0.0), Vector3(0.18, -0.5, 0.24), Vector3.ONE, false)
	root.add_child(seal_grp)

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
	MatLib.add_mesh(combo_aura, MatLib.torus(0.68, 0.78, 24, 8), ca_gold, Vector3(0.0, 0.18, 0.0), Vector3(0.18, 0.0, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(combo_aura, MatLib.torus(0.64, 0.73, 24, 8), ca_pink, Vector3(0.0, 0.62, 0.0), Vector3(-0.35, 0.0, 0.25), Vector3.ONE, false)
	for i: int in range(4):
		var ang: float = float(i) * PI * 0.5
		MatLib.add_star_mesh(combo_aura, ca_star, Vector3(cos(ang) * 0.74, 0.70 + float(i % 2) * 0.30, sin(ang) * 0.74), 0.095)
	root.add_child(combo_aura)

	# AimRing (ground targeting / selection ring)
	var aim_ring: Node3D = MatLib.make_ground_ring(0.76, 0.09, Color(1.0, 0.88, 0.30, 0.85), 1.0)
	aim_ring.name = "AimRing"
	aim_ring.visible = false
	root.add_child(aim_ring)

	# 3D Ammo / HP / Hazard Bar
	var bar: Node3D = MatLib.make_3d_bar(1.15, 0.14, Color(0.46, 0.92, 0.58))
	bar.name = "Bar"
	bar.position = Vector3(0.0, bar_y, 0.0)
	root.add_child(bar)

	# 3D Tag kept permanently hidden (zero pixelated 3D text; feedback via 3D rings, bars & 2D HUD)
	var tag: Label3D = MatLib.make_label3d("", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 0.0085)
	tag.name = "Tag"
	tag.position = Vector3(0.0, tag_y, 0.0)
	tag.visible = false
	root.add_child(tag)

	return root


## Animates a tower node each frame: rotating `TurretHead` toward aim, tactile
## recoil kickback, dynamic alchemy color shifting, Tesla coil plasma animation,
## chimney smoke bob, palisade bell ringing, upgrade crowns, and status VFX.
static func animate_critter(node: Node3D, c: Dictionary, dt: float, t: float, upgrade_cost: int) -> void:
	if node == null:
		return
	var body_grp: Node3D = node.get_node_or_null("BodyGroup") as Node3D
	if body_grp == null:
		return

	var kind: String = str(c.get("kind", c.get("type", node.get_meta("kind", "frog"))))
	var lv: int = int(c.get("level", c.get("lv", 1)))
	var id_phase: float = float(c.get("id", 0)) * 0.7

	# Lv.1 - Lv.5 progressive architectural scale & animated royal crowns
	var lv_scale: float = 1.0 + clampi(lv - 1, 0, 4) * 0.08
	var crown2: Node3D = body_grp.get_node_or_null("CrownLv2") as Node3D
	var crown3: Node3D = body_grp.get_node_or_null("CrownLv3") as Node3D
	if crown2 != null:
		crown2.visible = (lv == 2)
		if crown2.visible:
			crown2.rotation.y = t * 1.15 + id_phase
			var base_y2: float = float(crown2.get_meta("base_y", crown2.position.y))
			crown2.position.y = base_y2 + sin(t * 3.0 + id_phase) * 0.028
	if crown3 != null:
		crown3.visible = (lv >= 3)
		if crown3.visible:
			var c_spin: float = 1.05 if lv == 3 else (1.42 if lv == 4 else 1.88)
			var c_scale: float = 1.0 if lv == 3 else (1.16 if lv == 4 else 1.32)
			crown3.rotation.y = t * c_spin + id_phase
			crown3.scale = Vector3.ONE * c_scale
			var base_y3: float = float(crown3.get_meta("base_y", crown3.position.y))
			crown3.position.y = base_y3 + sin(t * 3.2 + id_phase) * 0.032

	# Aim yaw rotation — swivel evolved BranchVisual TurretHead first, else BaseTowerGroup TurretHead
	var bv_active: Node3D = body_grp.get_node_or_null("BranchVisual") as Node3D
	var base_grp_n: Node3D = body_grp.get_node_or_null("BaseTowerGroup") as Node3D
	var turret_head: Node3D = null
	if bv_active != null:
		turret_head = bv_active.get_node_or_null("TurretHead") as Node3D
	if turret_head == null and base_grp_n != null and base_grp_n.visible:
		turret_head = base_grp_n.get_node_or_null("TurretHead") as Node3D
	if turret_head == null:
		turret_head = body_grp.get_node_or_null("TurretHead") as Node3D
	var has_aim: bool = false
	var target_yaw: float = turret_head.rotation.y if turret_head != null else body_grp.rotation.y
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
		if turret_head != null:
			turret_head.rotation.y = lerp_angle(turret_head.rotation.y, target_yaw, clampf(dt * 14.0, 0.0, 1.0))
		elif kind != "turtle" and kind != "slime" and kind != "hedgehog":
			body_grp.rotation.y = lerp_angle(body_grp.rotation.y, target_yaw, clampf(dt * 12.0, 0.0, 1.0))

	# Crisp architectural recoil kickback & subtle toybox pop
	var recoil: float = clampf(float(c.get("recoil", c.get("fire_anim", 0.0))), 0.0, 1.0)
	var sx: float = lv_scale * (1.0 + recoil * 0.09)
	var sy: float = lv_scale * (1.0 - recoil * 0.08)
	var sz: float = lv_scale * (1.0 + recoil * 0.09)
	body_grp.scale = Vector3(sx, sy, sz)
	body_grp.position = Vector3.ZERO

	if turret_head != null:
		var base_ty: float = float(turret_head.get_meta("base_y", turret_head.position.y))
		var yaw: float = turret_head.rotation.y
		var kick: float = recoil * 0.13
		turret_head.position = Vector3(-sin(yaw) * kick, base_ty + recoil * 0.03, -cos(yaw) * kick)
		var pouch: Node3D = turret_head.get_node_or_null("SlingshotPouch") as Node3D
		if pouch != null:
			pouch.position.z = -0.18 + recoil * 0.24

	# Dragon mortar chimney smoke puffs gentle rise & bob
	if kind == "dragon":
		var smoke: Node3D = body_grp.get_node_or_null("SmokePuffs") as Node3D
		if smoke != null:
			smoke.position.y = sin(t * 2.8 + id_phase) * 0.038
			smoke.rotation.y = sin(t * 1.4 + id_phase) * 0.15

	# Slime Alchemy Tower — dynamic Frost-Cyan / Acid-Lime / Combo Purple-Gold crystal tank & rotating spires
	if kind == "slime":
		var star_core: Node3D = body_grp.get_node_or_null("StarCore") as Node3D
		if star_core != null:
			star_core.rotation.y = t * 1.90 + id_phase
			star_core.position.y = 1.12 + sin(t * 3.0 + id_phase) * 0.035
		if node.has_meta("slime_mat") and node.has_meta("slime_core_mat"):
			var smat: StandardMaterial3D = node.get_meta("slime_mat") as StandardMaterial3D
			var cmat: StandardMaterial3D = node.get_meta("slime_core_mat") as StandardMaterial3D
			var spire_mat: StandardMaterial3D = (
				node.get_meta("slime_crystal_mat") as StandardMaterial3D
				if node.has_meta("slime_crystal_mat")
				else null
			)
			var mode: String = str(c.get("mode", c.get("element", c.get("ammo_type", "frost")))).to_lower()
			var is_combo_s: bool = (
				bool(c.get("combo", c.get("overdrive", float(c.get("combo_t", 0.0)) > 0.0)))
				or mode == "combo"
			)
			if is_combo_s:
				smat.albedo_color = Color(0.76, 0.34, 1.0, 0.72)
				smat.emission = Color(1.0, 0.76, 0.24)
				smat.emission_energy_multiplier = 0.88
				cmat.albedo_color = Color(1.0, 0.86, 0.28, 0.82)
				cmat.emission = Color(1.0, 0.82, 0.22)
				cmat.emission_energy_multiplier = 1.10
				if spire_mat != null:
					spire_mat.albedo_color = Color(0.96, 0.76, 1.0, 0.88)
					spire_mat.emission = Color(1.0, 0.78, 0.26)
			elif mode.contains("acid") or mode.contains("berry") or mode.contains("poison"):
				smat.albedo_color = Color(0.46, 0.96, 0.24, 0.70)
				smat.emission = Color(0.42, 0.92, 0.18)
				smat.emission_energy_multiplier = 0.58
				cmat.albedo_color = Color(0.80, 1.0, 0.40, 0.78)
				cmat.emission = Color(0.68, 1.0, 0.28)
				cmat.emission_energy_multiplier = 0.85
				if spire_mat != null:
					spire_mat.albedo_color = Color(0.74, 1.0, 0.44, 0.86)
					spire_mat.emission = Color(0.56, 0.98, 0.24)
			else:
				smat.albedo_color = Color(0.28, 0.88, 1.0, 0.68)
				smat.emission = Color(0.22, 0.82, 1.0)
				smat.emission_energy_multiplier = 0.48
				cmat.albedo_color = Color(0.72, 0.97, 1.0, 0.74)
				cmat.emission = Color(0.46, 0.92, 1.0)
				cmat.emission_energy_multiplier = 0.78
				if spire_mat != null:
					spire_mat.albedo_color = Color(0.76, 0.97, 1.0, 0.86)
					spire_mat.emission = Color(0.44, 0.92, 1.0)

	# Hedgehog Windmill Tesla Spire — levitating golden plasma orb, crackling arcs & windmill vane
	if kind == "hedgehog":
		var orb: Node3D = body_grp.get_node_or_null("TeslaOrb") as Node3D
		if orb != null:
			orb.position.y = 1.40 + sin(t * 4.6 + id_phase) * 0.032
			var op: float = 1.0 + sin(t * 9.0 + id_phase) * 0.07 + recoil * 0.22
			orb.scale = Vector3.ONE * op
		var sparks: Node3D = body_grp.get_node_or_null("SparkRings") as Node3D
		if sparks == null and base_grp_n != null:
			sparks = base_grp_n.get_node_or_null("SparkRings") as Node3D
		if sparks != null:
			sparks.rotation.y = t * (4.2 + recoil * 8.0) + id_phase
			sparks.rotation.x = sin(t * 3.1 + id_phase) * 0.35
		var vane: Node3D = body_grp.get_node_or_null("WindVane") as Node3D
		if vane != null:
			vane.rotation.z = t * (2.2 + recoil * 5.0) + id_phase

	# Greedfrog Royal Vault — spinning giant golden coin beacon above the roof
	if kind == "greedfrog":
		var vcoin: Node3D = body_grp.get_node_or_null("VaultCoin") as Node3D
		if vcoin == null and base_grp_n != null:
			vcoin = base_grp_n.get_node_or_null("VaultCoin") as Node3D
		if vcoin != null:
			vcoin.rotation.y = t * 2.6 + id_phase
			vcoin.position.y = 2.48 + sin(t * 3.4 + id_phase) * 0.08

	# Turtle Oak Palisade Barricade — brass alarm bell swing
	if kind == "turtle" and node.has_meta("bell_cup"):
		var bell_cup: Node3D = node.get_meta("bell_cup") as Node3D
		var ring_t: float = float(c.get("ring_t", c.get("bell_t", 0.0)))
		var is_grumpy: bool = bool(c.get("grumpy", false))
		if ring_t > 0.01 or is_grumpy:
			bell_cup.rotation.z = sin(t * 34.0 + id_phase) * 0.46
		else:
			bell_cup.rotation.z = lerpf(bell_cup.rotation.z, sin(t * 2.2 + id_phase) * 0.04, clampf(dt * 8.0, 0.0, 1.0))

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

	var sealed: bool = float(c.get("sealed_timer", 0.0)) > 0.0
	var seal_grp: Node3D = node.get_node_or_null("SealGroup") as Node3D
	if seal_grp != null:
		seal_grp.visible = sealed
		if sealed:
			seal_grp.rotation.y = sin(t * 3.0) * 0.16
			seal_grp.scale = Vector3.ONE * (0.98 + sin(t * 7.5) * 0.04)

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

	# Dynamic 3D Branch Architectural Evolution Visuals (10 completely transformed ultimate towers!)
	var branch_id: String = String(c.get("branch", ""))
	if branch_id != "":
		var cur_b: String = String(node.get_meta("branch_visual_id", ""))
		if cur_b != branch_id:
			var old_bv: Node = body_grp.get_node_or_null("BranchVisual")
			if old_bv != null:
				old_bv.queue_free()
			var bg: Node3D = body_grp.get_node_or_null("BaseTowerGroup") as Node3D
			if bg != null:
				bg.visible = false
			var old_trim: Node = node.get_node_or_null("BaseTrim")
			if old_trim != null:
				old_trim.queue_free()
				var new_trim: Node3D = _build_base_trim(0.86, _branch_signature_color(branch_id))
				new_trim.name = "BaseTrim"
				node.add_child(new_trim)
			var bv: Node3D = _build_branch_visual(branch_id)
			bv.name = "BranchVisual"
			body_grp.add_child(bv)
			node.set_meta("branch_visual_id", branch_id)
		var bv_node: Node3D = body_grp.get_node_or_null("BranchVisual") as Node3D
		if bv_node != null:
			_animate_branch_visual(bv_node, branch_id, c, t, id_phase)

	# Keep 3D Tag permanently hidden (zero pixelated 3D text)
	var tag: Label3D = node.get_node_or_null("Tag") as Label3D
	if tag != null:
		tag.visible = false
		if upgrade_cost < 0:
			tag.text = ""


# === ARCHITECTURAL PLINTH, UPGRADE CROWNS & LIFTING HANDLES ===

static func _tower_signature_color(kind: String) -> Color:
	match kind:
		"frog":
			return Color(0.18, 0.88, 0.34) # Emerald Archer Green
		"hedgehog":
			return Color(0.22, 0.74, 1.0) # Electric Arcane Cyan-Blue
		"dragon":
			return Color(1.0, 0.28, 0.14) # Blazing Artillery Crimson
		"greedfrog":
			return Color(1.0, 0.84, 0.12) # Royal Treasury Gold
		"turtle":
			return Color(0.96, 0.58, 0.16) # Warm Fortress Amber
		"slime":
			return Color(0.26, 0.96, 0.86) # Frost-Mint Alchemy Teal
	return Color(0.34, 0.74, 0.32)


static func _branch_signature_color(branch_id: String) -> Color:
	match branch_id:
		"crossbow":
			return Color(0.12, 0.96, 0.42) # Neon Forest Emerald
		"beehive":
			return Color(1.0, 0.76, 0.08) # Warm Golden Honey
		"railgun":
			return Color(0.46, 0.40, 1.0) # Electric Storm Violet-Blue
		"alchemy_mill":
			return Color(0.16, 0.98, 0.74) # Radiant Mint-Acid Teal
		"lava_hearth":
			return Color(1.0, 0.26, 0.05) # Molten Volcanic Magma
		"steam_boiler":
			return Color(0.46, 0.90, 1.0) # Crisp Pressurized Ice-Steel
		"ironwood_fort":
			return Color(0.84, 0.90, 1.0) # Armored Steel-Silver
		"militia_camp":
			return Color(1.0, 0.28, 0.34) # Crimson Animal Vanguard
		"gold_meteor":
			return Color(1.0, 0.66, 0.06) # Blazing Solar Meteor Gold
		"lucky_treasury":
			return Color(0.98, 0.34, 0.94) # Neon Jackpot Magenta
	return Color(1.0, 0.84, 0.20)


## Builds the beveled stone-and-signature-color miniature diorama foundation collar.
static func _build_base_trim(radius: float, accent_col: Color = Color(0.34, 0.74, 0.32)) -> Node3D:
	var base: Node3D = Node3D.new()
	base.position = Vector3(0.0, 0.042, 0.0)
	var stone_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.78, 0.74, 0.68), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.14,
		"specular_strength": 0.24,
	})
	var ring_mat: ShaderMaterial = MatLib.make_toon_mat(accent_col, {
		"emission": accent_col,
		"emission_strength": 0.42,
		"specular_strength": 0.68,
		"specular_shininess": 56.0,
	})
	var turf_mat: ShaderMaterial = MatLib.make_toon_mat(accent_col.darkened(0.20), {
		"sss_strength": 0.24,
		"specular_strength": 0.10,
	})
	MatLib.add_mesh(base, MatLib.cyl(radius * 1.04, radius * 1.14, 0.075, 8), stone_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(base, MatLib.torus(radius * 0.96, radius * 1.12, 24, 8), ring_mat, Vector3(0.0, 0.028, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0), false)
	MatLib.add_mesh(base, MatLib.cyl(radius * 0.92, radius * 0.95, 0.030, 16), turf_mat, Vector3(0.0, 0.034, 0.0), Vector3.ZERO, Vector3.ONE, false)
	return base


## Builds Lv.2 Upgrade Badge: crisp Silver-Gold Pennant & Star Ring.
static func _build_crown_lv2() -> Node3D:
	var c: Node3D = Node3D.new()
	var silver_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.90, 0.94, 0.98), {
		"outline": true,
		"outline_width": 0.013,
		"emission": Color(0.78, 0.88, 1.0),
		"emission_strength": 0.28,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.24), {
		"outline": true,
		"outline_width": 0.013,
		"emission": Color(1.0, 0.80, 0.20),
		"emission_strength": 0.48,
		"specular_strength": 0.82,
		"specular_shininess": 66.0,
	})
	var pennant_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.56, 0.96), {
		"outline": true,
		"outline_width": 0.012,
		"emission": Color(0.20, 0.60, 1.0),
		"emission_strength": 0.35,
		"specular_strength": 0.40,
	})
	# Crisp silver outer ring + gold inner bezel
	MatLib.add_mesh(c, MatLib.torus(0.20, 0.27, 22, 8), silver_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.72, 1.0), false)
	MatLib.add_mesh(c, MatLib.torus(0.16, 0.20, 20, 8), gold_mat, Vector3(0.0, 0.022, 0.0), Vector3.ZERO, Vector3(1.0, 0.65, 1.0), false)
	# 4 gleaming golden stars perched at cardinal compass points
	for i: int in range(4):
		var ang: float = float(i) * PI * 0.5
		MatLib.add_star_mesh(c, gold_mat, Vector3(cos(ang) * 0.24, 0.075, sin(ang) * 0.24), 0.072)
	# Heraldic silver-and-gold pennant mast rising on the +X rim
	MatLib.add_mesh(c, MatLib.cyl(0.018, 0.022, 0.34, 8), silver_mat, Vector3(0.23, 0.18, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(c, MatLib.sphere(0.036, -1.0, 8, 10), gold_mat, Vector3(0.23, 0.36, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(
		c,
		MatLib.prism(Vector3(0.13, 0.24, 0.026)),
		pennant_mat,
		Vector3(0.35, 0.27, 0.0),
		Vector3(0.0, 0.0, -PI * 0.5),
		Vector3.ONE,
		false
	)
	MatLib.add_mesh(
		c,
		MatLib.box(Vector3(0.16, 0.032, 0.032)),
		gold_mat,
		Vector3(0.32, 0.27, 0.0),
		Vector3.ZERO,
		Vector3.ONE,
		false
	)
	return c


## Builds Lv.3 Upgrade Badge: Grand Royal Golden Turret Crown & Ruby Finial.
static func _build_crown_lv3() -> Node3D:
	var c: Node3D = Node3D.new()
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.18), {
		"outline": true,
		"outline_width": 0.015,
		"emission": Color(1.0, 0.78, 0.14),
		"emission_strength": 0.60,
		"specular_strength": 0.86,
		"specular_shininess": 70.0,
	})
	var velvet_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.10, 0.24), {
		"outline": true,
		"outline_width": 0.012,
		"sss_strength": 0.32,
		"specular_strength": 0.22,
	})
	var ruby_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.16, 0.32), {
		"outline": true,
		"outline_width": 0.012,
		"emission": Color(1.0, 0.18, 0.36),
		"emission_strength": 1.15,
		"specular_strength": 0.88,
		"specular_shininess": 72.0,
	})
	# Heavy royal golden turret crown band + crimson velvet inner dome
	MatLib.add_mesh(c, MatLib.torus(0.22, 0.31, 24, 10), gold_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.85, 1.0), false)
	MatLib.add_mesh(c, MatLib.cyl(0.24, 0.26, 0.10, 18), gold_mat, Vector3(0.0, 0.05, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(c, MatLib.sphere(0.21, 0.22, 12, 16), velvet_mat, Vector3(0.0, 0.10, 0.0), Vector3.ZERO, Vector3.ONE, false)
	# 6 tall golden crown spires tipped with glowing ruby orbs
	for i: int in range(6):
		var ang: float = float(i) * TAU / 6.0
		var r: float = 0.25
		MatLib.add_mesh(
			c,
			MatLib.cyl(0.012, 0.068, 0.24, 8),
			gold_mat,
			Vector3(sin(ang) * r, 0.17, cos(ang) * r),
			Vector3(0.16, ang, 0.0),
			Vector3.ONE,
			false
		)
		MatLib.add_mesh(
			c,
			MatLib.sphere(0.044, -1.0, 8, 10),
			ruby_mat,
			Vector3(sin(ang) * (r + 0.02), 0.30, cos(ang) * (r + 0.02)),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
	# Grand Royal Ruby Finial chalice + faceted glowing ruby crystal apex
	MatLib.add_mesh(c, MatLib.cyl(0.085, 0.045, 0.11, 12), gold_mat, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(c, MatLib.octa(0.125), ruby_mat, Vector3(0.0, 0.39, 0.0), Vector3.ZERO, Vector3(0.82, 1.38, 0.82), false)
	MatLib.add_star_mesh(c, gold_mat, Vector3(0.0, 0.56, 0.0), 0.068)
	return c


## Adds sturdy brass-and-oak co-op carry handles to heavy towers (Mortar & Vault Cannon).
static func _add_lifting_handles(parent: Node3D, half_w: float, y_pos: float) -> void:
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.72, 0.24), {
		"outline": true,
		"outline_width": 0.016,
		"rim_strength": 0.55,
		"specular_strength": 0.78,
		"specular_shininess": 62.0,
	})
	var wood_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.54, 0.30, 0.14), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.20,
		"specular_strength": 0.26,
	})
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		var x_base: float = side * half_w
		var x_bar: float = side * (half_w + 0.14)
		MatLib.add_mesh(parent, MatLib.cyl(0.032, 0.032, 0.18, 10), brass_mat, Vector3(x_base + side * 0.06, y_pos, 0.14), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(parent, MatLib.cyl(0.032, 0.032, 0.18, 10), brass_mat, Vector3(x_base + side * 0.06, y_pos, -0.14), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(parent, MatLib.cyl(0.044, 0.044, 0.42, 12), wood_mat, Vector3(x_bar, y_pos, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
		MatLib.add_mesh(parent, MatLib.sphere(0.054, -1.0, 10, 12), brass_mat, Vector3(x_bar, y_pos, 0.20))
		MatLib.add_mesh(parent, MatLib.sphere(0.054, -1.0, 10, 12), brass_mat, Vector3(x_bar, y_pos, -0.20))


# === 6 VILLAGE ARCHITECTURAL DEFENSE TOWERS ===

## 1. `frog` — 橡果弹弓塔 (Acorn Slingshot Watchtower)
## Octagonal stone-and-timber watchtower with emerald-tiled eaves & rotating
## giant sculpted Y-shaped oak slingshot loaded with a glowing emerald acorn.
static func _build_tower_slingshot(body_grp: Node3D) -> void:
	var stone_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.80, 0.72), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.16,
		"specular_strength": 0.20,
	})
	var stone_dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.64, 0.60, 0.54), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.22,
	})
	var oak_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 0.34, 0.16), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.20,
		"specular_strength": 0.36,
		"specular_shininess": 44.0,
	})
	var oak_light_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.72, 0.48, 0.24), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.22,
		"specular_strength": 0.44,
		"specular_shininess": 48.0,
	})
	var emerald_tile_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.16, 0.68, 0.38), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.20,
		"specular_strength": 0.66,
		"specular_shininess": 58.0,
	})
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.95, 0.76, 0.24), {
		"outline": true,
		"outline_width": 0.013,
		"specular_strength": 0.82,
		"specular_shininess": 66.0,
	})
	var band_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.18, 0.24), {
		"outline": true,
		"outline_width": 0.012,
		"sss_strength": 0.26,
		"specular_strength": 0.56,
		"specular_shininess": 52.0,
	})
	var leather_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.22, 0.11), {
		"outline": true,
		"outline_width": 0.013,
		"specular_strength": 0.34,
	})
	var acorn_glow_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.96, 0.48), {
		"outline": true,
		"outline_width": 0.013,
		"emission": Color(0.18, 0.90, 0.42),
		"emission_strength": 0.92,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var dark_slit_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.10, 0.18))

	# Octagonal carved stone foundation plinth + tapered stone-and-plaster watchtower shaft
	MatLib.add_mesh(body_grp, MatLib.cyl(0.48, 0.54, 0.16, 8), stone_dark_mat, Vector3(0.0, 0.10, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.38, 0.44, 0.50, 8), stone_mat, Vector3(0.0, 0.42, 0.0))

	# 4 heavy oak timber corner beams + diagonal village cross-bracing
	for ci: int in range(4):
		var c_ang: float = float(ci) * PI * 0.5 + PI * 0.25
		var cx: float = cos(c_ang) * 0.41
		var cz: float = sin(c_ang) * 0.41
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.095, 0.56, 0.095)), oak_mat, Vector3(cx, 0.42, cz), Vector3(0.0, -c_ang, 0.0))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.032, -1.0, 8, 10), brass_mat, Vector3(cos(c_ang) * 0.45, 0.26, sin(c_ang) * 0.45), Vector3.ZERO, Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.sphere(0.032, -1.0, 8, 10), brass_mat, Vector3(cos(c_ang) * 0.43, 0.56, sin(c_ang) * 0.43), Vector3.ZERO, Vector3.ONE, false)

	# Miniature arched timber watchtower door (+Z) & side arrow-slit embrasures
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.22, 0.30, 0.08)), stone_dark_mat, Vector3(0.0, 0.29, 0.40))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.16, 0.26, 0.06)), oak_mat, Vector3(0.0, 0.27, 0.43))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.024, -1.0, 8, 10), brass_mat, Vector3(0.045, 0.27, 0.465), Vector3.ZERO, Vector3.ONE, false)
	for si: int in range(3):
		var s_ang: float = float(si + 1) * PI * 0.5
		MatLib.add_mesh(
			body_grp,
			MatLib.box(Vector3(0.055, 0.16, 0.04)),
			dark_slit_mat,
			Vector3(sin(s_ang) * 0.40, 0.44, cos(s_ang) * 0.40),
			Vector3(0.0, s_ang, 0.0),
			Vector3.ONE,
			false
		)

	# Emerald-glazed tiled eaves skirt + timber parapet crow's nest deck
	MatLib.add_mesh(body_grp, MatLib.cyl(0.44, 0.58, 0.15, 8), emerald_tile_mat, Vector3(0.0, 0.69, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.49, 0.56, 16, 8), brass_mat, Vector3(0.0, 0.63, 0.0), Vector3.ZERO, Vector3(1.0, 0.42, 1.0), false)
	MatLib.add_mesh(body_grp, MatLib.cyl(0.45, 0.45, 0.06, 8), oak_light_mat, Vector3(0.0, 0.77, 0.0))
	# 8 miniature wooden parapet merlons around the watchtower platform
	for mi: int in range(8):
		var m_ang: float = float(mi) * TAU / 8.0
		MatLib.add_mesh(
			body_grp,
			MatLib.box(Vector3(0.12, 0.11, 0.065)),
			oak_mat,
			Vector3(sin(m_ang) * 0.41, 0.83, cos(m_ang) * 0.41),
			Vector3(0.0, m_ang, 0.0)
		)

	# Rotating TurretHead — giant sculpted Y-shaped oak slingshot facing +Z
	var turret_head: Node3D = Node3D.new()
	turret_head.name = "TurretHead"
	turret_head.position = Vector3(0.0, 0.78, 0.0)
	turret_head.set_meta("base_y", 0.78)
	body_grp.add_child(turret_head)

	# Brass swivel pedestal & oak slingshot stem
	MatLib.add_mesh(turret_head, MatLib.cyl(0.22, 0.26, 0.08, 16), brass_mat, Vector3(0.0, 0.04, 0.0))
	MatLib.add_mesh(turret_head, MatLib.cyl(0.085, 0.105, 0.22, 12), oak_light_mat, Vector3(0.0, 0.17, 0.06))
	MatLib.add_mesh(turret_head, MatLib.torus(0.075, 0.108, 16, 8), brass_mat, Vector3(0.0, 0.25, 0.06))

	# Giant Y-shaped oak fork arms curving outward left (-X) and right (+X)
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		# Lower angled fork branch
		MatLib.add_mesh(
			turret_head,
			MatLib.cyl(0.062, 0.078, 0.30, 12),
			oak_light_mat,
			Vector3(side * 0.14, 0.34, 0.09),
			Vector3(0.12, 0.0, -side * 0.76)
		)
		# Upper vertical fork prong + brass tip ferrule cap
		MatLib.add_mesh(
			turret_head,
			MatLib.cyl(0.056, 0.064, 0.28, 12),
			oak_light_mat,
			Vector3(side * 0.26, 0.52, 0.12),
			Vector3(0.08, 0.0, -side * 0.12)
		)
		MatLib.add_mesh(turret_head, MatLib.cyl(0.066, 0.066, 0.075, 12), brass_mat, Vector3(side * 0.28, 0.62, 0.13))
		MatLib.add_mesh(turret_head, MatLib.sphere(0.064, -1.0, 10, 12), oak_mat, Vector3(side * 0.28, 0.67, 0.13))
		# Taut crimson elastic band stretching from fork tip back to the leather pouch
		MatLib.add_mesh(
			turret_head,
			MatLib.cyl(0.024, 0.024, 0.43, 8),
			band_mat,
			Vector3(side * 0.14, 0.575, -0.025),
			Vector3(1.36, side * 0.73, 0.0)
		)

	# Leather pouch + gleaming glowing emerald acorn/berry loaded in the cup!
	var pouch: Node3D = Node3D.new()
	pouch.name = "SlingshotPouch"
	pouch.position = Vector3(0.0, 0.53, -0.18)
	turret_head.add_child(pouch)

	MatLib.add_mesh(pouch, MatLib.sphere(0.115, 0.16, 10, 14), leather_mat, Vector3(0.0, -0.01, -0.06), Vector3.ZERO, Vector3(1.25, 1.0, 0.58))
	# Glowing emerald acorn berry nestled inside the leather cup
	MatLib.add_mesh(pouch, MatLib.sphere(0.125, 0.24, 12, 16), acorn_glow_mat, Vector3(0.0, 0.02, 0.04), Vector3(0.18, 0.0, 0.0), Vector3(0.95, 1.12, 0.95))
	# Sculpted oak acorn cap & tiny stem
	MatLib.add_mesh(pouch, MatLib.sphere(0.132, 0.11, 10, 14), oak_mat, Vector3(0.0, 0.115, 0.02), Vector3(0.18, 0.0, 0.0))
	MatLib.add_mesh(pouch, MatLib.cyl(0.016, 0.024, 0.075, 8), oak_mat, Vector3(0.0, 0.185, 0.01), Vector3(0.25, 0.0, 0.15))


## 2. `dragon` — 铁锅火炮塔 (Chili Mortar Hearth Cannon)
## Chunky red-brick & carved stone hearth fortress with glowing firebox grate,
## cute smoking brick side chimney, and heavy rotating cast-iron & brass mortar
## cannon banded with gold rivets and a mini red-pepper crest.
static func _build_tower_mortar(body_grp: Node3D) -> void:
	var brick_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.78, 0.26, 0.20), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.18,
		"specular_strength": 0.20,
	})
	var stone_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.72, 0.66), {
		"outline": true,
		"outline_width": 0.016,
		"specular_strength": 0.22,
	})
	var iron_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.20, 0.21, 0.26), {
		"outline": true,
		"outline_width": 0.016,
		"specular_strength": 0.72,
		"specular_shininess": 58.0,
	})
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.78, 0.24), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var wood_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.48, 0.26, 0.13), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.28,
	})
	var firebox_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.50, 0.08), {
		"emission": Color(1.0, 0.44, 0.05),
		"emission_strength": 1.60,
	})
	var chili_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.14, 0.12), {
		"outline": true,
		"outline_width": 0.012,
		"specular_strength": 0.82,
		"specular_shininess": 66.0,
	})
	var stem_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.82, 0.30), {
		"outline": true,
		"outline_width": 0.010,
		"specular_strength": 0.48,
	})
	var smoke_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.93, 0.96), {
		"outline": true,
		"outline_width": 0.011,
		"sss_strength": 0.30,
		"specular_strength": 0.14,
	})

	# Heavy beveled carved-stone bastion plinth + chunky red-brick hearth tower body
	MatLib.add_mesh(body_grp, MatLib.cyl(0.56, 0.62, 0.18, 8), stone_mat, Vector3(0.0, 0.11, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.47, 0.53, 0.52, 8), brick_mat, Vector3(0.0, 0.44, 0.0))
	# Forged iron belly band + 4 stone corner quoins
	MatLib.add_mesh(body_grp, MatLib.torus(0.46, 0.52, 20, 8), iron_mat, Vector3(0.0, 0.46, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))
	for qi: int in range(4):
		var q_ang: float = float(qi) * PI * 0.5 + PI * 0.25
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 0.50, 0.14)), stone_mat, Vector3(cos(q_ang) * 0.46, 0.44, sin(q_ang) * 0.46), Vector3(0.0, -q_ang, 0.0))
		MatLib.add_mesh(body_grp, MatLib.sphere(0.032, -1.0, 8, 10), brass_mat, Vector3(cos(q_ang) * 0.52, 0.46, sin(q_ang) * 0.52), Vector3.ZERO, Vector3.ONE, false)

	# Glowing warm orange furnace firebox grate built into front (+Z) hearth arch
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.36, 0.32, 0.11)), stone_mat, Vector3(0.0, 0.32, 0.47))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.40, 0.065, 0.16)), stone_mat, Vector3(0.0, 0.17, 0.50))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.28, 0.23, 0.07)), firebox_mat, Vector3(0.0, 0.32, 0.50), Vector3.ZERO, Vector3.ONE, false)
	var grate_xs: Array[float] = [-0.085, 0.0, 0.085]
	for gx: float in grate_xs:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.028, 0.25, 0.085)), iron_mat, Vector3(gx, 0.32, 0.515), Vector3.ZERO, Vector3.ONE, false)

	# Cute smoking brick side chimney (-X flank) + stylized bobbing smoke puffs
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.20, 0.68, 0.20)), brick_mat, Vector3(-0.50, 0.56, -0.10))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.25, 0.07, 0.25)), stone_mat, Vector3(-0.50, 0.92, -0.10))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 0.05, 0.14)), iron_mat, Vector3(-0.50, 0.96, -0.10), Vector3.ZERO, Vector3.ONE, false)
	var smoke_puffs: Node3D = Node3D.new()
	smoke_puffs.name = "SmokePuffs"
	MatLib.add_mesh(smoke_puffs, MatLib.sphere(0.088, -1.0, 10, 12), smoke_mat, Vector3(-0.50, 1.07, -0.10), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(smoke_puffs, MatLib.sphere(0.115, -1.0, 10, 12), smoke_mat, Vector3(-0.55, 1.22, -0.13), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(smoke_puffs, MatLib.sphere(0.072, -1.0, 8, 10), smoke_mat, Vector3(-0.46, 1.34, -0.09), Vector3.ZERO, Vector3.ONE, false)
	body_grp.add_child(smoke_puffs)

	# Crenellated sandstone artillery rim + brass turntable gear
	MatLib.add_mesh(body_grp, MatLib.cyl(0.54, 0.50, 0.10, 12), stone_mat, Vector3(0.0, 0.74, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.34, 0.42, 20, 8), brass_mat, Vector3(0.0, 0.80, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0))

	# Twin heavy brass-and-oak co-op lifting handles
	_add_lifting_handles(body_grp, 0.56, 0.42)

	# Rotating TurretHead — heavy gleaming cast-iron & brass mortar cannon facing +Z
	var turret_head: Node3D = Node3D.new()
	turret_head.name = "TurretHead"
	turret_head.position = Vector3(0.0, 0.80, 0.0)
	turret_head.set_meta("base_y", 0.80)
	body_grp.add_child(turret_head)

	# Oak mortar gun carriage + twin spoked iron-and-brass carriage wheels
	MatLib.add_mesh(turret_head, MatLib.box(Vector3(0.46, 0.12, 0.44)), wood_mat, Vector3(0.0, 0.08, -0.02))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(turret_head, MatLib.box(Vector3(0.08, 0.24, 0.36)), wood_mat, Vector3(side * 0.24, 0.22, -0.04))
		MatLib.add_mesh(turret_head, MatLib.torus(0.09, 0.145, 16, 8), iron_mat, Vector3(side * 0.31, 0.16, 0.06), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(turret_head, MatLib.sphere(0.062, -1.0, 10, 12), brass_mat, Vector3(side * 0.32, 0.16, 0.06))

	# Heavy cast-iron mortar barrel pitched upward (~32 deg) toward +Z
	var barrel: Node3D = Node3D.new()
	barrel.position = Vector3(0.0, 0.32, 0.02)
	barrel.rotation = Vector3(-0.56, 0.0, 0.0)
	turret_head.add_child(barrel)

	# Cast-iron pot-bellied mortar cylinder + rounded breech dome & brass cascabel orb
	MatLib.add_mesh(barrel, MatLib.cyl(0.24, 0.27, 0.50, 18), iron_mat, Vector3(0.0, 0.0, 0.14), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(barrel, MatLib.sphere(0.26, -1.0, 14, 18), iron_mat, Vector3(0.0, 0.0, -0.12))
	MatLib.add_mesh(barrel, MatLib.sphere(0.082, -1.0, 10, 12), brass_mat, Vector3(0.0, 0.0, -0.39))

	# Two gleaming brass reinforcing bands studded with gold rivets!
	var band_zs: Array[float] = [-0.02, 0.22]
	for bz: float in band_zs:
		MatLib.add_mesh(barrel, MatLib.torus(0.23, 0.275, 20, 8), brass_mat, Vector3(0.0, 0.0, bz), Vector3(PI * 0.5, 0.0, 0.0))
		for ri: int in range(8):
			var r_ang: float = float(ri) * TAU / 8.0
			MatLib.add_mesh(
				barrel,
				MatLib.sphere(0.028, -1.0, 8, 10),
				brass_mat,
				Vector3(cos(r_ang) * 0.275, sin(r_ang) * 0.275, bz),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)

	# Flared brass muzzle lip + glowing magma ember deep inside the bore!
	MatLib.add_mesh(barrel, MatLib.torus(0.19, 0.275, 20, 10), brass_mat, Vector3(0.0, 0.0, 0.40), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(barrel, MatLib.cyl(0.18, 0.18, 0.06, 16), iron_mat, Vector3(0.0, 0.0, 0.36), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(barrel, MatLib.sphere(0.145, -1.0, 12, 16), firebox_mat, Vector3(0.0, 0.0, 0.36), Vector3.ZERO, Vector3(1.0, 1.0, 0.65), false)

	# Mini red-pepper crest perched proudly on the front of the mortar carriage!
	var chili: Node3D = Node3D.new()
	chili.position = Vector3(0.0, 0.14, 0.26)
	chili.rotation = Vector3(0.18, 0.0, 0.72)
	MatLib.add_mesh(chili, MatLib.cyl(0.016, 0.056, 0.22, 10), chili_mat, Vector3(0.0, -0.05, 0.0))
	MatLib.add_mesh(chili, MatLib.sphere(0.056, -1.0, 10, 12), chili_mat, Vector3(0.0, 0.05, 0.0))
	MatLib.add_mesh(chili, MatLib.cyl(0.014, 0.024, 0.065, 8), stem_mat, Vector3(0.0, 0.105, 0.0), Vector3(0.0, 0.0, -0.25))
	MatLib.add_mesh(chili, MatLib.torus(0.036, 0.052, 12, 6), brass_mat, Vector3(0.0, 0.02, 0.0))
	turret_head.add_child(chili)


## 3. `slime` — 炼金喷泉塔 (Frost-Acid Alchemy Tower)
## Carved warm ivory-stone & brass village alchemy tower with miniature arched
## alcoves, copper spouts, translucent crystal glass tank (`slime_mat` &
## `slime_core_mat` preserved), bubbling cauldron, and rotating crystal spires.
static func _build_tower_alchemy(root: Node3D, body_grp: Node3D) -> void:
	var ivory_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.95, 0.91, 0.82), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.22,
		"specular_strength": 0.24,
	})
	var ivory_trim_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.78, 0.68), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.26,
	})
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.76, 0.26), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.82,
		"specular_shininess": 66.0,
	})
	var copper_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.44, 0.22), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.76,
		"specular_shininess": 60.0,
	})
	var alcove_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.16, 0.14, 0.26))

	# Dynamic translucent crystal glass tank & bubbling core materials (shifted in animate_critter)
	var tank_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.28, 0.88, 1.0, 0.68), Color(0.22, 0.82, 1.0), 0.48, false, false)
	tank_mat.roughness = 0.06
	var core_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.72, 0.97, 1.0, 0.74), Color(0.46, 0.92, 1.0), 0.78, false, false)
	core_mat.roughness = 0.10
	var crystal_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.76, 0.97, 1.0, 0.86), Color(0.44, 0.92, 1.0), 0.95, false, false)
	crystal_mat.roughness = 0.08
	var bubble_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.95, 0.99, 1.0, 0.82), Color(0.88, 0.99, 1.0), 0.72, true, false)

	# Carved ivory-stone foundation & tapered village alchemy tower shaft
	MatLib.add_mesh(body_grp, MatLib.cyl(0.49, 0.55, 0.15, 10), ivory_trim_mat, Vector3(0.0, 0.10, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.36, 0.44, 0.56, 10), ivory_mat, Vector3(0.0, 0.44, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.37, 0.43, 20, 8), brass_mat, Vector3(0.0, 0.22, 0.0), Vector3.ZERO, Vector3(1.0, 0.50, 1.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.33, 0.39, 20, 8), brass_mat, Vector3(0.0, 0.64, 0.0), Vector3.ZERO, Vector3(1.0, 0.50, 1.0))

	# 4 miniature arched alcoves around cardinal faces with recessed glowing reagent vials
	for ai: int in range(4):
		var a_ang: float = float(ai) * PI * 0.5
		var ax: float = sin(a_ang) * 0.39
		var az: float = cos(a_ang) * 0.39
		# Stone arch surround & keystone
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.22, 0.28, 0.06)), ivory_trim_mat, Vector3(ax, 0.42, az), Vector3(0.0, a_ang, 0.0))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.14, 0.21, 0.075)), alcove_mat, Vector3(ax, 0.41, az), Vector3(0.0, a_ang, 0.0), Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.045, 0.10)), brass_mat, Vector3(sin(a_ang) * 0.41, 0.29, cos(a_ang) * 0.41), Vector3(0.0, a_ang, 0.0))
		# Miniature reagent vial tucked inside each alcove
		MatLib.add_mesh(body_grp, MatLib.cyl(0.032, 0.036, 0.11, 8), core_mat, Vector3(sin(a_ang) * 0.42, 0.37, cos(a_ang) * 0.42), Vector3.ZERO, Vector3.ONE, false)

	# Flared ivory-and-copper upper fountain basin collar + 4 curved copper spouts
	MatLib.add_mesh(body_grp, MatLib.cyl(0.47, 0.35, 0.14, 12), ivory_trim_mat, Vector3(0.0, 0.74, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.39, 0.31, 0.18, 16), copper_mat, Vector3(0.0, 0.86, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.34, 0.42, 22, 8), brass_mat, Vector3(0.0, 0.94, 0.0))

	for si: int in range(4):
		var s_ang: float = float(si) * PI * 0.5 + PI * 0.25
		var sx: float = sin(s_ang) * 0.43
		var sz: float = cos(s_ang) * 0.43
		# Angled copper spout pipe + brass nozzle ring
		MatLib.add_mesh(
			body_grp,
			MatLib.cyl(0.036, 0.048, 0.24, 10),
			copper_mat,
			Vector3(sx, 0.86, sz),
			Vector3(1.22, s_ang, 0.0)
		)
		MatLib.add_mesh(
			body_grp,
			MatLib.torus(0.028, 0.048, 12, 6),
			brass_mat,
			Vector3(sin(s_ang) * 0.54, 0.90, cos(s_ang) * 0.54),
			Vector3(1.22, s_ang, 0.0)
		)

	# Translucent glossy crystal glass tank & bubbling cauldron core
	var dome: MeshInstance3D = MatLib.add_mesh(
		body_grp,
		MatLib.sphere(0.36, 0.64, 18, 24),
		tank_mat,
		Vector3(0.0, 1.12, 0.0),
		Vector3.ZERO,
		Vector3(1.02, 0.96, 1.02)
	)
	dome.name = "SlimeDome"
	var core: MeshInstance3D = MatLib.add_mesh(
		body_grp,
		MatLib.sphere(0.22, 0.38, 12, 16),
		core_mat,
		Vector3(0.0, 1.08, 0.0),
		Vector3.ZERO,
		Vector3.ONE,
		false
	)
	core.name = "SlimeCore"

	# Brass alembic dome cap & glass rim ring
	MatLib.add_mesh(body_grp, MatLib.torus(0.14, 0.19, 16, 8), brass_mat, Vector3(0.0, 1.40, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.068, -1.0, 10, 12), brass_mat, Vector3(0.0, 1.46, 0.0))

	# Rising potion bubbles suspended inside the crystal cauldron
	var bubble_specs: Array[Array] = [
		[Vector3(-0.15, 1.04, 0.11), 0.048],
		[Vector3(0.16, 1.16, -0.08), 0.042],
		[Vector3(-0.08, 1.26, -0.10), 0.036],
		[Vector3(0.11, 1.00, 0.14), 0.038],
		[Vector3(0.02, 1.24, 0.14), 0.045],
	]
	for spec: Array in bubble_specs:
		MatLib.add_mesh(body_grp, MatLib.sphere(float(spec[1]), -1.0, 8, 12), bubble_mat, spec[0] as Vector3, Vector3.ZERO, Vector3.ONE, false)

	# Rotating crystal spires carousel (`StarCore`) orbiting the crystal tank!
	var star_core: Node3D = Node3D.new()
	star_core.name = "StarCore"
	star_core.position = Vector3(0.0, 1.12, 0.0)
	body_grp.add_child(star_core)

	MatLib.add_star_mesh(star_core, crystal_mat, Vector3.ZERO, 0.13)
	for ci: int in range(3):
		var c_ang: float = float(ci) * TAU / 3.0
		MatLib.add_mesh(
			star_core,
			MatLib.octa(0.105),
			crystal_mat,
			Vector3(cos(c_ang) * 0.42, 0.06, sin(c_ang) * 0.42),
			Vector3(sin(c_ang) * 0.32, c_ang, -cos(c_ang) * 0.32),
			Vector3(0.58, 1.75, 0.58),
			false
		)

	root.set_meta("slime_mat", tank_mat)
	root.set_meta("slime_core_mat", core_mat)
	root.set_meta("slime_crystal_mat", crystal_mat)


## 4. `hedgehog` — 风车雷电塔 (Windmill Tesla Spire)
## Tall slate-and-timber village tower with riveted copper bands, twin stacked
## horizontal copper Tesla coils, 3 brass lightning prongs, windmill vane, and
## a crackling floating golden plasma orb on top.
static func _build_tower_tesla(body_grp: Node3D) -> void:
	var slate_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.34, 0.42, 0.54), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.12,
		"specular_strength": 0.30,
	})
	var slate_dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.24, 0.30, 0.40), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.32,
	})
	var oak_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.58, 0.36, 0.18), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.20,
		"specular_strength": 0.34,
	})
	var copper_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.86, 0.46, 0.20), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.80,
		"specular_shininess": 64.0,
	})
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.78, 0.24), {
		"outline": true,
		"outline_width": 0.013,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var ceramic_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.92, 0.88), {
		"outline": true,
		"outline_width": 0.013,
		"specular_strength": 0.66,
		"specular_shininess": 58.0,
	})
	var plasma_gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.90, 0.26), {
		"emission": Color(1.0, 0.82, 0.16),
		"emission_strength": 1.85,
		"specular_strength": 0.88,
		"specular_shininess": 72.0,
	})
	var spark_arc_mat: StandardMaterial3D = MatLib.make_alpha_mat(
		Color(1.0, 0.92, 0.38, 0.85),
		Color(1.0, 0.84, 0.20),
		1.65,
		true,
		true
	)

	# Octagonal slate-stone plinth + tall tapered slate-and-timber village tower shaft
	MatLib.add_mesh(body_grp, MatLib.cyl(0.46, 0.54, 0.16, 8), slate_dark_mat, Vector3(0.0, 0.10, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.28, 0.42, 0.68, 8), slate_mat, Vector3(0.0, 0.50, 0.0))

	# 4 oak timber framing ribs hugging the tapered spire
	for ti: int in range(4):
		var t_ang: float = float(ti) * PI * 0.5 + PI * 0.25
		MatLib.add_mesh(
			body_grp,
			MatLib.box(Vector3(0.075, 0.70, 0.075)),
			oak_mat,
			Vector3(sin(t_ang) * 0.35, 0.50, cos(t_ang) * 0.35),
			Vector3(-0.19, t_ang, 0.0)
		)

	# Twin riveted hammered-copper collar bands around the tower shaft
	var band_specs: Array[Array] = [
		[0.30, 0.36, 0.42],
		[0.64, 0.29, 0.35],
	]
	for bspec: Array in band_specs:
		var by: float = float(bspec[0])
		var br_in: float = float(bspec[1])
		var br_out: float = float(bspec[2])
		MatLib.add_mesh(body_grp, MatLib.torus(br_in, br_out, 20, 8), copper_mat, Vector3(0.0, by, 0.0), Vector3.ZERO, Vector3(1.0, 0.65, 1.0))
		for ri: int in range(8):
			var r_ang: float = float(ri) * TAU / 8.0
			MatLib.add_mesh(
				body_grp,
				MatLib.sphere(0.024, -1.0, 8, 10),
				brass_mat,
				Vector3(cos(r_ang) * br_out, by, sin(r_ang) * br_out),
				Vector3.ZERO,
				Vector3.ONE,
				false
			)

	# Village craft windmill rotor mounted on the front (+Z) timber dormer hub!
	MatLib.add_mesh(body_grp, MatLib.cyl(0.06, 0.07, 0.14, 10), oak_mat, Vector3(0.0, 0.52, 0.37), Vector3(PI * 0.5, 0.0, 0.0))
	var wind_vane: Node3D = Node3D.new()
	wind_vane.name = "WindVane"
	wind_vane.position = Vector3(0.0, 0.52, 0.45)
	body_grp.add_child(wind_vane)
	MatLib.add_mesh(wind_vane, MatLib.sphere(0.055, -1.0, 10, 12), brass_mat, Vector3.ZERO)
	for bi: int in range(4):
		var b_ang: float = float(bi) * PI * 0.5
		var bx: float = cos(b_ang) * 0.18
		var by_v: float = sin(b_ang) * 0.18
		MatLib.add_mesh(wind_vane, MatLib.box(Vector3(0.28, 0.032, 0.024)), oak_mat, Vector3(bx, by_v, 0.0), Vector3(0.0, 0.0, b_ang))
		MatLib.add_mesh(wind_vane, MatLib.box(Vector3(0.20, 0.088, 0.014)), ceramic_mat, Vector3(cos(b_ang) * 0.21, sin(b_ang) * 0.21, 0.012), Vector3(0.18, 0.0, b_ang))

	# Flared slate-and-copper insulator platform + central Tesla coil pillar
	MatLib.add_mesh(body_grp, MatLib.cyl(0.40, 0.30, 0.10, 12), slate_dark_mat, Vector3(0.0, 0.85, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.082, 0.105, 0.50, 14), ceramic_mat, Vector3(0.0, 1.12, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.08, 0.125, 16, 8), copper_mat, Vector3(0.0, 1.06, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.075, 0.115, 16, 8), copper_mat, Vector3(0.0, 1.24, 0.0))

	# Twin stacked horizontal copper Tesla coils wrapped around central pillar
	MatLib.add_mesh(body_grp, MatLib.torus(0.22, 0.32, 24, 10), copper_mat, Vector3(0.0, 0.98, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.16, 0.25, 24, 10), copper_mat, Vector3(0.0, 1.17, 0.0))
	for si: int in range(4):
		var s_ang: float = float(si) * PI * 0.5
		MatLib.add_mesh(
			body_grp,
			MatLib.cyl(0.024, 0.024, 0.22, 8),
			brass_mat,
			Vector3(sin(s_ang) * 0.16, 0.98, cos(s_ang) * 0.16),
			Vector3(PI * 0.5, s_ang, 0.0)
		)

	# 3 gleaming brass lightning prongs curving around the floating plasma orb
	for pi: int in range(3):
		var p_ang: float = float(pi) * TAU / 3.0 + PI / 6.0
		MatLib.add_mesh(
			body_grp,
			MatLib.cyl(0.022, 0.036, 0.28, 10),
			brass_mat,
			Vector3(sin(p_ang) * 0.205, 1.32, cos(p_ang) * 0.205),
			Vector3(-0.18, p_ang, 0.0)
		)
		MatLib.add_mesh(
			body_grp,
			MatLib.sphere(0.044, -1.0, 10, 12),
			brass_mat,
			Vector3(sin(p_ang) * 0.18, 1.46, cos(p_ang) * 0.18)
		)

	# Crackling glowing golden plasma orb floating between the 3 brass prongs!
	var orb: MeshInstance3D = MatLib.add_mesh(
		body_grp,
		MatLib.sphere(0.14, -1.0, 14, 18),
		plasma_gold_mat,
		Vector3(0.0, 1.40, 0.0),
		Vector3.ZERO,
		Vector3.ONE,
		false
	)
	orb.name = "TeslaOrb"

	var sparks: Node3D = Node3D.new()
	sparks.name = "SparkRings"
	sparks.position = Vector3(0.0, 1.40, 0.0)
	MatLib.add_mesh(sparks, MatLib.torus(0.19, 0.22, 18, 6), spark_arc_mat, Vector3.ZERO, Vector3(0.55, 0.0, 0.25), Vector3.ONE, false)
	MatLib.add_mesh(sparks, MatLib.torus(0.18, 0.21, 18, 6), spark_arc_mat, Vector3.ZERO, Vector3(-0.48, 0.4, -0.52), Vector3.ONE, false)
	body_grp.add_child(sparks)


## 5. `greedfrog` — 聚宝金炮塔 (Royal Coin Vault Cannon)
## Ornate crimson-and-gold stone treasury fortress with embossed vault-door
## relief, overflowing gold coin stacks around the plinth, and a rotating
## polished-gold royal vault cannon with ruby-velvet trim & embossed coin muzzle.
static func _build_tower_vault_cannon(body_grp: Node3D) -> void:
	var crimson_stone_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.68, 0.14, 0.22), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.22,
		"specular_strength": 0.26,
	})
	var ivory_marble_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.95, 0.90, 0.80), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.34,
	})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.20), {
		"outline": true,
		"outline_width": 0.016,
		"emission": Color(1.0, 0.76, 0.14),
		"emission_strength": 0.32,
		"specular_strength": 0.86,
		"specular_shininess": 70.0,
	})
	var velvet_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.10, 0.24), {
		"outline": true,
		"outline_width": 0.014,
		"sss_strength": 0.34,
		"specular_strength": 0.18,
	})
	var steel_dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.16, 0.24), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.62,
		"specular_shininess": 56.0,
	})
	var ruby_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.18, 0.34), {
		"emission": Color(1.0, 0.20, 0.36),
		"emission_strength": 0.96,
		"specular_strength": 0.86,
		"specular_shininess": 70.0,
	})
	var gem_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.95, 0.56), {
		"emission": Color(0.18, 0.90, 0.50),
		"emission_strength": 0.86,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var bore_glow_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.88, 0.34), {
		"emission": Color(1.0, 0.80, 0.20),
		"emission_strength": 1.35,
	})

	# Grand crimson-and-gold stone treasury fortress base
	MatLib.add_mesh(body_grp, MatLib.cyl(0.58, 0.65, 0.18, 8), ivory_marble_mat, Vector3(0.0, 0.11, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.55, 0.63, 22, 8), gold_mat, Vector3(0.0, 0.19, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.48, 0.54, 0.54, 8), crimson_stone_mat, Vector3(0.0, 0.46, 0.0))

	# 4 fluted royal gold corner pilasters topped with glowing ruby finials
	for pi: int in range(4):
		var p_ang: float = float(pi) * PI * 0.5 + PI * 0.25
		var px: float = cos(p_ang) * 0.49
		var pz: float = sin(p_ang) * 0.49
		MatLib.add_mesh(body_grp, MatLib.cyl(0.068, 0.075, 0.56, 10), gold_mat, Vector3(px, 0.46, pz))
		MatLib.add_mesh(body_grp, MatLib.octa(0.056), ruby_mat, Vector3(px, 0.78, pz), Vector3.ZERO, Vector3.ONE, false)

	# Embossed circular royal vault-door relief on front (+Z) face!
	var vault_door: Node3D = Node3D.new()
	vault_door.position = Vector3(0.0, 0.44, 0.49)
	body_grp.add_child(vault_door)
	MatLib.add_mesh(vault_door, MatLib.cyl(0.22, 0.22, 0.06, 20), steel_dark_mat, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(vault_door, MatLib.torus(0.18, 0.24, 20, 8), gold_mat, Vector3(0.0, 0.0, 0.025), Vector3(PI * 0.5, 0.0, 0.0))
	# Spoked golden vault locking wheel + ruby boss
	MatLib.add_mesh(vault_door, MatLib.torus(0.095, 0.125, 16, 6), gold_mat, Vector3(0.0, 0.0, 0.065), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(vault_door, MatLib.box(Vector3(0.21, 0.028, 0.024)), gold_mat, Vector3(0.0, 0.0, 0.065))
	MatLib.add_mesh(vault_door, MatLib.box(Vector3(0.028, 0.21, 0.024)), gold_mat, Vector3(0.0, 0.0, 0.065))
	MatLib.add_mesh(vault_door, MatLib.sphere(0.044, -1.0, 8, 10), ruby_mat, Vector3(0.0, 0.0, 0.082), Vector3.ZERO, Vector3.ONE, false)
	# Heavy gold vault door hinges on the left edge
	MatLib.add_mesh(vault_door, MatLib.box(Vector3(0.075, 0.045, 0.06)), gold_mat, Vector3(-0.22, 0.10, 0.02))
	MatLib.add_mesh(vault_door, MatLib.box(Vector3(0.075, 0.045, 0.06)), gold_mat, Vector3(-0.22, -0.10, 0.02))

	# Overflowing gleaming stacked gold coins around the treasury plinth!
	var coin_stacks: Array[Array] = [
		[Vector3(-0.46, 0.08, 0.38), 5],
		[Vector3(0.48, 0.08, 0.34), 4],
		[Vector3(-0.24, 0.08, 0.56), 3],
		[Vector3(0.26, 0.08, 0.54), 2],
	]
	for stack: Array in coin_stacks:
		var base_pos: Vector3 = stack[0] as Vector3
		var count: int = int(stack[1])
		for ci: int in range(count):
			var jx: float = (float(ci % 2) - 0.5) * 0.016
			MatLib.add_mesh(
				body_grp,
				MatLib.cyl(0.092, 0.092, 0.028, 14),
				gold_mat,
				Vector3(base_pos.x + jx, base_pos.y + float(ci) * 0.030, base_pos.z)
			)

	# Ornate gold balustrade + ruby-velvet upper skirt collar
	MatLib.add_mesh(body_grp, MatLib.cyl(0.55, 0.50, 0.10, 12), gold_mat, Vector3(0.0, 0.75, 0.0))
	MatLib.add_mesh(body_grp, MatLib.torus(0.38, 0.48, 22, 8), velvet_mat, Vector3(0.0, 0.81, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))

	# Twin heavy royal brass-and-oak co-op lifting handles
	_add_lifting_handles(body_grp, 0.58, 0.44)

	# Rotating TurretHead — polished-gold royal vault cannon with ruby-velvet trim & coin muzzle!
	var turret_head: Node3D = Node3D.new()
	turret_head.name = "TurretHead"
	turret_head.position = Vector3(0.0, 0.82, 0.0)
	turret_head.set_meta("base_y", 0.82)
	body_grp.add_child(turret_head)

	# Royal gold carriage draped with plush ruby-velvet side panels & gold wheels
	MatLib.add_mesh(turret_head, MatLib.box(Vector3(0.48, 0.12, 0.46)), gold_mat, Vector3(0.0, 0.08, -0.02))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(turret_head, MatLib.box(Vector3(0.08, 0.25, 0.38)), velvet_mat, Vector3(side * 0.24, 0.22, -0.04))
		MatLib.add_mesh(turret_head, MatLib.box(Vector3(0.095, 0.045, 0.40)), gold_mat, Vector3(side * 0.24, 0.34, -0.04))
		MatLib.add_mesh(turret_head, MatLib.torus(0.09, 0.15, 16, 8), gold_mat, Vector3(side * 0.32, 0.16, 0.06), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(turret_head, MatLib.sphere(0.056, -1.0, 10, 12), ruby_mat, Vector3(side * 0.33, 0.16, 0.06), Vector3.ZERO, Vector3.ONE, false)

	# Gleaming polished-gold royal vault cannon barrel facing +Z (~18 deg pitch)
	var barrel: Node3D = Node3D.new()
	barrel.position = Vector3(0.0, 0.32, 0.02)
	barrel.rotation = Vector3(-0.30, 0.0, 0.0)
	turret_head.add_child(barrel)

	MatLib.add_mesh(barrel, MatLib.cyl(0.22, 0.26, 0.56, 20), gold_mat, Vector3(0.0, 0.0, 0.14), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(barrel, MatLib.sphere(0.25, -1.0, 14, 18), gold_mat, Vector3(0.0, 0.0, -0.14))
	# Ruby-velvet & jeweled royal breech collar + crown orb finial
	MatLib.add_mesh(barrel, MatLib.torus(0.23, 0.28, 20, 8), velvet_mat, Vector3(0.0, 0.0, -0.04), Vector3(PI * 0.5, 0.0, 0.0))
	for gi: int in range(6):
		var g_ang: float = float(gi) * TAU / 6.0
		var g_mat: ShaderMaterial = ruby_mat if (gi % 2 == 0) else gem_mat
		MatLib.add_mesh(
			barrel,
			MatLib.octa(0.046),
			g_mat,
			Vector3(cos(g_ang) * 0.275, sin(g_ang) * 0.275, -0.04),
			Vector3.ZERO,
			Vector3.ONE,
			false
		)
	MatLib.add_mesh(barrel, MatLib.sphere(0.092, -1.0, 10, 12), gold_mat, Vector3(0.0, 0.0, -0.40))
	MatLib.add_mesh(barrel, MatLib.octa(0.064), ruby_mat, Vector3(0.0, 0.0, -0.49), Vector3.ZERO, Vector3.ONE, false)

	# Embossed coin-medallion barrel muzzle + square-hole gold coin crest on top!
	MatLib.add_mesh(barrel, MatLib.torus(0.19, 0.285, 22, 10), gold_mat, Vector3(0.0, 0.0, 0.43), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(barrel, MatLib.cyl(0.18, 0.18, 0.05, 16), steel_dark_mat, Vector3(0.0, 0.0, 0.39), Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	MatLib.add_mesh(barrel, MatLib.sphere(0.135, -1.0, 10, 14), bore_glow_mat, Vector3(0.0, 0.0, 0.39), Vector3.ZERO, Vector3(1.0, 1.0, 0.55), false)
	# Embossed ancient gold coin medallion crest mounted atop the muzzle collar
	MatLib.add_mesh(barrel, MatLib.cyl(0.125, 0.125, 0.036, 18), gold_mat, Vector3(0.0, 0.31, 0.36), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(barrel, MatLib.box(Vector3(0.068, 0.068, 0.048)), steel_dark_mat, Vector3(0.0, 0.31, 0.36), Vector3.ZERO, Vector3.ONE, false)


## 6. `turtle` — 橡木哨所 (Oak Palisade Barricade)
## Fortified timber-and-stone village road checkpoint: stout sharpened oak
## palisade logs bound with forged iron straps, carved stone corner bollards,
## tiny crimson roof canopy, and swinging gleaming brass alarm bell (`bell_cup`
## meta preserved).
static func _build_tower_palisade(root: Node3D, body_grp: Node3D) -> void:
	var oak_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.56, 0.34, 0.16), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.20,
		"specular_strength": 0.32,
	})
	var oak_tip_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.78, 0.58, 0.34), {
		"outline": true,
		"outline_width": 0.014,
		"sss_strength": 0.24,
		"specular_strength": 0.28,
	})
	var stone_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.72, 0.66), {
		"outline": true,
		"outline_width": 0.016,
		"specular_strength": 0.24,
	})
	var iron_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.23, 0.28), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.72,
		"specular_shininess": 58.0,
	})
	var crimson_roof_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.84, 0.18, 0.22), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.22,
		"specular_strength": 0.48,
		"specular_shininess": 50.0,
	})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.22), {
		"outline": true,
		"outline_width": 0.015,
		"emission": Color(1.0, 0.78, 0.16),
		"emission_strength": 0.36,
		"specular_strength": 0.84,
		"specular_shininess": 68.0,
	})
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.90, 0.70, 0.22), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.78,
		"specular_shininess": 62.0,
	})

	# Low cobbled road sleeper plinth tying the barricade together
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.30, 0.12, 0.56)), stone_mat, Vector3(0.0, 0.06, 0.0))

	# Carved stone corner bollards anchoring the left & right flanks
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		var bx: float = side * 0.58
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.58, 0.34)), stone_mat, Vector3(bx, 0.34, 0.0))
		MatLib.add_mesh(body_grp, MatLib.cyl(0.04, 0.19, 0.14, 4), stone_mat, Vector3(bx, 0.69, 0.0), Vector3(0.0, PI * 0.25, 0.0))
		MatLib.add_mesh(body_grp, MatLib.torus(0.045, 0.072, 12, 6), iron_mat, Vector3(bx, 0.42, 0.18), Vector3(PI * 0.5, 0.0, 0.0))

	# Row of 7 stout sharpened oak palisade logs standing shoulder-to-shoulder
	var log_heights: Array[float] = [0.64, 0.72, 0.78, 0.82, 0.78, 0.72, 0.64]
	for li: int in range(7):
		var lx: float = lerpf(-0.42, 0.42, float(li) / 6.0)
		var lh: float = log_heights[li]
		var lz: float = -0.02 if (li % 2 == 0) else 0.02
		MatLib.add_mesh(body_grp, MatLib.cyl(0.072, 0.078, lh, 10), oak_mat, Vector3(lx, lh * 0.5 + 0.06, lz))
		# Conical sharpened timber palisade point
		MatLib.add_mesh(body_grp, MatLib.cyl(0.010, 0.072, 0.16, 10), oak_tip_mat, Vector3(lx, lh + 0.14, lz))
		# Brass bolt-heads along the front iron straps
		MatLib.add_mesh(body_grp, MatLib.sphere(0.022, -1.0, 6, 8), brass_mat, Vector3(lx, 0.28, 0.125), Vector3.ZERO, Vector3.ONE, false)
		MatLib.add_mesh(body_grp, MatLib.sphere(0.022, -1.0, 6, 8), brass_mat, Vector3(lx, 0.56, 0.125), Vector3.ZERO, Vector3.ONE, false)

	# Twin horizontal forged iron binding straps (front & rear) + diagonal rear braces
	var strap_ys: Array[float] = [0.28, 0.56]
	for sy: float in strap_ys:
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.06, 0.062, 0.045)), iron_mat, Vector3(0.0, sy, 0.105))
		MatLib.add_mesh(body_grp, MatLib.box(Vector3(1.06, 0.062, 0.045)), iron_mat, Vector3(0.0, sy, -0.105))
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.042, 0.048, 0.54, 8), oak_mat, Vector3(side * 0.28, 0.26, -0.22), Vector3(-0.68, 0.0, 0.0))

	# Miniature crimson-and-gold village guard crest shield mounted on front center
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.24, 0.28, 0.055)), gold_mat, Vector3(0.0, 0.42, 0.145))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.18, 0.22, 0.062)), crimson_roof_mat, Vector3(0.0, 0.42, 0.155))
	MatLib.add_star_mesh(body_grp, gold_mat, Vector3(0.0, 0.42, 0.195), 0.055)

	# Tiny crimson-tiled village sentry roof canopy supported by twin oak posts
	for side: float in sides:
		MatLib.add_mesh(body_grp, MatLib.cyl(0.044, 0.052, 0.62, 10), oak_mat, Vector3(side * 0.34, 0.94, 0.0))
	# Pitched miniature double-slope crimson shingle roof canopy + oak ridge beam
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.86, 0.055, 0.34)), crimson_roof_mat, Vector3(0.0, 1.30, 0.12), Vector3(0.46, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.box(Vector3(0.86, 0.055, 0.34)), crimson_roof_mat, Vector3(0.0, 1.30, -0.12), Vector3(-0.46, 0.0, 0.0))
	MatLib.add_mesh(body_grp, MatLib.cyl(0.042, 0.042, 0.92, 10), brass_mat, Vector3(0.0, 1.38, 0.0), Vector3(0.0, 0.0, PI * 0.5))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.052, -1.0, 8, 10), gold_mat, Vector3(-0.46, 1.38, 0.0))
	MatLib.add_mesh(body_grp, MatLib.sphere(0.052, -1.0, 8, 10), gold_mat, Vector3(0.46, 1.38, 0.0))

	# Swinging gleaming brass alarm bell suspended inside the sentry roof canopy (`bell_cup` meta preserved!)
	var bell: Node3D = Node3D.new()
	bell.name = "AlarmBell"
	bell.position = Vector3(0.0, 0.90, 0.0)
	MatLib.add_mesh(bell, MatLib.cyl(0.028, 0.028, 0.66, 10), brass_mat, Vector3(0.0, 0.32, 0.0), Vector3(0.0, 0.0, PI * 0.5))
	MatLib.add_mesh(bell, MatLib.sphere(0.048, -1.0, 10, 12), gold_mat, Vector3(0.0, 0.35, 0.0))
	var bell_cup: Node3D = Node3D.new()
	bell_cup.name = "BellCup"
	bell_cup.position = Vector3(0.0, 0.31, 0.0)
	MatLib.add_mesh(bell_cup, MatLib.cyl(0.075, 0.175, 0.24, 16), gold_mat, Vector3(0.0, -0.14, 0.0))
	MatLib.add_mesh(bell_cup, MatLib.torus(0.145, 0.195, 16, 8), gold_mat, Vector3(0.0, -0.25, 0.0))
	MatLib.add_mesh(bell_cup, MatLib.sphere(0.056, -1.0, 10, 12), gold_mat, Vector3(0.0, -0.29, 0.0))
	bell.add_child(bell_cup)
	body_grp.add_child(bell)
	root.set_meta("bell_cup", bell_cup)


# === 10 ULTIMATE BRANCH 3D ARCHITECTURAL TRANSFORMATIONS (Full Replacement!) ===

static func _build_branch_visual(branch_id: String) -> Node3D:
	var bv: Node3D = Node3D.new()
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.22), {
		"outline": true,
		"outline_width": 0.014,
		"emission": Color(1.0, 0.78, 0.16),
		"emission_strength": 0.48,
		"specular_strength": 0.86,
		"specular_shininess": 68.0,
	})
	var cyan_glow: ShaderMaterial = MatLib.make_toon_mat(Color(0.32, 0.92, 1.0), {
		"emission": Color(0.24, 0.88, 1.0),
		"emission_strength": 1.45,
	})
	var violet_glow: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.42, 1.0), {
		"emission": Color(0.68, 0.32, 1.0),
		"emission_strength": 1.45,
	})
	var emerald_glow: ShaderMaterial = MatLib.make_toon_mat(Color(0.18, 0.98, 0.58), {
		"emission": Color(0.14, 0.90, 0.50),
		"emission_strength": 1.25,
	})
	var magma_glow: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.36, 0.08), {
		"emission": Color(1.0, 0.30, 0.06),
		"emission_strength": 1.65,
	})
	var honey_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.78, 0.10), {
		"outline": true,
		"outline_width": 0.014,
		"emission": Color(1.0, 0.66, 0.06),
		"emission_strength": 0.52,
		"specular_strength": 0.76,
	})

	match branch_id:
		"crossbow":
			# 1A. 连弩松果塔: Wide Emerald Archery Fortress + Twin Synchronized Crossbows on Swivel TurretHead!
			var fort: Node3D = AssetLib.spawn("tower_archery_green", 2.18, { "max_width": 2.40, "tint": Color(0.72, 1.08, 0.74) })
			if fort != null:
				bv.add_child(fort)
			var rear: Node3D = AssetLib.spawn("tower_b_green", 2.48, { "max_width": 1.55, "tint": Color(0.68, 1.06, 0.70) })
			if rear != null:
				rear.position = Vector3(0.0, 0.0, -0.34)
				bv.add_child(rear)
			var th: Node3D = Node3D.new()
			th.name = "TurretHead"
			th.position = Vector3(0.0, 1.72, 0.10)
			th.set_meta("base_y", 1.72)
			for side: float in [-1.0, 1.0]:
				var wb: Node3D = AssetLib.spawn("weapon_ballista", 1.08, { "yaw": PI, "max_width": 1.35, "tint": Color(0.66, 1.08, 0.72) })
				if wb != null:
					wb.position = Vector3(side * 0.50, 0.0, 0.08)
					th.add_child(wb)
			bv.add_child(th)
			MatLib.add_mesh(bv, MatLib.torus(0.72, 0.84, 22, 8), emerald_glow, Vector3(0.0, 1.48, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0), false)

		"beehive":
			# 1B. 村口蜂巢塔: Golden Honey Pavilion + Sculpted Layered Beehive Dome + 4 Large Orbiting CC0 Bees!
			var pav: Node3D = AssetLib.spawn("tower_b_yellow", 2.28, { "max_width": 2.05, "tint": Color(1.12, 0.90, 0.30) })
			if pav != null:
				bv.add_child(pav)
			# Sculpted golden honeycomb beehive crown
			MatLib.add_mesh(bv, MatLib.sphere(0.62, 0.92, 12, 14), honey_mat, Vector3(0.0, 2.02, 0.0), Vector3.ZERO, Vector3(1.0, 1.12, 1.0))
			MatLib.add_mesh(bv, MatLib.torus(0.54, 0.66, 16, 8), gold_mat, Vector3(0.0, 1.84, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0), false)
			MatLib.add_mesh(bv, MatLib.torus(0.46, 0.58, 16, 8), gold_mat, Vector3(0.0, 2.14, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0), false)
			var bees: Node3D = Node3D.new()
			bees.name = "OrbitGroup"
			bees.position = Vector3(0.0, 2.12, 0.0)
			for i: int in range(4):
				var ang: float = float(i) * TAU / 4.0
				var bee_m: Node3D = AssetLib.spawn("pet_bee", 0.58, { "yaw": -ang + PI * 0.5, "max_width": 0.65 })
				if bee_m != null:
					bee_m.position = Vector3(cos(ang) * 1.08, 0.14 * sin(float(i) * 1.5), sin(ang) * 1.08)
					bees.add_child(bee_m)
			bv.add_child(bees)

		"railgun":
			# 2A. 天雷磁轨塔: Towering Violet-Blue Gothic Lightning Cathedral + 3 Giant Plasma Crystals + Crossed Rail Rings!
			var spire: Node3D = AssetLib.spawn("church_blue", 2.86, { "max_width": 2.15, "tint": Color(0.56, 0.66, 1.18), "emission": Color(0.32, 0.34, 0.95), "emission_energy": 0.20 })
			if spire != null:
				bv.add_child(spire)
			var apex: Node3D = AssetLib.spawn("tower_crystals", 1.24, { "tint": Color(0.68, 0.56, 1.15), "emission": Color(0.54, 0.36, 1.0), "emission_energy": 0.95, "max_width": 1.35 })
			if apex != null:
				apex.position = Vector3(0.0, 2.18, 0.0)
				bv.add_child(apex)
			var rails: Node3D = Node3D.new()
			rails.name = "OrbitGroup"
			rails.position = Vector3(0.0, 2.38, 0.0)
			for i: int in range(3):
				var ang: float = float(i) * TAU / 3.0
				var cr: Node3D = AssetLib.spawn("crystal_large", 0.86, { "tint": Color(0.42, 0.92, 1.08), "emission": Color(0.28, 0.88, 1.0), "emission_energy": 0.95, "max_width": 0.72 })
				if cr != null:
					cr.position = Vector3(cos(ang) * 0.92, 0.0, sin(ang) * 0.92)
					rails.add_child(cr)
			MatLib.add_mesh(rails, MatLib.torus(0.86, 0.98, 22, 8), cyan_glow, Vector3.ZERO, Vector3(0.58, 0.0, 0.22), Vector3.ONE, false)
			MatLib.add_mesh(rails, MatLib.torus(0.86, 0.98, 22, 8), violet_glow, Vector3.ZERO, Vector3(-0.58, 0.5, -0.22), Vector3.ONE, false)
			bv.add_child(rails)

		"alchemy_mill":
			# 2B. 炼金风车磨坊: Big Mint-Teal Windmill Workshop + Glowing Emerald-Frost Crystal Cauldron + Orbiting Mint Shards!
			var mill: Node3D = AssetLib.spawn("windmill_blue", 2.72, { "max_width": 2.35, "tint": Color(0.54, 1.10, 0.88) })
			if mill != null:
				bv.add_child(mill)
			var pot: Node3D = AssetLib.spawn("pot_stew", 0.96, { "tint": Color(0.42, 1.05, 0.78), "emission": Color(0.18, 0.90, 0.62), "emission_energy": 0.45, "max_width": 1.10 })
			if pot != null:
				pot.position = Vector3(0.0, 0.12, 0.86)
				bv.add_child(pot)
			var vials: Node3D = Node3D.new()
			vials.name = "OrbitGroup"
			vials.position = Vector3(0.0, 1.86, 0.0)
			for i: int in range(3):
				var ang: float = float(i) * TAU / 3.0
				var sc: Node3D = AssetLib.spawn("snow_crystal_large", 0.82, { "tint": Color(0.32, 1.05, 0.82), "emission": Color(0.18, 0.92, 0.68), "emission_energy": 0.85, "max_width": 0.70 })
				if sc != null:
					sc.position = Vector3(cos(ang) * 0.96, 0.0, sin(ang) * 0.96)
					vials.add_child(sc)
			bv.add_child(vials)
			MatLib.add_mesh(bv, MatLib.torus(0.84, 0.96, 24, 8), emerald_glow, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0), false)

		"lava_hearth":
			# 3A. 熔岩大灶炮: Dark Volcanic Blacksmith Forge + Colossal Molten Siege Catapult + 3 Blazing Fire Cauldrons!
			var forge: Node3D = AssetLib.spawn("blacksmith_red", 2.24, { "max_width": 2.45, "tint": Color(0.76, 0.30, 0.22), "emission": Color(1.0, 0.30, 0.06), "emission_energy": 0.28 })
			if forge != null:
				bv.add_child(forge)
			var th: Node3D = Node3D.new()
			th.name = "TurretHead"
			th.position = Vector3(0.0, 1.56, 0.0)
			th.set_meta("base_y", 1.56)
			var cat: Node3D = AssetLib.spawn("weapon_catapult", 1.44, { "yaw": PI, "max_width": 1.85, "tint": Color(0.92, 0.36, 0.18), "emission": Color(1.0, 0.34, 0.06), "emission_energy": 0.38 })
			if cat != null:
				th.add_child(cat)
			bv.add_child(th)
			for i: int in range(3):
				var ang: float = float(i) * TAU / 3.0 + 0.5
				var fb: Node3D = AssetLib.spawn("fire_basket", 0.92, { "emission": Color(1.0, 0.40, 0.08), "emission_energy": 0.95, "max_width": 0.75 })
				if fb != null:
					fb.position = Vector3(cos(ang) * 0.96, 0.14, sin(ang) * 0.96)
					bv.add_child(fb)
			MatLib.add_mesh(bv, MatLib.torus(0.86, 1.02, 22, 8), magma_glow, Vector3(0.0, 0.18, 0.0), Vector3.ZERO, Vector3(1.0, 0.50, 1.0), false)

		"steam_boiler":
			# 3B. 高压蒸汽锅炉: Gleaming Silver-Cyan Watermill Boiler + Spinning Futuristic Pressurized Sprinkler Turret!
			var boiler: Node3D = AssetLib.spawn("watermill_blue", 2.34, { "max_width": 2.35, "tint": Color(0.86, 0.98, 1.15) })
			if boiler != null:
				bv.add_child(boiler)
			var spr: Node3D = Node3D.new()
			spr.name = "OrbitGroup"
			spr.position = Vector3(0.0, 1.88, 0.0)
			var tur: Node3D = AssetLib.spawn("weapon_turret", 1.24, { "tint": Color(0.72, 0.96, 1.12), "emission": Color(0.32, 0.86, 1.0), "emission_energy": 0.30, "max_width": 1.55 })
			if tur != null:
				spr.add_child(tur)
			MatLib.add_mesh(spr, MatLib.box(Vector3(1.65, 0.10, 0.10)), cyan_glow, Vector3(0.0, 0.56, 0.0), Vector3.ZERO, Vector3.ONE, false)
			MatLib.add_mesh(spr, MatLib.box(Vector3(0.10, 0.10, 1.65)), cyan_glow, Vector3(0.0, 0.56, 0.0), Vector3.ZERO, Vector3.ONE, false)
			bv.add_child(spr)
			MatLib.add_mesh(bv, MatLib.torus(0.82, 0.94, 22, 8), cyan_glow, Vector3(0.0, 0.22, 0.0), Vector3.ZERO, Vector3(1.0, 0.45, 1.0), false)

		"ironwood_fort":
			# 4A. 铁木堡垒: Armored Steel-Granite Miniature Castle Citadel + Flanking Stone Wall + Invuln Golden Dome!
			var cit: Node3D = AssetLib.spawn("castle_green", 2.66, { "max_width": 2.65, "tint": Color(0.86, 0.92, 1.06) })
			if cit != null:
				bv.add_child(cit)
			var ramp: Node3D = AssetLib.spawn("wall_corner_gate", 1.85, { "max_width": 2.45, "tint": Color(0.88, 0.92, 1.02) })
			if ramp != null:
				ramp.position = Vector3(0.0, 0.0, 0.32)
				bv.add_child(ramp)
			var dome_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.86, 0.24, 0.42), Color(1.0, 0.82, 0.20), 1.35, true, true)
			var shield_dome: MeshInstance3D = MatLib.add_mesh(bv, MatLib.sphere(1.25, -1.0, 14, 18), dome_mat, Vector3(0.0, 0.85, 0.0), Vector3.ZERO, Vector3.ONE, false)
			shield_dome.name = "InvulnDome"
			shield_dome.visible = false

		"militia_camp":
			# 4B. 民兵驻地: Festive Crimson Barracks Camp + 3 Waving Flags + Patrolling CC0 3D Fox/Bunny Militia Soldiers!
			var camp: Node3D = AssetLib.spawn("barracks_red", 2.24, { "max_width": 2.55, "tint": Color(1.10, 0.80, 0.78) })
			if camp != null:
				bv.add_child(camp)
			for side: float in [-1.0, 1.0]:
				var fl: Node3D = AssetLib.spawn("flag_red", 1.48)
				if fl != null:
					fl.position = Vector3(side * 0.98, 0.24, 0.14)
					bv.add_child(fl)
			var fl_top: Node3D = AssetLib.spawn("flag_yellow", 1.38)
			if fl_top != null:
				fl_top.position = Vector3(0.0, 1.72, -0.10)
				bv.add_child(fl_top)
			var guards_grp: Node3D = Node3D.new()
			guards_grp.name = "MilitiaGuards"
			for gi: int in range(3):
				var g: Node3D = Node3D.new()
				g.name = "Guard%d" % gi
				var pet_m: Node3D = AssetLib.spawn("pet_fox" if gi % 2 == 0 else "pet_bunny", 0.88, { "max_width": 0.92 })
				if pet_m != null:
					g.add_child(pet_m)
				g.visible = (gi == 0)
				guards_grp.add_child(g)
			bv.add_child(guards_grp)

		"gold_meteor":
			# 5A. 黄金陨星炮: Blazing Golden Siege Catapult Citadel + 4 Huge Orbiting Molten-Gold Meteor Boulders!
			var cit: Node3D = AssetLib.spawn("tower_catapult_yellow", 2.42, { "max_width": 2.35, "tint": Color(1.16, 0.92, 0.28), "emission": Color(1.0, 0.74, 0.12), "emission_energy": 0.24 })
			if cit != null:
				bv.add_child(cit)
			var th: Node3D = Node3D.new()
			th.name = "TurretHead"
			th.position = Vector3(0.0, 1.66, 0.0)
			th.set_meta("base_y", 1.66)
			var cat: Node3D = AssetLib.spawn("weapon_catapult", 1.32, { "yaw": PI, "max_width": 1.68, "tint": Color(1.18, 0.94, 0.26), "emission": Color(1.0, 0.78, 0.14), "emission_energy": 0.34 })
			if cat != null:
				th.add_child(cat)
			bv.add_child(th)
			var meteors: Node3D = Node3D.new()
			meteors.name = "OrbitGroup"
			meteors.position = Vector3(0.0, 2.32, 0.0)
			for i: int in range(4):
				var ang: float = float(i) * PI * 0.5
				var bm: Node3D = AssetLib.spawn("boulder_ammo", 0.58, { "tint": Color(1.16, 0.86, 0.18), "emission": Color(1.0, 0.68, 0.10), "emission_energy": 0.78, "max_width": 0.62 })
				if bm != null:
					bm.position = Vector3(cos(ang) * 1.12, 0.0, sin(ang) * 1.12)
					meteors.add_child(bm)
			bv.add_child(meteors)

		"lucky_treasury":
			# 5B. 幸运聚宝阁: Royal Neon-Magenta Casino Treasury Pavilion + GIANT Spinning Prize Wheel + Glowing Mega-Diamond!
			var pal: Node3D = AssetLib.spawn("market_yellow", 2.28, { "max_width": 2.40, "tint": Color(1.08, 0.72, 1.08), "emission": Color(0.86, 0.28, 0.86), "emission_energy": 0.18 })
			if pal != null:
				bv.add_child(pal)
			var luck: Node3D = Node3D.new()
			luck.name = "OrbitGroup"
			luck.position = Vector3(0.0, 1.88, 0.0)
			var pw: Node3D = AssetLib.spawn("prize_wheel", 1.52, { "tint": Color(1.04, 0.90, 0.98), "max_width": 1.55 })
			if pw != null:
				luck.add_child(pw)
			var dia: Node3D = AssetLib.spawn("crystal_large", 0.92, { "tint": Color(0.42, 0.96, 1.12), "emission": Color(0.28, 0.90, 1.0), "emission_energy": 0.92, "max_width": 0.82 })
			if dia != null:
				dia.position = Vector3(0.0, 1.24, 0.0)
				luck.add_child(dia)
			bv.add_child(luck)

	return bv


## Builds crisp, Kingdom-Rush-distinct CC0 base towers inside BaseTowerGroup (swapped out cleanly on Lv.4 evolution)!
static func _build_cc0_tower(root: Node3D, body_grp: Node3D, kind: String) -> bool:
	var base_grp: Node3D = Node3D.new()
	base_grp.name = "BaseTowerGroup"
	body_grp.add_child(base_grp)
	match kind:
		"frog":
			# EMERALD ARCHER WATCHTOWER: lush green tower + giant wooden crossbow ballista + emerald banner
			var base_m: Node3D = AssetLib.spawn("tower_a_green", 2.28, { "max_width": 1.98, "tint": Color(0.78, 1.06, 0.76) })
			var head_m: Node3D = AssetLib.spawn("weapon_ballista", 1.26, { "yaw": PI, "max_width": 1.75, "tint": Color(0.86, 1.04, 0.80) })
			if base_m == null or head_m == null:
				base_grp.queue_free()
				return false
			base_grp.add_child(base_m)
			var flg_g: Node3D = AssetLib.spawn("flag_yellow", 0.95, { "tint": Color(0.32, 1.0, 0.44) })
			if flg_g != null:
				flg_g.position = Vector3(-0.62, 1.48, -0.35)
				base_grp.add_child(flg_g)
			var th: Node3D = Node3D.new()
			th.name = "TurretHead"
			th.position = Vector3(0.0, 1.66, 0.0)
			th.set_meta("base_y", 1.66)
			th.add_child(head_m)
			base_grp.add_child(th)
			return true
		"hedgehog":
			# ROYAL SAPPHIRE-CYAN ARCANE SPIRE: tallest slender blue mage tower + glowing crystal + spinning electric rings
			var base_m: Node3D = AssetLib.spawn("tower_b_blue", 2.66, { "max_width": 1.95, "tint": Color(0.62, 0.82, 1.15) })
			var crys_m: Node3D = AssetLib.spawn("tower_crystals", 1.18, { "tint": Color(0.46, 0.94, 1.08), "emission": Color(0.24, 0.84, 1.0), "emission_energy": 0.85, "max_width": 1.55 })
			if base_m == null:
				base_grp.queue_free()
				return false
			base_grp.add_child(base_m)
			if crys_m != null:
				crys_m.position = Vector3(0.0, 1.92, 0.0)
				base_grp.add_child(crys_m)
			var spark_cyan: ShaderMaterial = MatLib.make_toon_mat(Color(0.36, 0.94, 1.0), { "emission": Color(0.28, 0.90, 1.0), "emission_strength": 1.55 })
			var spark_violet: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.46, 1.0), { "emission": Color(0.68, 0.36, 1.0), "emission_strength": 1.45 })
			var sparks: Node3D = Node3D.new()
			sparks.name = "SparkRings"
			sparks.position = Vector3(0.0, 2.38, 0.0)
			MatLib.add_mesh(sparks, MatLib.torus(0.62, 0.72, 20, 6), spark_cyan, Vector3.ZERO, Vector3(0.55, 0.0, 0.25), Vector3.ONE, false)
			MatLib.add_mesh(sparks, MatLib.torus(0.62, 0.72, 20, 6), spark_violet, Vector3.ZERO, Vector3(-0.55, 0.6, -0.25), Vector3.ONE, false)
			base_grp.add_child(sparks)
			return true
		"dragon":
			# CRIMSON HEAVY ARTILLERY BASTION: wide chunky red fortress + giant black-crimson siege cannon + twin fire braziers
			var base_m: Node3D = AssetLib.spawn("tower_catapult_red", 1.92, { "max_width": 2.32, "tint": Color(1.12, 0.66, 0.58) })
			var can_m: Node3D = AssetLib.spawn("weapon_cannon", 1.36, { "tint": Color(0.52, 0.24, 0.20), "emission": Color(1.0, 0.34, 0.08), "emission_energy": 0.26, "yaw": PI, "max_width": 1.78 })
			if base_m == null or can_m == null:
				base_grp.queue_free()
				return false
			base_grp.add_child(base_m)
			for side: float in [-1.0, 1.0]:
				var braz: Node3D = AssetLib.spawn("fire_basket", 0.74, { "emission": Color(1.0, 0.44, 0.10), "emission_energy": 0.85, "max_width": 0.65 })
				if braz != null:
					braz.position = Vector3(side * 0.78, 1.04, 0.22)
					base_grp.add_child(braz)
			var th: Node3D = Node3D.new()
			th.name = "TurretHead"
			th.position = Vector3(0.0, 1.48, 0.0)
			th.set_meta("base_y", 1.48)
			th.add_child(can_m)
			base_grp.add_child(th)
			_add_lifting_handles(base_grp, 0.82, 0.58)
			return true
		"greedfrog":
			# RADIANT ROYAL GOLD TREASURY: gleaming pure-gold vault + golden cannon + giant floating spinning golden coin beacon
			var base_m: Node3D = AssetLib.spawn("mine_yellow", 1.98, { "max_width": 2.18, "tint": Color(1.14, 0.96, 0.42), "emission": Color(0.96, 0.76, 0.14), "emission_energy": 0.16 })
			var can_m: Node3D = AssetLib.spawn("weapon_cannon", 1.24, { "tint": Color(1.16, 0.94, 0.26), "emission": Color(1.0, 0.78, 0.14), "emission_energy": 0.34, "yaw": PI, "max_width": 1.62 })
			if base_m == null or can_m == null:
				base_grp.queue_free()
				return false
			base_grp.add_child(base_m)
			var th: Node3D = Node3D.new()
			th.name = "TurretHead"
			th.position = Vector3(0.0, 1.48, 0.0)
			th.set_meta("base_y", 1.48)
			th.add_child(can_m)
			base_grp.add_child(th)
			var coin_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.88, 0.18), { "emission": Color(1.0, 0.78, 0.12), "emission_strength": 1.15, "specular_strength": 0.92 })
			var vcoin: Node3D = Node3D.new()
			vcoin.name = "VaultCoin"
			vcoin.position = Vector3(0.0, 2.48, 0.0)
			MatLib.add_mesh(vcoin, MatLib.cyl(0.38, 0.38, 0.10, 16), coin_mat, Vector3.ZERO, Vector3(PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
			MatLib.add_star_mesh(vcoin, MatLib.make_toon_mat(Color(1.0, 0.98, 0.68), { "emission": Color(1.0, 0.92, 0.38), "emission_strength": 1.4 }), Vector3(0.0, 0.0, 0.06), 0.22)
			MatLib.add_star_mesh(vcoin, MatLib.make_toon_mat(Color(1.0, 0.98, 0.68), { "emission": Color(1.0, 0.92, 0.38), "emission_strength": 1.4 }), Vector3(0.0, 0.0, -0.06), 0.22)
			base_grp.add_child(vcoin)
			_add_lifting_handles(base_grp, 0.82, 0.58)
			return true
		"turtle":
			# FORTIFIED TIMBER ROAD BARRACKS GATE: wide straddling gatehouse + red-roof barracks + twin waving flags + golden bell
			var gate_m: Node3D = AssetLib.spawn("wall_gate", 2.18, { "max_width": 2.55, "tint": Color(1.06, 0.88, 0.66) })
			var bar_m: Node3D = AssetLib.spawn("barracks_red", 1.62, { "max_width": 2.05 })
			if gate_m == null:
				base_grp.queue_free()
				return false
			base_grp.add_child(gate_m)
			if bar_m != null:
				bar_m.position = Vector3(0.0, 0.0, -0.62)
				base_grp.add_child(bar_m)
			var flg_l: Node3D = AssetLib.spawn("flag_red", 1.05)
			if flg_l != null:
				flg_l.position = Vector3(-0.88, 1.38, 0.12)
				base_grp.add_child(flg_l)
			var flg_r: Node3D = AssetLib.spawn("flag_yellow", 1.05)
			if flg_r != null:
				flg_r.position = Vector3(0.88, 1.38, 0.12)
				base_grp.add_child(flg_r)
			var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.22))
			var bell_cup: Node3D = Node3D.new()
			bell_cup.name = "BellCup"
			bell_cup.position = Vector3(0.0, 2.02, 0.0)
			MatLib.add_mesh(bell_cup, MatLib.cyl(0.10, 0.22, 0.30, 16), gold_mat, Vector3(0.0, -0.16, 0.0))
			base_grp.add_child(bell_cup)
			root.set_meta("bell_cup", bell_cup)
			return true
		"slime":
			# FROST-MINT ALCHEMY MILL: crisp blue watermill + giant glowing cyan crystal cluster
			var base_m: Node3D = AssetLib.spawn("watermill_blue", 2.22, { "max_width": 2.15, "tint": Color(0.76, 1.04, 1.02) })
			if base_m == null:
				base_grp.queue_free()
				return false
			base_grp.add_child(base_m)
			var crys_m: Node3D = AssetLib.spawn("snow_crystal_large", 1.08, { "tint": Color(0.32, 0.96, 0.92), "emission": Color(0.22, 0.88, 0.88), "emission_energy": 0.78, "max_width": 1.45 })
			if crys_m != null:
				crys_m.position = Vector3(0.0, 1.72, 0.0)
				base_grp.add_child(crys_m)
			return true
	base_grp.queue_free()
	return false


static func _animate_branch_visual(bv: Node3D, branch_id: String, c: Dictionary, t: float, id_phase: float) -> void:
	var orbit: Node3D = bv.get_node_or_null("OrbitGroup") as Node3D
	if orbit != null:
		var spd: float = 3.2 if branch_id in ["beehive", "steam_boiler"] else 1.8
		orbit.rotation.y = t * spd + id_phase
	if branch_id == "ironwood_fort":
		var dome: Node3D = bv.get_node_or_null("InvulnDome") as Node3D
		if dome != null:
			dome.visible = float(c.get("invuln_timer", 0.0)) > 0.0
			if dome.visible:
				dome.rotation.y = t * 2.5
	elif branch_id == "militia_camp":
		var ggrp: Node3D = bv.get_node_or_null("MilitiaGuards") as Node3D
		if ggrp != null:
			var sks: Dictionary = c.get("skills", {})
			var glv: int = maxi(1, int(sks.get("acorn_guards", 0)))
			for gi: int in range(3):
				var g: Node3D = ggrp.get_node_or_null("Guard%d" % gi) as Node3D
				if g == null:
					continue
				g.visible = gi < glv
				if g.visible:
					var ang: float = t * 1.6 + float(gi) * (TAU / maxf(1.0, float(glv))) + id_phase
					g.position = Vector3(cos(ang) * 1.35, absf(sin(t * 7.5 + float(gi))) * 0.16, sin(ang) * 1.15)
					g.rotation.y = -ang + PI * 0.5
