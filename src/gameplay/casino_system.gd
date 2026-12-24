class_name CasinoSystem
extends RefCounted
## Dual-economy village casino systems: 10-Gem 3-Reel Slot Machine with tangible on-field
## rewards (+30%/+60% tower ATK, free multi-tower builds, tower level-ups, Thanks for Playing)
## and 50G Lucky Arcade House.
## Layer: Gameplay (Level 3 — depends on MatchContext, CombatSystem, TurretSystem).


# === DEPENDENCIES ===

const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const CombatSystemRef = preload("res://src/gameplay/combat_system.gd")
const TurretSystemRef = preload("res://src/gameplay/turret_system.gd")


# === CONSTANTS ===

const FREE_TOWER_POOL: Array[String] = ["frog", "hedgehog", "dragon", "greedfrog"]


# === PUBLIC API ===

## Validates 10-gem cost, deducts gems, rolls the 3-reel slot machine, and opens the slot modal.
static func try_start_slot_spin(ctx: MatchContextRef, p: Dictionary, station_pos: Vector3) -> bool:
	var state: Dictionary = ctx.state
	var cost: int = GameData.SLOT_MACHINE_COST_GEMS
	if int(state.get("gems", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(
			station_pos.x,
			station_pos.z,
			"需要 %d💎 晶钻! 击杀石精或去游艺屋赚取" % cost,
			Color(0.45, 0.92, 1.0),
			16
		)
		return false

	state["gems"] = int(state["gems"]) - cost
	SoundFX.play("magic")
	ctx.spawn_particles(station_pos.x, station_pos.z, Color(0.32, 0.92, 1.0), 16)

	var symbols: Array = GameData.SLOT_SYMBOLS
	var n: int = symbols.size()
	var miss_idx: int = n - 1
	for idx: int in range(n):
		if String((symbols[idx] as Dictionary).get("id", "")) == "miss":
			miss_idx = idx
			break

	var luck_bonuses: Dictionary = TurretSystemRef.get_lucky_treasury_bonuses(state)
	var slot_luck: float = float(luck_bonuses.get("slot_luck", 0.0))
	var miss_chance: float = maxf(0.04, 0.16 - slot_luck * 0.30)
	var jackpot_chance: float = minf(0.45, 0.22 + slot_luck * 0.70)

	var roll_odds: float = randf()
	var primary: int = 0
	var reels: Array[int] = [0, 0, 0]
	var tier: String = "pair"

	if roll_odds < miss_chance:
		tier = "miss"
		primary = miss_idx
		var win_indices: Array[int] = []
		for idx: int in range(n):
			if idx != miss_idx:
				win_indices.append(idx)
		win_indices.shuffle()
		reels = [win_indices[0], miss_idx, win_indices[1]]
	else:
		var win_indices: Array[int] = []
		for idx: int in range(n):
			if idx != miss_idx:
				win_indices.append(idx)
		primary = win_indices[randi_range(0, win_indices.size() - 1)]
		if roll_odds < miss_chance + jackpot_chance:
			tier = "jackpot"
			reels = [primary, primary, primary]
		else:
			tier = "pair"
			reels = [primary, primary, primary]
			var other: int = win_indices[randi_range(0, win_indices.size() - 1)]
			if other == primary:
				other = miss_idx
			reels[randi_range(0, 2)] = other

	var sym: Dictionary = symbols[primary]
	var sym_id: String = String(sym.get("id", "damage"))
	var summary: String = _build_slot_summary(sym_id, tier)
	var roll: Dictionary = {
		"reels": reels,
		"symbol_idx": primary,
		"symbol": sym,
		"symbol_id": sym_id,
		"tier": tier,
		"summary": summary,
		"station_pos": station_pos,
		"player_id": int(p.get("id", 1)),
	}
	ctx.open_slot_machine(p, roll)
	return true


## Applies the rolled 10-gem slot machine reward to match state and triggers celebration VFX.
static func apply_slot_reward(ctx: MatchContextRef, roll: Dictionary) -> void:
	var state: Dictionary = ctx.state
	if not (state.get("mods", null) is Dictionary):
		state["mods"] = {}
	var mods: Dictionary = state["mods"]
	var sym_v: Variant = roll.get("symbol", {})
	var sym: Dictionary = sym_v if sym_v is Dictionary else {}
	var sym_id: String = String(roll.get("symbol_id", sym.get("id", "damage")))
	var tier: String = String(roll.get("tier", "pair"))
	var is_miss: bool = (tier == "miss" or sym_id == "miss")
	var is_jackpot: bool = (tier == "jackpot" and not is_miss)

	if not (state.get("active_buffs", null) is Array):
		state["active_buffs"] = []
	var active_buffs: Array = state["active_buffs"]

	var station_pos_v: Variant = roll.get("station_pos", Vector3.ZERO)
	var sp: Vector3 = station_pos_v if station_pos_v is Vector3 else Vector3.ZERO
	var sym_col: Color = sym.get("color", Color(1.0, 0.85, 0.30))

	if is_miss:
		SoundFX.play("alert")
		ctx.spawn_particles(sp.x, sp.z, Color(0.62, 0.60, 0.72), 10)
		ctx.add_floater(sp.x, sp.z, "💨 谢谢惠顾！下次一定中大奖！", Color(0.86, 0.80, 0.94), 19)
		return

	var buff_label: String = ""
	if sym_id == "damage":
		var inc: float = 0.60 if is_jackpot else 0.30
		mods["damage_mult"] = float(mods.get("damage_mult", 1.0)) + inc
		buff_label = "⚔️ 全塔攻击+%d%%" % int(round(inc * 100.0))
	elif sym_id == "build_towers":
		var want_cnt: int = 3 if is_jackpot else 2
		var want_lv: int = 3 if is_jackpot else 2
		var built_cnt: int = _spawn_free_towers_batch(ctx, sp, want_cnt, want_lv)
		buff_label = "🏠 空降%d座Lv.%d塔" % [built_cnt, want_lv] if built_cnt > 0 else "🏠 空降折现+%dG" % (want_cnt * 110)
	elif sym_id == "upgrade_towers":
		var upg_cnt: int = _upgrade_random_critters(ctx, 99 if is_jackpot else 2)
		if upg_cnt > 0:
			buff_label = "👑 全场%d塔+1级" % upg_cnt if is_jackpot else "👑 %d座塔+1级" % upg_cnt
		else:
			var fallback_gold: int = 320 if is_jackpot else 180
			state["gold"] = int(state.get("gold", 0)) + fallback_gold
			buff_label = "👑 满级折现 +%dG" % fallback_gold
	elif sym_id == "haste":
		var inc: float = 0.55 if is_jackpot else 0.30
		mods["haste_mult"] = float(mods.get("haste_mult", 1.0)) + inc
		TurretSystemRef.reload_all_critters(ctx, is_jackpot)
		buff_label = "⚡ 全塔攻速+%d%% & 满弹" % int(round(inc * 100.0))
	elif sym_id == "gold_rush":
		var g_amt: int = 520 if is_jackpot else 260
		var h_amt: int = 3 if is_jackpot else 2
		state["gold"] = int(state.get("gold", 0)) + g_amt
		state["base_hp"] = mini(int(state.get("max_base_hp", 10)), int(state.get("base_hp", 0)) + h_amt)
		if is_jackpot:
			ctx.add_gems(4, sp.x, sp.z - 0.7, "777返钻!")
		buff_label = "💰 +%dG & 树屋+%dHP" % [g_amt, h_amt]

	if buff_label != "":
		active_buffs.append(buff_label)

	SoundFX.play("dual_ultimate" if is_jackpot else "win")
	ctx.spawn_shock_ring(sp.x, sp.z, 12.0 if is_jackpot else 6.0, sym_col, 0.62)
	ctx.spawn_particles(sp.x, sp.z, sym_col, 26 if is_jackpot else 16)
	var summary_text: String = String(roll.get("summary", buff_label))
	ctx.add_floater(sp.x, sp.z, "🎰 %s" % summary_text, sym_col, 21 if is_jackpot else 18)


## Runs a 50G weighted spin at the Lucky Arcade House and resolves its immediate village reward.
static func play_lucky_arcade(ctx: MatchContextRef, p: Dictionary, pos: Vector3) -> bool:
	var state: Dictionary = ctx.state
	var cd: float = float(state.get("arcade_cd", 0.0))
	if cd > 0.0:
		SoundFX.play("alert")
		ctx.add_floater(pos.x, pos.z, "🎲 游艺屋冷却中 %.1fs" % cd, Color(1.0, 0.85, 0.35), 14)
		return false

	var luck_bonuses: Dictionary = TurretSystemRef.get_lucky_treasury_bonuses(state)
	var discount: int = int(luck_bonuses.get("arcade_discount", 0))
	var cost: int = maxi(15, GameData.ARCADE_COST_GOLD - discount)
	if int(state.get("gold", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(pos.x, pos.z, "🎲 幸运游艺屋需 %dG!" % cost, Color(1.0, 0.85, 0.35), 15)
		return false

	state["gold"] = int(state["gold"]) - cost
	state["arcade_cd"] = GameData.ARCADE_COOLDOWN_SEC
	state["arcade_spin_timer"] = 1.6

	var outcome: Dictionary = _pick_weighted_arcade_outcome()
	var oid: String = String(outcome.get("id", "gold_jackpot"))

	if oid == "gold_jackpot":
		var gain: int = randi_range(110, 165)
		state["gold"] = int(state["gold"]) + gain
		SoundFX.play("win")
		ctx.spawn_particles(pos.x, pos.z, Color(1.0, 0.84, 0.24), 22)
		ctx.add_floater(pos.x, pos.z, "🪙 幸运金库大爆击! +%dG!!" % gain, Color(1.0, 0.84, 0.24), 19)
	elif oid == "gem_fountain":
		var gem_amt: int = randi_range(3, 5)
		SoundFX.play("magic")
		ctx.spawn_shock_ring(pos.x, pos.z, 4.5, Color(0.32, 0.88, 1.0), 0.50)
		ctx.add_gems(gem_amt, pos.x, pos.z, "晶钻喷泉喷发!")
	elif oid == "village_frenzy":
		TurretSystemRef.reload_all_critters(ctx, false)
		state["frenzy_timer"] = 10.0
		var players: Array = state.get("players", [])
		for pl_v in players:
			var pl: Dictionary = pl_v
			pl["boost_timer"] = maxf(float(pl.get("boost_timer", 0.0)), 8.0)
			pl["boost_mult"] = maxf(float(pl.get("boost_mult", 1.0)), 1.35)
		SoundFX.play("dual_ultimate")
		ctx.spawn_shock_ring(pos.x, pos.z, 18.0, Color(1.0, 0.58, 0.18), 0.65)
		ctx.add_floater(pos.x, pos.z, "⚡ 全村狂欢满弹! 10s极速火力+英雄加速!", Color(1.0, 0.58, 0.18), 19)
	elif oid == "free_tower":
		_spawn_free_towers_batch(ctx, pos, 1, 2)
	elif oid == "treasure_pebble":
		state["gold"] = int(state["gold"]) + 25
		CombatSystemRef.spawn_enemy(ctx, {"lane": "top", "kind": "gem_pebble"})
		SoundFX.play("bell")
		ctx.spawn_particles(pos.x, pos.z, Color(0.42, 0.96, 0.62), 18)
		ctx.add_floater(pos.x, pos.z, "💎 退还25G · 上路刷出送财宝石石精(60G+3💎)!", Color(0.42, 0.96, 0.62), 18)

	ctx.award_xp(p, 5)
	return true


# === PRIVATE HELPERS ===

static func _build_slot_summary(sym_id: String, tier: String) -> String:
	if tier == "miss" or sym_id == "miss":
		return "谢谢惠顾！本次空抽，攒钻再冲一波！"
	var is_jackpot: bool = (tier == "jackpot")
	if sym_id == "damage":
		return "777三连! 所有防御塔攻击力 +60%!!" if is_jackpot else "所有防御塔攻击力 +30%!"
	if sym_id == "build_towers":
		return "777三连! 在空地基免费建造 3 座 Lv.3 防御塔!!" if is_jackpot else "在空地基免费建造 2 座 Lv.2 防御塔!"
	if sym_id == "upgrade_towers":
		return "777三连! 全场所有可升级防御塔统一 +1 级!!" if is_jackpot else "场上随机 2 座防御塔免费 +1 级!"
	if sym_id == "haste":
		return "777三连! 所有塔攻速 +55% & 全塔合体超载满弹!!" if is_jackpot else "所有塔攻速 +30% & 全塔瞬间满弹!"
	if sym_id == "gold_rush":
		return "777三连! 立刻获得 +520G & 树屋 +3HP & 返 4💎!!" if is_jackpot else "立刻获得 +260G & 树屋恢复 +2HP!"
	return "老虎机幸运增益!"


static func _upgrade_random_critters(ctx: MatchContextRef, count: int) -> int:
	var critters: Array = ctx.state.get("critters", [])
	var candidates: Array = []
	for c_v in critters:
		var c: Dictionary = c_v
		var lv: int = int(c.get("level", 1))
		var can_free_upg: bool = lv < 3 or (lv == 4 and String(c.get("branch", "")) != "")
		if can_free_upg and String(c.get("pad_id", "")) != "" \
		and String(c.get("carried_by", "")) == "" and String(c.get("stolen_by", "")) == "":
			candidates.append(c)
	candidates.shuffle()

	var upgraded: int = 0
	for i in range(mini(count, candidates.size())):
		var target_c: Dictionary = candidates[i]
		TurretSystemRef.upgrade_critter_level(target_c)
		upgraded += 1
		var cx: float = float(target_c.get("x", 0.0))
		var cz: float = float(target_c.get("z", 0.0))
		ctx.spawn_particles(cx, cz, Color(0.76, 0.44, 1.0), 20)
		ctx.add_floater(cx, cz, "👑 免费晋升 Lv.%d!" % int(target_c["level"]), Color(0.86, 0.64, 1.0), 18)
	return upgraded


static func _pick_weighted_arcade_outcome() -> Dictionary:
	var outcomes: Array = GameData.ARCADE_OUTCOMES
	var total_weight: int = 0
	for o_v in outcomes:
		total_weight += maxi(1, int((o_v as Dictionary).get("weight", 1)))
	var roll: int = randi_range(0, maxi(0, total_weight - 1))
	for o_v in outcomes:
		var o: Dictionary = o_v
		roll -= maxi(1, int(o.get("weight", 1)))
		if roll < 0:
			return o
	return outcomes[0] if not outcomes.is_empty() else {"id": "gold_jackpot"}


## Spawns `count` free defense towers at `target_lv` on unoccupied turret pads (cash fallback if full).
static func _spawn_free_towers_batch(ctx: MatchContextRef, pos: Vector3, count: int, target_lv: int) -> int:
	var state: Dictionary = ctx.state
	var stage: Dictionary = state.get("stage", {})
	var pads: Array = stage.get("turret_pads", [])
	var critters: Array = state.get("critters", [])
	var empty_pads: Array = []

	for pad_v in pads:
		var pad: Dictionary = pad_v
		var pid: String = String(pad.get("id", ""))
		var occ: bool = false
		for c_v in critters:
			if String((c_v as Dictionary).get("pad_id", "")) == pid:
				occ = true
				break
		if not occ:
			empty_pads.append(pad)

	empty_pads.shuffle()
	var built: int = 0
	for idx: int in range(count):
		if idx >= empty_pads.size():
			state["gold"] = int(state.get("gold", 0)) + 110
			SoundFX.play("coin")
			ctx.add_floater(pos.x, pos.z, "🏠 空地不足 · 折现 +110G!", Color(1.0, 0.84, 0.24), 16)
			continue
		var pad: Dictionary = empty_pads[idx]
		var kind: String = FREE_TOWER_POOL[randi_range(0, FREE_TOWER_POOL.size() - 1)]
		var pv: Vector3 = pad["pos"]
		var nc: Dictionary = TurretSystemRef.make_critter(ctx, kind, pv.x, pv.z, String(pad.get("id", "")), 0)
		for _u: int in range(1, target_lv):
			TurretSystemRef.upgrade_critter_level(nc)
		critters.append(nc)
		built += 1
		var meta: Dictionary = GameData.get_critter(kind)
		SoundFX.play("summon")
		ctx.spawn_particles(pv.x, pv.z, Color(0.42, 0.94, 0.62), 20)
		ctx.spawn_shock_ring(pv.x, pv.z, 2.6, Color(0.42, 0.94, 0.62), 0.42)
		ctx.add_floater(pv.x, pv.z, "🏠 空降 Lv.%d %s!" % [target_lv, String(meta.get("short", kind))], Color(0.54, 0.96, 0.68), 18)
	return built
