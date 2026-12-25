class_name CoopSystem
extends RefCounted
## Mandatory dynamic 2P cooperative mechanics:
## Relay Catch Combo Core, Heavy 2P Twin-Lift & rubber-band tether,
## Twin Resonance Bells, Dual Hero Ultimate, Koala Co-op Wakeup, and Ancient Dragon Sneeze.
## Layer: Gameplay (Level 3 — depends on MatchContext, NavigationSystem, CombatSystem, TurretSystem).


# === DEPENDENCIES ===

const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const NavigationSystemRef = preload("res://src/gameplay/navigation_system.gd")
const CombatSystemRef = preload("res://src/gameplay/combat_system.gd")
const TurretSystemRef = preload("res://src/gameplay/turret_system.gd")


# === PUBLIC API ===

## Transforms a teammate-tossed ingredient into a golden Shield-Breaker Combo Core.
static func trigger_relay_catch(ctx: MatchContextRef, catcher: Dictionary, _raw_kind: String) -> String:
	var state: Dictionary = ctx.state
	SoundFX.play("relay_combo")
	var coop: Dictionary = state.get("coop", {})
	coop["relay_count"] = int(coop.get("relay_count", 0)) + 1
	coop["synergy_score"] = int(coop.get("synergy_score", 0)) + 25

	var cx: float = float(catcher.get("x", 0.0))
	var cz: float = float(catcher.get("z", 0.0))
	ctx.spawn_particles(cx, cz, Color(1.0, 0.85, 0.30), 18)
	ctx.spawn_shock_ring(cx, cz, 2.6, Color(0.30, 0.80, 1.0), 0.42)
	ctx.add_floater(cx, cz, "🌟 双人接力合体弹!! (破盾2.6×)", Color(1.0, 0.85, 0.30), 18)

	if int(coop["relay_count"]) % 2 == 0:
		ctx.add_gems(1, cx, cz - 0.6, "接力连携!")

	if float(state.get("time_freeze_timer", 0.0)) > 0.0:
		ctx.spawn_ground_item("combo_core", cx + 0.7, cz)
		ctx.add_floater(cx, cz - 0.6, "⏱️ 怀表双倍合体弹!", Color(0.88, 0.68, 1.0), 15)

	return "combo_core"


## Handles 2-player cooperative lifting and placing of heavy turrets.
## Returns true if a heavy turret was linked or released; false if waiting for partner.
static func try_heavy_lift(ctx: MatchContextRef, p: Dictionary, c: Dictionary) -> bool:
	var state: Dictionary = ctx.state
	var coop: Dictionary = state.get("coop", {})
	var players: Array = state.get("players", [])
	var critters: Array = state.get("critters", [])

	# Release if currently carrying together
	var hc_v: Variant = coop.get("heavy_carrier", null)
	if hc_v is Dictionary:
		var hc: Dictionary = hc_v
		var cr: Dictionary = hc["critter"]
		var p1: Dictionary = players[0]
		var p2: Dictionary = players[1]
		var mx: float = (float(p1.get("x", 0.0)) + float(p2.get("x", 0.0))) * 0.5
		var mz: float = (float(p1.get("z", 0.0)) + float(p2.get("z", 0.0))) * 0.5

		var stage: Dictionary = state.get("stage", {})
		var turret_pads: Array = stage.get("turret_pads", [])
		var best_pad: Dictionary = {}
		var best_d: float = 3.2
		for pad_v in turret_pads:
			var pad: Dictionary = pad_v
			var pad_id: String = String(pad.get("id", ""))
			var occupied: bool = false
			for o_v in critters:
				var o: Dictionary = o_v
				if o != cr and String(o.get("pad_id", "")) == pad_id:
					occupied = true
					break
			if occupied:
				continue
			var pv: Vector3 = pad["pos"]
			var d: float = Vector2(mx, mz).distance_to(Vector2(pv.x, pv.z))
			if d < best_d:
				best_d = d
				best_pad = pad

		if not best_pad.is_empty():
			var pv: Vector3 = best_pad["pos"]
			cr["x"] = pv.x
			cr["z"] = pv.z
			cr["pad_id"] = String(best_pad.get("id", ""))
			ctx.add_floater(pv.x, pv.z, "🔥 双人重炮就位!", Color(0.50, 0.93, 0.60), 17)
		else:
			var pt: Vector2 = NavigationSystemRef.clamp_to_nearest_island(state, mx, mz, 0.8)
			cr["x"] = pt.x
			cr["z"] = pt.y
			cr["pad_id"] = ""

		cr["carried_by"] = ""
		p1["holding"] = null
		p2["holding"] = null
		coop["heavy_carrier"] = null
		SoundFX.play("drop")
		return true

	# Check if partner is already waiting on THIS heavy turret
	var hw_v: Variant = coop.get("heavy_waiting", null)
	if hw_v is Dictionary:
		var hw: Dictionary = hw_v
		if int(hw.get("critter_id", -1)) == int(c.get("id", -2)) \
		and int(hw.get("player_id", -1)) != int(p.get("id", -1)):
			var mate: Dictionary = {}
			for pl_v in players:
				var pl: Dictionary = pl_v
				if int(pl.get("id", -1)) == int(hw.get("player_id", -2)):
					mate = pl
					break
			var cx: float = float(c.get("x", 0.0))
			var cz: float = float(c.get("z", 0.0))
			if not mate.is_empty() and Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0))).distance_to(Vector2(cx, cz)) < 3.6:
				coop["heavy_waiting"] = null
				coop["heavy_carrier"] = {
					"critter": c,
					"p1_id": int(mate.get("id", 1)),
					"p2_id": int(p.get("id", 2)),
				}
				coop["synergy_score"] = int(coop.get("synergy_score", 0)) + 20
				c["carried_by"] = "coop"
				c["pad_id"] = ""
				mate["holding"] = {"type": "heavy_coop", "ref": c}
				p["holding"] = {"type": "heavy_coop", "ref": c}
				SoundFX.play("heavy_link")
				ctx.spawn_particles(cx, cz, Color(1.0, 0.85, 0.30), 18)
				ctx.add_floater(cx, cz, "🤝 双人合抬成功! 一起搬去新塔位!", Color(1.0, 0.85, 0.30), 18)
				return true

	# Start waiting window for partner to join
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	coop["heavy_waiting"] = {
		"critter_id": int(c.get("id", 0)),
		"player_id": int(p.get("id", 0)),
		"timer": 4.5,
		"x": cx,
		"z": cz,
	}
	SoundFX.play("alert")
	ctx.add_floater(cx, cz, "🤝 太重了! 快叫队友按 F/K 一起来抬!", Color(1.0, 0.82, 0.32), 16)
	return false


## Rings one of the Twin Co-op Bell Towers; ringing both within 2.8s shatters Boss shields.
static func try_ring_bell(ctx: MatchContextRef, _p: Dictionary, side: String, pos: Vector3) -> void:
	var state: Dictionary = ctx.state
	var coop: Dictionary = state.get("coop", {})
	if side == "left":
		coop["bell_left_timer"] = 2.8
	else:
		coop["bell_right_timer"] = 2.8

	SoundFX.play("bell")
	ctx.spawn_shock_ring(pos.x, pos.z, 3.2, Color(1.0, 0.85, 0.35), 0.4)

	var both: bool = float(coop.get("bell_left_timer", 0.0)) > 0.0 and float(coop.get("bell_right_timer", 0.0)) > 0.0
	if both or bool(state.get("is_solo", false)):
		coop["bell_left_timer"] = 0.0
		coop["bell_right_timer"] = 0.0
		coop["sync_breaks"] = int(coop.get("sync_breaks", 0)) + 1
		coop["synergy_score"] = int(coop.get("synergy_score", 0)) + (50 if both else 20)
		SoundFX.play("coop_bell_sync")
		state["shake"] = 0.55
		ctx.spawn_shock_ring(0.0, 0.0, 26.0, Color(1.0, 0.85, 0.30), 0.78)

		var shield_mult: float = 1.0 if both else 0.5
		var shattered_boss: bool = false
		var enemies: Array = state.get("enemies", [])
		for e_v in enemies:
			var e: Dictionary = e_v
			e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 3.5 if both else 2.0)
			if bool(e.get("is_boss", false)) and float(e.get("coop_shield_hp", 0.0)) > 0.0:
				e["coop_shield_hp"] = maxf(
					0.0,
					float(e["coop_shield_hp"]) - float(e.get("coop_shield_max", 0.0)) * shield_mult
				)
				if float(e["coop_shield_hp"]) <= 0.0:
					e["vuln_timer"] = 6.5
					shattered_boss = true

		var reward: int = 50 if both else 25
		state["gold"] = int(state.get("gold", 0)) + reward
		if shattered_boss:
			ctx.add_gems(1, 0.0, -1.0, "双钟破盾!")
		ctx.add_floater(
			0.0,
			0.0,
			"🔔 双钟共鸣震荡!! 粉碎 Boss 护盾 + 暴击易伤 +%dG!" % reward if both else "🔔 单人敲钟(削弱50%护盾 · 双人可秒破!)",
			Color(1.0, 0.88, 0.32),
			21
		)
	else:
		ctx.add_floater(pos.x, pos.z, "🔔 已敲响! 队友 2.8s 内快敲另一侧钟楼!", Color(1.0, 0.88, 0.32), 16)


## Registers a hero signature skill cast (R / O); triggers Dual Hero Rainbow Smite when P1 & P2 cast within 1.6s.
static func try_dual_hero_combo(ctx: MatchContextRef, p: Dictionary) -> void:
	var state: Dictionary = ctx.state
	var coop: Dictionary = state.get("coop", {})
	var now: float = float(state.get("time", 0.0))
	if int(p.get("id", 1)) == 1:
		coop["p1_skill_time"] = now
	else:
		coop["p2_skill_time"] = now

	if float(coop.get("dual_combo_cd", 0.0)) <= 0.0 \
	and absf(float(coop.get("p1_skill_time", -99.0)) - float(coop.get("p2_skill_time", -99.0))) <= 1.6:
		coop["dual_combo_cd"] = 11.0
		coop["dual_ults"] = int(coop.get("dual_ults", 0)) + 1
		coop["synergy_score"] = int(coop.get("synergy_score", 0)) + 60
		SoundFX.play("dual_ultimate")
		state["shake"] = 0.65
		ctx.spawn_shock_ring(0.0, 0.0, 26.0, Color(1.0, 0.45, 0.72), 0.90)
		ctx.add_floater(0.0, 0.0, "🌈 R+O 双雄同放招牌技 · 虹光天罚!! 全屏真伤 + 破盾 + 树屋+1HP!", Color(1.0, 0.85, 0.32), 23)
		ctx.add_gems(1, 0.0, -1.0, "双雄虹光!")
		state["base_hp"] = mini(int(state.get("max_base_hp", 10)), int(state.get("base_hp", 0)) + 1)

		var min_x: float = CombatSystemRef.get_stage_min_x(state)
		var enemies: Array = state.get("enemies", [])
		for e_v in enemies:
			var e: Dictionary = e_v
			CombatSystemRef.apply_damage(
				ctx,
				e,
				210.0,
				{"is_combo_ammo": true, "is_hero_skill": true, "armor_bypass": 1.0, "dmg_type": "true", "hits_burrowed": true}
			)
			e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 2.5)
			if not bool(e.get("is_boss", false)) and not bool(e.get("fleeing", false)):
				e["x"] = maxf(min_x, float(e.get("x", 0.0)) - 2.4)


## Wakes a sleeping Koala or hypnotized teammate; waking Koala drops co-op lightning!
static func wake_koala_coop(ctx: MatchContextRef, koala: Dictionary, waker: Variant) -> void:
	var state: Dictionary = ctx.state
	koala["sleep_timer"] = 0.0
	koala["awake_timer"] = 0.0
	var is_koala: bool = String(koala.get("hero_id", "")) == "koala"
	var kx: float = float(koala.get("x", 0.0))
	var kz: float = float(koala.get("z", 0.0))
	ctx.spawn_particles(kx, kz, Color(1.0, 0.85, 0.35), 18)

	if not is_koala:
		SoundFX.play("bell")
		koala["boost_timer"] = 2.5
		koala["boost_mult"] = 1.25
		if waker is Dictionary:
			(waker as Dictionary)["boost_timer"] = 2.5
			(waker as Dictionary)["boost_mult"] = 1.25
			var coop: Dictionary = state.get("coop", {})
			coop["synergy_score"] = int(coop.get("synergy_score", 0)) + 20
			ctx.add_floater(kx, kz, "⚡ 拍醒队友! 解除风铃催眠!", Color(0.96, 0.72, 1.0), 17)
		return

	koala["rage_timer"] = 4.5
	SoundFX.play("thunder")

	if waker is Dictionary:
		var waker_d: Dictionary = waker
		waker_d["boost_timer"] = 3.5
		waker_d["boost_mult"] = 1.32
		var coop: Dictionary = state.get("coop", {})
		coop["synergy_score"] = int(coop.get("synergy_score", 0)) + 25
		ctx.add_floater(kx, kz, "⚡ 拍醒粉毛衣考拉! 起床气双人天雷!!", Color(1.0, 0.85, 0.35), 18)

		var t: Dictionary = CombatSystemRef.find_most_dangerous_enemy(state)
		if not t.is_empty():
			ctx.spawn_lightning_bolt(float(t.get("x", 0.0)), float(t.get("z", 0.0)), Color(0.98, 0.78, 0.86))
			CombatSystemRef.apply_damage(
				ctx,
				t,
				175.0,
				{"is_hero_skill": true, "is_combo_ammo": true, "armor_bypass": 1.0, "dmg_type": "true", "hits_burrowed": true}
			)
			t["stun_timer"] = maxf(float(t.get("stun_timer", 0.0)), 2.4)


## Unleashes the full-screen Ancient Dragon Sneeze after both levers are pulled at 100% charge.
static func trigger_dragon_sneeze(ctx: MatchContextRef) -> void:
	var state: Dictionary = ctx.state
	state["ult_energy"] = 0.0
	state["lever_left_timer"] = 0.0
	state["lever_right_timer"] = 0.0
	state["dragon_sneeze_timer"] = 1.8
	state["shake"] = 0.65
	SoundFX.play("sneeze")
	ctx.add_floater(0.0, 0.0, "🌳 古橡树净世金光!! 全屏石精重创清场!!", Color(1.0, 0.85, 0.32), 24)

	var enemies: Array = state.get("enemies", [])
	for e_v in enemies:
		var e: Dictionary = e_v
		var dmg: float = 320.0 if bool(e.get("is_boss", false)) else 260.0
		CombatSystemRef.apply_damage(
			ctx,
			e,
			dmg,
			{"is_hero_skill": true, "is_combo_ammo": true, "armor_bypass": 1.0, "dmg_type": "true", "hits_burrowed": true}
		)
		e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 2.8)
		var carried_v: Variant = e.get("carrying_critter", null)
		if carried_v is Dictionary:
			TurretSystemRef.rescue_critter(ctx, carried_v as Dictionary, null)
			e["carrying_critter"] = null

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


## Updates co-op window timers and applies the Heavy 2P Carry soft rubber-band tether & midpoint sync.
static func update_coop(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	var coop: Dictionary = state.get("coop", {})

	coop["bell_left_timer"] = maxf(0.0, float(coop.get("bell_left_timer", 0.0)) - dt)
	coop["bell_right_timer"] = maxf(0.0, float(coop.get("bell_right_timer", 0.0)) - dt)
	coop["dual_combo_cd"] = maxf(0.0, float(coop.get("dual_combo_cd", 0.0)) - dt)

	var hw_v: Variant = coop.get("heavy_waiting", null)
	if hw_v is Dictionary:
		var hw: Dictionary = hw_v
		hw["timer"] = float(hw.get("timer", 0.0)) - dt
		if float(hw["timer"]) <= 0.0:
			coop["heavy_waiting"] = null

	var hc_v: Variant = coop.get("heavy_carrier", null)
	var players: Array = state.get("players", [])
	if hc_v is Dictionary and players.size() >= 2:
		var hc: Dictionary = hc_v
		var cr: Dictionary = hc["critter"]
		var p1: Dictionary = players[0]
		var p2: Dictionary = players[1]
		var p1x: float = float(p1.get("x", 0.0))
		var p1z: float = float(p1.get("z", 0.0))
		var p2x: float = float(p2.get("x", 0.0))
		var p2z: float = float(p2.get("z", 0.0))
		var d: float = Vector2(p1x, p1z).distance_to(Vector2(p2x, p2z))
		if d > 3.2:
			var dx: float = (p2x - p1x) / d
			var dz: float = (p2z - p1z) / d
			var pull: float = (d - 3.2) * 3.0 * dt
			if NavigationSystemRef.is_walkable(state, p1x + dx * pull, p1z + dz * pull, p1):
				p1["x"] = p1x + dx * pull
				p1["z"] = p1z + dz * pull
			if NavigationSystemRef.is_walkable(state, p2x - dx * pull, p2z - dz * pull, p2):
				p2["x"] = p2x - dx * pull
				p2["z"] = p2z - dz * pull
		cr["x"] = (float(p1.get("x", 0.0)) + float(p2.get("x", 0.0))) * 0.5
		cr["z"] = (float(p1.get("z", 0.0)) + float(p2.get("z", 0.0))) * 0.5
