class_name CasinoSystem
extends RefCounted
## Dual-economy village casino systems: 3-reel Gem Slot Machine and 50G Lucky Arcade House.
## Layer: Gameplay (Level 3 — depends on MatchContext, CombatSystem, TurretSystem).


# === DEPENDENCIES ===

const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const CombatSystemRef = preload("res://src/gameplay/combat_system.gd")
const TurretSystemRef = preload("res://src/gameplay/turret_system.gd")


# === CONSTANTS ===

const FREE_TOWER_POOL: Array[String] = ["frog", "hedgehog", "dragon", "greedfrog"]


# === PUBLIC API ===

## Validates crystal gem cost, deducts gems, rolls the 3-reel slot machine, and opens the slot modal.
static func try_start_slot_spin(ctx: MatchContextRef, p: Dictionary, station_pos: Vector3) -> bool:
	var state: Dictionary = ctx.state
	var cost: int = GameData.SLOT_MACHINE_COST_GEMS
	if int(state.get("gems", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(
			station_pos.x,
			station_pos.z,
			"需要 %d💎 晶钻! 击杀精英石精或去游艺屋赚取" % cost,
			Color(0.45, 0.92, 1.0),
			16
		)
		return false

	state["gems"] = int(state["gems"]) - cost
	SoundFX.play("magic")
	ctx.spawn_particles(station_pos.x, station_pos.z, Color(0.32, 0.92, 1.0), 16)

	var symbols: Array = GameData.SLOT_SYMBOLS
	var n: int = symbols.size()
	var roll_odds: float = randf()
	var primary: int = randi_range(0, n - 1)
	var reels: Array[int] = [primary, primary, primary]
	var tier: String = "single"

	var luck_bonuses: Dictionary = TurretSystemRef.get_lucky_treasury_bonuses(state)
	var slot_luck: float = float(luck_bonuses.get("slot_luck", 0.0))
	var jackpot_cut: float = minf(0.62, 0.24 + slot_luck)
	var pair_cut: float = minf(0.94, 0.70 + slot_luck * 0.75)

	if roll_odds < jackpot_cut:
		tier = "jackpot"
	elif roll_odds < pair_cut:
		tier = "pair"
		var other: int = (primary + randi_range(1, n - 1)) % n
		var odd_slot: int = randi_range(0, 2)
		reels[odd_slot] = other
	else:
		tier = "single"
		var others: Array[int] = []
		for idx: int in range(n):
			if idx != primary:
				others.append(idx)
		others.shuffle()
		reels[0] = others[0]
		reels[1] = primary
		reels[2] = others[1]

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


## Applies the rolled 3-reel slot machine reward buff to match state and triggers celebration VFX.
static func apply_slot_reward(ctx: MatchContextRef, roll: Dictionary) -> void:
	var state: Dictionary = ctx.state
	if not (state.get("mods", null) is Dictionary):
		state["mods"] = {}
	var mods: Dictionary = state["mods"]
	var sym_v: Variant = roll.get("symbol", {})
	var sym: Dictionary = sym_v if sym_v is Dictionary else {}
	var sym_id: String = String(roll.get("symbol_id", sym.get("id", "damage")))
	var tier: String = String(roll.get("tier", "single"))
	var is_jackpot: bool = (tier == "jackpot")
	var is_pair: bool = (tier == "pair")

	if not (state.get("active_buffs", null) is Array):
		state["active_buffs"] = []
	var active_buffs: Array = state["active_buffs"]

	var station_pos_v: Variant = roll.get("station_pos", Vector3.ZERO)
	var sp: Vector3 = station_pos_v if station_pos_v is Vector3 else Vector3.ZERO
	var sym_col: Color = sym.get("color", Color(1.0, 0.85, 0.30))
	var buff_label: String = ""

	if sym_id == "damage":
		var inc: float = 0.55 if is_jackpot else (0.30 if is_pair else 0.22)
		mods["damage_mult"] = float(mods.get("damage_mult", 1.0)) + inc
		buff_label = "⚔️ 全塔伤害+%d%%" % int(round(inc * 100.0))
	elif sym_id == "haste":
		var inc: float = 0.48 if is_jackpot else (0.26 if is_pair else 0.18)
		mods["haste_mult"] = float(mods.get("haste_mult", 1.0)) + inc
		buff_label = "⚡ 全塔攻速+%d%%" % int(round(inc * 100.0))
	elif sym_id == "greed":
		if is_jackpot:
			mods["gold_mult"] = float(mods.get("gold_mult", 1.0)) + 0.65
			state["gold"] = int(state.get("gold", 0)) + 150
			buff_label = "🪙 金币+65% & +150G"
		else:
			mods["gold_mult"] = float(mods.get("gold_mult", 1.0)) + 0.35
			mods["cost_mult"] = maxf(0.50, float(mods.get("cost_mult", 1.0)) * 0.90)
			buff_label = "🪙 金币+35% & 建塔9折"
	elif sym_id == "feast":
		TurretSystemRef.reload_all_critters(ctx, is_jackpot)
		mods["cook_speed"] = float(mods.get("cook_speed", 1.0)) * 1.45
		buff_label = "🌶️ 超载满弹 & 爆炒+45%" if is_jackpot else "🌶️ 全塔满弹 & 爆炒+45%"
	elif sym_id == "crown":
		var upgraded: int = _upgrade_random_critters(ctx, 2 if is_jackpot else 1)
		if is_jackpot:
			ctx.add_gems(1, sp.x, sp.z - 0.7, "777工匠返钻!")
		if upgraded > 0:
			buff_label = "👑 连升%d塔+1💎" % upgraded if is_jackpot else "👑 免费晋升1塔"
		else:
			var fallback_gold: int = 160 if is_jackpot else 100
			state["gold"] = int(state.get("gold", 0)) + fallback_gold
			buff_label = "👑 工匠赏金 +%dG" % fallback_gold
	elif sym_id == "meteor":
		var dmg: float = 340.0 if is_jackpot else 190.0
		var heal: int = 2 if is_jackpot else 1
		state["base_hp"] = mini(int(state.get("max_base_hp", 10)), int(state.get("base_hp", 0)) + heal)
		state["shake"] = 0.60 if is_jackpot else 0.42
		var enemies: Array = state.get("enemies", [])
		for e_v in enemies:
			var e: Dictionary = e_v
			CombatSystemRef.apply_damage(
				ctx,
				e,
				dmg,
				{"is_combo_ammo": true, "is_hero_skill": true, "armor_bypass": 1.0}
			)
			e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 2.5)
			ctx.spawn_particles(float(e.get("x", 0.0)), float(e.get("z", 0.0)), Color(0.42, 0.94, 0.58), 10)
		buff_label = "☄️ 星陨%d真伤 & 树屋+%dHP" % [int(dmg), heal]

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
		var gem_amt: int = randi_range(2, 4)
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
		_spawn_free_lv2_tower(ctx, pos)
	elif oid == "treasure_pebble":
		state["gold"] = int(state["gold"]) + 25
		CombatSystemRef.spawn_enemy(ctx, {"lane": "top", "kind": "gem_pebble"})
		SoundFX.play("bell")
		ctx.spawn_particles(pos.x, pos.z, Color(0.42, 0.96, 0.62), 18)
		ctx.add_floater(pos.x, pos.z, "💎 退还25G · 上路刷出送财宝石石精(120G+2💎)!", Color(0.42, 0.96, 0.62), 18)

	ctx.award_xp(p, 5)
	return true


# === PRIVATE HELPERS ===

static func _build_slot_summary(sym_id: String, tier: String) -> String:
	var is_jackpot: bool = (tier == "jackpot")
	var is_pair: bool = (tier == "pair")
	if sym_id == "damage":
		return "777三连! 全塔伤害 +55%!" if is_jackpot else ("双连! 全塔伤害 +30%" if is_pair else "幸运! 全塔伤害 +22%")
	if sym_id == "haste":
		return "777三连! 全塔攻速 +48%!" if is_jackpot else ("双连! 全塔攻速 +26%" if is_pair else "幸运! 全塔攻速 +18%")
	if sym_id == "greed":
		return "777三连! 杀怪金币 +65% & 赠150G!" if is_jackpot else "杀怪金币 +35% & 建塔9折!"
	if sym_id == "feast":
		return "777三连! 全村合体超载满弹 & 爆炒+45%!" if is_jackpot else "全村屋舍塔满弹 & 爆炒+45%!"
	if sym_id == "crown":
		return "777三连! 随机连升2座塔 + 返1💎!" if is_jackpot else "随机免费升级1座塔(无塔则+100G)!"
	if sym_id == "meteor":
		return "777三连! 超级星陨340真伤 + 树屋+2HP!" if is_jackpot else "星陨190真伤全屏晕眩 + 树屋+1HP!"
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


static func _spawn_free_lv2_tower(ctx: MatchContextRef, pos: Vector3) -> void:
	var state: Dictionary = ctx.state
	var stage: Dictionary = state.get("stage", {})
	var pads: Array = stage.get("turret_pads", [])
	var critters: Array = state.get("critters", [])
	var origin: Vector2 = Vector2(pos.x, pos.z)
	var best_pad: Dictionary = {}
	var best_d: float = 1e9

	for pad_v in pads:
		var pad: Dictionary = pad_v
		var pid: String = String(pad.get("id", ""))
		var occ: bool = false
		for c_v in critters:
			if String((c_v as Dictionary).get("pad_id", "")) == pid:
				occ = true
				break
		if occ:
			continue
		var pv: Vector3 = pad["pos"]
		var d: float = origin.distance_to(Vector2(pv.x, pv.z))
		if d < best_d:
			best_d = d
			best_pad = pad

	if best_pad.is_empty():
		state["gold"] = int(state.get("gold", 0)) + 110
		SoundFX.play("coin")
		ctx.spawn_particles(pos.x, pos.z, Color(1.0, 0.84, 0.24), 18)
		ctx.add_floater(pos.x, pos.z, "🏠 屋舍地基已满 · 折现 +110G!", Color(1.0, 0.84, 0.24), 18)
		return

	var kind: String = FREE_TOWER_POOL[randi_range(0, FREE_TOWER_POOL.size() - 1)]
	var pv: Vector3 = best_pad["pos"]
	var nc: Dictionary = TurretSystemRef.make_critter(ctx, kind, pv.x, pv.z, String(best_pad.get("id", "")), 0)
	TurretSystemRef.upgrade_critter_level(nc)
	critters.append(nc)

	var meta: Dictionary = GameData.get_critter(kind)
	SoundFX.play("summon")
	ctx.spawn_particles(pv.x, pv.z, Color(0.76, 0.48, 1.0), 22)
	ctx.spawn_shock_ring(pv.x, pv.z, 2.8, Color(0.76, 0.48, 1.0), 0.45)
	ctx.add_floater(pv.x, pv.z, "🏠 天降免费 Lv.2 %s!" % String(meta.get("short", kind)), Color(0.86, 0.64, 1.0), 19)
