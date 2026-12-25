class_name TurretSystem
extends RefCounted
## Living Village Defense Tower lifecycle, partial-to-full refill rules,
## Lv.1-5 progression, Lv.4 dual-branch workshop evolution, 20 branch skills,
## and automated combat/support loop.
## Layer: Gameplay (Level 2 — depends on MatchContext & CombatSystem).


# === DEPENDENCIES ===

const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const CombatSystemRef = preload("res://src/gameplay/combat_system.gd")

const MAX_TURRET_LEVEL: int = 5
const MAX_SKILL_LEVEL: int = 3


# === PUBLIC API ===

## Instantiates a Village Defense Tower entity and attaches its 3D model to entities_root.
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
		"branch": "",
		"skills": {},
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
		"sealed_timer": 0.0,
		"shot_count": 0,
		"bee_cd": 2.5,
		"steam_cd": 3.5,
		"sprinkler_cd": 2.5,
		"income_cd": 8.0,
		"patrol_cd": 2.0,
		"guard_atk_cd": 0.0,
		"fort_hits": 0,
		"invuln_timer": 0.0,
		"invuln_cd": 0.0,
		"militia_nodes": [],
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


## Computes effective max ammo/charges including branch ammo bonuses.
static func get_effective_max_ammo(c: Dictionary, charge_mode: String = "") -> int:
	var k: String = String(c.get("kind", ""))
	var meta: Dictionary = GameData.get_critter(k)
	var li: int = clampi(int(c.get("level", 1)) - 1, 0, MAX_TURRET_LEVEL - 1)
	var bdef: Dictionary = GameData.get_tower_branch_def(k, String(c.get("branch", "")))
	var bonus: int = int(bdef.get("ammo_bonus", 0))
	if k == "dragon":
		if charge_mode == "raw_chili":
			var raw_arr: Array = meta["raw_charges"]
			return int(raw_arr[clampi(li, 0, raw_arr.size() - 1)]) + bonus
		var fried_arr: Array = meta["fried_charges"]
		return int(fried_arr[clampi(li, 0, fried_arr.size() - 1)]) + bonus
	var max_arr: Array = meta.get("max_ammo", [12])
	return int(max_arr[clampi(li, 0, max_arr.size() - 1)]) + bonus


## Returns true only when the turret is at 100% full ammo/charges (or full HP for barricade).
static func is_critter_full(c: Dictionary, feed_kind: String = "") -> bool:
	var k: String = String(c.get("kind", ""))
	if k == "turtle":
		return float(c.get("hp", 0.0)) >= float(c.get("max_hp", 1.0)) and not bool(c.get("grumpy", false))
	if k == "dragon":
		var cur_charges: int = int(c.get("charges", 0))
		if feed_kind == "fried_chili":
			var target_fried: int = get_effective_max_ammo(c, "fried_chili")
			return String(c.get("charge_type", "")) == "fried_chili" and cur_charges >= target_fried
		if feed_kind == "raw_chili":
			var target_raw: int = get_effective_max_ammo(c, "raw_chili")
			return cur_charges >= target_raw
		return cur_charges >= maxi(1, int(c.get("max_ammo", 1)))
	var target_max: int = get_effective_max_ammo(c)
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


## Returns the gold cost for the next level step (Lv.1->2, 2->3, 3->4 branch, 4->5), or 0 at Lv.5.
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


## True when the tower is Lv.3 on a pad and ready for Lv.4 branch evolution.
static func needs_branch_choice(c: Dictionary) -> bool:
	if int(c.get("level", 1)) != 3 or String(c.get("branch", "")) != "":
		return false
	if String(c.get("pad_id", "")) == "" or String(c.get("carried_by", "")) != "" \
	or String(c.get("stolen_by", "")) != "":
		return false
	return not GameData.get_tower_branches(String(c.get("kind", ""))).is_empty()


## True when pressing E/J on this tower opens the 0.2x bullet-time Tower Workshop modal.
static func can_open_workshop(c: Dictionary) -> bool:
	if String(c.get("pad_id", "")) == "" or String(c.get("carried_by", "")) != "" \
	or String(c.get("stolen_by", "")) != "":
		return false
	if GameData.get_tower_branches(String(c.get("kind", ""))).is_empty():
		return false
	return int(c.get("level", 1)) >= 3


## Returns current upgrade level (0..3) of a branch skill on tower `c`.
static func get_tower_skill_lv(c: Dictionary, skill_id: String) -> int:
	var sks_v: Variant = c.get("skills", null)
	if sks_v is Dictionary:
		return int((sks_v as Dictionary).get(skill_id, 0))
	return 0


## Returns gold cost for the next level of `skill_id` on branched tower `c`, or 0 if maxed/invalid.
static func get_tower_skill_cost(state: Dictionary, c: Dictionary, skill_id: String) -> int:
	var branch_id: String = String(c.get("branch", ""))
	if branch_id == "":
		return 0
	var sk_def: Dictionary = GameData.get_tower_skill_def(String(c.get("kind", "")), branch_id, skill_id)
	if sk_def.is_empty():
		return 0
	var cur_lv: int = get_tower_skill_lv(c, skill_id)
	var max_lv: int = int(sk_def.get("max_lv", MAX_SKILL_LEVEL))
	if cur_lv >= max_lv:
		return 0
	var costs: Array = sk_def.get("costs", [80, 130, 195])
	var mods: Dictionary = state.get("mods", {})
	var idx: int = clampi(cur_lv, 0, costs.size() - 1)
	return int(round(float(costs[idx]) * float(mods.get("cost_mult", 1.0))))


## Evolves a Lv.3 tower into `branch_id` (Lv.4), deducting gold and applying branch bonuses.
static func choose_branch(ctx: MatchContextRef, p: Dictionary, c: Dictionary, branch_id: String) -> bool:
	var state: Dictionary = ctx.state
	if not needs_branch_choice(c):
		return false
	var ck: String = String(c.get("kind", ""))
	var bdef: Dictionary = GameData.get_tower_branch_def(ck, branch_id)
	if bdef.is_empty():
		return false
	var cost: int = get_upgrade_cost(state, c)
	if cost <= 0 or int(state.get("gold", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(float(c.get("x", 0.0)), float(c.get("z", 0.0)), "金币不足! 转职需 %dG" % cost, Color(1.0, 0.85, 0.35), 15)
		return false

	state["gold"] = int(state["gold"]) - cost
	c["spent_gold"] = int(c.get("spent_gold", 0)) + cost
	c["branch"] = branch_id
	c["skills"] = {}
	upgrade_critter_level(c)
	if branch_id == "steam_boiler":
		c["heat"] = 0.0
		c["overheated"] = false
		c["on_fire"] = false

	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var bcol: Color = bdef.get("accent", Color(1.0, 0.85, 0.35)) as Color
	SoundFX.play("win")
	ctx.spawn_particles(cx, cz, bcol, 24)
	ctx.spawn_shock_ring(cx, cz, 3.2, bcol, 0.45)
	ctx.add_floater(cx, cz, "%s 改装为 %s!!" % [String(bdef.get("icon", "👑")), String(bdef.get("name", branch_id))], bcol, 19)
	if p is Dictionary and not p.is_empty():
		ctx.award_xp(p, 18)
	return true


## Upgrades one of the 2 exclusive branch skills on a Lv.4/5 tower using gold.
static func upgrade_tower_skill(ctx: MatchContextRef, p: Dictionary, c: Dictionary, skill_id: String) -> bool:
	var state: Dictionary = ctx.state
	var cost: int = get_tower_skill_cost(state, c, skill_id)
	if cost <= 0:
		return false
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	if int(state.get("gold", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(cx, cz, "金币不足! 技能需 %dG" % cost, Color(1.0, 0.85, 0.35), 15)
		return false

	state["gold"] = int(state["gold"]) - cost
	c["spent_gold"] = int(c.get("spent_gold", 0)) + cost
	var sks: Dictionary = c.get("skills", {})
	var new_lv: int = int(sks.get(skill_id, 0)) + 1
	sks[skill_id] = new_lv
	c["skills"] = sks

	var sk_def: Dictionary = GameData.get_tower_skill_def(String(c.get("kind", "")), String(c.get("branch", "")), skill_id)
	SoundFX.play("levelup")
	ctx.spawn_particles(cx, cz, Color(0.45, 0.96, 1.0), 18)
	ctx.spawn_shock_ring(cx, cz, 2.4, Color(0.45, 0.96, 1.0), 0.35)
	ctx.add_floater(
		cx,
		cz,
		"%s %s Lv.%d!" % [String(sk_def.get("icon", "⭐")), String(sk_def.get("name", skill_id)), new_lv],
		Color(0.54, 0.96, 1.0),
		17
	)
	if p is Dictionary and not p.is_empty():
		ctx.award_xp(p, 10)
	return true


## Upgrades an already-branched Lv.4 tower to Lv.5 from inside the workshop modal.
static func upgrade_branched_to_lv5(ctx: MatchContextRef, p: Dictionary, c: Dictionary) -> bool:
	var state: Dictionary = ctx.state
	if int(c.get("level", 1)) != 4 or String(c.get("branch", "")) == "":
		return false
	var cost: int = get_upgrade_cost(state, c)
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	if cost <= 0 or int(state.get("gold", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(cx, cz, "金币不足! 升至Lv.5需 %dG" % cost, Color(1.0, 0.85, 0.35), 15)
		return false

	state["gold"] = int(state["gold"]) - cost
	c["spent_gold"] = int(c.get("spent_gold", 0)) + cost
	upgrade_critter_level(c)
	SoundFX.play("win")
	ctx.spawn_particles(cx, cz, Color(1.0, 0.86, 0.24), 26)
	ctx.spawn_shock_ring(cx, cz, 3.6, Color(1.0, 0.86, 0.24), 0.48)
	ctx.add_floater(cx, cz, "👑 终极晋升 Lv.5!!", Color(1.0, 0.88, 0.30), 20)
	if p is Dictionary and not p.is_empty():
		ctx.award_xp(p, 16)
	return true


## Aggregates global Lucky Treasury casino/arcade bonuses across all deployed towers.
static func get_lucky_treasury_bonuses(state: Dictionary) -> Dictionary:
	var discount: int = 0
	var slot_luck: float = 0.0
	for c_v in state.get("critters", []):
		var c: Dictionary = c_v
		if String(c.get("branch", "")) != "lucky_treasury" or String(c.get("pad_id", "")) == "":
			continue
		slot_luck += 0.05
		var charm_lv: int = get_tower_skill_lv(c, "lucky_charm")
		if charm_lv == 1:
			discount += 10
			slot_luck += 0.07
		elif charm_lv == 2:
			discount += 18
			slot_luck += 0.14
		elif charm_lv >= 3:
			discount += 26
			slot_luck += 0.24
	return {
		"arcade_discount": mini(35, discount),
		"slot_luck": minf(0.38, slot_luck),
	}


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
	var bdef: Dictionary = GameData.get_tower_branch_def(ck, String(c.get("branch", "")))
	c["on_fire"] = false
	c["frozen_timer"] = 0.0
	c["sealed_timer"] = 0.0
	if ck == "dragon":
		var full_ch: int = get_effective_max_ammo(c, "fried_chili")
		c["heat"] = 0.0
		c["overheated"] = false
		c["charges"] = full_ch
		c["max_ammo"] = full_ch
		c["charge_type"] = "fried_chili"
	elif ck == "turtle":
		var max_hps: Array = meta["max_hp"]
		var hp_mult: float = float(bdef.get("hp_mult", 1.0))
		c["max_hp"] = round(float(max_hps[li]) * hp_mult)
		c["hp"] = float(c["max_hp"])
		c["grumpy"] = false
	else:
		var full_a: int = get_effective_max_ammo(c)
		c["max_ammo"] = full_a
		c["ammo"] = full_a


## Reloads all critters on the field (optionally as combo-powered overloaded shots).
static func reload_all_critters(ctx: MatchContextRef, combo_powered: bool = false) -> void:
	var critters: Array = ctx.state.get("critters", [])
	for c_v in critters:
		var c: Dictionary = c_v
		var ck: String = String(c.get("kind", ""))
		c["on_fire"] = false
		c["frozen_timer"] = 0.0
		c["sealed_timer"] = 0.0
		if combo_powered:
			c["combo_powered"] = true
		if ck == "dragon":
			var full_ch: int = get_effective_max_ammo(c, "fried_chili")
			c["heat"] = 0.0
			c["overheated"] = false
			c["charges"] = full_ch + (2 if combo_powered else 0)
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "combo_core" if combo_powered else "fried_chili"
		elif ck == "turtle":
			c["hp"] = float(c.get("max_hp", 280.0))
			c["grumpy"] = false
		else:
			var full_a: int = get_effective_max_ammo(c)
			c["ammo"] = full_a
			c["max_ammo"] = full_a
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
		c["sealed_timer"] = 0.0
		if ck == "dragon":
			c["heat"] = 0.0
			c["overheated"] = false
			c["charges"] = get_effective_max_ammo(c, "fried_chili") + 2
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "combo_core"
		elif ck == "turtle":
			c["hp"] = float(c.get("max_hp", 280.0))
			c["grumpy"] = false
		else:
			var full_a: int = get_effective_max_ammo(c)
			c["ammo"] = full_a
			c["max_ammo"] = full_a
		SoundFX.play("relay_combo")
		ctx.spawn_particles(cx, cz, Color(1.0, 0.85, 0.30), 20)
		ctx.add_floater(cx, cz, "🌟 合体超载满弹!!", Color(1.0, 0.85, 0.30), 17)
		return true

	c["combo_powered"] = false
	if ck == "dragon":
		var is_boiler: bool = String(c.get("branch", "")) == "steam_boiler"
		if not is_boiler and (bool(c.get("overheated", false)) or bool(c.get("on_fire", false)) or float(c.get("frozen_timer", 0.0)) > 0.0):
			return false
		var mods: Dictionary = state.get("mods", {})
		var hm: float = (0.0 if (is_boiler or float(state.get("zen_domain_timer", 0.0)) > 0.0) else 1.0) * float(mods.get("heat_mult", 1.0))
		if kind == "fried_chili":
			var full_f: int = get_effective_max_ammo(c, "fried_chili")
			c["charges"] = full_f
			c["max_ammo"] = full_f
			c["charge_type"] = "fried_chili"
			c["heat"] = minf(100.0, float(c.get("heat", 0.0)) + 24.0 * hm)
			ctx.add_floater(cx, cz, "🔥 爆炒满装(%d发)!" % full_f, Color(1.0, 0.62, 0.16), 15)
		else:
			var full_r: int = get_effective_max_ammo(c, "raw_chili")
			c["charges"] = full_r
			c["max_ammo"] = full_r
			c["charge_type"] = "raw_chili"
			c["heat"] = minf(100.0, float(c.get("heat", 0.0)) + 16.0 * hm)
			ctx.add_floater(cx, cz, "🌶 生辣满装(%d发)" % full_r, Color(1.0, 0.85, 0.35), 14)
		SoundFX.play("chomp")
		if not is_boiler and float(c["heat"]) >= 100.0:
			c["overheated"] = true
			c["on_fire"] = true
			SoundFX.play("alert")
			ctx.add_floater(cx, cz, "🔥 火炮过热起火! 快浇冰水!", Color(1.0, 0.30, 0.42), 17)
		return true
	elif ck == "slime":
		var full_s: int = get_effective_max_ammo(c)
		c["ammo"] = full_s
		c["max_ammo"] = full_s
		if kind == "ice_water":
			c["element"] = "frost"
			SoundFX.play("splash")
			ctx.add_floater(cx, cz, "❄️ 寒霜满装(%d)" % full_s, Color(0.28, 0.80, 0.90), 15)
		else:
			c["element"] = "acid"
			SoundFX.play("chomp")
			ctx.add_floater(cx, cz, "🧪 强酸满装(%d)" % full_s, Color(0.66, 0.85, 0.12), 15)
		return true
	elif ck == "turtle":
		c["hp"] = float(c.get("max_hp", 280.0))
		c["grumpy"] = false
		SoundFX.play("bell")
		ctx.add_floater(cx, cz, "🛡️ 哨所耐久修满!", Color(0.50, 0.93, 0.60), 15)
		return true
	else:
		var full_o: int = get_effective_max_ammo(c)
		c["ammo"] = full_o
		c["max_ammo"] = full_o
		if ck == "frog" and kind == "fried_chili":
			c["spicy_timer"] = 6.5
		SoundFX.play("chomp")
		ctx.add_floater(cx, cz, "满弹装填(%d)" % full_o, Color(0.50, 0.93, 0.60), 14)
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


## Updates all deployed critters: cooldowns, branch auras/actives, heat decay, turtle regen, and firing.
static func update_critters(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	var critters: Array = state.get("critters", [])
	var players: Array = state.get("players", [])
	var woks: Array = state.get("woks", [])
	var coop: Dictionary = state.get("coop", {})
	var aiming_map: Dictionary = coop.get("aiming", {})
	var mods: Dictionary = state.get("mods", {})
	var global_dmg_mult: float = float(mods.get("damage_mult", 1.0))
	var global_haste_mult: float = float(mods.get("haste_mult", 1.0))
	var frenzy_active: bool = float(state.get("frenzy_timer", 0.0)) > 0.0
	var zen_active: bool = float(state.get("zen_domain_timer", 0.0)) > 0.0

	# Collect active Alchemy Mill tailwind aura emitters & boost nearby woks
	var mill_auras: Array = []
	for w_v in woks:
		var w: Dictionary = w_v
		if float(w.get("cook_boost", 1.0)) < 1.35:
			w["cook_boost"] = 1.0
	for mc_v in critters:
		var mc: Dictionary = mc_v
		if String(mc.get("branch", "")) == "alchemy_mill" and String(mc.get("pad_id", "")) != "" \
		and String(mc.get("stolen_by", "")) == "" and float(mc.get("frozen_timer", 0.0)) <= 0.0 \
		and float(mc.get("sealed_timer", 0.0)) <= 0.0:
			var tw_lv: int = get_tower_skill_lv(mc, "tailwind_wok")
			if tw_lv > 0:
				var haste_add: float = 0.18 if tw_lv == 1 else (0.32 if tw_lv == 2 else 0.48)
				var wok_mult: float = 1.6 if tw_lv == 1 else (2.1 if tw_lv == 2 else 2.8)
				var mpos: Vector2 = Vector2(float(mc.get("x", 0.0)), float(mc.get("z", 0.0)))
				mill_auras.append({"pos": mpos, "haste": haste_add})
				for w_v in woks:
					var w: Dictionary = w_v
					if mpos.distance_to(Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))) <= 11.0:
						w["cook_boost"] = maxf(float(w.get("cook_boost", 1.0)), wok_mult)

	for c_v in critters:
		var c: Dictionary = c_v
		var ck: String = String(c.get("kind", ""))
		var branch: String = String(c.get("branch", ""))
		c["recoil"] = maxf(0.0, float(c.get("recoil", 0.0)) - dt * 5.0)
		if float(c.get("invuln_timer", 0.0)) > 0.0:
			c["invuln_timer"] = maxf(0.0, float(c["invuln_timer"]) - dt)
		if float(c.get("invuln_cd", 0.0)) > 0.0:
			c["invuln_cd"] = maxf(0.0, float(c["invuln_cd"]) - dt)
		if branch == "steam_boiler":
			c["on_fire"] = false
			c["overheated"] = false
			c["heat"] = 0.0
		if zen_active:
			c["on_fire"] = false
			c["frozen_timer"] = 0.0
			c["sealed_timer"] = 0.0
			if ck == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		if float(c.get("frozen_timer", 0.0)) > 0.0:
			c["frozen_timer"] = maxf(0.0, float(c["frozen_timer"]) - dt)
			continue
		if float(c.get("sealed_timer", 0.0)) > 0.0:
			c["sealed_timer"] = maxf(0.0, float(c["sealed_timer"]) - dt)
			continue
		if String(c.get("carried_by", "")) != "" or String(c.get("stolen_by", "")) != "" \
		or String(c.get("pad_id", "")) == "":
			continue

		var cid: int = int(c.get("id", 0))
		if not aiming_map.values().has(cid):
			c["aim_charge"] = maxf(0.0, float(c.get("aim_charge", 0.0)) - dt * 0.55)

		var cx: float = float(c.get("x", 0.0))
		var cz: float = float(c.get("z", 0.0))
		var c_pos: Vector2 = Vector2(cx, cz)
		var aim_charge: float = float(c.get("aim_charge", 0.0))
		var haste: float = global_haste_mult * (1.65 if frenzy_active else 1.0) * (1.45 if zen_active else 1.0) * (1.0 + aim_charge * 0.65)
		for pl_v in players:
			var pl: Dictionary = pl_v
			if String(pl.get("hero_id", "")) == "koala" and float(pl.get("sleep_timer", 0.0)) <= 0.0 \
			and Vector2(float(pl.get("x", 0.0)), float(pl.get("z", 0.0))).distance_to(c_pos) < 4.5:
				haste *= 1.22
		for aura_v in mill_auras:
			var aura: Dictionary = aura_v
			if c_pos.distance_to(aura["pos"] as Vector2) <= 8.5:
				haste *= (1.0 + float(aura["haste"]))

		if float(c.get("cooldown", 0.0)) > 0.0:
			c["cooldown"] = float(c["cooldown"]) - dt * haste

		var meta: Dictionary = GameData.get_critter(ck)
		var bdef: Dictionary = GameData.get_tower_branch_def(ck, branch)
		var li: int = clampi(int(c.get("level", 1)) - 1, 0, MAX_TURRET_LEVEL - 1)
		var b_dmg_mult: float = float(bdef.get("dmg_mult", 1.0))
		var dmult: float = global_dmg_mult * b_dmg_mult * (1.0 + aim_charge * 0.85) * (1.45 if bool(c.get("combo_powered", false)) else 1.0)

		# Periodic active branch skills (bees, steam pulse, sprinkler, militia, treasury income)
		_update_branch_actives(ctx, c, branch, dt)

		if ck == "turtle":
			_update_turtle(c, meta, li, dt)
		elif ck == "frog":
			_update_frog(ctx, c, meta, bdef, li, dmult, dt)
		elif ck == "dragon":
			_update_dragon(ctx, c, meta, bdef, li, dmult, dt)
		elif ck == "slime":
			_update_slime(ctx, c, meta, li, dmult)
		elif ck == "hedgehog":
			_update_hedgehog(ctx, c, meta, bdef, li, dmult)
		elif ck == "greedfrog":
			_update_greedfrog(ctx, c, meta, bdef, li, dmult)


# === PRIVATE BRANCH ACTIVE SKILLS ===

static func _update_branch_actives(ctx: MatchContextRef, c: Dictionary, branch: String, dt: float) -> void:
	if branch == "":
		return
	var state: Dictionary = ctx.state
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var c_pos: Vector2 = Vector2(cx, cz)

	# 1. Beehive Guard Bees — prioritizes & stuns poacher thieves!
	if branch == "beehive":
		var bee_lv: int = get_tower_skill_lv(c, "guard_bees")
		if bee_lv > 0:
			c["bee_cd"] = float(c.get("bee_cd", 2.5)) - dt
			if float(c["bee_cd"]) <= 0.0:
				var target_e: Dictionary = {}
				var best_d: float = 16.0
				for e_v in state.get("enemies", []):
					var e: Dictionary = e_v
					if float(e.get("hp", 0.0)) <= 0.0:
						continue
					var d: float = c_pos.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0))))
					if String(e.get("kind", "")) == "poacher" and d <= 22.0:
						target_e = e
						break
					if d < best_d:
						best_d = d
						target_e = e
				if not target_e.is_empty():
					c["bee_cd"] = 4.6 - float(bee_lv) * 0.65
					var b_dmg: float = 75.0 if bee_lv == 1 else (130.0 if bee_lv == 2 else 200.0)
					var tx: float = float(target_e.get("x", 0.0))
					var tz: float = float(target_e.get("z", 0.0))
					CombatSystemRef.apply_damage(ctx, target_e, b_dmg, {"armor_bypass": 0.6, "dmg_type": "phys"})
					target_e["stun_timer"] = maxf(float(target_e.get("stun_timer", 0.0)), 1.8)
					if target_e.get("carrying_critter", null) is Dictionary:
						ctx.rescue_critter_to_pad(target_e["carrying_critter"] as Dictionary, null)
						target_e["carrying_critter"] = null
					SoundFX.play("magic")
					ctx.spawn_particles(tx, tz, Color(1.0, 0.84, 0.18), 10)
					ctx.add_floater(tx, tz, "🐝 护塔蜂群! 震晕!", Color(1.0, 0.86, 0.24), 15)

	# 2. Steam Boiler — Steam Pulse knockback & Auto Sprinkler firefighting!
	elif branch == "steam_boiler":
		var sp_lv: int = get_tower_skill_lv(c, "steam_pulse")
		if sp_lv > 0:
			c["steam_cd"] = float(c.get("steam_cd", 3.5)) - dt
			if float(c["steam_cd"]) <= 0.0:
				var hit_any: bool = false
				var p_dmg: float = 65.0 if sp_lv == 1 else (110.0 if sp_lv == 2 else 170.0)
				var stun_d: float = 0.7 if sp_lv == 1 else (1.1 if sp_lv == 2 else 1.6)
				for e_v in state.get("enemies", []):
					var e: Dictionary = e_v
					if float(e.get("hp", 0.0)) <= 0.0:
						continue
					if c_pos.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 6.8:
						CombatSystemRef.apply_damage(ctx, e, p_dmg, {"armor_bypass": 0.4, "dmg_type": "blast", "hits_burrowed": true})
						CombatSystemRef.apply_knockback(e, 1.8)
						e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), stun_d)
						hit_any = true
				if hit_any:
					c["steam_cd"] = 6.5 - float(sp_lv) * 1.0
					SoundFX.play("splash")
					ctx.spawn_shock_ring(cx, cz, 6.8, Color(0.76, 0.94, 1.0), 0.38)
					ctx.add_floater(cx, cz, "💨 蒸汽冲击波!", Color(0.72, 0.94, 1.0), 15)
		var spr_lv: int = get_tower_skill_lv(c, "auto_sprinkler")
		if spr_lv > 0:
			c["sprinkler_cd"] = float(c.get("sprinkler_cd", 2.5)) - dt
			if float(c["sprinkler_cd"]) <= 0.0:
				var spr_r: float = 9.0 if spr_lv == 1 else (13.0 if spr_lv == 2 else 18.0)
				var put_out: bool = false
				for oc_v in state.get("critters", []):
					var oc: Dictionary = oc_v
					if c_pos.distance_to(Vector2(float(oc.get("x", 0.0)), float(oc.get("z", 0.0)))) <= spr_r:
						if bool(oc.get("on_fire", false)) or bool(oc.get("overheated", false)) or float(oc.get("heat", 0.0)) > 35.0:
							oc["on_fire"] = false
							oc["overheated"] = false
							oc["heat"] = 0.0
							put_out = true
							ctx.spawn_particles(float(oc.get("x", 0.0)), float(oc.get("z", 0.0)), Color(0.32, 0.86, 1.0), 8)
				for w_v in state.get("woks", []):
					var w: Dictionary = w_v
					if bool(w.get("on_fire", false)) and c_pos.distance_to(Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))) <= spr_r:
						w["on_fire"] = false
						put_out = true
						ctx.spawn_particles(float(w.get("x", 0.0)), float(w.get("z", 0.0)), Color(0.32, 0.86, 1.0), 8)
				if put_out:
					c["sprinkler_cd"] = 4.5 if spr_lv == 1 else (3.2 if spr_lv == 2 else 2.0)
					SoundFX.play("splash")
					ctx.spawn_shock_ring(cx, cz, minf(spr_r, 8.0), Color(0.32, 0.86, 1.0), 0.35)
					ctx.add_floater(cx, cz, "🚿 自动洒水灭火!", Color(0.36, 0.88, 1.0), 15)

	# 3. Militia Camp — Acorn Guards melee engagement & Thief Patrol rapid anti-poacher strike!
	elif branch == "militia_camp":
		var g_lv: int = get_tower_skill_lv(c, "acorn_guards")
		if g_lv > 0:
			c["guard_atk_cd"] = maxf(0.0, float(c.get("guard_atk_cd", 0.0)) - dt)
			if float(c["guard_atk_cd"]) <= 0.0:
				var g_dmg: float = 38.0 if g_lv == 1 else (58.0 if g_lv == 2 else 86.0)
				var strikes: int = 0
				for e_v in state.get("enemies", []):
					var e: Dictionary = e_v
					if float(e.get("hp", 0.0)) <= 0.0 or bool(e.get("flying", false)):
						continue
					if c_pos.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= 3.8:
						CombatSystemRef.apply_damage(ctx, e, g_dmg, {"armor_bypass": 0.3, "dmg_type": "phys"})
						e["slow_timer"] = maxf(float(e.get("slow_timer", 0.0)), 1.2)
						e["slow_amt"] = maxf(float(e.get("slow_amt", 0.0)), 0.45)
						ctx.spawn_particles(float(e.get("x", 0.0)), float(e.get("z", 0.0)), Color(1.0, 0.72, 0.32), 4)
						strikes += 1
						if strikes >= g_lv:
							break
				if strikes > 0:
					c["guard_atk_cd"] = 0.95
					SoundFX.play("bonk")
		var tp_lv: int = get_tower_skill_lv(c, "thief_patrol")
		if tp_lv > 0:
			c["patrol_cd"] = float(c.get("patrol_cd", 2.0)) - dt
			if float(c["patrol_cd"]) <= 0.0:
				var prng: float = 15.0 if tp_lv == 1 else (20.0 if tp_lv == 2 else 28.0)
				for e_v in state.get("enemies", []):
					var e: Dictionary = e_v
					if String(e.get("kind", "")) != "poacher" or float(e.get("hp", 0.0)) <= 0.0:
						continue
					var ex: float = float(e.get("x", 0.0))
					var ez: float = float(e.get("z", 0.0))
					if c_pos.distance_to(Vector2(ex, ez)) <= prng:
						c["patrol_cd"] = 3.2
						var pdmg: float = 95.0 if tp_lv == 1 else (155.0 if tp_lv == 2 else 235.0)
						CombatSystemRef.apply_damage(ctx, e, pdmg, {"armor_bypass": 0.75, "dmg_type": "phys"})
						e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 2.2)
						if e.get("carrying_critter", null) is Dictionary:
							ctx.rescue_critter_to_pad(e["carrying_critter"] as Dictionary, null)
							e["carrying_critter"] = null
						SoundFX.play("bonk")
						ctx.spawn_shock_ring(ex, ez, 2.2, Color(1.0, 0.36, 0.42), 0.30)
						ctx.add_floater(ex, ez, "🚨 民兵缉盗! 夺回防御塔!", Color(1.0, 0.84, 0.28), 16)
						break

	# 4. Lucky Treasury — Village Interest passive gold generation!
	elif branch == "lucky_treasury":
		var v_lv: int = get_tower_skill_lv(c, "village_interest")
		if v_lv > 0:
			c["income_cd"] = float(c.get("income_cd", 8.0)) - dt
			if float(c["income_cd"]) <= 0.0:
				c["income_cd"] = 11.0 if v_lv == 1 else (9.0 if v_lv == 2 else 7.0)
				var gain: int = 24 if v_lv == 1 else (42 if v_lv == 2 else 66)
				state["gold"] = int(state.get("gold", 0)) + gain
				SoundFX.play("coin")
				ctx.spawn_particles(cx, cz, Color(1.0, 0.86, 0.24), 10)
				ctx.add_floater(cx, cz, "💰 摇钱屋生息 +%dG" % gain, Color(1.0, 0.86, 0.28), 15)


# === PRIVATE TOWER FIRING HELPERS ===

static func _update_turtle(c: Dictionary, meta: Dictionary, li: int, dt: float) -> void:
	var regens: Array = meta["regen"]
	var reg: float = float(regens[li])
	if reg > 0.0 and not bool(c.get("grumpy", false)) and float(c.get("hp", 0.0)) < float(c.get("max_hp", 1.0)):
		c["hp"] = minf(float(c["max_hp"]), float(c["hp"]) + reg * dt)


static func _update_frog(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, bdef: Dictionary, li: int, dmult: float, dt: float) -> void:
	if float(c.get("spicy_timer", 0.0)) > 0.0:
		c["spicy_timer"] = float(c["spicy_timer"]) - dt
	if bool(c.get("on_fire", false)) or int(c.get("ammo", 0)) <= 0 or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var rng: float = float(meta.get("range", 13.0)) + float(bdef.get("range_bonus", 0.0))
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, rng)
	if t.is_empty():
		return

	c["ammo"] = int(c["ammo"]) - 1
	c["recoil"] = 1.0
	c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
	var cds: Array = meta["cd"]
	var dmgs: Array = meta["dmg"]
	var pierces: Array = meta["pierce"]
	var cd_mult: float = float(bdef.get("cd_mult", 1.0))
	c["cooldown"] = float(cds[li]) * cd_mult * (0.62 if float(c.get("spicy_timer", 0.0)) > 0.0 else 1.0)
	var is_c: bool = bool(c.get("combo_powered", false))
	var branch: String = String(c.get("branch", ""))
	var shat_lv: int = get_tower_skill_lv(c, "shatter_shells") if branch == "crossbow" else 0
	var rp_lv: int = get_tower_skill_lv(c, "rock_piercer") if branch == "crossbow" else 0
	var ht_lv: int = get_tower_skill_lv(c, "honey_tar") if branch == "beehive" else 0

	var opts: Dictionary = {
		"speed": 19.0 if branch == "crossbow" else 17.0,
		"aoe": 2.3 if is_c else 0.0,
		"armor_bypass": 1.0 if (is_c or rp_lv > 0) else float(pierces[li]),
		"dmg_type": "phys",
		"is_combo_ammo": is_c,
		"shatter_count": (1 + shat_lv) if shat_lv > 0 else 0,
		"hp_pct_dmg": (0.04 if rp_lv == 1 else (0.07 if rp_lv == 2 else 0.11)) if rp_lv > 0 else 0.0,
		"slow": (0.35 if ht_lv == 1 else (0.48 if ht_lv == 2 else 0.60)) if ht_lv > 0 else 0.0,
		"honey_vuln": (0.22 if ht_lv == 1 else (0.35 if ht_lv == 2 else 0.50)) if ht_lv > 0 else 0.0,
	}
	CombatSystemRef.spawn_projectile(
		ctx,
		"rainbow_seed" if is_c else ("gold_cannon" if branch == "beehive" else "seed"),
		cx,
		cz,
		t,
		float(dmgs[li]) * dmult,
		opts
	)
	if int(c["ammo"]) <= 0:
		c["combo_powered"] = false
	SoundFX.play("pop")


static func _update_dragon(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, bdef: Dictionary, li: int, dmult: float, dt: float) -> void:
	if not bool(c.get("overheated", false)) and float(c.get("heat", 0.0)) > 0.0:
		c["heat"] = maxf(0.0, float(c["heat"]) - dt * 5.0)
	if bool(c.get("on_fire", false)) or bool(c.get("overheated", false)) \
	or int(c.get("charges", 0)) <= 0 or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var rng: float = float(meta.get("range", 12.2)) + float(bdef.get("range_bonus", 0.0))
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, rng)
	if t.is_empty():
		return

	c["charges"] = int(c["charges"]) - 1
	c["recoil"] = 1.0
	c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
	var is_c: bool = bool(c.get("combo_powered", false)) or String(c.get("charge_type", "")) == "combo_core"
	var is_s: bool = is_c or String(c.get("charge_type", "")) == "fried_chili"
	var cd_mult: float = float(bdef.get("cd_mult", 1.0))
	c["cooldown"] = (float(meta.get("fried_cd", 1.0)) if is_s else float(meta.get("raw_cd", 1.2))) * cd_mult
	var fried_dmgs: Array = meta["fried_dmg"]
	var raw_dmgs: Array = meta["raw_dmg"]
	var aoes: Array = meta["aoe"]
	var bd: float = float(fried_dmgs[li]) if is_s else float(raw_dmgs[li])
	var aim_boosted: bool = float(c.get("aim_charge", 0.0)) >= 0.45
	var branch: String = String(c.get("branch", ""))
	var mp_lv: int = get_tower_skill_lv(c, "magma_pool") if branch == "lava_hearth" else 0
	var ov_lv: int = get_tower_skill_lv(c, "twin_overpressure") if branch == "lava_hearth" else 0

	var over_mult: float = 1.0
	var extra_aoe: float = float(bdef.get("aoe_bonus", 0.0))
	if ov_lv > 0 and (is_s or aim_boosted):
		over_mult = 1.30 if ov_lv == 1 else (1.55 if ov_lv == 2 else 1.85)
		extra_aoe += 0.6 if ov_lv == 1 else (1.0 if ov_lv == 2 else 1.4)

	CombatSystemRef.spawn_projectile(
		ctx,
		"combo_fire" if is_c else ("super_fire" if is_s else "raw_fire"),
		cx,
		cz,
		t,
		bd * dmult * over_mult * (1.75 if aim_boosted else 1.0),
		{
			"speed": 13.5,
			"aoe": float(aoes[li]) + extra_aoe,
			"armor_bypass": 1.0 if is_s else 0.15,
			"dmg_type": "blast",
			"is_combo_ammo": is_c or aim_boosted,
			"magma_dps": (28.0 if mp_lv == 1 else (48.0 if mp_lv == 2 else 74.0)) if mp_lv > 0 else 0.0,
			"magma_dur": (3.5 if mp_lv == 1 else (4.5 if mp_lv == 2 else 5.5)) if mp_lv > 0 else 0.0,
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
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, float(meta.get("range", 12.0)))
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
			"dmg_type": "elem",
			"slow": 0.48 if (is_c or elem == "frost") else 0.0,
			"apply_acid": is_c or elem == "acid",
			"is_combo_ammo": is_c,
		}
	)
	if int(c["ammo"]) <= 0:
		c["combo_powered"] = false
	SoundFX.play("pop")


static func _update_hedgehog(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, bdef: Dictionary, li: int, dmult: float) -> void:
	if bool(c.get("on_fire", false)) or int(c.get("ammo", 0)) <= 0 or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var rng: float = float(meta.get("range", 12.6)) + float(bdef.get("range_bonus", 0.0))
	var first: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, rng)
	if first.is_empty():
		return

	c["ammo"] = int(c["ammo"]) - 1
	c["recoil"] = 1.0
	c["shot_count"] = int(c.get("shot_count", 0)) + 1
	c["aim_yaw"] = atan2(float(first.get("x", 0.0)) - cx, float(first.get("z", 0.0)) - cz)
	var cds: Array = meta["cd"]
	var dmgs: Array = meta["dmg"]
	var jumps_arr: Array = meta["jumps"]
	c["cooldown"] = float(cds[li]) * float(bdef.get("cd_mult", 1.0))
	SoundFX.play("magic")

	var branch: String = String(c.get("branch", ""))
	var is_c: bool = bool(c.get("combo_powered", false))
	var extra_jumps: int = 2 if branch == "railgun" else 0
	var jumps: int = (8 if is_c else int(jumps_arr[li])) + extra_jumps
	var hit_list: Array = [first]
	var cur: Dictionary = first
	var enemies: Array = ctx.state.get("enemies", [])
	for _s in range(1, jumps):
		var nxt: Dictionary = {}
		var bd: float = 5.8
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

	var wet_lv: int = get_tower_skill_lv(c, "wet_conduit") if branch == "railgun" else 0
	var fam_lv: int = get_tower_skill_lv(c, "frost_acid_mist") if branch == "alchemy_mill" else 0
	var base_dmg: float = float(dmgs[li]) * dmult
	for en_v in hit_list:
		var en: Dictionary = en_v
		var has_debuff: bool = float(en.get("slow_timer", 0.0)) > 0.0 or float(en.get("acid_timer", 0.0)) > 0.0 \
			or float(en.get("honey_vuln_timer", 0.0)) > 0.0
		var sh: float = 1.6 if float(en.get("slow_timer", 0.0)) > 0.0 else 1.0
		if wet_lv > 0 and has_debuff:
			sh += (0.50 if wet_lv == 1 else (0.85 if wet_lv == 2 else 1.30))
		CombatSystemRef.apply_damage(
			ctx,
			en,
			base_dmg * sh,
			{"armor_bypass": 1.0 if is_c else 0.58, "dmg_type": "elem", "is_combo_ammo": is_c}
		)
		if fam_lv > 0:
			var sl_amt: float = 0.35 if fam_lv == 1 else (0.48 if fam_lv == 2 else 0.60)
			var shred: float = 0.15 if fam_lv == 1 else (0.25 if fam_lv == 2 else 0.38)
			en["slow_timer"] = maxf(float(en.get("slow_timer", 0.0)), 3.6)
			en["slow_amt"] = maxf(float(en.get("slow_amt", 0.0)), sl_amt)
			en["armor"] = maxf(0.0, float(en.get("armor", 0.0)) - shred * 0.25)
			en["acid_timer"] = maxf(float(en.get("acid_timer", 0.0)), 2.8)
		ctx.spawn_particles(
			float(en.get("x", 0.0)),
			float(en.get("z", 0.0)),
			Color(0.32, 0.94, 0.80) if branch == "alchemy_mill" else Color(1.0, 0.85, 0.30),
			4
		)

	# Railgun Overload Thunder every 5 / 4 / 3 shots
	if branch == "railgun":
		var th_lv: int = get_tower_skill_lv(c, "overload_thunder")
		if th_lv > 0:
			var cadence: int = maxi(3, 6 - th_lv)
			if int(c["shot_count"]) % cadence == 0:
				var toughest: Dictionary = first
				var origin: Vector2 = Vector2(cx, cz)
				for cand_v in enemies:
					var cand: Dictionary = cand_v
					if float(cand.get("hp", 0.0)) > float(toughest.get("hp", 0.0)) \
					and origin.distance_to(Vector2(float(cand.get("x", 0.0)), float(cand.get("z", 0.0)))) <= rng:
						toughest = cand
				var th_dmg: float = 150.0 if th_lv == 1 else (240.0 if th_lv == 2 else 360.0)
				var tx: float = float(toughest.get("x", 0.0))
				var tz: float = float(toughest.get("z", 0.0))
				CombatSystemRef.apply_damage(ctx, toughest, th_dmg, {"armor_bypass": 1.0, "dmg_type": "true", "is_combo_ammo": true})
				ctx.spawn_lightning_bolt(tx, tz, Color(0.45, 0.88, 1.0))
				ctx.spawn_shock_ring(tx, tz, 2.8, Color(0.45, 0.88, 1.0), 0.32)
				ctx.add_floater(tx, tz, "🌩️ 过载天雷! %d" % int(th_dmg), Color(0.45, 0.90, 1.0), 16)

	if int(c["ammo"]) <= 0:
		c["combo_powered"] = false


static func _update_greedfrog(ctx: MatchContextRef, c: Dictionary, meta: Dictionary, bdef: Dictionary, li: int, dmult: float) -> void:
	if bool(c.get("on_fire", false)) or float(c.get("cooldown", 0.0)) > 0.0:
		return
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	var rng: float = float(meta.get("range", 13.2)) + float(bdef.get("range_bonus", 0.0))
	var t: Dictionary = CombatSystemRef.find_enemy_in_range(ctx.state, cx, cz, rng)
	if t.is_empty():
		return

	var cds: Array = meta["cd"]
	var dmgs: Array = meta["dmg"]
	var gold_dmgs: Array = meta["gold_dmg"]
	var aoes: Array = meta["aoe"]
	var gold_cost: int = int(meta.get("gold_cost", 20))
	var is_c: bool = bool(c.get("combo_powered", false))
	var cd_mult: float = float(bdef.get("cd_mult", 1.0))
	var extra_aoe: float = float(bdef.get("aoe_bonus", 0.0))
	var branch: String = String(c.get("branch", ""))
	var sb_lv: int = get_tower_skill_lv(c, "shield_brick") if branch == "gold_meteor" else 0
	var bj_lv: int = get_tower_skill_lv(c, "bounty_jackpot") if branch == "gold_meteor" else 0
	var shield_mult: float = (2.2 if sb_lv == 1 else (3.0 if sb_lv == 2 else 4.0)) if sb_lv > 0 else 0.0
	var bounty_gold: float = (0.35 if bj_lv == 1 else (0.65 if bj_lv == 2 else 1.00)) if bj_lv > 0 else 0.0
	var bounty_gem: float = (0.12 if bj_lv == 1 else (0.22 if bj_lv == 2 else 0.35)) if bj_lv > 0 else 0.0

	if int(c.get("ammo", 0)) > 0:
		c["ammo"] = int(c["ammo"]) - 1
		c["recoil"] = 1.0
		c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
		c["cooldown"] = float(cds[li]) * cd_mult
		CombatSystemRef.spawn_projectile(
			ctx,
			"gold_cannon" if (is_c or branch == "gold_meteor") else "seed",
			cx,
			cz,
			t,
			(float(gold_dmgs[li]) if is_c else float(dmgs[li])) * dmult,
			{
				"speed": 14.5,
				"aoe": (float(aoes[li]) if is_c else 1.6) + extra_aoe,
				"armor_bypass": 1.0 if is_c else 0.30,
				"dmg_type": "blast",
				"is_combo_ammo": is_c,
				"shield_mult": shield_mult,
				"bounty_gold_bonus": bounty_gold,
				"bounty_gem_chance": bounty_gem,
			}
		)
		if int(c["ammo"]) <= 0:
			c["combo_powered"] = false
		SoundFX.play("coin" if is_c else "pop")
	elif int(ctx.state.get("gold", 0)) >= gold_cost:
		ctx.state["gold"] = int(ctx.state["gold"]) - gold_cost
		c["recoil"] = 1.0
		c["aim_yaw"] = atan2(float(t.get("x", 0.0)) - cx, float(t.get("z", 0.0)) - cz)
		c["cooldown"] = float(cds[li]) * cd_mult
		CombatSystemRef.spawn_projectile(
			ctx,
			"gold_cannon",
			cx,
			cz,
			t,
			float(gold_dmgs[li]) * dmult,
			{
				"speed": 14.5,
				"aoe": float(aoes[li]) + extra_aoe,
				"armor_bypass": 1.0,
				"dmg_type": "blast",
				"is_combo_ammo": float(c.get("aim_charge", 0.0)) >= 0.4,
				"shield_mult": shield_mult,
				"bounty_gold_bonus": bounty_gold,
				"bounty_gem_chance": bounty_gem,
			}
		)
		SoundFX.play("coin")
		ctx.add_floater(cx, cz, "🪙 -%dG 吞金炮!" % gold_cost, Color(1.0, 0.85, 0.35), 14)
