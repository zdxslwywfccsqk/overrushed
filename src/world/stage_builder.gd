class_name StageBuilder
extends RefCounted

## OverRushed — Nintendo 2.5D Toybox Diorama Coordinator (Godot 4.4)
## Coordinates StageTerrain and StageProps to assemble each biome diorama with strict
## vertical layer separation (zero Z-fighting) and drives all runtime stage animations.

const StageTerrainRef = preload("res://src/world/stage_terrain.gd")
const StagePropsRef = preload("res://src/world/stage_props.gd")


# === PUBLIC API ===
static func build_stage(parent: Node3D, stage_data: Dictionary) -> Dictionary:
	var root: Node3D = Node3D.new()
	root.name = "OverRushed_Diorama_Stage_%s" % str(stage_data.get("id", 1))
	parent.add_child(root)

	var animated_props: Array = []
	var wok_nodes: Dictionary = {}
	var lever_nodes: Dictionary = {}
	var bell_nodes: Dictionary = {}
	var slot_nodes: Dictionary = {}
	var arcade_nodes: Dictionary = {}

	# 1. Deep chasm bed (y = -2.2) + animated water/lava/canyon surface (y = -1.55)
	var water_mesh: MeshInstance3D = StageTerrainRef.build_chasm_and_surface(root, stage_data, animated_props)

	# 2. Raised beveled 3D islands (top flush at y = 0.0) + outer biome scenery
	StageTerrainRef.build_islands(root, stage_data, animated_props)

	# 3. Viaduct & island cobblestone roads (pattern_mode = 5) + West spawn archways
	StageTerrainRef.build_roads(root, stage_data)

	# 4. Octagonal turret pads (top y = 0.11, ring y = 0.14) & green road-block pads (y = 0.02, ring y = 0.045)
	StageTerrainRef.build_pads(root, stage_data, animated_props)

	# 5. Dynamic 3D wooden plank bridges (planks centered at y = 0.06, bottom at +0.01)
	var bridge_nodes: Dictionary = StageTerrainRef.build_bridges(root, stage_data)

	# 6. Rich 3D interactive stations
	var stations: Array = stage_data.get("stations", [])
	for st_v in stations:
		if not (st_v is Dictionary):
			continue
		var st: Dictionary = st_v
		var st_type: String = str(st.get("type", ""))
		match st_type:
			"berry_box":
				root.add_child(StagePropsRef.build_crate_dispenser(st, "raw_berry"))
			"chili_box":
				root.add_child(StagePropsRef.build_crate_dispenser(st, "raw_chili"))
			"water_well":
				root.add_child(StagePropsRef.build_water_well(st, animated_props))
			"dispenser":
				var gives: String = str(st.get("gives", "raw_berry"))
				if gives == "ice_water":
					root.add_child(StagePropsRef.build_water_well(st, animated_props))
				else:
					root.add_child(StagePropsRef.build_crate_dispenser(st, gives))
			"wok":
				var wok_obj: Dictionary = StagePropsRef.build_wok_station(st)
				root.add_child(wok_obj["root"] as Node3D)
				wok_nodes[str(st.get("id", "wok"))] = wok_obj
			"lever":
				var lever_obj: Dictionary = StagePropsRef.build_lever_station(st)
				root.add_child(lever_obj["root"] as Node3D)
				lever_nodes[str(lever_obj["side"])] = lever_obj
			"bell", "coop_bell":
				var bell_obj: Dictionary = StagePropsRef.build_coop_bell_station(st)
				root.add_child(bell_obj["root"] as Node3D)
				bell_nodes[str(bell_obj["side"])] = bell_obj
			"slot_house":
				var slot_obj: Dictionary = StagePropsRef.build_slot_house(st)
				root.add_child(slot_obj["root"] as Node3D)
				slot_nodes[str(slot_obj["id"])] = slot_obj
			"arcade_house":
				var arcade_obj: Dictionary = StagePropsRef.build_arcade_house(st)
				root.add_child(arcade_obj["root"] as Node3D)
				arcade_nodes[str(arcade_obj["id"])] = arcade_obj

	# 7. Glowing 4-Rune Summoning Altar (safely skipped when altar_center == null)
	var altar_rings: Array = []
	if StageTerrainRef.get_any(stage_data, ["altar_center", "altarCenter"], null) != null:
		altar_rings = StagePropsRef.build_summoning_altar(root, stage_data, animated_props)

	# 8. Village Elder Great Oak Treehouse (preserves "baby_dragon" key for full backwards compatibility)
	var baby_dragon: Dictionary = StagePropsRef.build_baby_dragon(root, stage_data)

	return {
		"root": root,
		"stage": stage_data,
		"water_mesh": water_mesh,
		"bridge_nodes": bridge_nodes,
		"wok_nodes": wok_nodes,
		"lever_nodes": lever_nodes,
		"bell_nodes": bell_nodes,
		"slot_nodes": slot_nodes,
		"arcade_nodes": arcade_nodes,
		"altar_rings": altar_rings,
		"baby_dragon": baby_dragon,
		"animated_props": animated_props,
	}


static func update_stage(diorama: Dictionary, state: Dictionary, dt: float, t: float) -> void:
	if diorama.is_empty():
		return
	var stage: Dictionary = diorama.get("stage", {})
	var chasm_type: String = str(StageTerrainRef.get_any(stage, ["chasm_type", "chasmType"], "water"))

	# 1. Gentle water / lava surface vertical breathe (stays strictly around y = -1.55)
	var water_mesh: Node3D = diorama.get("water_mesh", null)
	if is_instance_valid(water_mesh):
		var bob_speed: float = 1.8 if chasm_type == "lava" else 2.2
		var bob_amp: float = 0.025 if chasm_type != "canyon" else 0.0
		water_mesh.position.y = -1.55 + sin(t * bob_speed) * bob_amp

	# 2. Ambient animated props (banners, crystals, bubbles, mist, streaks, pad rings)
	var wind_active: bool = _is_wind_active(state, stage)
	_update_ambient_props(diorama.get("animated_props", []), wind_active, dt, t)

	# 3. Dynamic Plank Bridges (intact vs broken + repair % tag)
	_update_bridges(diorama.get("bridge_nodes", {}), state.get("bridges", null), t)

	# 4-9. Interactive stations, Casino Houses, Summoning Altar & Village Elder Great Oak Treehouse
	StagePropsRef.update_woks(diorama.get("wok_nodes", {}), stage, state, t)
	StagePropsRef.update_levers(diorama.get("lever_nodes", {}), state, dt, t)
	StagePropsRef.update_bells(diorama.get("bell_nodes", {}), state, dt, t)
	StagePropsRef.update_slot_houses(diorama.get("slot_nodes", {}), state, dt, t)
	StagePropsRef.update_arcade_houses(diorama.get("arcade_nodes", {}), state, dt, t)
	StagePropsRef.update_altar(diorama.get("altar_rings", []), state, t)
	StagePropsRef.update_dragon(diorama.get("baby_dragon", {}), state, t)


# === TERRAIN & AMBIENT ANIMATION UPDATES ===
static func _update_ambient_props(
	props: Array,
	wind_active: bool,
	dt: float,
	t: float
) -> void:
	for p_v in props:
		if not (p_v is Dictionary):
			continue
		var p: Dictionary = p_v
		var node: Node3D = p.get("node", null)
		if not is_instance_valid(node):
			continue
		var ptype: String = str(p.get("type", ""))
		var phase: float = float(p.get("phase", 0.0))
		match ptype:
			"banner":
				var spd: float = 11.5 if wind_active else 3.6
				var amp: float = 0.42 if wind_active else 0.16
				var base_rot: float = 0.35 if wind_active else 0.0
				node.rotation.y = base_rot + sin(t * spd + phase) * amp
			"float_spin":
				var base_y: float = float(p.get("base_y", node.position.y))
				var amp: float = float(p.get("amp", 0.10))
				var spd: float = float(p.get("speed", 2.5))
				var spin: float = float(p.get("spin", 1.8))
				node.position.y = base_y + sin(t * spd + phase) * amp
				node.rotation.y = t * spin + phase
			"bob":
				var base_y: float = float(p.get("base_y", node.position.y))
				var amp: float = float(p.get("amp", 0.05))
				var spd: float = float(p.get("speed", 2.1))
				node.position.y = base_y + sin(t * spd + phase) * amp
			"crystal_pulse":
				var mat: Material = p.get("mat", null)
				if mat is ShaderMaterial:
					var base_em: float = float(p.get("base_em", 0.45))
					(mat as ShaderMaterial).set_shader_parameter("emission_strength", base_em + sin(t * 2.6 + phase) * 0.18)
			"water_streak", "canyon_mist":
				var min_z: float = float(p.get("min_z", -9.0))
				var max_z: float = float(p.get("max_z", 9.0))
				var span: float = maxf(0.1, max_z - min_z)
				var spd: float = float(p.get("speed", 0.7)) * (2.6 if (ptype == "canyon_mist" and wind_active) else 1.0)
				var nz: float = node.position.z + spd * dt
				if nz > max_z:
					nz -= span
				node.position.z = nz
			"lava_bubble":
				var s: float = 0.65 + (sin(t * 3.4 + phase) * 0.5 + 0.5) * 0.75
				node.scale = Vector3(s, s * 0.65, s)
				node.position.y = float(p.get("base_y", -1.50)) + (s - 0.65) * 0.12
			"lava_drift":
				var base_x: float = float(p.get("base_x", 0.0))
				node.position.x = base_x + sin(t * 0.9 + phase) * 0.35
				node.rotation.y = sin(t * 0.6 + phase) * 0.22
			"pad_pulse":
				var pmat: StandardMaterial3D = p.get("mat", null)
				if pmat != null:
					var base_a: float = float(p.get("base_alpha", 0.80))
					var c: Color = pmat.albedo_color
					c.a = base_a * (0.72 + 0.28 * sin(t * 2.8 + phase))
					pmat.albedo_color = c
			"windmill_blades":
				var w_spd: float = float(p.get("speed", 1.35)) * (2.35 if wind_active else 1.0)
				node.rotation.z -= w_spd * dt


static func _update_bridges(bridge_nodes: Dictionary, st_bridges: Variant, t: float) -> void:
	for b_id_v in bridge_nodes.keys():
		var b_id: String = str(b_id_v)
		var bm: Dictionary = bridge_nodes[b_id_v]
		var bs: Dictionary = StagePropsRef.lookup_item(st_bridges, b_id, "")
		var is_broken: bool = false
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
			var rp: float = float(StageTerrainRef.get_any(bs, ["repair_progress", "repairProgress", "repair"], 0.0))
			if rp > 0.001:
				var pct: int = mini(99, int(round(rp * 100.0)))
				StagePropsRef._set_label_style(b_tag, "🔧 抢修中 %d%%" % pct, Color(1.0, 0.90, 0.45))
			else:
				StagePropsRef._set_label_style(b_tag, "🔧 断桥! 按交互抢修", Color(1.0, 0.55, 0.62))


# === RUNTIME STATE HELPERS ===
static func _is_wind_active(state: Dictionary, stage: Dictionary) -> bool:
	var wa: Variant = StageTerrainRef.get_any(state, ["wind_active", "windActive"], false)
	if wa is bool and (wa as bool):
		return true
	if (wa is int or wa is float) and float(wa) > 0.0:
		return true
	var wf: float = float(StageTerrainRef.get_any(state, ["wind_force", "windForce"], 0.0))
	if absf(wf) > 0.05:
		return true
	var wave_idx: int = int(StageTerrainRef.get_any(state, ["wave_index", "waveIndex"], -1))
	var wind_from: int = int(StageTerrainRef.get_any(stage, ["wind_from_wave", "windFromWave"], 0))
	return wind_from > 0 and wave_idx >= wind_from
