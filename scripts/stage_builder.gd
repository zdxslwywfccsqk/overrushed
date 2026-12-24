class_name StageBuilder
extends RefCounted

## OverRushed v1.0 — Nintendo 2.5D Toybox Diorama Builder (Godot 4.4)
## Uses ModelFactory.make_toon_mat(...) + nintendo_toon.gdshader world-space procedural patterns
## with strict vertical layer separation so every surface is razor-sharp with ZERO Z-fighting.

# ==============================================================================
# NINTENDO TOYBOX PALETTE
# ==============================================================================
const COL_INK := Color(0.14, 0.08, 0.20)
const COL_GRASS_LIGHT := Color(0.45, 0.83, 0.35)
const COL_GRASS_MID := Color(0.32, 0.72, 0.28)
const COL_GRASS_DARK := Color(0.22, 0.54, 0.23)
const COL_DIRT_ROAD := Color(0.87, 0.70, 0.48)
const COL_DIRT_ROAD_ALT := Color(0.79, 0.60, 0.38)
const COL_DIRT_EDGE := Color(0.74, 0.52, 0.31)
const COL_WOOD_LIGHT := Color(0.84, 0.60, 0.33)
const COL_WOOD_MID := Color(0.75, 0.51, 0.27)
const COL_WOOD_DARK := Color(0.55, 0.33, 0.17)
const COL_STONE_LIGHT := Color(0.84, 0.86, 0.90)
const COL_STONE_MID := Color(0.60, 0.64, 0.72)
const COL_STONE_DARK := Color(0.35, 0.38, 0.47)
const COL_WATER_DEEP := Color(0.06, 0.36, 0.50)
const COL_WATER_TOP := Color(0.12, 0.66, 0.84)
const COL_WATER_FOAM := Color(0.66, 0.95, 1.00)
const COL_LAVA_BED := Color(0.15, 0.04, 0.06)
const COL_LAVA_CRUST := Color(0.19, 0.07, 0.11)
const COL_LAVA_VEIN := Color(0.96, 0.32, 0.08)
const COL_LAVA_BRIGHT := Color(1.00, 0.72, 0.05)
const COL_ICE_LIGHT := Color(0.76, 0.95, 1.00)
const COL_ICE_MID := Color(0.52, 0.84, 0.96)
const COL_CANYON_LIGHT := Color(0.91, 0.55, 0.33)
const COL_CANYON_MID := Color(0.78, 0.39, 0.22)
const COL_CANYON_DARK := Color(0.49, 0.21, 0.13)
const COL_GOLD := Color(1.00, 0.82, 0.36)
const COL_GOLD_EMIT := Color(1.00, 0.72, 0.02)
const COL_PINK := Color(0.98, 0.72, 0.82)
const COL_PURPLE := Color(0.62, 0.31, 0.87)
const COL_CYAN := Color(0.30, 0.79, 0.94)
const COL_CRIMSON := Color(0.90, 0.22, 0.27)


# ==============================================================================
# PUBLIC API
# ==============================================================================
static func build_stage(parent: Node3D, stage: Dictionary) -> Dictionary:
	var root := Node3D.new()
	root.name = "OverRushed_Diorama_Stage_%s" % str(stage.get("id", 1))
	parent.add_child(root)

	var animated_props: Array = []
	var wok_nodes: Dictionary = {}
	var lever_nodes: Dictionary = {}
	var bell_nodes: Dictionary = {}

	# 1. Deep chasm bed (y=-2.2) + animated water/lava/canyon surface (y=-1.55)
	var water_mesh := _build_chasm_and_surface(root, stage, animated_props)

	# 2. Raised beveled 3D islands (top flush at y=0.0) + outer biome scenery
	_build_islands(root, stage, animated_props)

	# 3. Viaduct & island cobblestone roads (pattern_mode=5) + West spawn archways
	_build_roads(root, stage)

	# 4. Octagonal turret pads (top y=0.11, ring y=0.14) & green road-block pads (y=0.02, ring y=0.045)
	_build_pads(root, stage, animated_props)

	# 5. Dynamic 3D wooden plank bridges (planks centered at y=0.06, bottom at +0.01)
	var bridge_nodes := _build_bridges(root, stage)

	# 6. Rich 3D interactive stations
	var stations: Array = stage.get("stations", [])
	for st in stations:
		if not (st is Dictionary):
			continue
		var st_type := str(st.get("type", ""))
		match st_type:
			"berry_box":
				root.add_child(_build_crate_dispenser(st, "raw_berry"))
			"chili_box":
				root.add_child(_build_crate_dispenser(st, "raw_chili"))
			"water_well":
				root.add_child(_build_water_well(st, animated_props))
			"dispenser":
				var gives := str(st.get("gives", "raw_berry"))
				if gives == "ice_water":
					root.add_child(_build_water_well(st, animated_props))
				else:
					root.add_child(_build_crate_dispenser(st, gives))
			"wok":
				var wok_obj := _build_wok_station(st)
				root.add_child(wok_obj["root"])
				wok_nodes[str(st.get("id", "wok"))] = wok_obj
			"lever":
				var lever_obj := _build_lever_station(st)
				root.add_child(lever_obj["root"])
				lever_nodes[str(lever_obj["side"])] = lever_obj
			"bell", "coop_bell":
				var bell_obj := _build_coop_bell_station(st)
				root.add_child(bell_obj["root"])
				bell_nodes[str(bell_obj["side"])] = bell_obj

	# 7. Glowing 4-Rune Summoning Altar
	var altar_rings := _build_summoning_altar(root, stage, animated_props)

	# 8. Sleeping 3D Baby Elder Dragon on Golden Cushion Nest
	var baby_dragon := _build_baby_dragon(root, stage)

	return {
		"root": root,
		"stage": stage,
		"water_mesh": water_mesh,
		"bridge_nodes": bridge_nodes,
		"wok_nodes": wok_nodes,
		"lever_nodes": lever_nodes,
		"bell_nodes": bell_nodes,
		"altar_rings": altar_rings,
		"baby_dragon": baby_dragon,
		"animated_props": animated_props,
	}


static func update_stage(diorama: Dictionary, st: Dictionary, dt: float, t: float) -> void:
	if diorama.is_empty():
		return
	var stage: Dictionary = diorama.get("stage", {})
	var chasm_type := str(_get_any(stage, ["chasm_type", "chasmType"], "water"))

	# 1. Gentle water / lava surface vertical breathe (stays strictly around y=-1.55)
	var water_mesh: Node3D = diorama.get("water_mesh", null)
	if is_instance_valid(water_mesh):
		var bob_speed := 1.8 if chasm_type == "lava" else 2.2
		var bob_amp := 0.025 if chasm_type != "canyon" else 0.0
		water_mesh.position.y = -1.55 + sin(t * bob_speed) * bob_amp

	# 2. Ambient animated props (banners, crystals, bubbles, mist, streaks, pad rings)
	var wind_active := _is_wind_active(st, stage)
	var props: Array = diorama.get("animated_props", [])
	for p in props:
		if not (p is Dictionary):
			continue
		var node: Node3D = p.get("node", null)
		if not is_instance_valid(node):
			continue
		var ptype := str(p.get("type", ""))
		var phase := float(p.get("phase", 0.0))
		match ptype:
			"banner":
				var spd := 11.5 if wind_active else 3.6
				var amp := 0.42 if wind_active else 0.16
				var base_rot := 0.35 if wind_active else 0.0
				node.rotation.y = base_rot + sin(t * spd + phase) * amp
			"float_spin":
				var base_y := float(p.get("base_y", node.position.y))
				var amp := float(p.get("amp", 0.10))
				var spd := float(p.get("speed", 2.5))
				var spin := float(p.get("spin", 1.8))
				node.position.y = base_y + sin(t * spd + phase) * amp
				node.rotation.y = t * spin + phase
			"bob":
				var base_y := float(p.get("base_y", node.position.y))
				var amp := float(p.get("amp", 0.05))
				var spd := float(p.get("speed", 2.1))
				node.position.y = base_y + sin(t * spd + phase) * amp
			"crystal_pulse":
				var mat: Material = p.get("mat", null)
				if mat is ShaderMaterial:
					var base_em := float(p.get("base_em", 0.45))
					(mat as ShaderMaterial).set_shader_parameter("emission_strength", base_em + sin(t * 2.6 + phase) * 0.18)
			"water_streak", "canyon_mist":
				var min_z := float(p.get("min_z", -9.0))
				var max_z := float(p.get("max_z", 9.0))
				var span := maxf(0.1, max_z - min_z)
				var spd := float(p.get("speed", 0.7)) * (2.6 if (ptype == "canyon_mist" and wind_active) else 1.0)
				var nz := node.position.z + spd * dt
				if nz > max_z:
					nz -= span
				node.position.z = nz
			"lava_bubble":
				var s := 0.65 + (sin(t * 3.4 + phase) * 0.5 + 0.5) * 0.75
				node.scale = Vector3(s, s * 0.65, s)
				node.position.y = float(p.get("base_y", -1.50)) + (s - 0.65) * 0.12
			"lava_drift":
				var base_x := float(p.get("base_x", 0.0))
				node.position.x = base_x + sin(t * 0.9 + phase) * 0.35
				node.rotation.y = sin(t * 0.6 + phase) * 0.22
			"pad_pulse":
				var pmat: StandardMaterial3D = p.get("mat", null)
				if pmat != null:
					var base_a := float(p.get("base_alpha", 0.80))
					var c := pmat.albedo_color
					c.a = base_a * (0.72 + 0.28 * sin(t * 2.8 + phase))
					pmat.albedo_color = c

	# 3. Dynamic Plank Bridges (intact vs broken + repair % tag)
	var bridge_nodes: Dictionary = diorama.get("bridge_nodes", {})
	var st_bridges = st.get("bridges", null)
	for b_id in bridge_nodes.keys():
		var bm: Dictionary = bridge_nodes[b_id]
		var bs := _lookup_item(st_bridges, str(b_id), "")
		var is_broken := false
		if not bs.is_empty():
			if bool(bs.get("broken", false)) or bool(bs.get("retracted", false)):
				is_broken = true
			elif bs.has("intact") and not bool(bs.get("intact", true)):
				is_broken = true
			elif bs.has("open") and not bool(bs.get("open", true)):
				is_broken = true
			elif bs.has("hp") and float(bs.get("hp", 1.0)) <= 0.0:
				is_broken = true

		var intact_g: Node3D = bm.get("intact_group", null)
		var broken_g: Node3D = bm.get("broken_group", null)
		var warn_g: Node3D = bm.get("warn_group", null)
		var b_tag: Label3D = bm.get("tag", null)

		if is_instance_valid(intact_g):
			intact_g.visible = not is_broken
		if is_instance_valid(broken_g):
			broken_g.visible = is_broken
		if is_broken and is_instance_valid(warn_g):
			warn_g.position.y = 0.24 + sin(t * 5.0) * 0.09
			warn_g.rotation.y = t * 1.4
		if is_broken and is_instance_valid(b_tag):
			var rp := float(_get_any(bs, ["repair_progress", "repairProgress", "repair"], 0.0))
			if rp > 0.001:
				var pct := mini(99, int(round(rp * 100.0)))
				_set_label_style(b_tag, "🔧 抢修中 %d%%" % pct, Color(1.0, 0.90, 0.45))
			else:
				_set_label_style(b_tag, "🔧 断桥! 按交互抢修", Color(1.0, 0.55, 0.62))

	# 4. Wok Stoves (flame flicker, cooking bounce, fried chili sync, fire/ice hazards, progress tag)
	var wok_nodes: Dictionary = diorama.get("wok_nodes", {})
	var st_woks = st.get("woks", null)
	var st_stations = st.get("stations", null)
	var lava_heat := bool(_get_any(stage, ["lava_heat_south", "lavaHeatSouth"], false))

	for w_id in wok_nodes.keys():
		var wm: Dictionary = wok_nodes[w_id]
		var ws := _lookup_item(st_woks, str(w_id), "")
		if ws.is_empty():
			ws = _lookup_item(st_stations, str(w_id), "")

		var w_state := str(ws.get("state", ""))
		var is_fire := (
			bool(_get_any(ws, ["on_fire", "onFire", "burning"], false))
			or w_state == "fire"
			or float(_get_any(ws, ["fire_timer", "fireTimer"], 0.0)) > 0.0
		)
		var is_frozen := (
			bool(ws.get("frozen", false))
			or w_state == "frozen"
			or float(_get_any(ws, ["ice_timer", "iceTimer", "freeze_timer", "freezeTimer"], 0.0)) > 0.0
		)
		var raw_prog := float(_get_any(ws, ["cook_progress", "cookProgress", "progress"], -1.0))
		if raw_prog < 0.0:
			var ct := float(_get_any(ws, ["cook_timer", "cookTimer"], 0.0))
			var cmax := float(_get_any(ws, ["cook_time", "cookTime", "cook_duration"], 3.0))
			raw_prog = clampf(ct / maxf(0.01, cmax), 0.0, 1.0) if ct > 0.0 else 0.0

		var item_str := str(_get_any(ws, ["item", "content", "output"], ""))
		var is_done := (
			not is_fire and not is_frozen and (
				bool(_get_any(ws, ["ready", "done"], false))
				or w_state == "done" or w_state == "ready"
				or item_str == "fried_chili"
				or raw_prog >= 1.0
			)
		)
		var is_cooking := (
			not is_fire and not is_frozen and not is_done and (
				bool(ws.get("cooking", false))
				or w_state == "cooking"
				or (raw_prog > 0.0 and raw_prog < 1.0)
			)
		)

		var w_root: Node3D = wm.get("root", null)
		var flame_mesh: Node3D = wm.get("flame_mesh", null)
		var fire_mesh: Node3D = wm.get("fire_mesh", null)
		var ice_mesh: Node3D = wm.get("ice_mesh", null)
		var prog_ring: Node3D = wm.get("progress_ring", null)
		var prog_mat: StandardMaterial3D = wm.get("progress_mat", null)
		var anchor: Node3D = wm.get("content_anchor", null)
		var w_tag: Label3D = wm.get("tag", null)

		# Burner flame flicker
		if is_instance_valid(flame_mesh):
			var hot_mul := 1.22 if lava_heat else 1.0
			var wx := w_root.position.x if is_instance_valid(w_root) else 0.0
			var f_scale := (1.25 if is_cooking else 0.78) * hot_mul * (0.90 + sin(t * 14.0 + wx) * 0.14)
			flame_mesh.visible = not is_frozen
			if not is_frozen:
				flame_mesh.scale = Vector3(f_scale, f_scale * (0.95 + cos(t * 18.0 + wx) * 0.15), f_scale)

		# Fire hazard mesh
		if is_instance_valid(fire_mesh):
			fire_mesh.visible = is_fire
			if is_fire:
				var fs := 0.92 + sin(t * 16.0) * 0.15
				fire_mesh.scale = Vector3(fs, 0.90 + cos(t * 19.0) * 0.22, fs)
				fire_mesh.rotation.y = t * 4.5

		# Ice hazard mesh
		if is_instance_valid(ice_mesh):
			ice_mesh.visible = is_frozen
			if is_frozen:
				var isc := 0.98 + sin(t * 3.0) * 0.03
				ice_mesh.scale = Vector3(isc, isc, isc)

		# Progress ring
		if is_instance_valid(prog_ring):
			if is_cooking or is_done:
				prog_ring.visible = true
				var clamped := clampf(1.0 if is_done else raw_prog, 0.15, 1.0)
				var rs := 0.78 + clamped * 0.34
				prog_ring.scale = Vector3(rs, 0.12, rs)
				if prog_mat != null:
					var rc := Color(0.50, 0.93, 0.60) if is_done else COL_GOLD
					rc.a = (0.65 + 0.35 * sin(t * 8.0)) if is_done else 0.88
					prog_mat.albedo_color = rc
			else:
				prog_ring.visible = false

		# Sync wok content mesh (raw_chili -> fried_chili / burnt)
		var content_kind := ""
		if not ws.is_empty():
			if item_str != "":
				content_kind = item_str
			elif is_done:
				content_kind = "fried_chili"
			elif is_cooking:
				content_kind = str(_get_any(ws, ["cooking_item", "cookingItem"], "raw_chili"))
			elif bool(ws.get("burnt", false)):
				content_kind = "burnt"
		_sync_wok_content(wm, content_kind)

		if is_instance_valid(anchor):
			if anchor.get_child_count() > 0 and is_cooking:
				anchor.rotation.y = t * 3.2
				anchor.position.y = 0.88 + absf(sin(t * 7.5)) * 0.15
			elif anchor.get_child_count() > 0 and is_done:
				anchor.rotation.y = t * 1.4
				anchor.position.y = 0.92 + sin(t * 5.0) * 0.06
			else:
				anchor.position.y = 0.88

		# Dynamic status tag
		if is_instance_valid(w_tag):
			if is_fire:
				_set_label_style(w_tag, "🔥 着火! 快浇冰水", Color(1.0, 0.42, 0.42))
			elif is_frozen:
				_set_label_style(w_tag, "❄️ 冰封! 按交互破冰", Color(0.55, 0.92, 1.0))
			elif is_done:
				_set_label_style(w_tag, "🌶️ 出锅! 快来取", Color(0.55, 0.98, 0.65))
			elif is_cooking:
				_set_label_style(w_tag, "🔥 爆炒 %d%%" % int(round(raw_prog * 100.0)), Color(1.0, 0.88, 0.42))
			else:
				_set_label_style(w_tag, str(wm.get("base_label", "爆炒灶")), Color(1.0, 0.95, 0.84))

	# 5. Twin Red/Gold Ultimate Levers (smooth tilt angle + ult ready glow)
	var lever_nodes: Dictionary = diorama.get("lever_nodes", {})
	var st_levers = st.get("levers", null)
	var ult_energy := float(_get_any(st, ["ult_energy", "ultEnergy", "ult_charge", "ultCharge", "combo_charge", "comboCharge"], 0.0))
	var ult_ready := bool(_get_any(st, ["ult_ready", "ultReady"], false)) or ult_energy >= 100.0

	for l_side in lever_nodes.keys():
		var lm: Dictionary = lever_nodes[l_side]
		var l_id := str(lm.get("id", ""))
		var side_str := str(lm.get("side", l_side))
		var ls := _lookup_item(st_levers, l_id, side_str)
		if ls.is_empty():
			ls = _lookup_item(st_stations, l_id, side_str)

		var is_pulled := false
		if not ls.is_empty():
			is_pulled = (
				bool(_get_any(ls, ["pulled", "active"], false))
				or float(_get_any(ls, ["pull_timer", "pullTimer", "timer"], 0.0)) > 0.0
			)
		else:
			var side_timer := (
				float(_get_any(st, ["lever_left_timer", "leverLeftTimer"], 0.0))
				if side_str == "left"
				else float(_get_any(st, ["lever_right_timer", "leverRightTimer"], 0.0))
			)
			is_pulled = side_timer > 0.0

		var pivot: Node3D = lm.get("handle_pivot", null)
		if is_instance_valid(pivot):
			var target_z := -0.52 if is_pulled else 0.42
			pivot.rotation.z = lerpf(pivot.rotation.z, target_z, minf(1.0, dt * 12.0))

		var glow_mat: StandardMaterial3D = lm.get("glow_mat", null)
		if glow_mat != null:
			var pulse := (0.55 + 0.45 * sin(t * 7.5)) if (ult_ready or is_pulled) else 0.35
			var lc := Color(0.50, 0.93, 0.60) if is_pulled else (COL_GOLD if ult_ready else COL_STONE_MID)
			lc.a = pulse
			glow_mat.albedo_color = lc

		var knob_mat: Material = lm.get("knob_mat", null)
		if knob_mat is ShaderMaterial:
			var em := (0.72 + 0.30 * sin(t * 7.5)) if (ult_ready or is_pulled) else 0.22
			(knob_mat as ShaderMaterial).set_shader_parameter("emission_strength", em)

		var l_tag: Label3D = lm.get("tag", null)
		if is_instance_valid(l_tag):
			if is_pulled:
				_set_label_style(l_tag, "⚡ 合体触发中!", Color(0.55, 0.98, 0.65))
			elif ult_ready:
				_set_label_style(l_tag, "⚡ 双人同拉大招!", Color(1.0, 0.90, 0.38))
			else:
				_set_label_style(l_tag, str(lm.get("base_label", "合体拉杆")), Color(1.0, 0.94, 0.80))

	# 6. Twin Golden Co-op Bell Towers (swinging when rung + urgent golden pulse on Boss shield!)
	var bell_nodes: Dictionary = diorama.get("bell_nodes", {})
	var st_bells = _get_any(st, ["bells", "coop_bells", "coopBells"], null)
	var boss_shield_active := _is_boss_shield_active(st)
	var coop_dict: Dictionary = st.get("coop", {}) if (st.get("coop", null) is Dictionary) else {}

	for b_side in bell_nodes.keys():
		var bm: Dictionary = bell_nodes[b_side]
		var b_id := str(bm.get("id", ""))
		var side_str := str(bm.get("side", b_side))
		var bs := _lookup_item(st_bells, b_id, side_str)
		if bs.is_empty():
			bs = _lookup_item(st_stations, b_id, side_str)

		var ring_timer := 0.0
		var is_ringing := false
		if not bs.is_empty():
			ring_timer = float(_get_any(bs, ["ring_timer", "ringTimer", "active_timer", "activeTimer", "timer"], 0.0))
			is_ringing = ring_timer > 0.0 or bool(_get_any(bs, ["rung", "active"], false))
		else:
			if side_str == "left":
				ring_timer = float(_get_any(coop_dict, ["bell_left_timer", "bellLeftTimer"], _get_any(st, ["bell_left_timer", "bellLeftTimer"], 0.0)))
			else:
				ring_timer = float(_get_any(coop_dict, ["bell_right_timer", "bellRightTimer"], _get_any(st, ["bell_right_timer", "bellRightTimer"], 0.0)))
			is_ringing = ring_timer > 0.0

		var bell_pivot: Node3D = bm.get("bell_pivot", null)
		if is_instance_valid(bell_pivot):
			if is_ringing:
				var swing_amp := minf(0.68, 0.30 + ring_timer * 0.32)
				bell_pivot.rotation.z = sin(t * 22.0) * swing_amp
			elif boss_shield_active:
				bell_pivot.rotation.z = sin(t * 7.2) * 0.16
			else:
				bell_pivot.rotation.z = lerpf(bell_pivot.rotation.z, 0.0, minf(1.0, dt * 6.0))

		var b_ring: Node3D = bm.get("glow_ring", null)
		var b_glow_mat: StandardMaterial3D = bm.get("glow_mat", null)
		if is_instance_valid(b_ring) and b_glow_mat != null:
			if is_ringing:
				var rs := 1.08 + sin(t * 14.0) * 0.08
				b_ring.scale = Vector3(rs, 0.12, rs)
				b_glow_mat.albedo_color = Color(0.50, 0.93, 0.60, 0.85 + 0.15 * sin(t * 14.0))
			elif boss_shield_active:
				var rs := 1.04 + sin(t * 9.5) * 0.14
				b_ring.scale = Vector3(rs, 0.12, rs)
				b_glow_mat.albedo_color = Color(1.0, 0.82, 0.25, 0.55 + 0.45 * sin(t * 9.5))
			else:
				b_ring.scale = Vector3(1.0, 0.12, 1.0)
				b_glow_mat.albedo_color = Color(0.30, 0.79, 0.94, 0.35 + 0.15 * sin(t * 2.5))

		var bell_mat: Material = bm.get("bell_mat", null)
		if bell_mat is ShaderMaterial:
			var em := 0.95 if is_ringing else ((0.60 + 0.35 * sin(t * 9.5)) if boss_shield_active else 0.28)
			(bell_mat as ShaderMaterial).set_shader_parameter("emission_strength", em)

		var bell_tag: Label3D = bm.get("tag", null)
		if is_instance_valid(bell_tag):
			if is_ringing:
				_set_label_style(bell_tag, "🔔 共鸣响起!", Color(0.55, 0.98, 0.65))
			elif boss_shield_active:
				_set_label_style(bell_tag, "🔔 双人同敲破盾!", Color(1.0, 0.86, 0.30))
			else:
				_set_label_style(bell_tag, str(bm.get("base_label", "🔔 双人共鸣钟")), Color(1.0, 0.93, 0.72))

	# 7. 4-Rune Summoning Altar Affordability Pulse
	var gold := float(st.get("gold", 0.0))
	var default_cost := float(_get_any(st, ["altar_cost", "altarCost", "summon_cost", "summonCost"], 60.0))
	var st_slots = _get_any(st, ["altar_slots", "altarSlots"], [])
	var altar_rings: Array = diorama.get("altar_rings", [])

	for i in range(altar_rings.size()):
		var sm: Dictionary = altar_rings[i]
		var slot_state: Dictionary = {}
		if st_slots is Array and i < st_slots.size() and st_slots[i] is Dictionary:
			slot_state = st_slots[i]
		var affordable := false
		if not slot_state.is_empty():
			if slot_state.has("affordable"):
				affordable = bool(slot_state.get("affordable", false))
			elif slot_state.has("cost"):
				affordable = gold >= float(slot_state.get("cost", 9999.0))
		else:
			affordable = gold >= default_cost

		var pulse := 0.5 + 0.5 * sin(t * (5.6 if affordable else 2.2) + float(i) * 0.9)
		var ring_node: Node3D = sm.get("ring", null)
		var ring_mat: StandardMaterial3D = sm.get("ring_mat", null)
		var core_mat: Material = sm.get("core_mat", null)
		if is_instance_valid(ring_node) and ring_mat != null:
			var sc := (0.98 + pulse * 0.08) if affordable else 1.0
			ring_node.scale = Vector3(sc, 0.12, sc)
			var col := COL_GOLD if affordable else COL_PURPLE
			col.a = (0.55 + pulse * 0.45) if affordable else (0.35 + pulse * 0.25)
			ring_mat.albedo_color = col
		if core_mat is ShaderMaterial:
			(core_mat as ShaderMaterial).set_shader_parameter("emission_strength", (0.48 + pulse * 0.45) if affordable else 0.25)

	# 8. Sleeping Baby Elder Dragon Breathing + Sneeze Flame Cone!
	var dragon: Dictionary = diorama.get("baby_dragon", {})
	if not dragon.is_empty():
		var sneeze_timer := float(_get_any(st, ["dragon_sneeze_timer", "dragonSneezeTimer", "sneeze_timer", "sneezeTimer"], 0.0))
		var hurt_timer := float(_get_any(st, ["dragon_hurt_timer", "dragonHurtTimer"], 0.0))
		var is_sneezing := sneeze_timer > 0.0

		var body_pivot: Node3D = dragon.get("body_pivot", null)
		var head_group: Node3D = dragon.get("head_group", null)
		var wing_l: Node3D = dragon.get("wing_l", null)
		var wing_r: Node3D = dragon.get("wing_r", null)
		var sneeze_cone: Node3D = dragon.get("sneeze_cone", null)
		var d_tag: Label3D = dragon.get("tag", null)

		if is_instance_valid(body_pivot):
			var breath := sin(t * 2.4)
			body_pivot.scale = Vector3(1.0 + breath * 0.045, 1.0 - breath * 0.04, 1.0 + breath * 0.045)

		if is_instance_valid(head_group):
			if is_sneezing:
				head_group.rotation.x = -0.22 + sin(t * 28.0) * 0.14
				head_group.rotation.z = 0.0
				head_group.position.z = 0.56 + sin(t * 28.0) * 0.06
			elif hurt_timer > 0.0:
				head_group.rotation.x = 0.0
				head_group.rotation.z = sin(t * 24.0) * 0.22
				head_group.position.z = 0.56
			else:
				head_group.rotation.x = sin(t * 2.4 - 0.5) * 0.08
				head_group.rotation.z = 0.0
				head_group.position.z = 0.56

		if is_instance_valid(wing_l) and is_instance_valid(wing_r):
			var flap := sin(t * 24.0) * 0.45 if is_sneezing else sin(t * 2.4) * 0.08
			wing_l.rotation.z = flap
			wing_r.rotation.z = -flap

		if is_instance_valid(sneeze_cone):
			sneeze_cone.visible = is_sneezing
			if is_sneezing:
				var ss := 0.85 + sin(t * 26.0) * 0.22
				sneeze_cone.scale = Vector3(ss, ss, 1.0 + cos(t * 22.0) * 0.18)
				sneeze_cone.rotation.z = t * 8.0

		if is_instance_valid(d_tag):
			if is_sneezing:
				_set_label_style(d_tag, "🔥 阿嚏!! 幼龙喷嚏!", Color(1.0, 0.86, 0.30))
			elif hurt_timer > 0.0:
				_set_label_style(d_tag, "💦 幼龙受惊!", Color(1.0, 0.52, 0.58))
			else:
				_set_label_style(d_tag, "💤 幼年古龙", Color(1.0, 0.96, 0.82))


# ==============================================================================
# MATERIAL & PRIMITIVE HELPERS
# ==============================================================================
static func _toon(col: Color, opts: Dictionary = {}) -> ShaderMaterial:
	return ModelFactory.make_toon_mat(col, opts)


static func _make_fx_mat(
	col: Color,
	unshaded: bool = true,
	double_sided: bool = true,
	depth_write: bool = false,
	emit_energy: float = 0.0
) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	if col.a < 0.999:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	else:
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
		mat.roughness = 0.72
	if double_sided:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if not depth_write:
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if emit_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = Color(col.r, col.g, col.b)
		mat.emission_energy_multiplier = emit_energy
	return mat


static func _add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	cast_shadow: bool = true
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if cast_shadow
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	parent.add_child(mi)
	return mi


static func _box(w: float, h: float, d: float) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3(w, h, d)
	return m


static func _cyl(top_r: float, bot_r: float, h: float, segs: int = 12) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top_r
	m.bottom_radius = bot_r
	m.height = h
	m.radial_segments = segs
	m.rings = 1
	return m


static func _cone(r: float, h: float, segs: int = 8) -> CylinderMesh:
	return _cyl(0.0, r, h, segs)


static func _sphere(r: float, segs: int = 14, rings: int = 10) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = segs
	m.rings = rings
	return m


static func _capsule(r: float, mid_h: float, segs: int = 10) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = maxf(r * 2.0 + 0.02, mid_h + r * 2.0)
	m.radial_segments = segs
	m.rings = 4
	return m


static func _torus(inner_r: float, outer_r: float, rings: int = 18, ring_segs: int = 8) -> TorusMesh:
	var m := TorusMesh.new()
	m.inner_radius = maxf(0.01, inner_r)
	m.outer_radius = maxf(inner_r + 0.02, outer_r)
	m.rings = rings
	m.ring_segments = ring_segs
	return m


static func _octa(r: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 4
	m.rings = 1
	return m


static func _make_ground_ring(parent: Node3D, inner_r: float, outer_r: float, col: Color, y_pos: float) -> Dictionary:
	var mat := _make_fx_mat(col, true, true, false, 0.0)
	var mi := _add_mesh(
		parent,
		_torus(inner_r, outer_r, 28, 6),
		mat,
		Vector3(0.0, y_pos, 0.0),
		Vector3.ZERO,
		Vector3(1.0, 0.12, 1.0),
		false
	)
	return { "node": mi, "mat": mat }


static func _make_label(text: String, y_pos: float, color: Color = Color(1.0, 0.96, 0.88), font_size: int = 40) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = text
	lbl.position = Vector3(0.0, y_pos, 0.0)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.pixel_size = 0.0082
	lbl.font_size = font_size
	lbl.outline_size = 14
	lbl.modulate = color
	lbl.outline_modulate = COL_INK
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.set_meta("_last_lbl", text)
	return lbl


static func _set_label_style(lbl: Label3D, text: String, col: Color) -> void:
	var key := "%s|%s" % [text, col.to_html(false)]
	if lbl.has_meta("_last_lbl") and str(lbl.get_meta("_last_lbl")) == key:
		return
	lbl.set_meta("_last_lbl", key)
	lbl.text = text
	lbl.modulate = col


static func _create_item_mesh(kind: String) -> Node3D:
	if kind == "burnt" or kind == "charred":
		var bg := Node3D.new()
		_add_mesh(bg, _octa(0.22), _toon(Color(0.16, 0.13, 0.18)), Vector3(0.0, 0.22, 0.0), Vector3(0.3, 0.5, 0.2))
		return bg
	if ModelFactory != null and ModelFactory.has_method("create_item_node"):
		var node = ModelFactory.create_item_node(kind)
		if node is Node3D:
			return node
	var g := Node3D.new()
	_add_mesh(g, _octa(0.22), _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.75 }), Vector3(0.0, 0.28, 0.0))
	return g


# ==============================================================================
# DECORATIVE SCENERY BUILDERS (Strictly Outside Walkable Play Zones!)
# ==============================================================================
static func _create_toy_pine_tree(scale_val: float = 1.0) -> Node3D:
	var g := Node3D.new()
	var trunk_mat := _toon(COL_WOOD_DARK)
	var leaf_dark := _toon(COL_GRASS_DARK)
	var leaf_mid := _toon(COL_GRASS_MID)
	var leaf_top := _toon(COL_GRASS_LIGHT)
	_add_mesh(g, _cyl(0.16, 0.24, 0.76, 8), trunk_mat, Vector3(0.0, 0.38, 0.0))
	_add_mesh(g, _cone(0.88, 1.05, 9), leaf_dark, Vector3(0.0, 1.05, 0.0))
	_add_mesh(g, _cone(0.68, 0.92, 9), leaf_mid, Vector3(0.0, 1.62, 0.0))
	_add_mesh(g, _cone(0.44, 0.72, 9), leaf_top, Vector3(0.0, 2.12, 0.0))
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_shrub(scale_val: float = 1.0, has_flowers: bool = true) -> Node3D:
	var g := Node3D.new()
	var bush_mat := _toon(COL_GRASS_MID)
	var bush_hi := _toon(COL_GRASS_LIGHT)
	_add_mesh(g, _sphere(0.42, 10, 8), bush_mat, Vector3(0.0, 0.28, 0.0))
	_add_mesh(g, _sphere(0.32, 10, 8), bush_hi, Vector3(-0.28, 0.22, 0.14))
	_add_mesh(g, _sphere(0.30, 10, 8), bush_hi, Vector3(0.28, 0.24, -0.10))
	if has_flowers:
		var f1 := _toon(COL_GOLD)
		var f2 := _toon(COL_PINK)
		_add_mesh(g, _sphere(0.08, 7, 6), f1, Vector3(-0.22, 0.48, 0.22), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _sphere(0.08, 7, 6), f2, Vector3(0.20, 0.52, 0.14), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(g, _sphere(0.07, 7, 6), f1, Vector3(0.05, 0.65, -0.05), Vector3.ZERO, Vector3.ONE, false)
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_ice_crystal_cluster(scale_val: float, animated_props: Array, phase: float) -> Node3D:
	var g := Node3D.new()
	var ice_mat := _toon(COL_ICE_MID, {
		"emission": COL_CYAN,
		"emission_strength": 0.48,
		"rim_color": Color(0.85, 0.98, 1.0),
		"rim_strength": 0.65,
		"unique": true,
	})
	var tip_mat := _toon(COL_ICE_LIGHT, {
		"emission": Color(0.55, 0.90, 1.0),
		"emission_strength": 0.42,
	})
	_add_mesh(g, _cone(0.28, 1.35, 6), ice_mat, Vector3(0.0, 0.65, 0.0), Vector3(0.05, 0.2, -0.08))
	_add_mesh(g, _cone(0.20, 0.92, 6), tip_mat, Vector3(-0.26, 0.42, 0.14), Vector3(0.22, 0.4, 0.34))
	_add_mesh(g, _cone(0.18, 0.80, 6), ice_mat, Vector3(0.24, 0.36, -0.10), Vector3(-0.18, 0.1, -0.32))
	animated_props.append({ "type": "crystal_pulse", "node": g, "mat": ice_mat, "base_em": 0.48, "phase": phase })
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_tavern_lantern_post(scale_val: float = 1.0) -> Node3D:
	var g := Node3D.new()
	var wood_mat := _toon(COL_WOOD_DARK)
	var iron_mat := _toon(COL_STONE_DARK)
	var glow_mat := _toon(COL_LAVA_BRIGHT, { "emission": Color(1.0, 0.62, 0.10), "emission_strength": 0.95 })
	_add_mesh(g, _cyl(0.08, 0.11, 1.65, 8), wood_mat, Vector3(0.0, 0.82, 0.0))
	_add_mesh(g, _box(0.55, 0.09, 0.09), wood_mat, Vector3(0.22, 1.58, 0.0))
	_add_mesh(g, _cyl(0.14, 0.18, 0.30, 6), glow_mat, Vector3(0.42, 1.32, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _cone(0.22, 0.16, 6), iron_mat, Vector3(0.42, 1.50, 0.0))
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_cactus(scale_val: float = 1.0) -> Node3D:
	var g := Node3D.new()
	var c_mat := _toon(Color(0.30, 0.62, 0.35))
	var fl_mat := _toon(Color(1.0, 0.42, 0.55))
	_add_mesh(g, _capsule(0.20, 0.92, 10), c_mat, Vector3(0.0, 0.66, 0.0))
	_add_mesh(g, _capsule(0.13, 0.40, 8), c_mat, Vector3(-0.30, 0.72, 0.0), Vector3(0.0, 0.0, 0.45))
	_add_mesh(g, _capsule(0.13, 0.34, 8), c_mat, Vector3(0.28, 0.84, 0.04), Vector3(0.0, 0.0, -0.45))
	_add_mesh(g, _sphere(0.10, 8, 7), fl_mat, Vector3(0.0, 1.34, 0.0), Vector3.ZERO, Vector3(1.0, 0.8, 1.0), false)
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_red_rock_pillar(scale_val: float = 1.0, phase: float = 0.0) -> Node3D:
	var g := Node3D.new()
	var rock_mid := _toon(COL_CANYON_MID)
	var rock_light := _toon(COL_CANYON_LIGHT)
	var rock_dark := _toon(COL_CANYON_DARK)
	_add_mesh(g, _cyl(0.55, 0.72, 0.95, 7), rock_dark, Vector3(0.0, 0.47, 0.0), Vector3(0.0, phase, 0.0))
	_add_mesh(g, _cyl(0.42, 0.56, 0.70, 7), rock_mid, Vector3(0.04, 1.15, -0.02), Vector3(0.0, phase + 0.5, 0.0))
	_add_mesh(g, _cyl(0.52, 0.38, 0.28, 7), rock_light, Vector3(0.0, 1.56, 0.0), Vector3(0.0, phase + 1.0, 0.0))
	g.scale = Vector3.ONE * scale_val
	return g


static func _create_royal_banner(animated_props: Array, phase: float) -> Node3D:
	var g := Node3D.new()
	var pole_mat := _toon(COL_STONE_LIGHT)
	var gold_mat := _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.25 })
	var flag_mat := _toon(COL_CRIMSON)

	_add_mesh(g, _cyl(0.055, 0.07, 1.92, 8), pole_mat, Vector3(0.0, 0.96, 0.0))
	_add_mesh(g, _sphere(0.11, 8, 8), gold_mat, Vector3(0.0, 1.96, 0.0))

	var flag_pivot := Node3D.new()
	flag_pivot.position = Vector3(0.0, 1.56, 0.0)
	g.add_child(flag_pivot)

	# Thin solid 3D pennant + gold emblem stripe (works cleanly with cull_back toon shader!)
	_add_mesh(flag_pivot, _box(0.84, 0.46, 0.045), flag_mat, Vector3(0.42, 0.0, 0.0))
	_add_mesh(flag_pivot, _box(0.78, 0.09, 0.06), gold_mat, Vector3(0.42, 0.0, 0.0), Vector3.ZERO, Vector3.ONE, false)

	animated_props.append({ "type": "banner", "node": flag_pivot, "phase": phase })
	return g


# ==============================================================================
# 1. CHASM BED (y = -2.2) & WATER / LAVA / CANYON SURFACE (y = -1.55)
# ==============================================================================
static func _build_chasm_and_surface(root: Node3D, stage: Dictionary, animated_props: Array) -> MeshInstance3D:
	var chasm_type := str(_get_any(stage, ["chasm_type", "chasmType"], "water"))

	var bed_col := COL_WATER_DEEP
	if chasm_type == "lava":
		bed_col = COL_LAVA_BED
	elif chasm_type == "canyon":
		bed_col = Color(0.36, 0.15, 0.09)

	# Deep chasm under-bed strictly at y = -2.2
	var bed_mesh := PlaneMesh.new()
	bed_mesh.size = Vector2(56.0, 36.0)
	_add_mesh(root, bed_mesh, _toon(bed_col, { "rim_strength": 0.0 }), Vector3(0.0, -2.2, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# Surface plane strictly at y = -1.55
	var surf_mesh := PlaneMesh.new()
	surf_mesh.size = Vector2(54.0, 34.0)
	surf_mesh.subdivide_width = 16
	surf_mesh.subdivide_depth = 12

	var surf_mat: Material
	if chasm_type == "lava":
		# Stage 2: Deep volcanic obsidian crust + glowing molten orange veins (pattern_mode = 7)
		surf_mat = _toon(COL_LAVA_CRUST, {
			"secondary": COL_LAVA_VEIN,
			"pattern_mode": 7,
			"pattern_scale": 0.30,
			"flow_speed": 0.45,
			"rim_strength": 0.14,
		})
	elif chasm_type == "canyon":
		# Stage 3: Warm sandy sandstone canyon floor (pattern_mode = 4)
		surf_mat = _toon(Color(0.86, 0.56, 0.34), {
			"secondary": Color(0.75, 0.44, 0.25),
			"pattern_mode": 4,
			"pattern_scale": 0.26,
			"rim_strength": 0.12,
		})
	else:
		# Stage 1: Flowing turquoise cartoon water waves (pattern_mode = 6)
		surf_mat = _toon(COL_WATER_TOP, {
			"secondary": COL_WATER_FOAM,
			"pattern_mode": 6,
			"pattern_scale": 0.34,
			"flow_speed": 0.72,
			"rim_strength": 0.20,
		})

	var water_mi := _add_mesh(root, surf_mesh, surf_mat, Vector3(0.0, -1.55, 0.0), Vector3.ZERO, Vector3.ONE, false)

	# Surface ambient details (well separated vertically from y=-1.55)
	if chasm_type == "water":
		var foam_mat := _make_fx_mat(Color(0.88, 0.98, 1.0, 0.62), true, true, false)
		var lily_mat := _toon(Color(0.32, 0.72, 0.53))
		for i in range(12):
			var z := -8.4 + float(i) * 1.5
			var x := (-0.75 if i % 2 == 0 else 0.75) + sin(float(i) * 2.1) * 0.45
			var streak := _add_mesh(root, _box(0.18, 0.025, 0.85), foam_mat, Vector3(x, -1.50, z), Vector3.ZERO, Vector3.ONE, false)
			animated_props.append({
				"type": "water_streak",
				"node": streak,
				"min_z": -9.0,
				"max_z": 9.0,
				"speed": 0.70 + float(i % 3) * 0.20,
				"phase": float(i) * 0.8,
			})
		var lily_spots := [Vector2(-1.2, -4.4), Vector2(1.1, 4.1), Vector2(-1.0, 2.8), Vector2(1.2, -2.9)]
		for idx in range(lily_spots.size()):
			var lp: Vector2 = lily_spots[idx]
			var pad := _add_mesh(root, _cyl(0.36, 0.36, 0.04, 12), lily_mat, Vector3(lp.x, -1.49, lp.y), Vector3(0.0, float(idx) * 1.4, 0.0), Vector3.ONE, false)
			animated_props.append({ "type": "bob", "node": pad, "base_y": -1.49, "amp": 0.035, "speed": 2.1, "phase": float(idx) })
	elif chasm_type == "lava":
		var bubble_mat := _toon(COL_LAVA_BRIGHT, { "emission": Color(1.0, 0.62, 0.05), "emission_strength": 0.95 })
		var crust_mat := _toon(Color(0.22, 0.14, 0.20))
		for i in range(16):
			var x := -14.0 + float(i) * 1.85
			var z := sin(float(i) * 1.7) * 0.68
			var is_bubble := (i % 2 == 0)
			var mesh: Mesh = _sphere(0.20, 8, 7) if is_bubble else _box(0.75, 0.07, 0.42)
			var mat: Material = bubble_mat if is_bubble else crust_mat
			var scl := Vector3(1.0, 0.65, 1.0) if is_bubble else Vector3.ONE
			var m := _add_mesh(root, mesh, mat, Vector3(x, -1.50, z), Vector3(0.0, float(i) * 0.4, 0.0), scl, false)
			animated_props.append({
				"type": "lava_bubble" if is_bubble else "lava_drift",
				"node": m,
				"base_x": x,
				"base_y": -1.50,
				"phase": float(i) * 0.9,
			})
	else:
		# Canyon golden mist puffs drifting through ravines
		var mist_mat := _make_fx_mat(Color(1.0, 0.90, 0.72, 0.30), true, true, false)
		var gx_list := [-4.5, 4.5]
		for g_idx in range(gx_list.size()):
			var gx: float = gx_list[g_idx]
			for i in range(7):
				var z := -7.8 + float(i) * 2.5
				var px := gx + (-0.35 if i % 2 == 0 else 0.35)
				var puff := _add_mesh(
					root,
					_sphere(0.65 + float(i % 2) * 0.22, 10, 7),
					mist_mat,
					Vector3(px, -1.36, z),
					Vector3.ZERO,
					Vector3(1.3, 0.32, 1.5),
					false
				)
				animated_props.append({
					"type": "canyon_mist",
					"node": puff,
					"min_z": -9.2,
					"max_z": 9.2,
					"speed": 0.55 + float(g_idx) * 0.15,
					"phase": float(i) * 1.1 + float(g_idx),
				})

	return water_mi


# ==============================================================================
# 2. RAISED BEVELED 3D ISLANDS + PERIMETER BIOME SCENERY
# ==============================================================================
static func _build_islands(root: Node3D, stage: Dictionary, animated_props: Array) -> void:
	var chasm_type := str(_get_any(stage, ["chasm_type", "chasmType"], "water"))
	var islands: Array = stage.get("islands", [])

	for idx in range(islands.size()):
		var bounds := _rect_bounds(islands[idx])
		var x1: float = bounds[0]
		var z1: float = bounds[1]
		var x2: float = bounds[2]
		var z2: float = bounds[3]
		var w := x2 - x1
		var d := z2 - z1
		var cx := (x1 + x2) * 0.5
		var cz := (z1 + z2) * 0.5

		var ig := Node3D.new()
		ig.position = Vector3(cx, 0.0, cz)
		root.add_child(ig)

		# Select procedural world-space shader pattern + biome cliff colors
		var top_mat: Material
		var trim_col := COL_GRASS_DARK
		var cliff_top_col := COL_DIRT_EDGE
		var cliff_deep_col := COL_WOOD_DARK
		var corner_col := COL_STONE_LIGHT

		if chasm_type == "lava":
			if cz < 0.0:
				# Stage 2 North Frost Island (pattern_mode = 2: ice flags)
				top_mat = _toon(COL_ICE_LIGHT, {
					"secondary": COL_ICE_MID,
					"pattern_mode": 2,
					"pattern_scale": 0.50,
					"rim_color": Color(0.85, 0.98, 1.0),
					"rim_strength": 0.42,
				})
				trim_col = COL_ICE_MID
				cliff_top_col = COL_STONE_MID
				cliff_deep_col = COL_STONE_DARK
				corner_col = COL_ICE_MID
			else:
				# Stage 2 South Lava Tavern Island (pattern_mode = 3: honey-oak tavern planks)
				top_mat = _toon(Color(0.80, 0.54, 0.31), {
					"secondary": Color(0.67, 0.42, 0.22),
					"pattern_mode": 3,
					"pattern_scale": 0.52,
				})
				trim_col = COL_WOOD_DARK
				cliff_top_col = Color(0.29, 0.21, 0.31)
				cliff_deep_col = Color(0.17, 0.12, 0.19)
				corner_col = Color(0.42, 0.35, 0.43)
		elif chasm_type == "canyon":
			# Stage 3 Red-Rock Canyon Mesa (pattern_mode = 4: terracotta sandstone)
			top_mat = _toon(COL_CANYON_LIGHT, {
				"secondary": Color(0.81, 0.45, 0.25),
				"pattern_mode": 4,
				"pattern_scale": 0.50,
			})
			trim_col = COL_CANYON_MID
			cliff_top_col = COL_CANYON_MID
			cliff_deep_col = COL_CANYON_DARK
			corner_col = Color(0.92, 0.82, 0.69)
		else:
			# Stage 1 Lush Nintendo Meadow (pattern_mode = 1: checkered grass + clover)
			top_mat = _toon(COL_GRASS_LIGHT, {
				"secondary": COL_GRASS_MID,
				"pattern_mode": 1,
				"pattern_scale": 0.48,
			})

		# 1) Island top slab: BoxMesh(w, 0.30, d) centered at y = -0.15 (top flush at y = 0.0!)
		_add_mesh(ig, _box(w, 0.30, d), top_mat, Vector3(0.0, -0.15, 0.0))

		# 2) Beveled trim rim directly underneath (y: -0.44 to -0.30)
		_add_mesh(ig, _box(w + 0.16, 0.14, d + 0.16), _toon(trim_col), Vector3(0.0, -0.37, 0.0))

		# 3) Stepped toybox cliff body down to y = -2.07
		_add_mesh(ig, _box(w - 0.16, 0.56, d - 0.16), _toon(cliff_top_col), Vector3(0.0, -0.72, 0.0))
		_add_mesh(ig, _box(w - 0.52, 1.10, d - 0.52), _toon(cliff_deep_col), Vector3(0.0, -1.52, 0.0))

		# 4) Cute rounded corner cliff stones (recessed cleanly below y=0.0!)
		var corner_mat := _toon(corner_col)
		var corner_offsets := [
			Vector2(-w * 0.5 + 0.10, -d * 0.5 + 0.10),
			Vector2(w * 0.5 - 0.10, -d * 0.5 + 0.10),
			Vector2(-w * 0.5 + 0.10, d * 0.5 - 0.10),
			Vector2(w * 0.5 - 0.10, d * 0.5 - 0.10),
		]
		for co in corner_offsets:
			_add_mesh(ig, _cyl(0.28, 0.34, 0.26, 8), corner_mat, Vector3(co.x, -0.17, co.y), Vector3.ZERO, Vector3.ONE, false)

		# Stage 2 Island Specials: North ice crystals / South magma cliff cracks & lanterns
		if chasm_type == "lava":
			if cz < 0.0:
				var crys_spots := [
					Vector2(-w * 0.5 - 0.26, -d * 0.5 + 0.22),
					Vector2(w * 0.5 + 0.26, -d * 0.5 + 0.22),
					Vector2(-w * 0.5 - 0.26, d * 0.5 - 0.22),
					Vector2(w * 0.5 + 0.26, d * 0.5 - 0.22),
				]
				for ci in range(crys_spots.size()):
					var cs: Vector2 = crys_spots[ci]
					var crys := _create_ice_crystal_cluster(0.75 + float(ci % 2) * 0.18, animated_props, float(ci) * 1.1)
					crys.position = Vector3(cs.x, -0.34, cs.y)
					ig.add_child(crys)
			else:
				var vein_mat := _toon(COL_LAVA_BRIGHT, { "emission": Color(1.0, 0.42, 0.0), "emission_strength": 0.95 })
				var vx := -w * 0.5 + 2.0
				while vx <= w * 0.5 - 2.0:
					_add_mesh(ig, _box(1.15, 0.14, 0.08), vein_mat, Vector3(vx, -0.78, -d * 0.5 + 0.04), Vector3(0.0, 0.0, 0.14), Vector3.ONE, false)
					_add_mesh(ig, _box(1.05, 0.14, 0.08), vein_mat, Vector3(vx + 0.8, -0.82, d * 0.5 - 0.04), Vector3(0.0, 0.0, -0.14), Vector3.ONE, false)
					vx += 3.8
				var lamp_spots := [Vector2(-w * 0.5 - 0.30, d * 0.5 - 0.30), Vector2(w * 0.5 + 0.30, d * 0.5 - 0.30)]
				for ls in lamp_spots:
					var lamp := _create_tavern_lantern_post(0.88)
					lamp.position = Vector3(ls.x, -0.26, ls.y)
					if ls.x > 0.0:
						lamp.rotation.y = PI
					ig.add_child(lamp)

		# Stage 3 Center Command Mesa: Royal Castle Battlements + Waving Red Banners!
		if chasm_type == "canyon" and idx == 1:
			var wall_mat := _toon(Color(0.86, 0.80, 0.71))
			var cap_mat := _toon(COL_CANYON_DARK)
			for bx in [-2.2, 2.2]:
				for bz in [-d * 0.5 - 0.14, d * 0.5 + 0.14]:
					_add_mesh(ig, _box(1.15, 0.42, 0.26), wall_mat, Vector3(bx, 0.21, bz))
					_add_mesh(ig, _box(0.32, 0.22, 0.28), cap_mat, Vector3(bx - 0.34, 0.53, bz))
					_add_mesh(ig, _box(0.32, 0.22, 0.28), cap_mat, Vector3(bx + 0.34, 0.53, bz))
			var banner_spots := [
				Vector2(-w * 0.5 - 0.14, -d * 0.5 - 0.14),
				Vector2(w * 0.5 + 0.14, -d * 0.5 - 0.14),
				Vector2(-w * 0.5 - 0.14, d * 0.5 + 0.14),
				Vector2(w * 0.5 + 0.14, d * 0.5 + 0.14),
			]
			for bi in range(banner_spots.size()):
				var bs: Vector2 = banner_spots[bi]
				var banner := _create_royal_banner(animated_props, float(bi) * 1.4)
				banner.position = Vector3(bs.x, -0.10, bs.y)
				ig.add_child(banner)

	# Outer Perimeter Scenery (strictly outside walkable play rectangles: |z| >= 8.9)
	var prop_root := Node3D.new()
	prop_root.name = "OuterScenery"
	root.add_child(prop_root)

	if chasm_type == "water":
		var islet_mat := _toon(COL_GRASS_MID)
		var edge_spots := [
			[-15.2, -9.0, "tree"], [-11.0, -9.2, "shrub"], [-5.2, -9.1, "tree"],
			[5.0, -9.1, "tree"], [11.2, -9.2, "shrub"], [15.4, -8.9, "tree"],
			[-15.2, 9.0, "tree"], [-10.8, 9.2, "shrub"], [-4.8, 9.1, "tree"],
			[5.2, 9.1, "tree"], [11.0, 9.2, "shrub"], [15.4, 8.9, "tree"],
		]
		for i in range(edge_spots.size()):
			var sp: Array = edge_spots[i]
			var px := float(sp[0])
			var pz := float(sp[1])
			_add_mesh(prop_root, _cyl(0.95, 1.15, 1.55, 10), islet_mat, Vector3(px, -0.82, pz))
			var obj := _create_toy_pine_tree(0.86 + float(i % 3) * 0.12) if str(sp[2]) == "tree" else _create_shrub(0.96, true)
			obj.position = Vector3(px, -0.05, pz)
			prop_root.add_child(obj)
	elif chasm_type == "lava":
		var ice_islet_mat := _toon(COL_ICE_MID)
		var basalt_mat := _toon(Color(0.23, 0.16, 0.25))
		var xs := [-14.8, -8.2, -1.4, 5.4, 12.2, 15.6]
		for i in range(xs.size()):
			var px: float = xs[i]
			_add_mesh(prop_root, _cyl(0.90, 1.10, 1.50, 8), ice_islet_mat, Vector3(px, -0.84, -9.2))
			var crys := _create_ice_crystal_cluster(0.88 + float(i % 2) * 0.24, animated_props, float(i) * 0.9)
			crys.position = Vector3(px, -0.10, -9.2)
			prop_root.add_child(crys)

			_add_mesh(prop_root, _cyl(0.90, 1.10, 1.50, 8), basalt_mat, Vector3(px, -0.84, 9.2))
			var lamp := _create_tavern_lantern_post(0.86)
			lamp.position = Vector3(px, -0.10, 9.2)
			prop_root.add_child(lamp)
	else:
		var mesa_mat := _toon(COL_CANYON_MID)
		var xs := [-15.0, -9.2, -2.5, 4.2, 10.8, 15.6]
		for i in range(xs.size()):
			var px: float = xs[i]
			for s_idx in range(2):
				var pz := -9.2 if s_idx == 0 else 9.2
				_add_mesh(prop_root, _cyl(1.0, 1.25, 1.50, 7), mesa_mat, Vector3(px, -0.84, pz))
				if (i + s_idx) % 2 == 0:
					var cac := _create_cactus(0.88 + float(i % 2) * 0.20)
					cac.position = Vector3(px, -0.10, pz)
					prop_root.add_child(cac)
				else:
					var pillar := _create_red_rock_pillar(0.82 + float(i % 2) * 0.18, float(i) * 0.7)
					pillar.position = Vector3(px, -0.10, pz)
					prop_root.add_child(pillar)


# ==============================================================================
# 3. VIADUCT & PAVED COBBLESTONE ROADS (pattern_mode = 5) + SPAWN ARCHWAYS
# ==============================================================================
static func _build_roads(root: Node3D, stage: Dictionary) -> void:
	var chasm_type := str(_get_any(stage, ["chasm_type", "chasmType"], "water"))
	var road_width := 1.90
	var road_h := 0.24

	var road_col := COL_DIRT_ROAD
	var road_sec := COL_DIRT_ROAD_ALT
	var curb_col := COL_DIRT_EDGE
	var corner_col := Color(0.76, 0.56, 0.35)
	var pillar_col := COL_STONE_DARK

	if chasm_type == "lava":
		road_col = Color(0.50, 0.52, 0.62)
		road_sec = Color(0.41, 0.43, 0.53)
		curb_col = Color(0.32, 0.30, 0.39)
		corner_col = Color(0.38, 0.40, 0.50)
	elif chasm_type == "canyon":
		road_col = Color(0.92, 0.77, 0.55)
		road_sec = Color(0.83, 0.65, 0.42)
		curb_col = COL_CANYON_DARK
		corner_col = Color(0.80, 0.62, 0.39)
		pillar_col = COL_CANYON_DARK

	var road_mat := _toon(road_col, {
		"secondary": road_sec,
		"pattern_mode": 5,
		"pattern_scale": 0.55,
	})
	var curb_mat := _toon(curb_col)
	var corner_mat := _toon(corner_col)
	var pillar_mat := _toon(pillar_col)

	var road_root := Node3D.new()
	road_root.name = "ViaductRoads"
	root.add_child(road_root)

	var islands: Array = stage.get("islands", [])
	var bridges: Array = stage.get("bridges", [])
	var path_top: Array = _get_any(stage, ["path_top", "pathTop"], [])
	var path_bot: Array = _get_any(stage, ["path_bot", "pathBot"], [])

	for path in [path_top, path_bot]:
		if not (path is Array) or path.size() < 2:
			continue
		for i in range(path.size() - 1):
			var a := _pt_xz(path[i])
			var b := _pt_xz(path[i + 1])
			var dx := b.x - a.x
			var dz := b.y - a.y
			var seg_len := Vector2(dx, dz).length()
			if seg_len < 0.05:
				continue

			var mx := (a.x + b.x) * 0.5
			var mz := (a.y + b.y) * 0.5
			var mid := Vector2(mx, mz)

			# Do not build permanent solid road spans inside dynamic breakable bridges!
			if _point_in_any_rect(mid, bridges, 0.05):
				continue

			var on_island := _point_in_any_rect(mid, islands, -0.05)
			var angle := -atan2(dz, dx)

			var seg := Node3D.new()
			seg.position = Vector3(mx, 0.0, mz)
			seg.rotation.y = angle
			road_root.add_child(seg)

			if on_island:
				# Thin flush cobblestone paving strip cleanly ABOVE island top y=0.0 and BELOW road pads y=0.02!
				_add_mesh(seg, _box(seg_len, 0.012, road_width * 0.88), road_mat, Vector3(0.0, 0.008, 0.0), Vector3.ZERO, Vector3.ONE, false)
			else:
				# Full Viaduct Road Slab: BoxMesh(len, 0.24, 1.9) centered at y = -0.16 (top at y = -0.04!)
				_add_mesh(seg, _box(seg_len, road_h, road_width), road_mat, Vector3(0.0, -0.16, 0.0))
				# Side curbs placed cleanly outside the 1.9m slab edges
				_add_mesh(seg, _box(seg_len, 0.14, 0.16), curb_mat, Vector3(0.0, -0.02, -road_width * 0.5 - 0.08), Vector3.ZERO, Vector3.ONE, false)
				_add_mesh(seg, _box(seg_len, 0.14, 0.16), curb_mat, Vector3(0.0, -0.02, road_width * 0.5 + 0.08), Vector3.ZERO, Vector3.ONE, false)
				# Stone support viaduct piers down to chasm bed
				var piers := maxi(1, int(floor(seg_len / 4.2)))
				for p in range(piers):
					var px := -seg_len * 0.5 + ((float(p) + 0.5) / float(piers)) * seg_len
					_add_mesh(seg, _cyl(0.28, 0.36, 1.85, 8), pillar_mat, Vector3(px, -1.20, 0.0), Vector3.ZERO, Vector3.ONE, false)

		# Corner joint cylinders (slightly below segment top so ZERO Z-fighting!)
		for pt in path:
			var pv := _pt_xz(pt)
			if _point_in_any_rect(pv, bridges, 0.0):
				continue
			if _point_in_any_rect(pv, islands, -0.05):
				# On-island recessed cobble joint (top at +0.011, cleanly below paving top +0.014!)
				_add_mesh(road_root, _cyl(road_width * 0.44, road_width * 0.46, 0.010, 14), corner_mat, Vector3(pv.x, 0.006, pv.y), Vector3.ZERO, Vector3.ONE, false)
			else:
				# Viaduct corner cylinder centered at y = -0.175 (height 0.23 -> top at -0.06, below -0.04!)
				_add_mesh(road_root, _cyl(road_width * 0.5 + 0.05, road_width * 0.5 + 0.10, 0.23, 14), corner_mat, Vector3(pv.x, -0.175, pv.y), Vector3.ZERO, Vector3.ONE, false)

	# West Enemy Spawn Archways framing each lane entrance
	var post_mat := _toon(COL_STONE_DARK)
	var arch_mat := _toon(COL_CRIMSON)
	var trim_gold := _toon(COL_GOLD)
	for path in [path_top, path_bot]:
		if not (path is Array) or path.is_empty():
			continue
		var start_pt := _pt_xz(path[0])
		var gate_x := -15.9 if start_pt.x < -15.5 else (start_pt.x - 0.35)
		var gate := Node3D.new()
		gate.position = Vector3(gate_x, 0.0, start_pt.y)
		_add_mesh(gate, _box(0.38, 1.65, 0.38), post_mat, Vector3(0.0, 0.72, -1.08))
		_add_mesh(gate, _box(0.38, 1.65, 0.38), post_mat, Vector3(0.0, 0.72, 1.08))
		_add_mesh(gate, _box(0.46, 0.34, 2.62), arch_mat, Vector3(0.0, 1.60, 0.0))
		_add_mesh(gate, _box(0.50, 0.08, 2.48), trim_gold, Vector3(0.0, 1.79, 0.0), Vector3.ZERO, Vector3.ONE, false)
		road_root.add_child(gate)


# ==============================================================================
# 4. OCTAGONAL TURRET PADS & GREEN DASHED ROAD-BLOCK PADS
# ==============================================================================
static func _build_pads(root: Node3D, stage: Dictionary, animated_props: Array) -> void:
	var stone_base_mat := _toon(COL_STONE_LIGHT)
	var stone_rim_mat := _toon(COL_STONE_MID)

	# 1) Octagonal Turret Pads: pedestal top at y = 0.11, glowing gold ring at y = 0.14
	var turret_pads: Array = _get_any(stage, ["turret_pads", "turretPads"], [])
	for idx in range(turret_pads.size()):
		var pv := _pt_xz(turret_pads[idx])
		var g := Node3D.new()
		g.position = Vector3(pv.x, 0.0, pv.y)
		root.add_child(g)

		_add_mesh(g, _cyl(0.76, 0.84, 0.08, 8), stone_rim_mat, Vector3(0.0, 0.04, 0.0), Vector3(0.0, PI / 8.0, 0.0), Vector3.ONE, false)
		_add_mesh(g, _cyl(0.62, 0.66, 0.11, 8), stone_base_mat, Vector3(0.0, 0.055, 0.0), Vector3(0.0, PI / 8.0, 0.0), Vector3.ONE, false)

		var ring_info := _make_ground_ring(g, 0.56, 0.70, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.88), 0.14)
		var dot_mat := _make_fx_mat(Color(COL_CYAN.r, COL_CYAN.g, COL_CYAN.b, 0.85), true, true, false)
		_add_mesh(g, _cyl(0.15, 0.15, 0.012, 16), dot_mat, Vector3(0.0, 0.145, 0.0), Vector3.ZERO, Vector3.ONE, false)

		animated_props.append({
			"type": "pad_pulse",
			"node": ring_info["node"],
			"mat": ring_info["mat"],
			"base_alpha": 0.82,
			"phase": float(idx) * 0.65,
		})

	# 2) Green Road-Block Pads: translucent marker cleanly at y = 0.02, ring at y = 0.045
	var dash_mat := _make_fx_mat(Color(0.32, 0.90, 0.55, 0.86), true, true, false)
	var fill_mat := _make_fx_mat(Color(0.18, 0.77, 0.71, 0.28), true, true, false)
	var fill_plane := PlaneMesh.new()
	fill_plane.size = Vector2(1.36, 1.36)

	var road_pads: Array = _get_any(stage, ["road_pads", "roadPads"], [])
	for idx in range(road_pads.size()):
		var pv := _pt_xz(road_pads[idx])
		var g := Node3D.new()
		g.position = Vector3(pv.x, 0.0, pv.y)
		root.add_child(g)

		_add_mesh(g, fill_plane, fill_mat, Vector3(0.0, 0.02, 0.0), Vector3.ZERO, Vector3.ONE, false)

		var half := 0.72
		for offset in [-0.32, 0.32]:
			_add_mesh(g, _box(0.42, 0.02, 0.09), dash_mat, Vector3(offset, 0.03, -half), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.42, 0.02, 0.09), dash_mat, Vector3(offset, 0.03, half), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.09, 0.02, 0.42), dash_mat, Vector3(-half, 0.03, offset), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(g, _box(0.09, 0.02, 0.42), dash_mat, Vector3(half, 0.03, offset), Vector3.ZERO, Vector3.ONE, false)

		var ring_info := _make_ground_ring(g, 0.20, 0.31, Color(0.50, 0.93, 0.60, 0.84), 0.045)
		animated_props.append({
			"type": "pad_pulse",
			"node": ring_info["node"],
			"mat": ring_info["mat"],
			"base_alpha": 0.78,
			"phase": float(idx) * 0.9 + 1.2,
		})


# ==============================================================================
# 5. DYNAMIC 3D WOODEN PLANK BRIDGES (planks centered at y = 0.06, height 0.10)
# ==============================================================================
static func _build_bridges(root: Node3D, stage: Dictionary) -> Dictionary:
	var bridge_nodes: Dictionary = {}
	var beam_mat := _toon(COL_WOOD_DARK)
	var plank_a := _toon(COL_WOOD_LIGHT)
	var plank_b := _toon(COL_WOOD_MID)
	var post_mat := _toon(Color(0.44, 0.25, 0.12))
	var rope_mat := _toon(Color(0.91, 0.85, 0.65))
	var iron_mat := _toon(COL_STONE_DARK)
	var warn_mat := _toon(COL_CRIMSON, { "emission": COL_CRIMSON, "emission_strength": 0.48 })

	var bridges: Array = stage.get("bridges", [])
	for b in bridges:
		if not (b is Dictionary):
			continue
		var bounds := _rect_bounds(b)
		var x1: float = bounds[0]
		var z1: float = bounds[1]
		var x2: float = bounds[2]
		var z2: float = bounds[3]
		var cx := (x1 + x2) * 0.5
		var cz := (z1 + z2) * 0.5
		var dir_str := str(_get_any(b, ["dir", "orientation"], "h"))
		var is_v := (dir_str == "v")
		var span_len := (z2 - z1) if is_v else (x2 - x1)
		var width := (x2 - x1) if is_v else (z2 - z1)

		var group := Node3D.new()
		group.position = Vector3(cx, 0.0, cz)
		if is_v:
			group.rotation.y = PI * 0.5
		root.add_child(group)

		# --- INTACT BRIDGE GROUP ---
		var intact_group := Node3D.new()
		group.add_child(intact_group)

		# Twin under-beams (y: -0.22 to -0.06)
		_add_mesh(intact_group, _box(span_len, 0.16, 0.22), beam_mat, Vector3(0.0, -0.14, -width * 0.34))
		_add_mesh(intact_group, _box(span_len, 0.16, 0.22), beam_mat, Vector3(0.0, -0.14, width * 0.34))

		# Individual wooden planks centered at y = 0.06 (height 0.10 -> bottom at +0.01, ZERO Z-fighting!)
		var plank_step := 0.44
		var count := maxi(4, int(floor((span_len - 0.12) / plank_step)))
		for i in range(count):
			var px := -span_len * 0.5 + ((float(i) + 0.5) / float(count)) * span_len
			var pmat := plank_a if (i % 2 == 0) else plank_b
			_add_mesh(intact_group, _box(plank_step * 0.86, 0.10, width - 0.08), pmat, Vector3(px, 0.06, 0.0))
			_add_mesh(intact_group, _box(0.07, 0.03, 0.07), iron_mat, Vector3(px, 0.125, -width * 0.38), Vector3.ZERO, Vector3.ONE, false)
			_add_mesh(intact_group, _box(0.07, 0.03, 0.07), iron_mat, Vector3(px, 0.125, width * 0.38), Vector3.ZERO, Vector3.ONE, false)

		# Cute side railing posts & ropes
		var post_count := maxi(3, int(round(span_len / 1.4)) + 1)
		for rz in [-width * 0.5 + 0.06, width * 0.5 - 0.06]:
			for p in range(post_count):
				var px := -span_len * 0.5 + 0.18 + (float(p) / float(post_count - 1)) * (span_len - 0.36)
				_add_mesh(intact_group, _box(0.14, 0.56, 0.14), post_mat, Vector3(px, 0.28, rz))
				_add_mesh(intact_group, _box(0.18, 0.07, 0.18), plank_a, Vector3(px, 0.59, rz))
			_add_mesh(intact_group, _cyl(0.04, 0.04, span_len - 0.30, 6), rope_mat, Vector3(0.0, 0.45, rz), Vector3(0.0, 0.0, PI * 0.5))

		# --- BROKEN BRIDGE GROUP ---
		var broken_group := Node3D.new()
		broken_group.visible = false
		group.add_child(broken_group)

		for dir_v in [-1.0, 1.0]:
			var dir: float = float(dir_v)
			var end_x: float = dir * (span_len * 0.5 - 0.36)
			_add_mesh(broken_group, _box(0.75, 0.10, width * 0.42), plank_a, Vector3(end_x, -0.02, -width * 0.24), Vector3(0.06, 0.15 * dir, -0.22 * dir))
			_add_mesh(broken_group, _box(0.68, 0.10, width * 0.38), plank_b, Vector3(end_x - dir * 0.08, -0.07, width * 0.24), Vector3(-0.08, -0.18 * dir, -0.28 * dir))
			_add_mesh(broken_group, _box(0.14, 0.48, 0.14), post_mat, Vector3(dir * (span_len * 0.5 - 0.18), 0.20, -width * 0.5 + 0.06), Vector3(0.0, 0.0, -0.35 * dir))
			_add_mesh(broken_group, _box(0.14, 0.48, 0.14), post_mat, Vector3(dir * (span_len * 0.5 - 0.18), 0.20, width * 0.5 - 0.06), Vector3(0.0, 0.0, -0.25 * dir))

		var warn_group := Node3D.new()
		warn_group.position = Vector3(0.0, 0.24, 0.0)
		_add_mesh(warn_group, _box(0.88, 0.11, 0.17), warn_mat, Vector3.ZERO, Vector3(0.0, PI * 0.25, 0.0), Vector3.ONE, false)
		_add_mesh(warn_group, _box(0.88, 0.11, 0.17), warn_mat, Vector3.ZERO, Vector3(0.0, -PI * 0.25, 0.0), Vector3.ONE, false)
		broken_group.add_child(warn_group)

		var tag := _make_label("🔧 断桥! 按交互抢修", 1.45, Color(1.0, 0.55, 0.62), 42)
		broken_group.add_child(tag)

		var bid := str(b.get("id", "bridge"))
		bridge_nodes[bid] = {
			"id": bid,
			"root": group,
			"intact_group": intact_group,
			"broken_group": broken_group,
			"warn_group": warn_group,
			"tag": tag,
			"data": b,
		}

	return bridge_nodes


# ==============================================================================
# 6. RICH 3D INTERACTIVE STATIONS
# ==============================================================================
static func _build_crate_dispenser(st: Dictionary, gives: String) -> Node3D:
	var g := Node3D.new()
	var pv := _pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var wood_light := _toon(COL_WOOD_LIGHT)
	var wood_dark := _toon(COL_WOOD_DARK)
	var trim_col := Color(0.48, 0.30, 0.89) if gives == "raw_berry" else COL_CRIMSON
	var trim_mat := _toon(trim_col)

	_add_mesh(g, _box(1.18, 0.72, 1.18), wood_light, Vector3(0.0, 0.36, 0.0))
	for ox in [-0.55, 0.55]:
		for oz in [-0.55, 0.55]:
			_add_mesh(g, _box(0.16, 0.84, 0.16), wood_dark, Vector3(ox, 0.42, oz))
	_add_mesh(g, _box(1.24, 0.16, 1.24), trim_mat, Vector3(0.0, 0.64, 0.0))

	# Pile of 3D fruit items nestled on top of the crate
	var offsets := [
		[Vector3(-0.24, 0.72, -0.18), 0.3],
		[Vector3(0.24, 0.72, -0.16), -0.4],
		[Vector3(0.0, 0.76, 0.18), 0.8],
		[Vector3(-0.18, 0.84, 0.04), 1.4],
		[Vector3(0.20, 0.82, 0.12), -1.1],
	]
	for entry in offsets:
		var item := _create_item_mesh(gives)
		item.position = entry[0]
		item.rotation.y = float(entry[1])
		item.scale = Vector3.ONE * 0.86
		g.add_child(item)

	var default_lbl := "蓝莓箱" if gives == "raw_berry" else "辣椒箱"
	var lbl_col := Color(0.86, 0.74, 1.0) if gives == "raw_berry" else Color(1.0, 0.76, 0.72)
	g.add_child(_make_label(str(st.get("label", default_lbl)), 1.85, lbl_col))
	return g


static func _build_water_well(st: Dictionary, animated_props: Array) -> Node3D:
	var g := Node3D.new()
	var pv := _pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var stone_mat := _toon(COL_STONE_LIGHT)
	var stone_dark := _toon(COL_STONE_MID)
	var wood_mat := _toon(COL_WOOD_DARK)
	var roof_mat := _toon(Color(0.16, 0.62, 0.56))
	var water_mat := _toon(COL_CYAN, { "emission": COL_CYAN, "emission_strength": 0.40 })
	var ice_mat := _toon(COL_ICE_LIGHT)

	# Cobblestone well base + torus coping rim
	_add_mesh(g, _cyl(0.68, 0.76, 0.68, 12), stone_mat, Vector3(0.0, 0.34, 0.0))
	_add_mesh(g, _torus(0.56, 0.76, 16, 8), stone_dark, Vector3(0.0, 0.68, 0.0))
	# Sparkling blue water & floating ice cubes
	_add_mesh(g, _cyl(0.57, 0.57, 0.06, 12), water_mat, Vector3(0.0, 0.62, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(g, _box(0.18, 0.14, 0.18), ice_mat, Vector3(-0.16, 0.68, 0.12), Vector3(0.2, 0.6, 0.1), Vector3.ONE, false)
	_add_mesh(g, _box(0.14, 0.12, 0.14), ice_mat, Vector3(0.20, 0.68, -0.10), Vector3(-0.2, 0.3, 0.2), Vector3.ONE, false)

	# Wooden posts, winch bar & pitched roof
	_add_mesh(g, _cyl(0.07, 0.08, 1.38, 8), wood_mat, Vector3(-0.60, 1.25, 0.0))
	_add_mesh(g, _cyl(0.07, 0.08, 1.38, 8), wood_mat, Vector3(0.60, 1.25, 0.0))
	_add_mesh(g, _cyl(0.055, 0.055, 1.30, 8), wood_mat, Vector3(0.0, 1.48, 0.0), Vector3(0.0, 0.0, PI * 0.5))
	_add_mesh(g, _box(1.56, 0.12, 0.74), roof_mat, Vector3(0.0, 2.02, -0.28), Vector3(0.48, 0.0, 0.0))
	_add_mesh(g, _box(1.56, 0.12, 0.74), roof_mat, Vector3(0.0, 2.02, 0.28), Vector3(-0.48, 0.0, 0.0))

	# Hanging mini ice bucket
	var bucket := _create_item_mesh("ice_water")
	bucket.position = Vector3(0.0, 0.92, 0.0)
	bucket.scale = Vector3.ONE * 0.75
	g.add_child(bucket)
	animated_props.append({ "type": "bob", "node": bucket, "base_y": 0.92, "amp": 0.06, "speed": 2.2, "phase": 0.4 })

	g.add_child(_make_label(str(st.get("label", "冰水井")), 2.68, Color(0.66, 0.95, 1.0)))
	return g


static func _build_wok_station(st: Dictionary) -> Dictionary:
	var g := Node3D.new()
	var pv := _pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var brick_mat := _toon(Color(0.78, 0.33, 0.24))
	var counter_mat := _toon(COL_STONE_LIGHT)
	var iron_mat := _toon(Color(0.17, 0.18, 0.26))
	var iron_double := _make_fx_mat(Color(0.15, 0.16, 0.24), false, true, true)
	var wood_mat := _toon(COL_WOOD_LIGHT)

	# Brick hearth stove body + stone counter top + firebox recess
	_add_mesh(g, _box(1.26, 0.76, 1.18), brick_mat, Vector3(0.0, 0.38, 0.0))
	_add_mesh(g, _box(1.36, 0.12, 1.28), counter_mat, Vector3(0.0, 0.80, 0.0))
	_add_mesh(g, _box(0.66, 0.38, 0.10), iron_mat, Vector3(0.0, 0.34, 0.56), Vector3.ZERO, Vector3.ONE, false)

	# Cast-iron Wok bowl (hemisphere flipped downward) + rim + wooden handles
	var bowl_mesh := SphereMesh.new()
	bowl_mesh.radius = 0.56
	bowl_mesh.height = 0.56
	bowl_mesh.radial_segments = 16
	bowl_mesh.rings = 8
	bowl_mesh.is_hemisphere = true
	_add_mesh(g, bowl_mesh, iron_double, Vector3(0.0, 1.16, 0.0), Vector3(PI, 0.0, 0.0))
	_add_mesh(g, _torus(0.51, 0.58, 18, 6), iron_mat, Vector3(0.0, 1.16, 0.0))
	_add_mesh(g, _cyl(0.055, 0.055, 0.36, 8), wood_mat, Vector3(-0.66, 1.16, 0.0), Vector3(0.0, 0.0, PI * 0.5 - 0.25))
	_add_mesh(g, _cyl(0.055, 0.055, 0.36, 8), wood_mat, Vector3(0.66, 1.16, 0.0), Vector3(0.0, 0.0, PI * 0.5 + 0.25))

	# Flickering burner flame mesh
	var flame_mesh := Node3D.new()
	var flame_outer := _toon(Color(1.0, 0.42, 0.0), { "emission": Color(1.0, 0.33, 0.0), "emission_strength": 0.90 })
	var flame_inner := _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 1.05 })
	_add_mesh(flame_mesh, _cone(0.28, 0.40, 7), flame_outer, Vector3(0.0, 0.90, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(flame_mesh, _cone(0.16, 0.28, 6), flame_inner, Vector3(0.0, 0.90, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(flame_mesh, _sphere(0.17, 8, 7), flame_inner, Vector3(0.0, 0.32, 0.58), Vector3.ZERO, Vector3(1.2, 0.8, 0.5), false)
	g.add_child(flame_mesh)

	# Content anchor inside the wok bowl
	var content_anchor := Node3D.new()
	content_anchor.position = Vector3(0.0, 0.88, 0.0)
	g.add_child(content_anchor)

	# Progress ring around wok base
	var ring_info := _make_ground_ring(g, 0.76, 0.94, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.90), 0.08)
	var progress_ring: MeshInstance3D = ring_info["node"]
	progress_ring.visible = false

	# Fire hazard mesh (big flames when wok catches fire!)
	var fire_mesh := Node3D.new()
	fire_mesh.position = Vector3(0.0, 1.05, 0.0)
	var big_fire := _toon(Color(1.0, 0.23, 0.12), { "emission": Color(1.0, 0.16, 0.0), "emission_strength": 1.05 })
	var hot_core := _toon(Color(1.0, 0.88, 0.40), { "emission": Color(1.0, 0.80, 0.0), "emission_strength": 1.15 })
	_add_mesh(fire_mesh, _cone(0.48, 1.15, 7), big_fire, Vector3(0.0, 0.45, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(fire_mesh, _cone(0.32, 0.85, 7), hot_core, Vector3(0.16, 0.35, 0.14), Vector3(0.12, 0.0, -0.18), Vector3.ONE, false)
	_add_mesh(fire_mesh, _cone(0.30, 0.78, 7), big_fire, Vector3(-0.18, 0.32, -0.10), Vector3(-0.10, 0.0, 0.22), Vector3.ONE, false)
	fire_mesh.visible = false
	g.add_child(fire_mesh)

	# Ice freeze hazard mesh (frost cube encasing wok!)
	var ice_mesh := Node3D.new()
	var frost_mat := _make_fx_mat(Color(0.56, 0.88, 0.94, 0.70), false, false, false, 0.45)
	_add_mesh(ice_mesh, _box(1.48, 1.38, 1.40), frost_mat, Vector3(0.0, 0.72, 0.0), Vector3(0.0, 0.08, 0.0), Vector3.ONE, false)
	_add_mesh(ice_mesh, _cone(0.30, 0.65, 5), frost_mat, Vector3(0.48, 1.55, 0.32), Vector3(0.2, 0.4, -0.2), Vector3.ONE, false)
	_add_mesh(ice_mesh, _cone(0.24, 0.55, 5), frost_mat, Vector3(-0.45, 1.48, -0.28), Vector3(-0.2, 0.2, 0.2), Vector3.ONE, false)
	ice_mesh.visible = false
	g.add_child(ice_mesh)

	var base_label := str(st.get("label", "爆炒灶"))
	var tag := _make_label(base_label, 2.30, Color(1.0, 0.95, 0.84))
	g.add_child(tag)

	return {
		"id": str(st.get("id", "wok")),
		"root": g,
		"flame_mesh": flame_mesh,
		"content_anchor": content_anchor,
		"progress_ring": progress_ring,
		"progress_mat": ring_info["mat"],
		"fire_mesh": fire_mesh,
		"ice_mesh": ice_mesh,
		"tag": tag,
		"base_label": base_label,
		"last_item_key": "",
	}


static func _build_lever_station(st: Dictionary) -> Dictionary:
	var g := Node3D.new()
	var pv := _pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var base_mat := _toon(COL_STONE_DARK)
	var gold_mat := _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.28 })
	var knob_mat := _toon(COL_CRIMSON, { "emission": COL_CRIMSON, "emission_strength": 0.28, "unique": true })

	_add_mesh(g, _box(0.96, 0.36, 0.76), base_mat, Vector3(0.0, 0.18, 0.0))
	_add_mesh(g, _box(1.04, 0.10, 0.84), gold_mat, Vector3(0.0, 0.38, 0.0))
	_add_mesh(g, _box(0.62, 0.08, 0.18), _toon(COL_INK), Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3.ONE, false)

	var handle_pivot := Node3D.new()
	handle_pivot.position = Vector3(0.0, 0.40, 0.0)
	handle_pivot.rotation.z = 0.42
	_add_mesh(handle_pivot, _cyl(0.065, 0.08, 0.96, 8), gold_mat, Vector3(0.0, 0.48, 0.0))
	_add_mesh(handle_pivot, _sphere(0.22, 12, 10), knob_mat, Vector3(0.0, 1.02, 0.0))
	g.add_child(handle_pivot)

	var ring_info := _make_ground_ring(g, 0.64, 0.82, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.72), 0.06)

	var side := _resolve_side(st)
	var base_label := str(st.get("label", "左合体杆" if side == "left" else "右合体杆"))
	var tag := _make_label(base_label, 2.08, Color(1.0, 0.94, 0.80))
	g.add_child(tag)

	return {
		"id": str(st.get("id", "lever_" + side)),
		"side": side,
		"root": g,
		"handle_pivot": handle_pivot,
		"glow_ring": ring_info["node"],
		"glow_mat": ring_info["mat"],
		"knob_mat": knob_mat,
		"tag": tag,
		"base_label": base_label,
	}


static func _build_coop_bell_station(st: Dictionary) -> Dictionary:
	var g := Node3D.new()
	var pv := _pt_xz(st)
	g.position = Vector3(pv.x, 0.0, pv.y)

	var plinth_mat := _toon(COL_STONE_LIGHT)
	var pillar_mat := _toon(COL_CRIMSON)
	var roof_mat := _toon(Color(0.23, 0.17, 0.35))
	var gold_mat := _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.35, "unique": true })

	# Ornate octagonal stone plinth
	_add_mesh(g, _cyl(0.76, 0.88, 0.24, 8), plinth_mat, Vector3(0.0, 0.12, 0.0))
	# Twin painted belfry pillars + crossbeam + temple spire cap
	_add_mesh(g, _cyl(0.10, 0.12, 1.72, 8), pillar_mat, Vector3(-0.52, 1.04, 0.0))
	_add_mesh(g, _cyl(0.10, 0.12, 1.72, 8), pillar_mat, Vector3(0.52, 1.04, 0.0))
	_add_mesh(g, _box(1.42, 0.18, 0.34), pillar_mat, Vector3(0.0, 1.90, 0.0))
	_add_mesh(g, _cone(0.95, 0.46, 4), roof_mat, Vector3(0.0, 2.22, 0.0), Vector3(0.0, PI * 0.25, 0.0))
	_add_mesh(g, _sphere(0.14, 10, 8), gold_mat, Vector3(0.0, 2.50, 0.0))

	# Swinging Golden Bell Pivot
	var bell_pivot := Node3D.new()
	bell_pivot.position = Vector3(0.0, 1.80, 0.0)
	_add_mesh(bell_pivot, _cyl(0.16, 0.36, 0.62, 14), gold_mat, Vector3(0.0, -0.44, 0.0))
	_add_mesh(bell_pivot, _torus(0.30, 0.42, 16, 8), gold_mat, Vector3(0.0, -0.74, 0.0))
	_add_mesh(bell_pivot, _sphere(0.11, 10, 8), _toon(Color(1.0, 0.62, 0.11)), Vector3(0.0, -0.82, 0.0))
	g.add_child(bell_pivot)

	# Floor resonance ring
	var ring_info := _make_ground_ring(g, 0.84, 1.08, Color(COL_CYAN.r, COL_CYAN.g, COL_CYAN.b, 0.80), 0.06)

	var side := _resolve_side(st)
	var base_label := str(st.get("label", "🔔 双人共鸣钟"))
	if not base_label.begins_with("🔔"):
		base_label = "🔔 " + base_label
	var tag := _make_label(base_label, 3.08, Color(1.0, 0.93, 0.72), 42)
	g.add_child(tag)

	return {
		"id": str(st.get("id", "bell_" + side)),
		"side": side,
		"root": g,
		"bell_pivot": bell_pivot,
		"glow_ring": ring_info["node"],
		"glow_mat": ring_info["mat"],
		"bell_mat": gold_mat,
		"tag": tag,
		"base_label": base_label,
	}


# ==============================================================================
# 7. GLOWING 4-RUNE SUMMONING ALTAR
# ==============================================================================
static func _build_summoning_altar(root: Node3D, stage: Dictionary, animated_props: Array) -> Array:
	var altar_rings: Array = []
	var ac_raw = _get_any(stage, ["altar_center", "altarCenter"], null)
	if ac_raw == null:
		return altar_rings
	var ac := _pt_xz(ac_raw)

	var stone_mat := _toon(COL_STONE_LIGHT)
	var purple_mat := _toon(COL_PURPLE, { "emission": COL_PURPLE, "emission_strength": 0.55 })
	var gold_mat := _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.38 })

	# Central altar dais
	var center_g := Node3D.new()
	center_g.position = Vector3(ac.x, 0.0, ac.y)
	root.add_child(center_g)

	_add_mesh(center_g, _cyl(1.75, 1.92, 0.07, 24), stone_mat, Vector3(0.0, 0.035, 0.0), Vector3.ZERO, Vector3.ONE, false)
	_make_ground_ring(center_g, 1.58, 1.74, Color(COL_PURPLE.r, COL_PURPLE.g, COL_PURPLE.b, 0.78), 0.085)
	_make_ground_ring(center_g, 0.45, 0.56, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.82), 0.09)

	var center_crystal := _add_mesh(center_g, _octa(0.28), purple_mat, Vector3(0.0, 0.68, 0.0), Vector3.ZERO, Vector3(0.85, 1.35, 0.85))
	animated_props.append({ "type": "float_spin", "node": center_crystal, "base_y": 0.68, "amp": 0.14, "speed": 2.4, "spin": 1.6, "phase": 0.0 })
	center_g.add_child(_make_label("✨ 萌宠召唤祭坛", 1.68, Color(0.92, 0.82, 1.0)))

	# 4 Individual Rune Pedestals
	var slots: Array = _get_any(stage, ["altar_slots", "altarSlots"], [])
	for idx in range(slots.size()):
		var slot = slots[idx]
		var sp := _pt_xz(slot)
		var sg := Node3D.new()
		sg.position = Vector3(sp.x, 0.0, sp.y)
		root.add_child(sg)

		var core_mat := _toon(COL_PURPLE, { "emission": COL_PURPLE, "emission_strength": 0.45, "unique": true })
		_add_mesh(sg, _cyl(0.62, 0.70, 0.10, 12), stone_mat, Vector3(0.0, 0.05, 0.0), Vector3.ZERO, Vector3.ONE, false)
		_add_mesh(sg, _cyl(0.48, 0.50, 0.12, 12), core_mat, Vector3(0.0, 0.06, 0.0), Vector3.ZERO, Vector3.ONE, false)

		var ring_info := _make_ground_ring(sg, 0.54, 0.68, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 0.86), 0.14)
		var gem := _add_mesh(sg, _octa(0.14), gold_mat, Vector3(0.0, 0.42, 0.0), Vector3.ZERO, Vector3(0.85, 1.25, 0.85), false)
		animated_props.append({
			"type": "float_spin",
			"node": gem,
			"base_y": 0.42,
			"amp": 0.09,
			"speed": 2.8,
			"spin": 2.2,
			"phase": float(idx) * 1.3,
		})

		var slot_idx := int(slot.get("idx", idx)) if (slot is Dictionary) else idx
		altar_rings.append({
			"idx": slot_idx,
			"root": sg,
			"ring": ring_info["node"],
			"ring_mat": ring_info["mat"],
			"core_mat": core_mat,
			"gem": gem,
			"data": slot,
		})

	return altar_rings


# ==============================================================================
# 8. ADORABLE CURLED SLEEPING 3D BABY ELDER DRAGON ON GOLDEN CUSHION NEST
# ==============================================================================
static func _build_baby_dragon(root: Node3D, stage: Dictionary) -> Dictionary:
	var pos_raw = _get_any(stage, ["baby_dragon_pos", "babyDragonPos"], Vector3(14.2, 0.0, 0.0))
	var pos := _pt_xz(pos_raw)

	var group := Node3D.new()
	group.position = Vector3(pos.x, 0.0, pos.y)
	# Local +Z snout faces West-Southwest toward incoming roads & camera
	group.rotation.y = -PI * 0.46
	root.add_child(group)

	var stone_mid := _toon(COL_STONE_MID)
	var stone_light := _toon(COL_STONE_LIGHT)
	var gold_mat := _toon(COL_GOLD, { "emission": COL_GOLD_EMIT, "emission_strength": 0.25 })
	var velvet_mat := _toon(Color(0.84, 0.16, 0.16))
	var body_mat := _toon(Color(0.31, 0.80, 0.77), { "outline": true, "outline_width": 0.022 })
	var belly_mat := _toon(Color(1.00, 0.95, 0.79))
	var horn_mat := _toon(COL_GOLD, { "outline": true, "outline_width": 0.016 })
	var wing_mat := _toon(Color(1.00, 0.56, 0.67), { "outline": true, "outline_width": 0.016 })
	var eye_mat := _toon(COL_INK)

	# Sanctuary cliff pedestal supporting the golden nest
	_add_mesh(group, _cyl(1.75, 2.05, 1.95, 16), stone_mid, Vector3(0.0, -1.04, 0.0))
	_add_mesh(group, _cyl(1.85, 1.85, 0.22, 16), stone_light, Vector3(0.0, -0.06, 0.0))

	# Golden nest rim + plush crimson velvet cushion
	_add_mesh(group, _torus(1.08, 1.56, 24, 10), gold_mat, Vector3(0.0, 0.22, 0.0))
	_add_mesh(group, _cyl(1.20, 1.30, 0.28, 20), velvet_mat, Vector3(0.0, 0.19, 0.0))

	# Breathing body pivot
	var body_pivot := Node3D.new()
	body_pivot.position = Vector3(0.0, 0.36, 0.0)
	group.add_child(body_pivot)

	# Chubby curled-up dragon torso & cream belly
	_add_mesh(body_pivot, _sphere(0.76, 16, 12), body_mat, Vector3(0.0, 0.42, -0.10), Vector3.ZERO, Vector3(1.12, 0.78, 1.05))
	_add_mesh(body_pivot, _sphere(0.56, 14, 10), belly_mat, Vector3(0.0, 0.32, 0.24), Vector3.ZERO, Vector3(1.0, 0.72, 0.85))

	# Cute curled tail segments wrapping around cushion + golden spade tip
	for ti in range(7):
		var a := -0.4 + float(ti) * 0.46
		var tx := cos(a) * 0.74
		var tz := sin(a) * 0.74
		var tr := 0.18 - float(ti) * 0.014
		_add_mesh(body_pivot, _sphere(tr, 10, 8), body_mat, Vector3(tx, 0.22, tz))
	_add_mesh(body_pivot, _cone(0.20, 0.34, 5), horn_mat, Vector3(0.66, 0.26, 0.48), Vector3(0.0, 0.0, -1.1))

	# Tiny adorable wings
	var wing_l := Node3D.new()
	wing_l.position = Vector3(-0.68, 0.62, -0.12)
	_add_mesh(wing_l, _box(0.56, 0.08, 0.42), wing_mat, Vector3(-0.26, 0.08, 0.0), Vector3(0.15, 0.20, 0.45))
	body_pivot.add_child(wing_l)

	var wing_r := Node3D.new()
	wing_r.position = Vector3(0.68, 0.62, -0.12)
	_add_mesh(wing_r, _box(0.56, 0.08, 0.42), wing_mat, Vector3(0.26, 0.08, 0.0), Vector3(0.15, -0.20, -0.45))
	body_pivot.add_child(wing_r)

	# Oversized chibi dragon head
	var head_group := Node3D.new()
	head_group.position = Vector3(0.0, 0.78, 0.56)
	body_pivot.add_child(head_group)

	_add_mesh(head_group, _sphere(0.50, 16, 12), body_mat, Vector3.ZERO, Vector3.ZERO, Vector3(1.08, 0.94, 1.02))
	_add_mesh(head_group, _sphere(0.26, 12, 10), belly_mat, Vector3(0.0, -0.10, 0.40), Vector3.ZERO, Vector3(1.22, 0.78, 0.95))
	# Tiny nostrils
	_add_mesh(head_group, _sphere(0.04, 6, 6), eye_mat, Vector3(-0.10, -0.05, 0.62), Vector3.ZERO, Vector3.ONE, false)
	_add_mesh(head_group, _sphere(0.04, 6, 6), eye_mat, Vector3(0.10, -0.05, 0.62), Vector3.ZERO, Vector3.ONE, false)

	# Sleepy closed eyes + rosy blush cheeks
	for side in [-1.0, 1.0]:
		_add_mesh(head_group, _capsule(0.028, 0.12, 6), eye_mat, Vector3(side * 0.22, 0.08, 0.45), Vector3(0.0, 0.0, PI * 0.5 + side * 0.14), Vector3.ONE, false)
		_add_mesh(head_group, _sphere(0.09, 8, 7), wing_mat, Vector3(side * 0.34, -0.04, 0.36), Vector3.ZERO, Vector3(1.15, 0.70, 0.42), false)

	# Twin golden baby horns
	_add_mesh(head_group, _cone(0.11, 0.34, 8), horn_mat, Vector3(-0.24, 0.42, -0.06), Vector3(-0.25, 0.0, 0.38))
	_add_mesh(head_group, _cone(0.11, 0.34, 8), horn_mat, Vector3(0.24, 0.42, -0.06), Vector3(-0.25, 0.0, -0.38))

	# Golden Sneeze Flame Cone (apex at snout, wide flare toward +Z!)
	var sneeze_cone := Node3D.new()
	sneeze_cone.position = Vector3(0.0, -0.06, 0.68)
	var sneeze_outer_mat := _make_fx_mat(Color(1.0, 0.62, 0.11, 0.66), true, true, false, 1.0)
	var sneeze_core_mat := _make_fx_mat(Color(1.0, 0.95, 0.69, 0.84), true, true, false, 1.2)
	_add_mesh(sneeze_cone, _cyl(0.06, 0.96, 2.8, 14), sneeze_outer_mat, Vector3(0.0, 0.0, 1.4), Vector3(-PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	_add_mesh(sneeze_cone, _cyl(0.04, 0.54, 2.2, 10), sneeze_core_mat, Vector3(0.0, 0.0, 1.1), Vector3(-PI * 0.5, 0.0, 0.0), Vector3.ONE, false)
	sneeze_cone.visible = false
	head_group.add_child(sneeze_cone)

	var tag := _make_label("💤 幼年古龙", 2.48, Color(1.0, 0.96, 0.82), 44)
	group.add_child(tag)

	return {
		"root": group,
		"body_pivot": body_pivot,
		"head_group": head_group,
		"wing_l": wing_l,
		"wing_r": wing_r,
		"sneeze_cone": sneeze_cone,
		"tag": tag,
	}


# ==============================================================================
# RUNTIME STATE SYNC & GEOMETRY HELPERS
# ==============================================================================
static func _sync_wok_content(wm: Dictionary, item_kind: String) -> void:
	if str(wm.get("last_item_key", "")) == item_kind:
		return
	wm["last_item_key"] = item_kind
	var anchor: Node3D = wm.get("content_anchor", null)
	if not is_instance_valid(anchor):
		return
	for child in anchor.get_children():
		child.queue_free()
	if item_kind == "":
		return
	var mesh_node := _create_item_mesh(item_kind)
	mesh_node.scale = Vector3.ONE * 1.08
	anchor.add_child(mesh_node)


static func _resolve_side(st: Dictionary) -> String:
	if st.has("side"):
		return str(st.get("side", "left"))
	var st_id := str(st.get("id", ""))
	if st_id.ends_with("_l") or st_id.ends_with("_left"):
		return "left"
	if st_id.ends_with("_r") or st_id.ends_with("_right"):
		return "right"
	var isl := str(st.get("island", ""))
	if isl in ["left", "north", "west"]:
		return "left"
	return "right"


static func _lookup_item(collection, id: String, side: String) -> Dictionary:
	if collection == null:
		return {}
	if collection is Dictionary:
		if id != "" and collection.has(id) and collection[id] is Dictionary:
			return collection[id]
		if side != "" and collection.has(side) and collection[side] is Dictionary:
			return collection[side]
		return {}
	if collection is Array:
		for item in collection:
			if item is Dictionary:
				if id != "" and str(item.get("id", "")) == id:
					return item
				if side != "" and str(item.get("side", "")) == side:
					return item
	return {}


static func _get_any(dict: Dictionary, keys: Array, default_val):
	for k in keys:
		if dict.has(k):
			return dict[k]
	return default_val


static func _pt_xz(v) -> Vector2:
	if v is Vector2:
		return v
	if v is Vector3:
		return Vector2(v.x, v.z)
	if v is Dictionary:
		if v.has("pos"):
			return _pt_xz(v["pos"])
		var x := float(v.get("x", 0.0))
		var z := float(v.get("z", v.get("y", 0.0)))
		return Vector2(x, z)
	return Vector2.ZERO


static func _rect_bounds(r) -> Array:
	if r is Rect2:
		return [r.position.x, r.position.y, r.position.x + r.size.x, r.position.y + r.size.y]
	if r is Dictionary:
		if r.has("min_x"):
			return [
				float(r.get("min_x", 0.0)),
				float(r.get("min_z", 0.0)),
				float(r.get("max_x", 1.0)),
				float(r.get("max_z", 1.0)),
			]
		return [
			float(r.get("x1", 0.0)),
			float(r.get("z1", 0.0)),
			float(r.get("x2", 1.0)),
			float(r.get("z2", 1.0)),
		]
	return [0.0, 0.0, 1.0, 1.0]


static func _point_in_any_rect(pt: Vector2, rects: Array, margin: float = 0.0) -> bool:
	for r in rects:
		var b := _rect_bounds(r)
		if pt.x >= float(b[0]) - margin and pt.x <= float(b[2]) + margin and pt.y >= float(b[1]) - margin and pt.y <= float(b[3]) + margin:
			return true
	return false


static func _is_wind_active(st: Dictionary, stage: Dictionary) -> bool:
	var wa = _get_any(st, ["wind_active", "windActive"], false)
	if wa is bool and wa:
		return true
	if (wa is int or wa is float) and float(wa) > 0.0:
		return true
	var wf := float(_get_any(st, ["wind_force", "windForce"], 0.0))
	if absf(wf) > 0.05:
		return true
	var wave_idx := int(_get_any(st, ["wave_index", "waveIndex"], -1))
	var wind_from := int(_get_any(stage, ["wind_from_wave", "windFromWave"], 0))
	return wind_from > 0 and wave_idx >= wind_from


static func _is_boss_shield_active(st: Dictionary) -> bool:
	if bool(_get_any(st, ["boss_shield_active", "bossShieldActive", "shield_active", "shieldActive"], false)):
		return true
	var boss = st.get("boss", null)
	if boss is Dictionary:
		if bool(_get_any(boss, ["shield_active", "shieldActive"], false)):
			return true
		if float(_get_any(boss, ["coop_shield_hp", "coopShieldHp", "shield", "shield_hp"], 0.0)) > 0.0:
			return true
	var enemies = st.get("enemies", null)
	if enemies is Array:
		for e in enemies:
			if e is Dictionary and bool(_get_any(e, ["is_boss", "isBoss"], false)):
				if float(_get_any(e, ["coop_shield_hp", "coopShieldHp", "shield", "shield_hp"], 0.0)) > 0.0:
					return true
	return false
