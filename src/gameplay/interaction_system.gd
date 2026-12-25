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
const CasinoSystemRef = preload("res://src/gameplay/casino_system.gd")


# === PUBLIC API ===

## Handles F / K / KP1: grab/drop items, direct-build Slot 0 tower on empty pad,
## 2P heavy twin-lift relocation, wake/scoop teammates, or feed turrets.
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
	if bool(p.get("in_gravity", false)):
		SoundFX.play("alert")
		ctx.add_floater(float(p.get("x", 0.0)), float(p.get("z", 0.0)), "🪨 重力泥沼中无法抛投!", Color(0.84, 0.56, 1.0), 16)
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


## Handles E / J / KP3: wake Koala, bonk Magnet Stone Imp, ring bell, pull resonance lever,
## trigger Slot Machine / Lucky Arcade, smash ice, repair bridge/turtle, upgrade turret,
## direct-build player's Slot 1 tower on an empty pad, or fan wok.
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
		and p_pos.distance_to(Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0)))) < 2.8:
			CoopSystemRef.wake_koala_coop(ctx, mate, p)
			return

	# 1. Bonk Magnet Stone Imp (poacher)
	var enemies: Array = state.get("enemies", [])
	for e_v in enemies:
		var e: Dictionary = e_v
		var ex: float = float(e.get("x", 0.0))
		var ez: float = float(e.get("z", 0.0))
		if String(e.get("kind", "")) == "poacher" and p_pos.distance_to(Vector2(ex, ez)) < 4.2:
			e["hp"] = float(e.get("hp", 0.0)) - 60.0
			e["stun_timer"] = 1.8
			SoundFX.play("bonk")
			ctx.add_floater(ex, ez, "🔨 拍晕磁石石精!", Color(1.0, 0.85, 0.35), 16)
			var carried_v: Variant = e.get("carrying_critter", null)
			if carried_v is Dictionary:
				TurretSystemRef.rescue_critter(ctx, carried_v as Dictionary, p)
				e["carrying_critter"] = null
			return

	var stage: Dictionary = state.get("stage", {})
	var stations: Array = stage.get("stations", [])

	# 2. Ring Twin Co-op Bell Tower
	var best_bell: Dictionary = _find_nearest_station(stations, p, p_pos, "bell", 2.8)
	if not best_bell.is_empty():
		var sp: Vector3 = best_bell["pos"]
		var side: String = "left" if String(best_bell.get("id", "")).ends_with("_l") else "right"
		CoopSystemRef.try_ring_bell(ctx, p, side, sp)
		return

	# 3. Pull Treehouse Resonance Lever
	var best_lever: Dictionary = _find_nearest_station(stations, p, p_pos, "lever", 2.8)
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
				ctx.add_floater(sp.x, sp.z, "🌳 共振杆拉下! 队友快拉另一侧!", Color(1.0, 0.85, 0.35), 16)
		else:
			ctx.add_floater(sp.x, sp.z, "古树共振充能 %d%% / 100%%" % int(state.get("ult_energy", 0.0)), Color(0.88, 0.80, 1.0), 14)
		return

	# 4. Trigger Gem Slot Machine House (slot_house)
	var best_slot: Dictionary = _find_nearest_station(stations, p, p_pos, "slot_house", 2.8)
	if not best_slot.is_empty():
		CasinoSystemRef.try_start_slot_spin(ctx, p, best_slot["pos"])
		return

	# 5. Trigger Lucky Arcade House (arcade_house)
	var best_arcade: Dictionary = _find_nearest_station(stations, p, p_pos, "arcade_house", 2.8)
	if not best_arcade.is_empty():
		CasinoSystemRef.play_lucky_arcade(ctx, p, best_arcade["pos"])
		return

	# 6. Smash Ice on critters & woks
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

	# 6b. Smash Stone Vines sealing a tower (Vine Seal counterplay!)
	var best_sc_c: Dictionary = {}
	var best_sc_val: float = 1e9
	for c_v in critters:
		var c: Dictionary = c_v
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		if float(c.get("sealed_timer", 0.0)) > 0.0 and p_pos.distance_to(c2) < 2.8:
			var sc: float = _facing_score(p, c2)
			if sc < best_sc_val:
				best_sc_val = sc
				best_sc_c = c
	if not best_sc_c.is_empty():
		best_sc_c["sealed_timer"] = 0.0
		SoundFX.play("bonk")
		ctx.spawn_particles(float(best_sc_c.get("x", 0.0)), float(best_sc_c.get("z", 0.0)), Color(0.42, 0.96, 0.34), 12)
		ctx.add_floater(float(best_sc_c.get("x", 0.0)), float(best_sc_c.get("z", 0.0)), "🔨 砸碎石化藤蔓! 解封!", Color(0.54, 1.0, 0.44), 16)
		return

	var woks: Array = state.get("woks", [])
	var best_fw: Dictionary = {}
	var best_fw_sc: float = 1e9
	for w_v in woks:
		var w: Dictionary = w_v
		var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
		if float(w.get("frozen_timer", 0.0)) > 0.0 and p_pos.distance_to(w2) < 2.8:
			var sc: float = _facing_score(p, w2)
			if sc < best_fw_sc:
				best_fw_sc = sc
				best_fw = w
	if not best_fw.is_empty():
		best_fw["frozen_timer"] = 0.0
		SoundFX.play("bonk")
		ctx.add_floater(float(best_fw.get("x", 0.0)), float(best_fw.get("z", 0.0)), "🔨 炒锅解冻!", Color(0.56, 0.88, 0.96), 15)
		return

	# 7. Repair Broken Bridge
	var bridges: Array = state.get("bridges", [])
	for b_v in bridges:
		var b: Dictionary = b_v
		var bcx: float = (float(b.get("min_x", 0.0)) + float(b.get("max_x", 0.0))) * 0.5
		var bcz: float = (float(b.get("min_z", 0.0)) + float(b.get("max_z", 0.0))) * 0.5
		if bool(b.get("broken", false)) and p_pos.distance_to(Vector2(bcx, bcz)) < 4.0:
			b["repair"] = minf(100.0, float(b.get("repair", 0.0)) + 35.0)
			SoundFX.play("bonk")
			ctx.add_floater(bcx, bcz, "🔧 抢修木桥 %d%%" % int(b["repair"]), Color(1.0, 0.90, 0.72), 15)
			if float(b["repair"]) >= 100.0:
				b["broken"] = false
				SoundFX.play("bell")
				ctx.add_floater(bcx, bcz, "✨ 木桥修好了!", Color(0.50, 0.93, 0.60), 18)
			return

	# 8. Repair Turtle
	var best_turt: Dictionary = {}
	var best_turt_sc: float = 1e9
	for c_v in critters:
		var c: Dictionary = c_v
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		if String(c.get("kind", "")) == "turtle" and String(c.get("carried_by", "")) == "" \
		and p_pos.distance_to(c2) < 3.8:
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

	# 9. In-Place Upgrade Existing Critter
	if _try_upgrade_nearby_critter(ctx, p, p_pos):
		return

	# 10. Direct-Build Player's Slot 1 Tower on nearby empty pad
	var kind1: String = _get_player_tower(p, 1)
	var pad1: Dictionary = _find_nearest_empty_pad_for_kind(state, p, p_pos, kind1)
	if not pad1.is_empty():
		TurretSystemRef.build_tower_at_pad(ctx, p, kind1, pad1)
		return

	# 11. Fan Wok
	var best_fan: Dictionary = {}
	var best_fan_sc: float = 1e9
	for w_v in woks:
		var w: Dictionary = w_v
		var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
		if String(w.get("item", "")) == "raw_chili" and not bool(w.get("on_fire", false)) \
		and p_pos.distance_to(w2) < 2.8:
			var sc: float = _facing_score(p, w2)
			if sc < best_fan_sc:
				best_fan_sc = sc
				best_fan = w
	if not best_fan.is_empty():
		best_fan["progress"] = minf(1.0, float(best_fan.get("progress", 0.0)) + 0.35)
		SoundFX.play("sizzle")
		return


## Returns the nearest facing-biased valid interactable target under reach for glowing Nintendo focus rings
## and stores its crisp 2D HUD prompt in `p["focus_hint"]`.
## Returns {"pos": Vector3, "radius": float, "label": String} or {} when nothing is in reach.
static func find_focus_target(state: Dictionary, p: Dictionary) -> Dictionary:
	var res: Dictionary = _compute_focus_target(state, p)
	p["focus_target"] = res
	p["focus_hint"] = String(res.get("label", ""))
	return res


static func _compute_focus_target(state: Dictionary, p: Dictionary) -> Dictionary:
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
	var is_p1: bool = int(p.get("id", 1)) == 1
	var key_pick: String = "F" if is_p1 else "K"
	var key_act: String = "E" if is_p1 else "J"

	# Case 1: Holding a critter (1P light or 2P heavy) -> highlight best unoccupied placement pad
	if holding_v is Dictionary:
		var holding: Dictionary = holding_v
		var hold_type: String = String(holding.get("type", ""))
		if hold_type == "critter" or hold_type == "heavy_coop":
			var c: Dictionary = holding["ref"]
			var is_turtle: bool = String(c.get("kind", "")) == "turtle"
			var pads: Array = stage.get("road_pads", []) if is_turtle else stage.get("turret_pads", [])
			var reach: float = 3.8 if is_turtle else (3.2 if hold_type == "heavy_coop" else 2.8)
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
					"label": (
						"🐢 路障位: [%s]放置石龟" % key_pick
						if is_turtle
						else "🏠 空塔位: [%s]放置魔兽" % key_pick
					),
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
					and float(w.get("frozen_timer", 0.0)) <= 0.0 and p_pos.distance_to(w2) < 2.8:
						var sc: float = _facing_score(p, w2) - 0.35
						if sc < best_sc:
							best_sc = sc
							best_cand = _make_focus(state, w2.x, w2.y, 1.0, "🍳 村落灶房: [%s]下锅爆炒" % key_pick)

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
							best_cand = _make_focus(state, c2.x, c2.y, 1.12, "💧 冰水灭火: [%s]降温" % key_pick)
				for w_v in woks:
					var w: Dictionary = w_v
					var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
					if bool(w.get("on_fire", false)) and p_pos.distance_to(w2) <= splash_r:
						var sc: float = _facing_score(p, w2) - 0.45
						if sc < best_sc:
							best_sc = sc
							best_cand = _make_focus(state, w2.x, w2.y, 1.05, "💧 村落灶房: [%s]浇水灭火" % key_pick)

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
				if ck == "turtle" and not is_combo and kind != "raw_berry":
					continue
				if not is_combo and ck == "dragon" and (
					kind == "raw_berry" or bool(c.get("overheated", false)) or bool(c.get("on_fire", false))
				):
					continue
				if not is_combo and (ck == "frog" or ck == "greedfrog") and kind == "ice_water":
					continue
				if not is_combo and TurretSystemRef.is_critter_full(c, kind):
					continue
				var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
				if feed_origin.distance_to(c2) < 2.8 or p_pos.distance_to(c2) < 2.8:
					var sc: float = _facing_score(p, c2)
					if sc < best_sc:
						best_sc = sc
						best_cand = _make_focus(
							state,
							c2.x,
							c2.y,
							1.08,
							(
								"🌟 防御塔: [%s]合体超载" % key_pick
								if is_combo
								else (
									"🛡️ 橡木哨所: [%s]修满耐久" % key_pick
									if ck == "turtle"
									else "🍽 防御塔: [%s]补满弹药" % key_pick
								)
							)
						)

			return best_cand

		return {}

	# Case 3: Empty hands -> score all valid interactables & pickups in reach with facing bias
	var best_res: Dictionary = {}
	var best_score: float = 1e9

	# Sleeping teammate (Koala or Hypnotized hero)
	var players: Array = state.get("players", [])
	for mate_v in players:
		var mate: Dictionary = mate_v
		if mate != p and float(mate.get("sleep_timer", 0.0)) > 0.0:
			var m2: Vector2 = Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0)))
			if p_pos.distance_to(m2) < 2.8:
				var sc: float = _facing_score(p, m2) - 0.70
				if sc < best_score:
					best_score = sc
					var sleep_lbl: String = (
						"⚡ 熟睡考拉: [%s]拍醒放天雷" % key_act
						if String(mate.get("hero_id", "")) == "koala"
						else "💤 催眠队友: [%s]拍醒解除催眠" % key_act
					)
					best_res = _make_focus(state, m2.x, m2.y, 1.05, sleep_lbl)

	# Broken bridges
	var bridges: Array = state.get("bridges", [])
	for b_v in bridges:
		var b: Dictionary = b_v
		if bool(b.get("broken", false)):
			var bcx: float = (float(b.get("min_x", 0.0)) + float(b.get("max_x", 0.0))) * 0.5
			var bcz: float = (float(b.get("min_z", 0.0)) + float(b.get("max_z", 0.0))) * 0.5
			var b2: Vector2 = Vector2(bcx, bcz)
			if p_pos.distance_to(b2) < 4.0:
				var sc: float = _facing_score(p, b2) - 0.65
				if sc < best_score:
					best_score = sc
					best_res = _make_focus(state, bcx, bcz, 1.45, "🔧 村口木桥: [%s]抢修木桥" % key_act)

	# Woks (frozen / ready to pick / cooking fan)
	for w_v in woks:
		var w: Dictionary = w_v
		var w2: Vector2 = Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))
		var d: float = p_pos.distance_to(w2)
		if float(w.get("frozen_timer", 0.0)) > 0.0 and d < 2.8:
			var sc: float = _facing_score(p, w2) - 0.55
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, w2.x, w2.y, 1.0, "🔨 冰封灶房: [%s]砸冰解冻" % key_act)
		elif String(w.get("item", "")) == "fried_chili" and d < 2.8:
			var sc: float = _facing_score(p, w2) - 0.40
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, w2.x, w2.y, 1.0, "🍳 村落灶房: [%s]取料出锅" % key_pick)
		elif String(w.get("item", "")) == "raw_chili" and not bool(w.get("on_fire", false)) and d < 2.8:
			var sc: float = _facing_score(p, w2) + 0.10
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, w2.x, w2.y, 0.95, "🍳 村落灶房: [%s]扇风加速" % key_act)

	# Loose ground items
	var loose_items: Array = state.get("loose_items", [])
	for it_v in loose_items:
		var it: Dictionary = it_v
		var i2: Vector2 = Vector2(float(it.get("x", 0.0)), float(it.get("z", 0.0)))
		if p_pos.distance_to(i2) < 2.5:
			var is_relay: bool = int(it.get("relay_owner", 0)) > 0 \
				and int(it.get("relay_owner", 0)) != int(p.get("id", 0)) \
				and float(it.get("relay_timer", 0.0)) > 0.0
			var sc: float = _facing_score(p, i2) - (0.45 if is_relay else 0.15)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(
					state,
					i2.x,
					i2.y,
					0.72,
					("🌟 接力食材: [%s]接力合体" % key_pick) if is_relay else ("🎒 地面食材: [%s]拾取" % key_pick)
				)

	# Stations (supply houses, bell, lever, slot_house, arcade_house)
	var stations: Array = stage.get("stations", [])
	for st_v in stations:
		var st_def: Dictionary = st_v
		var stype: String = String(st_def.get("type", ""))
		var sp: Vector3 = st_def["pos"]
		var sp2: Vector2 = Vector2(sp.x, sp.z)
		var d: float = p_pos.distance_to(sp2)
		if stype in ["berry_box", "chili_box", "water_well"] and d < 2.8:
			var sc: float = _facing_score(p, sp2)
			if sc < best_score:
				best_score = sc
				var st_lbl: String = (
					"🏠 浆果谷仓: [%s]取浆果" % key_pick
					if stype == "berry_box"
					else (
						"🌶 辣椒谷仓: [%s]取生辣椒" % key_pick
						if stype == "chili_box"
						else "💧 山泉水井: [%s]打冰水" % key_pick
					)
				)
				best_res = _make_focus(state, sp.x, sp.z, 1.05, st_lbl)
		elif stype == "bell" and d < 2.8:
			var sc: float = _facing_score(p, sp2) - 0.25
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, sp.x, sp.z, 1.10, "🔔 村口警钟: [%s]双人破盾" % key_act)
		elif stype == "lever" and d < 2.8:
			var ult_ready: bool = float(state.get("ult_energy", 0.0)) >= 100.0
			var sc: float = _facing_score(p, sp2) - (0.55 if ult_ready else 0.0)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(
					state,
					sp.x,
					sp.z,
					1.05,
					(
						"🌳 古树共振杆: [%s]双人净世金光!" % key_act
						if ult_ready
						else "🌳 古树共振杆: [%s]充能%d%%" % [key_act, int(state.get("ult_energy", 0))]
					)
				)
		elif stype == "slot_house" and d < 2.8:
			var can_spin: bool = int(state.get("gems", 0)) >= GameData.SLOT_MACHINE_COST_GEMS
			var sc: float = _facing_score(p, sp2) - (0.35 if can_spin else 0.05)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(
					state,
					sp.x,
					sp.z,
					1.22,
					"🎰 晶钻老虎机: [%s]拉霸(%d💎)" % [key_act, GameData.SLOT_MACHINE_COST_GEMS]
				)
		elif stype == "arcade_house" and d < 2.8:
			var acd: float = float(state.get("arcade_cd", 0.0))
			var disc: int = int(TurretSystemRef.get_lucky_treasury_bonuses(state).get("arcade_discount", 0))
			var ac_cost: int = maxi(15, GameData.ARCADE_COST_GOLD - disc)
			var can_play: bool = acd <= 0.0 and int(state.get("gold", 0)) >= ac_cost
			var sc: float = _facing_score(p, sp2) - (0.28 if can_play else 0.0)
			var albl: String = (
				"🎲 幸运游艺屋: 冷却 %.1fs" % acd
				if acd > 0.0
				else "🎲 幸运游艺屋: [%s]博盲盒(%dG)" % [key_act, ac_cost]
			)
			if sc < best_score:
				best_score = sc
				best_res = _make_focus(state, sp.x, sp.z, 1.22, albl)

	# Empty direct-build plots (turret_pads & road_pads matching player's 2 asymmetric towers)
	var kind0: String = _get_player_tower(p, 0)
	var kind1: String = _get_player_tower(p, 1)
	var k0_road: bool = bool(GameData.get_critter(kind0).get("is_roadblock", false))
	var k1_road: bool = bool(GameData.get_critter(kind1).get("is_roadblock", false))

	if not k0_road or not k1_road:
		var turret_pads: Array = stage.get("turret_pads", [])
		for pad_v in turret_pads:
			var pad: Dictionary = pad_v
			if _is_pad_occupied(critters, String(pad.get("id", ""))):
				continue
			var pv: Vector3 = pad["pos"]
			var pv2: Vector2 = Vector2(pv.x, pv.z)
			if p_pos.distance_to(pv2) < 2.8:
				var sc: float = _facing_score(p, pv2) - 0.12
				if sc < best_score:
					best_score = sc
					var lbl: String = _format_build_pad_label(state, kind0, key_pick, kind1, key_act, false)
					best_res = _make_focus(state, pv.x, pv.z, 1.15, lbl)

	if k0_road or k1_road:
		var road_pads: Array = stage.get("road_pads", [])
		for pad_v in road_pads:
			var pad: Dictionary = pad_v
			if _is_pad_occupied(critters, String(pad.get("id", ""))):
				continue
			var pv: Vector3 = pad["pos"]
			var pv2: Vector2 = Vector2(pv.x, pv.z)
			if p_pos.distance_to(pv2) < 3.8:
				var sc: float = _facing_score(p, pv2) - 0.12
				if sc < best_score:
					best_score = sc
					var lbl: String = _format_build_pad_label(state, kind0, key_pick, kind1, key_act, true)
					best_res = _make_focus(state, pv.x, pv.z, 1.18, lbl)

	# Critters (frozen / repair turtle / upgrade / heavy 2P twin-lift)
	for c_v in critters:
		var c: Dictionary = c_v
		if String(c.get("carried_by", "")) != "" or String(c.get("stolen_by", "")) != "":
			continue
		var ck: String = String(c.get("kind", ""))
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		var d: float = p_pos.distance_to(c2)
		var reach: float = 3.8 if ck == "turtle" else 2.8
		if d >= reach:
			continue
		var lbl: String = ""
		var bonus: float = 0.0
		if float(c.get("frozen_timer", 0.0)) > 0.0:
			lbl = "🔨 冰封防御塔: [%s]砸冰解冻" % key_act
			bonus = -0.60
		elif float(c.get("sealed_timer", 0.0)) > 0.0:
			lbl = "🕸️ 藤蔓封塔: [%s]砸碎藤蔓" % key_act
			bonus = -0.62
		elif ck == "turtle" and (bool(c.get("grumpy", false)) or float(c.get("hp", 0.0)) < float(c.get("max_hp", 100.0)) * 0.78):
			lbl = "🔔 胖石龟: [%s]修补龟壳" % key_act
			bonus = -0.45
		else:
			var ucost: int = TurretSystemRef.get_upgrade_cost(state, c)
			var clv: int = int(c.get("level", 1))
			if TurretSystemRef.needs_branch_choice(c):
				lbl = "🔧 工坊转职: [%s]选双分支(%dG)" % [key_act, ucost]
				bonus = -0.32 if int(state.get("gold", 0)) >= ucost else 0.08
			elif TurretSystemRef.can_open_workshop(c):
				lbl = "⚡ 工坊秘技: [%s]点技能/进阶" % key_act
				bonus = -0.20
			elif ucost > 0 and int(state.get("gold", 0)) >= ucost:
				lbl = "⬆ 升级防御塔: [%s]升Lv.%d(%dG)" % [key_act, clv + 1, ucost]
				bonus = -0.22
			elif bool(c.get("is_heavy", false)) and not bool(state.get("is_solo", false)):
				lbl = "🤝 重炮换位: [%s]双人合抬" % key_pick
				bonus = 0.05
			elif ucost > 0:
				lbl = "⬆ 升级防御塔: 需%dG" % ucost
				bonus = 0.15
		if lbl == "":
			continue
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
		if String(w.get("item", "")) == "fried_chili" and p_pos.distance_to(w2) < 2.8:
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
		if p_pos.distance_to(i2) < 2.5:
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
			if p_pos.distance_to(sp2) < 2.8:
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

	# 4. Wake sleeping Koala teammate before building
	var players: Array = state.get("players", [])
	for mate_v in players:
		var mate: Dictionary = mate_v
		if mate == p or int(mate.get("carried_by_teammate", 0)) > 0 or mate.get("launch_fly", null) != null:
			continue
		if float(mate.get("sleep_timer", 0.0)) > 0.0 \
		and p_pos.distance_to(Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0)))) < 2.8:
			CoopSystemRef.wake_koala_coop(ctx, mate, p)
			return

	# 5. Direct-Build Player's Slot 0 Tower on nearby unoccupied pad
	var kind0: String = _get_player_tower(p, 0)
	var pad0: Dictionary = _find_nearest_empty_pad_for_kind(state, p, p_pos, kind0)
	if not pad0.is_empty():
		TurretSystemRef.build_tower_at_pad(ctx, p, kind0, pad0)
		return

	# 6. Heavy 2P Twin-Lift on an already-built heavy turret (relocation)
	var best_heavy: Dictionary = {}
	var best_heavy_sc: float = 1e9
	var critters: Array = state.get("critters", [])
	for c_v in critters:
		var c: Dictionary = c_v
		if not bool(c.get("is_heavy", false)) or String(c.get("carried_by", "")) != "" \
		or String(c.get("stolen_by", "")) != "":
			continue
		var c2: Vector2 = Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))
		if p_pos.distance_to(c2) < 2.8:
			var sc: float = _facing_score(p, c2)
			if sc < best_heavy_sc:
				best_heavy_sc = sc
				best_heavy = c
	if not best_heavy.is_empty():
		if not bool(state.get("is_solo", false)):
			CoopSystemRef.try_heavy_lift(ctx, p, best_heavy)
		else:
			best_heavy["carried_by"] = str(p.get("id", 1))
			best_heavy["pad_id"] = ""
			p["holding"] = {"type": "critter", "ref": best_heavy}
			SoundFX.play("pick")
			ctx.add_floater(px, pz, "抱起重炮换位!", Color(1.0, 0.85, 0.35), 14)
		return

	# 7. Kangaroo teammate scoop
	for mate_v in players:
		var mate: Dictionary = mate_v
		if mate == p or int(mate.get("carried_by_teammate", 0)) > 0 or mate.get("launch_fly", null) != null:
			continue
		if p_pos.distance_to(Vector2(float(mate.get("x", 0.0)), float(mate.get("z", 0.0)))) < 2.4:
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
			and float(w.get("frozen_timer", 0.0)) <= 0.0 and p_pos.distance_to(w2) < 2.8:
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

	var fres: int = TurretSystemRef.try_feed_nearby(ctx, fx_p, fz_p, kind, 2.8, p)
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
	var reach: float = 3.8 if is_turtle else 2.8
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


static func _get_player_tower(p: Dictionary, slot_idx: int) -> String:
	var towers_v: Variant = p.get("towers", null)
	if towers_v is Array:
		var t_arr: Array = towers_v
		if slot_idx >= 0 and slot_idx < t_arr.size():
			return String(t_arr[slot_idx])
	var fallback: Array = GameData.p1_towers if int(p.get("id", 1)) == 1 else GameData.p2_towers
	if slot_idx >= 0 and slot_idx < fallback.size():
		return String(fallback[slot_idx])
	return "frog" if slot_idx == 0 else "slime"


static func _is_pad_occupied(critters: Array, pad_id: String) -> bool:
	for c_v in critters:
		if String((c_v as Dictionary).get("pad_id", "")) == pad_id:
			return true
	return false


static func _find_nearest_empty_pad_for_kind(
	state: Dictionary,
	p: Dictionary,
	p_pos: Vector2,
	kind: String
) -> Dictionary:
	var stage: Dictionary = state.get("stage", {})
	var meta: Dictionary = GameData.get_critter(kind)
	var is_road: bool = bool(meta.get("is_roadblock", false))
	var pads: Array = stage.get("road_pads", []) if is_road else stage.get("turret_pads", [])
	var reach: float = 3.8 if is_road else 2.8
	var critters: Array = state.get("critters", [])
	var best_pad: Dictionary = {}
	var best_sc: float = 1e9

	for pad_v in pads:
		var pad: Dictionary = pad_v
		if _is_pad_occupied(critters, String(pad.get("id", ""))):
			continue
		var pv: Vector3 = pad["pos"]
		var pv2: Vector2 = Vector2(pv.x, pv.z)
		if p_pos.distance_to(pv2) < reach:
			var sc: float = _facing_score(p, pv2)
			if sc < best_sc:
				best_sc = sc
				best_pad = pad
	return best_pad


static func _find_nearest_station(
	stations: Array,
	p: Dictionary,
	p_pos: Vector2,
	station_type: String,
	reach: float
) -> Dictionary:
	var best_st: Dictionary = {}
	var best_sc: float = 1e9
	for st_v in stations:
		var st_def: Dictionary = st_v
		if String(st_def.get("type", "")) == station_type:
			var sp: Vector3 = st_def["pos"]
			var sp2: Vector2 = Vector2(sp.x, sp.z)
			if p_pos.distance_to(sp2) < reach:
				var sc: float = _facing_score(p, sp2)
				if sc < best_sc:
					best_sc = sc
					best_st = st_def
	return best_st


static func _format_build_pad_label(
	state: Dictionary,
	kind0: String,
	k0_key: String,
	kind1: String,
	k1_key: String,
	road_only: bool
) -> String:
	var parts: Array[String] = []
	var pairs: Array = [[kind0, k0_key], [kind1, k1_key]]
	for pair_v in pairs:
		var pair: Array = pair_v
		var k: String = String(pair[0])
		var key_lbl: String = String(pair[1])
		var meta: Dictionary = GameData.get_critter(k)
		if bool(meta.get("is_roadblock", false)) != road_only:
			continue
		var cost: int = TurretSystemRef.get_summon_cost(state, k)
		var short_name: String = String(meta.get("short", k))
		if cost < 0:
			parts.append("[%s]%s(满)" % [key_lbl, short_name])
		else:
			parts.append("[%s]建%s%dG" % [key_lbl, short_name, cost])
	var prefix: String = "路障位: " if road_only else "空地基: "
	return prefix + " / ".join(PackedStringArray(parts))


static func _try_upgrade_nearby_critter(ctx: MatchContextRef, p: Dictionary, p_pos: Vector2) -> bool:
	var state: Dictionary = ctx.state
	var critters: Array = state.get("critters", [])
	var best_c: Dictionary = {}
	var best_ucost: int = 0
	var best_sc: float = 1e9
	for c_v in critters:
		var c: Dictionary = c_v
		var can_ws: bool = TurretSystemRef.can_open_workshop(c)
		var ucost: int = TurretSystemRef.get_upgrade_cost(state, c)
		if not can_ws and ucost <= 0:
			continue
		var ck: String = String(c.get("kind", ""))
		var reach: float = 3.8 if ck == "turtle" else 2.8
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
	# Lv.3+ opens the 0.2x bullet-time Tower Workshop modal (Lv.4 branch choice / branch skills & Lv.5)
	if TurretSystemRef.can_open_workshop(c):
		ctx.open_tower_workshop(p, c)
		return true

	var ucost: int = best_ucost
	var cx: float = float(c.get("x", 0.0))
	var cz: float = float(c.get("z", 0.0))
	if int(state.get("gold", 0)) >= ucost:
		state["gold"] = int(state["gold"]) - ucost
		c["spent_gold"] = int(c.get("spent_gold", 0)) + ucost
		TurretSystemRef.upgrade_critter_level(c)
		SoundFX.play("levelup")
		ctx.spawn_particles(cx, cz, Color(1.0, 0.85, 0.35), 20)
		ctx.add_floater(cx, cz, "👑 升至 Lv.%d!" % int(c["level"]), Color(1.0, 0.85, 0.35), 18)
		ctx.award_xp(p, 12)
	else:
		SoundFX.play("alert")
		ctx.add_floater(cx, cz, "升级需 %dG" % ucost, Color(1.0, 0.85, 0.35), 14)
	return true
