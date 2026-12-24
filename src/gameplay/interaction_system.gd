class_name InteractionSystem
extends RefCounted
## Player physical actions (grab/drop/feed/throw/interact), wok cooking,
## ice-water splashing, and loose/flying item relay physics.
## Layer: Gameplay (Level 5 — top gameplay coordinator; strictly acyclic).


# === DEPENDENCIES ===

const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const NavigationSystemRef = preload("res://src/gameplay/navigation_system.gd")
const TurretSystemRef = preload("res://src/gameplay/turret_system.gd")
const CoopSystemRef = preload("res://src/gameplay/coop_system.gd")


# === PUBLIC API ===

## Handles F / K / KP1: grab/drop items, lift critters (1P light / 2P heavy), scoop teammates, or feed turrets.
static func do_pick_drop(ctx: MatchContextRef, p: Dictionary) -> void:
	if float(p.get("stun_timer", 0.0)) > 0.0 or float(p.get("sleep_timer", 0.0)) > 0.0 \
	or int(p.get("carried_by_teammate", 0)) > 0 or p.get("launch_fly", null) != null:
		return

	var state: Dictionary = ctx.state
	var holding_v: Variant = p.get("holding", null)

	# Release 2P heavy turret
	if holding_v is Dictionary and String((holding_v as Dictionary).get("type", "")) == "heavy_coop":
		CoopSystemRef.try_heavy_lift(ctx, p, (holding_v as Dictionary)["ref"])
		return

	# Set down carried teammate
	if holding_v is Dictionary and String((holding_v as Dictionary).get("type", "")) == "teammate":
		var mate: Dictionary = (holding_v as Dictionary)["ref"]
		mate["carried_by_teammate"] = 0
		var pt: Vector2 = NavigationSystemRef.clamp_to_nearest_island(
			state,
			float(p.get("x", 0.0)) + float(p.get("fx", 1.0)),
			float(p.get("z", 0.0)) + float(p.get("fz", 0.0)),
			0.6
		)
		mate["x"] = pt.x
		mate["z"] = pt.y
		p["holding"] = null
		SoundFX.play("drop")
		return

	if holding_v == null:
		_pick_from_world(ctx, p)
		return

	var holding: Dictionary = holding_v
	var hold_type: String = String(holding.get("type", ""))

	if hold_type == "item":
		_use_or_drop_held_item(ctx, p, String(holding.get("kind", "")))
		return

	if hold_type == "critter":
		_place_held_critter(ctx, p, holding["ref"])


## Handles G / L / KP2: throws a held ingredient (creating a relay arc) or launches a carried teammate.
static func do_throw(ctx: MatchContextRef, p: Dictionary) -> void:
	var holding_v: Variant = p.get("holding", null)
	if float(p.get("stun_timer", 0.0)) > 0.0 or float(p.get("sleep_timer", 0.0)) > 0.0 \
	or holding_v == null or int(p.get("carried_by_teammate", 0)) > 0:
		return

	var state: Dictionary = ctx.state
	var holding: Dictionary = holding_v
	var hold_type: String = String(holding.get("type", ""))
	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var fx: float = float(p.get("fx", 1.0))
	var fz: float = float(p.get("fz", 0.0))

	if hold_type == "teammate":
		var mate: Dictionary = holding["ref"]
		mate["carried_by_teammate"] = 0
		p["holding"] = null
		var dest: Vector2 = NavigationSystemRef.clamp_to_nearest_island(
			state,
			px + fx * 9.5,
			pz + fz * 9.5,
			0.8
		)
		mate["launch_fly"] = {
			"sx": px,
			"sz": pz,
			"tx": dest.x,
			"tz": dest.y,
			"t": 0.0,
			"dur": 0.55,
		}
		SoundFX.play("toss")
		ctx.add_floater(px, pz, "🦘 袋鼠弹射队友!!", Color(1.0, 0.85, 0.35), 18)
		return

	if hold_type != "item":
		return

	var kind: String = String(holding.get("kind", ""))
	p["holding"] = null
	ctx.sync_player_hold_visual(p)

	var hero_id: String = String(p.get("hero_id", ""))
	var meta: Dictionary = GameData.get_hero(hero_id)
	var mods: Dictionary = state.get("mods", {})
	var spd: float = 17.0 * float(meta.get("throw_mult", 1.0)) * float(mods.get("throw_dist", 1.0))

	var node: Node3D = ModelFactory.create_item_node(kind)
	node.position = Vector3(px + fx * 0.7, 0.9, pz + fz * 0.7)
	if is_instance_valid(ctx.entities_root):
		ctx.entities_root.add_child(node)

	var flying_items: Array = state.get("flying_items", [])
	flying_items.append({
		"kind": kind,
		"owner_id": int(p.get("id", 1)),
		"owner_hero": hero_id,
		"x": node.position.x,
		"z": node.position.z,
		"vx": fx * spd,
		"vz": fz * spd,
		"t": 0.0,
		"dur": 0.52,
		"node": node,
	})
	SoundFX.play("toss")
	_pop_pouch(ctx, p)


## Handles E / J / KP3: wake Koala, bonk poacher, ring bell, pull lever, smash ice,
## repair bridge/turtle, summon at altar, upgrade turret, or fan wok.
static func do_interact(ctx: MatchContextRef, p: Dictionary) -> void:
	if float(p.get("stun_timer", 0.0)) > 0.0 or float(p.get("sleep_timer", 0.0)) > 0.0 \
	or int(p.get("carried_by_teammate", 0)) > 0:
		return

	p["swing_anim"] = 0.24
	var state: Dictionary = ctx.state
	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var p_pos: Vector2 = Vector2(px, pz)

	# 0. Wake sleeping Koala
	var players: Array = state.get("players", [])
	for mate_v in players:
		var mate: Dictionary = mate_v
		if mate != p and float(mate.get("sleep_timer", 0.0)) > 0.0 \
		and p_pos.distance_to(Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0)))) < 2.6:
			CoopSystemRef.wake_koala_coop(ctx, mate, p)
			return

	# 1. Bonk Poacher
	var enemies: Array = state.get("enemies", [])
	for e_v in enemies:
		var e: Dictionary = e_v
		var ex: float = float(e.get("x", 0.0))
		var ez: float = float(e.get("z", 0.0))
		if String(e.get("kind", "")) == "poacher" and p_pos.distance_to(Vector2(ex, ez)) < 4.2:
			e["hp"] = float(e.get("hp", 0.0)) - 60.0
			e["stun_timer"] = 1.8
			SoundFX.play("bonk")
			ctx.add_floater(ex, ez, "🔨 拍晕偷猎贼!", Color(1.0, 0.85, 0.35), 16)
			var carried_v: Variant = e.get("carrying_critter", null)
			if carried_v is Dictionary:
				TurretSystemRef.rescue_critter(ctx, carried_v as Dictionary, p)
				e["carrying_critter"] = null
			return

	var stage: Dictionary = state.get("stage", {})
	var stations: Array = stage.get("stations", [])

	# 2. Ring Twin Co-op Bell Tower
	var best_bell: Dictionary = {}
	var best_bell_sc: float = 1e9
	for st_v in stations:
		var st_def: Dictionary = st_v
		if String(st_def.get("type", "")) == "bell":
			var sp: Vector3 = st_def["pos"]
			var sp2: Vector2 = Vector2(sp.x, sp.z)
			if p_pos.distance_to(sp2) < 2.5:
				var sc: float = _facing_score(p, sp2)
				if sc < best_bell_sc:
					best_bell_sc = sc
					best_bell = st_def
	if not best_bell.is_empty():
		var sp: Vector3 = best_bell["pos"]
		var side: String = "left" if String(best_bell.get("id", "")).ends_with("_l") else "right"
		CoopSystemRef.try_ring_bell(ctx, p, side, sp)
		return

	# 3. Pull Ultimate Lever
	var best_lever: Dictionary = {}
	var best_lever_sc: float = 1e9
	for st_v in stations:
		var st_def: Dictionary = st_v
		if String(st_def.get("type", "")) == "lever":
			var sp: Vector3 = st_def["pos"]
			var sp2: Vector2 = Vector2(sp.x, sp.z)
			if p_pos.distance_to(sp2) < 2.3:
				var sc: float = _facing_score(p, sp2)
				if sc < best_lever_sc:
					best_lever_sc = sc
					best_lever = st_def
	if not best_lever.is_empty():
		var sp: Vector3 = best_lever["pos"]
		if float(state.get("ult_energy", 0.0)) >= 100.0:
			SoundFX.play("bell")
			var is_l: bool = String(best_lever.get("id", "")).ends_with("_l")
			if is_l:
				state["lever_left_timer"] = 3.8
				if bool(state.get("is_solo", false)):
					state["lever_right_timer"] = 3.8
			else:
				state["lever_right_timer"] = 3.8
				if bool(state.get("is_solo", false)):
					state["lever_left_timer"] = 3.8
			if float(state.get("lever_left_timer", 0.0)) > 0.0 and float(state.get("lever_right_timer", 0.0)) > 0.0:
				CoopSystemRef.trigger_dragon_sneeze(ctx)
			else:
				ctx.add_floater(sp.x, sp.z, "🔴 闸杆拉下! 队友快拉另一侧!", Color(1.0, 0.85, 0.35), 16)
		else:
			ctx.add_floater(sp.x, sp.z, "喷嚏充能 %d%% / 100%%" % int(state.get("ult_energy", 0.0)), Color(0.88, 0.80, 1.0), 14)
		return

	# 4. Smash Ice on critters & woks
	var critters: Array = state.get("critters", [])
	var best_fc: Dictionary = {}
	var best_fc_sc: float = 1e9
	for c_v in critters:
		var c: Dictionary = c_v
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		if float(c.get("frozen_timer", 0.0)) > 0.0 and p_pos.distance_to(c2) < 2.8:
			var sc: float = _facing_score(p, c2)
			if sc < best_fc_sc:
				best_fc_sc = sc
				best_fc = c
	if not best_fc.is_empty():
		best_fc["frozen_timer"] = 0.0
		SoundFX.play("bonk")
		ctx.add_floater(float(best_fc.get("x", 0.0)), float(best_fc.get("z", 0.0)), "🔨 砸冰解冻!", Color(0.56, 0.88, 0.96), 16)
		return

	var woks: Array = state.get("woks", [])
	var best_fw: Dictionary = {}
	var best_fw_sc: float = 1e9
	for w_v in woks:
		var w: Dictionary = w_v
		var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
		if float(w.get("frozen_timer", 0.0)) > 0.0 and p_pos.distance_to(w2) < 2.4:
			var sc: float = _facing_score(p, w2)
			if sc < best_fw_sc:
				best_fw_sc = sc
				best_fw = w
	if not best_fw.is_empty():
		best_fw["frozen_timer"] = 0.0
		SoundFX.play("bonk")
		ctx.add_floater(float(best_fw.get("x", 0.0)), float(best_fw.get("z", 0.0)), "🔨 炒锅解冻!", Color(0.56, 0.88, 0.96), 15)
		return

	# 5. Repair Broken Bridge
	var bridges: Array = state.get("bridges", [])
	for b_v in bridges:
		var b: Dictionary = b_v
		var bcx: float = (float(b.get("min_x", 0.0)) + float(b.get("max_x", 0.0))) * 0.5
		var bcz: float = (float(b.get("min_z", 0.0)) + float(b.get("max_z", 0.0))) * 0.5
		if bool(b.get("broken", false)) and p_pos.distance_to(Vector2(bcx, bcz)) < 3.8:
			b["repair"] = minf(100.0, float(b.get("repair", 0.0)) + 35.0)
			SoundFX.play("bonk")
			ctx.add_floater(bcx, bcz, "🔧 抢修木桥 %d%%" % int(b["repair"]), Color(1.0, 0.90, 0.72), 15)
			if float(b["repair"]) >= 100.0:
				b["broken"] = false
				SoundFX.play("bell")
				ctx.add_floater(bcx, bcz, "✨ 木桥修好了!", Color(0.50, 0.93, 0.60), 18)
			return

	# 6. Repair Turtle
	var best_turt: Dictionary = {}
	var best_turt_sc: float = 1e9
	for c_v in critters:
		var c: Dictionary = c_v
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		if String(c.get("kind", "")) == "turtle" and String(c.get("carried_by", "")) == "" \
		and p_pos.distance_to(c2) < 3.6:
			var max_hp: float = float(c.get("max_hp", 100.0))
			if bool(c.get("grumpy", false)) or float(c.get("hp", 0.0)) < max_hp * 0.78:
				var sc: float = _facing_score(p, c2)
				if sc < best_turt_sc:
					best_turt_sc = sc
					best_turt = c
	if not best_turt.is_empty():
		var max_hp: float = float(best_turt.get("max_hp", 100.0))
		best_turt["hp"] = minf(max_hp, float(best_turt.get("hp", 0.0)) + max_hp * 0.45)
		best_turt["grumpy"] = false
		SoundFX.play("bell")
		ctx.add_floater(float(best_turt.get("x", 0.0)), float(best_turt.get("z", 0.0)), "🔔 龟壳修好!", Color(0.50, 0.93, 0.60), 15)
		return

	# 7. Summoning Altar (4 Runes)
	if p.get("holding", null) == null and _try_summon_at_altar(ctx, p, p_pos):
		return

	# 8. In-Place Upgrade
	if _try_upgrade_nearby_critter(ctx, p, p_pos):
		return

	# 9. Fan Wok
	var best_fan: Dictionary = {}
	var best_fan_sc: float = 1e9
	for w_v in woks:
		var w: Dictionary = w_v
		var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
		if String(w.get("item", "")) == "raw_chili" and not bool(w.get("on_fire", false)) \
		and p_pos.distance_to(w2) < 2.3:
			var sc: float = _facing_score(p, w2)
			if sc < best_fan_sc:
				best_fan_sc = sc
				best_fan = w
	if not best_fan.is_empty():
		best_fan["progress"] = minf(1.0, float(best_fan.get("progress", 0.0)) + 0.35)
		SoundFX.play("sizzle")
		return


## Returns the nearest facing-biased valid interactable target under reach for glowing Nintendo focus rings.
## Returns {"pos": Vector3, "radius": float, "label": String} or {} when nothing is in reach.
static func find_focus_target(state: Dictionary, p: Dictionary) -> Dictionary:
	if float(p.get("stun_timer", 0.0)) > 0.0 or float(p.get("sleep_timer", 0.0)) > 0.0 \
	or int(p.get("carried_by_teammate", 0)) > 0 or p.get("launch_fly", null) != null:
		return {}

	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var p_pos: Vector2 = Vector2(px, pz)
	var stage: Dictionary = state.get("stage", {})
	var critters: Array = state.get("critters", [])
	var woks: Array = state.get("woks", [])
	var holding_v: Variant = p.get("holding", null)

	# Case 1: Holding a critter (1P light or 2P heavy) -> highlight best unoccupied placement pad
	if holding_v is Dictionary:
		var holding: Dictionary = holding_v
		var hold_type: String = String(holding.get("type", ""))
		if hold_type == "critter" or hold_type == "heavy_coop":
			var c: Dictionary = holding["ref"]
			var is_turtle: bool = String(c.get("kind", "")) == "turtle"
			var pads: Array = stage.get("road_pads", []) if is_turtle else stage.get("turret_pads", [])
			var reach: float = 3.8 if is_turtle else (3.2 if hold_type == "heavy_coop" else 2.7)
			var best_pad: Dictionary = {}
			var best_sc: float = 1e9
			for pad_v in pads:
				var pad: Dictionary = pad_v
				var pad_id: String = String(pad.get("id", ""))
				var occ: bool = false
				for o_v in critters:
					var o: Dictionary = o_v
					if o != c and String(o.get("pad_id", "")) == pad_id:
						occ = true
						break
				if occ:
					continue
				var pv: Vector3 = pad["pos"]
				var pv2: Vector2 = Vector2(pv.x, pv.z)
				if p_pos.distance_to(pv2) < reach:
					var sc: float = _facing_score(p, pv2)
					if sc < best_sc:
						best_sc = sc
						best_pad = pad
			if not best_pad.is_empty():
				var pv: Vector3 = best_pad["pos"]
				var py: float = NavigationSystemRef.get_surface_y(state, pv.x, pv.z)
				return {
					"pos": Vector3(pv.x, py, pv.z),
					"radius": 1.18,
					"label": "放置石龟" if is_turtle else "放置塔位",
				}
			return {}

		# Case 2: Holding an ingredient / item -> highlight matching wok, fire/overheat, or hungry critter
		if hold_type == "item":
			var kind: String = String(holding.get("kind", ""))
			var best_cand: Dictionary = {}
			var best_sc: float = 1e9

			if kind == "raw_chili":
				for w_v in woks:
					var w: Dictionary = w_v
					var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
					if String(w.get("item", "")) == "" and not bool(w.get("on_fire", false)) \
					and float(w.get("frozen_timer", 0.0)) <= 0.0 and p_pos.distance_to(w2) < 2.2:
						var sc: float = _facing_score(p, w2) - 0.35
						if sc < best_sc:
							best_sc = sc
							best_cand = _make_focus(state, w2.x, w2.y, 1.0, "下锅爆炒")

			if kind == "ice_water":
				var splash_r: float = float((state.get("mods", {}) as Dictionary).get("splash_radius", 3.5))
				for c_v in critters:
					var c: Dictionary = c_v
					var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
					var is_dragon: bool = String(c.get("kind", "")) == "dragon"
					if p_pos.distance_to(c2) <= splash_r and (
						bool(c.get("on_fire", false))
						or (is_dragon and (bool(c.get("overheated", false)) or float(c.get("heat", 0.0)) > 0.0))
					):
						var sc: float = _facing_score(p, c2) - 0.45
						if sc < best_sc:
							best_sc = sc
							best_cand = _make_focus(state, c2.x, c2.y, 1.12, "💧 冰水降温")
				for w_v in woks:
					var w: Dictionary = w_v
					var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
					if bool(w.get("on_fire", false)) and p_pos.distance_to(w2) <= splash_r:
						var sc: float = _facing_score(p, w2) - 0.45
						if sc < best_sc:
							best_sc = sc
							best_cand = _make_focus(state, w2.x, w2.y, 1.05, "💧 炒锅灭火")

			var is_combo: bool = (kind == "combo_core")
			var fx_p: float = px + float(p.get("fx", 1.0)) * 0.9
			var fz_p: float = pz + float(p.get("fz", 0.0)) * 0.9
			var feed_origin: Vector2 = Vector2(fx_p, fz_p)
			for c_v in critters:
				var c: Dictionary = c_v
				if String(c.get("carried_by", "")) != "" or String(c.get("stolen_by", "")) != "" \
				or float(c.get("frozen_timer", 0.0)) > 0.0:
					continue
				var ck: String = String(c.get("kind", ""))
				if ck == "turtle" and not is_combo:
					continue
				if not is_combo and ck == "dragon" and (
					kind == "raw_berry" or bool(c.get("overheated", false)) or bool(c.get("on_fire", false))
				):
					continue
				if not is_combo and (ck == "frog" or ck == "greedfrog") and kind == "ice_water":
					continue
				if not is_combo and TurretSystemRef.is_critter_loaded(c):
					continue
				var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
				if feed_origin.distance_to(c2) < 2.7 or p_pos.distance_to(c2) < 2.6:
					var sc: float = _facing_score(p, c2)
					if sc < best_sc:
						best_sc = sc
						best_cand = _make_focus(
							state,
							c2.x,
							c2.y,
							1.08,
							"🌟 合体超载" if is_combo else "投喂装弹"
						)

			return best_cand

		return {}

	# Case 3: Empty hands -> score all valid interactables & pickups in reach with facing bias
	var best_res: Dictionary = {}
	var best_score: float = 1e9

	# Sleeping teammate Koala
	var players: Array = state.get("players", [])
	for mate_v in players:
		var mate: Dictionary = mate_v
		if mate != p and float(mate.get("sleep_timer", 0.0)) > 0.0:
			var m2: Vector2 = Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0)))
			if p_pos.distance_to(m2) < 2.6:
				var sc: float = _facing_score(p, m2) - 0.70
				if sc < best_score:
					best_score = sc
					best_res = _make_focus(state, m2.x, m2.y, 1.05, "⚡ 拍醒考拉")

	# Broken bridges
	var bridges: Array = state.get("bridges", [])
	for b_v in bridges:
		var b: Dictionary = b_v
		if bool(b.get("broken", false)):
			var bcx: float = (float(b.get("min_x", 0.0)) + float(b.get("max_x", 0.0))) * 0.5
			var bcz: float = (float(b.get("min_z", 0.0)) + float(b.get("max_z", 0.0))) * 0.5
			var b2: Vector2 = Vector2(bcx, bcz)
			if p_pos.distance_to(b2) < 3.8:
				var sc: float = _facing_score(p, b2) - 0.65
				if sc < best_score:
					best_score = sc
					best_res = _make_focus(state, bcx, bcz, 1.45, "🔧 抢修木桥")

	# Woks (frozen / ready to pick / cooking fan)
	for w_v in woks:
		var w: Dictionary = w_v
		var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
		var d: float = p_pos.distance_to(w2)
		if float(w.get("frozen_timer", 0.0)) > 0.0 and d < 2.4:
			var sc: float = _facing_score(p, w2) - 0.55
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, w2.x, w2.y, 1.0, "🔨 砸冰解冻")
		elif String(w.get("item", "")) == "fried_chili" and d < 2.2:
			var sc: float = _facing_score(p, w2) - 0.40
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, w2.x, w2.y, 1.0, "🌶 端出爆炒")
		elif String(w.get("item", "")) == "raw_chili" and not bool(w.get("on_fire", false)) and d < 2.3:
			var sc: float = _facing_score(p, w2) + 0.10
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, w2.x, w2.y, 0.95, "🔥 扇风加速")

	# Loose ground items
	var loose_items: Array = state.get("loose_items", [])
	for it_v in loose_items:
		var it: Dictionary = it_v
		var i2: Vector2 = Vector2(float(it.get("x", 0.0)), float(it.get("z", 0.0)))
		if p_pos.distance_to(i2) < 2.1:
			var is_relay: bool = int(it.get("relay_owner", 0)) > 0 \
				and int(it.get("relay_owner", 0)) != int(p.get("id", 0)) \
				and float(it.get("relay_timer", 0.0)) > 0.0
			var sc: float = _facing_score(p, i2) - (0.45 if is_relay else 0.15)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, i2.x, i2.y, 0.72, "🌟 接力拾取" if is_relay else "拾取食材")

	# Stations (crates, water well, bell, lever)
	var stations: Array = stage.get("stations", [])
	for st_v in stations:
		var st_def: Dictionary = st_v
		var stype: String = String(st_def.get("type", ""))
		var sp: Vector3 = st_def["pos"]
		var sp2: Vector2 = Vector2(sp.x, sp.z)
		var d: float = p_pos.distance_to(sp2)
		if stype in ["berry_box", "chili_box", "water_well"] and d < 2.3:
			var sc: float = _facing_score(p, sp2)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, sp.x, sp.z, 1.05, String(st_def.get("label", stype)))
		elif stype == "bell" and d < 2.5:
			var sc: float = _facing_score(p, sp2) - 0.25
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, sp.x, sp.z, 1.10, "🔔 敲响共鸣铃")
		elif stype == "lever" and d < 2.3:
			var ult_ready: bool = float(state.get("ult_energy", 0.0)) >= 100.0
			var sc: float = _facing_score(p, sp2) - (0.55 if ult_ready else 0.0)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(
					state,
					sp.x,
					sp.z,
					1.05,
					"🔴 拉闸放龙息!" if ult_ready else String(st_def.get("label", "龙息闸杆"))
				)

	# Altar slots
	var slots: Array = stage.get("altar_slots", [])
	var deck: Array = state.get("deck", [])
	for i in range(mini(slots.size(), deck.size())):
		var sp: Vector3 = slots[i]
		var sp2: Vector2 = Vector2(sp.x, sp.z)
		if p_pos.distance_to(sp2) < 1.95:
			var kind: String = String(deck[i])
			var meta: Dictionary = GameData.get_critter(kind)
			var cost: int = TurretSystemRef.get_summon_cost(state, kind)
			var lbl: String = (
				"%s已满" % String(meta.get("short", kind))
				if cost < 0
				else "召唤%s(%dG)" % [String(meta.get("short", kind)), cost]
			)
			var sc: float = _facing_score(p, sp2)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, sp.x, sp.z, 0.92, lbl)

	# Critters (frozen / repair turtle / upgrade / lift)
	for c_v in critters:
		var c: Dictionary = c_v
		if String(c.get("carried_by", "")) != "" or String(c.get("stolen_by", "")) != "":
			continue
		var ck: String = String(c.get("kind", ""))
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		var d: float = p_pos.distance_to(c2)
		var reach: float = 3.5 if ck == "turtle" else 2.5
		if d >= reach:
			continue
		var lbl: String = "抱起魔兽"
		var bonus: float = 0.0
		if float(c.get("frozen_timer", 0.0)) > 0.0:
			lbl = "🔨 砸冰解冻"
			bonus = -0.60
		elif ck == "turtle" and (bool(c.get("grumpy", false)) or float(c.get("hp", 0.0)) < float(c.get("max_hp", 100.0)) * 0.78):
			lbl = "🔔 修补石龟"
			bonus = -0.45
		else:
			var ucost: int = TurretSystemRef.get_upgrade_cost(state, c)
			if ucost > 0 and int(state.get("gold", 0)) >= ucost:
				lbl = "👑 升级(%dG)" % ucost
				bonus = -0.20
			elif bool(c.get("is_heavy", false)) and not bool(state.get("is_solo", false)):
				lbl = "🤝 双人合抬"
		var sc: float = _facing_score(p, c2) + bonus
		if sc < best_score:
			best_score = sc
			best_res = _make_focus(state, c2.x, c2.y, 1.08, lbl)

	return best_res


## Splashes ice water at (x, z), cooling dragons and extinguishing burning critters/woks.
static func splash_water(ctx: MatchContextRef, x: float, z: float) -> bool:
	var state: Dictionary = ctx.state
	var mods: Dictionary = state.get("mods", {})
	var r: float = float(mods.get("splash_radius", 3.5))
	var origin: Vector2 = Vector2(x, z)
	var hit: bool = false

	var critters: Array = state.get("critters", [])
	for c_v in critters:
		var c: Dictionary = c_v
		var cx: float = float(c.get("x", 0.0))
		var cz: float = float(c.get("z", 0.0))
		if origin.distance_to(Vector2(cx, cz)) <= r:
			var is_dragon: bool = String(c.get("kind", "")) == "dragon"
			if bool(c.get("on_fire", false)) or (
				is_dragon and (bool(c.get("overheated", false)) or float(c.get("heat", 0.0)) > 0.0)
			):
				c["on_fire"] = false
				if is_dragon:
					c["overheated"] = false
					c["heat"] = 0.0
				hit = true
				ctx.add_floater(cx, cz, "💧 冰水降温!", Color(0.28, 0.80, 0.90), 15)

	var woks: Array = state.get("woks", [])
	for w_v in woks:
		var w: Dictionary = w_v
		var wx: float = float(w.get("x", 0.0))
		var wz: float = float(w.get("z", 0.0))
		if bool(w.get("on_fire", false)) and origin.distance_to(Vector2(wx, wz)) <= r:
			w["on_fire"] = false
			hit = true
			ctx.add_floater(wx, wz, "💧 炒锅灭火!", Color(0.28, 0.80, 0.90), 15)

	SoundFX.play("splash")
	ctx.spawn_particles(x, z, Color(0.28, 0.80, 0.90), 14)
	ctx.spawn_shock_ring(x, z, r, Color(0.28, 0.80, 0.90), 0.35)
	return hit


## Updates woks cooking progress, loose item relay timers, and flying item arcs & mid-air catches.
static func update_world_items(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	var mods: Dictionary = state.get("mods", {})
	var cook_speed: float = float(mods.get("cook_speed", 1.0))
	var gcb: float = 2.0 if float(state.get("time_freeze_timer", 0.0)) > 0.0 else 1.0
	var zen_active: bool = float(state.get("zen_domain_timer", 0.0)) > 0.0

	# Woks
	var woks: Array = state.get("woks", [])
	for w_v in woks:
		var w: Dictionary = w_v
		if zen_active:
			w["on_fire"] = false
			w["frozen_timer"] = 0.0
		if float(w.get("frozen_timer", 0.0)) > 0.0:
			w["frozen_timer"] = maxf(0.0, float(w["frozen_timer"]) - dt)
			continue
		if String(w.get("item", "")) == "raw_chili" and not bool(w.get("on_fire", false)):
			w["progress"] = float(w.get("progress", 0.0)) + (dt / 2.0) * cook_speed * float(w.get("cook_boost", 1.0)) * gcb
			if float(w["progress"]) >= 1.0:
				w["progress"] = 1.0
				w["item"] = "fried_chili"
				SoundFX.play("bell")
				ctx.add_floater(float(w.get("x", 0.0)), float(w.get("z", 0.0)), "🌶️ 爆炒出锅!", Color(1.0, 0.85, 0.35), 15)

	# Loose items relay window & idle spin
	var loose_items: Array = state.get("loose_items", [])
	for it_v in loose_items:
		var it: Dictionary = it_v
		if float(it.get("relay_timer", 0.0)) > 0.0:
			it["relay_timer"] = maxf(0.0, float(it["relay_timer"]) - dt)
		var node_v: Variant = it.get("node", null)
		if is_instance_valid(node_v):
			(node_v as Node3D).rotation.y += dt * 1.8

	# Flying items (Mid-air Relay Catch -> Golden Combo Core!)
	var keep_fly: Array = []
	var flying_items: Array = state.get("flying_items", [])
	var players: Array = state.get("players", [])
	for f_v in flying_items:
		var f: Dictionary = f_v
		f["t"] = float(f.get("t", 0.0)) + dt
		var fx: float = float(f.get("x", 0.0)) + float(f.get("vx", 0.0)) * dt
		var fz: float = float(f.get("z", 0.0)) + float(f.get("vz", 0.0)) * dt
		f["x"] = fx
		f["z"] = fz
		var dur: float = float(f.get("dur", 0.52))
		var frac: float = minf(1.0, float(f["t"]) / dur)
		var node_v: Variant = f.get("node", null)
		if is_instance_valid(node_v):
			var fn: Node3D = node_v
			fn.position = Vector3(fx, 0.75 + sin(frac * PI) * 2.2, fz)
			fn.rotation.y += dt * 8.0

		var consumed: bool = false
		var f_pos: Vector2 = Vector2(fx, fz)
		var f_kind: String = String(f.get("kind", ""))
		var owner_id: int = int(f.get("owner_id", 0))

		for pl_v in players:
			var pl: Dictionary = pl_v
			if int(pl.get("id", 0)) != owner_id and pl.get("holding", null) == null \
			and float(pl.get("sleep_timer", 0.0)) <= 0.0 \
			and f_pos.distance_to(Vector2(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)))) < 1.6:
				var nk: String = CoopSystemRef.trigger_relay_catch(ctx, pl, f_kind)
				pl["holding"] = {"type": "item", "kind": nk}
				ctx.sync_player_hold_visual(pl)
				consumed = true
				break

		if not consumed and f_kind == "raw_chili":
			for w_v in woks:
				var w: Dictionary = w_v
				if String(w.get("item", "")) == "" and not bool(w.get("on_fire", false)) \
				and f_pos.distance_to(Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))) < 1.5:
					w["item"] = "raw_chili"
					w["progress"] = 0.0
					SoundFX.play("sizzle")
					consumed = true
					break

		if not consumed and f_kind != "ice_water" \
		and TurretSystemRef.try_feed_nearby(ctx, fx, fz, f_kind, 1.6) == 1:
			consumed = true

		if not consumed and f_kind == "ice_water" and float(f["t"]) >= dur:
			splash_water(ctx, fx, fz)
			consumed = true

		if not consumed and float(f["t"]) >= dur:
			ctx.spawn_ground_item(f_kind, fx, fz, owner_id)
			SoundFX.play("drop")
			consumed = true

		if consumed:
			if is_instance_valid(node_v):
				(node_v as Node).queue_free()
		else:
			keep_fly.append(f)

	state["flying_items"] = keep_fly


# === PRIVATE HELPERS ===

static func _facing_score(p: Dictionary, target_pos: Vector2) -> float:
	var p_pos: Vector2 = Vector2(float(p.get("x", 0.0)), float(p.get("z", 0.0)))
	var delta: Vector2 = target_pos - p_pos
	var dist: float = delta.length()
	if dist < 0.001:
		return -0.55
	var facing: Vector2 = Vector2(float(p.get("fx", 1.0)), float(p.get("fz", 0.0)))
	if facing.length_squared() < 0.0001:
		facing = Vector2(1.0, 0.0)
	else:
		facing = facing.normalized()
	var dir_to_target: Vector2 = delta / dist
	return dist - facing.dot(dir_to_target) * 0.55


static func _make_focus(state: Dictionary, x: float, z: float, radius: float, label: String) -> Dictionary:
	var sy: float = NavigationSystemRef.get_surface_y(state, x, z)
	return {
		"pos": Vector3(x, sy, z),
		"radius": radius,
		"label": label,
	}


static func _try_rabbit_dup(ctx: MatchContextRef, p: Dictionary, kind: String) -> void:
	if String(p.get("hero_id", "")) != "rabbit":
		return
	var probs: Array = [0.25, 0.45, 0.65, 0.85]
	var prob: float = float(probs[GameData.get_skill_lv("rabbit", "hattrick")])
	if randf() < prob:
		var px: float = float(p.get("x", 0.0))
		var pz: float = float(p.get("z", 0.0))
		ctx.spawn_ground_item(kind, px + randf_range(-0.8, 0.8), pz + randf_range(-0.8, 0.8))
		SoundFX.play("magic")
		ctx.add_floater(px, pz, "🎩 买一送一!", Color(0.88, 0.68, 1.0), 15)


static func _pop_pouch(ctx: MatchContextRef, p: Dictionary) -> void:
	var pouch_kind: String = String(p.get("pouch", ""))
	if String(p.get("hero_id", "")) == "kangaroo" and p.get("holding", null) == null and pouch_kind != "":
		p["holding"] = {"type": "item", "kind": pouch_kind}
		p["pouch"] = ""
		p["pouch_cook"] = 0.0
		ctx.sync_player_hold_visual(p)


static func _pick_from_world(ctx: MatchContextRef, p: Dictionary) -> void:
	var state: Dictionary = ctx.state
	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var p_pos: Vector2 = Vector2(px, pz)

	# 1. Cooked Wok (facing-biased)
	var woks: Array = state.get("woks", [])
	var best_wok: Dictionary = {}
	var best_wok_sc: float = 1e9
	for w_v in woks:
		var w: Dictionary = w_v
		var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
		if String(w.get("item", "")) == "fried_chili" and p_pos.distance_to(w2) < 2.2:
			var sc: float = _facing_score(p, w2)
			if sc < best_wok_sc:
				best_wok_sc = sc
				best_wok = w
	if not best_wok.is_empty():
		p["holding"] = {"type": "item", "kind": "fried_chili"}
		best_wok["item"] = ""
		best_wok["progress"] = 0.0
		SoundFX.play("pick")
		ctx.sync_player_hold_visual(p)
		_try_rabbit_dup(ctx, p, "fried_chili")
		return

	# 2. Ground item (facing-biased, with 1.8s Relay Catch Combo Core!)
	var best_it: Dictionary = {}
	var best_it_sc: float = 1e9
	var loose_items: Array = state.get("loose_items", [])
	for it_v in loose_items:
		var it: Dictionary = it_v
		var i2: Vector2 = Vector2(float(it.get("x", 0.0)), float(it.get("z", 0.0)))
		if p_pos.distance_to(i2) < 2.1:
			var sc: float = _facing_score(p, i2)
			if sc < best_it_sc:
				best_it_sc = sc
				best_it = it
	if not best_it.is_empty():
		var kind: String = String(best_it.get("kind", ""))
		var relay_owner: int = int(best_it.get("relay_owner", 0))
		if relay_owner > 0 and relay_owner != int(p.get("id", 0)) and float(best_it.get("relay_timer", 0.0)) > 0.0:
			kind = CoopSystemRef.trigger_relay_catch(ctx, p, kind)
		else:
			SoundFX.play("pick")
		p["holding"] = {"type": "item", "kind": kind}
		ctx.remove_ground_item(best_it)
		ctx.sync_player_hold_visual(p)
		return

	# 3. Dispenser Crate / Ice Well (facing-biased)
	var stage: Dictionary = state.get("stage", {})
	var stations: Array = stage.get("stations", [])
	var best_st: Dictionary = {}
	var best_st_sc: float = 1e9
	for st_v in stations:
		var st_def: Dictionary = st_v
		var stype: String = String(st_def.get("type", ""))
		if stype in ["berry_box", "chili_box", "water_well"]:
			var sp: Vector3 = st_def["pos"]
			var sp2: Vector2 = Vector2(sp.x, sp.z)
			if p_pos.distance_to(sp2) < 2.3:
				var sc: float = _facing_score(p, sp2)
				if sc < best_st_sc:
					best_st_sc = sc
					best_st = st_def
	if not best_st.is_empty():
		var stype: String = String(best_st.get("type", ""))
		var gives: String = "raw_berry" if stype == "berry_box" else (
			"raw_chili" if stype == "chili_box" else "ice_water"
		)
		p["holding"] = {"type": "item", "kind": gives}
		SoundFX.play("pick")
		ctx.sync_player_hold_visual(p)
		if gives != "ice_water":
			_try_rabbit_dup(ctx, p, gives)
		return

	# 4. Critter (facing-biased; Light 1P or Heavy 2P Twin-Lift!)
	var best_c: Dictionary = {}
	var best_c_sc: float = 1e9
	var critters: Array = state.get("critters", [])
	for c_v in critters:
		var c: Dictionary = c_v
		if String(c.get("carried_by", "")) != "" or String(c.get("stolen_by", "")) != "":
			continue
		var reach: float = 3.5 if String(c.get("kind", "")) == "turtle" else 2.3
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		if p_pos.distance_to(c2) < reach:
			var sc: float = _facing_score(p, c2)
			if sc < best_c_sc:
				best_c_sc = sc
				best_c = c
	if not best_c.is_empty():
		if bool(best_c.get("is_heavy", false)) and not bool(state.get("is_solo", false)):
			CoopSystemRef.try_heavy_lift(ctx, p, best_c)
			return
		best_c["carried_by"] = str(p.get("id", 1))
		best_c["pad_id"] = ""
		p["holding"] = {"type": "critter", "ref": best_c}
		SoundFX.play("pick")
		ctx.add_floater(px, pz, "抱起魔兽!", Color(1.0, 0.85, 0.35), 14)
		return

	# 5. Teammate interaction (Wake Koala OR Kangaroo Scoop!)
	var players: Array = state.get("players", [])
	for mate_v in players:
		var mate: Dictionary = mate_v
		if mate == p or int(mate.get("carried_by_teammate", 0)) > 0 or mate.get("launch_fly", null) != null:
			continue
		if p_pos.distance_to(Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0)))) < 2.1:
			if float(mate.get("sleep_timer", 0.0)) > 0.0:
				CoopSystemRef.wake_koala_coop(ctx, mate, p)
				return
			if String(p.get("hero_id", "")) == "kangaroo":
				mate["carried_by_teammate"] = int(p.get("id", 1))
				p["holding"] = {"type": "teammate", "ref": mate}
				SoundFX.play("pick")
				ctx.add_floater(px, pz, "🦘 抱起队友! 按G/L发射过河!", Color(1.0, 0.85, 0.35), 16)
				return


static func _use_or_drop_held_item(ctx: MatchContextRef, p: Dictionary, kind: String) -> void:
	var state: Dictionary = ctx.state
	var px: float = float(p.get("x", 0.0))
	var pz: float = float(p.get("z", 0.0))
	var fx_p: float = px + float(p.get("fx", 1.0)) * 0.9
	var fz_p: float = pz + float(p.get("fz", 0.0)) * 0.9

	if kind == "ice_water":
		var did_cool: bool = splash_water(ctx, fx_p, fz_p)
		if did_cool:
			p["holding"] = null
			ctx.sync_player_hold_visual(p)
			_pop_pouch(ctx, p)
			return

	if kind == "raw_chili":
		var p_pos: Vector2 = Vector2(px, pz)
		var woks: Array = state.get("woks", [])
		var best_w: Dictionary = {}
		var best_w_sc: float = 1e9
		for w_v in woks:
			var w: Dictionary = w_v
			var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
			if String(w.get("item", "")) == "" and not bool(w.get("on_fire", false)) \
			and float(w.get("frozen_timer", 0.0)) <= 0.0 and p_pos.distance_to(w2) < 2.2:
				var sc: float = _facing_score(p, w2)
				if sc < best_w_sc:
					best_w_sc = sc
					best_w = w
		if not best_w.is_empty():
			best_w["item"] = "raw_chili"
			best_w["progress"] = 0.0
			best_w["cook_boost"] = (
				1.35 + GameData.get_skill_value("koala", "slowcook", 0.0)
				if String(p.get("hero_id", "")) == "koala"
				else 1.0
			)
			p["holding"] = null
			ctx.sync_player_hold_visual(p)
			SoundFX.play("sizzle")
			ctx.add_floater(float(best_w.get("x", 0.0)), float(best_w.get("z", 0.0)), "🔥 下锅爆炒!", Color(1.0, 0.62, 0.16), 14)
			_pop_pouch(ctx, p)
			return

	var fres: int = TurretSystemRef.try_feed_nearby(ctx, fx_p, fz_p, kind, 2.7, p)
	if fres == 1:
		p["holding"] = null
		ctx.sync_player_hold_visual(p)
		_pop_pouch(ctx, p)
		return
	if fres == 2:
		return

	ctx.spawn_ground_item(kind, fx_p, fz_p)
	p["holding"] = null
	ctx.sync_player_hold_visual(p)
	SoundFX.play("drop")
	_pop_pouch(ctx, p)


static func _place_held_critter(ctx: MatchContextRef, p: Dictionary, c: Dictionary) -> void:
	var state: Dictionary = ctx.state
	var stage: Dictionary = state.get("stage", {})
	var is_turtle: bool = String(c.get("kind", "")) == "turtle"
	var pads: Array = stage["road_pads"] if is_turtle else stage["turret_pads"]
	var reach: float = 3.8 if is_turtle else 2.7
	var best_pad: Dictionary = {}
	var best_sc: float = 1e9
	var p_pos: Vector2 = Vector2(float(p.get("x", 0.0)), float(p.get("z", 0.0)))
	var critters: Array = state.get("critters", [])

	for pad_v in pads:
		var pad: Dictionary = pad_v
		var pad_id: String = String(pad.get("id", ""))
		var occ: bool = false
		for o_v in critters:
			var o: Dictionary = o_v
			if o != c and String(o.get("pad_id", "")) == pad_id:
				occ = true
				break
		if occ:
			continue
		var pv: Vector3 = pad["pos"]
		var pv2: Vector2 = Vector2(pv.x, pv.z)
		if p_pos.distance_to(pv2) < reach:
			var sc: float = _facing_score(p, pv2)
			if sc < best_sc:
				best_sc = sc
				best_pad = pad

	if not best_pad.is_empty():
		var pv: Vector3 = best_pad["pos"]
		c["x"] = pv.x
		c["z"] = pv.z
		c["pad_id"] = String(best_pad.get("id", ""))
		ctx.add_floater(pv.x, pv.z, "🐢 石龟卡位!" if is_turtle else "✨ 魔兽就位!", Color(0.50, 0.93, 0.60), 15)
	else:
		var pt: Vector2 = NavigationSystemRef.clamp_to_nearest_island(state, p_pos.x, p_pos.y, 0.7)
		c["x"] = pt.x
		c["z"] = pt.y
		c["pad_id"] = ""

	c["carried_by"] = ""
	p["holding"] = null
	SoundFX.play("drop")
	_pop_pouch(ctx, p)


static func _try_summon_at_altar(ctx: MatchContextRef, p: Dictionary, p_pos: Vector2) -> bool:
	var state: Dictionary = ctx.state
	var stage: Dictionary = state.get("stage", {})
	var slots: Array = stage.get("altar_slots", [])
	var deck: Array = state.get("deck", [])
	var best_idx: int = -1
	var best_sc: float = 1e9
	for i in range(mini(slots.size(), deck.size())):
		var sp: Vector3 = slots[i]
		var sp2: Vector2 = Vector2(sp.x, sp.z)
		if p_pos.distance_to(sp2) < 1.95:
			var sc: float = _facing_score(p, sp2)
			if sc < best_sc:
				best_sc = sc
				best_idx = i

	if best_idx < 0:
		return false

	var kind: String = String(deck[best_idx])
	var cost: int = TurretSystemRef.get_summon_cost(state, kind)
	var meta: Dictionary = GameData.get_critter(kind)
	var sp: Vector3 = slots[best_idx]

	if cost < 0:
		SoundFX.play("alert")
		ctx.add_floater(sp.x, sp.z, "%s已达上限!" % String(meta.get("short", kind)), Color(1.0, 0.56, 0.68), 14)
	elif int(state.get("gold", 0)) < cost:
		SoundFX.play("alert")
		ctx.add_floater(sp.x, sp.z, "金币不足! 需 %dG" % cost, Color(1.0, 0.85, 0.35), 14)
	else:
		state["gold"] = int(state["gold"]) - cost
		var pads: Array = stage["road_pads"] if bool(meta.get("is_roadblock", false)) else stage["turret_pads"]
		var critters: Array = state.get("critters", [])
		var free_pad: Dictionary = {}
		for pad_v in pads:
			var pad: Dictionary = pad_v
			var pad_id: String = String(pad.get("id", ""))
			var occ: bool = false
			for o_v in critters:
				var o: Dictionary = o_v
				if String(o.get("pad_id", "")) == pad_id:
					occ = true
					break
			if not occ:
				free_pad = pad
				break

		if bool(meta.get("heavy", false)) and not free_pad.is_empty():
			var fp: Vector3 = free_pad["pos"]
			critters.append(TurretSystemRef.make_critter(ctx, kind, fp.x, fp.z, String(free_pad.get("id", "")), cost))
			ctx.add_floater(fp.x, fp.z, "🔥 召唤重炮 %s! 换位需双人合抬!" % String(meta.get("short", kind)), Color(1.0, 0.85, 0.35), 16)
		else:
			var nc: Dictionary = TurretSystemRef.make_critter(ctx, kind, p_pos.x, p_pos.y, "", cost)
			nc["carried_by"] = str(p.get("id", 1))
			critters.append(nc)
			p["holding"] = {"type": "critter", "ref": nc}
			ctx.add_floater(sp.x, sp.z, "✨ 召唤 %s! -%dG" % [String(meta.get("short", kind)), cost], Color(1.0, 0.85, 0.35), 16)
		SoundFX.play("summon")
		ctx.spawn_particles(sp.x, sp.z, Color(1.0, 0.85, 0.35), 16)
		ctx.award_xp(p, 8)
	return true


static func _try_upgrade_nearby_critter(ctx: MatchContextRef, p: Dictionary, p_pos: Vector2) -> bool:
	var state: Dictionary = ctx.state
	var critters: Array = state.get("critters", [])
	var best_c: Dictionary = {}
	var best_ucost: int = 0
	var best_sc: float = 1e9
	for c_v in critters:
		var c: Dictionary = c_v
		var ucost: int = TurretSystemRef.get_upgrade_cost(state, c)
		if ucost <= 0:
			continue
		var ck: String = String(c.get("kind", ""))
		var reach: float = 3.4 if ck == "turtle" else 2.4
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		if p_pos.distance_to(c2) < reach:
			var sc: float = _facing_score(p, c2)
			if sc < best_sc:
				best_sc = sc
				best_c = c
				best_ucost = ucost

	if best_c.is_empty():
		return false

	var c: Dictionary = best_c
	var ucost: int = best_ucost
	var ck: String = String(c.get("kind", ""))
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	if int(state.get("gold", 0)) >= ucost:
		state["gold"] = int(state["gold"]) - ucost
		c["spent_gold"] = int(c.get("spent_gold", 0)) + ucost
		c["level"] = int(c.get("level", 1)) + 1
		var meta: Dictionary = GameData.get_critter(ck)
		var li: int = int(c["level"]) - 1
		if ck == "dragon":
			var fried_charges: Array = meta["fried_charges"]
			c["heat"] = 0.0
			c["overheated"] = false
			c["charges"] = int(fried_charges[li])
			c["max_ammo"] = int(fried_charges[li])
		elif ck == "turtle":
			var max_hps: Array = meta["max_hp"]
			c["max_hp"] = float(max_hps[li])
			c["hp"] = float(c["max_hp"])
			c["grumpy"] = false
		else:
			var max_ammos: Array = meta["max_ammo"]
			c["max_ammo"] = int(max_ammos[li])
			c["ammo"] = int(c["max_ammo"])
		SoundFX.play("levelup")
		ctx.spawn_particles(cx, cz, Color(1.0, 0.85, 0.35), 20)
		ctx.add_floater(cx, cz, "👑 升至 Lv.%d!" % int(c["level"]), Color(1.0, 0.85, 0.35), 18)
		ctx.award_xp(p, 12)
	else:
		SoundFX.play("alert")
		ctx.add_floater(cx, cz, "升级需 %dG" % ucost, Color(1.0, 0.85, 0.35), 14)
	return true
