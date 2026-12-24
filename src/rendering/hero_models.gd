class_name HeroModels
extends RefCounted
## Procedural 3D model builders and animation controllers for all 5 playable heroes.
## Includes Koala (with sakura-pink cable-knit sweater & SleepGroup), Kangaroo,
## Rabbit, Capybara, and Platypus.

const MatLib = preload("res://src/rendering/material_library.gd")

static var _seen_zero_player: bool = false


# === PUBLIC API ===

static func create_hero_node(hero_id: String, player_id: int = 1) -> Node3D:
	var root: Node3D = Node3D.new()
	root.name = "Hero_%s_P%d" % [hero_id, player_id]
	root.set_meta("hero_id", hero_id)
	root.set_meta("player_id", player_id)

	var is_p1: bool = _resolve_is_p1(player_id)
	MatLib.add_contact_shadow(root, 0.54)

	var ring_col: Color = Color(0.20, 0.90, 1.0, 0.88) if is_p1 else Color(1.0, 0.42, 0.74, 0.88)
	var player_ring: Node3D = MatLib.make_ground_ring(0.56, 0.085, ring_col, 0.95)
	player_ring.name = "PlayerRing"
	root.add_child(player_ring)

	# Awake rig hierarchy
	var awake: Node3D = Node3D.new()
	awake.name = "AwakeGroup"
	root.add_child(awake)

	var body: Node3D = Node3D.new()
	body.name = "Body"
	body.position = Vector3(0.0, 0.54, 0.0)
	awake.add_child(body)

	var head: Node3D = Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.98, 0.02)
	awake.add_child(head)

	var arm_l: Node3D = Node3D.new()
	arm_l.name = "ArmL"
	arm_l.position = Vector3(-0.30, 0.70, 0.02)
	awake.add_child(arm_l)

	var arm_r: Node3D = Node3D.new()
	arm_r.name = "ArmR"
	arm_r.position = Vector3(0.30, 0.70, 0.02)
	awake.add_child(arm_r)

	var leg_l: Node3D = Node3D.new()
	leg_l.name = "LegL"
	leg_l.position = Vector3(-0.15, 0.28, 0.0)
	awake.add_child(leg_l)

	var leg_r: Node3D = Node3D.new()
	leg_r.name = "LegR"
	leg_r.position = Vector3(0.15, 0.28, 0.0)
	awake.add_child(leg_r)

	var hold_anchor: Node3D = Node3D.new()
	hold_anchor.name = "HoldAnchor"
	hold_anchor.position = Vector3(0.0, 0.74, 0.62)
	awake.add_child(hold_anchor)

	var pouch_anchor: Node3D = Node3D.new()
	pouch_anchor.name = "PouchAnchor"
	pouch_anchor.position = Vector3(0.0, 0.56, 0.36)
	awake.add_child(pouch_anchor)

	match hero_id:
		"koala":
			_build_hero_koala(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"kangaroo":
			_build_hero_kangaroo(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"rabbit":
			_build_hero_rabbit(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"capybara":
			_build_hero_capybara(root, body, head, arm_l, arm_r, leg_l, leg_r)
		"platypus":
			_build_hero_platypus(root, body, head, arm_l, arm_r, leg_l, leg_r)
		_:
			_build_hero_koala(root, body, head, arm_l, arm_r, leg_l, leg_r)

	# Crisp crescent melee swing swoosh arc
	var swing_arc: Node3D = Node3D.new()
	swing_arc.name = "SwingArc"
	swing_arc.position = Vector3(0.0, 0.68, 0.0)
	swing_arc.visible = false
	var arc_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.96, 0.72, 0.85), Color(1.0, 0.86, 0.36), 1.4, true, true)
	var arc_outer: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 0.74, 0.22, 0.55), Color(1.0, 0.62, 0.16), 1.1, true, true)
	MatLib.add_mesh(swing_arc, MatLib.torus(0.55, 0.84, 20, 8), arc_mat, Vector3(0.0, 0.0, 0.26), Vector3(0.0, 0.0, 0.14), Vector3(1.05, 0.12, 0.72), false)
	MatLib.add_mesh(swing_arc, MatLib.torus(0.68, 0.94, 20, 8), arc_outer, Vector3(0.0, 0.02, 0.30), Vector3(0.0, 0.0, -0.10), Vector3(1.10, 0.10, 0.76), false)
	root.add_child(swing_arc)

	# Status label above head
	var status_tag: Label3D = MatLib.make_label3d("", Color(1.0, 0.97, 0.88), Color(0.14, 0.08, 0.20), 0.0085)
	status_tag.name = "StatusTag"
	status_tag.position = Vector3(0.0, 1.92, 0.0)
	status_tag.visible = false
	root.add_child(status_tag)

	# Drowsy bar for Koala
	if hero_id == "koala":
		var drowsy_bar: Node3D = MatLib.make_3d_bar(1.08, 0.13, Color(0.52, 0.84, 1.0))
		drowsy_bar.name = "DrowsyBar"
		drowsy_bar.position = Vector3(0.0, 1.66, 0.0)
		drowsy_bar.visible = false
		root.add_child(drowsy_bar)

	return root


static func animate_hero(node: Node3D, p: Dictionary, dt: float, t: float) -> void:
	if node == null:
		return
	var awake: Node3D = node.get_node_or_null("AwakeGroup") as Node3D
	if awake == null:
		return

	var hero_id: String = str(p.get("hero", p.get("hero_id", node.get_meta("hero_id", "koala"))))

	# Facing direction -> smooth yaw rotation
	var fx: float = float(p.get("fx", p.get("dir_x", 0.0)))
	var fz: float = float(p.get("fz", p.get("dir_z", 1.0)))
	if p.has("facing"):
		var fval: Variant = p["facing"]
		if fval is Vector2:
			fx = (fval as Vector2).x
			fz = (fval as Vector2).y
		elif fval is Vector3:
			fx = (fval as Vector3).x
			fz = (fval as Vector3).z
	if absf(fx) + absf(fz) > 0.01:
		var target_yaw: float = atan2(fx, fz)
		awake.rotation.y = lerp_angle(awake.rotation.y, target_yaw, clampf(dt * 15.0, 0.0, 1.0))

	# Movement speed & walk cycle
	var vx: float = float(p.get("vx", 0.0))
	var vz: float = float(p.get("vz", 0.0))
	var spd: float = Vector2(vx, vz).length()
	if p.has("speed") and spd < 0.01:
		spd = float(p.get("speed", 0.0))
	if bool(p.get("moving", false)) and spd < 0.5:
		spd = 3.5
	var move_amt: float = clampf(spd / 3.8, 0.0, 1.25)

	var hop_arc: float = maxf(0.0, float(p.get("hop_arc", p.get("hop", 0.0))))
	var sleeping: bool = bool(p.get("sleeping", p.get("asleep", false)))
	var holding: bool = (
		(p.get("holding", null) != null)
		or (p.get("hold", null) != null)
		or (p.get("carrying", null) != null)
		or bool(p.get("is_holding", false))
	)

	# Koala SleepGroup toggle + SleepBubble pulse + DrowsyBar
	var sleep_grp: Node3D = node.get_node_or_null("SleepGroup") as Node3D
	if sleep_grp != null:
		awake.visible = not sleeping
		sleep_grp.visible = sleeping
		if sleeping:
			sleep_grp.rotation.y = awake.rotation.y
			var breath: float = 1.0 + sin(t * 2.5) * 0.045
			sleep_grp.scale = Vector3(1.0 + (1.0 - breath) * 0.5, breath, 1.0 + (1.0 - breath) * 0.5)
			var bubble: Node3D = sleep_grp.get_node_or_null("SleepBubble") as Node3D
			if bubble != null:
				var bs: float = 0.80 + (sin(t * 2.5) * 0.5 + 0.5) * 0.65
				bubble.scale = Vector3.ONE * bs

	var drowsy_ratio: float = 0.0
	var drowsy_bar: Node3D = node.get_node_or_null("DrowsyBar") as Node3D
	if drowsy_bar != null:
		var raw_d: float = float(p.get("drowsy", p.get("sleep_meter", p.get("drowsy_ratio", 0.0))))
		var max_d: float = float(p.get("drowsy_max", 100.0 if raw_d > 1.0 else 1.0))
		drowsy_ratio = clampf(raw_d / maxf(max_d, 0.001), 0.0, 1.0)
		drowsy_bar.visible = sleeping or drowsy_ratio > 0.02
		if drowsy_bar.visible:
			var bar_col: Color = (
				Color(0.76, 0.56, 1.0)
				if sleeping
				else (Color(1.0, 0.58, 0.72) if drowsy_ratio > 0.72 else Color(0.50, 0.86, 1.0))
			)
			MatLib.update_bar(drowsy_bar, 1.0 if sleeping else drowsy_ratio, bar_col)
			drowsy_bar.rotation.y = -node.rotation.y

	# Bouncy Nintendo walk waddle + limb swing + squash-stretch
	var arm_l: Node3D = awake.get_node_or_null("ArmL") as Node3D
	var arm_r: Node3D = awake.get_node_or_null("ArmR") as Node3D
	var leg_l: Node3D = awake.get_node_or_null("LegL") as Node3D
	var leg_r: Node3D = awake.get_node_or_null("LegR") as Node3D
	var head: Node3D = awake.get_node_or_null("Head") as Node3D

	var phase: float = t * 13.5 + float(node.get_meta("player_id", 1)) * 1.4
	if not sleeping:
		if move_amt > 0.05:
			var sw: float = sin(phase) * move_amt
			var bounce: float = absf(sin(phase)) * 0.11 * minf(move_amt, 1.0)
			awake.position.y = bounce + hop_arc
			awake.rotation.z = sw * 0.095
			var sq: float = sin(phase * 2.0) * 0.065 * minf(move_amt, 1.0)
			var hop_stretch: float = clampf(hop_arc * 0.24, 0.0, 0.22)
			awake.scale = Vector3(1.0 - sq * 0.5 - hop_stretch * 0.35, 1.0 + sq + hop_stretch, 1.0 - sq * 0.5 - hop_stretch * 0.35)
			if leg_l != null:
				leg_l.rotation.x = sw * 0.76
			if leg_r != null:
				leg_r.rotation.x = -sw * 0.76
			if arm_l != null:
				arm_l.rotation.x = -1.18 if holding else -sw * 0.64
			if arm_r != null:
				arm_r.rotation.x = -1.18 if holding else sw * 0.64
		else:
			var idle_b: float = sin(t * 3.4 + float(node.get_meta("player_id", 1))) * 0.025
			awake.position.y = lerpf(awake.position.y, hop_arc, clampf(dt * 12.0, 0.0, 1.0))
			awake.rotation.z = lerpf(awake.rotation.z, 0.0, clampf(dt * 10.0, 0.0, 1.0))
			var hop_stretch: float = clampf(hop_arc * 0.24, 0.0, 0.22)
			awake.scale = Vector3(1.0 - idle_b * 0.45 - hop_stretch * 0.35, 1.0 + idle_b + hop_stretch, 1.0 - idle_b * 0.45 - hop_stretch * 0.35)
			if leg_l != null:
				leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.0, clampf(dt * 12.0, 0.0, 1.0))
			if leg_r != null:
				leg_r.rotation.x = lerpf(leg_r.rotation.x, 0.0, clampf(dt * 12.0, 0.0, 1.0))
			if arm_l != null:
				arm_l.rotation.x = lerpf(arm_l.rotation.x, -1.18 if holding else 0.0, clampf(dt * 12.0, 0.0, 1.0))
			if arm_r != null:
				arm_r.rotation.x = lerpf(arm_r.rotation.x, -1.18 if holding else 0.0, clampf(dt * 12.0, 0.0, 1.0))

		# Rabbit twitching ears
		if hero_id == "rabbit" and head != null:
			var ear_l: Node3D = head.get_node_or_null("EarL") as Node3D
			var ear_r: Node3D = head.get_node_or_null("EarR") as Node3D
			var twitch: float = pow(maxf(0.0, sin(t * 3.1)), 12.0) * 0.26
			if ear_l != null:
				ear_l.rotation.z = 0.28 + twitch
			if ear_r != null:
				ear_r.rotation.z = -0.28 - twitch * 0.65
		# Kangaroo animated bobbing tail
		elif hero_id == "kangaroo":
			var body_node: Node3D = awake.get_node_or_null("Body") as Node3D
			if body_node != null:
				var tail: Node3D = body_node.get_node_or_null("Tail") as Node3D
				if tail != null:
					var bob: float = (
						sin(phase * 2.0) * 0.24 * minf(move_amt, 1.0)
						if move_amt > 0.05
						else sin(t * 3.8 + float(node.get_meta("player_id", 1))) * 0.11
					)
					tail.rotation.x = bob + clampf(hop_arc * 0.45, 0.0, 0.35)
					tail.rotation.y = sin(phase) * 0.16 * minf(move_amt, 1.0)

	# SwingArc flash & punch
	var swing_t: float = float(p.get("swing_t", p.get("swing_timer", p.get("attack_t", 0.0))))
	var swing_arc: Node3D = node.get_node_or_null("SwingArc") as Node3D
	if swing_arc != null:
		if swing_t > 0.001 and not sleeping:
			swing_arc.visible = true
			var prog: float = clampf(swing_t / 0.22, 0.0, 1.0)
			swing_arc.rotation.y = awake.rotation.y + (prog - 0.5) * 1.35
			swing_arc.scale = Vector3.ONE * (0.78 + (1.0 - prog) * 0.42)
			if arm_r != null:
				arm_r.rotation.x = -1.55 * prog
		else:
			swing_arc.visible = false

	# Hero-specific rings (Capybara ZenRing / Platypus SwimRing)
	var zen_ring: Node3D = node.get_node_or_null("ZenRing") as Node3D
	if zen_ring != null:
		var zen_on: bool = bool(p.get("zen_active", p.get("aura_active", true)))
		zen_ring.visible = zen_on
		if zen_on:
			zen_ring.rotation.y = t * 0.9
			var zp: float = 0.96 + sin(t * 3.2) * 0.08
			zen_ring.scale = Vector3(zp, 1.0, zp)

	var swim_ring: Node3D = node.get_node_or_null("SwimRing") as Node3D
	var in_water: bool = bool(p.get("in_water", p.get("swimming", false)))
	if swim_ring != null:
		swim_ring.visible = in_water
		if in_water:
			swim_ring.rotation.y = -t * 2.4
			var sp: float = 0.92 + sin(t * 6.0) * 0.10
			swim_ring.scale = Vector3(sp, 1.0, sp)
			awake.position.y = maxf(awake.position.y - 0.14, -0.16)

	# Crisp Chinese StatusTag
	var tag: Label3D = node.get_node_or_null("StatusTag") as Label3D
	if tag != null:
		var explicit_txt: String = str(p.get("status_text", p.get("tag", "")))
		if explicit_txt != "":
			tag.text = explicit_txt
			tag.modulate = p.get("status_color", Color(1.0, 0.96, 0.86)) as Color
			tag.visible = true
		elif sleeping:
			tag.text = "💤 呼呼大睡... 快拍醒!"
			tag.modulate = Color(0.76, 0.90, 1.0)
			tag.visible = true
		elif bool(p.get("coop_carry", p.get("carrying_coop", false))):
			tag.text = "🤝 双人合抬中!"
			tag.modulate = Color(1.0, 0.90, 0.42)
			tag.visible = true
		elif in_water:
			tag.text = "🌊 鸭嘴潜泳!"
			tag.modulate = Color(0.42, 0.96, 1.0)
			tag.visible = true
		elif float(p.get("stun_t", 0.0)) > 0.0 or bool(p.get("stunned", false)):
			tag.text = "💫 眩晕!"
			tag.modulate = Color(1.0, 0.88, 0.34)
			tag.visible = true
		elif hero_id == "koala" and drowsy_ratio >= 0.72:
			tag.text = "😪 好困...快睡着了!"
			tag.modulate = Color(1.0, 0.80, 0.88)
			tag.visible = true
		else:
			tag.visible = false


# === INTERNAL HELPERS ===

static func _resolve_is_p1(player_id: int) -> bool:
	if player_id == 0:
		_seen_zero_player = true
		return true
	if player_id == 1:
		return not _seen_zero_player
	if player_id == 2:
		return false
	return (player_id % 2) == 1


# === HERO MODEL BUILDERS ===

static func _build_hero_koala(
	root: Node3D,
	body: Node3D,
	head: Node3D,
	arm_l: Node3D,
	arm_r: Node3D,
	leg_l: Node3D,
	leg_r: Node3D
) -> void:
	# Cool dove-grey koala fur + light cool pastel sakura-pink cable-knit sweater (ZERO orange tint!)
	var fur_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.68, 0.70, 0.75), {
		"outline": true,
		"rim_color": Color(0.95, 0.97, 1.0),
		"sss_strength": 0.34,
		"specular_strength": 0.12,
	})
	var cream_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.94, 0.97), {
		"outline": true,
		"outline_width": 0.016,
		"rim_color": Color(1.0, 0.98, 1.0),
		"sss_strength": 0.34,
		"specular_strength": 0.12,
	})
	var sweater_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.78, 0.86), {
		"outline": true,
		"secondary": Color(0.94, 0.69, 0.80),
		"shadow_tint": Color(0.46, 0.34, 0.56),
		"sss_color": Color(1.0, 0.74, 0.86),
		"sss_strength": 0.34,
		"specular_strength": 0.12,
		"rim_color": Color(1.0, 0.94, 0.98),
		"rim_strength": 0.34,
	})
	var knit_ridge_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.69, 0.80), {
		"outline": true,
		"outline_width": 0.013,
		"shadow_tint": Color(0.44, 0.32, 0.54),
		"sss_color": Color(1.0, 0.72, 0.84),
		"sss_strength": 0.32,
		"specular_strength": 0.12,
		"rim_color": Color(1.0, 0.94, 0.98),
		"rim_strength": 0.26,
	})
	var wood_toggle_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.58, 0.36, 0.20), {
		"outline": true,
		"outline_width": 0.010,
		"specular_strength": 0.45,
		"specular_shininess": 46.0,
	})
	var hat_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.24, 0.68), {
		"outline": true,
		"rim_color": Color(0.86, 0.76, 1.0),
		"sss_strength": 0.28,
		"specular_strength": 0.14,
	})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.24), {
		"outline": true,
		"outline_width": 0.016,
		"emission": Color(1.0, 0.80, 0.20),
		"emission_strength": 0.42,
		"specular_strength": 0.70,
		"specular_shininess": 58.0,
	})
	var nose_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.20, 0.19, 0.25), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.52,
		"specular_shininess": 48.0,
	})
	var leaf_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.26, 0.84, 0.52), {
		"outline": true,
		"outline_width": 0.014,
		"emission": Color(0.20, 0.72, 0.44),
		"emission_strength": 0.35,
		"specular_strength": 0.58,
		"specular_shininess": 52.0,
	})

	# Plump cable-knit sakura-pink sweater torso
	MatLib.add_mesh(body, MatLib.sphere(0.28, 0.54, 14, 20), sweater_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3(1.05, 1.0, 0.96))
	# Ribbed turtleneck collar trim & waist hem rib
	MatLib.add_mesh(body, MatLib.torus(0.14, 0.22, 18, 10), knit_ridge_mat, Vector3(0.0, 0.24, 0.0), Vector3.ZERO, Vector3(1.0, 0.96, 0.95))
	for i: int in range(10):
		var c_ang: float = float(i) * TAU / 10.0
		MatLib.add_mesh(body, MatLib.cap(0.018, 0.082, 8), sweater_mat, Vector3(cos(c_ang) * 0.215, 0.245, sin(c_ang) * 0.205))
	MatLib.add_mesh(body, MatLib.torus(0.21, 0.285, 18, 8), knit_ridge_mat, Vector3(0.0, -0.18, 0.0), Vector3.ZERO, Vector3(1.03, 0.88, 0.95))
	# Sculpted vertical cable-knit braids across sweater front & back
	var braid_xs: Array[float] = [-0.14, 0.0, 0.14]
	for x_off: float in braid_xs:
		MatLib.add_mesh(body, MatLib.cap(0.032, 0.38, 10), knit_ridge_mat, Vector3(x_off, 0.02, 0.235 - absf(x_off) * 0.22), Vector3(0.08, 0.0, 0.0))
		MatLib.add_mesh(body, MatLib.cap(0.030, 0.36, 10), knit_ridge_mat, Vector3(x_off, 0.02, -0.225 + absf(x_off) * 0.22), Vector3(-0.08, 0.0, 0.0))
	# Cozy horizontal sweater knit band
	MatLib.add_mesh(body, MatLib.torus(0.23, 0.292, 18, 8), knit_ridge_mat, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, Vector3(1.04, 0.58, 0.96))
	# 2 cute tiny wooden toggle buttons + cream cord loops
	var toggle_ys: Array[float] = [0.11, -0.02]
	for ty: float in toggle_ys:
		MatLib.add_mesh(body, MatLib.cap(0.018, 0.072, 8), wood_toggle_mat, Vector3(0.0, ty, 0.278), Vector3(0.0, 0.0, PI * 0.5))
		MatLib.add_mesh(body, MatLib.torus(0.016, 0.028, 10, 6), cream_mat, Vector3(-0.048, ty, 0.268), Vector3(0.0, 0.25, 0.0), Vector3(1.0, 0.65, 0.65), false)
		MatLib.add_mesh(body, MatLib.torus(0.016, 0.028, 10, 6), cream_mat, Vector3(0.048, ty, 0.268), Vector3(0.0, -0.25, 0.0), Vector3(1.0, 0.65, 0.65), false)

	# Arms in sakura-pink knit sleeves + grey koala paws
	var arm_pairs: Array[Array] = [[arm_l, -1.0], [arm_r, 1.0]]
	for pair: Array in arm_pairs:
		var arm: Node3D = pair[0] as Node3D
		var side: float = float(pair[1])
		MatLib.add_mesh(arm, MatLib.cap(0.088, 0.24, 10), sweater_mat, Vector3(side * 0.03, -0.10, 0.0), Vector3(0.0, 0.0, -side * 0.18))
		MatLib.add_mesh(arm, MatLib.torus(0.062, 0.098, 12, 8), knit_ridge_mat, Vector3(side * 0.05, -0.19, 0.01), Vector3(0.0, 0.0, -side * 0.18))
		MatLib.add_mesh(arm, MatLib.sphere(0.082, -1.0, 10, 14), fur_mat, Vector3(side * 0.06, -0.25, 0.03))

	# Golden eucalyptus wand held in ArmR
	var wand: Node3D = Node3D.new()
	wand.position = Vector3(0.08, -0.24, 0.12)
	wand.rotation = Vector3(0.65, 0.0, -0.22)
	MatLib.add_mesh(wand, MatLib.cyl(0.020, 0.026, 0.48, 10), gold_mat, Vector3(0.0, 0.18, 0.0))
	MatLib.add_star_mesh(wand, gold_mat, Vector3(0.0, 0.44, 0.0), 0.085)
	MatLib.add_mesh(wand, MatLib.sphere(0.075, 0.035, 8, 12), leaf_mat, Vector3(-0.07, 0.36, 0.02), Vector3(0.2, 0.0, 0.55), Vector3(1.25, 0.45, 0.85))
	MatLib.add_mesh(wand, MatLib.sphere(0.070, 0.035, 8, 12), leaf_mat, Vector3(0.07, 0.33, -0.01), Vector3(-0.15, 0.0, -0.55), Vector3(1.20, 0.45, 0.82))
	arm_r.add_child(wand)

	# Stubby grey koala legs
	var legs: Array[Node3D] = [leg_l, leg_r]
	for leg: Node3D in legs:
		MatLib.add_mesh(leg, MatLib.cap(0.085, 0.22, 10), fur_mat, Vector3(0.0, -0.13, 0.0))
		MatLib.add_mesh(leg, MatLib.sphere(0.092, 0.12, 10, 14), fur_mat, Vector3(0.0, -0.22, 0.045), Vector3.ZERO, Vector3(1.0, 0.72, 1.25))

	# Head: round fluffy koala head + big side ears + fluffy cheek fur tufts + eucalyptus leaf + charcoal oval nose + starry purple wizard hat
	MatLib.add_mesh(head, MatLib.sphere(0.265, 0.49, 14, 20), fur_mat, Vector3(0.0, 0.04, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 0.98))
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(head, MatLib.sphere(0.145, -1.0, 12, 16), fur_mat, Vector3(side * 0.27, 0.11, -0.02), Vector3.ZERO, Vector3(1.0, 1.05, 0.62))
		MatLib.add_mesh(head, MatLib.sphere(0.095, -1.0, 10, 14), cream_mat, Vector3(side * 0.265, 0.10, 0.045), Vector3.ZERO, Vector3(0.95, 1.0, 0.45))
		# Fluffy sculpted cheek fur tufts
		MatLib.add_mesh(head, MatLib.sphere(0.068, 0.095, 8, 12), fur_mat, Vector3(side * 0.26, -0.05, 0.08), Vector3(0.0, 0.0, side * 0.35), Vector3(1.15, 0.78, 0.75))
		MatLib.add_mesh(head, MatLib.sphere(0.052, 0.075, 8, 10), cream_mat, Vector3(side * 0.24, -0.09, 0.10), Vector3(0.0, 0.0, side * 0.48), Vector3(1.05, 0.72, 0.70))
	# Emerald eucalyptus leaf tucked behind right ear!
	var ear_leaf: Node3D = Node3D.new()
	ear_leaf.position = Vector3(0.25, 0.21, 0.02)
	ear_leaf.rotation = Vector3(0.18, 0.22, -0.58)
	MatLib.add_mesh(ear_leaf, MatLib.cyl(0.010, 0.014, 0.10, 8), wood_toggle_mat, Vector3(0.0, -0.02, 0.0))
	MatLib.add_mesh(ear_leaf, MatLib.sphere(0.088, 0.036, 10, 12), leaf_mat, Vector3(0.0, 0.075, 0.01), Vector3.ZERO, Vector3(0.88, 0.42, 1.38))
	MatLib.add_mesh(ear_leaf, MatLib.sphere(0.062, 0.028, 8, 10), leaf_mat, Vector3(0.055, 0.035, 0.015), Vector3(0.0, 0.0, -0.52), Vector3(0.82, 0.40, 1.25))
	head.add_child(ear_leaf)
	MatLib.add_mesh(head, MatLib.sphere(0.068, 0.165, 10, 14), nose_mat, Vector3(0.0, 0.02, 0.265), Vector3(0.08, 0.0, 0.0), Vector3(0.88, 1.05, 0.68))
	MatLib.add_cute_eyes(head, 0.232, 0.065, 0.118, 0.046, Color(0.98, 0.60, 0.74))

	# Purple starry wizard hat
	var hat: Node3D = Node3D.new()
	hat.position = Vector3(-0.02, 0.25, -0.02)
	hat.rotation = Vector3(-0.14, 0.0, 0.12)
	MatLib.add_mesh(hat, MatLib.cyl(0.32, 0.34, 0.045, 18), hat_mat, Vector3(0.0, 0.0, 0.0))
	MatLib.add_mesh(hat, MatLib.cyl(0.19, 0.21, 0.075, 16), gold_mat, Vector3(0.0, 0.045, 0.0))
	MatLib.add_mesh(hat, MatLib.cyl(0.095, 0.195, 0.24, 14), hat_mat, Vector3(0.0, 0.17, 0.0))
	MatLib.add_mesh(hat, MatLib.cyl(0.015, 0.098, 0.22, 12), hat_mat, Vector3(0.04, 0.35, -0.04), Vector3(-0.32, 0.0, -0.35))
	MatLib.add_star_mesh(hat, gold_mat, Vector3(0.0, 0.13, 0.18), 0.065)
	MatLib.add_star_mesh(hat, gold_mat, Vector3(-0.14, 0.20, 0.08), 0.045)
	MatLib.add_star_mesh(hat, gold_mat, Vector3(0.13, 0.22, 0.06), 0.045)
	head.add_child(hat)

	# Separate curled-up SleepGroup in the EXACT same cool light sakura-pink knit sweater!
	var sleep_grp: Node3D = Node3D.new()
	sleep_grp.name = "SleepGroup"
	sleep_grp.visible = false
	root.add_child(sleep_grp)

	# Curled knit-sweater torso ball
	MatLib.add_mesh(sleep_grp, MatLib.sphere(0.32, 0.44, 14, 18), sweater_mat, Vector3(-0.06, 0.24, -0.04), Vector3(0.0, 0.2, 0.0), Vector3(1.15, 0.88, 1.05))
	MatLib.add_mesh(sleep_grp, MatLib.torus(0.24, 0.33, 18, 8), knit_ridge_mat, Vector3(-0.06, 0.24, -0.04), Vector3(0.22, 0.0, 0.35), Vector3(1.05, 0.65, 1.0))
	MatLib.add_mesh(sleep_grp, MatLib.torus(0.22, 0.30, 18, 8), knit_ridge_mat, Vector3(-0.04, 0.31, -0.02), Vector3(-0.18, 0.2, -0.25), Vector3(1.02, 0.62, 0.96))
	# Tucked sleeves & paws
	MatLib.add_mesh(sleep_grp, MatLib.cap(0.085, 0.24, 10), sweater_mat, Vector3(0.14, 0.16, 0.18), Vector3(0.2, 0.4, 1.25))
	MatLib.add_mesh(sleep_grp, MatLib.sphere(0.082, -1.0, 10, 14), fur_mat, Vector3(0.24, 0.13, 0.22))
	MatLib.add_mesh(sleep_grp, MatLib.sphere(0.085, -1.0, 10, 14), fur_mat, Vector3(-0.22, 0.12, 0.22))
	# Resting koala head tilted sideways
	var shead: Node3D = Node3D.new()
	shead.position = Vector3(0.16, 0.26, 0.14)
	shead.rotation = Vector3(0.28, 0.24, -0.34)
	MatLib.add_mesh(shead, MatLib.sphere(0.25, 0.46, 14, 18), fur_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.08, 0.98, 0.96))
	for side: float in sides:
		MatLib.add_mesh(shead, MatLib.sphere(0.135, -1.0, 10, 14), fur_mat, Vector3(side * 0.25, 0.09, -0.02), Vector3.ZERO, Vector3(1.0, 1.05, 0.58))
		MatLib.add_mesh(shead, MatLib.sphere(0.088, -1.0, 8, 12), cream_mat, Vector3(side * 0.245, 0.08, 0.04), Vector3.ZERO, Vector3(0.95, 1.0, 0.42))
		MatLib.add_mesh(shead, MatLib.sphere(0.062, 0.086, 8, 10), fur_mat, Vector3(side * 0.24, -0.05, 0.07), Vector3(0.0, 0.0, side * 0.35), Vector3(1.12, 0.76, 0.72))
	MatLib.add_mesh(shead, MatLib.sphere(0.075, 0.032, 8, 10), leaf_mat, Vector3(0.24, 0.19, 0.03), Vector3(0.15, 0.20, -0.58), Vector3(0.86, 0.42, 1.32))
	MatLib.add_mesh(shead, MatLib.sphere(0.064, 0.15, 10, 14), nose_mat, Vector3(0.0, -0.01, 0.245), Vector3.ZERO, Vector3(0.88, 1.02, 0.65))
	# Closed-eye sleeping lashes
	var lash_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.08, 0.20))
	var sblush_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.60, 0.74), {"sss_strength": 0.34, "specular_strength": 0.08})
	for side: float in sides:
		MatLib.add_mesh(shead, MatLib.box(Vector3(0.085, 0.020, 0.025)), lash_mat, Vector3(side * 0.11, 0.04, 0.23), Vector3(0.0, 0.0, -side * 0.18), Vector3.ONE, false)
		MatLib.add_mesh(shead, MatLib.box(Vector3(0.032, 0.016, 0.022)), lash_mat, Vector3(side * 0.145, 0.028, 0.225), Vector3(0.0, 0.0, side * 0.45), Vector3.ONE, false)
		MatLib.add_mesh(shead, MatLib.sphere(0.045, 0.055, 8, 10), sblush_mat, Vector3(side * 0.165, -0.015, 0.205), Vector3.ZERO, Vector3(1.15, 0.65, 0.45), false)
	# Tilted wizard hat on sleeping head
	var shat: Node3D = Node3D.new()
	shat.position = Vector3(-0.08, 0.21, -0.04)
	shat.rotation = Vector3(-0.22, 0.0, 0.42)
	MatLib.add_mesh(shat, MatLib.cyl(0.28, 0.30, 0.04, 16), hat_mat)
	MatLib.add_mesh(shat, MatLib.cyl(0.16, 0.18, 0.06, 14), gold_mat, Vector3(0.0, 0.04, 0.0))
	MatLib.add_mesh(shat, MatLib.cyl(0.02, 0.17, 0.32, 12), hat_mat, Vector3(0.02, 0.20, -0.02), Vector3(-0.18, 0.0, -0.22))
	shead.add_child(shat)
	sleep_grp.add_child(shead)

	# Pulsing translucent cyan SleepBubble
	var bubble: Node3D = Node3D.new()
	bubble.name = "SleepBubble"
	bubble.position = Vector3(0.24, 0.25, 0.42)
	var bubble_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.58, 0.92, 1.0, 0.62), Color(0.45, 0.88, 1.0), 0.55, false, false)
	var glint_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 1.0, 1.0), {"emission": Color(1.0, 1.0, 1.0), "emission_strength": 0.95})
	MatLib.add_mesh(bubble, MatLib.sphere(0.145, -1.0, 14, 18), bubble_mat, Vector3.ZERO, Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(bubble, MatLib.sphere(0.038, -1.0, 8, 10), glint_mat, Vector3(-0.05, 0.06, 0.095), Vector3.ZERO, Vector3.ONE, false)
	sleep_grp.add_child(bubble)


static func _build_hero_kangaroo(
	_root: Node3D,
	body: Node3D,
	head: Node3D,
	arm_l: Node3D,
	arm_r: Node3D,
	leg_l: Node3D,
	leg_r: Node3D
) -> void:
	var amber_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.85, 0.56, 0.24), {
		"outline": true,
		"sss_strength": 0.34,
		"specular_strength": 0.12,
	})
	var cream_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.97, 0.90, 0.74), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.34,
		"specular_strength": 0.12,
	})
	var stitch_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.62, 0.34, 0.14), {
		"sss_strength": 0.20,
		"specular_strength": 0.18,
	})
	var glove_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.16, 0.20), {
		"outline": true,
		"rim_strength": 0.50,
		"sss_strength": 0.16,
		"specular_strength": 0.72,
		"specular_shininess": 56.0,
	})
	var white_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.97, 0.95), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.24,
		"specular_strength": 0.28,
	})
	var dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.14, 0.10), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.50,
		"specular_shininess": 48.0,
	})

	# Athletic torso + cream belly + sculpted stitched 3D belly pouch
	MatLib.add_mesh(body, MatLib.sphere(0.265, 0.54, 14, 20), amber_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3(1.0, 1.04, 0.96))
	MatLib.add_mesh(body, MatLib.sphere(0.20, 0.38, 12, 16), cream_mat, Vector3(0.0, 0.04, 0.12), Vector3.ZERO, Vector3(0.95, 1.0, 0.65))
	# 3D Belly Pouch around PouchAnchor (y=0.56 -> local y=0.02, z=0.36)
	MatLib.add_mesh(body, MatLib.sphere(0.185, 0.26, 12, 16), amber_mat, Vector3(0.0, -0.05, 0.23), Vector3(0.18, 0.0, 0.0), Vector3(1.12, 0.95, 0.68))
	MatLib.add_mesh(body, MatLib.torus(0.115, 0.168, 18, 8), cream_mat, Vector3(0.0, 0.05, 0.25), Vector3(0.32, 0.0, 0.0), Vector3(1.10, 0.72, 0.72))
	MatLib.add_mesh(body, MatLib.cyl(0.11, 0.11, 0.05, 14), dark_mat, Vector3(0.0, 0.04, 0.24), Vector3(0.32, 0.0, 0.0), Vector3(1.05, 1.0, 0.55), false)
	# Sculpted stitch tabs along belly-pouch rim
	for i: int in range(5):
		var s_ang: float = lerpf(-0.95, 0.95, float(i) / 4.0)
		MatLib.add_mesh(
			body,
			MatLib.box(Vector3(0.018, 0.040, 0.022)),
			stitch_mat,
			Vector3(sin(s_ang) * 0.16, 0.01 + cos(s_ang) * 0.02, 0.275 + cos(s_ang) * 0.075),
			Vector3(0.25, s_ang * 0.5, 0.0),
			Vector3.ONE,
			false
		)

	# Long bouncy kangaroo tail extending behind (-Z)
	var tail: Node3D = Node3D.new()
	tail.name = "Tail"
	tail.position = Vector3(0.0, -0.14, -0.22)
	MatLib.add_mesh(tail, MatLib.cyl(0.075, 0.115, 0.34, 12), amber_mat, Vector3(0.0, -0.02, -0.14), Vector3(1.32, 0.0, 0.0))
	MatLib.add_mesh(tail, MatLib.cyl(0.048, 0.075, 0.32, 12), amber_mat, Vector3(0.0, -0.05, -0.40), Vector3(1.52, 0.0, 0.0))
	MatLib.add_mesh(tail, MatLib.sphere(0.058, -1.0, 10, 14), cream_mat, Vector3(0.0, -0.03, -0.56))
	body.add_child(tail)

	# Arms with OVERSIZED glossy lacquered red boxing gloves + cream thumb/lace cuffs!
	var arm_pairs: Array[Array] = [[arm_l, -1.0], [arm_r, 1.0]]
	for pair: Array in arm_pairs:
		var arm: Node3D = pair[0] as Node3D
		var side: float = float(pair[1])
		MatLib.add_mesh(arm, MatLib.cap(0.072, 0.22, 10), amber_mat, Vector3(side * 0.03, -0.09, 0.05), Vector3(-0.35, 0.0, -side * 0.15))
		MatLib.add_mesh(arm, MatLib.cyl(0.082, 0.078, 0.082, 14), white_mat, Vector3(side * 0.05, -0.17, 0.12), Vector3(1.15, 0.0, -side * 0.12))
		MatLib.add_mesh(arm, MatLib.torus(0.068, 0.090, 14, 8), cream_mat, Vector3(side * 0.048, -0.15, 0.095), Vector3(1.15, 0.0, -side * 0.12))
		# Crisscross cream lace straps across glove wrist cuff
		MatLib.add_mesh(arm, MatLib.box(Vector3(0.085, 0.016, 0.018)), cream_mat, Vector3(side * 0.055, -0.135, 0.13), Vector3(0.0, 0.0, 0.32), Vector3.ONE, false)
		MatLib.add_mesh(arm, MatLib.box(Vector3(0.085, 0.016, 0.018)), cream_mat, Vector3(side * 0.055, -0.135, 0.13), Vector3(0.0, 0.0, -0.32), Vector3.ONE, false)
		# Glossy lacquered glove main body + sculpted thumb & cream thumb trim
		MatLib.add_mesh(arm, MatLib.sphere(0.145, 0.26, 12, 16), glove_mat, Vector3(side * 0.06, -0.21, 0.23), Vector3.ZERO, Vector3(1.02, 0.96, 1.18))
		MatLib.add_mesh(arm, MatLib.sphere(0.070, -1.0, 10, 12), glove_mat, Vector3(side * 0.01 - side * 0.06, -0.16, 0.22))
		MatLib.add_mesh(arm, MatLib.torus(0.036, 0.052, 12, 6), cream_mat, Vector3(side * 0.01 - side * 0.05, -0.165, 0.175), Vector3(1.2, 0.0, side * 0.35), Vector3.ONE, false)

	# Strong springy legs & long kangaroo feet
	var legs: Array[Node3D] = [leg_l, leg_r]
	for leg: Node3D in legs:
		MatLib.add_mesh(leg, MatLib.cap(0.088, 0.24, 10), amber_mat, Vector3(0.0, -0.12, -0.02))
		MatLib.add_mesh(leg, MatLib.sphere(0.085, 0.11, 10, 14), amber_mat, Vector3(0.0, -0.22, 0.08), Vector3.ZERO, Vector3(0.95, 0.65, 1.55))

	# Head: snout, tall ears, red athletic headband with tails
	MatLib.add_mesh(head, MatLib.sphere(0.24, 0.45, 14, 20), amber_mat, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 1.05))
	MatLib.add_mesh(head, MatLib.sphere(0.14, 0.22, 12, 16), cream_mat, Vector3(0.0, -0.02, 0.21), Vector3.ZERO, Vector3(1.05, 0.85, 1.15))
	MatLib.add_mesh(head, MatLib.sphere(0.048, -1.0, 10, 12), dark_mat, Vector3(0.0, 0.02, 0.34), Vector3.ZERO, Vector3(1.1, 0.78, 0.8))
	MatLib.add_cute_eyes(head, 0.215, 0.075, 0.105, 0.044)
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(head, MatLib.cap(0.068, 0.32, 10), amber_mat, Vector3(side * 0.13, 0.30, -0.02), Vector3(-0.12, 0.0, -side * 0.22))
		MatLib.add_mesh(head, MatLib.cap(0.040, 0.24, 8), cream_mat, Vector3(side * 0.13, 0.29, 0.025), Vector3(-0.12, 0.0, -side * 0.22))
	# Red athletic headband
	MatLib.add_mesh(head, MatLib.torus(0.20, 0.258, 18, 8), glove_mat, Vector3(0.0, 0.15, 0.0), Vector3(0.06, 0.0, 0.0), Vector3(1.02, 0.92, 1.06))
	MatLib.add_mesh(head, MatLib.box(Vector3(0.07, 0.03, 0.22)), glove_mat, Vector3(-0.06, 0.13, -0.32), Vector3(-0.35, -0.25, 0.12))
	MatLib.add_mesh(head, MatLib.box(Vector3(0.07, 0.03, 0.20)), glove_mat, Vector3(0.06, 0.11, -0.31), Vector3(-0.45, 0.28, -0.15))


static func _build_hero_rabbit(
	_root: Node3D,
	body: Node3D,
	head: Node3D,
	arm_l: Node3D,
	arm_r: Node3D,
	leg_l: Node3D,
	leg_r: Node3D
) -> void:
	var fur_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.97, 0.94, 0.88), {
		"outline": true,
		"sss_strength": 0.34,
		"specular_strength": 0.12,
	})
	var ear_pink_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.72, 0.78), {
		"outline": true,
		"outline_width": 0.014,
		"sss_strength": 0.36,
		"specular_strength": 0.14,
	})
	var nose_pink_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.56, 0.68), {
		"outline": true,
		"outline_width": 0.010,
		"specular_strength": 0.64,
		"specular_shininess": 56.0,
	})
	var vest_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.44, 0.20, 0.72), {
		"outline": true,
		"sss_strength": 0.30,
		"specular_strength": 0.14,
	})
	var gold_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.84, 0.22), {
		"outline": true,
		"outline_width": 0.015,
		"emission": Color(1.0, 0.78, 0.18),
		"emission_strength": 0.38,
		"specular_strength": 0.72,
		"specular_shininess": 60.0,
	})
	var wand_star_mat: ShaderMaterial = MatLib.make_toon_mat(Color(1.0, 0.92, 0.34), {
		"outline": true,
		"outline_width": 0.014,
		"emission": Color(1.0, 0.84, 0.22),
		"emission_strength": 1.15,
		"specular_strength": 0.78,
		"specular_shininess": 64.0,
	})
	var red_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.18, 0.24), {
		"outline": true,
		"outline_width": 0.015,
		"specular_strength": 0.36,
	})
	var dark_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.16, 0.12, 0.22), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.42,
	})

	# Plump magician-vest bunny body + cotton puff tail + red bowtie
	MatLib.add_mesh(body, MatLib.sphere(0.26, 0.50, 14, 20), vest_mat, Vector3(0.0, 0.01, 0.0), Vector3.ZERO, Vector3(1.02, 1.0, 0.95))
	MatLib.add_mesh(body, MatLib.sphere(0.16, 0.34, 12, 16), fur_mat, Vector3(0.0, 0.04, 0.15), Vector3.ZERO, Vector3(0.85, 0.98, 0.55))
	# Gold vest buttons
	MatLib.add_mesh(body, MatLib.sphere(0.032, -1.0, 8, 10), gold_mat, Vector3(0.0, 0.06, 0.245))
	MatLib.add_mesh(body, MatLib.sphere(0.032, -1.0, 8, 10), gold_mat, Vector3(0.0, -0.04, 0.245))
	# Red bowtie
	MatLib.add_mesh(body, MatLib.prism(Vector3(0.11, 0.11, 0.05)), red_mat, Vector3(-0.065, 0.20, 0.23), Vector3(0.0, 0.0, -PI * 0.5))
	MatLib.add_mesh(body, MatLib.prism(Vector3(0.11, 0.11, 0.05)), red_mat, Vector3(0.065, 0.20, 0.23), Vector3(0.0, 0.0, PI * 0.5))
	MatLib.add_mesh(body, MatLib.sphere(0.042, -1.0, 8, 10), red_mat, Vector3(0.0, 0.20, 0.24))
	# Fluffy cotton tail
	MatLib.add_mesh(body, MatLib.sphere(0.125, -1.0, 12, 16), fur_mat, Vector3(0.0, -0.10, -0.27))

	# Arms + magician's wand in ArmR with glowing golden star tip
	var arm_pairs: Array[Array] = [[arm_l, -1.0], [arm_r, 1.0]]
	for pair: Array in arm_pairs:
		var arm: Node3D = pair[0] as Node3D
		var side: float = float(pair[1])
		MatLib.add_mesh(arm, MatLib.cap(0.074, 0.22, 10), vest_mat, Vector3(side * 0.03, -0.09, 0.0), Vector3(0.0, 0.0, -side * 0.16))
		MatLib.add_mesh(arm, MatLib.sphere(0.080, -1.0, 10, 14), fur_mat, Vector3(side * 0.05, -0.23, 0.03))
	var wand: Node3D = Node3D.new()
	wand.position = Vector3(0.07, -0.22, 0.10)
	wand.rotation = Vector3(0.68, 0.0, -0.18)
	MatLib.add_mesh(wand, MatLib.cyl(0.020, 0.022, 0.36, 10), dark_mat, Vector3(0.0, 0.14, 0.0))
	MatLib.add_mesh(wand, MatLib.cyl(0.022, 0.022, 0.11, 10), fur_mat, Vector3(0.0, 0.36, 0.0))
	MatLib.add_mesh(wand, MatLib.torus(0.020, 0.034, 12, 6), gold_mat, Vector3(0.0, 0.41, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_star_mesh(wand, wand_star_mat, Vector3(0.0, 0.45, 0.0), 0.086)
	arm_r.add_child(wand)

	# Bunny feet
	var legs: Array[Node3D] = [leg_l, leg_r]
	for leg: Node3D in legs:
		MatLib.add_mesh(leg, MatLib.cap(0.080, 0.20, 10), fur_mat, Vector3(0.0, -0.12, 0.0))
		MatLib.add_mesh(leg, MatLib.sphere(0.092, 0.12, 10, 14), fur_mat, Vector3(0.0, -0.22, 0.065), Vector3.ZERO, Vector3(1.0, 0.68, 1.42))

	# Round bunny head + sculpted glossy pink nose + whiskers + twitching ears + velvet purple top hat
	MatLib.add_mesh(head, MatLib.sphere(0.255, 0.46, 14, 20), fur_mat, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, Vector3(1.08, 0.96, 0.98))
	MatLib.add_mesh(head, MatLib.sphere(0.044, 0.062, 10, 12), nose_pink_mat, Vector3(0.0, 0.015, 0.258), Vector3.ZERO, Vector3(1.18, 0.78, 0.74))
	# Cute sculpted bunny muzzle puffs + whiskers
	var w_sides: Array[float] = [-1.0, 1.0]
	for side: float in w_sides:
		MatLib.add_mesh(head, MatLib.sphere(0.056, 0.052, 8, 10), fur_mat, Vector3(side * 0.052, -0.018, 0.232), Vector3.ZERO, Vector3(1.08, 0.88, 0.75))
		MatLib.add_mesh(head, MatLib.cyl(0.005, 0.005, 0.135, 6), dark_mat, Vector3(side * 0.145, 0.008, 0.232), Vector3(0.0, -side * 0.22, PI * 0.5 - side * 0.14), Vector3.ONE, false)
		MatLib.add_mesh(head, MatLib.cyl(0.005, 0.005, 0.145, 6), dark_mat, Vector3(side * 0.150, -0.016, 0.230), Vector3(0.0, -side * 0.22, PI * 0.5), Vector3.ONE, false)
		MatLib.add_mesh(head, MatLib.cyl(0.005, 0.005, 0.130, 6), dark_mat, Vector3(side * 0.142, -0.038, 0.228), Vector3(0.0, -side * 0.22, PI * 0.5 + side * 0.14), Vector3.ONE, false)
	MatLib.add_cute_eyes(head, 0.225, 0.068, 0.112, 0.046)

	# Long twitching ears (named EarL, EarR for animate_hero)
	var ear_pairs: Array[Array] = [["EarL", -1.0], ["EarR", 1.0]]
	for pair: Array in ear_pairs:
		var ear: Node3D = Node3D.new()
		ear.name = String(pair[0])
		var side: float = float(pair[1])
		ear.position = Vector3(side * 0.17, 0.22, -0.02)
		ear.rotation = Vector3(-0.08, 0.0, -side * 0.28)
		MatLib.add_mesh(ear, MatLib.cap(0.062, 0.42, 12), fur_mat, Vector3(0.0, 0.18, 0.0), Vector3.ZERO, Vector3(0.95, 1.0, 0.56))
		MatLib.add_mesh(ear, MatLib.cap(0.038, 0.32, 10), ear_pink_mat, Vector3(0.0, 0.17, 0.024), Vector3.ZERO, Vector3(0.90, 1.0, 0.42))
		head.add_child(ear)

	# Velvet purple magician top hat with crisp gold satin band & sparkling star badge
	var hat: Node3D = Node3D.new()
	hat.position = Vector3(0.0, 0.24, 0.0)
	hat.rotation = Vector3(-0.08, 0.0, 0.06)
	MatLib.add_mesh(hat, MatLib.cyl(0.28, 0.29, 0.042, 20), vest_mat)
	MatLib.add_mesh(hat, MatLib.torus(0.265, 0.298, 20, 8), gold_mat, Vector3(0.0, 0.012, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))
	MatLib.add_mesh(hat, MatLib.cyl(0.188, 0.186, 0.078, 18), gold_mat, Vector3(0.0, 0.056, 0.0))
	MatLib.add_mesh(hat, MatLib.cyl(0.218, 0.182, 0.30, 18), vest_mat, Vector3(0.0, 0.22, 0.0))
	MatLib.add_mesh(hat, MatLib.torus(0.20, 0.222, 18, 8), vest_mat, Vector3(0.0, 0.365, 0.0), Vector3.ZERO, Vector3(1.0, 0.60, 1.0))
	MatLib.add_star_mesh(hat, wand_star_mat, Vector3(0.0, 0.14, 0.202), 0.074)
	head.add_child(hat)


static func _build_hero_capybara(
	root: Node3D,
	body: Node3D,
	head: Node3D,
	arm_l: Node3D,
	arm_r: Node3D,
	leg_l: Node3D,
	leg_r: Node3D
) -> void:
	var fur_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.62, 0.42, 0.25), {
		"outline": true,
		"sss_strength": 0.34,
		"specular_strength": 0.12,
	})
	var dark_fur_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.45, 0.29, 0.17), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.30,
		"specular_strength": 0.12,
	})
	var scarf_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.95, 0.91, 0.80), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.34,
		"specular_strength": 0.10,
	})
	var bead_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.50, 0.27, 0.12), {
		"outline": true,
		"outline_width": 0.012,
		"specular_strength": 0.56,
		"specular_shininess": 52.0,
	})
	var orange_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.99, 0.54, 0.08), {
		"outline": true,
		"outline_width": 0.018,
		"rim_strength": 0.58,
		"sss_color": Color(1.0, 0.64, 0.18),
		"sss_strength": 0.26,
		"specular_strength": 0.85,
		"specular_shininess": 68.0,
	})
	var leaf_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.22, 0.78, 0.30), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.62,
		"specular_shininess": 56.0,
	})
	var cup_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.94, 0.90, 0.82), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.62,
		"specular_shininess": 54.0,
	})
	var matcha_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.44, 0.80, 0.28), {
		"emission": Color(0.32, 0.72, 0.22),
		"emission_strength": 0.35,
		"specular_strength": 0.58,
		"specular_shininess": 54.0,
	})
	var foam_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.99, 0.97, 0.90), {
		"emission": Color(0.98, 0.96, 0.88),
		"emission_strength": 0.25,
		"sss_strength": 0.30,
		"specular_strength": 0.24,
	})
	var steam_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(1.0, 1.0, 1.0, 0.55), Color(1.0, 1.0, 1.0), 0.35, true, false)

	# Extra-plump zen barrel torso
	MatLib.add_mesh(body, MatLib.sphere(0.31, 0.54, 14, 20), fur_mat, Vector3(0.0, 0.0, 0.0), Vector3.ZERO, Vector3(1.08, 1.0, 1.04))
	# Cozy fringed cream zen scarf + hanging tail + tassels
	MatLib.add_mesh(body, MatLib.torus(0.18, 0.275, 18, 10), scarf_mat, Vector3(0.0, 0.21, 0.0), Vector3.ZERO, Vector3(1.05, 0.88, 1.02))
	MatLib.add_mesh(body, MatLib.box(Vector3(0.115, 0.24, 0.045)), scarf_mat, Vector3(-0.10, 0.08, 0.28), Vector3(-0.18, 0.12, 0.08))
	for fi: int in range(4):
		var fx_off: float = lerpf(-0.042, 0.042, float(fi) / 3.0)
		MatLib.add_mesh(body, MatLib.cap(0.011, 0.068, 6), scarf_mat, Vector3(-0.10 + fx_off, -0.055, 0.305), Vector3(-0.18, 0.12, 0.08))
	# Wooden prayer beads necklace
	for i: int in range(10):
		var ang: float = float(i) * TAU / 10.0
		MatLib.add_mesh(body, MatLib.sphere(0.044, -1.0, 10, 12), bead_mat, Vector3(cos(ang) * 0.27, 0.12 + sin(ang) * 0.02, sin(ang) * 0.27))

	# Stubby paws + steaming matcha cup with swirling foamy latte art in ArmR
	var arm_pairs: Array[Array] = [[arm_l, -1.0], [arm_r, 1.0]]
	for pair: Array in arm_pairs:
		var arm: Node3D = pair[0] as Node3D
		var side: float = float(pair[1])
		MatLib.add_mesh(arm, MatLib.cap(0.082, 0.22, 10), fur_mat, Vector3(side * 0.04, -0.10, 0.04), Vector3(-0.22, 0.0, -side * 0.15))
		MatLib.add_mesh(arm, MatLib.sphere(0.075, -1.0, 10, 12), dark_fur_mat, Vector3(side * 0.06, -0.22, 0.08))
	var cup: Node3D = Node3D.new()
	cup.position = Vector3(0.06, -0.18, 0.20)
	MatLib.add_mesh(cup, MatLib.cyl(0.085, 0.068, 0.12, 14), cup_mat)
	MatLib.add_mesh(cup, MatLib.cyl(0.074, 0.074, 0.02, 14), matcha_mat, Vector3(0.0, 0.052, 0.0), Vector3.ZERO, Vector3.ONE, false)
	# Swirling foamy matcha latte art (heart + swirl ring on surface)
	MatLib.add_mesh(cup, MatLib.torus(0.030, 0.048, 14, 6), foam_mat, Vector3(0.0, 0.064, 0.0), Vector3.ZERO, Vector3(1.0, 0.35, 1.0), false)
	MatLib.add_mesh(cup, MatLib.sphere(0.022, 0.014, 8, 10), foam_mat, Vector3(-0.012, 0.065, 0.008), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(cup, MatLib.sphere(0.022, 0.014, 8, 10), foam_mat, Vector3(0.012, 0.065, 0.008), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(cup, MatLib.sphere(0.018, 0.012, 6, 8), foam_mat, Vector3(0.0, 0.065, -0.012), Vector3.ZERO, Vector3(0.85, 1.0, 1.25), false)
	MatLib.add_mesh(cup, MatLib.sphere(0.036, -1.0, 8, 10), steam_mat, Vector3(0.0, 0.13, 0.0), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(cup, MatLib.sphere(0.046, -1.0, 8, 10), steam_mat, Vector3(0.02, 0.21, -0.01), Vector3.ZERO, Vector3.ONE, false)
	arm_r.add_child(cup)

	# Sturdy little capybara feet
	var legs: Array[Node3D] = [leg_l, leg_r]
	for leg: Node3D in legs:
		MatLib.add_mesh(leg, MatLib.cap(0.086, 0.20, 10), fur_mat, Vector3(0.0, -0.12, 0.0))
		MatLib.add_mesh(leg, MatLib.sphere(0.088, 0.11, 10, 14), dark_fur_mat, Vector3(0.0, -0.22, 0.04), Vector3.ZERO, Vector3(1.0, 0.72, 1.25))

	# Iconic chunky boxy-round capybara head + chill zen half-lidded eyes + extra-glossy tangerine!
	MatLib.add_mesh(head, MatLib.sphere(0.245, 0.44, 14, 20), fur_mat, Vector3(0.0, 0.02, 0.03), Vector3.ZERO, Vector3(1.02, 0.96, 1.28))
	MatLib.add_mesh(head, MatLib.box(Vector3(0.26, 0.21, 0.24)), dark_fur_mat, Vector3(0.0, -0.02, 0.23))
	# Tiny rounded ears
	var sides: Array[float] = [-1.0, 1.0]
	for side: float in sides:
		MatLib.add_mesh(head, MatLib.sphere(0.068, -1.0, 10, 12), dark_fur_mat, Vector3(side * 0.22, 0.18, -0.08), Vector3.ZERO, Vector3(0.85, 1.0, 0.55))
	# Serene chill zen closed/half-lidded eyes
	var lid_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.14, 0.09, 0.12))
	var blush_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.96, 0.58, 0.56), {"sss_strength": 0.34, "specular_strength": 0.08})
	for side: float in sides:
		MatLib.add_mesh(head, MatLib.box(Vector3(0.082, 0.024, 0.025)), lid_mat, Vector3(side * 0.13, 0.085, 0.255), Vector3(0.0, side * 0.22, 0.0), Vector3.ONE, false)
		MatLib.add_mesh(head, MatLib.sphere(0.042, 0.05, 8, 10), blush_mat, Vector3(side * 0.17, 0.02, 0.24), Vector3.ZERO, Vector3(1.1, 0.65, 0.45), false)
	# Extra-glossy lacquered tangerine + twin sculpted emerald leaves balanced on top of head!
	MatLib.add_mesh(head, MatLib.sphere(0.128, 0.215, 14, 20), orange_mat, Vector3(0.0, 0.30, 0.04), Vector3.ZERO, Vector3(1.06, 0.92, 1.06))
	MatLib.add_mesh(head, MatLib.cyl(0.012, 0.016, 0.045, 8), bead_mat, Vector3(0.0, 0.405, 0.04))
	MatLib.add_mesh(head, MatLib.sphere(0.082, 0.034, 10, 12), leaf_mat, Vector3(0.072, 0.41, 0.05), Vector3(0.15, 0.22, -0.35), Vector3(1.32, 0.42, 0.78))
	MatLib.add_mesh(head, MatLib.sphere(0.068, 0.030, 10, 12), leaf_mat, Vector3(-0.062, 0.405, 0.03), Vector3(-0.10, -0.28, 0.42), Vector3(1.22, 0.40, 0.74))

	# Golden ZenRing aura at ground level
	var zen_ring: Node3D = MatLib.make_ground_ring(0.86, 0.08, Color(1.0, 0.84, 0.24, 0.55), 0.90)
	zen_ring.name = "ZenRing"
	zen_ring.position.y = 0.03
	root.add_child(zen_ring)


static func _build_hero_platypus(
	root: Node3D,
	body: Node3D,
	head: Node3D,
	arm_l: Node3D,
	arm_r: Node3D,
	leg_l: Node3D,
	leg_r: Node3D
) -> void:
	var teal_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.20, 0.54, 0.56), {
		"outline": true,
		"sss_strength": 0.32,
		"specular_strength": 0.14,
	})
	var belly_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.36, 0.66, 0.64), {
		"outline": true,
		"outline_width": 0.015,
		"sss_strength": 0.34,
		"specular_strength": 0.12,
	})
	var bill_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.98, 0.56, 0.14), {
		"outline": true,
		"rim_strength": 0.48,
		"specular_strength": 0.68,
		"specular_shininess": 56.0,
	})
	var hat_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.42, 0.26, 0.14), {
		"outline": true,
		"sss_strength": 0.26,
		"specular_strength": 0.16,
	})
	var band_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.16, 0.11, 0.16), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.30,
	})
	var red_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.90, 0.20, 0.22), {
		"outline": true,
		"outline_width": 0.016,
		"sss_strength": 0.28,
		"specular_strength": 0.22,
	})
	var brass_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.92, 0.74, 0.26), {
		"outline": true,
		"outline_width": 0.014,
		"specular_strength": 0.74,
		"specular_shininess": 60.0,
	})
	var cork_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.76, 0.56, 0.34), {
		"outline": true,
		"outline_width": 0.010,
		"sss_strength": 0.28,
		"specular_strength": 0.12,
	})
	var tail_mat: ShaderMaterial = MatLib.make_toon_mat(Color(0.46, 0.30, 0.18), {
		"outline": true,
		"sss_strength": 0.24,
		"specular_strength": 0.22,
	})
	var flask_mat: StandardMaterial3D = MatLib.make_alpha_mat(Color(0.22, 0.94, 1.0, 0.88), Color(0.22, 0.94, 1.0), 1.35, false, false)

	# Plump teal-brown body + red bandana + woven brass utility belt + corked cyan potion flask + beaver tail
	MatLib.add_mesh(body, MatLib.sphere(0.28, 0.52, 14, 20), teal_mat, Vector3(0.0, 0.01, 0.0), Vector3.ZERO, Vector3(1.06, 1.0, 0.98))
	MatLib.add_mesh(body, MatLib.sphere(0.19, 0.35, 12, 16), belly_mat, Vector3(0.0, -0.02, 0.14), Vector3.ZERO, Vector3(0.95, 0.95, 0.62))
	# Red bandana around neck
	MatLib.add_mesh(body, MatLib.torus(0.16, 0.245, 18, 8), red_mat, Vector3(0.0, 0.21, 0.0), Vector3(0.08, 0.0, 0.0), Vector3(1.02, 0.82, 1.02))
	MatLib.add_mesh(body, MatLib.prism(Vector3(0.22, 0.18, 0.05)), red_mat, Vector3(0.0, 0.10, 0.25), Vector3(0.20, 0.0, PI))
	# Leather belt + woven brass belt buckle + glowing cyan potion flask with cork stopper at right hip
	MatLib.add_mesh(body, MatLib.torus(0.23, 0.295, 18, 8), hat_mat, Vector3(0.0, -0.10, 0.0), Vector3.ZERO, Vector3(1.06, 0.72, 1.0))
	MatLib.add_mesh(body, MatLib.box(Vector3(0.115, 0.098, 0.050)), brass_mat, Vector3(0.0, -0.10, 0.285))
	MatLib.add_mesh(body, MatLib.box(Vector3(0.070, 0.056, 0.056)), band_mat, Vector3(0.0, -0.10, 0.290), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body, MatLib.box(Vector3(0.048, 0.016, 0.062)), brass_mat, Vector3(0.012, -0.10, 0.294), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body, MatLib.sphere(0.084, -1.0, 12, 16), flask_mat, Vector3(0.28, -0.12, 0.08), Vector3.ZERO, Vector3.ONE, false)
	MatLib.add_mesh(body, MatLib.cyl(0.032, 0.038, 0.068, 10), brass_mat, Vector3(0.28, -0.02, 0.08))
	MatLib.add_mesh(body, MatLib.cyl(0.030, 0.024, 0.052, 10), cork_mat, Vector3(0.28, 0.028, 0.08))
	# Flat paddle beaver tail
	MatLib.add_mesh(body, MatLib.sphere(0.17, 0.08, 12, 16), tail_mat, Vector3(0.0, -0.13, -0.37), Vector3(-0.22, 0.0, 0.0), Vector3(1.05, 0.45, 1.65))

	# Flipper-like arms
	var arm_pairs: Array[Array] = [[arm_l, -1.0], [arm_r, 1.0]]
	for pair: Array in arm_pairs:
		var arm: Node3D = pair[0] as Node3D
		var side: float = float(pair[1])
		MatLib.add_mesh(arm, MatLib.cap(0.076, 0.23, 10), teal_mat, Vector3(side * 0.04, -0.10, 0.0), Vector3(0.0, 0.0, -side * 0.20))
		MatLib.add_mesh(arm, MatLib.sphere(0.075, 0.07, 10, 12), bill_mat, Vector3(side * 0.06, -0.22, 0.04), Vector3.ZERO, Vector3(1.15, 0.55, 1.25))

	# Bright orange webbed duck feet
	var legs: Array[Node3D] = [leg_l, leg_r]
	for leg: Node3D in legs:
		MatLib.add_mesh(leg, MatLib.cap(0.076, 0.18, 10), teal_mat, Vector3(0.0, -0.11, 0.0))
		MatLib.add_mesh(leg, MatLib.sphere(0.10, 0.07, 10, 14), bill_mat, Vector3(0.0, -0.22, 0.075), Vector3.ZERO, Vector3(1.22, 0.45, 1.48))

	# Head: round teal head + sleek lacquered orange duck bill + detective brown fedora with crease & gold hatpin
	MatLib.add_mesh(head, MatLib.sphere(0.245, 0.44, 14, 20), teal_mat, Vector3(0.0, 0.03, 0.0), Vector3.ZERO, Vector3(1.08, 0.96, 1.0))
	MatLib.add_mesh(head, MatLib.sphere(0.158, 0.088, 12, 16), bill_mat, Vector3(0.0, -0.02, 0.275), Vector3(0.08, 0.0, 0.0), Vector3(1.16, 0.55, 1.26))
	MatLib.add_mesh(head, MatLib.box(Vector3(0.24, 0.045, 0.18)), bill_mat, Vector3(0.0, -0.02, 0.235))
	MatLib.add_mesh(head, MatLib.cap(0.024, 0.14, 8), bill_mat, Vector3(0.0, 0.015, 0.295), Vector3(PI * 0.5 + 0.08, 0.0, 0.0), Vector3(1.1, 1.0, 0.65), false)
	MatLib.add_cute_eyes(head, 0.215, 0.085, 0.115, 0.044)

	# Detective brown fedora with sculpted brim crease & gold hatpin
	var fedora: Node3D = Node3D.new()
	fedora.position = Vector3(0.0, 0.22, 0.0)
	fedora.rotation = Vector3(-0.06, 0.0, -0.05)
	MatLib.add_mesh(fedora, MatLib.cyl(0.32, 0.34, 0.038, 20), hat_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.02, 1.0, 1.12))
	MatLib.add_mesh(fedora, MatLib.cyl(0.19, 0.21, 0.065, 18), band_mat, Vector3(0.0, 0.045, 0.0))
	MatLib.add_mesh(fedora, MatLib.cyl(0.165, 0.195, 0.18, 18), hat_mat, Vector3(0.0, 0.135, 0.0), Vector3.ZERO, Vector3(0.95, 1.0, 1.10))
	# Sculpted fedora top-crown center crease & side pinch ridges
	MatLib.add_mesh(fedora, MatLib.cap(0.044, 0.26, 8), hat_mat, Vector3(-0.068, 0.22, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	MatLib.add_mesh(fedora, MatLib.cap(0.044, 0.26, 8), hat_mat, Vector3(0.068, 0.22, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	# Gleaming gold hatpin tucked into fedora band
	MatLib.add_mesh(fedora, MatLib.cyl(0.008, 0.008, 0.15, 8), brass_mat, Vector3(0.195, 0.068, 0.075), Vector3(0.32, 0.0, -0.58))
	MatLib.add_mesh(fedora, MatLib.sphere(0.026, -1.0, 8, 10), brass_mat, Vector3(0.235, 0.12, 0.095))
	head.add_child(fedora)

	# Sparkling cyan SwimRing (visible when swimming/in water)
	var swim_ring: Node3D = MatLib.make_ground_ring(0.72, 0.10, Color(0.22, 0.90, 1.0, 0.78), 1.1)
	swim_ring.name = "SwimRing"
	swim_ring.position.y = 0.04
	swim_ring.visible = false
	root.add_child(swim_ring)
