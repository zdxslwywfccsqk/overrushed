extends Node3D
## OverRushed v1.0 — Godot 4.4 Nintendo 2.5D Main Loop, Mandatory Dynamic 2P Co-op & UI
## Controls:
##   P1: WASD move, F grab/feed/heavy-lift/scoop, G throw, E interact/bell/aim, Q skill, R ult
##   P2: Arrows move, K/KP1 grab/feed/heavy-lift, L/KP2 throw, J/KP3 interact/bell/aim, U/KP0 skill, O/KP. ult

@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var camera: Camera3D = $Camera3D
@onready var stage_root: Node3D = $StageRoot
@onready var entities_root: Node3D = $EntitiesRoot
@onready var vfx_root: Node3D = $VfxRoot
@onready var showcase_root: Node3D = $ShowcaseRoot
@onready var altar_preview_root: Node3D = $AltarPreviewRoot
@onready var ui_layer: CanvasLayer = $UILayer

const StageBuilderRef = preload("res://scripts/stage_builder.gd")
const CAM_BASE_POS := Vector3(0.0, 24.5, 21.5)
const CAM_LOOK := Vector3(0.0, -0.3, 0.55)

var current_screen: String = "title" # "title" | "select" | "play"
var ui_clock: float = 0.0
var selected_stage: int = 1
var selected_deck: Array = ["frog", "dragon", "hedgehog", "turtle"]
var is_two_player: bool = true
var difficulty: String = "normal" # "chill" | "normal" | "chaos"
var p1_hero_idx: int = 0 # koala (sakura pink knit sweater)
var p2_hero_idx: int = 1 # kangaroo
var active_hall_hero: String = "koala"
var paused_by_hall: bool = false

var current_diorama: Dictionary = {}
var current_diorama_stage_id: int = -1
var showcase_heroes: Array = []

# Active match state
var state: Dictionary = {}
var next_id: int = 1
var keys_down: Dictionary = {}
var keys_just_pressed: Dictionary = {}

# 3D Co-op Tether Beam
var tether_beam: MeshInstance3D = null
var tether_mat: StandardMaterial3D = null

# UI references
var ui_title: Control
var ui_select: Control
var ui_play: Control
var modal_heroes: Control
var modal_coop: Control
var modal_upgrade: Control
var modal_pause: Control
var modal_end: Control
var floaters_container: Control

var lbl_hud_gold: Label
var lbl_hud_wave: Label
var lbl_hud_hp: Label
var lbl_hud_coop: Label
var lbl_hud_ult: Label
var lbl_hud_kills: Label
var panel_wave_banner: PanelContainer
var lbl_wb_title: Label
var lbl_wb_sub: Label
var panel_coop_alert: PanelContainer
var lbl_coop_alert: Label
var p1_hud_labels: Dictionary = {}
var p2_hud_labels: Dictionary = {}
var select_refs: Dictionary = {}
var hall_refs: Dictionary = {}
var upgrade_grid: HBoxContainer
var lbl_upg_title: Label
var lbl_upg_hint: Label
var end_refs: Dictionary = {}
var btn_mute_title: Button
var btn_mute_play: Button


func _ready() -> void:
	_setup_coop_tether()
	_build_ui()
	_show_screen("title")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kc: int = event.physical_keycode
		if event.pressed and not event.echo:
			keys_down[kc] = true
			keys_just_pressed[kc] = true
			if current_screen == "play" and not state.is_empty():
				if state.get("phase", "") == "upgrade":
					if kc == KEY_1 or kc == KEY_KP_1:
						_choose_upgrade(0)
					elif kc == KEY_2 or kc == KEY_KP_2:
						_choose_upgrade(1)
					elif kc == KEY_3 or kc == KEY_KP_3:
						_choose_upgrade(2)
				elif kc == KEY_ESCAPE or kc == KEY_P:
					if modal_heroes.visible:
						_close_hero_hall()
					elif state.get("phase", "") == "playing":
						state["paused"] = not bool(state.get("paused", false))
						modal_pause.visible = bool(state["paused"])
		elif not event.pressed:
			keys_down[kc] = false


func _process(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	ui_clock += dt
	if current_screen == "play" and not state.is_empty():
		_update_match(dt)
	_sync_3d_scene(dt)
	keys_just_pressed.clear()


# ==============================================================================
# DIORAMA & TITLE SHOWCASE
# ==============================================================================
func _clear_children(node: Node) -> void:
	for ch in node.get_children():
		ch.queue_free()


func _load_diorama(stage_id: int) -> void:
	if current_diorama_stage_id == stage_id and not current_diorama.is_empty():
		return
	_clear_children(stage_root)
	var st: Dictionary = GameData.get_stage(stage_id)
	current_diorama = StageBuilderRef.build_stage(stage_root, st)
	current_diorama_stage_id = stage_id
	if world_env and world_env.environment and world_env.environment.sky:
		var sky_mat = world_env.environment.sky.sky_material
		if sky_mat is ProceduralSkyMaterial:
			var sc: Color = st.get("sky_color", Color(0.38, 0.78, 0.94))
			sky_mat.sky_top_color = sc.darkened(0.18)
			sky_mat.sky_horizon_color = sc.lightened(0.22)


func _build_showcase() -> void:
	_clear_children(showcase_root)
	showcase_heroes.clear()
	var poses := [
		Vector3(-9.5, 0.0, -1.6),
		Vector3(-6.2, 0.0, 1.5),
		Vector3(-3.6, 0.0, -0.4),
		Vector3(5.2, 0.0, -1.4),
		Vector3(8.4, 0.0, 1.4)
	]
	for i in range(GameData.HERO_IDS.size()):
		var hid: String = GameData.HERO_IDS[i]
		var node: Node3D = ModelFactory.create_hero_node(hid, 1 if i % 2 == 0 else 2)
		node.position = poses[i]
		showcase_root.add_child(node)
		showcase_heroes.append({"node": node, "hero_id": hid, "phase": float(i) * 1.3})


func _show_screen(scr: String) -> void:
	current_screen = scr
	ui_title.visible = (scr == "title")
	ui_select.visible = (scr == "select")
	ui_play.visible = (scr == "play")
	showcase_root.visible = (scr == "title")
	if tether_beam:
		tether_beam.visible = false
	if scr == "title":
		state = {}
		_clear_children(entities_root)
		_clear_children(vfx_root)
		_clear_children(altar_preview_root)
		_clear_children(floaters_container)
		_load_diorama(1)
		if showcase_heroes.is_empty():
			_build_showcase()
	elif scr == "select":
		state = {}
		_clear_children(entities_root)
		_clear_children(vfx_root)
		_clear_children(altar_preview_root)
		_clear_children(floaters_container)
		_load_diorama(selected_stage)
		_refresh_select_ui()


func _setup_coop_tether() -> void:
	tether_beam = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.09
	cyl.bottom_radius = 0.09
	cyl.height = 1.0
	tether_beam.mesh = cyl
	tether_mat = StandardMaterial3D.new()
	tether_mat.albedo_color = Color(1.0, 0.85, 0.35, 0.88)
	tether_mat.emission_enabled = true
	tether_mat.emission = Color(1.0, 0.80, 0.25)
	tether_mat.emission_energy_multiplier = 1.4
	tether_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tether_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tether_beam.material_override = tether_mat
	tether_beam.visible = false
	add_child(tether_beam)


# ==============================================================================
# WALKABILITY, ISLANDS & CHASMS
# ==============================================================================
func _is_in_island(x: float, z: float, pad: float = 0.5) -> bool:
	for isl in state["stage"]["islands"]:
		if x >= float(isl["min_x"]) + pad and x <= float(isl["max_x"]) - pad \
		and z >= float(isl["min_z"]) + pad and z <= float(isl["max_z"]) - pad:
			return true
	return false


func _is_in_chasm(x: float, z: float) -> bool:
	if _is_in_island(x, z, 0.42):
		return false
	for cz in state["stage"]["chasm_zones"]:
		if x >= float(cz["min_x"]) - 0.3 and x <= float(cz["max_x"]) + 0.3 \
		and z >= float(cz["min_z"]) - 0.3 and z <= float(cz["max_z"]) + 0.3:
			return true
	return false


func _clamp_to_nearest_island(x: float, z: float, pad: float = 0.65) -> Vector2:
	if _is_in_island(x, z, pad):
		return Vector2(x, z)
	var best := Vector2(x, z)
	var best_d: float = 1e9
	for isl in state["stage"]["islands"]:
		var cx: float = clampf(x, float(isl["min_x"]) + pad, float(isl["max_x"]) - pad)
		var cz: float = clampf(z, float(isl["min_z"]) + pad, float(isl["max_z"]) - pad)
		var d: float = Vector2(x, z).distance_to(Vector2(cx, cz))
		if d < best_d:
			best_d = d
			best = Vector2(cx, cz)
	return best


func _is_walkable(x: float, z: float, p: Dictionary = {}) -> bool:
	if _is_in_island(x, z, 0.48):
		return true
	for b in state["bridges"]:
		if bool(b["broken"]):
			continue
		if String(b.get("dir", "h")) == "v":
			if x >= float(b["min_x"]) + 0.12 and x <= float(b["max_x"]) - 0.12 \
			and z >= float(b["min_z"]) - 0.5 and z <= float(b["max_z"]) + 0.5:
				return true
		else:
			if x >= float(b["min_x"]) - 0.5 and x <= float(b["max_x"]) + 0.5 \
			and z >= float(b["min_z"]) + 0.12 and z <= float(b["max_z"]) - 0.12:
				return true
	if not p.is_empty():
		var hid: String = String(p["hero_id"])
		var can_cross: bool = (hid == "platypus") or (hid == "kangaroo" and GameData.get_skill_lv("kangaroo", "riverhop") >= 1)
		if can_cross:
			for cz in state["stage"]["chasm_zones"]:
				if x >= float(cz["min_x"]) - 0.5 and x <= float(cz["max_x"]) + 0.5 \
				and z >= float(cz["min_z"]) - 0.5 and z <= float(cz["max_z"]) + 0.5:
					return true
	return false


# ==============================================================================
# MATCH CREATION & ENTITIES
# ==============================================================================
func _start_match() -> void:
	var st: Dictionary = GameData.get_stage(selected_stage)
	_load_diorama(selected_stage)
	_clear_children(entities_root)
	_clear_children(vfx_root)
	_clear_children(altar_preview_root)
	_clear_children(floaters_container)

	var diff_hp: float = 0.82 if difficulty == "chill" else (1.22 if difficulty == "chaos" else 1.0)
	var diff_heat: float = 0.78 if difficulty == "chill" else (1.20 if difficulty == "chaos" else 1.0)
	var max_hp: int = 12 if difficulty == "chill" else (8 if difficulty == "chaos" else 10)
	var start_gold: int = int(round(float(st["start_gold"]) * (1.25 if difficulty == "chill" else (0.85 if difficulty == "chaos" else 1.0))))

	var bridges_arr: Array = []
	for b in st["bridges"]:
		var nb: Dictionary = b.duplicate(true)
		nb["broken"] = false
		nb["repair"] = 100.0
		bridges_arr.append(nb)

	var woks_arr: Array = []
	for s_def in st["stations"]:
		if String(s_def["type"]) == "wok":
			var wp: Vector3 = s_def["pos"]
			woks_arr.append({
				"id": String(s_def["id"]),
				"x": wp.x, "z": wp.z,
				"item": "", "progress": 0.0,
				"on_fire": false, "frozen_timer": 0.0, "cook_boost": 1.0
			})

	state = {
		"stage": st,
		"stage_id": selected_stage,
		"is_solo": not is_two_player,
		"deck": selected_deck.duplicate(),
		"gold": start_gold,
		"enemy_hp_mult": diff_hp,
		"phase": "playing",
		"paused": false,
		"time": 0.0,
		"wave_index": 0,
		"wave_timer": 0.0,
		"wave_spawns": [],
		"spawned_flags": [],
		"banner_timer": 4.8,
		"base_hp": max_hp,
		"max_base_hp": max_hp,
		"ult_energy": 0.0,
		"lever_left_timer": 0.0,
		"lever_right_timer": 0.0,
		"dragon_sneeze_timer": 0.0,
		"dragon_hurt_timer": 0.0,
		"time_freeze_timer": 0.0,
		"zen_domain_timer": 0.0,
		"zen_domain_dps": 0.0,
		"wind_cd": 11.0,
		"wind_active": 0.0,
		"wind_dir": 1.0,
		"kills": 0,
		"shake": 0.0,
		"bridges": bridges_arr,
		"woks": woks_arr,
		"mods": {
			"cook_speed": 1.0,
			"heat_mult": (0.75 if not is_two_player else 1.0) * diff_heat,
			"splash_radius": 3.5,
			"speed_mult": 1.12 if not is_two_player else 1.0,
			"throw_dist": 1.0,
			"cost_mult": 1.0,
			"gold_mult": 1.0
		},
		"taken_perks": {},
		"coop": {
			"heavy_carrier": null,
			"heavy_waiting": null,
			"bell_left_timer": 0.0,
			"bell_right_timer": 0.0,
			"p1_skill_time": -99.0,
			"p2_skill_time": -99.0,
			"dual_combo_cd": 0.0,
			"aiming": {},
			"relay_count": 0,
			"sync_breaks": 0,
			"dual_ults": 0,
			"synergy_score": 0
		},
		"players": [],
		"critters": [],
		"loose_items": [],
		"flying_items": [],
		"enemies": [],
		"projectiles": [],
		"trees": [],
		"particles": [],
		"fx_rings": [],
		"fx_bolts": [],
		"floaters": [],
		"altar_previews": []
	}

	# Spawn Players strictly inside walkable islands
	var isl0: Dictionary = st["islands"][0]
	var isl1: Dictionary = st["islands"][min(1, st["islands"].size() - 1)]
	var p1_pos := Vector2((float(isl0["min_x"]) + float(isl0["max_x"])) * 0.5, (float(isl0["min_z"]) + float(isl0["max_z"])) * 0.5)
	var p2_pos := Vector2((float(isl1["min_x"]) + float(isl1["max_x"])) * 0.5, (float(isl1["min_z"]) + float(isl1["max_z"])) * 0.5)
	var h1: String = GameData.HERO_IDS[p1_hero_idx]
	var h2: String = GameData.HERO_IDS[p2_hero_idx]
	state["players"].append(_make_player(1, h1, p1_pos.x, p1_pos.y, 1.0))
	if is_two_player:
		state["players"].append(_make_player(2, h2, p2_pos.x, p2_pos.y, -1.0))

	# Build 4-Rune Summoning Altar 3D Previews
	var slots: Array = st["altar_slots"]
	for i in range(min(slots.size(), selected_deck.size())):
		var kind: String = String(selected_deck[i])
		var spos: Vector3 = slots[i]
		var prev: Node3D = ModelFactory.create_critter_node(kind)
		prev.scale = Vector3.ONE * 0.52
		prev.position = Vector3(spos.x, 0.42, spos.z)
		var bar = prev.get_node_or_null("Bar")
		if bar:
			bar.visible = false
		var tag = prev.get_node_or_null("Tag")
		if tag:
			tag.visible = false
		altar_preview_root.add_child(prev)
		var meta: Dictionary = GameData.get_critter(kind)
		var lbl: Label3D = ModelFactory.make_label3d("%s %dG" % [String(meta["short"]), int(meta["cost"])], Color(1.0, 0.85, 0.35), Color(0.14, 0.08, 0.2), 0.0072)
		lbl.position = Vector3(spos.x, 1.55, spos.z)
		altar_preview_root.add_child(lbl)
		state["altar_previews"].append({"idx": i, "kind": kind, "node": prev, "label": lbl})

	# Place starter turret on Pad 0
	var starter_kind: String = String(selected_deck[0])
	for k in selected_deck:
		if not bool(GameData.get_critter(String(k)).get("is_roadblock", false)):
			starter_kind = String(k)
			break
	var is_rb: bool = bool(GameData.get_critter(starter_kind).get("is_roadblock", false))
	var pad0: Dictionary = st["road_pads"][0] if is_rb else st["turret_pads"][0]
	var p0v: Vector3 = pad0["pos"]
	state["critters"].append(_make_critter(starter_kind, p0v.x, p0v.z, String(pad0["id"]), 0))

	_prepare_wave(0)
	for m in [modal_upgrade, modal_pause, modal_end, modal_heroes, modal_coop]:
		m.visible = false
	_show_screen("play")
	_update_hud()
	SoundFX.play("bell")


func _prepare_wave(idx: int) -> void:
	state["wave_index"] = idx
	state["wave_timer"] = 0.0
	var w: Dictionary = state["stage"]["waves"][idx]
	var list: Array = []
	for grp in w["groups"]:
		var cnt: int = int(grp["count"])
		var iv: float = float(grp["interval"])
		var dly: float = float(grp["delay"])
		var lane_spec: String = String(grp["lane"])
		for i in range(cnt):
			var ln: String = lane_spec
			if ln == "both":
				ln = "top" if i % 2 == 0 else "bot"
			list.append({"t": dly + float(i) * iv, "lane": ln, "kind": String(grp["type"])})
	state["wave_spawns"] = list
	var flags: Array = []
	flags.resize(list.size())
	flags.fill(false)
	state["spawned_flags"] = flags
	_show_wave_banner("第 %d / %d 波 · %s" % [idx + 1, state["stage"]["waves"].size(), String(w["title"])], String(w["banner"]))


func _make_player(id: int, hid: String, x: float, z: float, fx: float) -> Dictionary:
	var meta: Dictionary = GameData.get_hero(hid)
	var node: Node3D = ModelFactory.create_hero_node(hid, id)
	node.position = Vector3(x, 0.0, z)
	entities_root.add_child(node)
	return {
		"id": id, "hero_id": hid,
		"name": "P%d·%s" % [id, String(meta["short"])],
		"x": x, "z": z, "fx": fx, "fz": 0.01,
		"glide_vx": 0.0, "glide_vz": 0.0, "moving": false,
		"holding": null,
		"carried_by_teammate": 0,
		"launch_fly": null,
		"pouch": "", "pouch_cook": 0.0,
		"swing_anim": 0.0, "stun_timer": 0.0,
		"sk1_cd": 0.0, "ult_cd": 0.0,
		"awake_timer": 0.0, "sleep_timer": 0.0, "snore_tick": 0.0, "zen_tick": 0.0,
		"rage_timer": 0.0, "boost_timer": 0.0, "boost_mult": 1.0,
		"hop_arc": 0.0, "swimming": false, "was_in_chasm": false,
		"node": node
	}


func _make_critter(kind: String, x: float, z: float, pad_id: String, spent_gold: int) -> Dictionary:
	var meta: Dictionary = GameData.get_critter(kind)
	var node: Node3D = ModelFactory.create_critter_node(kind)
	node.position = Vector3(x, 0.0, z)
	entities_root.add_child(node)
	var c := {
		"id": next_id, "kind": kind, "level": 1,
		"x": x, "z": z, "pad_id": pad_id, "spent_gold": spent_gold,
		"is_heavy": bool(meta.get("heavy", false)),
		"carried_by": "", "stolen_by": "",
		"cooldown": 0.0, "recoil": 0.0, "aim_yaw": 0.0,
		"aim_charge": 0.0, "combo_powered": false,
		"on_fire": false, "frozen_timer": 0.0,
		"node": node
	}
	next_id += 1
	if kind == "dragon":
		c["charges"] = int(meta["raw_charges"][0])
		c["max_ammo"] = int(meta["fried_charges"][0])
		c["charge_type"] = "raw_chili"
		c["heat"] = 0.0
		c["overheated"] = false
	elif kind == "turtle":
		c["hp"] = float(meta["max_hp"][0])
		c["max_hp"] = float(meta["max_hp"][0])
		c["grumpy"] = false
	elif kind == "slime":
		c["element"] = "frost"
		c["ammo"] = int(meta["max_ammo"][0])
		c["max_ammo"] = int(meta["max_ammo"][0])
	else:
		c["ammo"] = int(meta["max_ammo"][0])
		c["max_ammo"] = int(meta["max_ammo"][0])
		c["spicy_timer"] = 0.0
	return c


func _is_critter_loaded(c: Dictionary) -> bool:
	var k: String = String(c["kind"])
	if k == "turtle":
		return false
	if k == "dragon":
		return int(c.get("charges", 0)) > 0
	return int(c.get("ammo", 0)) > 0


func _sync_player_hold_visual(p: Dictionary) -> void:
	var node: Node3D = p["node"]
	var awake = node.get_node_or_null("AwakeGroup")
	if not awake:
		return
	var hold_anchor = awake.get_node_or_null("HoldAnchor")
	if hold_anchor:
		_clear_children(hold_anchor)
		if p["holding"] is Dictionary and String(p["holding"].get("type", "")) == "item":
			var it_node: Node3D = ModelFactory.create_item_node(String(p["holding"]["kind"]))
			it_node.scale = Vector3.ONE * 1.05
			hold_anchor.add_child(it_node)
	var pouch_anchor = awake.get_node_or_null("PouchAnchor")
	if pouch_anchor:
		_clear_children(pouch_anchor)
		if String(p.get("pouch", "")) != "":
			var pn: Node3D = ModelFactory.create_item_node(String(p["pouch"]))
			pn.scale = Vector3.ONE * 0.68
			pouch_anchor.add_child(pn)


func _spawn_ground_item(kind: String, x: float, z: float, relay_owner: int = 0) -> void:
	var pt: Vector2 = _clamp_to_nearest_island(x, z, 0.7)
	var node: Node3D = ModelFactory.create_item_node(kind)
	node.position = Vector3(pt.x, 0.10, pt.y)
	entities_root.add_child(node)
	state["loose_items"].append({
		"id": next_id, "kind": kind, "x": pt.x, "z": pt.y,
		"relay_owner": relay_owner, "relay_timer": 1.8 if relay_owner > 0 else 0.0,
		"node": node
	})
	next_id += 1


func _remove_ground_item(it: Dictionary) -> void:
	if is_instance_valid(it.get("node")):
		it["node"].queue_free()
	state["loose_items"].erase(it)


func _count_critter(kind: String) -> int:
	var cnt: int = 0
	for c in state["critters"]:
		if String(c["kind"]) == kind:
			cnt += 1
	return cnt


func _get_summon_cost(kind: String) -> int:
	var meta: Dictionary = GameData.get_critter(kind)
	var owned: int = _count_critter(kind)
	if owned >= int(meta["cap"]):
		return -1
	var mult: float = 1.0 if owned == 0 else 1.45
	return int(round(float(meta["cost"]) * mult * float(state["mods"]["cost_mult"])))


func _get_upgrade_cost(c: Dictionary) -> int:
	if int(c["level"]) >= 3 or String(c["carried_by"]) != "" or String(c["stolen_by"]) != "" or String(c["pad_id"]) == "":
		return 0
	var meta: Dictionary = GameData.get_critter(String(c["kind"]))
	return int(round(float(meta["upgrade_costs"][int(c["level"]) - 1]) * float(state["mods"]["cost_mult"])))


func _award_xp(p: Dictionary, amt: int) -> void:
	var res: Dictionary = GameData.grant_hero_xp(String(p["hero_id"]), amt)
	if bool(res.get("leveled_up", false)):
		SoundFX.play("levelup")
		_spawn_particles(float(p["x"]), float(p["z"]), Color(1.0, 0.85, 0.35), 16)
		_add_floater(float(p["x"]), float(p["z"]), "⭐ %s 升至 Lv.%d! +2 技能点" % [String(p["name"]), int(res.get("new_level", 1))], Color(1.0, 0.85, 0.35), 18)


# ==============================================================================
# FLOATING TEXT & 3D VFX
# ==============================================================================
func _add_floater(x: float, z: float, text: String, col: Color = Color(1.0, 0.96, 0.88), font_sz: int = 16) -> void:
	if state.is_empty():
		return
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.08, 0.20, 1.0))
	lbl.add_theme_constant_override("outline_size", 5)
	floaters_container.add_child(lbl)
	state["floaters"].append({"x": x, "y": 1.85, "z": z, "label": lbl, "life": 1.35, "max_life": 1.35})


func _spawn_particles(x: float, z: float, col: Color, count: int = 10) -> void:
	if state.is_empty():
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.7
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sm := SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.22
	sm.radial_segments = 6
	sm.rings = 4
	for i in range(count):
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = mat
		mi.position = Vector3(x, 0.55 + randf() * 0.4, z)
		vfx_root.add_child(mi)
		var ang: float = randf() * TAU
		var spd: float = randf_range(1.6, 4.8)
		state["particles"].append({
			"node": mi,
			"vx": cos(ang) * spd, "vy": randf_range(2.2, 5.2), "vz": sin(ang) * spd,
			"life": randf_range(0.35, 0.7), "max_life": 0.7
		})


func _spawn_shock_ring(x: float, z: float, max_r: float, col: Color, dur: float = 0.45) -> void:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.78
	tm.outer_radius = 1.0
	mi.mesh = tm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.2
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat
	mi.position = Vector3(x, 0.16, z)
	mi.scale = Vector3(0.4, 0.25, 0.4)
	vfx_root.add_child(mi)
	state["fx_rings"].append({"node": mi, "mat": mat, "max_r": max_r, "life": dur, "max_life": dur})


func _spawn_lightning_bolt(x: float, z: float, col: Color = Color(1.0, 0.85, 0.35)) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.14
	cm.bottom_radius = 0.28
	cm.height = 12.0
	mi.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat
	mi.position = Vector3(x, 6.0, z)
	vfx_root.add_child(mi)
	state["fx_bolts"].append({"node": mi, "mat": mat, "life": 0.36, "max_life": 0.36})


func _show_wave_banner(title: String, sub: String) -> void:
	lbl_wb_title.text = title
	lbl_wb_sub.text = sub
	panel_wave_banner.visible = true
	if not state.is_empty():
		state["banner_timer"] = 4.8


# ==============================================================================
# CO-OP CORE MECHANICS (RELAY CATCH, HEAVY 2P LIFT, TWIN BELLS, DUAL HERO ULT!)
# ==============================================================================
func _trigger_relay_catch(catcher: Dictionary, orig_kind: String) -> String:
	SoundFX.play("relay_combo")
	var coop: Dictionary = state["coop"]
	coop["relay_count"] = int(coop["relay_count"]) + 1
	coop["synergy_score"] = int(coop["synergy_score"]) + 25
	_spawn_particles(float(catcher["x"]), float(catcher["z"]), Color(1.0, 0.85, 0.30), 18)
	_spawn_shock_ring(float(catcher["x"]), float(catcher["z"]), 2.6, Color(0.30, 0.80, 1.0), 0.42)
	_add_floater(float(catcher["x"]), float(catcher["z"]), "🌟 双人接力合体弹!! (破盾2.6×)", Color(1.0, 0.85, 0.30), 18)
	if float(state["time_freeze_timer"]) > 0.0:
		_spawn_ground_item("combo_core", float(catcher["x"]) + 0.7, float(catcher["z"]))
		_add_floater(float(catcher["x"]), float(catcher["z"]) - 0.6, "⏱️ 怀表双倍合体弹!", Color(0.88, 0.68, 1.0), 15)
	return "combo_core"


func _try_heavy_lift(p: Dictionary, c: Dictionary) -> void:
	var coop: Dictionary = state["coop"]
	# Release if currently carrying together
	if coop["heavy_carrier"] is Dictionary:
		var hc: Dictionary = coop["heavy_carrier"]
		var cr: Dictionary = hc["critter"]
		var p1: Dictionary = state["players"][0]
		var p2: Dictionary = state["players"][1]
		var mx: float = (float(p1["x"]) + float(p2["x"])) * 0.5
		var mz: float = (float(p1["z"]) + float(p2["z"])) * 0.5
		var best_pad: Dictionary = {}
		var best_d: float = 3.2
		for pad in state["stage"]["turret_pads"]:
			var occupied: bool = false
			for o in state["critters"]:
				if o != cr and String(o["pad_id"]) == String(pad["id"]):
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
			cr["pad_id"] = String(best_pad["id"])
			_add_floater(pv.x, pv.z, "🔥 双人重炮就位!", Color(0.50, 0.93, 0.60), 17)
		else:
			var pt: Vector2 = _clamp_to_nearest_island(mx, mz, 0.8)
			cr["x"] = pt.x
			cr["z"] = pt.y
			cr["pad_id"] = ""
		cr["carried_by"] = ""
		p1["holding"] = null
		p2["holding"] = null
		coop["heavy_carrier"] = null
		SoundFX.play("drop")
		return

	# Check if partner is already waiting on THIS heavy turret!
	if coop["heavy_waiting"] is Dictionary:
		var hw: Dictionary = coop["heavy_waiting"]
		if int(hw["critter_id"]) == int(c["id"]) and int(hw["player_id"]) != int(p["id"]):
			var mate: Dictionary = {}
			for pl in state["players"]:
				if int(pl["id"]) == int(hw["player_id"]):
					mate = pl
					break
			if not mate.is_empty() and Vector2(float(mate["x"]), float(mate["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 3.6:
				coop["heavy_waiting"] = null
				coop["heavy_carrier"] = {"critter": c, "p1_id": int(mate["id"]), "p2_id": int(p["id"])}
				coop["synergy_score"] = int(coop["synergy_score"]) + 20
				c["carried_by"] = "coop"
				c["pad_id"] = ""
				mate["holding"] = {"type": "heavy_coop", "ref": c}
				p["holding"] = {"type": "heavy_coop", "ref": c}
				SoundFX.play("heavy_link")
				_spawn_particles(float(c["x"]), float(c["z"]), Color(1.0, 0.85, 0.30), 18)
				_add_floater(float(c["x"]), float(c["z"]), "🤝 双人合抬成功! 一起搬去新塔位!", Color(1.0, 0.85, 0.30), 18)
				return

	# Start waiting for partner
	coop["heavy_waiting"] = {"critter_id": int(c["id"]), "player_id": int(p["id"]), "timer": 4.5, "x": float(c["x"]), "z": float(c["z"])}
	SoundFX.play("alert")
	_add_floater(float(c["x"]), float(c["z"]), "🤝 太重了! 快叫队友按 F/K 一起来抬!", Color(1.0, 0.82, 0.32), 16)


func _try_ring_bell(p: Dictionary, side: String, pos: Vector3) -> void:
	var coop: Dictionary = state["coop"]
	if side == "left":
		coop["bell_left_timer"] = 2.8
	else:
		coop["bell_right_timer"] = 2.8
	SoundFX.play("bell")
	_spawn_shock_ring(pos.x, pos.z, 3.2, Color(1.0, 0.85, 0.35), 0.4)

	var both: bool = float(coop["bell_left_timer"]) > 0.0 and float(coop["bell_right_timer"]) > 0.0
	if both or bool(state["is_solo"]):
		coop["bell_left_timer"] = 0.0
		coop["bell_right_timer"] = 0.0
		coop["sync_breaks"] = int(coop["sync_breaks"]) + 1
		coop["synergy_score"] = int(coop["synergy_score"]) + (50 if both else 20)
		SoundFX.play("coop_bell_sync")
		state["shake"] = 0.55
		_spawn_shock_ring(0.0, 0.0, 20.0, Color(1.0, 0.85, 0.30), 0.75)
		var shield_mult: float = 1.0 if both else 0.5
		for e in state["enemies"]:
			e["stun_timer"] = maxf(float(e["stun_timer"]), 3.5 if both else 2.0)
			if bool(e["is_boss"]) and float(e["coop_shield_hp"]) > 0.0:
				e["coop_shield_hp"] = maxf(0.0, float(e["coop_shield_hp"]) - float(e["coop_shield_max"]) * shield_mult)
				if float(e["coop_shield_hp"]) <= 0.0:
					e["vuln_timer"] = 6.5
		var reward: int = 50 if both else 25
		state["gold"] = int(state["gold"]) + reward
		_add_floater(0.0, 0.0, "🔔 双钟共鸣震荡!! 粉碎 Boss 护盾 + 暴击易伤 +%dG!" % reward if both else "🔔 单人敲钟(削弱50%护盾 · 双人可秒破!)", Color(1.0, 0.88, 0.32), 21)
	else:
		_add_floater(pos.x, pos.z, "🔔 已敲响! 队友 2.8s 内快敲另一侧钟楼!", Color(1.0, 0.88, 0.32), 16)


func _register_dual_skill(p: Dictionary) -> void:
	var coop: Dictionary = state["coop"]
	var now: float = float(state["time"])
	if int(p["id"]) == 1:
		coop["p1_skill_time"] = now
	else:
		coop["p2_skill_time"] = now
	if float(coop["dual_combo_cd"]) <= 0.0 and absf(float(coop["p1_skill_time"]) - float(coop["p2_skill_time"])) <= 2.6:
		coop["dual_combo_cd"] = 12.0
		coop["dual_ults"] = int(coop["dual_ults"]) + 1
		coop["synergy_score"] = int(coop["synergy_score"]) + 60
		SoundFX.play("dual_ultimate")
		state["shake"] = 0.60
		_spawn_shock_ring(0.0, 0.0, 22.0, Color(1.0, 0.45, 0.72), 0.85)
		_add_floater(0.0, 0.0, "🌈 双雄合击·虹光天罚!! 全屏真伤 + 破盾 + 幼龙+1HP!", Color(1.0, 0.85, 0.32), 23)
		state["base_hp"] = mini(int(state["max_base_hp"]), int(state["base_hp"]) + 1)
		for e in state["enemies"]:
			_apply_damage(e, 190.0, {"is_combo_ammo": true, "is_hero_skill": true, "armor_bypass": 1.0})
			e["stun_timer"] = maxf(float(e["stun_timer"]), 2.2)


# ==============================================================================
# HERO SKILLS (Q/U & R/O)
# ==============================================================================
func _find_most_dangerous_enemy() -> Dictionary:
	var best: Dictionary = {}
	var best_sc: float = -1e9
	for e in state["enemies"]:
		var sc: float = (5000.0 if e["carrying_critter"] != null else 0.0) + (800.0 if bool(e["is_boss"]) else 0.0) + float(e["x"]) * 20.0
		if sc > best_sc:
			best_sc = sc
			best = e
	return best


func _do_hero_active(p: Dictionary) -> void:
	if float(p["stun_timer"]) > 0.0 or float(p["sleep_timer"]) > 0.0 or int(p["carried_by_teammate"]) > 0:
		if float(p["sleep_timer"]) > 0.0:
			_add_floater(float(p["x"]), float(p["z"]), "💤 考拉睡着中! 快叫队友拍醒!", Color(1.0, 0.70, 0.78), 15)
		return
	if float(p["sk1_cd"]) > 0.0:
		return

	_register_dual_skill(p)
	var hid: String = String(p["hero_id"])
	if hid == "koala":
		var lv: int = maxi(1, GameData.get_skill_lv("koala", "lightning"))
		var dmg: float = [125.0, 190.0, 275.0][lv - 1] * (1.6 if float(p["rage_timer"]) > 0.0 else 1.0)
		var target: Dictionary = _find_most_dangerous_enemy()
		if target.is_empty():
			return
		p["sk1_cd"] = 8.0
		state["shake"] = 0.30
		SoundFX.play("thunder")
		_spawn_lightning_bolt(float(target["x"]), float(target["z"]), Color(1.0, 0.85, 0.35))
		_spawn_shock_ring(float(target["x"]), float(target["z"]), 3.6, Color(1.0, 0.85, 0.35), 0.42)
		_add_floater(float(target["x"]), float(target["z"]), "⚡ 桉树天雷! -%d" % int(dmg), Color(1.0, 0.85, 0.35), 19)
		for e in state["enemies"]:
			if Vector2(float(target["x"]), float(target["z"])).distance_to(Vector2(float(e["x"]), float(e["z"]))) <= 3.6:
				_apply_damage(e, dmg, {"is_hero_skill": true, "armor_bypass": 1.0})
				e["stun_timer"] = maxf(float(e["stun_timer"]), 2.0 + float(lv) * 0.4)
				if e["carrying_critter"] != null:
					_rescue_critter(e["carrying_critter"], p)
					e["carrying_critter"] = null
	elif hid == "kangaroo":
		var lv: int = maxi(1, GameData.get_skill_lv("kangaroo", "uppercut"))
		var dmg: float = [90.0, 135.0, 195.0][lv - 1]
		p["sk1_cd"] = 7.0
		p["swing_anim"] = 0.30
		state["shake"] = 0.25
		SoundFX.play("punch")
		_spawn_shock_ring(float(p["x"]) + float(p["fx"]) * 1.4, float(p["z"]) + float(p["fz"]) * 1.4, 5.2, Color(1.0, 0.36, 0.22), 0.38)
		for e in state["enemies"]:
			if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(e["x"]), float(e["z"]))) <= 5.8:
				_apply_damage(e, dmg, {"is_hero_skill": true, "armor_bypass": 0.75})
				e["stun_timer"] = maxf(float(e["stun_timer"]), 1.8 + float(lv) * 0.5)
				if not bool(e["fleeing"]):
					e["x"] = maxf(-16.0, float(e["x"]) - 2.4)
				if e["carrying_critter"] != null:
					_rescue_critter(e["carrying_critter"], p)
					e["carrying_critter"] = null
		_add_floater(float(p["x"]), float(p["z"]), "🥊 隔栏重拳轰飞!", Color(1.0, 0.50, 0.32), 17)
	elif hid == "rabbit":
		if state["enemies"].is_empty():
			return
		var lv: int = maxi(1, GameData.get_skill_lv("rabbit", "carrots"))
		var count: int = [4, 6, 9][lv - 1]
		var dmg: float = [45.0, 62.0, 82.0][lv - 1]
		p["sk1_cd"] = 7.0
		SoundFX.play("magic")
		for i in range(count):
			var t: Dictionary = state["enemies"][i % state["enemies"].size()]
			_spawn_projectile("carrot", float(p["x"]), float(p["z"]), t, dmg, {"speed": 18.0, "armor_bypass": 0.65, "is_hero_skill": true, "bounty_mark": true})
		_add_floater(float(p["x"]), float(p["z"]), "🥕 追踪胡萝卜 ×%d!" % count, Color(1.0, 0.65, 0.16), 17)
	elif hid == "capybara":
		var lv: int = maxi(1, GameData.get_skill_lv("capybara", "zen_tea"))
		var r: float = [6.2, 7.6, 9.2][lv - 1]
		var dmg: float = [78.0, 120.0, 175.0][lv - 1]
		p["sk1_cd"] = 8.0
		SoundFX.play("bell")
		_spawn_shock_ring(float(p["x"]), float(p["z"]), r, Color(1.0, 0.85, 0.35), 0.5)
		for c in state["critters"]:
			if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) <= r:
				c["on_fire"] = false
				c["frozen_timer"] = 0.0
				if String(c["kind"]) == "dragon":
					c["overheated"] = false
					c["heat"] = 0.0
				elif String(c["kind"]) == "turtle":
					c["hp"] = minf(float(c["max_hp"]), float(c["hp"]) + float(c["max_hp"]) * 0.35)
					c["grumpy"] = false
		for w in state["woks"]:
			if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(w["x"]), float(w["z"]))) <= r:
				w["on_fire"] = false
				w["frozen_timer"] = 0.0
		for e in state["enemies"]:
			if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(e["x"]), float(e["z"]))) <= r:
				_apply_damage(e, dmg, {"is_hero_skill": true, "armor_bypass": 1.0})
				e["slow_timer"] = maxf(float(e["slow_timer"]), 4.5)
				e["slow_amt"] = maxf(float(e["slow_amt"]), 0.52)
		_add_floater(float(p["x"]), float(p["z"]), "🍊 头顶橘子禅波! 灭火破冰+减速!", Color(1.0, 0.85, 0.35), 17)
	elif hid == "platypus":
		if state["enemies"].is_empty():
			return
		var lv: int = maxi(1, GameData.get_skill_lv("platypus", "venom_dart"))
		var count: int = [3, 4, 6][lv - 1]
		var dmg: float = [60.0, 85.0, 112.0][lv - 1]
		p["sk1_cd"] = 6.5
		SoundFX.play("magic")
		for i in range(count):
			var t: Dictionary = state["enemies"][i % state["enemies"].size()]
			_spawn_projectile("venom_dart", float(p["x"]), float(p["z"]), t, dmg, {"speed": 19.0, "armor_bypass": 1.0, "apply_acid": true, "status_dur": 5.5, "is_hero_skill": true})
		_add_floater(float(p["x"]), float(p["z"]), "🦆 剧毒飞镖 ×%d! 融甲破防!" % count, Color(0.18, 0.88, 0.78), 17)
	_award_xp(p, 9)


func _do_hero_ult(p: Dictionary) -> void:
	if float(p["stun_timer"]) > 0.0 or float(p["sleep_timer"]) > 0.0 or float(p["ult_cd"]) > 0.0 or int(p["carried_by_teammate"]) > 0:
		return
	var hid: String = String(p["hero_id"])
	var meta: Dictionary = GameData.get_hero(hid)
	var ult_id: String = String(meta["skills"][4]["id"])
	var lv: int = GameData.get_skill_lv(hid, ult_id)
	if lv <= 0:
		_add_floater(float(p["x"]), float(p["z"]), "先点【⭐ 技能加点】解锁必杀技!", Color(1.0, 0.85, 0.35), 14)
		return

	if hid == "koala":
		var t: Dictionary = _find_most_dangerous_enemy()
		if t.is_empty():
			return
		p["ult_cd"] = 22.0
		state["shake"] = 0.42
		SoundFX.play("boom_big")
		var dmg: float = [210.0, 300.0, 410.0][lv - 1]
		var dur: float = [4.5, 6.0, 7.5][lv - 1]
		var tree := Node3D.new()
		tree.position = Vector3(float(t["x"]), 0.0, float(t["z"]))
		ModelFactory.add_mesh(tree, CylinderMesh.new(), ModelFactory.make_toon_mat(Color(0.55, 0.34, 0.16), {"outline": true}), Vector3(0, 0.7, 0), Vector3.ZERO, Vector3(0.45, 0.7, 0.45))
		ModelFactory.add_mesh(tree, SphereMesh.new(), ModelFactory.make_toon_mat(Color(0.25, 0.65, 0.42), {"outline": true}), Vector3(0, 1.85, 0), Vector3.ZERO, Vector3(1.8, 1.5, 1.8))
		vfx_root.add_child(tree)
		state["trees"].append({"x": float(t["x"]), "z": float(t["z"]), "life": dur, "node": tree})
		_spawn_shock_ring(float(t["x"]), float(t["z"]), 4.4, Color(0.50, 0.93, 0.60), 0.5)
		for e in state["enemies"]:
			if Vector2(float(t["x"]), float(t["z"])).distance_to(Vector2(float(e["x"]), float(e["z"]))) <= 4.4:
				_apply_damage(e, dmg, {"is_hero_skill": true, "armor_bypass": 1.0})
				e["stun_timer"] = maxf(float(e["stun_timer"]), 2.0)
		_add_floater(float(t["x"]), float(t["z"]), "🌳 巨型桉树降临! 卡路 %.1fs" % dur, Color(0.50, 0.93, 0.60), 19)
	elif hid == "kangaroo":
		if state["enemies"].is_empty():
			return
		p["ult_cd"] = 20.0
		SoundFX.play("punch")
		state["shake"] = 0.35
		var count: int = [6, 9, 12][lv - 1]
		var dmg: float = [58.0, 76.0, 96.0][lv - 1]
		for i in range(count):
			var t: Dictionary = state["enemies"][i % state["enemies"].size()]
			_spawn_projectile("glove", float(p["x"]), float(p["z"]), t, dmg, {"speed": 19.0, "aoe": 1.8, "armor_bypass": 1.0, "knockback": 1.8, "is_hero_skill": true})
		_add_floater(float(p["x"]), float(p["z"]), "🥊 拳王风暴 ×%d!!" % count, Color(1.0, 0.36, 0.22), 19)
	elif hid == "rabbit":
		p["ult_cd"] = 24.0
		var dur: float = [4.5, 6.0, 7.5][lv - 1]
		state["time_freeze_timer"] = maxf(float(state["time_freeze_timer"]), dur)
		SoundFX.play("clock")
		_spawn_shock_ring(float(p["x"]), float(p["z"]), 18.0, Color(1.0, 0.85, 0.35), 0.7)
		_add_floater(0.0, 0.0, "⏱️ 爱丽丝怀表 %.1fs! 接力双倍出🌟合体弹!" % dur, Color(1.0, 0.85, 0.35), 20)
	elif hid == "capybara":
		p["ult_cd"] = 24.0
		var dur: float = [5.5, 7.0, 8.5][lv - 1]
		state["zen_domain_timer"] = maxf(float(state["zen_domain_timer"]), dur)
		state["zen_domain_dps"] = [0.0, 32.0, 56.0][lv - 1]
		SoundFX.play("win")
		_spawn_shock_ring(0.0, 0.0, 18.0, Color(0.50, 0.93, 0.60), 0.75)
		for c in state["critters"]:
			c["on_fire"] = false
			c["frozen_timer"] = 0.0
			if String(c["kind"]) == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		for w in state["woks"]:
			w["on_fire"] = false
			w["frozen_timer"] = 0.0
		_add_floater(0.0, 0.0, "🦫 绝对情绪稳定领域 %.1fs! 全图免疫+攻速+45%!" % dur, Color(0.50, 0.93, 0.60), 20)
	elif hid == "platypus":
		p["ult_cd"] = 21.0
		SoundFX.play("boom_big")
		state["shake"] = 0.35
		for c in state["critters"]:
			c["on_fire"] = false
			if String(c["kind"]) == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		for w in state["woks"]:
			w["on_fire"] = false
		var count: int = [5, 7, 9][lv - 1]
		var dmg: float = [110.0, 150.0, 200.0][lv - 1]
		if not state["enemies"].is_empty():
			for i in range(count):
				var t: Dictionary = state["enemies"][i % state["enemies"].size()]
				_spawn_projectile("venom_bomb", float(p["x"]), float(p["z"]), t, dmg, {"speed": 16.0, "aoe": 3.2, "armor_bypass": 1.0, "apply_acid": true, "status_dur": 6.0, "is_hero_skill": true})
		_add_floater(0.0, 0.0, "🦆 特工毒水空投 ×%d!! 全图灭火+剧毒轰炸!" % count, Color(0.18, 0.88, 0.78), 20)
	_award_xp(p, 15)


# ==============================================================================
# GRAB / DROP / THROW / INTERACT
# ==============================================================================
func _try_rabbit_dup(p: Dictionary, kind: String) -> void:
	if String(p["hero_id"]) != "rabbit":
		return
	var prob: float = [0.25, 0.45, 0.65, 0.85][GameData.get_skill_lv("rabbit", "hattrick")]
	if randf() < prob:
		_spawn_ground_item(kind, float(p["x"]) + randf_range(-0.8, 0.8), float(p["z"]) + randf_range(-0.8, 0.8))
		SoundFX.play("magic")
		_add_floater(float(p["x"]), float(p["z"]), "🎩 买一送一!", Color(0.88, 0.68, 1.0), 15)


func _pop_pouch(p: Dictionary) -> void:
	if String(p["hero_id"]) == "kangaroo" and p["holding"] == null and String(p["pouch"]) != "":
		p["holding"] = {"type": "item", "kind": String(p["pouch"])}
		p["pouch"] = ""
		p["pouch_cook"] = 0.0
		_sync_player_hold_visual(p)


func _do_pick_drop(p: Dictionary) -> void:
	if float(p["stun_timer"]) > 0.0 or float(p["sleep_timer"]) > 0.0 or int(p["carried_by_teammate"]) > 0 or p["launch_fly"] != null:
		return

	if p["holding"] is Dictionary and String(p["holding"].get("type", "")) == "heavy_coop":
		_try_heavy_lift(p, p["holding"]["ref"])
		return

	if p["holding"] is Dictionary and String(p["holding"].get("type", "")) == "teammate":
		var mate: Dictionary = p["holding"]["ref"]
		mate["carried_by_teammate"] = 0
		var pt: Vector2 = _clamp_to_nearest_island(float(p["x"]) + float(p["fx"]), float(p["z"]) + float(p["fz"]), 0.6)
		mate["x"] = pt.x
		mate["z"] = pt.y
		p["holding"] = null
		SoundFX.play("drop")
		return

	if p["holding"] == null:
		# 1. Cooked Wok
		for w in state["woks"]:
			if String(w["item"]) == "fried_chili" and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(w["x"]), float(w["z"]))) < 2.2:
				p["holding"] = {"type": "item", "kind": "fried_chili"}
				w["item"] = ""
				w["progress"] = 0.0
				SoundFX.play("pick")
				_sync_player_hold_visual(p)
				_try_rabbit_dup(p, "fried_chili")
				return
		# 2. Ground item (with 1.8s Relay Catch Combo Core!)
		var best_it: Dictionary = {}
		var best_d: float = 2.1
		for it in state["loose_items"]:
			var d: float = Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(it["x"]), float(it["z"])))
			if d < best_d:
				best_d = d
				best_it = it
		if not best_it.is_empty():
			var kind: String = String(best_it["kind"])
			if int(best_it["relay_owner"]) > 0 and int(best_it["relay_owner"]) != int(p["id"]) and float(best_it["relay_timer"]) > 0.0:
				kind = _trigger_relay_catch(p, kind)
			else:
				SoundFX.play("pick")
			p["holding"] = {"type": "item", "kind": kind}
			_remove_ground_item(best_it)
			_sync_player_hold_visual(p)
			return
		# 3. Dispenser Crate / Ice Well
		for st_def in state["stage"]["stations"]:
			var stype: String = String(st_def["type"])
			if stype in ["berry_box", "chili_box", "water_well"]:
				var sp: Vector3 = st_def["pos"]
				if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(sp.x, sp.z)) < 2.3:
					var gives: String = "raw_berry" if stype == "berry_box" else ("raw_chili" if stype == "chili_box" else "ice_water")
					p["holding"] = {"type": "item", "kind": gives}
					SoundFX.play("pick")
					_sync_player_hold_visual(p)
					if gives != "ice_water":
						_try_rabbit_dup(p, gives)
					return
		# 4. Critter (Light 1P or Heavy 2P Twin-Lift!)
		var best_c: Dictionary = {}
		var best_cd: float = 3.4
		for c in state["critters"]:
			if String(c["carried_by"]) != "" or String(c["stolen_by"]) != "":
				continue
			var reach: float = 3.5 if String(c["kind"]) == "turtle" else 2.3
			var d: float = Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(c["x"]), float(c["z"])))
			if d < reach and d < best_cd:
				best_cd = d
				best_c = c
		if not best_c.is_empty():
			if bool(best_c["is_heavy"]) and not bool(state["is_solo"]):
				_try_heavy_lift(p, best_c)
				return
			best_c["carried_by"] = str(p["id"])
			best_c["pad_id"] = ""
			p["holding"] = {"type": "critter", "ref": best_c}
			SoundFX.play("pick")
			_add_floater(float(p["x"]), float(p["z"]), "抱起魔兽!", Color(1.0, 0.85, 0.35), 14)
			return
		# 5. Teammate interaction (Wake Koala OR Kangaroo Scoop!)
		for mate in state["players"]:
			if mate == p or int(mate["carried_by_teammate"]) > 0 or mate["launch_fly"] != null:
				continue
			if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(mate["x"]), float(mate["z"]))) < 2.1:
				if float(mate["sleep_timer"]) > 0.0:
					_wake_koala_coop(mate, p)
					return
				if String(p["hero_id"]) == "kangaroo":
					mate["carried_by_teammate"] = int(p["id"])
					p["holding"] = {"type": "teammate", "ref": mate}
					SoundFX.play("pick")
					_add_floater(float(p["x"]), float(p["z"]), "🦘 抱起队友! 按G/L发射过河!", Color(1.0, 0.85, 0.35), 16)
					return
		return

	# HOLDING ITEM
	if p["holding"] is Dictionary and String(p["holding"]["type"]) == "item":
		var kind: String = String(p["holding"]["kind"])
		var fx_p: float = float(p["x"]) + float(p["fx"]) * 0.9
		var fz_p: float = float(p["z"]) + float(p["fz"]) * 0.9
		if kind == "ice_water":
			var did_cool: bool = _splash_water(fx_p, fz_p)
			if did_cool:
				p["holding"] = null
				_sync_player_hold_visual(p)
				_pop_pouch(p)
				return
		if kind == "raw_chili":
			for w in state["woks"]:
				if String(w["item"]) == "" and not bool(w["on_fire"]) and float(w["frozen_timer"]) <= 0.0 \
				and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(w["x"]), float(w["z"]))) < 2.2:
					w["item"] = "raw_chili"
					w["progress"] = 0.0
					w["cook_boost"] = 1.35 + GameData.get_skill_value("koala", "slowcook", 0.0) if String(p["hero_id"]) == "koala" else 1.0
					p["holding"] = null
					_sync_player_hold_visual(p)
					SoundFX.play("sizzle")
					_add_floater(float(w["x"]), float(w["z"]), "🔥 下锅爆炒!", Color(1.0, 0.62, 0.16), 14)
					_pop_pouch(p)
					return
		var fres: int = _try_feed_nearby(fx_p, fz_p, kind, 2.7, p)
		if fres == 1:
			p["holding"] = null
			_sync_player_hold_visual(p)
			_pop_pouch(p)
			return
		if fres == 2:
			return
		_spawn_ground_item(kind, fx_p, fz_p)
		p["holding"] = null
		_sync_player_hold_visual(p)
		SoundFX.play("drop")
		_pop_pouch(p)
		return

	# HOLDING LIGHT CRITTER
	if p["holding"] is Dictionary and String(p["holding"]["type"]) == "critter":
		var c: Dictionary = p["holding"]["ref"]
		var pads: Array = state["stage"]["road_pads"] if String(c["kind"]) == "turtle" else state["stage"]["turret_pads"]
		var reach: float = 3.8 if String(c["kind"]) == "turtle" else 2.7
		var best_pad: Dictionary = {}
		var best_d: float = reach
		for pad in pads:
			var occ: bool = false
			for o in state["critters"]:
				if o != c and String(o["pad_id"]) == String(pad["id"]):
					occ = true
					break
			if occ:
				continue
			var pv: Vector3 = pad["pos"]
			var d: float = Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(pv.x, pv.z))
			if d < best_d:
				best_d = d
				best_pad = pad
		if not best_pad.is_empty():
			var pv: Vector3 = best_pad["pos"]
			c["x"] = pv.x
			c["z"] = pv.z
			c["pad_id"] = String(best_pad["id"])
			_add_floater(pv.x, pv.z, "🐢 石龟卡位!" if String(c["kind"]) == "turtle" else "✨ 魔兽就位!", Color(0.50, 0.93, 0.60), 15)
		else:
			var pt: Vector2 = _clamp_to_nearest_island(float(p["x"]), float(p["z"]), 0.7)
			c["x"] = pt.x
			c["z"] = pt.y
			c["pad_id"] = ""
		c["carried_by"] = ""
		p["holding"] = null
		SoundFX.play("drop")
		_pop_pouch(p)


func _do_throw(p: Dictionary) -> void:
	if float(p["stun_timer"]) > 0.0 or float(p["sleep_timer"]) > 0.0 or p["holding"] == null or int(p["carried_by_teammate"]) > 0:
		return
	if String(p["holding"]["type"]) == "teammate":
		var mate: Dictionary = p["holding"]["ref"]
		mate["carried_by_teammate"] = 0
		p["holding"] = null
		var dest: Vector2 = _clamp_to_nearest_island(float(p["x"]) + float(p["fx"]) * 9.5, float(p["z"]) + float(p["fz"]) * 9.5, 0.8)
		mate["launch_fly"] = {"sx": float(p["x"]), "sz": float(p["z"]), "tx": dest.x, "tz": dest.y, "t": 0.0, "dur": 0.55}
		SoundFX.play("toss")
		_add_floater(float(p["x"]), float(p["z"]), "🦘 袋鼠弹射队友!!", Color(1.0, 0.85, 0.35), 18)
		return
	if String(p["holding"]["type"]) != "item":
		return
	var kind: String = String(p["holding"]["kind"])
	p["holding"] = null
	_sync_player_hold_visual(p)
	var meta: Dictionary = GameData.get_hero(String(p["hero_id"]))
	var spd: float = 17.0 * float(meta["throw_mult"]) * float(state["mods"]["throw_dist"])
	var node: Node3D = ModelFactory.create_item_node(kind)
	node.position = Vector3(float(p["x"]) + float(p["fx"]) * 0.7, 0.9, float(p["z"]) + float(p["fz"]) * 0.7)
	entities_root.add_child(node)
	state["flying_items"].append({
		"kind": kind, "owner_id": int(p["id"]), "owner_hero": String(p["hero_id"]),
		"x": node.position.x, "z": node.position.z,
		"vx": float(p["fx"]) * spd, "vz": float(p["fz"]) * spd,
		"t": 0.0, "dur": 0.52, "node": node
	})
	SoundFX.play("toss")
	_pop_pouch(p)


func _do_interact(p: Dictionary) -> void:
	if float(p["stun_timer"]) > 0.0 or float(p["sleep_timer"]) > 0.0 or int(p["carried_by_teammate"]) > 0:
		return
	p["swing_anim"] = 0.24

	# 0. Wake sleeping Koala!
	for mate in state["players"]:
		if mate != p and float(mate["sleep_timer"]) > 0.0 \
		and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(mate["x"]), float(mate["z"]))) < 2.6:
			_wake_koala_coop(mate, p)
			return

	# 1. Bonk Poacher
	for e in state["enemies"]:
		if String(e["kind"]) == "poacher" and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(e["x"]), float(e["z"]))) < 4.2:
			e["hp"] = float(e["hp"]) - 60.0
			e["stun_timer"] = 1.8
			SoundFX.play("bonk")
			_add_floater(float(e["x"]), float(e["z"]), "🔨 拍晕偷猎贼!", Color(1.0, 0.85, 0.35), 16)
			if e["carrying_critter"] != null:
				_rescue_critter(e["carrying_critter"], p)
				e["carrying_critter"] = null
			return

	# 2. Ring Twin Co-op Bell Tower
	for st_def in state["stage"]["stations"]:
		if String(st_def["type"]) == "bell":
			var sp: Vector3 = st_def["pos"]
			if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(sp.x, sp.z)) < 2.5:
				var side: String = "left" if String(st_def["id"]).ends_with("_l") else "right"
				_try_ring_bell(p, side, sp)
				return

	# 3. Pull Ultimate Lever
	for st_def in state["stage"]["stations"]:
		if String(st_def["type"]) == "lever":
			var sp: Vector3 = st_def["pos"]
			if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(sp.x, sp.z)) < 2.3:
				if float(state["ult_energy"]) >= 100.0:
					SoundFX.play("bell")
					var is_l: bool = String(st_def["id"]).ends_with("_l")
					if is_l:
						state["lever_left_timer"] = 3.8
						if bool(state["is_solo"]):
							state["lever_right_timer"] = 3.8
					else:
						state["lever_right_timer"] = 3.8
						if bool(state["is_solo"]):
							state["lever_left_timer"] = 3.8
					if float(state["lever_left_timer"]) > 0.0 and float(state["lever_right_timer"]) > 0.0:
						_trigger_dragon_sneeze()
					else:
						_add_floater(sp.x, sp.z, "🔴 闸杆拉下! 队友快拉另一侧!", Color(1.0, 0.85, 0.35), 16)
				else:
					_add_floater(sp.x, sp.z, "喷嚏充能 %d%% / 100%%" % int(state["ult_energy"]), Color(0.88, 0.80, 1.0), 14)
				return

	# 4. Smash Ice
	for c in state["critters"]:
		if float(c["frozen_timer"]) > 0.0 and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 2.8:
			c["frozen_timer"] = 0.0
			SoundFX.play("bonk")
			_add_floater(float(c["x"]), float(c["z"]), "🔨 砸冰解冻!", Color(0.56, 0.88, 0.96), 16)
			return
	for w in state["woks"]:
		if float(w["frozen_timer"]) > 0.0 and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(w["x"]), float(w["z"]))) < 2.4:
			w["frozen_timer"] = 0.0
			SoundFX.play("bonk")
			_add_floater(float(w["x"]), float(w["z"]), "🔨 炒锅解冻!", Color(0.56, 0.88, 0.96), 15)
			return

	# 5. Repair Broken Bridge
	for b in state["bridges"]:
		var bcx: float = (float(b["min_x"]) + float(b["max_x"])) * 0.5
		var bcz: float = (float(b["min_z"]) + float(b["max_z"])) * 0.5
		if bool(b["broken"]) and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(bcx, bcz)) < 3.8:
			b["repair"] = minf(100.0, float(b["repair"]) + 35.0)
			SoundFX.play("bonk")
			_add_floater(bcx, bcz, "🔧 抢修木桥 %d%%" % int(b["repair"]), Color(1.0, 0.90, 0.72), 15)
			if float(b["repair"]) >= 100.0:
				b["broken"] = false
				SoundFX.play("bell")
				_add_floater(bcx, bcz, "✨ 木桥修好了!", Color(0.50, 0.93, 0.60), 18)
			return

	# 6. Repair Turtle
	for c in state["critters"]:
		if String(c["kind"]) == "turtle" and String(c["carried_by"]) == "" \
		and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 3.6:
			if bool(c["grumpy"]) or float(c["hp"]) < float(c["max_hp"]) * 0.78:
				c["hp"] = minf(float(c["max_hp"]), float(c["hp"]) + float(c["max_hp"]) * 0.45)
				c["grumpy"] = false
				SoundFX.play("bell")
				_add_floater(float(c["x"]), float(c["z"]), "🔔 龟壳修好!", Color(0.50, 0.93, 0.60), 15)
				return

	# 7. Summoning Altar (4 Runes)
	if p["holding"] == null:
		var slots: Array = state["stage"]["altar_slots"]
		var best_idx: int = -1
		var best_d: float = 1.95
		for i in range(min(slots.size(), state["deck"].size())):
			var sp: Vector3 = slots[i]
			var d: float = Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(sp.x, sp.z))
			if d < best_d:
				best_d = d
				best_idx = i
		if best_idx >= 0:
			var kind: String = String(state["deck"][best_idx])
			var cost: int = _get_summon_cost(kind)
			var meta: Dictionary = GameData.get_critter(kind)
			var sp: Vector3 = slots[best_idx]
			if cost < 0:
				SoundFX.play("alert")
				_add_floater(sp.x, sp.z, "%s已达上限!" % String(meta["short"]), Color(1.0, 0.56, 0.68), 14)
			elif int(state["gold"]) < cost:
				SoundFX.play("alert")
				_add_floater(sp.x, sp.z, "金币不足! 需 %dG" % cost, Color(1.0, 0.85, 0.35), 14)
			else:
				state["gold"] = int(state["gold"]) - cost
				var pads: Array = state["stage"]["road_pads"] if bool(meta.get("is_roadblock", false)) else state["stage"]["turret_pads"]
				var free_pad: Dictionary = {}
				for pad in pads:
					var occ: bool = false
					for o in state["critters"]:
						if String(o["pad_id"]) == String(pad["id"]):
							occ = true
							break
					if not occ:
						free_pad = pad
						break
				if bool(meta.get("heavy", false)) and not free_pad.is_empty():
					var fp: Vector3 = free_pad["pos"]
					state["critters"].append(_make_critter(kind, fp.x, fp.z, String(free_pad["id"]), cost))
					_add_floater(fp.x, fp.z, "🔥 召唤重炮 %s! 换位需双人合抬!" % String(meta["short"]), Color(1.0, 0.85, 0.35), 16)
				else:
					var nc: Dictionary = _make_critter(kind, float(p["x"]), float(p["z"]), "", cost)
					nc["carried_by"] = str(p["id"])
					state["critters"].append(nc)
					p["holding"] = {"type": "critter", "ref": nc}
					_add_floater(sp.x, sp.z, "✨ 召唤 %s! -%dG" % [String(meta["short"]), cost], Color(1.0, 0.85, 0.35), 16)
				SoundFX.play("summon")
				_spawn_particles(sp.x, sp.z, Color(1.0, 0.85, 0.35), 16)
				_award_xp(p, 8)
			return

	# 8. In-Place Upgrade
	for c in state["critters"]:
		var ucost: int = _get_upgrade_cost(c)
		if ucost <= 0:
			continue
		var reach: float = 3.4 if String(c["kind"]) == "turtle" else 2.4
		if Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < reach:
			if int(state["gold"]) >= ucost:
				state["gold"] = int(state["gold"]) - ucost
				c["spent_gold"] = int(c["spent_gold"]) + ucost
				c["level"] = int(c["level"]) + 1
				var meta: Dictionary = GameData.get_critter(String(c["kind"]))
				var li: int = int(c["level"]) - 1
				if String(c["kind"]) == "dragon":
					c["heat"] = 0.0
					c["overheated"] = false
					c["charges"] = int(meta["fried_charges"][li])
					c["max_ammo"] = int(meta["fried_charges"][li])
				elif String(c["kind"]) == "turtle":
					c["max_hp"] = float(meta["max_hp"][li])
					c["hp"] = float(c["max_hp"])
					c["grumpy"] = false
				else:
					c["max_ammo"] = int(meta["max_ammo"][li])
					c["ammo"] = int(c["max_ammo"])
				SoundFX.play("levelup")
				_spawn_particles(float(c["x"]), float(c["z"]), Color(1.0, 0.85, 0.35), 20)
				_add_floater(float(c["x"]), float(c["z"]), "👑 升至 Lv.%d!" % int(c["level"]), Color(1.0, 0.85, 0.35), 18)
				_award_xp(p, 12)
			else:
				SoundFX.play("alert")
				_add_floater(float(c["x"]), float(c["z"]), "升级需 %dG" % ucost, Color(1.0, 0.85, 0.35), 14)
			return

	# 9. Fan Wok
	for w in state["woks"]:
		if String(w["item"]) == "raw_chili" and not bool(w["on_fire"]) \
		and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(w["x"]), float(w["z"]))) < 2.3:
			w["progress"] = minf(1.0, float(w["progress"]) + 0.35)
			SoundFX.play("sizzle")
			return


func _wake_koala_coop(koala: Dictionary, waker: Variant) -> void:
	koala["sleep_timer"] = 0.0
	koala["awake_timer"] = 0.0
	koala["rage_timer"] = 4.5
	SoundFX.play("thunder")
	_spawn_particles(float(koala["x"]), float(koala["z"]), Color(1.0, 0.85, 0.35), 18)
	if waker is Dictionary:
		waker["boost_timer"] = 3.5
		waker["boost_mult"] = 1.32
		state["coop"]["synergy_score"] = int(state["coop"]["synergy_score"]) + 25
		_add_floater(float(koala["x"]), float(koala["z"]), "⚡ 拍醒粉毛衣考拉! 起床气双人天雷!!", Color(1.0, 0.85, 0.35), 18)
		var t: Dictionary = _find_most_dangerous_enemy()
		if not t.is_empty():
			_spawn_lightning_bolt(float(t["x"]), float(t["z"]), Color(0.98, 0.78, 0.86))
			_apply_damage(t, 175.0, {"is_hero_skill": true, "is_combo_ammo": true, "armor_bypass": 1.0})
			t["stun_timer"] = maxf(float(t["stun_timer"]), 2.4)


func _feed_critter(c: Dictionary, kind: String, feeder: Variant = null) -> bool:
	var is_combo: bool = (kind == "combo_core")
	if not is_combo and _is_critter_loaded(c):
		if feeder is Dictionary:
			SoundFX.play("alert")
			_add_floater(float(c["x"]), float(c["z"]), "已装弹! 等打空再补", Color(1.0, 0.85, 0.35), 14)
		return false

	var meta: Dictionary = GameData.get_critter(String(c["kind"]))
	var li: int = int(c["level"]) - 1
	if feeder is Dictionary:
		_award_xp(feeder, 10 if is_combo else 4)

	if float(c.get("aim_charge", 0.0)) >= 0.35 and bool(c["is_heavy"]):
		state["coop"]["synergy_score"] = int(state["coop"]["synergy_score"]) + 30
		SoundFX.play("heavy_link")
		_add_floater(float(c["x"]), float(c["z"]), "🔥 双人瞄准+装弹 · 3×合体超载!!", Color(1.0, 0.85, 0.35), 18)

	if is_combo:
		c["combo_powered"] = true
		c["on_fire"] = false
		c["frozen_timer"] = 0.0
		if String(c["kind"]) == "dragon":
			c["heat"] = 0.0
			c["overheated"] = false
			c["charges"] = int(meta["fried_charges"][li]) + 2
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "combo_core"
		elif String(c["kind"]) == "turtle":
			c["hp"] = float(c["max_hp"])
			c["grumpy"] = false
		else:
			c["ammo"] = int(meta["max_ammo"][li])
			c["max_ammo"] = int(c["ammo"])
		SoundFX.play("relay_combo")
		_spawn_particles(float(c["x"]), float(c["z"]), Color(1.0, 0.85, 0.30), 20)
		_add_floater(float(c["x"]), float(c["z"]), "🌟 合体超载满弹!!", Color(1.0, 0.85, 0.30), 17)
		return true

	c["combo_powered"] = false
	var ck: String = String(c["kind"])
	if ck == "dragon":
		if bool(c["overheated"]) or bool(c["on_fire"]) or float(c["frozen_timer"]) > 0.0:
			return false
		var hm: float = (0.0 if float(state["zen_domain_timer"]) > 0.0 else 1.0) * float(state["mods"]["heat_mult"])
		if kind == "fried_chili":
			c["charges"] = int(meta["fried_charges"][li])
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "fried_chili"
			c["heat"] = minf(100.0, float(c["heat"]) + 24.0 * hm)
			_add_floater(float(c["x"]), float(c["z"]), "🔥 爆炒满装(%d发)!" % int(c["charges"]), Color(1.0, 0.62, 0.16), 15)
		else:
			c["charges"] = int(meta["raw_charges"][li])
			c["max_ammo"] = int(c["charges"])
			c["charge_type"] = "raw_chili"
			c["heat"] = minf(100.0, float(c["heat"]) + 16.0 * hm)
			_add_floater(float(c["x"]), float(c["z"]), "🌶 生辣满装(%d发)" % int(c["charges"]), Color(1.0, 0.85, 0.35), 14)
		SoundFX.play("chomp")
		if float(c["heat"]) >= 100.0:
			c["overheated"] = true
			c["on_fire"] = true
			SoundFX.play("alert")
			_add_floater(float(c["x"]), float(c["z"]), "🔥 火龙过热起火! 快浇冰水!", Color(1.0, 0.30, 0.42), 17)
		return true
	elif ck == "slime":
		c["ammo"] = int(meta["max_ammo"][li])
		c["max_ammo"] = int(c["ammo"])
		if kind == "ice_water":
			c["element"] = "frost"
			SoundFX.play("splash")
			_add_floater(float(c["x"]), float(c["z"]), "❄️ 寒霜满装(%d)" % int(c["ammo"]), Color(0.28, 0.80, 0.90), 15)
		else:
			c["element"] = "acid"
			SoundFX.play("chomp")
			_add_floater(float(c["x"]), float(c["z"]), "🧪 强酸满装(%d)" % int(c["ammo"]), Color(0.66, 0.85, 0.12), 15)
		return true
	else:
		c["ammo"] = int(meta["max_ammo"][li])
		c["max_ammo"] = int(c["ammo"])
		if ck == "frog" and kind == "fried_chili":
			c["spicy_timer"] = 6.5
		SoundFX.play("chomp")
		_add_floater(float(c["x"]), float(c["z"]), "满弹装填(%d)" % int(c["ammo"]), Color(0.50, 0.93, 0.60), 14)
		return true


func _try_feed_nearby(x: float, z: float, kind: String, radius: float, feeder: Variant = null) -> int:
	# Returns: 0=no target, 1=fed, 2=near already loaded
	var is_combo: bool = (kind == "combo_core")
	var best_e: Dictionary = {}
	var best_ed: float = radius
	var near_l: Dictionary = {}
	var best_ld: float = 2.0
	for c in state["critters"]:
		if String(c["carried_by"]) != "" or String(c["stolen_by"]) != "" or float(c["frozen_timer"]) > 0.0:
			continue
		if String(c["kind"]) == "turtle" and not is_combo:
			continue
		if not is_combo and String(c["kind"]) == "dragon" and (kind == "raw_berry" or bool(c["overheated"]) or bool(c["on_fire"])):
			continue
		if not is_combo and (String(c["kind"]) == "frog" or String(c["kind"]) == "greedfrog") and kind == "ice_water":
			continue
		var d: float = Vector2(x, z).distance_to(Vector2(float(c["x"]), float(c["z"])))
		if is_combo or not _is_critter_loaded(c):
			if d < best_ed:
				best_ed = d
				best_e = c
		elif feeder != null and d < best_ld:
			best_ld = d
			near_l = c
	if not best_e.is_empty():
		return 1 if _feed_critter(best_e, kind, feeder) else 0
	if not near_l.is_empty() and feeder != null:
		SoundFX.play("alert")
		_add_floater(float(near_l["x"]), float(near_l["z"]), "已装弹! 等打空再补", Color(1.0, 0.85, 0.35), 14)
		return 2
	return 0


func _splash_water(x: float, z: float) -> bool:
	var r: float = float(state["mods"]["splash_radius"])
	var hit: bool = false
	for c in state["critters"]:
		if Vector2(x, z).distance_to(Vector2(float(c["x"]), float(c["z"]))) <= r:
			if bool(c["on_fire"]) or (String(c["kind"]) == "dragon" and (bool(c["overheated"]) or float(c["heat"]) > 0.0)):
				c["on_fire"] = false
				if String(c["kind"]) == "dragon":
					c["overheated"] = false
					c["heat"] = 0.0
				hit = true
				_add_floater(float(c["x"]), float(c["z"]), "💧 冰水降温!", Color(0.28, 0.80, 0.90), 15)
	for w in state["woks"]:
		if bool(w["on_fire"]) and Vector2(x, z).distance_to(Vector2(float(w["x"]), float(w["z"]))) <= r:
			w["on_fire"] = false
			hit = true
			_add_floater(float(w["x"]), float(w["z"]), "💧 炒锅灭火!", Color(0.28, 0.80, 0.90), 15)
	SoundFX.play("splash")
	_spawn_particles(x, z, Color(0.28, 0.80, 0.90), 14)
	_spawn_shock_ring(x, z, r, Color(0.28, 0.80, 0.90), 0.35)
	return hit


func _rescue_critter(c: Dictionary, near_p: Variant) -> void:
	c["stolen_by"] = ""
	c["carried_by"] = ""
	for pad in state["stage"]["turret_pads"]:
		var occ: bool = false
		for o in state["critters"]:
			if o != c and String(o["pad_id"]) == String(pad["id"]):
				occ = true
				break
		if not occ:
			var pv: Vector3 = pad["pos"]
			c["x"] = pv.x
			c["z"] = pv.z
			c["pad_id"] = String(pad["id"])
			_add_floater(pv.x, pv.z, "✨ 魔兽抢回来了!", Color(0.50, 0.93, 0.60), 16)
			return
	var pt: Vector2 = _clamp_to_nearest_island(float(near_p["x"]) if near_p is Dictionary else 0.0, float(near_p["z"]) if near_p is Dictionary else 0.0, 0.8)
	c["x"] = pt.x
	c["z"] = pt.y
	c["pad_id"] = ""


func _trigger_dragon_sneeze() -> void:
	state["ult_energy"] = 0.0
	state["lever_left_timer"] = 0.0
	state["lever_right_timer"] = 0.0
	state["dragon_sneeze_timer"] = 1.8
	state["shake"] = 0.65
	SoundFX.play("sneeze")
	_add_floater(0.0, 0.0, "🔥 阿——嚏!! 古龙全屏龙息清场!!", Color(1.0, 0.85, 0.32), 24)
	for e in state["enemies"]:
		_apply_damage(e, 320.0 if bool(e["is_boss"]) else 260.0, {"is_hero_skill": true, "is_combo_ammo": true, "armor_bypass": 1.0})
		e["stun_timer"] = maxf(float(e["stun_timer"]), 2.8)
		if e["carrying_critter"] != null:
			_rescue_critter(e["carrying_critter"], null)
			e["carrying_critter"] = null
	for c in state["critters"]:
		c["on_fire"] = false
		c["frozen_timer"] = 0.0
		if String(c["kind"]) == "dragon":
			c["overheated"] = false
			c["heat"] = 0.0
	for w in state["woks"]:
		w["on_fire"] = false
		w["frozen_timer"] = 0.0


# ==============================================================================
# ENEMIES, PROJECTILES & DAMAGE
# ==============================================================================
func _spawn_enemy(spec: Dictionary) -> void:
	var lane: String = String(spec["lane"])
	var path: Array = state["stage"]["path_top"] if lane == "top" else state["stage"]["path_bot"]
	var kind: String = String(spec["kind"])
	var def: Dictionary = GameData.get_enemy(kind)
	var hp: float = round(float(def["hp"]) * float(state["enemy_hp_mult"]))
	var node: Node3D = ModelFactory.create_enemy_node(kind)
	var p0: Vector3 = path[0]
	node.position = Vector3(p0.x, 0.0, p0.z)
	entities_root.add_child(node)
	state["enemies"].append({
		"id": "en_%d" % next_id, "kind": kind, "lane": lane,
		"path": path, "wp": 1, "x": p0.x, "z": p0.z, "dx": 1.0, "dz": 0.0,
		"hp": hp, "max_hp": hp,
		"speed": float(def["speed"]), "armor": float(def["armor"]),
		"dmg_base": int(def["damage"]), "gold": int(def["gold"]), "xp": int(def["xp"]),
		"flying": bool(def.get("flying", false)), "is_boss": bool(def.get("is_boss", false)),
		"coop_shield_hp": 0.0, "coop_shield_max": float(def.get("coop_shield_max", 0.0)),
		"shield_cd": 5.5 if bool(def.get("is_boss", false)) else 999.0,
		"frost_cd": 6.5, "snip_done": false,
		"vuln_timer": 0.0, "stun_timer": 0.0, "slow_timer": 0.0, "slow_amt": 0.0, "acid_timer": 0.0,
		"bounty_mark": false, "attack_cd": 0.0, "ability_done": false,
		"carrying_critter": null, "fleeing": false, "hit_flash": 0.0,
		"node": node
	})
	next_id += 1


func _spawn_projectile(kind: String, x: float, z: float, target: Dictionary, dmg: float, opts: Dictionary = {}) -> void:
	var cols := {
		"seed": Color(0.50, 0.93, 0.60), "spicy_seed": Color(1.0, 0.62, 0.16), "rainbow_seed": Color(1.0, 0.42, 0.56),
		"raw_fire": Color(1.0, 0.48, 0.30), "super_fire": Color(1.0, 0.28, 0.18), "combo_fire": Color(1.0, 0.85, 0.30),
		"frost_blob": Color(0.28, 0.80, 0.92), "acid_blob": Color(0.68, 0.85, 0.12), "dual_blob": Color(0.75, 0.52, 0.98),
		"gold_cannon": Color(1.0, 0.82, 0.28), "carrot": Color(1.0, 0.52, 0.12), "glove": Color(0.92, 0.24, 0.28),
		"venom_dart": Color(0.18, 0.86, 0.76), "venom_bomb": Color(0.12, 0.76, 0.68)
	}
	var c: Color = cols.get(kind, Color(1.0, 0.85, 0.35))
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.32 if float(opts.get("aoe", 0.0)) >= 2.2 else 0.19
	sm.height = sm.radius * 2.0
	mi.mesh = sm
	mi.material_override = ModelFactory.make_toon_mat(c, {"emission": c, "emission_strength": 0.55})
	mi.position = Vector3(x, 0.95, z)
	vfx_root.add_child(mi)
	state["projectiles"].append({
		"kind": kind, "x": x, "z": z, "tx": float(target["x"]), "tz": float(target["z"]), "target": target,
		"speed": float(opts.get("speed", 15.0)), "dmg": dmg,
		"aoe": float(opts.get("aoe", 0.0)), "armor_bypass": float(opts.get("armor_bypass", 0.0)),
		"slow": float(opts.get("slow", 0.0)), "apply_acid": bool(opts.get("apply_acid", false)),
		"status_dur": float(opts.get("status_dur", 4.0)), "knockback": float(opts.get("knockback", 0.0)),
		"bounty_mark": bool(opts.get("bounty_mark", false)),
		"is_combo_ammo": bool(opts.get("is_combo_ammo", false)), "is_hero_skill": bool(opts.get("is_hero_skill", false)),
		"node": mi
	})


func _apply_damage(e: Dictionary, raw_dmg: float, opts: Dictionary = {}) -> void:
	if float(e["hp"]) <= 0.0:
		return
	if bool(e["is_boss"]) and float(e["coop_shield_hp"]) > 0.0:
		var mult: float = 2.6 if bool(opts.get("is_combo_ammo", false)) else (1.4 if bool(opts.get("is_hero_skill", false)) else 0.12)
		e["coop_shield_hp"] = maxf(0.0, float(e["coop_shield_hp"]) - raw_dmg * mult)
		e["hit_flash"] = 0.14
		if float(e["coop_shield_hp"]) <= 0.0:
			e["vuln_timer"] = 6.5
			e["stun_timer"] = maxf(float(e["stun_timer"]), 3.5)
			state["gold"] = int(state["gold"]) + 60
			state["shake"] = 0.45
			SoundFX.play("coop_bell_sync")
			_spawn_particles(float(e["x"]), float(e["z"]), Color(1.0, 0.85, 0.30), 22)
			_add_floater(float(e["x"]), float(e["z"]), "💥 Boss 护盾碎裂!! 暴击易伤 6.5s +60G!", Color(1.0, 0.85, 0.30), 20)
		return
	var crit: float = 2.2 if float(e["vuln_timer"]) > 0.0 else 1.0
	var eff_armor: float = 0.0 if float(e["acid_timer"]) > 0.0 else float(e["armor"]) * (1.0 - float(opts.get("armor_bypass", 0.0)))
	var dmg: float = maxf(3.0, round(raw_dmg * crit * (1.0 - eff_armor)))
	e["hp"] = float(e["hp"]) - dmg
	e["hit_flash"] = 0.12


# ==============================================================================
# MAIN SIMULATION UPDATE
# ==============================================================================
func _update_match(dt: float) -> void:
	if bool(state["paused"]) or String(state["phase"]) != "playing":
		return
	state["time"] = float(state["time"]) + dt
	state["shake"] = maxf(0.0, float(state["shake"]) - dt)
	if float(state["banner_timer"]) > 0.0:
		state["banner_timer"] = maxf(0.0, float(state["banner_timer"]) - dt)
		if float(state["banner_timer"]) <= 0.0:
			panel_wave_banner.visible = false
	for tk in ["dragon_sneeze_timer", "dragon_hurt_timer", "time_freeze_timer", "zen_domain_timer", "lever_left_timer", "lever_right_timer"]:
		if float(state[tk]) > 0.0:
			state[tk] = maxf(0.0, float(state[tk]) - dt)

	# Co-op timers
	var coop: Dictionary = state["coop"]
	coop["bell_left_timer"] = maxf(0.0, float(coop["bell_left_timer"]) - dt)
	coop["bell_right_timer"] = maxf(0.0, float(coop["bell_right_timer"]) - dt)
	coop["dual_combo_cd"] = maxf(0.0, float(coop["dual_combo_cd"]) - dt)
	if coop["heavy_waiting"] is Dictionary:
		coop["heavy_waiting"]["timer"] = float(coop["heavy_waiting"]["timer"]) - dt
		if float(coop["heavy_waiting"]["timer"]) <= 0.0:
			coop["heavy_waiting"] = null

	# Wave spawn
	state["wave_timer"] = float(state["wave_timer"]) + dt
	var wspawns: Array = state["wave_spawns"]
	var sflags: Array = state["spawned_flags"]
	for i in range(wspawns.size()):
		if not bool(sflags[i]) and float(state["wave_timer"]) >= float(wspawns[i]["t"]):
			sflags[i] = true
			_spawn_enemy(wspawns[i])

	# Player 1 & 2 Controls
	if state["players"].size() >= 1:
		var p1: Dictionary = state["players"][0]
		var vx: float = (1.0 if keys_down.get(KEY_D, false) else 0.0) - (1.0 if keys_down.get(KEY_A, false) else 0.0)
		var vz: float = (1.0 if keys_down.get(KEY_S, false) else 0.0) - (1.0 if keys_down.get(KEY_W, false) else 0.0)
		_update_player(p1, vx, vz, bool(keys_down.get(KEY_E, false)), dt)
		if keys_just_pressed.get(KEY_F, false) or (bool(state["is_solo"]) and keys_just_pressed.get(KEY_SPACE, false)):
			_do_pick_drop(p1)
		if keys_just_pressed.get(KEY_G, false):
			_do_throw(p1)
		if keys_just_pressed.get(KEY_E, false):
			_do_interact(p1)
		if keys_just_pressed.get(KEY_Q, false):
			_do_hero_active(p1)
		if keys_just_pressed.get(KEY_R, false):
			_do_hero_ult(p1)

	if state["players"].size() >= 2:
		var p2: Dictionary = state["players"][1]
		var vx: float = (1.0 if keys_down.get(KEY_RIGHT, false) else 0.0) - (1.0 if keys_down.get(KEY_LEFT, false) else 0.0)
		var vz: float = (1.0 if keys_down.get(KEY_DOWN, false) else 0.0) - (1.0 if keys_down.get(KEY_UP, false) else 0.0)
		_update_player(p2, vx, vz, bool(keys_down.get(KEY_J, false) or keys_down.get(KEY_KP_3, false)), dt)
		if keys_just_pressed.get(KEY_K, false) or keys_just_pressed.get(KEY_KP_1, false):
			_do_pick_drop(p2)
		if keys_just_pressed.get(KEY_L, false) or keys_just_pressed.get(KEY_KP_2, false):
			_do_throw(p2)
		if keys_just_pressed.get(KEY_J, false) or keys_just_pressed.get(KEY_KP_3, false):
			_do_interact(p2)
		if keys_just_pressed.get(KEY_U, false) or keys_just_pressed.get(KEY_KP_0, false):
			_do_hero_active(p2)
		if keys_just_pressed.get(KEY_O, false) or keys_just_pressed.get(KEY_KP_PERIOD, false):
			_do_hero_ult(p2)

	# Heavy 2P Carry Midpoint & Soft Rubber-Band Tether
	if coop["heavy_carrier"] is Dictionary and state["players"].size() >= 2:
		var hc: Dictionary = coop["heavy_carrier"]
		var cr: Dictionary = hc["critter"]
		var p1: Dictionary = state["players"][0]
		var p2: Dictionary = state["players"][1]
		var d: float = Vector2(float(p1["x"]), float(p1["z"])).distance_to(Vector2(float(p2["x"]), float(p2["z"])))
		if d > 3.2:
			var dx: float = (float(p2["x"]) - float(p1["x"])) / d
			var dz: float = (float(p2["z"]) - float(p1["z"])) / d
			var pull: float = (d - 3.2) * 3.0 * dt
			if _is_walkable(float(p1["x"]) + dx * pull, float(p1["z"]) + dz * pull, p1):
				p1["x"] = float(p1["x"]) + dx * pull
				p1["z"] = float(p1["z"]) + dz * pull
			if _is_walkable(float(p2["x"]) - dx * pull, float(p2["z"]) - dz * pull, p2):
				p2["x"] = float(p2["x"]) - dx * pull
				p2["z"] = float(p2["z"]) - dz * pull
		cr["x"] = (float(p1["x"]) + float(p2["x"])) * 0.5
		cr["z"] = (float(p1["z"]) + float(p2["z"])) * 0.5

	# Woks
	var gcb: float = 2.0 if float(state["time_freeze_timer"]) > 0.0 else 1.0
	for w in state["woks"]:
		if float(state["zen_domain_timer"]) > 0.0:
			w["on_fire"] = false
			w["frozen_timer"] = 0.0
		if float(w["frozen_timer"]) > 0.0:
			w["frozen_timer"] = maxf(0.0, float(w["frozen_timer"]) - dt)
			continue
		if String(w["item"]) == "raw_chili" and not bool(w["on_fire"]):
			w["progress"] = float(w["progress"]) + (dt / 2.0) * float(state["mods"]["cook_speed"]) * float(w["cook_boost"]) * gcb
			if float(w["progress"]) >= 1.0:
				w["progress"] = 1.0
				w["item"] = "fried_chili"
				SoundFX.play("bell")
				_add_floater(float(w["x"]), float(w["z"]), "🌶️ 爆炒出锅!", Color(1.0, 0.85, 0.35), 15)

	# Loose items relay window
	for it in state["loose_items"]:
		if float(it["relay_timer"]) > 0.0:
			it["relay_timer"] = maxf(0.0, float(it["relay_timer"]) - dt)
		if is_instance_valid(it["node"]):
			it["node"].rotation.y += dt * 1.8

	# Flying items (Mid-air Relay Catch -> 🌟 Combo Core!)
	var keep_fly: Array = []
	for f in state["flying_items"]:
		f["t"] = float(f["t"]) + dt
		f["x"] = float(f["x"]) + float(f["vx"]) * dt
		f["z"] = float(f["z"]) + float(f["vz"]) * dt
		var frac: float = minf(1.0, float(f["t"]) / float(f["dur"]))
		if is_instance_valid(f["node"]):
			f["node"].position = Vector3(float(f["x"]), 0.75 + sin(frac * PI) * 2.2, float(f["z"]))
			f["node"].rotation.y += dt * 8.0
		var consumed: bool = false
		for pl in state["players"]:
			if int(pl["id"]) != int(f["owner_id"]) and pl["holding"] == null and float(pl["sleep_timer"]) <= 0.0 \
			and Vector2(float(f["x"]), float(f["z"])).distance_to(Vector2(float(pl["x"]), float(pl["z"]))) < 1.6:
				var nk: String = _trigger_relay_catch(pl, String(f["kind"]))
				pl["holding"] = {"type": "item", "kind": nk}
				_sync_player_hold_visual(pl)
				consumed = true
				break
		if not consumed and String(f["kind"]) == "raw_chili":
			for w in state["woks"]:
				if String(w["item"]) == "" and not bool(w["on_fire"]) and Vector2(float(f["x"]), float(f["z"])).distance_to(Vector2(float(w["x"]), float(w["z"]))) < 1.5:
					w["item"] = "raw_chili"
					w["progress"] = 0.0
					SoundFX.play("sizzle")
					consumed = true
					break
		if not consumed and String(f["kind"]) != "ice_water" and _try_feed_nearby(float(f["x"]), float(f["z"]), String(f["kind"]), 1.6) == 1:
			consumed = true
		if not consumed and String(f["kind"]) == "ice_water" and float(f["t"]) >= float(f["dur"]):
			_splash_water(float(f["x"]), float(f["z"]))
			consumed = true
		if not consumed and float(f["t"]) >= float(f["dur"]):
			_spawn_ground_item(String(f["kind"]), float(f["x"]), float(f["z"]), int(f["owner_id"]))
			SoundFX.play("drop")
			consumed = true
		if consumed:
			if is_instance_valid(f["node"]):
				f["node"].queue_free()
		else:
			keep_fly.append(f)
	state["flying_items"] = keep_fly

	# Critters Firing
	for c in state["critters"]:
		c["recoil"] = maxf(0.0, float(c["recoil"]) - dt * 5.0)
		if float(state["zen_domain_timer"]) > 0.0:
			c["on_fire"] = false
			c["frozen_timer"] = 0.0
			if String(c["kind"]) == "dragon":
				c["overheated"] = false
				c["heat"] = 0.0
		if float(c["frozen_timer"]) > 0.0:
			c["frozen_timer"] = maxf(0.0, float(c["frozen_timer"]) - dt)
			continue
		if String(c["carried_by"]) != "" or String(c["stolen_by"]) != "" or String(c["pad_id"]) == "":
			continue
		if not coop["aiming"].values().has(int(c["id"])):
			c["aim_charge"] = maxf(0.0, float(c["aim_charge"]) - dt * 0.55)
		var haste: float = (1.45 if float(state["zen_domain_timer"]) > 0.0 else 1.0) * (1.0 + float(c["aim_charge"]) * 0.65)
		for pl in state["players"]:
			if String(pl["hero_id"]) == "koala" and float(pl["sleep_timer"]) <= 0.0 \
			and Vector2(float(pl["x"]), float(pl["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 4.5:
				haste *= 1.22
		if float(c["cooldown"]) > 0.0:
			c["cooldown"] = float(c["cooldown"]) - dt * haste

		var meta: Dictionary = GameData.get_critter(String(c["kind"]))
		var li: int = int(c["level"]) - 1
		var dmult: float = (1.0 + float(c["aim_charge"]) * 0.85) * (1.45 if bool(c["combo_powered"]) else 1.0)
		var ck: String = String(c["kind"])

		if ck == "turtle":
			var reg: float = float(meta["regen"][li])
			if reg > 0.0 and not bool(c["grumpy"]) and float(c["hp"]) < float(c["max_hp"]):
				c["hp"] = minf(float(c["max_hp"]), float(c["hp"]) + reg * dt)
		elif ck == "frog":
			if float(c["spicy_timer"]) > 0.0:
				c["spicy_timer"] = float(c["spicy_timer"]) - dt
			if bool(c["on_fire"]) or int(c["ammo"]) <= 0 or float(c["cooldown"]) > 0.0:
				continue
			var t: Dictionary = _find_enemy_in_range(float(c["x"]), float(c["z"]), float(meta["range"]))
			if not t.is_empty():
				c["ammo"] = int(c["ammo"]) - 1
				c["recoil"] = 1.0
				c["aim_yaw"] = atan2(float(t["x"]) - float(c["x"]), float(t["z"]) - float(c["z"]))
				c["cooldown"] = float(meta["cd"][li]) * (0.62 if float(c["spicy_timer"]) > 0.0 else 1.0)
				var is_c: bool = bool(c["combo_powered"])
				_spawn_projectile("rainbow_seed" if is_c else "seed", float(c["x"]), float(c["z"]), t, float(meta["dmg"][li]) * dmult,
					{"speed": 17.0, "aoe": 2.3 if is_c else 0.0, "armor_bypass": 1.0 if is_c else float(meta["pierce"][li]), "is_combo_ammo": is_c})
				if int(c["ammo"]) <= 0:
					c["combo_powered"] = false
				SoundFX.play("pop")
		elif ck == "dragon":
			if not bool(c["overheated"]) and float(c["heat"]) > 0.0:
				c["heat"] = maxf(0.0, float(c["heat"]) - dt * 5.0)
			if bool(c["on_fire"]) or bool(c["overheated"]) or int(c["charges"]) <= 0 or float(c["cooldown"]) > 0.0:
				continue
			var t: Dictionary = _find_enemy_in_range(float(c["x"]), float(c["z"]), float(meta["range"]))
			if not t.is_empty():
				c["charges"] = int(c["charges"]) - 1
				c["recoil"] = 1.0
				c["aim_yaw"] = atan2(float(t["x"]) - float(c["x"]), float(t["z"]) - float(c["z"]))
				var is_c: bool = bool(c["combo_powered"]) or String(c["charge_type"]) == "combo_core"
				var is_s: bool = is_c or String(c["charge_type"]) == "fried_chili"
				c["cooldown"] = float(meta["fried_cd"]) if is_s else float(meta["raw_cd"])
				var bd: float = float(meta["fried_dmg"][li]) if is_s else float(meta["raw_dmg"][li])
				_spawn_projectile("combo_fire" if is_c else ("super_fire" if is_s else "raw_fire"), float(c["x"]), float(c["z"]), t,
					bd * dmult * (1.75 if float(c["aim_charge"]) >= 0.45 else 1.0),
					{"speed": 13.5, "aoe": float(meta["aoe"][li]), "armor_bypass": 1.0 if is_s else 0.15, "is_combo_ammo": is_c or float(c["aim_charge"]) >= 0.45})
				if int(c["charges"]) <= 0:
					c["combo_powered"] = false
					c["charge_type"] = "raw_chili"
				SoundFX.play("pop")
		elif ck == "slime":
			if bool(c["on_fire"]) or int(c["ammo"]) <= 0 or float(c["cooldown"]) > 0.0:
				continue
			var t: Dictionary = _find_enemy_in_range(float(c["x"]), float(c["z"]), float(meta["range"]))
			if not t.is_empty():
				c["ammo"] = int(c["ammo"]) - 1
				c["recoil"] = 1.0
				c["aim_yaw"] = atan2(float(t["x"]) - float(c["x"]), float(t["z"]) - float(c["z"]))
				c["cooldown"] = float(meta["cd"][li])
				var is_c: bool = bool(c["combo_powered"])
				_spawn_projectile("dual_blob" if is_c else ("acid_blob" if String(c["element"]) == "acid" else "frost_blob"),
					float(c["x"]), float(c["z"]), t, float(meta["dmg"][li]) * dmult,
					{"speed": 13.0, "aoe": float(meta["aoe"][li]), "armor_bypass": 1.0 if (is_c or String(c["element"]) == "acid") else 0.25,
					"slow": 0.48 if (is_c or String(c["element"]) == "frost") else 0.0, "apply_acid": is_c or String(c["element"]) == "acid",
					"is_combo_ammo": is_c})
				if int(c["ammo"]) <= 0:
					c["combo_powered"] = false
				SoundFX.play("pop")
		elif ck == "hedgehog":
			if bool(c["on_fire"]) or int(c["ammo"]) <= 0 or float(c["cooldown"]) > 0.0:
				continue
			var first: Dictionary = _find_enemy_in_range(float(c["x"]), float(c["z"]), float(meta["range"]))
			if not first.is_empty():
				c["ammo"] = int(c["ammo"]) - 1
				c["recoil"] = 1.0
				c["aim_yaw"] = atan2(float(first["x"]) - float(c["x"]), float(first["z"]) - float(c["z"]))
				c["cooldown"] = float(meta["cd"][li])
				SoundFX.play("magic")
				var is_c: bool = bool(c["combo_powered"])
				var jumps: int = 6 if is_c else int(meta["jumps"][li])
				var hit_list: Array = [first]
				var cur: Dictionary = first
				for _s in range(1, jumps):
					var nxt: Dictionary = {}
					var bd: float = 5.4
					for cand in state["enemies"]:
						if hit_list.has(cand) or float(cand["hp"]) <= 0.0:
							continue
						var d: float = Vector2(float(cur["x"]), float(cur["z"])).distance_to(Vector2(float(cand["x"]), float(cand["z"])))
						if d < bd:
							bd = d
							nxt = cand
					if nxt.is_empty():
						break
					hit_list.append(nxt)
					cur = nxt
				for en in hit_list:
					var sh: float = 1.6 if float(en["slow_timer"]) > 0.0 else 1.0
					_apply_damage(en, float(meta["dmg"][li]) * dmult * sh, {"armor_bypass": 1.0 if is_c else 0.55, "is_combo_ammo": is_c})
					_spawn_particles(float(en["x"]), float(en["z"]), Color(1.0, 0.85, 0.30), 4)
				if int(c["ammo"]) <= 0:
					c["combo_powered"] = false
		elif ck == "greedfrog":
			if bool(c["on_fire"]) or float(c["cooldown"]) > 0.0:
				continue
			var t: Dictionary = _find_enemy_in_range(float(c["x"]), float(c["z"]), float(meta["range"]))
			if t.is_empty():
				continue
			var is_c: bool = bool(c["combo_powered"])
			if int(c["ammo"]) > 0:
				c["ammo"] = int(c["ammo"]) - 1
				c["recoil"] = 1.0
				c["aim_yaw"] = atan2(float(t["x"]) - float(c["x"]), float(t["z"]) - float(c["z"]))
				c["cooldown"] = float(meta["cd"][li])
				_spawn_projectile("gold_cannon" if is_c else "seed", float(c["x"]), float(c["z"]), t,
					(float(meta["gold_dmg"][li]) if is_c else float(meta["dmg"][li])) * dmult,
					{"speed": 14.5, "aoe": float(meta["aoe"][li]) if is_c else 1.6, "armor_bypass": 1.0 if is_c else 0.25, "is_combo_ammo": is_c})
				if int(c["ammo"]) <= 0:
					c["combo_powered"] = false
				SoundFX.play("coin" if is_c else "pop")
			elif int(state["gold"]) >= int(meta["gold_cost"]):
				state["gold"] = int(state["gold"]) - int(meta["gold_cost"])
				c["recoil"] = 1.0
				c["aim_yaw"] = atan2(float(t["x"]) - float(c["x"]), float(t["z"]) - float(c["z"]))
				c["cooldown"] = float(meta["cd"][li])
				_spawn_projectile("gold_cannon", float(c["x"]), float(c["z"]), t, float(meta["gold_dmg"][li]) * dmult,
					{"speed": 14.5, "aoe": float(meta["aoe"][li]), "armor_bypass": 1.0, "is_combo_ammo": float(c["aim_charge"]) >= 0.4})
				SoundFX.play("coin")
				_add_floater(float(c["x"]), float(c["z"]), "🪙 -%dG 吞金炮!" % int(meta["gold_cost"]), Color(1.0, 0.85, 0.35), 14)

	# Trees
	var keep_trees: Array = []
	for tr in state["trees"]:
		tr["life"] = float(tr["life"]) - dt
		if float(tr["life"]) <= 0.0:
			if is_instance_valid(tr["node"]):
				tr["node"].queue_free()
		else:
			keep_trees.append(tr)
	state["trees"] = keep_trees

	# Enemies
	var alive_en: Array = []
	for e in state["enemies"]:
		e["hit_flash"] = maxf(0.0, float(e["hit_flash"]) - dt)
		e["slow_timer"] = maxf(0.0, float(e["slow_timer"]) - dt)
		e["vuln_timer"] = maxf(0.0, float(e["vuln_timer"]) - dt)
		if float(e["acid_timer"]) > 0.0:
			e["acid_timer"] = maxf(0.0, float(e["acid_timer"]) - dt)
			e["hp"] = float(e["hp"]) - 12.0 * dt
		if float(state["zen_domain_timer"]) > 0.0 and float(state["zen_domain_dps"]) > 0.0:
			e["hp"] = float(e["hp"]) - float(state["zen_domain_dps"]) * dt

		if float(e["hp"]) <= 0.0:
			state["kills"] = int(state["kills"]) + 1
			var gained: int = int(round(float(e["gold"]) * float(state["mods"]["gold_mult"]) * (1.5 if bool(e["bounty_mark"]) else 1.0)))
			state["gold"] = int(state["gold"]) + gained
			state["ult_energy"] = minf(100.0, float(state["ult_energy"]) + (30.0 if bool(e["is_boss"]) else 12.0))
			SoundFX.play("coin")
			_add_floater(float(e["x"]), float(e["z"]), "+%dG" % gained, Color(1.0, 0.85, 0.35), 14)
			_spawn_particles(float(e["x"]), float(e["z"]), Color(1.0, 0.85, 0.35) if bool(e["is_boss"]) else Color(1.0, 0.42, 0.56), 20 if bool(e["is_boss"]) else 8)
			for pl in state["players"]:
				_award_xp(pl, int(e["xp"]))
			if e["carrying_critter"] != null:
				_rescue_critter(e["carrying_critter"], null)
				e["carrying_critter"] = null
			if is_instance_valid(e["node"]):
				e["node"].queue_free()
			continue

		if float(e["stun_timer"]) > 0.0:
			e["stun_timer"] = float(e["stun_timer"]) - dt
			alive_en.append(e)
			continue

		if bool(e["is_boss"]) and float(e["coop_shield_hp"]) <= 0.0 and float(e["vuln_timer"]) <= 0.0 and float(e["x"]) > -10.0:
			e["shield_cd"] = float(e["shield_cd"]) - dt
			if float(e["shield_cd"]) <= 0.0:
				e["shield_cd"] = 13.5
				e["coop_shield_hp"] = float(e["coop_shield_max"])
				SoundFX.play("bell")
				_spawn_shock_ring(float(e["x"]), float(e["z"]), 4.5, Color(0.30, 0.80, 1.0), 0.55)
				_add_floater(float(e["x"]), float(e["z"]), "🛡️ Boss 开启双人共鸣护盾! 快敲双钟或用🌟合体弹破盾!", Color(1.0, 0.85, 0.32), 19)

		if String(e["kind"]) == "boss" and not bool(e["snip_done"]) and float(e["x"]) >= -1.0:
			e["snip_done"] = true
			for b in state["bridges"]:
				if not bool(b["broken"]):
					b["broken"] = true
					b["repair"] = 0.0
					state["shake"] = 0.5
					SoundFX.play("boom_big")
					_add_floater((float(b["min_x"]) + float(b["max_x"])) * 0.5, (float(b["min_z"]) + float(b["max_z"])) * 0.5, "✂️ Boss 剪断木桥!!", Color(1.0, 0.30, 0.42), 19)
					break

		if String(e["kind"]) == "boss_frost" and float(e["x"]) >= -8.0:
			e["frost_cd"] = float(e["frost_cd"]) - dt
			if float(e["frost_cd"]) <= 0.0:
				e["frost_cd"] = 9.5
				for c in state["critters"]:
					if String(c["pad_id"]) != "" and float(c["frozen_timer"]) <= 0.0:
						c["frozen_timer"] = 5.0
						SoundFX.play("splash")
						_add_floater(float(c["x"]), float(c["z"]), "❄️ 被冰封! 按E/J砸冰!", Color(0.56, 0.88, 0.96), 16)
						break

		if String(e["kind"]) == "arson" and not bool(e["ability_done"]) and float(e["x"]) >= -8.0 and float(e["x"]) <= 8.0:
			for w in state["woks"]:
				if not bool(w["on_fire"]) and Vector2(float(e["x"]), float(e["z"])).distance_to(Vector2(float(w["x"]), float(w["z"]))) < 7.0:
					e["ability_done"] = true
					w["on_fire"] = true
					SoundFX.play("alert")
					_add_floater(float(w["x"]), float(w["z"]), "🔥 纵火兵点火了! 快浇冰水!", Color(1.0, 0.30, 0.42), 16)
					break

		var fmult: float = (0.22 if float(state["time_freeze_timer"]) > 0.0 else 1.0) * (0.55 if float(state["zen_domain_timer"]) > 0.0 else 1.0)
		var smult: float = (1.0 - float(e["slow_amt"]) if float(e["slow_timer"]) > 0.0 else 1.0) * fmult

		if not bool(e["is_boss"]) and not bool(e["flying"]):
			var blocked: bool = false
			for tr in state["trees"]:
				if Vector2(float(e["x"]), float(e["z"])).distance_to(Vector2(float(tr["x"]), float(tr["z"]))) < 1.8:
					blocked = true
					break
			if blocked:
				alive_en.append(e)
				continue
			for c in state["critters"]:
				if String(c["kind"]) == "turtle" and String(c["pad_id"]) != "" and not bool(c["grumpy"]) and float(c["frozen_timer"]) <= 0.0 \
				and Vector2(float(e["x"]), float(e["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 1.6:
					e["attack_cd"] = float(e["attack_cd"]) - dt * fmult
					if float(e["attack_cd"]) <= 0.0:
						e["attack_cd"] = 0.85
						c["hp"] = float(c["hp"]) - (18.0 if String(e["kind"]) == "knight" else 11.0)
						var th: float = float(GameData.get_critter("turtle")["thorns"][int(c["level"]) - 1])
						if th > 0.0:
							e["hp"] = float(e["hp"]) - th
						if float(c["hp"]) <= 0.0:
							c["hp"] = 0.0
							c["grumpy"] = true
							SoundFX.play("alert")
							_add_floater(float(c["x"]), float(c["z"]), "🐢 胖石龟罢工! 按E/J敲铃!", Color(1.0, 0.56, 0.68), 16)
					blocked = true
					break
			if blocked:
				alive_en.append(e)
				continue

		var wp: Vector3 = e["path"][int(e["wp"])]
		var dx: float = wp.x - float(e["x"])
		var dz: float = wp.z - float(e["z"])
		var dist: float = sqrt(dx * dx + dz * dz)
		if dist < 0.35:
			e["wp"] = int(e["wp"]) + 1
			if int(e["wp"]) >= e["path"].size():
				state["base_hp"] = maxi(0, int(state["base_hp"]) - int(e["dmg_base"]))
				state["dragon_hurt_timer"] = 0.8
				state["shake"] = 0.35
				SoundFX.play("alert")
				_add_floater(13.0, 0.0, "吵醒幼龙! -%d" % int(e["dmg_base"]), Color(1.0, 0.30, 0.42), 19)
				if is_instance_valid(e["node"]):
					e["node"].queue_free()
				continue
		else:
			e["dx"] = dx / dist
			e["dz"] = dz / dist
			e["x"] = float(e["x"]) + float(e["dx"]) * float(e["speed"]) * smult * dt
			e["z"] = float(e["z"]) + float(e["dz"]) * float(e["speed"]) * smult * dt
		alive_en.append(e)
	state["enemies"] = alive_en

	# Projectiles
	var keep_pr: Array = []
	for pr in state["projectiles"]:
		if pr["target"] is Dictionary and float(pr["target"].get("hp", 0.0)) > 0.0:
			pr["tx"] = float(pr["target"]["x"])
			pr["tz"] = float(pr["target"]["z"])
		var dx: float = float(pr["tx"]) - float(pr["x"])
		var dz: float = float(pr["tz"]) - float(pr["z"])
		var d: float = sqrt(dx * dx + dz * dz)
		if d <= float(pr["speed"]) * dt + 0.45:
			if float(pr["aoe"]) > 0.0:
				SoundFX.play("boom_big" if String(pr["kind"]) in ["super_fire", "combo_fire", "gold_cannon"] else "boom")
				_spawn_particles(float(pr["tx"]), float(pr["tz"]), Color(1.0, 0.62, 0.22), 10)
				_spawn_shock_ring(float(pr["tx"]), float(pr["tz"]), float(pr["aoe"]), Color(1.0, 0.82, 0.28) if bool(pr["is_combo_ammo"]) else Color(1.0, 0.48, 0.30), 0.3)
				for e in state["enemies"]:
					if Vector2(float(pr["tx"]), float(pr["tz"])).distance_to(Vector2(float(e["x"]), float(e["z"]))) <= float(pr["aoe"]):
						_apply_damage(e, float(pr["dmg"]), pr)
						if float(pr["knockback"]) > 0.0:
							e["x"] = maxf(-16.0, float(e["x"]) - float(pr["knockback"]))
						if float(pr["slow"]) > 0.0:
							e["slow_timer"] = maxf(float(e["slow_timer"]), float(pr["status_dur"]))
							e["slow_amt"] = maxf(float(e["slow_amt"]), float(pr["slow"]))
						if bool(pr["apply_acid"]):
							e["acid_timer"] = maxf(float(e["acid_timer"]), float(pr["status_dur"]))
			elif pr["target"] is Dictionary and float(pr["target"].get("hp", 0.0)) > 0.0:
				_apply_damage(pr["target"], float(pr["dmg"]), pr)
				if bool(pr["bounty_mark"]):
					pr["target"]["bounty_mark"] = true
				if bool(pr["apply_acid"]):
					pr["target"]["acid_timer"] = maxf(float(pr["target"]["acid_timer"]), float(pr["status_dur"]))
				_spawn_particles(float(pr["tx"]), float(pr["tz"]), Color(0.50, 0.93, 0.60), 4)
			if is_instance_valid(pr["node"]):
				pr["node"].queue_free()
		else:
			pr["x"] = float(pr["x"]) + (dx / d) * float(pr["speed"]) * dt
			pr["z"] = float(pr["z"]) + (dz / d) * float(pr["speed"]) * dt
			if is_instance_valid(pr["node"]):
				pr["node"].position = Vector3(float(pr["x"]), 0.95, float(pr["z"]))
			keep_pr.append(pr)
	state["projectiles"] = keep_pr

	# Check Win / Loss / Next Wave
	if int(state["base_hp"]) <= 0:
		_end_game(false)
		return
	var all_sp: bool = true
	for fl in state["spawned_flags"]:
		if not bool(fl):
			all_sp = false
			break
	if all_sp and state["enemies"].is_empty():
		var w: Dictionary = state["stage"]["waves"][int(state["wave_index"])]
		var bonus: int = int(w["reward_gold"])
		state["gold"] = int(state["gold"]) + bonus
		for pl in state["players"]:
			_award_xp(pl, 35)
		if int(state["wave_index"]) >= state["stage"]["waves"].size() - 1:
			_end_game(true)
		else:
			_open_upgrade_modal(bonus)

	_update_hud()


func _update_player(p: Dictionary, vx: float, vz: float, hold_interact: bool, dt: float) -> void:
	for k in ["swing_anim", "sk1_cd", "ult_cd", "rage_timer", "boost_timer", "stun_timer"]:
		if float(p[k]) > 0.0:
			p[k] = maxf(0.0, float(p[k]) - dt)

	if p["launch_fly"] is Dictionary:
		var lf: Dictionary = p["launch_fly"]
		lf["t"] = float(lf["t"]) + dt
		var frac: float = minf(1.0, float(lf["t"]) / float(lf["dur"]))
		p["x"] = lerpf(float(lf["sx"]), float(lf["tx"]), frac)
		p["z"] = lerpf(float(lf["sz"]), float(lf["tz"]), frac)
		p["hop_arc"] = sin(frac * PI) * 3.2
		if frac >= 1.0:
			p["launch_fly"] = null
			p["hop_arc"] = 0.0
			SoundFX.play("drop")
		return

	if int(p["carried_by_teammate"]) > 0:
		for o in state["players"]:
			if int(o["id"]) == int(p["carried_by_teammate"]):
				p["x"] = float(o["x"])
				p["z"] = float(o["z"])
				p["hop_arc"] = 1.45
		return

	if String(p["hero_id"]) == "koala":
		if float(p["sleep_timer"]) > 0.0:
			p["sleep_timer"] = float(p["sleep_timer"]) - dt
			p["moving"] = false
			if float(p["sleep_timer"]) <= 0.0:
				_wake_koala_coop(p, null)
			return
		else:
			p["awake_timer"] = float(p["awake_timer"]) + dt
			var max_aw: float = 16.0 + float(GameData.get_skill_lv("koala", "caffeine")) * 4.0
			if float(p["awake_timer"]) >= max_aw:
				p["sleep_timer"] = 5.0
				SoundFX.play("snore")
				_add_floater(float(p["x"]), float(p["z"]), "🐨 考拉困倒大睡! 队友按E/J拍醒放天雷!", Color(1.0, 0.72, 0.80), 16)
				return

	# Hold E/J near Heavy Turret -> Co-op Aim-Charge!
	var aiming_map: Dictionary = state["coop"]["aiming"]
	if hold_interact and p["holding"] == null:
		var found: int = -1
		for c in state["critters"]:
			if bool(c["is_heavy"]) and String(c["pad_id"]) != "" and String(c["carried_by"]) == "" \
			and Vector2(float(p["x"]), float(p["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 2.6:
				c["aim_charge"] = minf(1.0, float(c["aim_charge"]) + dt * 0.9)
				found = int(c["id"])
				break
		if found >= 0:
			aiming_map[int(p["id"])] = found
		else:
			aiming_map.erase(int(p["id"]))
	else:
		aiming_map.erase(int(p["id"]))

	p["moving"] = (vx != 0.0 or vz != 0.0)
	var meta: Dictionary = GameData.get_hero(String(p["hero_id"]))
	var spd: float = float(meta["base_speed"]) * float(state["mods"]["speed_mult"])
	if float(p["rage_timer"]) > 0.0:
		spd *= 1.38
	if float(p["boost_timer"]) > 0.0:
		spd *= float(p["boost_mult"])
	if float(state["time_freeze_timer"]) > 0.0:
		spd *= 1.65
	if p["holding"] is Dictionary and String(p["holding"]["type"]) == "heavy_coop":
		spd *= 0.78

	var on_ice: bool = String(p["hero_id"]) != "capybara" and GameData.is_point_on_ice(int(state["stage_id"]), Vector3(float(p["x"]), 0.0, float(p["z"])))
	var mvx: float = 0.0
	var mvz: float = 0.0
	if bool(p["moving"]):
		var ln: float = sqrt(vx * vx + vz * vz)
		vx /= ln
		vz /= ln
		p["fx"] = vx
		p["fz"] = vz
		mvx = vx * spd * (1.15 if on_ice else 1.0)
		mvz = vz * spd * (1.15 if on_ice else 1.0)
	if on_ice:
		var bl: float = minf(1.0, dt * 5.0)
		p["glide_vx"] = lerpf(float(p["glide_vx"]), mvx, bl)
		p["glide_vz"] = lerpf(float(p["glide_vz"]), mvz, bl)
	else:
		p["glide_vx"] = mvx
		p["glide_vz"] = mvz

	var nx: float = float(p["x"]) + float(p["glide_vx"]) * dt
	var nz: float = float(p["z"]) + float(p["glide_vz"]) * dt
	if _is_walkable(nx, float(p["z"]), p):
		p["x"] = nx
	if _is_walkable(float(p["x"]), nz, p):
		p["z"] = nz

	var in_ch: bool = _is_in_chasm(float(p["x"]), float(p["z"]))
	p["swimming"] = (String(p["hero_id"]) == "platypus" and in_ch)
	p["hop_arc"] = (0.9 + absf(sin(float(state["time"]) * 12.0)) * 0.55) if (String(p["hero_id"]) == "kangaroo" and in_ch) else 0.0
	if String(p["hero_id"]) == "platypus" and bool(p["was_in_chasm"]) and not in_ch and p["holding"] == null:
		p["holding"] = {"type": "item", "kind": "ice_water"}
		_sync_player_hold_visual(p)
		SoundFX.play("splash")
		_add_floater(float(p["x"]), float(p["z"]), "🦆 上岸自带冰水!", Color(0.56, 0.88, 0.96), 14)
	p["was_in_chasm"] = in_ch

	if p["holding"] is Dictionary and String(p["holding"]["type"]) == "critter":
		var cr: Dictionary = p["holding"]["ref"]
		cr["x"] = float(p["x"]) + float(p["fx"]) * 0.9
		cr["z"] = float(p["z"]) + float(p["fz"]) * 0.9


func _find_enemy_in_range(x: float, z: float, rng: float) -> Dictionary:
	var best: Dictionary = {}
	var best_sc: float = -1e9
	for e in state["enemies"]:
		if Vector2(x, z).distance_to(Vector2(float(e["x"]), float(e["z"]))) <= rng:
			var sc: float = 99999.0 if e["carrying_critter"] != null else float(e["x"])
			if sc > best_sc:
				best_sc = sc
				best = e
	return best


# ==============================================================================
# 3D SYNC & ANIMATION LOOP
# ==============================================================================
func _sync_3d_scene(dt: float) -> void:
	if not current_diorama.is_empty():
		var dst: Dictionary = {}
		if not state.is_empty():
			var boss_sh: bool = false
			for e in state["enemies"]:
				if bool(e["is_boss"]) and float(e["coop_shield_hp"]) > 0.0:
					boss_sh = true
					break
			dst = {
				"gold": int(state["gold"]),
				"bridges": state["bridges"],
				"woks": state["woks"],
				"levers": [
					{"side": "left", "pulled": float(state["lever_left_timer"]) > 0.0},
					{"side": "right", "pulled": float(state["lever_right_timer"]) > 0.0}
				],
				"bells": [
					{"side": "left", "ring_timer": float(state["coop"]["bell_left_timer"])},
					{"side": "right", "ring_timer": float(state["coop"]["bell_right_timer"])}
				],
				"ult_ready": float(state["ult_energy"]) >= 100.0,
				"boss_shield_active": boss_sh,
				"dragon_sneeze_timer": float(state["dragon_sneeze_timer"]),
				"dragon_hurt_timer": float(state["dragon_hurt_timer"])
			}
		StageBuilderRef.update_stage(current_diorama, dst, dt, ui_clock)

	if current_screen == "title":
		camera.position = Vector3(sin(ui_clock * 0.25) * 4.2, 22.0, 21.5 + cos(ui_clock * 0.25) * 1.8)
		camera.look_at(Vector3(0.0, 0.2, 0.2), Vector3.UP)
		for sh in showcase_heroes:
			ModelFactory.animate_hero(sh["node"], {
				"id": 1, "hero_id": sh["hero_id"], "name": String(GameData.get_hero(sh["hero_id"])["short"]),
				"fx": sin(ui_clock * 0.8 + float(sh["phase"])) * 0.4, "fz": 1.0,
				"moving": true, "sleep_timer": 0.0, "awake_timer": 0.0, "swing_anim": 0.0, "hop_arc": 0.0
			}, dt, ui_clock)
	elif current_screen == "select":
		camera.position = Vector3(2.4 + sin(ui_clock * 0.3) * 1.2, 24.5, 22.0)
		camera.look_at(Vector3(2.0, -0.3, 0.5), Vector3.UP)
	elif current_screen == "play" and not state.is_empty():
		var sh_mag: float = float(state["shake"])
		var sx: float = randf_range(-0.5, 0.5) * sh_mag if sh_mag > 0.0 else 0.0
		var sz: float = randf_range(-0.5, 0.5) * sh_mag if sh_mag > 0.0 else 0.0
		camera.position = CAM_BASE_POS + Vector3(sx, 0.0, sz)
		camera.look_at(CAM_LOOK, Vector3.UP)

		for ap in state["altar_previews"]:
			ap["node"].rotation.y = ui_clock * 1.6 + float(ap["idx"])
			var owned: int = _count_critter(String(ap["kind"]))
			var cost: int = _get_summon_cost(String(ap["kind"]))
			var meta: Dictionary = GameData.get_critter(String(ap["kind"]))
			ap["label"].text = "%s 已满" % String(meta["short"]) if cost < 0 else "%s %dG (%d/%d)" % [String(meta["short"]), cost, owned, int(meta["cap"])]

		for p in state["players"]:
			p["node"].position = Vector3(float(p["x"]), 0.0, float(p["z"]))
			p["sleeping"] = float(p["sleep_timer"]) > 0.0
			var max_aw: float = 16.0 + float(GameData.get_skill_lv("koala", "caffeine")) * 4.0
			p["drowsy"] = clampf(float(p["awake_timer"]) / maxf(1.0, max_aw), 0.0, 1.0) if String(p["hero_id"]) == "koala" else 0.0
			p["drowsy_max"] = 1.0
			p["swing_t"] = float(p["swing_anim"])
			p["stun_t"] = float(p["stun_timer"])
			p["coop_carry"] = (p["holding"] is Dictionary and String(p["holding"].get("type", "")) == "heavy_coop")
			ModelFactory.animate_hero(p["node"], p, dt, float(state["time"]))

		for c in state["critters"]:
			var yoff: float = 0.95 if String(c["carried_by"]) != "" else (1.35 if String(c["stolen_by"]) != "" else 0.0)
			c["node"].position = Vector3(float(c["x"]), yoff, float(c["z"]))
			var ucost: int = _get_upgrade_cost(c)
			var show_upg: int = 0
			if ucost > 0 and int(state["gold"]) >= ucost:
				for pl in state["players"]:
					if Vector2(float(pl["x"]), float(pl["z"])).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 2.6:
						show_upg = ucost
						break
			c["frozen"] = float(c["frozen_timer"]) > 0.0
			c["freeze_t"] = float(c["frozen_timer"])
			c["combo"] = bool(c["combo_powered"]) or float(c["aim_charge"]) >= 0.45
			c["aim_ring"] = float(c["aim_charge"]) > 0.05
			c["can_upgrade"] = show_upg > 0
			c["loaded"] = _is_critter_loaded(c)
			if String(c["kind"]) == "dragon":
				c["ammo"] = int(c["charges"])
			c["needs_coop"] = (state["coop"]["heavy_waiting"] is Dictionary and state["coop"]["heavy_waiting"]["critter"] == c)
			ModelFactory.animate_critter(c["node"], c, dt, float(state["time"]), show_upg)

		for e in state["enemies"]:
			e["node"].position = Vector3(float(e["x"]), 0.0, float(e["z"]))
			e["fx"] = float(e["dx"])
			e["fz"] = float(e["dz"])
			e["stun_t"] = float(e["stun_timer"])
			e["slow_t"] = float(e["slow_timer"])
			e["acid_t"] = float(e["acid_timer"])
			e["vuln_t"] = float(e["vuln_timer"])
			e["hit_t"] = float(e["hit_flash"])
			e["shield"] = float(e["coop_shield_hp"])
			e["shield_max"] = float(e["coop_shield_max"])
			ModelFactory.animate_enemy(e["node"], e, dt, float(state["time"]))

		# Update 3D Co-op Tether Beam between P1 & P2 during Heavy Carry!
		if state["coop"]["heavy_carrier"] is Dictionary and state["players"].size() >= 2:
			var p1: Dictionary = state["players"][0]
			var p2: Dictionary = state["players"][1]
			var a := Vector3(float(p1["x"]), 0.9, float(p1["z"]))
			var b := Vector3(float(p2["x"]), 0.9, float(p2["z"]))
			var diff := b - a
			var len_d: float = maxf(0.1, diff.length())
			tether_beam.visible = true
			tether_beam.position = (a + b) * 0.5
			tether_beam.scale = Vector3(1.0, len_d, 1.0)
			tether_beam.rotation = Vector3(0.0, -atan2(diff.z, diff.x), PI * 0.5)
		else:
			tether_beam.visible = false

		# Update Particles, Rings, Bolts, Floaters
		var kp: Array = []
		for pt in state["particles"]:
			pt["life"] = float(pt["life"]) - dt
			if float(pt["life"]) <= 0.0:
				if is_instance_valid(pt["node"]):
					pt["node"].queue_free()
			else:
				pt["vy"] = float(pt["vy"]) - 9.8 * dt
				var nd: Node3D = pt["node"]
				nd.position += Vector3(float(pt["vx"]) * dt, float(pt["vy"]) * dt, float(pt["vz"]) * dt)
				nd.position.y = maxf(0.08, nd.position.y)
				nd.scale = Vector3.ONE * maxf(0.05, float(pt["life"]) / float(pt["max_life"]))
				kp.append(pt)
		state["particles"] = kp

		var kr: Array = []
		for r in state["fx_rings"]:
			r["life"] = float(r["life"]) - dt
			if float(r["life"]) <= 0.0:
				if is_instance_valid(r["node"]):
					r["node"].queue_free()
			else:
				var prog: float = 1.0 - float(r["life"]) / float(r["max_life"])
				var rad: float = 0.4 + prog * float(r["max_r"])
				r["node"].scale = Vector3(rad, 0.25, rad)
				r["mat"].albedo_color.a = (1.0 - prog) * 0.85
				kr.append(r)
		state["fx_rings"] = kr

		var kb: Array = []
		for b in state["fx_bolts"]:
			b["life"] = float(b["life"]) - dt
			if float(b["life"]) <= 0.0:
				if is_instance_valid(b["node"]):
					b["node"].queue_free()
			else:
				b["mat"].albedo_color.a = float(b["life"]) / float(b["max_life"])
				kb.append(b)
		state["fx_bolts"] = kb

		var kf: Array = []
		for fl in state["floaters"]:
			fl["life"] = float(fl["life"]) - dt
			fl["y"] = float(fl["y"]) + 1.45 * dt
			if float(fl["life"]) <= 0.0:
				if is_instance_valid(fl["label"]):
					fl["label"].queue_free()
			else:
				var sp: Vector2 = camera.unproject_position(Vector3(float(fl["x"]), float(fl["y"]), float(fl["z"])))
				var lbl: Label = fl["label"]
				lbl.position = sp - lbl.size * 0.5
				lbl.modulate.a = minf(1.0, (float(fl["life"]) / float(fl["max_life"])) * 1.5)
				kf.append(fl)
		state["floaters"] = kf


# ==============================================================================
# NATIVE GODOT 4 NINTENDO-STYLE UI BUILDER & UPDATER
# ==============================================================================
func _make_style(bg: Color, border: Color = Color(0.14, 0.08, 0.20), radius: int = 16, border_w: int = 3, pad_h: int = 12, pad_v: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.08, 0.04, 0.14, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 4)
	return sb


func _make_btn(text: String, bg: Color, fg: Color = Color(0.14, 0.08, 0.20), font_sz: int = 17) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", font_sz)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_stylebox_override("normal", _make_style(bg, Color(0.14, 0.08, 0.20), 16, 3, 18, 10))
	b.add_theme_stylebox_override("hover", _make_style(bg.lightened(0.08), Color(0.14, 0.08, 0.20), 16, 3, 18, 10))
	b.add_theme_stylebox_override("pressed", _make_style(bg.darkened(0.08), Color(0.14, 0.08, 0.20), 16, 3, 18, 10))
	return b


func _build_ui() -> void:
	floaters_container = Control.new()
	floaters_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	floaters_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(floaters_container)

	_build_title_ui()
	_build_select_ui()
	_build_play_hud_ui()
	_build_modals_ui()


func _build_title_ui() -> void:
	ui_title = Control.new()
	ui_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui_title)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 12)
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 28)
	m.add_theme_constant_override("margin_right", 28)
	m.add_theme_constant_override("margin_top", 20)
	m.add_theme_constant_override("margin_bottom", 26)
	m.add_child(vbox)
	ui_title.add_child(m)

	# Top bar
	var top := HBoxContainer.new()
	var ver_p := PanelContainer.new()
	ver_p.add_theme_stylebox_override("panel", _make_style(Color(0.15, 0.09, 0.22, 0.90), Color(0.14, 0.08, 0.20), 20, 3, 16, 6))
	var ver_l := Label.new()
	ver_l.text = "✨ OverRushed v1.0 · Godot 4.4 任天堂 2.5D · 强制双人强协作版"
	ver_l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	ver_l.add_theme_font_size_override("font_size", 14)
	ver_p.add_child(ver_l)
	top.add_child(ver_p)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	btn_mute_title = _make_btn("🔊 音效开", Color(0.18, 0.11, 0.26, 0.92), Color(1, 0.96, 0.88), 14)
	btn_mute_title.pressed.connect(_on_toggle_mute)
	top.add_child(btn_mute_title)
	vbox.add_child(top)

	# Logo
	var logo_box := VBoxContainer.new()
	logo_box.alignment = BoxContainer.ALIGNMENT_CENTER
	var logo := Label.new()
	logo.text = "OVERRUSHED"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 76)
	logo.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
	logo.add_theme_color_override("font_outline_color", Color(0.14, 0.08, 0.20))
	logo.add_theme_constant_override("outline_size", 16)
	logo_box.add_child(logo)
	var sub_p := PanelContainer.new()
	sub_p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub_p.add_theme_stylebox_override("panel", _make_style(Color(0.90, 0.22, 0.32), Color(0.14, 0.08, 0.20), 16, 3, 22, 7))
	var sub_l := Label.new()
	sub_l.text = "活体魔兽工坊 · 双人同场动态协作塔防 (Godot 4)"
	sub_l.add_theme_color_override("font_color", Color.WHITE)
	sub_l.add_theme_font_size_override("font_size", 18)
	sub_p.add_child(sub_l)
	logo_box.add_child(sub_p)
	vbox.add_child(logo_box)

	var mid_sp := Control.new()
	mid_sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(mid_sp)

	# Co-op Highlights Strip
	var strip := HBoxContainer.new()
	strip.alignment = BoxContainer.ALIGNMENT_CENTER
	strip.add_theme_constant_override("separation", 10)
	for tip in ["🌟 一传一接 → 双人超能弹", "🤝 双人合抬重炮 / 瞄准3×超载", "🔔 同步敲双钟 → 击碎Boss护盾", "🌈 Q+U同放 → 双雄虹光天罚"]:
		var tp := PanelContainer.new()
		tp.add_theme_stylebox_override("panel", _make_style(Color(1.0, 0.97, 0.90, 0.95), Color(0.14, 0.08, 0.20), 14, 3, 12, 6))
		var tl := Label.new()
		tl.text = tip
		tl.add_theme_color_override("font_color", Color(0.14, 0.08, 0.20))
		tl.add_theme_font_size_override("font_size", 13)
		tp.add_child(tl)
		strip.add_child(tp)
	vbox.add_child(strip)

	# Action Dock
	var dock := HBoxContainer.new()
	dock.alignment = BoxContainer.ALIGNMENT_CENTER
	dock.add_theme_constant_override("separation", 14)
	var b_start := _make_btn("🎮 开始双人冒险", Color(0.94, 0.32, 0.30), Color.WHITE, 19)
	b_start.pressed.connect(func(): SoundFX.play("click"); _show_screen("select"))
	var b_hero := _make_btn("🦸 五大动物英雄", Color(1.0, 0.80, 0.26), Color(0.14, 0.08, 0.20), 18)
	b_hero.pressed.connect(func(): SoundFX.play("click"); _open_hero_hall(GameData.HERO_IDS[p1_hero_idx]))
	var b_coop := _make_btn("🤝 双人必看机制", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 17)
	b_coop.pressed.connect(func(): SoundFX.play("click"); modal_coop.visible = true)
	dock.add_child(b_start)
	dock.add_child(b_hero)
	dock.add_child(b_coop)
	vbox.add_child(dock)


func _build_select_ui() -> void:
	ui_select = Control.new()
	ui_select.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_select.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui_select)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 18)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_top", 14)
	m.add_theme_constant_override("margin_bottom", 14)
	ui_select.add_child(m)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	m.add_child(hbox)

	# Left: Stage Cards + Live Preview Space + Co-op Tips
	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.add_theme_constant_override("separation", 10)
	hbox.add_child(left_v)

	var ltop := HBoxContainer.new()
	var b_back := _make_btn("← 封面", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 14)
	b_back.pressed.connect(func(): SoundFX.play("click"); _show_screen("title"))
	ltop.add_child(b_back)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", _make_style(Color(0.15, 0.09, 0.22, 0.90), Color(0.14, 0.08, 0.20), 14, 3, 14, 6))
	var bl := Label.new()
	bl.text = "🎥 Godot 4 实时 2.5D 立体沙盘预览（点击下方切换关卡）"
	bl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88))
	badge.add_child(bl)
	ltop.add_child(badge)
	left_v.add_child(ltop)

	var lsp := Control.new()
	lsp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_v.add_child(lsp)

	var scards := HBoxContainer.new()
	scards.add_theme_constant_override("separation", 10)
	left_v.add_child(scards)
	select_refs["stage_cards"] = scards

	# Right Setup Panel
	var pane := PanelContainer.new()
	pane.custom_minimum_size = Vector2(430, 0)
	pane.add_theme_stylebox_override("panel", _make_style(Color(0.98, 0.93, 0.82), Color(0.14, 0.08, 0.20), 22, 4, 15, 13))
	hbox.add_child(pane)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 9)
	pane.add_child(pv)

	var st_title := Label.new()
	st_title.add_theme_font_size_override("font_size", 18)
	st_title.add_theme_color_override("font_color", Color(0.62, 0.13, 0.11))
	pv.add_child(st_title)
	select_refs["st_title"] = st_title

	var st_desc := Label.new()
	st_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st_desc.add_theme_font_size_override("font_size", 13)
	st_desc.add_theme_color_override("font_color", Color(0.26, 0.18, 0.32))
	pv.add_child(st_desc)
	select_refs["st_desc"] = st_desc

	var d_hdr := Label.new()
	d_hdr.text = "1. 出战防御塔（6 选 4 · 带入 4 格祭坛）"
	d_hdr.add_theme_font_size_override("font_size", 13)
	d_hdr.add_theme_color_override("font_color", Color(0.22, 0.14, 0.32))
	pv.add_child(d_hdr)
	select_refs["deck_hdr"] = d_hdr

	var dgrid := GridContainer.new()
	dgrid.columns = 3
	dgrid.add_theme_constant_override("h_separation", 6)
	dgrid.add_theme_constant_override("v_separation", 6)
	pv.add_child(dgrid)
	select_refs["deck_grid"] = dgrid

	var m_hdr := Label.new()
	m_hdr.text = "2. 协作模式"
	m_hdr.add_theme_font_size_override("font_size", 13)
	pv.add_child(m_hdr)
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 8)
	var b2p := _make_btn("👥 双人同屏强协作", Color(1.0, 0.80, 0.26), Color(0.14, 0.08, 0.20), 13)
	b2p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b2p.pressed.connect(func(): SoundFX.play("click"); is_two_player = true; _refresh_select_ui())
	var b1p := _make_btn("🧑 单人试玩", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 13)
	b1p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b1p.pressed.connect(func(): SoundFX.play("click"); is_two_player = false; _refresh_select_ui())
	mrow.add_child(b2p)
	mrow.add_child(b1p)
	pv.add_child(mrow)
	select_refs["b2p"] = b2p
	select_refs["b1p"] = b1p

	var hrow_hdr := HBoxContainer.new()
	var hl := Label.new()
	hl.text = "3. 出战 3D 英雄（点击切换）"
	hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hl.add_theme_font_size_override("font_size", 13)
	hrow_hdr.add_child(hl)
	var b_sk := _make_btn("⭐ 技能树", Color(1.0, 0.80, 0.26), Color(0.14, 0.08, 0.20), 12)
	b_sk.pressed.connect(func(): SoundFX.play("click"); _open_hero_hall(GameData.HERO_IDS[p1_hero_idx]))
	hrow_hdr.add_child(b_sk)
	pv.add_child(hrow_hdr)

	var hpick := HBoxContainer.new()
	hpick.add_theme_constant_override("separation", 8)
	var bp1 := _make_btn("P1 · 考拉", Color(0.18, 0.12, 0.28), Color(0.56, 0.88, 1.0), 14)
	bp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bp1.pressed.connect(func(): SoundFX.play("click"); p1_hero_idx = (p1_hero_idx + 1) % GameData.HERO_IDS.size(); _refresh_select_ui())
	var bp2 := _make_btn("P2 · 袋鼠", Color(0.18, 0.12, 0.28), Color(1.0, 0.65, 0.78), 14)
	bp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bp2.pressed.connect(func(): SoundFX.play("click"); p2_hero_idx = (p2_hero_idx + 1) % GameData.HERO_IDS.size(); _refresh_select_ui())
	hpick.add_child(bp1)
	hpick.add_child(bp2)
	pv.add_child(hpick)
	select_refs["bp1"] = bp1
	select_refs["bp2"] = bp2

	var psp := Control.new()
	psp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(psp)

	var b_go := _make_btn("⚔️ 双人守卫工坊！", Color(0.92, 0.26, 0.28), Color.WHITE, 18)
	b_go.pressed.connect(_start_match)
	pv.add_child(b_go)
	select_refs["b_go"] = b_go


func _refresh_select_ui() -> void:
	var scards: HBoxContainer = select_refs["stage_cards"]
	_clear_children(scards)
	for sid in GameData.STAGE_IDS:
		var s: Dictionary = GameData.get_stage(sid)
		var stars: int = GameData.get_best_stars(sid)
		var star_txt: String = "★".repeat(stars) + "☆".repeat(3 - stars)
		var btn := _make_btn("第 %d 关 · %s\n%s · %s" % [sid, String(s["short_name"]), String(s["waves_label"]), star_txt],
			Color(1.0, 0.82, 0.30) if selected_stage == sid else Color(1.0, 0.96, 0.88), Color(0.14, 0.08, 0.20), 14)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cap_sid: int = sid
		btn.pressed.connect(func(): SoundFX.play("click"); selected_stage = cap_sid; _load_diorama(cap_sid); _refresh_select_ui())
		scards.add_child(btn)

	var cur: Dictionary = GameData.get_stage(selected_stage)
	select_refs["st_title"].text = "第 %d 关 · %s (%s)" % [selected_stage, String(cur["title"]), String(cur["waves_label"])]
	select_refs["st_desc"].text = "%s\n关底：%s · 初始 %dG" % [String(cur["desc"]), String(cur["boss_label"]), int(cur["start_gold"])]
	select_refs["deck_hdr"].text = "1. 出战防御塔（6 选 4 · 已选 %d / 4）" % selected_deck.size()

	var dgrid: GridContainer = select_refs["deck_grid"]
	_clear_children(dgrid)
	for cid in GameData.CRITTER_IDS:
		var m: Dictionary = GameData.get_critter(cid)
		var picked: bool = selected_deck.has(cid)
		var htag: String = "[重炮]" if bool(m["heavy"]) else ""
		var btn := _make_btn("%s %s\n%s %dG" % [String(m["emoji"]), String(m["short"]), htag, int(m["cost"])],
			Color(1.0, 0.84, 0.34) if picked else Color(1.0, 0.97, 0.90), Color(0.14, 0.08, 0.20), 12)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cap_cid: String = cid
		btn.pressed.connect(func():
			SoundFX.play("click")
			if selected_deck.has(cap_cid):
				if selected_deck.size() > 1:
					selected_deck.erase(cap_cid)
			else:
				if selected_deck.size() >= GameData.MAX_DECK:
					selected_deck.pop_front()
				selected_deck.append(cap_cid)
			_refresh_select_ui()
		)
		dgrid.add_child(btn)

	select_refs["b2p"].add_theme_stylebox_override("normal", _make_style(Color(1.0, 0.80, 0.26) if is_two_player else Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 14, 3, 10, 7))
	select_refs["b1p"].add_theme_stylebox_override("normal", _make_style(Color(1.0, 0.80, 0.26) if not is_two_player else Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 14, 3, 10, 7))

	var h1: Dictionary = GameData.get_hero(GameData.HERO_IDS[p1_hero_idx])
	var h2: Dictionary = GameData.get_hero(GameData.HERO_IDS[p2_hero_idx])
	var pr1: Dictionary = GameData.get_hero_progress(String(h1["id"]))
	var pr2: Dictionary = GameData.get_hero_progress(String(h2["id"]))
	select_refs["bp1"].text = "%s P1·%s (Lv.%d)" % [String(h1["emoji"]), String(h1["short"]), int(pr1["level"])]
	select_refs["bp2"].text = "%s P2·%s (Lv.%d)" % [String(h2["emoji"]), String(h2["short"]), int(pr2["level"])]
	select_refs["bp2"].disabled = not is_two_player
	select_refs["b_go"].text = "⚔️ 双人协作守卫工坊！" if is_two_player else "⚔️ 单人试玩工坊！"


func _build_play_hud_ui() -> void:
	ui_play = Control.new()
	ui_play.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_play.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui_play)

	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 10)
	ui_play.add_child(m)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(vbox)

	# Top HUD
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	lbl_hud_gold = _add_hud_chip(top, "🪙 185G", Color(0.32, 0.20, 0.06, 0.92), Color(1.0, 0.88, 0.45))
	lbl_hud_wave = _add_hud_chip(top, "🌊 1/5", Color(0.15, 0.09, 0.22, 0.90), Color(1, 0.96, 0.88))
	lbl_hud_hp = _add_hud_chip(top, "❤️ 10/10", Color(0.15, 0.09, 0.22, 0.90), Color(1, 0.96, 0.88))
	lbl_hud_coop = _add_hud_chip(top, "🤝 默契 0", Color(0.28, 0.09, 0.46, 0.92), Color(0.95, 0.84, 1.0))
	lbl_hud_ult = _add_hud_chip(top, "🤧 0%", Color(0.15, 0.09, 0.22, 0.90), Color(1, 0.96, 0.88))
	lbl_hud_kills = _add_hud_chip(top, "🏆 0", Color(0.15, 0.09, 0.22, 0.90), Color(1, 0.96, 0.88))

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	var b_h := _make_btn("⭐ 加点", Color(1.0, 0.80, 0.26), Color(0.14, 0.08, 0.20), 13)
	b_h.pressed.connect(func(): SoundFX.play("click"); _open_hero_hall(String(state["players"][0]["hero_id"])))
	btn_mute_play = _make_btn("🔊 音效", Color(0.18, 0.11, 0.26, 0.92), Color(1, 0.96, 0.88), 13)
	btn_mute_play.pressed.connect(_on_toggle_mute)
	var b_p := _make_btn("⏸ 暂停", Color(0.18, 0.11, 0.26, 0.92), Color(1, 0.96, 0.88), 13)
	b_p.pressed.connect(func(): if not state.is_empty(): state["paused"] = true; modal_pause.visible = true)
	var b_m := _make_btn("🗺️ 选关", Color(0.18, 0.11, 0.26, 0.92), Color(1, 0.96, 0.88), 13)
	b_m.pressed.connect(func(): SoundFX.play("click"); _show_screen("select"))
	for b in [b_h, btn_mute_play, b_p, b_m]:
		top.add_child(b)
	vbox.add_child(top)

	# Wave Banner + Co-op Alert
	panel_wave_banner = PanelContainer.new()
	panel_wave_banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel_wave_banner.add_theme_stylebox_override("panel", _make_style(Color(1.0, 0.96, 0.88, 0.95), Color(0.14, 0.08, 0.20), 18, 3, 24, 8))
	var wbv := VBoxContainer.new()
	lbl_wb_title = Label.new()
	lbl_wb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_wb_title.add_theme_font_size_override("font_size", 18)
	lbl_wb_title.add_theme_color_override("font_color", Color(0.72, 0.12, 0.12))
	lbl_wb_sub = Label.new()
	lbl_wb_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_wb_sub.add_theme_font_size_override("font_size", 13)
	lbl_wb_sub.add_theme_color_override("font_color", Color(0.22, 0.14, 0.32))
	wbv.add_child(lbl_wb_title)
	wbv.add_child(lbl_wb_sub)
	panel_wave_banner.add_child(wbv)
	vbox.add_child(panel_wave_banner)

	panel_coop_alert = PanelContainer.new()
	panel_coop_alert.visible = false
	panel_coop_alert.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel_coop_alert.add_theme_stylebox_override("panel", _make_style(Color(1.0, 0.82, 0.28, 0.96), Color(0.14, 0.08, 0.20), 20, 3, 18, 6))
	lbl_coop_alert = Label.new()
	lbl_coop_alert.add_theme_font_size_override("font_size", 14)
	lbl_coop_alert.add_theme_color_override("font_color", Color(0.14, 0.08, 0.20))
	panel_coop_alert.add_child(lbl_coop_alert)
	vbox.add_child(panel_coop_alert)

	var vsp := Control.new()
	vsp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vsp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(vsp)

	# Bottom Hero Dock
	var bot := HBoxContainer.new()
	bot.alignment = BoxContainer.ALIGNMENT_CENTER
	bot.add_theme_constant_override("separation", 12)
	p1_hud_labels = _build_hero_hud_card(bot, Color(0.30, 0.78, 0.95))
	var ctrl_p := PanelContainer.new()
	ctrl_p.add_theme_stylebox_override("panel", _make_style(Color(0.14, 0.08, 0.22, 0.85), Color(0.36, 0.25, 0.48), 18, 2, 14, 6))
	var cl := Label.new()
	cl.text = "P1: WASD走 F抱/喂 G扔 E互动/敲钟/蓄力 Q/R技   |   P2: 方向键 K抱/喂 L扔 J互动/敲钟/蓄力 U/O技"
	cl.add_theme_font_size_override("font_size", 12)
	cl.add_theme_color_override("font_color", Color(0.95, 0.92, 1.0))
	ctrl_p.add_child(cl)
	bot.add_child(ctrl_p)
	p2_hud_labels = _build_hero_hud_card(bot, Color(1.0, 0.42, 0.56))
	vbox.add_child(bot)


func _add_hud_chip(parent: HBoxContainer, text: String, bg: Color, fg: Color) -> Label:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _make_style(bg, Color(0.14, 0.08, 0.20), 13, 3, 11, 5))
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", fg)
	p.add_child(l)
	parent.add_child(p)
	return l


func _build_hero_hud_card(parent: HBoxContainer, border_col: Color) -> Dictionary:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _make_style(Color(0.15, 0.09, 0.22, 0.92), border_col, 15, 3, 12, 6))
	var v := VBoxContainer.new()
	var name_l := Label.new()
	name_l.add_theme_font_size_override("font_size", 13)
	name_l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	var sub_l := Label.new()
	sub_l.add_theme_font_size_override("font_size", 11)
	sub_l.add_theme_color_override("font_color", Color(0.94, 0.90, 1.0))
	v.add_child(name_l)
	v.add_child(sub_l)
	p.add_child(v)
	parent.add_child(p)
	return {"panel": p, "name": name_l, "sub": sub_l}


func _update_hud() -> void:
	if state.is_empty():
		return
	lbl_hud_gold.text = "🪙 %dG" % int(state["gold"])
	lbl_hud_wave.text = "🌊 %d / %d" % [int(state["wave_index"]) + 1, state["stage"]["waves"].size()]
	lbl_hud_hp.text = "❤️ %d / %d" % [int(state["base_hp"]), int(state["max_base_hp"])]
	lbl_hud_coop.text = "🤝 默契 %d" % int(state["coop"]["synergy_score"])
	var pct: int = int(state["ult_energy"])
	lbl_hud_ult.text = "🤧 100% 拉双杆!" if pct >= 100 else "🤧 %d%%" % pct
	lbl_hud_kills.text = "🏆 %d" % int(state["kills"])

	var alert: String = ""
	var coop: Dictionary = state["coop"]
	var boss_sh: bool = false
	for e in state["enemies"]:
		if bool(e["is_boss"]) and float(e["coop_shield_hp"]) > 0.0:
			boss_sh = true
			break
	if float(coop["bell_left_timer"]) > 0.0 and float(coop["bell_right_timer"]) <= 0.0:
		alert = "🔔 左侧共鸣钟已响 (%.1fs)！队友快敲右侧钟楼破盾！" % float(coop["bell_left_timer"])
	elif float(coop["bell_right_timer"]) > 0.0 and float(coop["bell_left_timer"]) <= 0.0:
		alert = "🔔 右侧共鸣钟已响 (%.1fs)！队友快敲左侧钟楼破盾！" % float(coop["bell_right_timer"])
	elif coop["heavy_waiting"] is Dictionary:
		alert = "🤝 队友正在等合抬重炮！快跑过去按 F / K 一起抬！"
	elif boss_sh:
		alert = "🛡️ Boss 开启双人共鸣护盾！同步敲两侧钟楼，或接力抛投合成🌟合体弹破盾！"
	panel_coop_alert.visible = (alert != "")
	lbl_coop_alert.text = alert

	for idx in range(2):
		var refs: Dictionary = p1_hud_labels if idx == 0 else p2_hud_labels
		if idx >= state["players"].size():
			refs["panel"].visible = false
			continue
		refs["panel"].visible = true
		var p: Dictionary = state["players"][idx]
		var meta: Dictionary = GameData.get_hero(String(p["hero_id"]))
		var pr: Dictionary = GameData.get_hero_progress(String(p["hero_id"]))
		var k1: String = "Q" if idx == 0 else "U"
		var ku: String = "R" if idx == 0 else "O"
		refs["name"].text = "%s %s Lv.%d %s" % [String(meta["emoji"]), String(p["name"]), int(pr["level"]), "(+%d点)" % int(pr["points"]) if int(pr["points"]) > 0 else ""]
		var sk_txt: String = "%s就绪" % k1 if float(p["sk1_cd"]) <= 0.0 else "%s %ds" % [k1, int(ceil(float(p["sk1_cd"])))]
		var ult_lv: int = GameData.get_skill_lv(String(p["hero_id"]), String(meta["skills"][4]["id"]))
		var u_txt: String = "%s未点" % ku if ult_lv <= 0 else ("%s就绪" % ku if float(p["ult_cd"]) <= 0.0 else "%s %ds" % [ku, int(ceil(float(p["ult_cd"])))])
		var st_txt: String = "🌟手持合体弹!" if (p["holding"] is Dictionary and String(p["holding"].get("kind", "")) == "combo_core") else ("💤熟睡中!" if float(p["sleep_timer"]) > 0.0 else String(meta["role"]))
		refs["sub"].text = "[%s]  [%s]  ·  %s" % [sk_txt, u_txt, st_txt]


func _build_modals_ui() -> void:
	# 1. Hero Hall Modal
	modal_heroes = _make_modal_shell("🦸 五大 3D 动物英雄 · KR 5 格技能树", Vector2(880, 580))
	var hv: VBoxContainer = modal_heroes.get_meta("body")
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 6)
	hv.add_child(tabs)
	hall_refs["tabs"] = tabs
	var info_l := Label.new()
	info_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_l.add_theme_font_size_override("font_size", 13)
	info_l.add_theme_color_override("font_color", Color(0.22, 0.14, 0.32))
	hv.add_child(info_l)
	hall_refs["info"] = info_l
	var sk_list := VBoxContainer.new()
	sk_list.add_theme_constant_override("separation", 6)
	hv.add_child(sk_list)
	hall_refs["sk_list"] = sk_list
	var h_act := HBoxContainer.new()
	h_act.alignment = BoxContainer.ALIGNMENT_CENTER
	h_act.add_theme_constant_override("separation", 12)
	var b_rst := _make_btn("🔄 免费洗点", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 15)
	b_rst.pressed.connect(func(): SoundFX.play("bell"); GameData.reset_skills(active_hall_hero); _render_hero_hall())
	var b_ok := _make_btn("✅ 完成加点", Color(0.92, 0.26, 0.28), Color.WHITE, 15)
	b_ok.pressed.connect(_close_hero_hall)
	h_act.add_child(b_rst)
	h_act.add_child(b_ok)
	hv.add_child(h_act)

	# 2. Co-op Guide Modal
	modal_coop = _make_modal_shell("🤝 双人同场动态分工 · 4 大必看机制", Vector2(720, 440))
	var cv: VBoxContainer = modal_coop.get_meta("body")
	var ctext := Label.new()
	ctext.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ctext.add_theme_font_size_override("font_size", 14)
	ctext.add_theme_color_override("font_color", Color(0.18, 0.11, 0.26))
	ctext.text = "1. 🌟 抛接合体弹：P1 按 G 扔出任意食材/炒椒/冰水 → P2 空中接住（或落地 1.8 秒内捡起）立刻共鸣变为 🌟 双人合体超能弹，喂塔触发超载并对 Boss 护盾造成 2.6× 破盾伤害！\n\n2. 🔥 双人合抬重炮 & 瞄准超载：双人炎龙巨炮与吞金巨炮蛙单人抱不动，需两人同时靠近按 F/K 触发 3D 金色连线合抬；就位后 1 人按住 E/J 瞄准蓄力 + 队友喂弹触发 3× 爆发！\n\n3. 🔔 双钟同步破盾：Boss 开启双人共鸣护盾时，两人必须在 2.8 秒内同时敲响地图两侧黄金钟楼，瞬间粉碎护盾并触发 6.5 秒 2.2× 易伤眩晕！\n\n4. 🌈 双雄合击必杀：两人 2.6 秒内同时放主动技（Q+U）引爆全屏虹光天罚！拍醒粉毛衣考拉触发双人天雷；袋鼠按 F 抱起队友按 G 弹射过河！"
	cv.add_child(ctext)
	var b_c_ok := _make_btn("懂了，找搭档开干！", Color(0.92, 0.26, 0.28), Color.WHITE, 16)
	b_c_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b_c_ok.pressed.connect(func(): SoundFX.play("click"); modal_coop.visible = false)
	cv.add_child(b_c_ok)

	# 3. Wave Upgrade Modal
	modal_upgrade = _make_modal_shell("✨ 波次守住！选择一项双人强化", Vector2(780, 320))
	var uv: VBoxContainer = modal_upgrade.get_meta("body")
	lbl_upg_title = modal_upgrade.get_meta("title_lbl")
	lbl_upg_hint = Label.new()
	lbl_upg_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_upg_hint.add_theme_font_size_override("font_size", 13)
	uv.add_child(lbl_upg_hint)
	upgrade_grid = HBoxContainer.new()
	upgrade_grid.add_theme_constant_override("separation", 12)
	uv.add_child(upgrade_grid)

	# 4. Pause Modal
	modal_pause = _make_modal_shell("⏸ 工坊暂歇", Vector2(460, 220))
	var pv: VBoxContainer = modal_pause.get_meta("body")
	var pact := HBoxContainer.new()
	pact.alignment = BoxContainer.ALIGNMENT_CENTER
	pact.add_theme_constant_override("separation", 10)
	var br := _make_btn("▶ 继续", Color(0.92, 0.26, 0.28), Color.WHITE, 15)
	br.pressed.connect(func(): SoundFX.play("click"); if not state.is_empty(): state["paused"] = false; modal_pause.visible = false)
	var bre := _make_btn("🔄 重开", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 15)
	bre.pressed.connect(_start_match)
	var bm := _make_btn("🗺️ 选关", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 15)
	bm.pressed.connect(func(): SoundFX.play("click"); modal_pause.visible = false; _show_screen("select"))
	for b in [br, bre, bm]:
		pact.add_child(b)
	pv.add_child(pact)

	# 5. End Modal
	modal_end = _make_modal_shell("🎉 守卫成功！", Vector2(560, 300))
	var ev: VBoxContainer = modal_end.get_meta("body")
	end_refs["title"] = modal_end.get_meta("title_lbl")
	var es := Label.new()
	es.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	es.add_theme_font_size_override("font_size", 40)
	es.add_theme_color_override("font_color", Color(1.0, 0.82, 0.26))
	ev.add_child(es)
	end_refs["stars"] = es
	var ed := Label.new()
	ed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ed.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ev.add_child(ed)
	end_refs["desc"] = ed
	var eact := HBoxContainer.new()
	eact.alignment = BoxContainer.ALIGNMENT_CENTER
	eact.add_theme_constant_override("separation", 10)
	var bn := _make_btn("➡️ 下一关", Color(0.92, 0.26, 0.28), Color.WHITE, 15)
	bn.pressed.connect(func(): if selected_stage < 3: selected_stage += 1; _start_match())
	var brp := _make_btn("🔄 再来一局", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 15)
	brp.pressed.connect(_start_match)
	var bmap := _make_btn("🗺️ 选关", Color(1.0, 0.96, 0.86), Color(0.14, 0.08, 0.20), 15)
	bmap.pressed.connect(func(): SoundFX.play("click"); modal_end.visible = false; _show_screen("select"))
	eact.add_child(bn)
	eact.add_child(brp)
	eact.add_child(bmap)
	ev.add_child(eact)
	end_refs["next"] = bn


func _make_modal_shell(title_text: String, min_sz: Vector2) -> Control:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.08, 0.04, 0.14, 0.78)
	bg.visible = false
	ui_layer.add_child(bg)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(cc)

	var p := PanelContainer.new()
	p.custom_minimum_size = min_sz
	p.add_theme_stylebox_override("panel", _make_style(Color(0.98, 0.93, 0.82), Color(0.14, 0.08, 0.20), 22, 4, 22, 18))
	cc.add_child(p)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)

	var tl := Label.new()
	tl.text = title_text
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 22)
	tl.add_theme_color_override("font_color", Color(0.62, 0.13, 0.11))
	v.add_child(tl)

	bg.set_meta("body", v)
	bg.set_meta("title_lbl", tl)
	return bg


func _open_hero_hall(hid: String) -> void:
	active_hall_hero = hid
	if current_screen == "play" and not state.is_empty() and String(state["phase"]) == "playing" and not bool(state["paused"]):
		state["paused"] = true
		paused_by_hall = true
	else:
		paused_by_hall = false
	_render_hero_hall()
	modal_heroes.visible = true


func _close_hero_hall() -> void:
	modal_heroes.visible = false
	if paused_by_hall and not state.is_empty():
		state["paused"] = false
		paused_by_hall = false
	if current_screen == "select":
		_refresh_select_ui()
	elif current_screen == "play":
		_update_hud()


func _render_hero_hall() -> void:
	var tabs: HBoxContainer = hall_refs["tabs"]
	_clear_children(tabs)
	for hid in GameData.HERO_IDS:
		var m: Dictionary = GameData.get_hero(hid)
		var pr: Dictionary = GameData.get_hero_progress(hid)
		var btn := _make_btn("%s %s Lv.%d (%d点)" % [String(m["emoji"]), String(m["short"]), int(pr["level"]), int(pr["points"])],
			Color(1.0, 0.80, 0.26) if hid == active_hall_hero else Color(1.0, 0.96, 0.88), Color(0.14, 0.08, 0.20), 13)
		var cap_h: String = hid
		btn.pressed.connect(func(): SoundFX.play("click"); active_hall_hero = cap_h; _render_hero_hall())
		tabs.add_child(btn)

	var meta: Dictionary = GameData.get_hero(active_hall_hero)
	var pr: Dictionary = GameData.get_hero_progress(active_hall_hero)
	hall_refs["info"].text = "%s · %s | Lv.%d / 5 | 可用技能点：%d 点\n核心被动：%s\n%s" % [
		String(meta["name"]), String(meta["role"]), int(pr["level"]), int(pr["points"]),
		String(meta["passive_desc"]), String(meta["coop_desc"])
	]

	var sk_list: VBoxContainer = hall_refs["sk_list"]
	_clear_children(sk_list)
	for sk in meta["skills"]:
		var sid: String = String(sk["id"])
		var cur_lv: int = GameData.get_skill_lv(active_hall_hero, sid)
		var max_lv: int = int(sk["max_lv"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.16, 0.10, 0.24))
		lbl.text = "%s %s [Lv.%d/%d] — %s" % [String(sk["icon"]), String(sk["name"]), cur_lv, max_lv, String(sk["desc"])]
		row.add_child(lbl)
		var b_add := _make_btn("MAX" if cur_lv >= max_lv else "+ 加点", Color(1.0, 0.80, 0.26) if (cur_lv < max_lv and int(pr["points"]) > 0) else Color(0.92, 0.88, 0.80), Color(0.14, 0.08, 0.20), 13)
		b_add.disabled = (cur_lv >= max_lv or int(pr["points"]) <= 0)
		var cap_sid: String = sid
		b_add.pressed.connect(func():
			if GameData.upgrade_skill(active_hall_hero, cap_sid):
				SoundFX.play("levelup")
				_render_hero_hall()
		)
		row.add_child(b_add)
		sk_list.add_child(row)


func _open_upgrade_modal(bonus_gold: int) -> void:
	state["phase"] = "upgrade"
	SoundFX.play("win")
	var nw: Dictionary = state["stage"]["waves"][int(state["wave_index"]) + 1]
	lbl_upg_title.text = "✨ 波次守住！（奖金 +%dG）选一项强化" % bonus_gold
	lbl_upg_hint.text = "下一波：%s — %s" % [String(nw["title"]), String(nw["banner"])]
	var perks := [
		{"id": "gold", "title": "🪙 双人奖金 (+100G)", "desc": "立即进账 100G，马上召唤重炮或升 Lv.3！"},
		{"id": "wok", "title": "🍳 猛火炒锅 (+60%速度)", "desc": "爆炒超级辣更快出锅，接力节奏拉满！"},
		{"id": "speed", "title": "👟 疾风护符 (+18%移速)", "desc": "双英雄移速与隔河抛投距离大幅提升！"}
	]
	state["choices"] = perks
	_clear_children(upgrade_grid)
	for i in range(perks.size()):
		var pk: Dictionary = perks[i]
		var btn := _make_btn("[%d] %s\n%s" % [i + 1, String(pk["title"]), String(pk["desc"])], Color(1.0, 0.96, 0.88), Color(0.14, 0.08, 0.20), 14)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ci: int = i
		btn.pressed.connect(func(): _choose_upgrade(ci))
		upgrade_grid.add_child(btn)
	modal_upgrade.visible = true


func _choose_upgrade(idx: int) -> void:
	if state.is_empty() or String(state["phase"]) != "upgrade":
		return
	var pk: Dictionary = state["choices"][idx]
	var pid: String = String(pk["id"])
	if pid == "gold":
		state["gold"] = int(state["gold"]) + 100
	elif pid == "wok":
		state["mods"]["cook_speed"] = float(state["mods"]["cook_speed"]) * 1.6
	elif pid == "speed":
		state["mods"]["speed_mult"] = float(state["mods"]["speed_mult"]) * 1.18
		state["mods"]["throw_dist"] = float(state["mods"]["throw_dist"]) * 1.18
	modal_upgrade.visible = false
	state["phase"] = "playing"
	_prepare_wave(int(state["wave_index"]) + 1)
	SoundFX.play("bell")


func _end_game(won: bool) -> void:
	state["phase"] = "won" if won else "lost"
	var coop: Dictionary = state["coop"]
	if won:
		SoundFX.play("win")
		var ratio: float = float(state["base_hp"]) / float(state["max_base_hp"])
		var stars: int = 3 if ratio >= 0.8 else (2 if ratio >= 0.45 else 1)
		GameData.save_best_stars(selected_stage, stars)
		end_refs["title"].text = "🎉 %s 守卫成功！" % String(state["stage"]["short_name"])
		end_refs["stars"].text = "★".repeat(stars) + "☆".repeat(3 - stars)
		end_refs["desc"].text = "击退 %d 敌人 | 🤝 默契总分 %d · 合体弹 %d 次 · 双钟破盾 %d 次 · 双雄合击 %d 次" % [
			int(state["kills"]), int(coop["synergy_score"]), int(coop["relay_count"]), int(coop["sync_breaks"]), int(coop["dual_ults"])
		]
		end_refs["next"].visible = (selected_stage < 3)
	else:
		SoundFX.play("alert")
		end_refs["title"].text = "😵 工坊沦陷！古龙幼崽被吵醒了"
		end_refs["stars"].text = "☆☆☆"
		end_refs["desc"].text = "坚持到第 %d 波 · 提示：多抛接制作🌟合体弹，Boss 举盾时同步敲响左右钟楼！" % [int(state["wave_index"]) + 1]
		end_refs["next"].visible = false
	modal_end.visible = true


func _on_toggle_mute() -> void:
	var m: bool = SoundFX.toggle_mute()
	btn_mute_title.text = "🔇 已静音" if m else "🔊 音效开"
	btn_mute_play.text = "🔇 静音" if m else "🔊 音效"
