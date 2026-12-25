class_name HeroSystem
extends RefCounted
## Hero entity factory, snappy Nintendo movement & ice physics, chasm traversal,
## Koala sleep cycle, heavy aim-charge, Zero-CD basic attacks (Q/U), and Lv.1 Signature Skills (R/O).
## Layer: Gameplay (Level 4 — depends on MatchContext, NavigationSystem, CombatSystem, TurretSystem, CoopSystem).


# === DEPENDENCIES ===

const ConstantsRef = preload("res://src/core/constants.gd")
const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const NavigationSystemRef = preload("res://src/gameplay/navigation_system.gd")
const CombatSystemRef = preload("res://src/gameplay/combat_system.gd")
const TurretSystemRef = preload("res://src/gameplay/turret_system.gd")
const CoopSystemRef = preload("res://src/gameplay/coop_system.gd")


# === PUBLIC API ===

## Instantiates a playable hero entity and attaches its 3D rig to entities_root.
static func make_player(ctx: MatchContextRef, pid: int, hero_id: String, pos: Vector3) -> Dictionary:
	var meta: Dictionary = GameData.get_hero(hero_id)
	var node: Node3D = ModelFactory.create_hero_node(hero_id, pid)
	node.position = Vector3(pos.x, 0.0, pos.z)
	if is_instance_valid(ctx.entities_root):
		ctx.entities_root.add_child(node)

	var fx: float = 1.0 if pid == 1 else -1.0
	var default_towers: Array = GameData.p1_towers.duplicate() if pid == 1 else GameData.p2_towers.duplicate()
	return {
		"id": pid,
		"hero_id": hero_id,
		"towers": default_towers,
		"name": "P%d·%s" % [pid, String(meta.get("short", hero_id))],
		"x": pos.x,
		"z": pos.z,
		"fx": fx,
		"fz": 0.01,
		"vel_x": 0.0,
		"vel_z": 0.0,
		"glide_vx": 0.0,
		"glide_vz": 0.0,
		"moving": false,
		"holding": null,
		"carried_by_teammate": 0,
		"launch_fly": null,
		"pouch": "",
		"pouch_cook": 0.0,
		"swing_anim": 0.0,
		"stun_timer": 0.0,
		"silence_timer": 0.0,
		"in_gravity": false,
		"basic_cd": 0.0,
		"basic_combo": 0,
		"focus_target": {},
		"focus_hint": "",
		"sk1_cd": 0.0,
		"ult_cd": 0.0,
		"awake_timer": 0.0,
		"sleep_timer": 0.0,
		"snore_tick": 0.0,
		"zen_tick": 0.0,
		"rage_timer": 0.0,
		"boost_timer": 0.0,
		"boost_mult": 1.0,
		"hop_arc": 0.0,
		"swimming": false,
		"was_in_chasm": false,
		"node": node,
	}


## Updates a player's cooldowns, special states, heavy aim-charge, ice physics, and snappy movement.
static func update_player(
	ctx: MatchContextRef,
	p: Dictionary,
	vx: float,
	vz: float,
	hold_interact: bool,
	dt: float
) -> void:
	var state: Dictionary = ctx.state
	for k in ["swing_anim", "basic_cd", "sk1_cd", "ult_cd", "rage_timer", "boost_timer", "stun_timer", "silence_timer"]:
		if float(p.get(k, 0.0)) > 0.0:
			p[k] = maxf(0.0, float(p[k]) - dt)

	# Kangaroo teammate launch arc
	var lf_v: Variant = p.get("launch_fly", null)
	if lf_v is Dictionary:
		var lf: Dictionary = lf_v
		p["vel_x"] = 0.0
		p["vel_z"] = 0.0
		p["glide_vx"] = 0.0
		p["glide_vz"] = 0.0
		lf["t"] = float(lf.get("t", 0.0)) + dt
		var frac: float = minf(1.0, float(lf["t"]) / float(lf.get("dur", 0.55)))
		p["x"] = lerpf(float(lf.get("sx", 0.0)), float(lf.get("tx", 0.0)), frac)
		p["z"] = lerpf(float(lf.get("sz", 0.0)), float(lf.get("tz", 0.0)), frac)
		p["hop_arc"] = sin(frac * PI) * 3.2
		if frac >= 1.0:
			p["launch_fly"] = null
			p["hop_arc"] = 0.0
			SoundFX.play("drop")
		return

	# Piggybacked by Kangaroo teammate
	var carrier_id: int = int(p.get("carried_by_teammate", 0))
	if carrier_id > 0:
		p["vel_x"] = 0.0
		p["vel_z"] = 0.0
		p["glide_vx"] = 0.0
		p["glide_vz"] = 0.0
		var players: Array = state.get("players", [])
		for o_v in players:
			var o: Dictionary = o_v
			if int(o.get("id", 0)) == carrier_id:
				p["x"] = float(o.get("x", 0.0))
				p["z"] = float(o.get("z", 0.0))
				p["hop_arc"] = 1.45
		return

	var hero_id: String = String(p.get("hero_id", ""))

	# Generic sleep state (Koala natural drowsiness OR Hypno Chime hypnosis on ANY hero!)
	if float(p.get("sleep_timer", 0.0)) > 0.0:
		p["sleep_timer"] = float(p["sleep_timer"]) - dt
		p["moving"] = false
		p["vel_x"] = 0.0
		p["vel_z"] = 0.0
		p["glide_vx"] = 0.0
		p["glide_vz"] = 0.0
		if float(p["sleep_timer"]) <= 0.0:
			if hero_id == "koala":
				CoopSystemRef.wake_koala_coop(ctx, p, null)
			else:
				p["sleep_timer"] = 0.0
		return

	# Koala drowsiness / sleep cycle
	if hero_id == "koala":
		p["awake_timer"] = float(p.get("awake_timer", 0.0)) + dt
		var max_aw: float = 16.0 + float(GameData.get_skill_lv("koala", "caffeine")) * 4.0
		if float(p["awake_timer"]) >= max_aw:
			p["sleep_timer"] = 5.0
			p["vel_x"] = 0.0
			p["vel_z"] = 0.0
			p["glide_vx"] = 0.0
			p["glide_vz"] = 0.0
			SoundFX.play("snore")
			ctx.add_floater(float(p.get("x", 0.0)), float(p.get("z", 0.0)), "🐨 考拉困倒大睡! 队友按E/J拍醒放天雷!", Color(1.0, 0.72, 0.80), 16)
			return

	# Hold E/J near Heavy Turret -> Co-op Aim-Charge
	var coop: Dictionary = state.get("coop", {})
	var aiming_map: Dictionary = coop.get("aiming", {})
	var pid: int = int(p.get("id", 1))
	if hold_interact and p.get("holding", null) == null:
		var found: int = -1
		var p_pos: Vector2 = Vector2(float(p.get("x", 0.0)), float(p.get("z", 0.0)))
		var critters: Array = state.get("critters", [])
		for c_v in critters:
			var c: Dictionary = c_v
			if bool(c.get("is_heavy", false)) and String(c.get("pad_id", "")) != "" \
			and String(c.get("carried_by", "")) == "" \
			and p_pos.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))) < 2.6:
				c["aim_charge"] = minf(1.0, float(c.get("aim_charge", 0.0)) + dt * 0.9)
				found = int(c.get("id", -1))
				break
		if found >= 0:
			aiming_map[pid] = found
		else:
			aiming_map.erase(pid)
	else:
		aiming_map.erase(pid)

	# Locomotion with snappy Nintendo acceleration/deceleration (22/s normal, 4.5/s Stage 2 ice)
	p["moving"] = (vx != 0.0 or vz != 0.0)
	var meta: Dictionary = GameData.get_hero(hero_id)
	var mods: Dictionary = state.get("mods", {})
	var spd: float = float(meta.get("base_speed", 6.0)) * float(mods.get("speed_mult", 1.0))
	if float(p.get("rage_timer", 0.0)) > 0.0:
		spd *= 1.38
	if float(p.get("boost_timer", 0.0)) > 0.0:
		spd *= float(p.get("boost_mult", 1.0))
	if float(state.get("time_freeze_timer", 0.0)) > 0.0:
		spd *= 1.65
	var holding_v: Variant = p.get("holding", null)
	if holding_v is Dictionary and String((holding_v as Dictionary).get("type", "")) == "heavy_coop":
		spd *= 0.78

	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var in_grav: bool = false
	var p2_pos: Vector2 = Vector2(px, pz)
	for e_v in state.get("enemies", []):
		var e: Dictionary = e_v
		if String(e.get("kind", "")) == "gravity_golem" and float(e.get("hp", 0.0)) > 0.0:
			if p2_pos.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 5.5:
				in_grav = true
				break
	p["in_gravity"] = in_grav
	if in_grav:
		spd *= 0.55
	var on_ice: bool = hero_id != "capybara" and GameData.is_point_on_ice(
		int(state.get("stage_id", 1)),
		Vector3(px, 0.0, pz)
	)
	var mvx: float = 0.0
	var mvz: float = 0.0
	if bool(p["moving"]):
		var ln: float = sqrt(vx * vx + vz * vz)
		var nvx: float = vx / ln
		var nvz: float = vz / ln
		p["fx"] = nvx
		p["fz"] = nvz
		var ice_boost: float = 1.15 if on_ice else 1.0
		mvx = nvx * spd * ice_boost
		mvz = nvz * spd * ice_boost

	var response: float = 4.5 if on_ice else 22.0
	var blend: float = minf(1.0, dt * response)
	var cur_vx: float = lerpf(float(p.get("vel_x", 0.0)), mvx, blend)
	var cur_vz: float = lerpf(float(p.get("vel_z", 0.0)), mvz, blend)
	if not bool(p["moving"]) and not on_ice and (cur_vx * cur_vx + cur_vz * cur_vz) < 0.01:
		cur_vx = 0.0
		cur_vz = 0.0
	p["vel_x"] = cur_vx
	p["vel_z"] = cur_vz
	p["glide_vx"] = cur_vx
	p["glide_vz"] = cur_vz

	var nx: float = px + cur_vx * dt
	var nz: float = pz + cur_vz * dt
	if NavigationSystemRef.is_walkable(state, nx, pz, p):
		p["x"] = nx
	else:
		p["vel_x"] = 0.0
		p["glide_vx"] = 0.0
	if NavigationSystemRef.is_walkable(state, float(p["x"]), nz, p):
		p["z"] = nz
	else:
		p["vel_z"] = 0.0
		p["glide_vz"] = 0.0

	# Chasm swimming / hopping & Platypus automatic ice-water scoop on shore exit
	var fx_now: float = float(p["x"])
	var fz_now: float = float(p["z"])
	var in_ch: bool = NavigationSystemRef.is_in_chasm(state, fx_now, fz_now)
	p["swimming"] = (hero_id == "platypus" and in_ch)
	p["hop_arc"] = (0.9 + absf(sin(float(state.get("time", 0.0)) * 12.0)) * 0.55) if (
		hero_id == "kangaroo" and in_ch
	) else 0.0
	if hero_id == "platypus" and bool(p.get("was_in_chasm", false)) and not in_ch and p.get("holding", null) == null:
		p["holding"] = {"type": "item", "kind": "ice_water"}
		ctx.sync_player_hold_visual(p)
		SoundFX.play("splash")
		ctx.add_floater(fx_now, fz_now, "🦆 上岸自带冰水!", Color(0.56, 0.88, 0.96), 14)
	p["was_in_chasm"] = in_ch

	# Keep carried light critter anchored in front of player
	var hold_after: Variant = p.get("holding", null)
	if hold_after is Dictionary and String((hold_after as Dictionary).get("type", "")) == "critter":
		var cr: Dictionary = (hold_after as Dictionary)["ref"]
		cr["x"] = float(p["x"]) + float(p.get("fx", 1.0)) * 0.9
		cr["z"] = float(p["z"]) + float(p.get("fz", 0.0)) * 0.9


## Alias for Zero-CD hero basic attack (Q / U).
static func do_hero_basic(ctx: MatchContextRef, p: Dictionary) -> void:
	do_hero_active(ctx, p)


## Executes a hero's deliberate rhythmic basic attack (Q / U; 0.52s cadence for support, finishing leaks, and interrupts).
static func do_hero_active(ctx: MatchContextRef, p: Dictionary) -> void:
	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	if float(p.get("stun_timer", 0.0)) > 0.0 or int(p.get("carried_by_teammate", 0)) > 0 \
	or p.get("launch_fly", null) != null:
		return
	if float(p.get("sleep_timer", 0.0)) > 0.0:
		if float(p.get("basic_cd", 0.0)) <= 0.0:
			p["basic_cd"] = 0.45
			ctx.add_floater(px, pz, "💤 昏睡中! 快叫队友按E/J拍醒!", Color(1.0, 0.70, 0.78), 15)
		return
	if float(p.get("basic_cd", 0.0)) > 0.0:
		return

	p["basic_cd"] = ConstantsRef.HERO_BASIC_CD
	p["sk1_cd"] = 0.0
	p["swing_anim"] = 0.24
	var combo: int = int(p.get("basic_combo", 0)) + 1
	p["basic_combo"] = combo

	var state: Dictionary = ctx.state
	var hid: String = String(p.get("hero_id", ""))
	var fx: float = float(p.get("fx", 1.0))
	var fz: float = float(p.get("fz", 0.0))
	var did_hit_or_cast: bool = false

	if hid == "koala":
		var target: Dictionary = _find_nearest_enemy(state, px, pz, 6.2)
		if not target.is_empty():
			var lv: int = clampi(GameData.get_skill_lv("koala", "lightning"), 0, 3)
			var dmg_table: Array = [16.0, 21.0, 27.0, 34.0]
			var is_third: bool = (combo % 3 == 0)
			var rage_mult: float = 1.35 if float(p.get("rage_timer", 0.0)) > 0.0 else 1.0
			var dmg: float = float(dmg_table[lv]) * rage_mult * (1.25 if is_third else 1.0)
			var opts: Dictionary = {
				"speed": 22.0,
				"armor_bypass": 0.45,
				"dmg_type": "elem",
				"hits_burrowed": true,
				"is_hero_skill": true,
				"impact_color": Color(1.0, 0.78, 0.88),
			}
			if is_third:
				opts["stun_dur"] = 0.55
				opts["impact_ring"] = 2.4
			CombatSystemRef.spawn_projectile(ctx, "koala_bolt", px, pz, target, dmg, opts)
			SoundFX.play("magic")
			ctx.spawn_particles(px + fx * 0.5, pz + fz * 0.5, Color(1.0, 0.80, 0.65), 4)
			did_hit_or_cast = true
		else:
			SoundFX.play("pop")
			ctx.spawn_particles(px + fx * 0.7, pz + fz * 0.7, Color(1.0, 0.80, 0.88), 3)
	elif hid == "kangaroo":
		var lv: int = clampi(
			maxi(GameData.get_skill_lv("kangaroo", "jab"), GameData.get_skill_lv("kangaroo", "uppercut")),
			0,
			3
		)
		var dmg_table: Array = [18.0, 24.0, 31.0, 38.0]
		var dmg: float = float(dmg_table[lv])
		var jab_x: float = px + fx * 1.15
		var jab_z: float = pz + fz * 1.15
		SoundFX.play("punch")
		ctx.spawn_shock_ring(jab_x, jab_z, 2.8, Color(1.0, 0.30, 0.22), 0.24)
		var hits: Array = _find_closest_enemies(state, px, pz, 3.6, 2)
		for e_v in hits:
			var e: Dictionary = e_v
			CombatSystemRef.apply_damage(ctx, e, dmg, {"is_hero_skill": true, "armor_bypass": 0.50, "dmg_type": "phys", "hits_burrowed": true})
			CombatSystemRef.apply_knockback(e, 1.1)
			var carried_v: Variant = e.get("carrying_critter", null)
			if carried_v is Dictionary:
				TurretSystemRef.rescue_critter(ctx, carried_v as Dictionary, p)
				e["carrying_critter"] = null
			ctx.spawn_particles(float(e.get("x", 0.0)), float(e.get("z", 0.0)), Color(1.0, 0.34, 0.22), 5)
		did_hit_or_cast = not hits.is_empty()
	elif hid == "rabbit":
		var target: Dictionary = _find_nearest_enemy(state, px, pz, 7.5)
		if not target.is_empty():
			var lv: int = clampi(
				maxi(GameData.get_skill_lv("rabbit", "carrot"), GameData.get_skill_lv("rabbit", "carrots")),
				0,
				3
			)
			var dmg_table: Array = [14.0, 19.0, 25.0, 31.0]
			var dmg: float = float(dmg_table[lv])
			var has_bounty: bool = GameData.get_skill_lv("rabbit", "bounty") >= 1
			CombatSystemRef.spawn_projectile(
				ctx,
				"rabbit_card",
				px,
				pz,
				target,
				dmg,
				{
					"speed": 23.0,
					"armor_bypass": 0.65,
					"dmg_type": "phys",
					"hits_burrowed": true,
					"is_hero_skill": true,
					"bounty_mark": has_bounty,
					"impact_color": Color(1.0, 0.86, 0.24),
				}
			)
			SoundFX.play("magic")
			ctx.spawn_particles(px + fx * 0.5, pz + fz * 0.5, Color(1.0, 0.86, 0.24), 4)
			did_hit_or_cast = true
		else:
			SoundFX.play("pop")
			ctx.spawn_particles(px + fx * 0.7, pz + fz * 0.7, Color(1.0, 0.86, 0.24), 3)
	elif hid == "capybara":
		var lv: int = clampi(
			maxi(GameData.get_skill_lv("capybara", "zen_wave"), GameData.get_skill_lv("capybara", "zen_tea")),
			0,
			3
		)
		var dmg_table: Array = [12.0, 16.0, 21.0, 26.0]
		var dmg: float = float(dmg_table[lv])
		var origin: Vector2 = Vector2(px, pz)
		SoundFX.play("bell")
		ctx.spawn_shock_ring(px, pz, 4.4, Color(0.62, 0.96, 0.70), 0.30)
		var enemies: Array = state.get("enemies", [])
		for e_v in enemies:
			var e: Dictionary = e_v
			if origin.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 4.4:
				CombatSystemRef.apply_damage(ctx, e, dmg, {"is_hero_skill": true, "armor_bypass": 0.60, "dmg_type": "elem", "hits_burrowed": true})
				e["slow_timer"] = maxf(float(e.get("slow_timer", 0.0)), 2.2)
				e["slow_amt"] = maxf(float(e.get("slow_amt", 0.0)), 0.32)
				did_hit_or_cast = true
		var critters: Array = state.get("critters", [])
		for c_v in critters:
			var c: Dictionary = c_v
			if String(c.get("kind", "")) == "dragon":
				var cx: float = float(c.get("x", 0.0))
				var cz: float = float(c.get("z", 0.0))
				if origin.distance_to(Vector2(cx, cz)) <= 4.4 \
				and (float(c.get("heat", 0.0)) > 0.0 or bool(c.get("overheated", false))):
					c["heat"] = maxf(0.0, float(c.get("heat", 0.0)) - 12.0)
					if bool(c.get("overheated", false)) and float(c["heat"]) <= 35.0:
						c["overheated"] = false
						c["on_fire"] = false
					ctx.spawn_particles(cx, cz, Color(0.56, 0.92, 0.86), 5)
					did_hit_or_cast = true
	elif hid == "platypus":
		var target: Dictionary = _find_nearest_enemy(state, px, pz, 6.6)
		if not target.is_empty():
			var lv: int = clampi(GameData.get_skill_lv("platypus", "venom_dart"), 0, 3)
			var dmg_table: Array = [14.0, 19.0, 24.0, 30.0]
			var dmg: float = float(dmg_table[lv])
			CombatSystemRef.spawn_projectile(
				ctx,
				"plat_dart",
				px,
				pz,
				target,
				dmg,
				{
					"speed": 22.5,
					"armor_bypass": 1.0,
					"dmg_type": "elem",
					"hits_burrowed": true,
					"apply_acid": true,
					"status_dur": 3.0,
					"is_hero_skill": true,
					"impact_color": Color(0.14, 0.94, 0.90),
				}
			)
			SoundFX.play("magic")
			ctx.spawn_particles(px + fx * 0.5, pz + fz * 0.5, Color(0.14, 0.94, 0.90), 4)
			did_hit_or_cast = true
		else:
			SoundFX.play("pop")
			ctx.spawn_particles(px + fx * 0.7, pz + fz * 0.7, Color(0.14, 0.94, 0.90), 3)

	if did_hit_or_cast:
		ctx.award_xp(p, 2)


## Executes a hero's Lv.1 Tactical Signature Cooldown Skill (R / O) and checks for R+O Dual Hero Rainbow Smite.
static func do_hero_ult(ctx: MatchContextRef, p: Dictionary) -> void:
	if float(p.get("stun_timer", 0.0)) > 0.0 or float(p.get("sleep_timer", 0.0)) > 0.0 \
	or float(p.get("ult_cd", 0.0)) > 0.0 or int(p.get("carried_by_teammate", 0)) > 0 \
	or p.get("launch_fly", null) != null:
		return
	if float(p.get("silence_timer", 0.0)) > 0.0:
		SoundFX.play("alert")
		ctx.add_floater(float(p.get("x", 0.0)), float(p.get("z", 0.0)), "🌀 技能被磁暴沉默! (%.1fs)" % float(p["silence_timer"]), Color(1.0, 0.86, 0.28), 16)
		return

	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var hid: String = String(p.get("hero_id", ""))
	var meta: Dictionary = GameData.get_hero(hid)
	var skills: Array = meta.get("skills", [])
	var ult_id: String = String((skills[4] as Dictionary).get("id", "")) if skills.size() > 4 else ""
	var lv: int = maxi(1, GameData.get_skill_lv(hid, ult_id))
	var lv_idx: int = clampi(lv - 1, 0, 2)

	var state: Dictionary = ctx.state
	var enemies: Array = state.get("enemies", [])

	if hid == "koala":
		var t: Dictionary = CombatSystemRef.find_most_dangerous_enemy(state)
		if t.is_empty():
			return
		p["ult_cd"] = 24.0
		p["swing_anim"] = 0.32
		state["shake"] = 0.42
		SoundFX.play("boom_big")
		var dmg_table: Array = [95.0, 130.0, 170.0]
		var dur_table: Array = [4.5, 6.0, 7.5]
		var dmg: float = float(dmg_table[lv_idx])
		var dur: float = float(dur_table[lv_idx])
		var tx: float = float(t.get("x", 0.0))
		var tz: float = float(t.get("z", 0.0))

		var tree: Node3D = Node3D.new()
		tree.position = Vector3(tx, 0.0, tz)
		ModelFactory.add_mesh(
			tree,
			CylinderMesh.new(),
			ModelFactory.make_toon_mat(Color(0.55, 0.34, 0.16), {"outline": true}),
			Vector3(0.0, 0.85, 0.0),
			Vector3.ZERO,
			Vector3(0.55, 0.85, 0.55)
		)
		ModelFactory.add_mesh(
			tree,
			SphereMesh.new(),
			ModelFactory.make_toon_mat(Color(0.25, 0.65, 0.42), {"outline": true}),
			Vector3(0.0, 2.15, 0.0),
			Vector3.ZERO,
			Vector3(2.2, 1.85, 2.2)
		)
		if is_instance_valid(ctx.vfx_root):
			ctx.vfx_root.add_child(tree)
		var trees: Array = state.get("trees", [])
		trees.append({"x": tx, "z": tz, "life": dur, "node": tree})
		ctx.spawn_shock_ring(tx, tz, 5.8, Color(0.50, 0.93, 0.60), 0.55)

		var impact: Vector2 = Vector2(tx, tz)
		for e_v in enemies:
			var e: Dictionary = e_v
			if impact.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 5.8:
				CombatSystemRef.apply_damage(ctx, e, dmg, {"is_hero_skill": true, "armor_bypass": 1.0, "dmg_type": "true", "hits_burrowed": true})
				e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 2.2)
				var carried_v: Variant = e.get("carrying_critter", null)
				if carried_v is Dictionary:
					TurretSystemRef.rescue_critter(ctx, carried_v as Dictionary, p)
					e["carrying_critter"] = null
		ctx.add_floater(tx, tz, "🌳 巨型桉树降临! 卡路 %.1fs" % dur, Color(0.50, 0.93, 0.60), 19)
	elif hid == "kangaroo":
		if enemies.is_empty():
			return
		p["ult_cd"] = 22.0
		p["swing_anim"] = 0.32
		SoundFX.play("punch")
		state["shake"] = 0.35
		var count_table: Array = [4, 5, 7]
		var dmg_table: Array = [26.0, 35.0, 46.0]
		var count: int = int(count_table[lv_idx])
		var dmg: float = float(dmg_table[lv_idx])
		for i in range(count):
			var t: Dictionary = enemies[i % enemies.size()]
			CombatSystemRef.spawn_projectile(
				ctx,
				"kang_wave",
				px,
				pz,
				t,
				dmg,
				{"speed": 20.0, "aoe": 1.9, "armor_bypass": 1.0, "dmg_type": "true", "hits_burrowed": true, "knockback": 1.8, "is_hero_skill": true}
			)
		ctx.add_floater(px, pz, "🥊 拳王风暴 ×%d!!" % count, Color(1.0, 0.36, 0.22), 19)
	elif hid == "rabbit":
		p["ult_cd"] = 26.0
		p["swing_anim"] = 0.32
		var dur_table: Array = [4.5, 6.0, 7.5]
		var dur: float = float(dur_table[lv_idx])
		state["time_freeze_timer"] = maxf(float(state.get("time_freeze_timer", 0.0)), dur)
		SoundFX.play("clock")
		ctx.spawn_shock_ring(px, pz, 36.0, Color(1.0, 0.85, 0.35), 0.85)
		ctx.add_floater(0.0, 0.0, "⏱️ 爱丽丝怀表 %.1fs! 接力双倍出🌟合体弹!" % dur, Color(1.0, 0.85, 0.35), 20)
	elif hid == "capybara":
		p["ult_cd"] = 25.0
		p["swing_anim"] = 0.32
		var dur_table: Array = [5.5, 7.0, 8.5]
		var dps_table: Array = [0.0, 12.0, 20.0]
		var dur: float = float(dur_table[lv_idx])
		state["zen_domain_timer"] = maxf(float(state.get("zen_domain_timer", 0.0)), dur)
		state["zen_domain_dps"] = float(dps_table[lv_idx])
		SoundFX.play("win")
		ctx.spawn_shock_ring(0.0, 0.0, 36.0, Color(0.50, 0.93, 0.60), 0.90)
		var critters: Array = state.get("critters", [])
		for c_v in critters:
			var c: Dictionary = c_v
			c["on_fire"] = false
			c["frozen_timer"] = 0.0
			c["sealed_timer"] = 0.0
			if String(c.get("kind", "")) == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		var woks: Array = state.get("woks", [])
		for w_v in woks:
			var w: Dictionary = w_v
			w["on_fire"] = false
			w["frozen_timer"] = 0.0
		ctx.add_floater(0.0, 0.0, "🦫 绝对情绪稳定领域 %.1fs! 全图净化+攻速+45%%!" % dur, Color(0.50, 0.93, 0.60), 20)
	elif hid == "platypus":
		p["ult_cd"] = 23.0
		p["swing_anim"] = 0.32
		SoundFX.play("boom_big")
		state["shake"] = 0.35
		var critters: Array = state.get("critters", [])
		for c_v in critters:
			var c: Dictionary = c_v
			c["on_fire"] = false
			if String(c.get("kind", "")) == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		var woks: Array = state.get("woks", [])
		for w_v in woks:
			var w: Dictionary = w_v
			w["on_fire"] = false
		var count_table: Array = [3, 4, 5]
		var dmg_table: Array = [48.0, 66.0, 86.0]
		var count: int = int(count_table[lv_idx])
		var dmg: float = float(dmg_table[lv_idx])
		if not enemies.is_empty():
			for i in range(count):
				var t: Dictionary = enemies[i % enemies.size()]
				CombatSystemRef.spawn_projectile(
					ctx,
					"venom_bomb",
					px,
					pz,
					t,
					dmg,
					{"speed": 17.5, "aoe": 3.4, "armor_bypass": 1.0, "dmg_type": "true", "hits_burrowed": true, "apply_acid": true, "status_dur": 6.0, "is_hero_skill": true}
				)
		ctx.add_floater(0.0, 0.0, "🦆 特工毒水空投 ×%d!! 全图灭火+强酸破甲!" % count, Color(0.18, 0.88, 0.78), 20)

	CoopSystemRef.try_dual_hero_combo(ctx, p)
	ctx.award_xp(p, 15)


# === PRIVATE HELPERS ===

static func _find_nearest_enemy(state: Dictionary, x: float, z: float, max_range: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d: float = max_range
	var origin: Vector2 = Vector2(x, z)
	var enemies: Array = state.get("enemies", [])
	for e_v in enemies:
		var e: Dictionary = e_v
		if float(e.get("hp", 0.0)) <= 0.0:
			continue
		var d: float = origin.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0))))
		if d <= best_d:
			best_d = d
			best = e
	return best


static func _find_closest_enemies(state: Dictionary, x: float, z: float, max_range: float, max_count: int) -> Array:
	var pairs: Array = []
	var origin: Vector2 = Vector2(x, z)
	var enemies: Array = state.get("enemies", [])
	for e_v in enemies:
		var e: Dictionary = e_v
		if float(e.get("hp", 0.0)) <= 0.0:
			continue
		var d: float = origin.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0))))
		if d <= max_range:
			pairs.append({"d": d, "e": e})
	pairs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	var result: Array = []
	for i in range(mini(max_count, pairs.size())):
		result.append((pairs[i] as Dictionary)["e"])
	return result
