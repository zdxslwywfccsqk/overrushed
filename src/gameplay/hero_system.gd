class_name HeroSystem
extends RefCounted
## Hero entity factory, movement/ice physics, chasm traversal, Koala sleep cycle,
## heavy aim-charge, active skills (Q/U), and ultimates (R/O).
## Layer: Gameplay (Level 4 — depends on MatchContext, NavigationSystem, CombatSystem, TurretSystem, CoopSystem).


# === DEPENDENCIES ===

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
	return {
		"id": pid,
		"hero_id": hero_id,
		"name": "P%d·%s" % [pid, String(meta.get("short", hero_id))],
		"x": pos.x,
		"z": pos.z,
		"fx": fx,
		"fz": 0.01,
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


## Updates a player's cooldowns, special states, heavy aim-charge, ice physics, and movement.
static func update_player(
	ctx: MatchContextRef,
	p: Dictionary,
	vx: float,
	vz: float,
	hold_interact: bool,
	dt: float
) -> void:
	var state: Dictionary = ctx.state
	for k in ["swing_anim", "sk1_cd", "ult_cd", "rage_timer", "boost_timer", "stun_timer"]:
		if float(p.get(k, 0.0)) > 0.0:
			p[k] = maxf(0.0, float(p[k]) - dt)

	# Kangaroo teammate launch arc
	var lf_v: Variant = p.get("launch_fly", null)
	if lf_v is Dictionary:
		var lf: Dictionary = lf_v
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
		var players: Array = state.get("players", [])
		for o_v in players:
			var o: Dictionary = o_v
			if int(o.get("id", 0)) == carrier_id:
				p["x"] = float(o.get("x", 0.0))
				p["z"] = float(o.get("z", 0.0))
				p["hop_arc"] = 1.45
		return

	var hero_id: String = String(p.get("hero_id", ""))

	# Koala drowsiness / sleep cycle
	if hero_id == "koala":
		if float(p.get("sleep_timer", 0.0)) > 0.0:
			p["sleep_timer"] = float(p["sleep_timer"]) - dt
			p["moving"] = false
			if float(p["sleep_timer"]) <= 0.0:
				CoopSystemRef.wake_koala_coop(ctx, p, null)
			return
		else:
			p["awake_timer"] = float(p.get("awake_timer", 0.0)) + dt
			var max_aw: float = 16.0 + float(GameData.get_skill_lv("koala", "caffeine")) * 4.0
			if float(p["awake_timer"]) >= max_aw:
				p["sleep_timer"] = 5.0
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

	# Locomotion & ice inertia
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

	if on_ice:
		var bl: float = minf(1.0, dt * 5.0)
		p["glide_vx"] = lerpf(float(p.get("glide_vx", 0.0)), mvx, bl)
		p["glide_vz"] = lerpf(float(p.get("glide_vz", 0.0)), mvz, bl)
	else:
		p["glide_vx"] = mvx
		p["glide_vz"] = mvz

	var nx: float = px + float(p["glide_vx"]) * dt
	var nz: float = pz + float(p["glide_vz"]) * dt
	if NavigationSystemRef.is_walkable(state, nx, pz, p):
		p["x"] = nx
	if NavigationSystemRef.is_walkable(state, float(p["x"]), nz, p):
		p["z"] = nz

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


## Executes a hero's active skill (Q / U) and registers the Dual Hero Co-op Combo window.
static func do_hero_active(ctx: MatchContextRef, p: Dictionary) -> void:
	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	if float(p.get("stun_timer", 0.0)) > 0.0 or float(p.get("sleep_timer", 0.0)) > 0.0 \
	or int(p.get("carried_by_teammate", 0)) > 0:
		if float(p.get("sleep_timer", 0.0)) > 0.0:
			ctx.add_floater(px, pz, "💤 考拉睡着中! 快叫队友拍醒!", Color(1.0, 0.70, 0.78), 15)
		return
	if float(p.get("sk1_cd", 0.0)) > 0.0:
		return

	CoopSystemRef.try_dual_hero_combo(ctx, p)
	var state: Dictionary = ctx.state
	var enemies: Array = state.get("enemies", [])
	var hid: String = String(p.get("hero_id", ""))

	if hid == "koala":
		var lv: int = maxi(1, GameData.get_skill_lv("koala", "lightning"))
		var dmg_table: Array = [125.0, 190.0, 275.0]
		var dmg: float = float(dmg_table[lv - 1]) * (1.6 if float(p.get("rage_timer", 0.0)) > 0.0 else 1.0)
		var target: Dictionary = CombatSystemRef.find_most_dangerous_enemy(state)
		if target.is_empty():
			return
		p["sk1_cd"] = 8.0
		state["shake"] = 0.30
		SoundFX.play("thunder")
		var tx: float = float(target.get("x", 0.0))
		var tz: float = float(target.get("z", 0.0))
		ctx.spawn_lightning_bolt(tx, tz, Color(1.0, 0.85, 0.35))
		ctx.spawn_shock_ring(tx, tz, 3.6, Color(1.0, 0.85, 0.35), 0.42)
		ctx.add_floater(tx, tz, "⚡ 桉树天雷! -%d" % int(dmg), Color(1.0, 0.85, 0.35), 19)
		var impact: Vector2 = Vector2(tx, tz)
		for e_v in enemies:
			var e: Dictionary = e_v
			if impact.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 3.6:
				CombatSystemRef.apply_damage(ctx, e, dmg, {"is_hero_skill": true, "armor_bypass": 1.0})
				e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 2.0 + float(lv) * 0.4)
				var carried_v: Variant = e.get("carrying_critter", null)
				if carried_v is Dictionary:
					TurretSystemRef.rescue_critter(ctx, carried_v as Dictionary, p)
					e["carrying_critter"] = null
	elif hid == "kangaroo":
		var lv: int = maxi(1, GameData.get_skill_lv("kangaroo", "uppercut"))
		var dmg_table: Array = [90.0, 135.0, 195.0]
		var dmg: float = float(dmg_table[lv - 1])
		p["sk1_cd"] = 7.0
		p["swing_anim"] = 0.30
		state["shake"] = 0.25
		SoundFX.play("punch")
		ctx.spawn_shock_ring(
			px + float(p.get("fx", 1.0)) * 1.4,
			pz + float(p.get("fz", 0.0)) * 1.4,
			5.2,
			Color(1.0, 0.36, 0.22),
			0.38
		)
		var origin: Vector2 = Vector2(px, pz)
		for e_v in enemies:
			var e: Dictionary = e_v
			if origin.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 5.8:
				CombatSystemRef.apply_damage(ctx, e, dmg, {"is_hero_skill": true, "armor_bypass": 0.75})
				e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 1.8 + float(lv) * 0.5)
				if not bool(e.get("fleeing", false)):
					e["x"] = maxf(-16.0, float(e.get("x", 0.0)) - 2.4)
				var carried_v: Variant = e.get("carrying_critter", null)
				if carried_v is Dictionary:
					TurretSystemRef.rescue_critter(ctx, carried_v as Dictionary, p)
					e["carrying_critter"] = null
		ctx.add_floater(px, pz, "🥊 隔栏重拳轰飞!", Color(1.0, 0.50, 0.32), 17)
	elif hid == "rabbit":
		if enemies.is_empty():
			return
		var lv: int = maxi(1, GameData.get_skill_lv("rabbit", "carrots"))
		var count_table: Array = [4, 6, 9]
		var dmg_table: Array = [45.0, 62.0, 82.0]
		var count: int = int(count_table[lv - 1])
		var dmg: float = float(dmg_table[lv - 1])
		p["sk1_cd"] = 7.0
		SoundFX.play("magic")
		for i in range(count):
			var t: Dictionary = enemies[i % enemies.size()]
			CombatSystemRef.spawn_projectile(
				ctx,
				"carrot",
				px,
				pz,
				t,
				dmg,
				{"speed": 18.0, "armor_bypass": 0.65, "is_hero_skill": true, "bounty_mark": true}
			)
		ctx.add_floater(px, pz, "🥕 追踪胡萝卜 ×%d!" % count, Color(1.0, 0.65, 0.16), 17)
	elif hid == "capybara":
		var lv: int = maxi(1, GameData.get_skill_lv("capybara", "zen_tea"))
		var r_table: Array = [6.2, 7.6, 9.2]
		var dmg_table: Array = [78.0, 120.0, 175.0]
		var r: float = float(r_table[lv - 1])
		var dmg: float = float(dmg_table[lv - 1])
		p["sk1_cd"] = 8.0
		SoundFX.play("bell")
		ctx.spawn_shock_ring(px, pz, r, Color(1.0, 0.85, 0.35), 0.5)
		var origin: Vector2 = Vector2(px, pz)
		var critters: Array = state.get("critters", [])
		for c_v in critters:
			var c: Dictionary = c_v
			if origin.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))) <= r:
				c["on_fire"] = false
				c["frozen_timer"] = 0.0
				var ck: String = String(c.get("kind", ""))
				if ck == "dragon":
					c["overheated"] = false
					c["heat"] = 0.0
				elif ck == "turtle":
					var max_hp: float = float(c.get("max_hp", 100.0))
					c["hp"] = minf(max_hp, float(c.get("hp", 0.0)) + max_hp * 0.35)
					c["grumpy"] = false
		var woks: Array = state.get("woks", [])
		for w_v in woks:
			var w: Dictionary = w_v
			if origin.distance_to(Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))) <= r:
				w["on_fire"] = false
				w["frozen_timer"] = 0.0
		for e_v in enemies:
			var e: Dictionary = e_v
			if origin.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= r:
				CombatSystemRef.apply_damage(ctx, e, dmg, {"is_hero_skill": true, "armor_bypass": 1.0})
				e["slow_timer"] = maxf(float(e.get("slow_timer", 0.0)), 4.5)
				e["slow_amt"] = maxf(float(e.get("slow_amt", 0.0)), 0.52)
		ctx.add_floater(px, pz, "🍊 头顶橘子禅波! 灭火破冰+减速!", Color(1.0, 0.85, 0.35), 17)
	elif hid == "platypus":
		if enemies.is_empty():
			return
		var lv: int = maxi(1, GameData.get_skill_lv("platypus", "venom_dart"))
		var count_table: Array = [3, 4, 6]
		var dmg_table: Array = [60.0, 85.0, 112.0]
		var count: int = int(count_table[lv - 1])
		var dmg: float = float(dmg_table[lv - 1])
		p["sk1_cd"] = 6.5
		SoundFX.play("magic")
		for i in range(count):
			var t: Dictionary = enemies[i % enemies.size()]
			CombatSystemRef.spawn_projectile(
				ctx,
				"venom_dart",
				px,
				pz,
				t,
				dmg,
				{"speed": 19.0, "armor_bypass": 1.0, "apply_acid": true, "status_dur": 5.5, "is_hero_skill": true}
			)
		ctx.add_floater(px, pz, "🦆 剧毒飞镖 ×%d! 融甲破防!" % count, Color(0.18, 0.88, 0.78), 17)

	ctx.award_xp(p, 9)


## Executes a hero's unlocked ultimate skill (R / O).
static func do_hero_ult(ctx: MatchContextRef, p: Dictionary) -> void:
	if float(p.get("stun_timer", 0.0)) > 0.0 or float(p.get("sleep_timer", 0.0)) > 0.0 \
	or float(p.get("ult_cd", 0.0)) > 0.0 or int(p.get("carried_by_teammate", 0)) > 0:
		return

	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var hid: String = String(p.get("hero_id", ""))
	var meta: Dictionary = GameData.get_hero(hid)
	var skills: Array = meta["skills"]
	var ult_skill: Dictionary = skills[4]
	var ult_id: String = String(ult_skill.get("id", ""))
	var lv: int = GameData.get_skill_lv(hid, ult_id)
	if lv <= 0:
		ctx.add_floater(px, pz, "先点【⭐ 技能加点】解锁必杀技!", Color(1.0, 0.85, 0.35), 14)
		return

	var state: Dictionary = ctx.state
	var enemies: Array = state.get("enemies", [])

	if hid == "koala":
		var t: Dictionary = CombatSystemRef.find_most_dangerous_enemy(state)
		if t.is_empty():
			return
		p["ult_cd"] = 22.0
		state["shake"] = 0.42
		SoundFX.play("boom_big")
		var dmg_table: Array = [210.0, 300.0, 410.0]
		var dur_table: Array = [4.5, 6.0, 7.5]
		var dmg: float = float(dmg_table[lv - 1])
		var dur: float = float(dur_table[lv - 1])
		var tx: float = float(t.get("x", 0.0))
		var tz: float = float(t.get("z", 0.0))

		var tree: Node3D = Node3D.new()
		tree.position = Vector3(tx, 0.0, tz)
		ModelFactory.add_mesh(
			tree,
			CylinderMesh.new(),
			ModelFactory.make_toon_mat(Color(0.55, 0.34, 0.16), {"outline": true}),
			Vector3(0.0, 0.7, 0.0),
			Vector3.ZERO,
			Vector3(0.45, 0.7, 0.45)
		)
		ModelFactory.add_mesh(
			tree,
			SphereMesh.new(),
			ModelFactory.make_toon_mat(Color(0.25, 0.65, 0.42), {"outline": true}),
			Vector3(0.0, 1.85, 0.0),
			Vector3.ZERO,
			Vector3(1.8, 1.5, 1.8)
		)
		if is_instance_valid(ctx.vfx_root):
			ctx.vfx_root.add_child(tree)
		var trees: Array = state.get("trees", [])
		trees.append({"x": tx, "z": tz, "life": dur, "node": tree})
		ctx.spawn_shock_ring(tx, tz, 4.4, Color(0.50, 0.93, 0.60), 0.5)

		var impact: Vector2 = Vector2(tx, tz)
		for e_v in enemies:
			var e: Dictionary = e_v
			if impact.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 4.4:
				CombatSystemRef.apply_damage(ctx, e, dmg, {"is_hero_skill": true, "armor_bypass": 1.0})
				e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 2.0)
		ctx.add_floater(tx, tz, "🌳 巨型桉树降临! 卡路 %.1fs" % dur, Color(0.50, 0.93, 0.60), 19)
	elif hid == "kangaroo":
		if enemies.is_empty():
			return
		p["ult_cd"] = 20.0
		SoundFX.play("punch")
		state["shake"] = 0.35
		var count_table: Array = [6, 9, 12]
		var dmg_table: Array = [58.0, 76.0, 96.0]
		var count: int = int(count_table[lv - 1])
		var dmg: float = float(dmg_table[lv - 1])
		for i in range(count):
			var t: Dictionary = enemies[i % enemies.size()]
			CombatSystemRef.spawn_projectile(
				ctx,
				"glove",
				px,
				pz,
				t,
				dmg,
				{"speed": 19.0, "aoe": 1.8, "armor_bypass": 1.0, "knockback": 1.8, "is_hero_skill": true}
			)
		ctx.add_floater(px, pz, "🥊 拳王风暴 ×%d!!" % count, Color(1.0, 0.36, 0.22), 19)
	elif hid == "rabbit":
		p["ult_cd"] = 24.0
		var dur_table: Array = [4.5, 6.0, 7.5]
		var dur: float = float(dur_table[lv - 1])
		state["time_freeze_timer"] = maxf(float(state.get("time_freeze_timer", 0.0)), dur)
		SoundFX.play("clock")
		ctx.spawn_shock_ring(px, pz, 18.0, Color(1.0, 0.85, 0.35), 0.7)
		ctx.add_floater(0.0, 0.0, "⏱️ 爱丽丝怀表 %.1fs! 接力双倍出🌟合体弹!" % dur, Color(1.0, 0.85, 0.35), 20)
	elif hid == "capybara":
		p["ult_cd"] = 24.0
		var dur_table: Array = [5.5, 7.0, 8.5]
		var dps_table: Array = [0.0, 32.0, 56.0]
		var dur: float = float(dur_table[lv - 1])
		state["zen_domain_timer"] = maxf(float(state.get("zen_domain_timer", 0.0)), dur)
		state["zen_domain_dps"] = float(dps_table[lv - 1])
		SoundFX.play("win")
		ctx.spawn_shock_ring(0.0, 0.0, 18.0, Color(0.50, 0.93, 0.60), 0.75)
		var critters: Array = state.get("critters", [])
		for c_v in critters:
			var c: Dictionary = c_v
			c["on_fire"] = false
			c["frozen_timer"] = 0.0
			if String(c.get("kind", "")) == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		var woks: Array = state.get("woks", [])
		for w_v in woks:
			var w: Dictionary = w_v
			w["on_fire"] = false
			w["frozen_timer"] = 0.0
		ctx.add_floater(0.0, 0.0, "🦫 绝对情绪稳定领域 %.1fs! 全图免疫+攻速+45%!" % dur, Color(0.50, 0.93, 0.60), 20)
	elif hid == "platypus":
		p["ult_cd"] = 21.0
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
		var count_table: Array = [5, 7, 9]
		var dmg_table: Array = [110.0, 150.0, 200.0]
		var count: int = int(count_table[lv - 1])
		var dmg: float = float(dmg_table[lv - 1])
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
					{"speed": 16.0, "aoe": 3.2, "armor_bypass": 1.0, "apply_acid": true, "status_dur": 6.0, "is_hero_skill": true}
				)
		ctx.add_floater(0.0, 0.0, "🦆 特工毒水空投 ×%d!! 全图灭火+剧毒轰炸!" % count, Color(0.18, 0.88, 0.78), 20)

	ctx.award_xp(p, 15)
