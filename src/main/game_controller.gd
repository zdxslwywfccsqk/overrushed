class_name GameController
extends Node3D
## Top-level Composition Root for OverRushed (Godot 4.4 Nintendo 2.5D Edition).
## Wires Input, World Diorama, VFX, Gameplay Systems, and Signal-Driven UI Views
## without embedding domain math or widget construction logic.
## Layer: Main / Composition Root (Level 4).


# === DEPENDENCIES ===

const ConstantsRef = preload("res://src/core/constants.gd")
const MaterialLibraryRef = preload("res://src/rendering/material_library.gd")
const StageBuilderRef = preload("res://src/world/stage_builder.gd")
const VfxManagerRef = preload("res://src/world/vfx_manager.gd")
const MatchContextRef = preload("res://src/gameplay/match_context.gd")
const NavigationSystemRef = preload("res://src/gameplay/navigation_system.gd")
const CombatSystemRef = preload("res://src/gameplay/combat_system.gd")
const TurretSystemRef = preload("res://src/gameplay/turret_system.gd")
const CoopSystemRef = preload("res://src/gameplay/coop_system.gd")
const CasinoSystemRef = preload("res://src/gameplay/casino_system.gd")
const HeroSystemRef = preload("res://src/gameplay/hero_system.gd")
const InteractionSystemRef = preload("res://src/gameplay/interaction_system.gd")
const MenuScreensRef = preload("res://src/ui/menu_screens.gd")
const HudOverlayRef = preload("res://src/ui/hud_overlay.gd")
const ModalManagerRef = preload("res://src/ui/modal_manager.gd")
const SlotMachineModalRef = preload("res://src/ui/slot_machine_modal.gd")
const TowerWorkshopModalRef = preload("res://src/ui/tower_workshop_modal.gd")


# === PUBLIC MEMBERS ===

var current_screen: String = "title" # "title" | "select" | "play"
var selected_stage: int = 1
var selected_deck: Array = ["frog", "hedgehog", "dragon", "greedfrog"]
var p1_towers: Array = ["frog", "hedgehog"]
var p2_towers: Array = ["dragon", "greedfrog"]
var is_two_player: bool = true
var difficulty: String = "normal" # "chill" | "normal" | "chaos"
var p1_hero_idx: int = 0
var p2_hero_idx: int = 1
var ctx: MatchContextRef = null


# === PRIVATE MEMBERS ===

var _ui_clock: float = 0.0
var _active_hall_hero: String = "koala"
var _paused_by_hall: bool = false
var _current_diorama: Dictionary = {}
var _current_diorama_stage_id: int = -1
var _showcase_heroes: Array = []
var _keys_down: Dictionary = {}
var _keys_just_pressed: Dictionary = {}

var _vfx: VfxManagerRef = null
var _menus: MenuScreensRef = null
var _hud: HudOverlayRef = null
var _modals: ModalManagerRef = null
var _slot_modal: SlotMachineModalRef = null
var _workshop_modal: TowerWorkshopModalRef = null
var _workshop_player: Dictionary = {}
var _focus_rings: Array[Node3D] = []
var _focus_labels: Array[Label3D] = []


# === ONREADY NODES ===

@onready var _world_env: WorldEnvironment = $WorldEnvironment
@onready var _camera: Camera3D = $Camera3D
@onready var _stage_root: Node3D = $StageRoot
@onready var _entities_root: Node3D = $EntitiesRoot
@onready var _vfx_root: Node3D = $VfxRoot
@onready var _showcase_root: Node3D = $ShowcaseRoot
@onready var _altar_preview_root: Node3D = $AltarPreviewRoot
@onready var _ui_layer: CanvasLayer = $UILayer


# === LIFECYCLE ===

func _ready() -> void:
	_vfx = VfxManagerRef.new()
	_vfx.setup(_vfx_root, self)

	ctx = MatchContextRef.new()
	ctx.entities_root = _entities_root
	ctx.vfx_root = _vfx_root
	ctx.altar_preview_root = _altar_preview_root
	ctx.vfx = _vfx
	ctx.on_floater = _on_gameplay_floater
	ctx.on_wave_banner = _on_gameplay_wave_banner
	ctx.on_open_upgrade = _on_gameplay_open_upgrade
	ctx.on_end_game = _on_gameplay_end_game
	ctx.on_open_slot_machine = _on_gameplay_open_slot_machine
	ctx.on_open_tower_workshop = _on_gameplay_open_tower_workshop

	_setup_ui()
	_setup_focus_rings()
	show_screen("title")


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_ev: InputEventKey = event as InputEventKey
	var kc: int = key_ev.physical_keycode
	if key_ev.pressed and not key_ev.echo:
		_keys_down[kc] = true
		_keys_just_pressed[kc] = true
		_handle_hotkey(kc)
	elif not key_ev.pressed:
		_keys_down[kc] = false


func _process(delta: float) -> void:
	var raw_dt: float = minf(delta, ConstantsRef.MAX_DELTA_SEC)
	var slot_open: bool = _slot_modal != null and _slot_modal.is_open()
	var ws_open: bool = _workshop_modal != null and _workshop_modal.is_open()
	if slot_open:
		_slot_modal.update(raw_dt)
	var sim_dt: float = raw_dt * ConstantsRef.SLOT_BULLET_TIME_SCALE if (slot_open or ws_open) else raw_dt
	_ui_clock += sim_dt
	if current_screen == "play" and not ctx.state.is_empty():
		step_match(sim_dt)
	sync_3d_scene(sim_dt)
	_keys_just_pressed.clear()


# === PUBLIC API ===

## Switches between Title, Stage Select, and Active Play screens.
func show_screen(scr: String) -> void:
	current_screen = scr
	_menus.set_active_screen(scr)
	_hud.set_visible(scr == "play")
	_showcase_root.visible = (scr == "title")
	_vfx.update_tether(false)
	for fr: Node3D in _focus_rings:
		fr.visible = false
	for fl: Label3D in _focus_labels:
		fl.visible = false
	if _slot_modal != null:
		_slot_modal.close()
	if _workshop_modal != null:
		_workshop_modal.close()

	if scr == "title":
		ctx.state = {}
		_clear_match_scene()
		load_diorama(1)
		if _showcase_heroes.is_empty():
			_build_showcase()
	elif scr == "select":
		ctx.state = {}
		_clear_match_scene()
		load_diorama(selected_stage)
		refresh_select_view()


## Loads (or reuses cached) 3D diorama for a given stage ID and adjusts sky palette.
func load_diorama(stage_id: int) -> void:
	if _current_diorama_stage_id == stage_id and not _current_diorama.is_empty():
		return
	_clear_children(_stage_root)
	var st: Dictionary = GameData.get_stage(stage_id)
	_current_diorama = StageBuilderRef.build_stage(_stage_root, st)
	_current_diorama_stage_id = stage_id

	if _world_env != null and _world_env.environment != null and _world_env.environment.sky != null:
		var sky_mat: Material = _world_env.environment.sky.sky_material
		if sky_mat is ProceduralSkyMaterial:
			var sc: Color = st.get("sky_color", Color(0.38, 0.78, 0.94))
			(sky_mat as ProceduralSkyMaterial).sky_top_color = sc.darkened(0.18)
			(sky_mat as ProceduralSkyMaterial).sky_horizon_color = sc.lightened(0.22)


## Pushes the current selection ViewModel into Stage Select UI.
func refresh_select_view() -> void:
	GameData.p1_towers = p1_towers.duplicate()
	GameData.p2_towers = p2_towers.duplicate()
	_menus.refresh_select({
		"selected_stage": selected_stage,
		"selected_deck": selected_deck,
		"p1_towers": p1_towers,
		"p2_towers": p2_towers,
		"is_two_player": is_two_player,
		"difficulty": difficulty,
		"p1_hero_id": String(GameData.HERO_IDS[p1_hero_idx]),
		"p2_hero_id": String(GameData.HERO_IDS[p2_hero_idx]),
	})


## Initializes a brand-new match session for the selected stage, heroes, deck, and difficulty.
func start_match() -> void:
	var st: Dictionary = GameData.get_stage(selected_stage)
	load_diorama(selected_stage)
	_clear_match_scene()
	ctx.next_id = 1

	var diff_hp: float = 0.82 if difficulty == "chill" else (1.22 if difficulty == "chaos" else 1.0)
	var diff_heat: float = 0.78 if difficulty == "chill" else (1.20 if difficulty == "chaos" else 1.0)
	var max_hp: int = 12 if difficulty == "chill" else (8 if difficulty == "chaos" else 10)
	var start_gold: int = int(round(
		float(st["start_gold"]) * (1.25 if difficulty == "chill" else (0.85 if difficulty == "chaos" else 1.0))
	))

	var bridges_arr: Array = []
	for b_v: Variant in st["bridges"]:
		var nb: Dictionary = (b_v as Dictionary).duplicate(true)
		nb["broken"] = false
		nb["repair"] = 100.0
		bridges_arr.append(nb)

	var woks_arr: Array = []
	for s_v: Variant in st["stations"]:
		var s_def: Dictionary = s_v as Dictionary
		if String(s_def["type"]) == "wok":
			var wp: Vector3 = s_def["pos"]
			woks_arr.append({
				"id": String(s_def["id"]),
				"x": wp.x,
				"z": wp.z,
				"item": "",
				"progress": 0.0,
				"on_fire": false,
				"frozen_timer": 0.0,
				"cook_boost": 1.0,
			})

	var start_gems: int = int(st.get("start_gems", 2))
	var combined_deck: Array = []
	if is_two_player:
		for t_id: Variant in p1_towers:
			if not combined_deck.has(String(t_id)):
				combined_deck.append(String(t_id))
		for t_id: Variant in p2_towers:
			if not combined_deck.has(String(t_id)):
				combined_deck.append(String(t_id))
	else:
		combined_deck = selected_deck.duplicate()
	if combined_deck.is_empty():
		combined_deck = ["frog", "dragon"]

	ctx.state = {
		"stage": st,
		"stage_id": selected_stage,
		"is_solo": not is_two_player,
		"deck": combined_deck,
		"p1_towers": p1_towers.duplicate(),
		"p2_towers": p2_towers.duplicate(),
		"gold": start_gold,
		"gems": start_gems,
		"arcade_cd": 0.0,
		"arcade_spin_timer": 0.0,
		"slot_spin_timer": 0.0,
		"frenzy_timer": 0.0,
		"active_buffs": [],
		"slot_buff_count": 0,
		"enemy_hp_mult": diff_hp,
		"phase": "playing",
		"paused": false,
		"time": 0.0,
		"wave_index": 0,
		"wave_timer": 0.0,
		"wave_spawns": [],
		"spawned_flags": [],
		"wave_cleared_waiting": false,
		"next_wave_timer": 0.0,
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
			"gold_mult": 1.0,
			"damage_mult": 1.0,
			"haste_mult": 1.0,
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
			"synergy_score": 0,
		},
		"players": [],
		"critters": [],
		"loose_items": [],
		"flying_items": [],
		"enemies": [],
		"projectiles": [],
		"trees": [],
		"lava_zones": [],
		"altar_previews": [],
	}

	_spawn_initial_entities(st)
	_modals.hide_all_modals()
	show_screen("play")
	CombatSystemRef.start_wave(ctx, 0)
	_hud.update_hud(ctx.state)


## Advances one simulation tick across Input, Co-op, World Items, Turrets, and Combat.
func step_match(dt: float) -> void:
	var st: Dictionary = ctx.state
	if bool(st.get("paused", false)) or String(st.get("phase", "")) != "playing":
		return

	st["time"] = float(st["time"]) + dt
	st["shake"] = maxf(0.0, float(st["shake"]) - dt)
	if float(st["banner_timer"]) > 0.0:
		st["banner_timer"] = maxf(0.0, float(st["banner_timer"]) - dt)
		if float(st["banner_timer"]) <= 0.0:
			_hud.hide_wave_banner()

	for tk: String in [
		"dragon_sneeze_timer",
		"dragon_hurt_timer",
		"time_freeze_timer",
		"zen_domain_timer",
		"lever_left_timer",
		"lever_right_timer",
		"arcade_cd",
		"arcade_spin_timer",
		"slot_spin_timer",
		"frenzy_timer",
	]:
		if float(st.get(tk, 0.0)) > 0.0:
			st[tk] = maxf(0.0, float(st[tk]) - dt)

	var bullet_modal_open: bool = (_slot_modal != null and _slot_modal.is_open()) \
		or (_workshop_modal != null and _workshop_modal.is_open())
	if not bullet_modal_open:
		_dispatch_player_inputs(dt)
	CoopSystemRef.update_coop(ctx, dt)
	InteractionSystemRef.update_world_items(ctx, dt)
	TurretSystemRef.update_critters(ctx, dt)
	CombatSystemRef.update_combat(ctx, dt)
	_hud.update_hud(st)


## Synchronizes 3D models, camera framing, diorama animations, VFX, and screen-space floaters.
func sync_3d_scene(dt: float) -> void:
	_sync_diorama(dt)
	_vfx.update(dt)

	if current_screen == "title":
		_camera.position = Vector3(
			sin(_ui_clock * 0.22) * 5.5,
			49.0,
			34.0 + cos(_ui_clock * 0.22) * 2.0
		)
		_camera.look_at(Vector3(0.0, 0.0, 0.4), Vector3.UP)
		for sh_v: Variant in _showcase_heroes:
			var sh: Dictionary = sh_v as Dictionary
			var hid: String = String(sh["hero_id"])
			ModelFactory.animate_hero(sh["node"], {
				"id": 1,
				"hero_id": hid,
				"name": String(GameData.get_hero(hid)["short"]),
				"fx": sin(_ui_clock * 0.8 + float(sh["phase"])) * 0.4,
				"fz": 1.0,
				"moving": true,
				"sleeping": false,
				"drowsy": 0.0,
				"swing_t": 0.0,
				"hop_arc": 0.0,
			}, dt, _ui_clock)
	elif current_screen == "select":
		_camera.position = Vector3(5.2 + sin(_ui_clock * 0.25) * 1.5, 52.0, 35.0)
		_camera.look_at(Vector3(4.8, 0.0, 0.4), Vector3.UP)
	elif current_screen == "play" and not ctx.state.is_empty():
		_sync_play_scene(dt)


## Opens the Hero Skill Hall modal (auto-pauses if currently inside a match).
func open_hero_hall(hero_id: String) -> void:
	_active_hall_hero = hero_id
	if current_screen == "play" and not ctx.state.is_empty() and String(ctx.state.get("phase", "")) == "playing":
		ctx.state["paused"] = true
		_paused_by_hall = true
	_modals.open_hero_hall(hero_id)


## Closes the Hero Skill Hall modal and resumes if it paused the match.
func close_hero_hall() -> void:
	_modals.close_hero_hall()
	if _paused_by_hall and not ctx.state.is_empty():
		ctx.state["paused"] = false
	_paused_by_hall = false


## Applies the selected inter-wave upgrade perk and advances to the next wave.
func choose_upgrade(idx: int) -> void:
	if ctx.state.is_empty() or String(ctx.state.get("phase", "")) != "upgrade":
		return
	var choices: Array = ctx.state.get("upgrade_choices", [])
	if idx < 0 or idx >= choices.size():
		return
	var pk: Dictionary = choices[idx]
	var uid: String = String(pk.get("id", ""))
	if uid == "gold":
		ctx.state["gold"] = int(ctx.state["gold"]) + 90
	elif uid == "wok":
		ctx.state["mods"]["cook_speed"] = float(ctx.state["mods"]["cook_speed"]) * 1.35
	elif uid == "speed":
		ctx.state["mods"]["speed_mult"] = float(ctx.state["mods"]["speed_mult"]) * 1.15
	SoundFX.play("win")
	_modals.close_upgrade_modal()
	ctx.state["phase"] = "playing"
	CombatSystemRef.start_wave(ctx, int(ctx.state["wave_index"]) + 1)


# === PRIVATE SETUP & SIGNAL WIRING ===

func _setup_ui() -> void:
	_hud = HudOverlayRef.new()
	_hud.build(_ui_layer)

	_menus = MenuScreensRef.new()
	_menus.build(_ui_layer)

	_modals = ModalManagerRef.new()
	_modals.build(_ui_layer)

	_slot_modal = SlotMachineModalRef.new()
	_slot_modal.build(_ui_layer)
	_slot_modal.reward_claimed.connect(_on_slot_reward_claimed)

	_workshop_modal = TowerWorkshopModalRef.new()
	_workshop_modal.build(_ui_layer)
	_workshop_modal.branch_selected.connect(_on_workshop_branch_selected)
	_workshop_modal.skill_upgrade_selected.connect(_on_workshop_skill_selected)
	_workshop_modal.lv5_upgrade_selected.connect(_on_workshop_lv5_selected)
	_workshop_modal.closed.connect(_on_workshop_closed)

	# Menu Screen Signals
	_menus.start_adventure_pressed.connect(func() -> void: SoundFX.play("click"); show_screen("select"))
	_menus.hero_hall_pressed.connect(func() -> void: SoundFX.play("click"); open_hero_hall(String(GameData.HERO_IDS[p1_hero_idx])))
	_menus.coop_guide_pressed.connect(func() -> void: SoundFX.play("click"); _modals.set_coop_guide_visible(true))
	_menus.mute_toggled.connect(_on_toggle_mute)
	_menus.back_to_title_pressed.connect(func() -> void: SoundFX.play("click"); show_screen("title"))
	_menus.stage_selected.connect(_on_stage_selected)
	_menus.deck_toggled.connect(_on_deck_toggled)
	_menus.player_tower_toggled.connect(_on_player_tower_toggled)
	_menus.mode_changed.connect(_on_mode_changed)
	_menus.difficulty_changed.connect(_on_difficulty_changed)
	_menus.hero_cycled.connect(_on_hero_cycled)
	_menus.start_match_pressed.connect(func() -> void: SoundFX.play("win"); start_match())

	# HUD Signals
	_hud.mute_toggled.connect(_on_toggle_mute)
	_hud.hero_hall_pressed.connect(func() -> void: SoundFX.play("click"); open_hero_hall(String(GameData.HERO_IDS[p1_hero_idx])))
	_hud.pause_pressed.connect(_on_toggle_pause)
	_hud.exit_to_select_pressed.connect(func() -> void: SoundFX.play("click"); _modals.hide_all_modals(); show_screen("select"))

	# Modal Signals
	_modals.hero_hall_closed.connect(func() -> void: SoundFX.play("click"); close_hero_hall())
	_modals.hero_tab_selected.connect(func(hid: String) -> void: SoundFX.play("click"); _active_hall_hero = hid; _modals.refresh_hero_hall(hid))
	_modals.skill_upgrade_requested.connect(_on_skill_upgrade)
	_modals.skill_reset_requested.connect(_on_skill_reset)
	_modals.coop_guide_closed.connect(func() -> void: SoundFX.play("click"); _modals.set_coop_guide_visible(false))
	_modals.upgrade_chosen.connect(choose_upgrade)
	_modals.resume_requested.connect(func() -> void: SoundFX.play("click"); _set_paused(false))
	_modals.restart_requested.connect(func() -> void: SoundFX.play("click"); _modals.hide_all_modals(); start_match())
	_modals.exit_to_select_requested.connect(func() -> void: SoundFX.play("click"); _modals.hide_all_modals(); show_screen("select"))
	_modals.next_stage_requested.connect(_on_next_stage)


func _setup_focus_rings() -> void:
	var ring_cols: Array[Color] = [
		Color(0.32, 0.94, 1.0, 0.88),
		Color(1.0, 0.62, 0.84, 0.88),
	]
	for col: Color in ring_cols:
		var ring: Node3D = MaterialLibraryRef.make_ground_ring(1.0, 0.14, col, 1.15)
		ring.visible = false
		add_child(ring)
		_focus_rings.append(ring)


func _build_showcase() -> void:
	_clear_children(_showcase_root)
	_showcase_heroes.clear()
	var poses: Array[Vector3] = [
		Vector3(-9.5, 0.0, -5.5),
		Vector3(-4.8, 0.0, -4.5),
		Vector3(0.0, 0.0, -4.0),
		Vector3(4.8, 0.0, -4.5),
		Vector3(9.5, 0.0, -5.5),
	]
	for i: int in range(GameData.HERO_IDS.size()):
		var hid: String = String(GameData.HERO_IDS[i])
		var node: Node3D = ModelFactory.create_hero_node(hid, 1 if i % 2 == 0 else 2)
		node.position = poses[i]
		node.scale = Vector3.ONE * 1.08
		_showcase_root.add_child(node)
		_showcase_heroes.append({"node": node, "hero_id": hid, "phase": float(i) * 1.3})


func _spawn_initial_entities(st: Dictionary) -> void:
	var islands: Array = st["islands"]
	var p1_pos := Vector3(-4.0, 0.0, 2.0)
	var p2_pos := Vector3(4.0, 0.0, 2.0)
	if islands.size() >= 2:
		var isl0: Dictionary = islands[0]
		var isl1: Dictionary = islands[1]
		p1_pos = Vector3(
			(float(isl0["min_x"]) + float(isl0["max_x"])) * 0.5,
			0.0,
			(float(isl0["min_z"]) + float(isl0["max_z"])) * 0.5
		)
		p2_pos = Vector3(
			(float(isl1["min_x"]) + float(isl1["max_x"])) * 0.5,
			0.0,
			(float(isl1["min_z"]) + float(isl1["max_z"])) * 0.5
		)
	else:
		var sid: int = int(st.get("id", 1))
		if sid == 1:
			p1_pos = Vector3(-5.5, 0.0, -5.5)
			p2_pos = Vector3(5.5, 0.0, -5.5)
		elif sid == 2:
			p1_pos = Vector3(-3.5, 0.0, -1.8)
			p2_pos = Vector3(3.5, 0.0, 1.8)
		elif sid == 3:
			p1_pos = Vector3(-2.5, 0.0, 2.0)
			p2_pos = Vector3(3.0, 0.0, 3.5)
		elif sid == 4:
			p1_pos = Vector3(-4.2, 0.0, -5.6)
			p2_pos = Vector3(4.2, 0.0, -5.6)
		else:
			p1_pos = Vector3(-11.2, 0.0, -7.2)
			p2_pos = Vector3(-6.2, 0.0, -4.6)

	var p1: Dictionary = HeroSystemRef.make_player(ctx, 1, String(GameData.HERO_IDS[p1_hero_idx]), p1_pos)
	p1["towers"] = p1_towers.duplicate() if is_two_player else selected_deck.duplicate()
	ctx.state["players"].append(p1)
	if is_two_player:
		var p2: Dictionary = HeroSystemRef.make_player(ctx, 2, String(GameData.HERO_IDS[p2_hero_idx]), p2_pos)
		p2["towers"] = p2_towers.duplicate()
		ctx.state["players"].append(p2)

	# Starter critter on pad 0
	var starter_kind: String = String(p1["towers"][0]) if not (p1["towers"] as Array).is_empty() else "frog"
	var first_pad: Dictionary = st["turret_pads"][0]
	var fp: Vector3 = first_pad["pos"]
	var starter: Dictionary = TurretSystemRef.make_critter(ctx, starter_kind, fp.x, fp.z, String(first_pad["id"]), 0)
	if starter_kind == "dragon":
		starter["charges"] = 5
		starter["max_ammo"] = 5
	elif starter_kind != "turtle":
		starter["ammo"] = 6
		starter["max_ammo"] = 6
	ctx.state["critters"].append(starter)


# === PRIVATE INPUT & SYNC HELPERS ===

func _handle_hotkey(kc: int) -> void:
	if current_screen != "play" or ctx.state.is_empty():
		return
	if _slot_modal != null and _slot_modal.is_open():
		if kc == KEY_SPACE or kc == KEY_ENTER or kc == KEY_KP_ENTER:
			_slot_modal.try_confirm()
		return
	if _workshop_modal != null and _workshop_modal.is_open():
		_workshop_modal.handle_hotkey(kc)
		return
	var phase: String = String(ctx.state.get("phase", ""))
	if phase == "upgrade":
		if kc == KEY_1 or kc == KEY_KP_1:
			choose_upgrade(0)
		elif kc == KEY_2 or kc == KEY_KP_2:
			choose_upgrade(1)
		elif kc == KEY_3 or kc == KEY_KP_3:
			choose_upgrade(2)
	elif kc == KEY_ESCAPE or kc == KEY_P:
		if _modals.is_hero_hall_open():
			close_hero_hall()
		elif phase == "playing":
			_on_toggle_pause()


func _dispatch_player_inputs(dt: float) -> void:
	var players: Array = ctx.state["players"]
	var is_solo: bool = bool(ctx.state["is_solo"])

	if players.size() >= 1:
		var p1: Dictionary = players[0]
		var vx1: float = (1.0 if _keys_down.get(KEY_D, false) else 0.0) - (1.0 if _keys_down.get(KEY_A, false) else 0.0)
		var vz1: float = (1.0 if _keys_down.get(KEY_S, false) else 0.0) - (1.0 if _keys_down.get(KEY_W, false) else 0.0)
		HeroSystemRef.update_player(ctx, p1, vx1, vz1, bool(_keys_down.get(KEY_E, false)), dt)
		if _keys_just_pressed.get(KEY_F, false) or (is_solo and _keys_just_pressed.get(KEY_SPACE, false)):
			InteractionSystemRef.do_pick_drop(ctx, p1)
		if _keys_just_pressed.get(KEY_G, false):
			InteractionSystemRef.do_throw(ctx, p1)
		if _keys_just_pressed.get(KEY_E, false):
			InteractionSystemRef.do_interact(ctx, p1)
		if _keys_down.get(KEY_Q, false):
			HeroSystemRef.do_hero_basic(ctx, p1)
		if _keys_just_pressed.get(KEY_R, false):
			HeroSystemRef.do_hero_ult(ctx, p1)

	if players.size() >= 2:
		var p2: Dictionary = players[1]
		var vx2: float = (1.0 if _keys_down.get(KEY_RIGHT, false) else 0.0) - (1.0 if _keys_down.get(KEY_LEFT, false) else 0.0)
		var vz2: float = (1.0 if _keys_down.get(KEY_DOWN, false) else 0.0) - (1.0 if _keys_down.get(KEY_UP, false) else 0.0)
		var hold_j: bool = bool(_keys_down.get(KEY_J, false) or _keys_down.get(KEY_KP_3, false))
		HeroSystemRef.update_player(ctx, p2, vx2, vz2, hold_j, dt)
		if _keys_just_pressed.get(KEY_K, false) or _keys_just_pressed.get(KEY_KP_1, false):
			InteractionSystemRef.do_pick_drop(ctx, p2)
		if _keys_just_pressed.get(KEY_L, false) or _keys_just_pressed.get(KEY_KP_2, false):
			InteractionSystemRef.do_throw(ctx, p2)
		if _keys_just_pressed.get(KEY_J, false) or _keys_just_pressed.get(KEY_KP_3, false):
			InteractionSystemRef.do_interact(ctx, p2)
		if _keys_down.get(KEY_U, false) or _keys_down.get(KEY_KP_0, false):
			HeroSystemRef.do_hero_basic(ctx, p2)
		if _keys_just_pressed.get(KEY_O, false) or _keys_just_pressed.get(KEY_KP_PERIOD, false):
			HeroSystemRef.do_hero_ult(ctx, p2)


func _sync_diorama(dt: float) -> void:
	if _current_diorama.is_empty():
		return
	var dst: Dictionary = {}
	if not ctx.state.is_empty():
		var boss_sh: bool = false
		for e_v: Variant in ctx.state["enemies"]:
			var e: Dictionary = e_v as Dictionary
			if bool(e["is_boss"]) and float(e["coop_shield_hp"]) > 0.0:
				boss_sh = true
				break
		dst = {
			"gold": int(ctx.state["gold"]),
			"gems": int(ctx.state.get("gems", 0)),
			"arcade_cd": float(ctx.state.get("arcade_cd", 0.0)),
			"arcade_spin_timer": float(ctx.state.get("arcade_spin_timer", 0.0)),
			"slot_spin_timer": float(ctx.state.get("slot_spin_timer", 0.0)),
			"bridges": ctx.state["bridges"],
			"woks": ctx.state["woks"],
			"levers": [
				{"side": "left", "pulled": float(ctx.state["lever_left_timer"]) > 0.0},
				{"side": "right", "pulled": float(ctx.state["lever_right_timer"]) > 0.0},
			],
			"bells": [
				{"side": "left", "ring_timer": float(ctx.state["coop"]["bell_left_timer"])},
				{"side": "right", "ring_timer": float(ctx.state["coop"]["bell_right_timer"])},
			],
			"ult_ready": float(ctx.state["ult_energy"]) >= 100.0,
			"boss_shield_active": boss_sh,
			"dragon_sneeze_timer": float(ctx.state["dragon_sneeze_timer"]),
			"dragon_hurt_timer": float(ctx.state["dragon_hurt_timer"]),
		}
	StageBuilderRef.update_stage(_current_diorama, dst, dt, _ui_clock)


func _sync_play_scene(dt: float) -> void:
	var st: Dictionary = ctx.state
	var t: float = float(st["time"])
	var sh_mag: float = float(st["shake"])
	var sx: float = randf_range(-0.5, 0.5) * sh_mag if sh_mag > 0.0 else 0.0
	var sz: float = randf_range(-0.5, 0.5) * sh_mag if sh_mag > 0.0 else 0.0
	_camera.position = ConstantsRef.CAM_BASE_POS + Vector3(sx, 0.0, sz)
	_camera.look_at(ConstantsRef.CAM_LOOK, Vector3.UP)

	# Altar previews
	for ap_v: Variant in st["altar_previews"]:
		var ap: Dictionary = ap_v as Dictionary
		var kind: String = String(ap["kind"])
		(ap["node"] as Node3D).rotation.y = _ui_clock * 1.6 + float(ap["idx"])
		var owned: int = TurretSystemRef.count_critter(st, kind)
		var cost: int = TurretSystemRef.get_summon_cost(st, kind)
		var meta: Dictionary = GameData.get_critter(kind)
		(ap["label"] as Label3D).text = (
			"%s 满" % String(meta["short"])
			if cost < 0
			else "%s %dG" % [String(meta["short"]), cost]
		)

	# Heroes (with smooth bridge ramp elevation & glowing 3D interaction focus rings!)
	var max_aw: float = 16.0 + float(GameData.get_skill_lv("koala", "caffeine")) * 4.0
	var players_arr: Array = st["players"]
	for p_idx: int in range(players_arr.size()):
		var p: Dictionary = players_arr[p_idx] as Dictionary
		var p_node: Node3D = p["node"] as Node3D
		var px: float = float(p["x"])
		var pz: float = float(p["z"])
		var py: float = NavigationSystemRef.get_surface_y(st, px, pz, p)
		p_node.position = Vector3(px, py, pz)
		p_node.scale = Vector3.ONE * 1.16
		p["sleeping"] = float(p["sleep_timer"]) > 0.0
		p["drowsy"] = clampf(float(p["awake_timer"]) / maxf(1.0, max_aw), 0.0, 1.0) if String(p["hero_id"]) == "koala" else 0.0
		p["drowsy_max"] = 1.0
		p["swing_t"] = float(p["swing_anim"])
		p["stun_t"] = float(p["stun_timer"])
		p["coop_carry"] = (p["holding"] is Dictionary and String((p["holding"] as Dictionary).get("type", "")) == "heavy_coop")
		ModelFactory.animate_hero(p["node"], p, dt, t)

		if p_idx < _focus_rings.size():
			var fr: Node3D = _focus_rings[p_idx]
			var focus: Dictionary = InteractionSystemRef.find_focus_target(st, p)
			if focus.is_empty() or float(p["sleep_timer"]) > 0.0:
				fr.visible = false
			else:
				var fpos: Vector3 = focus["pos"]
				var frad: float = maxf(0.65, float(focus.get("radius", 1.0)))
				var fsurf: float = NavigationSystemRef.get_surface_y(st, fpos.x, fpos.z)
				var pulse: float = 1.0 + sin(_ui_clock * 7.5 + float(p_idx)) * 0.08
				fr.visible = true
				fr.position = Vector3(fpos.x, fsurf + 0.05, fpos.z)
				fr.scale = Vector3(frad * pulse, 1.0, frad * pulse)
				fr.rotation.y = _ui_clock * 1.6
	for rem_idx: int in range(players_arr.size(), _focus_rings.size()):
		_focus_rings[rem_idx].visible = false

	# Critter Turrets (compact KR proportion: map is ~2.5-3x larger relative to towers!)
	var heavy_wait: Variant = st["coop"]["heavy_waiting"]
	for c_v: Variant in st["critters"]:
		var c: Dictionary = c_v as Dictionary
		var cx: float = float(c["x"])
		var cz: float = float(c["z"])
		var csurf: float = NavigationSystemRef.get_surface_y(st, cx, cz)
		var yoff: float = (0.95 + csurf) if String(c["carried_by"]) != "" else ((1.35 + csurf) if String(c["stolen_by"]) != "" else csurf)
		var c_node: Node3D = c["node"] as Node3D
		c_node.position = Vector3(cx, yoff, cz)
		c_node.scale = Vector3.ONE * 0.96
		var ucost: int = TurretSystemRef.get_upgrade_cost(st, c)
		var show_upg: int = 0
		if ucost > 0 and int(st["gold"]) >= ucost:
			for pl_v: Variant in st["players"]:
				var pl: Dictionary = pl_v as Dictionary
				if Vector2(float(pl["x"]), float(pl["z"])).distance_to(Vector2(cx, cz)) < 2.6:
					show_upg = ucost
					break
		c["frozen"] = float(c["frozen_timer"]) > 0.0
		c["freeze_t"] = float(c["frozen_timer"])
		c["sealed"] = float(c.get("sealed_timer", 0.0)) > 0.0
		c["combo"] = bool(c["combo_powered"]) or float(c["aim_charge"]) >= 0.45
		c["aim_ring"] = float(c["aim_charge"]) > 0.05
		c["can_upgrade"] = show_upg > 0
		c["loaded"] = TurretSystemRef.is_critter_loaded(c)
		if String(c["kind"]) == "dragon":
			c["ammo"] = int(c["charges"])
		c["needs_coop"] = (heavy_wait is Dictionary and (heavy_wait as Dictionary).get("critter", null) == c)
		ModelFactory.animate_critter(c["node"], c, dt, t, show_upg)

	# Enemies & Bosses (with smooth bridge deck elevation!)
	for e_v: Variant in st["enemies"]:
		var e: Dictionary = e_v as Dictionary
		var ex: float = float(e["x"])
		var ez: float = float(e["z"])
		var ey: float = NavigationSystemRef.get_surface_y(st, ex, ez)
		var e_node: Node3D = e["node"] as Node3D
		e_node.position = Vector3(ex, ey, ez)
		e_node.scale = Vector3.ONE * (1.28 if bool(e["is_boss"]) else 1.18)
		e["fx"] = float(e["dx"])
		e["fz"] = float(e["dz"])
		e["stun_t"] = float(e["stun_timer"])
		e["slow_t"] = float(e["slow_timer"])
		e["acid_t"] = float(e["acid_timer"])
		e["vuln_t"] = float(e["vuln_timer"])
		e["hit_t"] = float(e["hit_flash"])
		e["shield"] = float(e["coop_shield_hp"])
		e["shield_max"] = float(e["coop_shield_max"])
		ModelFactory.animate_enemy(e["node"], e, dt, t)

	# 3D Co-op Tether Beam
	if st["coop"]["heavy_carrier"] is Dictionary and st["players"].size() >= 2:
		var p1: Dictionary = st["players"][0]
		var p2: Dictionary = st["players"][1]
		_vfx.update_tether(
			true,
			Vector3(float(p1["x"]), 0.9, float(p1["z"])),
			Vector3(float(p2["x"]), 0.9, float(p2["z"]))
		)
	else:
		_vfx.update_tether(false)

	_hud.update_floaters(_camera, dt)


# === PRIVATE CALLBACKS ===

func _on_gameplay_floater(x: float, z: float, text: String, col: Color, font_sz: int) -> void:
	_hud.add_floater(x, z, text, col, font_sz)


func _on_gameplay_wave_banner(title: String, subtitle: String) -> void:
	_hud.show_wave_banner(title, subtitle)


func _on_gameplay_open_upgrade(bonus_gold: int) -> void:
	ctx.state["phase"] = "upgrade"
	var choices: Array = GameData.UPGRADES.duplicate(true)
	ctx.state["upgrade_choices"] = choices
	var w_num: int = int(ctx.state["wave_index"]) + 1
	_modals.open_upgrade_modal(w_num, bonus_gold, choices)


func _on_gameplay_open_slot_machine(p: Dictionary, roll: Dictionary) -> void:
	ctx.state["slot_spin_timer"] = 2.4
	if _slot_modal != null:
		_slot_modal.open_and_spin(roll, String(p.get("name", "英雄")))


func _on_slot_reward_claimed(roll: Dictionary) -> void:
	if ctx.state.is_empty():
		return
	CasinoSystemRef.apply_slot_reward(ctx, roll)
	ctx.state["slot_buff_count"] = (ctx.state.get("active_buffs", []) as Array).size()
	_hud.update_hud(ctx.state)


func _on_gameplay_open_tower_workshop(p: Dictionary, c: Dictionary) -> void:
	if _workshop_modal == null or ctx.state.is_empty():
		return
	_workshop_player = p
	_workshop_modal.open_for_tower(p, c, ctx.state)


func _on_workshop_branch_selected(branch_id: String) -> void:
	if _workshop_modal == null or ctx.state.is_empty():
		return
	var c: Dictionary = _workshop_modal.get_target_critter()
	if TurretSystemRef.choose_branch(ctx, _workshop_player, c, branch_id):
		_workshop_modal.refresh(ctx.state)
		_hud.update_hud(ctx.state)


func _on_workshop_skill_selected(skill_id: String) -> void:
	if _workshop_modal == null or ctx.state.is_empty():
		return
	var c: Dictionary = _workshop_modal.get_target_critter()
	if TurretSystemRef.upgrade_tower_skill(ctx, _workshop_player, c, skill_id):
		_workshop_modal.refresh(ctx.state)
		_hud.update_hud(ctx.state)


func _on_workshop_lv5_selected() -> void:
	if _workshop_modal == null or ctx.state.is_empty():
		return
	var c: Dictionary = _workshop_modal.get_target_critter()
	if TurretSystemRef.upgrade_branched_to_lv5(ctx, _workshop_player, c):
		_workshop_modal.refresh(ctx.state)
		_hud.update_hud(ctx.state)


func _on_workshop_closed() -> void:
	_workshop_player = {}


func _on_gameplay_end_game(won: bool) -> void:
	ctx.state["phase"] = "end"
	var st: Dictionary = ctx.state
	var stars: int = 0
	if won:
		var ratio: float = float(st["base_hp"]) / maxf(1.0, float(st["max_base_hp"]))
		stars = 3 if ratio >= 0.8 else (2 if ratio >= 0.45 else 1)
		GameData.save_best_stars(selected_stage, stars)
		SoundFX.play("win")
	else:
		SoundFX.play("alert")
	_modals.show_end_modal(won, {
		"stage_name": String(st["stage"]["short_name"]),
		"stars": stars,
		"kills": int(st["kills"]),
		"coop": st["coop"],
		"selected_stage": selected_stage,
		"has_next_stage": selected_stage < GameData.STAGE_IDS.size(),
		"wave_num": int(st["wave_index"]) + 1,
	})


func _on_toggle_mute() -> void:
	var muted: bool = SoundFX.toggle_mute()
	_menus.set_mute_label(muted)
	_hud.set_mute_label(muted)


func _on_toggle_pause() -> void:
	if ctx.state.is_empty() or String(ctx.state.get("phase", "")) != "playing":
		return
	_set_paused(not bool(ctx.state["paused"]))


func _set_paused(val: bool) -> void:
	if not ctx.state.is_empty():
		ctx.state["paused"] = val
	_modals.set_pause_visible(val)


func _on_stage_selected(stage_id: int) -> void:
	SoundFX.play("click")
	selected_stage = stage_id
	load_diorama(stage_id)
	refresh_select_view()


func _on_deck_toggled(cid: String) -> void:
	SoundFX.play("click")
	if selected_deck.has(cid):
		if selected_deck.size() > 1:
			selected_deck.erase(cid)
	elif selected_deck.size() < ConstantsRef.MAX_DECK:
		selected_deck.append(cid)
	refresh_select_view()


func _on_player_tower_toggled(player_num: int, cid: String) -> void:
	SoundFX.play("click")
	var own: Array = p1_towers if player_num == 1 else p2_towers
	var other: Array = p2_towers if player_num == 1 else p1_towers
	if own.has(cid):
		if own.size() > 1:
			own.erase(cid)
	else:
		if other.has(cid) and other.size() > 1:
			other.erase(cid)
		if own.size() >= ConstantsRef.MAX_PLAYER_TOWERS:
			own.pop_front()
		own.append(cid)
	refresh_select_view()


func _on_mode_changed(two_p: bool) -> void:
	SoundFX.play("click")
	is_two_player = two_p
	refresh_select_view()


func _on_difficulty_changed(diff: String) -> void:
	SoundFX.play("click")
	difficulty = diff
	refresh_select_view()


func _on_hero_cycled(player_num: int, delta: int) -> void:
	SoundFX.play("click")
	var count: int = GameData.HERO_IDS.size()
	if player_num == 1:
		p1_hero_idx = (p1_hero_idx + delta + count) % count
	else:
		p2_hero_idx = (p2_hero_idx + delta + count) % count
	refresh_select_view()


func _on_skill_upgrade(hid: String, sid: String) -> void:
	if GameData.upgrade_skill(hid, sid):
		SoundFX.play("levelup")
		_modals.refresh_hero_hall(hid)
		if current_screen == "select":
			refresh_select_view()


func _on_skill_reset(hid: String) -> void:
	SoundFX.play("click")
	GameData.reset_skills(hid)
	_modals.refresh_hero_hall(hid)


func _on_next_stage() -> void:
	SoundFX.play("click")
	selected_stage = mini(GameData.STAGE_IDS.size(), selected_stage + 1)
	_modals.hide_all_modals()
	start_match()


func _clear_match_scene() -> void:
	_clear_children(_entities_root)
	_clear_children(_altar_preview_root)
	_vfx.clear()
	_hud.clear_floaters()


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for ch: Node in node.get_children():
		ch.queue_free()
