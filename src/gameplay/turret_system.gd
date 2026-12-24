class_name TurretSystem
extends RefCounted
## Living Critter Turret lifecycle, strict Binary Reload feeding rules,
## summon/upgrade pricing, rescue, and automated firing loop.
## Layer: Gameplay (Level 2 — depends on MatchContext & CombatSystem).


# === DEPENDENCIES ===

const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const CombatSystemRef = preload("res://src/gameplay/combat_system.gd")

const MAX_TURRET_LEVEL: int = 5


# === PUBLIC API ===

## Instantiates a Living Critter Turret entity and attaches its 3D model to entities_root.
static func make_critter(
	ctx: MatchContextRef,
	kind: String,
	x: float,
	z: float,
	pad_id: String = "",
	spent: int = 0
) -> Dictionary:
	var meta: Dictionary = GameData.get_critter(kind)
	var node: Node3D = ModelFactory.create_critter_node(kind)
	node.position = Vector3(x, 0.0, z)
	if is_instance_valid(ctx.entities_root):
		ctx.entities_root.add_child(node)

	var c: Dictionary = {
		"id": ctx.alloc_id(),
		"kind": kind,
		"level": 1,
		"x": x,
		"z": z,
		"pad_id": pad_id,
		"spent_gold": spent,
		"is_heavy": bool(meta.get("heavy", false)),
		"carried_by": "",
		"stolen_by": "",
		"cooldown": 0.0,
		"recoil": 0.0,
		"aim_yaw": 0.0,
		"aim_charge": 0.0,
		"combo_powered": false,
		"on_fire": false,
		"frozen_timer": 0.0,
		"node": node,
	}

	if kind == "dragon":
		var raw_charges: Array = meta["raw_charges"]
		var fried_charges: Array = meta["fried_charges"]
		c["charges"] = int(raw_charges[0])
		c["max_ammo"] = int(fried_charges[0])
		c["charge_type"] = "raw_chili"
		c["heat"] = 0.0
		c["overheated"] = false
	elif kind == "turtle":
		var max_hps: Array = meta["max_hp"]
		c["hp"] = float(max_hps[0])
		c["max_hp"] = float(max_hps[0])
		c["grumpy"] = false
	elif kind == "slime":
		var max_ammos: Array = meta["max_ammo"]
		c["element"] = "frost"
		c["ammo"] = int(max_ammos[0])
		c["max_ammo"] = int(max_ammos[0])
	else:
		var max_ammos: Array = meta["max_ammo"]
		c["ammo"] = int(max_ammos[0])
		c["max_ammo"] = int(max_ammos[0])
		c["spicy_timer"] = 0.0

	return c


## Returns true while the turret still has ammo/charges remaining to fire.
static func is_critter_loaded(c: Dictionary) -> bool:
	var k: String = String(c.get("kind", ""))
	if k == "turtle":
		return false
	if k == "dragon":
		return int(c.get("charges", 0)) > 0
	return int(c.get("ammo", 0)) > 0


## Returns true only when the turret is at 100% full ammo/charges (or full HP for barricade).
## Towers below 100% can always be topped up to 100%; towers at 100% reject further normal refills.
static func is_critter_full(c: Dictionary, feed_kind: String = "") -> bool:
	var k: String = String(c.get("kind", ""))
	var meta: Dictionary = GameData.get_critter(k)
	var li: int = clampi(int(c.get("level", 1)) - 1, 0, MAX_TURRET_LEVEL - 1)
	if k == "turtle":
		return float(c.get("hp", 0.0)) >= float(c.get("max_hp", 1.0)) and not bool(c.get("grumpy", false))
	if k == "dragon":
		var raw_arr: Array = meta["raw_charges"]
		var fried_arr: Array = meta["fried_charges"]
		var cur_charges: int = int(c.get("charges", 0))
		if feed_kind == "fried_chili":
			var target_fried: int = int(fried_arr[clampi(li, 0, fried_arr.size() - 1)])
			return String(c.get("charge_type", "")) == "fried_chili" and cur_charges >= target_fried
		if feed_kind == "raw_chili":
			var target_raw: int = int(raw_arr[clampi(li, 0, raw_arr.size() - 1)])
			return cur_charges >= target_raw
		return cur_charges >= maxi(1, int(c.get("max_ammo", 1)))
	var max_arr: Array = meta["max_ammo"]
	var target_max: int = int(max_arr[clampi(li, 0, max_arr.size() - 1)])
	return int(c.get("ammo", 0)) >= target_max


## Counts how many critters of `kind` are currently deployed on the map.
static func count_critter(state: Dictionary, kind: String) -> int:
	var cnt: int = 0
	var critters: Array = state.get("critters", [])
	for c_v in critters:
		var c: Dictionary = c_v
		if String(c.get("kind", "")) == kind:
			cnt += 1
	return cnt


## Returns the gold cost to build `kind` (unlimited tower count — no cap).
static func get_summon_cost(state: Dictionary, kind: String) -> int:
	var meta: Dictionary = GameData.get_critter(kind)
	var owned: int = count_critter(state, kind)
	var mult: float = 1.0 if owned == 0 else 1.45
	var mods: Dictionary = state.get("mods", {})
	return int(round(float(meta.get("cost", 50)) * mult * float(mods.get("cost_mult", 1.0))))


## Returns the in-place upgrade gold cost for critter `c` (up to Lv.5), or 0 if not eligible.
static func get_upgrade_cost(state: Dictionary, c: Dictionary) -> int:
	var level: int = int(c.get("level", 1))
	if level >= MAX_TURRET_LEVEL or String(c.get("carried_by", "")) != "" \
	or String(c.get("stolen_by", "")) != "" or String(c.get("pad_id", "")) == "":
		return 0
	var meta: Dictionary = GameData.get_critter(String(c.get("kind", "")))
	var costs: Array = meta["upgrade_costs"]
	var mods: Dictionary = state.get("mods", {})
	var idx: int = clampi(level - 1, 0, costs.size() - 1)
	return int(round(float(costs[idx]) * float(mods.get("cost_mult", 1.0))))


## Builds a critter tower directly on an empty pad with half-loaded starter ammo.
static func build_tower_at_pad(ctx: MatchContextRef, p: Dictionary, kind: String, pad: Dictionary) -> bool:
	var state: Dictionary = ctx.state
	var pad_id: String = String(pad.get("id", ""))
	var pv: Vector3 = pad["pos"]
	var critters: Array = state.get("critters", [])
	for o_v in critters:
		if String((o_v as Dictionary).get("pad_id", "")) == pad_id:
			return false

	var meta: Dictionary = GameData.get_critter(kind)
	var cost: int = get_summon_cost(state, kind)
	if cost < 0:
		SoundFX.play("alert")
		ctx.add_floater(pv.x, pv.z, "%s已达上限!" % String(meta.get("short", kind)), Color(1.0, 0.56, 0.68), 15)
		return false
	if int(state.get("gold", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(pv.x, pv.z, "金币不足! 建%s需 %dG" % [String(meta.get("short", kind)), cost], Color(1.0, 0.85, 0.35), 15)
		return false

	state["gold"] = int(state["gold"]) - cost
	var nc: Dictionary = make_critter(ctx, kind, pv.x, pv.z, pad_id, cost)
	if kind == "dragon":
		var starter_charges: int = maxi(1, int(ceil(float(nc.get("charges", 6)) * 0.5)))
		nc["charges"] = starter_charges
	elif kind != "turtle":
		var starter_ammo: int = maxi(1, int(ceil(float(nc.get("max_ammo", 12)) * 0.5)))
		nc["ammo"] = starter_ammo
	critters.append(nc)

	SoundFX.play("summon")
	ctx.spawn_particles(pv.x, pv.z, Color(1.0, 0.86, 0.32), 18)
	ctx.spawn_shock_ring(pv.x, pv.z, 2.0, Color(1.0, 0.86, 0.32), 0.34)
	ctx.add_floater(pv.x, pv.z, "🏠 建好 %s! -%dG" % [String(meta.get("short", kind)), cost], Color(1.0, 0.88, 0.35), 17)
	ctx.award_xp(p, 8)
	return true


## Upgrades a critter by 1 level (up to Lv.5) and refills its ammo/charges/HP to the new tier.
static func upgrade_critter_level(c: Dictionary) -> void:
	var cur_lv: int = int(c.get("level", 1))
	if cur_lv >= MAX_TURRET_LEVEL:
		return
	c["level"] = cur_lv + 1
	var ck: String = String(c.get("kind", ""))
	var meta: Dictionary = GameData.get_critter(ck)
	var li: int = clampi(int(c["level"]) - 1, 0, MAX_TURRET_LEVEL - 1)
	c["on_fire"] = false
	c["frozen_timer"] = 0.0
	if ck == "dragon":
		var fried_charges: Array = meta["fried_charges"]
		c["heat"] = 0.0
		c["overheated"] = false
		c["charges"] = int(fried_charges[li])
		c["max_ammo"] = int(fried_charges[li])
		c["charge_type"] = "fried_chili"
	elif ck == "turtle":
		var max_hps: Array = meta["max_hp"]
		c["max_hp"] = float(max_hps[li])
		c["hp"] = float(c["max_hp"])
		c["grumpy"] = false
	else:
		var max_ammos: Array = meta["max_ammo"]
		c["max_ammo"] = int(max_ammos[li])
		c["ammo"] = int(c["max_ammo"])


## Reloads all critters on the field (optionally as combo-powered overloaded shots).
static func reload_all_critters(ctx: MatchContextRef, combo_powered: bool = false) -> void:
	var critters: Array = ctx.state.get("critters", [])
	for c_v in critters:
		var c: Dictionary = c_v
		var ck: String = String(c.get("kind", ""))
		var meta: Dictionary = GameData.get_critter(ck)
		var li: int = clampi(int(c.get("level", 1)) - 1, 0, MAX_TURRET_LEVEL - 1)
		c["on_fire"] = false
		c["frozen_timer"] = 0.0
		if combo_powered:
			c["combo_powered"] = true
		if ck == "dragon":
			var fried_charges: Array = meta["fried_charges"]
			c["heat"] = 0.0
			c["overheated"] = false
			c["charges"] = int(fried_charges[li]) + (2 if combo_powered else 0)
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "combo_core" if combo_powered else "fried_chili"
		elif ck == "turtle":
			c["hp"] = float(c.get("max_hp", 130.0))
			c["grumpy"] = false
		else:
			var max_ammos: Array = meta["max_ammo"]
			c["ammo"] = int(max_ammos[li])
			c["max_ammo"] = int(c["ammo"])
		ctx.spawn_particles(
			float(c.get("x", 0.0)),
			float(c.get("z", 0.0)),
			Color(1.0, 0.85, 0.30) if combo_powered else Color(0.50, 0.93, 0.60),
			8
		)


## Feeds an ingredient or Co-op Combo Core to critter `c`:
## refills to 100% whenever below full, and rejects normal refills once already at 100%.
static func feed_critter(ctx: MatchContextRef, c: Dictionary, kind: String, feeder: Variant = null) -> bool:
	var state: Dictionary = ctx.state
	var is_combo: bool = (kind == "combo_core")
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))

	if not is_combo and is_critter_full(c, kind):
		if feeder is Dictionary:
			SoundFX.play("alert")
			ctx.add_floater(cx, cz, "弹药已满! 无需再填", Color(1.0, 0.85, 0.35), 14)
		return false

	var ck: String = String(c.get("kind", ""))
	var meta: Dictionary = GameData.get_critter(ck)
	var li: int = clampi(int(c.get("level", 1)) - 1, 0, MAX_TURRET_LEVEL - 1)
	if feeder is Dictionary:
		ctx.award_xp(feeder as Dictionary, 10 if is_combo else 4)

	if float(c.get("aim_charge", 0.0)) >= 0.35 and bool(c.get("is_heavy", false)):
		var coop: Dictionary = state.get("coop", {})
		coop["synergy_score"] = int(coop.get("synergy_score", 0)) + 30
		SoundFX.play("heavy_link")
		ctx.add_floater(cx, cz, "🔥 双人瞄准+装弹 · 3×合体超载!!", Color(1.0, 0.85, 0.35), 18)

	if is_combo:
		c["combo_powered"] = true
		c["on_fire"] = false
		c["frozen_timer"] = 0.0
		if ck == "dragon":
			var fried_charges: Array = meta["fried_charges"]
			c["heat"] = 0.0
			c["overheated"] = false
			c["charges"] = int(fried_charges[li]) + 2
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "combo_core"
		elif ck == "turtle":
			c["hp"] = float(c.get("max_hp", 100.0))
			c["grumpy"] = false
		else:
			var max_ammos: Array = meta["max_ammo"]
			c["ammo"] = int(max_ammos[li])
			c["max_ammo"] = int(c["ammo"])
		SoundFX.play("relay_combo")
		ctx.spawn_particles(cx, cz, Color(1.0, 0.85, 0.30), 20)
		ctx.add_floater(cx, cz, "🌟 合体超载满弹!!", Color(1.0, 0.85, 0.30), 17)
		return true

	c["combo_powered"] = false
	if ck == "dragon":
		if bool(c.get("overheated", false)) or bool(c.get("on_fire", false)) or float(c.get("frozen_timer", 0.0)) > 0.0:
			return false
		var mods: Dictionary = state.get("mods", {})
		var hm: float = (0.0 if float(state.get("zen_domain_timer", 0.0)) > 0.0 else 1.0) * float(mods.get("heat_mult", 1.0))
		if kind == "fried_chili":
			var fried_charges: Array = meta["fried_charges"]
			c["charges"] = int(fried_charges[li])
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "fried_chili"
			c["heat"] = minf(100.0, float(c.get("heat", 0.0)) + 24.0 * hm)
			ctx.add_floater(cx, cz, "🔥 爆炒满装(%d发)!" % int(c["charges"]), Color(1.0, 0.62, 0.16), 15)
		else:
			var raw_charges: Array = meta["raw_charges"]
			c["charges"] = int(raw_charges[li])
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "raw_chili"
			c["heat"] = minf(100.0, float(c.get("heat", 0.0)) + 16.0 * hm)
			ctx.add_floater(cx, cz, "🌶 生辣满装(%d发)" % int(c["charges"]), Color(1.0, 0.85, 0.35), 14)
		SoundFX.play("chomp")
		if float(c["heat"]) >= 100.0:
			c["overheated"] = true
			c["on_fire"] = true
			SoundFX.play("alert")
			ctx.add_floater(cx, cz, "🔥 火龙过热起火! 快浇冰水!", Color(1.0, 0.30, 0.42), 17)
		return true
	elif ck == "slime":
		var max_ammos: Array = meta["max_ammo"]
		c["ammo"] = int(max_ammos[li])
		c["max_ammo"] = int(c["ammo"])
		if kind == "ice_water":
			c["element"] = "frost"
			SoundFX.play("splash")
			ctx.add_floater(cx, cz, "❄️ 寒霜满装(%d)" % int(c["ammo"]), Color(0.28, 0.80, 0.90), 15)
		else:
			c["element"] = "acid"
			SoundFX.play("chomp")
			ctx.add_floater(cx, cz, "🧪 强酸满装(%d)" % int(c["ammo"]), Color(0.66, 0.85, 0.12), 15)
		return true
	elif ck == "turtle":
		c["hp"] = float(c.get("max_hp", 280.0))
		c["grumpy"] = false
		SoundFX.play("bell")
		ctx.add_floater(cx, cz, "🛡️ 哨所耐久修满!", Color(0.50, 0.93, 0.60), 15)
		return true
	else:
		var max_ammos: Array = meta["max_ammo"]
		c["ammo"] = int(max_ammos[li])
		c["max_ammo"] = int(c["ammo"])
		if ck == "frog" and kind == "fried_chili":
			c["spicy_timer"] = 6.5
		SoundFX.play("chomp")
		ctx.add_floater(cx, cz, "满弹装填(%d)" % int(c["ammo"]), Color(0.50, 0.93, 0.60), 14)
		return true


## Attempts to feed the nearest eligible critter within `radius` of (x, z).
## Returns: 0 = no target, 1 = fed successfully, 2 = near an already-full critter.
static func try_feed_nearby(
	ctx: MatchContextRef,
	x: float,
	z: float,
	kind: String,
	radius: float,
	feeder: Variant = null
) -> int:
	var is_combo: bool = (kind == "combo_core")
	var best_e: Dictionary = {}
	var best_ed: float = radius
	var near_l: Dictionary = {}
	var best_ld: float = 2.0
	var origin: Vector2 = Vector2(x, z)
	var critters: Array = ctx.state.get("critters", [])

	for c_v in critters:
		var c: Dictionary = c_v
		if String(c.get("carried_by", "")) != "" or String(c.get("stolen_by", "")) != "" \
		or float(c.get("frozen_timer", 0.0)) > 0.0:
			continue
		var ck: String = String(c.get("kind", ""))
		if ck == "turtle" and not is_combo and kind != "raw_berry":
			continue
		if not is_combo and ck == "dragon" and (
			kind == "raw_berry" or bool(c.get("overheated", false)) or bool(c.get("on_fire", false))
		):
			continue
		if not is_combo and (ck == "frog" or ck == "greedfrog") and kind == "ice_water":
			continue

		var d: float = origin.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0))))
		if is_combo or not is_critter_full(c, kind):
			if d < best_ed:
				best_ed = d
				best_e = c
		elif feeder != null and d < best_ld:
			best_ld = d
			near_l = c

	if not best_e.is_empty():
		return 1 if feed_critter(ctx, best_e, kind, feeder) else 0
	if not near_l.is_empty() and feeder != null:
		SoundFX.play("alert")
		ctx.add_floater(float(near_l.get("x", 0.0)), float(near_l.get("z", 0.0)), "弹药已满! 无需再填", Color(1.0, 0.85, 0.35), 14)
		return 2
	return 0


## Rescues a stolen critter onto an empty turret pad or the nearest walkable island.
static func rescue_critter(ctx: MatchContextRef, c: Dictionary, near_p: Variant) -> void:
	ctx.rescue_critter_to_pad(c, near_p)


## Updates all deployed critters: cooldowns, heat decay, turtle regen, and targeting/firing.
static func update_critters(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	var critters: Array = state.get("critters", [])
	var players: Array = state.get("players", [])
	var coop: Dictionary = state.get("coop", {})
	var aiming_map: Dictionary = coop.get("aiming", {})
	var mods: Dictionary = state.get("mods", {})
	var global_dmg_mult: float = float(mods.get("damage_mult", 1.0))
	var global_haste_mult: float = float(mods.get("haste_mult", 1.0))
	var frenzy_active: bool = float(state.get("frenzy_timer", 0.0)) > 0.0
	var zen_active: bool = float(state.get("zen_domain_timer", 0.0)) > 0.0

	for c_v in critters:
		var c: Dictionary = c_v
		var ck: String = String(c.get("kind", ""))
		c["recoil"] = maxf(0.0, float(c.get("recoil", 0.0)) - dt * 5.0)
		if zen_active:
			c["on_fire"] = false
			c["frozen_timer"] = 0.0
			if ck == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		if float(c.get("frozen_timer", 0.0)) > 0.0:
			c["frozen_timer"] = maxf(0.0, float(c["frozen_timer"]) - dt)
			continue
		if String(c.get("carried_by", "")) != "" or String(c.get("stolen_by", "")) != "" \
		or String(c.get("pad_id", "")) == "":
			continue

		var cid: int = int(c.get("id", 0))
		if not aiming_map.values().has(cid):
			c["aim_charge"] = maxf(0.0, float(c.get("aim_charge", 0.0)) - dt * 0.55)

		var cx: float = float(c.get("x", 0.0))
		var cz: float = float(c.get("z", 0.0))
		var aim_charge: float = float(c.get("aim_charge", 0.0))
		var haste: float = global_haste_mult * (1.65 if frenzy_active else 1.0) * (1.45 if zen_active else 1.0) * (1.0 + aim_charge * 0.65)
		for pl_v in players:
			var pl: Dictionary = pl_v
			if String(pl.get("hero_id", "")) == "koala" and float(pl.get("sleep_timer", 0.0)) <= 0.0 \
			and Vector2(float(pl.get("x", 0.0)), float(pl.get("z", 0.0))).distance_to(Vector2(cx, cz)) < 4.5:
				haste *= 1.22

		if float(c.get("cooldown", 0.0)) > 0.0:
			c["cooldown"] = float(c["cooldown"]) - dt * haste

		var meta: Dictionary = GameData.get_critter(ck)
		var li: int = clampi(int(c.get("level", 1)) - 1, 0, MAX_TURRET_LEVEL - 1)
		var dmult: float = global_dmg_mult * (1.0 + aim_charge * 0.85) * (1.45 if bool(c.get("combo_powered", false)) else 1.0)

		if ck == "turtle":
			_update_turtle(c, meta, li, dt)
		elif ck == "frog":
			_update_frog(ctx, c, meta, li, dmult, dt)
		elif ck == "dragon":
			_update_dragon(ctx, c, meta, li, dmult, dt)
		elif ck == "slime":
			_update_slime(ctx, c, meta, li, dmult)
		elif ck == "hedgehog":
			_update_hedgehog(ctx, c, meta, li, dmult)
		elif ck == "greedfrog":
			_update_greedfrog(ctx, c, meta, li, dmult)


# === PRIVATE HELPERS ===

static func _update_turtle(c: Dictionary, meta: Dictionary, li: int, dt: float) -> void:
	var regens: Array = meta["regen"]
	var reg: float = float(regens[li])
	if reg > 0.0 and not bool(c.get("grumpy", false)) and float(c.get("hp", 0.0)) < float(c.get("max_hp", 1.0)):
		c["hp"] = minf(float(c["max_hp"]), float(c["hp"]) + reg * dt)


static func _update_frog(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, li: int, dmult: float, dt: float) -> void:
	if float(c.get("spicy_timer", 0.0)) > 0.0:
		c["spicy_timer"] = float(c["spicy_timer"]) - dt
	if bool(c.get("on_fire", false)) or int(c.get("ammo", 0)) <= 0 or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, float(meta.get("range", 8.0)))
	if t.is_empty():
		return

	c["ammo"] = int(c["ammo"]) - 1
	c["recoil"] = 1.0
	c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
	var cds: Array = meta["cd"]
	var dmgs: Array = meta["dmg"]
	var pierces: Array = meta["pierce"]
	c["cooldown"] = float(cds[li]) * (0.62 if float(c.get("spicy_timer", 0.0)) > 0.0 else 1.0)
	var is_c: bool = bool(c.get("combo_powered", false))
	CombatSystemRef.spawn_projectile(
		ctx,
		"rainbow_seed" if is_c else "seed",
		cx,
		cz,
		t,
		float(dmgs[li]) * dmult,
		{
			"speed": 17.0,
			"aoe": 2.3 if is_c else 0.0,
			"armor_bypass": 1.0 if is_c else float(pierces[li]),
			"is_combo_ammo": is_c,
		}
	)
	if int(c["ammo"]) <= 0:
		c["combo_powered"] = false
	SoundFX.play("pop")


static func _update_dragon(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, li: int, dmult: float, dt: float) -> void:
	if not bool(c.get("overheated", false)) and float(c.get("heat", 0.0)) > 0.0:
		c["heat"] = maxf(0.0, float(c["heat"]) - dt * 5.0)
	if bool(c.get("on_fire", false)) or bool(c.get("overheated", false)) \
	or int(c.get("charges", 0)) <= 0 or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, float(meta.get("range", 8.0)))
	if t.is_empty():
		return

	c["charges"] = int(c["charges"]) - 1
	c["recoil"] = 1.0
	c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
	var is_c: bool = bool(c.get("combo_powered", false)) or String(c.get("charge_type", "")) == "combo_core"
	var is_s: bool = is_c or String(c.get("charge_type", "")) == "fried_chili"
	c["cooldown"] = float(meta.get("fried_cd", 1.0)) if is_s else float(meta.get("raw_cd", 1.2))
	var fried_dmgs: Array = meta["fried_dmg"]
	var raw_dmgs: Array = meta["raw_dmg"]
	var aoes: Array = meta["aoe"]
	var bd: float = float(fried_dmgs[li]) if is_s else float(raw_dmgs[li])
	var aim_boosted: bool = float(c.get("aim_charge", 0.0)) >= 0.45
	CombatSystemRef.spawn_projectile(
		ctx,
		"combo_fire" if is_c else ("super_fire" if is_s else "raw_fire"),
		cx,
		cz,
		t,
		bd * dmult * (1.75 if aim_boosted else 1.0),
		{
			"speed": 13.5,
			"aoe": float(aoes[li]),
			"armor_bypass": 1.0 if is_s else 0.15,
			"is_combo_ammo": is_c or aim_boosted,
		}
	)
	if int(c["charges"]) <= 0:
		c["combo_powered"] = false
		c["charge_type"] = "raw_chili"
	SoundFX.play("pop")


static func _update_slime(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, li: int, dmult: float) -> void:
	if bool(c.get("on_fire", false)) or int(c.get("ammo", 0)) <= 0 or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, float(meta.get("range", 8.0)))
	if t.is_empty():
		return

	c["ammo"] = int(c["ammo"]) - 1
	c["recoil"] = 1.0
	c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
	var cds: Array = meta["cd"]
	var dmgs: Array = meta["dmg"]
	var aoes: Array = meta["aoe"]
	c["cooldown"] = float(cds[li])
	var is_c: bool = bool(c.get("combo_powered", false))
	var elem: String = String(c.get("element", "frost"))
	CombatSystemRef.spawn_projectile(
		ctx,
		"dual_blob" if is_c else ("acid_blob" if elem == "acid" else "frost_blob"),
		cx,
		cz,
		t,
		float(dmgs[li]) * dmult,
		{
			"speed": 13.0,
			"aoe": float(aoes[li]),
			"armor_bypass": 1.0 if (is_c or elem == "acid") else 0.25,
			"slow": 0.48 if (is_c or elem == "frost") else 0.0,
			"apply_acid": is_c or elem == "acid",
			"is_combo_ammo": is_c,
		}
	)
	if int(c["ammo"]) <= 0:
		c["combo_powered"] = false
	SoundFX.play("pop")


static func _update_hedgehog(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, li: int, dmult: float) -> void:
	if bool(c.get("on_fire", false)) or int(c.get("ammo", 0)) <= 0 or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var first: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, float(meta.get("range", 8.0)))
	if first.is_empty():
		return

	c["ammo"] = int(c["ammo"]) - 1
	c["recoil"] = 1.0
	c["aim_yaw"] = atan2(float(first.get("x", 0.0)) - cx, float(first.get("z", 0.0)) - cz)
	var cds: Array = meta["cd"]
	var dmgs: Array = meta["dmg"]
	var jumps_arr: Array = meta["jumps"]
	c["cooldown"] = float(cds[li])
	SoundFX.play("magic")

	var is_c: bool = bool(c.get("combo_powered", false))
	var jumps: int = 6 if is_c else int(jumps_arr[li])
	var hit_list: Array = [first]
	var cur: Dictionary = first
	var enemies: Array = ctx.state.get("enemies", [])
	for _s in range(1, jumps):
		var nxt: Dictionary = {}
		var bd: float = 5.4
		var cur_pos: Vector2 = Vector2(float(cur.get("x", 0.0)), float(cur.get("z", 0.0)))
		for cand_v in enemies:
			var cand: Dictionary = cand_v
			if hit_list.has(cand) or float(cand.get("hp", 0.0)) <= 0.0:
				continue
			var d: float = cur_pos.distance_to(Vector2(float(cand.get("x", 0.0)), float(cand.get("z", 0.0))))
			if d < bd:
				bd = d
				nxt = cand
		if nxt.is_empty():
			break
		hit_list.append(nxt)
		cur = nxt

	var base_dmg: float = float(dmgs[li]) * dmult
	for en_v in hit_list:
		var en: Dictionary = en_v
		var sh: float = 1.6 if float(en.get("slow_timer", 0.0)) > 0.0 else 1.0
		CombatSystemRef.apply_damage(
			ctx,
			en,
			base_dmg * sh,
			{"armor_bypass": 1.0 if is_c else 0.55, "is_combo_ammo": is_c}
		)
		ctx.spawn_particles(float(en.get("x", 0.0)), float(en.get("z", 0.0)), Color(1.0, 0.85, 0.30), 4)

	if int(c["ammo"]) <= 0:
		c["combo_powered"] = false


static func _update_greedfrog(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, li: int, dmult: float) -> void:
	if bool(c.get("on_fire", false)) or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, float(meta.get("range", 9.0)))
	if t.is_empty():
		return

	var cds: Array = meta["cd"]
	var dmgs: Array = meta["dmg"]
	var gold_dmgs: Array = meta["gold_dmg"]
	var aoes: Array = meta["aoe"]
	var gold_cost: int = int(meta.get("gold_cost", 20))
	var is_c: bool = bool(c.get("combo_powered", false))

	if int(c.get("ammo", 0)) > 0:
		c["ammo"] = int(c["ammo"]) - 1
		c["recoil"] = 1.0
		c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
		c["cooldown"] = float(cds[li])
		CombatSystemRef.spawn_projectile(
			ctx,
			"gold_cannon" if is_c else "seed",
			cx,
			cz,
			t,
			(float(gold_dmgs[li]) if is_c else float(dmgs[li])) * dmult,
			{
				"speed": 14.5,
				"aoe": float(aoes[li]) if is_c else 1.6,
				"armor_bypass": 1.0 if is_c else 0.25,
				"is_combo_ammo": is_c,
			}
		)
		if int(c["ammo"]) <= 0:
			c["combo_powered"] = false
		SoundFX.play("coin" if is_c else "pop")
	elif int(ctx.state.get("gold", 0)) >= gold_cost:
		ctx.state["gold"] = int(ctx.state["gold"]) - gold_cost
		c["recoil"] = 1.0
		c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
		c["cooldown"] = float(cds[li])
		CombatSystemRef.spawn_projectile(
			ctx,
			"gold_cannon",
			cx,
			cz,
			t,
			float(gold_dmgs[li]) * dmult,
			{
				"speed": 14.5,
				"aoe": float(aoes[li]),
				"armor_bypass": 1.0,
				"is_combo_ammo": float(c.get("aim_charge", 0.0)) >= 0.4,
			}
		)
		SoundFX.play("coin")
		ctx.add_floater(cx, cz, "🪙 -%dG 吞金炮!" % gold_cost, Color(1.0, 0.85, 0.35), 14)
