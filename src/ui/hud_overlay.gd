class_name HudOverlay
extends RefCounted
## In-match HUD overlay and screen-space 3D floating combat text manager for OverRushed v3.2.
##
## Owns `floaters_container` and `play_root` Controls under the UI CanvasLayer.
## Displays Dual Economy (Gold + Gems), active Slot Buffs, per-player 2-tower hotkeys,
## and urgent Stone Spirit Boss co-op alerts.


# === PRELOADS ===
const UiThemeRef = preload("res://src/ui/ui_theme.gd")
const PortraitLibraryRef = preload("res://src/ui/portrait_library.gd")


# === SIGNALS ===
signal mute_toggled
signal hero_hall_pressed
signal pause_pressed
signal exit_to_select_pressed


# === CONSTANTS ===
const FLOATER_RISE_SPEED: float = 1.45
const FLOATER_START_Y: float = 1.85
const FLOATER_LIFETIME: float = 1.35

const GEM_CHIP_BG: Color = Color(0.06, 0.24, 0.34, 0.94)
const GEM_CHIP_FG: Color = Color(0.46, 0.95, 1.0, 1.0)
const SLOT_CHIP_BG: Color = Color(0.36, 0.08, 0.24, 0.92)
const SLOT_CHIP_FG: Color = Color(1.0, 0.86, 0.36, 1.0)
const FOCUS_BADGE_BG: Color = Color(0.24, 0.16, 0.06, 0.94)
const FOCUS_BADGE_BORDER: Color = Color(1.0, 0.86, 0.42, 0.95)
const FOCUS_BADGE_FG: Color = Color(1.0, 0.96, 0.78, 1.0)


# === VIEW REFERENCES ===
var floaters_container: Control = null
var play_root: Control = null

var _lbl_gold: Label = null
var _lbl_gems: Label = null
var _lbl_slot_buffs: Label = null
var _lbl_wave: Label = null
var _lbl_hp: Label = null
var _lbl_coop: Label = null
var _lbl_ult: Label = null
var _lbl_kills: Label = null
var _btn_mute_play: Button = null

var _panel_wave_banner: PanelContainer = null
var _lbl_wb_title: Label = null
var _lbl_wb_sub: Label = null
var _panel_coop_alert: PanelContainer = null
var _coop_alert_boss_card: PanelContainer = null
var _lbl_coop_alert: Label = null
var _active_alert_boss_kind: String = ""

var _p1_card: Dictionary = {}
var _p2_card: Dictionary = {}
var _floaters: Array[Dictionary] = []


# === PUBLIC API ===
## Constructs the floaters layer and the in-match HUD hierarchy under `parent_layer`.
func build(parent_layer: CanvasLayer) -> void:
	floaters_container = Control.new()
	floaters_container.name = "FloatersLayer"
	floaters_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	floaters_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_layer.add_child(floaters_container)

	play_root = Control.new()
	play_root.name = "PlayHud"
	play_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	play_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_layer.add_child(play_root)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	play_root.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(vbox)

	_build_top_bar(vbox)
	_build_wave_banner(vbox)
	_build_coop_alert(vbox)

	var mid_spacer: Control = Control.new()
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(mid_spacer)

	_build_bottom_dock(vbox)


## Shows or hides the in-match HUD overlay.
func set_visible(vis: bool) -> void:
	if play_root != null:
		play_root.visible = vis


## Updates the mute button label in the HUD top bar.
func set_mute_label(muted: bool) -> void:
	if _btn_mute_play != null:
		_btn_mute_play.text = "🔇 静音" if muted else "🔊 音效"


## Displays the centered wave announcement banner with title and subtitle.
func show_wave_banner(title: String, subtitle: String) -> void:
	if _panel_wave_banner == null:
		return
	_lbl_wb_title.text = title
	_lbl_wb_sub.text = subtitle
	_panel_wave_banner.visible = true


## Hides the wave announcement banner.
func hide_wave_banner() -> void:
	if _panel_wave_banner != null:
		_panel_wave_banner.visible = false


## Spawns a screen-space floating combat text anchored to world coordinates `(x, z)`.
func add_floater(
	x: float,
	z: float,
	text: String,
	col: Color = Color(1.0, 0.96, 0.88),
	font_sz: int = 18
) -> void:
	if floaters_container == null:
		return
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
	lbl.add_theme_constant_override("outline_size", 5)
	floaters_container.add_child(lbl)
	_floaters.append({
		"x": x,
		"y": FLOATER_START_Y,
		"z": z,
		"label": lbl,
		"life": FLOATER_LIFETIME,
		"max_life": FLOATER_LIFETIME,
	})


## Removes and frees all active floating combat labels.
func clear_floaters() -> void:
	_floaters.clear()
	UiThemeRef.clear_children(floaters_container)


## Advances floating combat texts and projects their 3D world positions through `camera`.
func update_floaters(camera: Camera3D, dt: float) -> void:
	if camera == null or _floaters.is_empty():
		return
	var alive: Array[Dictionary] = []
	for fl: Dictionary in _floaters:
		var life: float = float(fl["life"]) - dt
		var y_pos: float = float(fl["y"]) + FLOATER_RISE_SPEED * dt
		fl["life"] = life
		fl["y"] = y_pos
		var lbl: Label = fl["label"]
		if life <= 0.0:
			if is_instance_valid(lbl):
				lbl.queue_free()
			continue
		if not is_instance_valid(lbl):
			continue
		var world_pos: Vector3 = Vector3(float(fl["x"]), y_pos, float(fl["z"]))
		if camera.is_position_behind(world_pos):
			lbl.visible = false
		else:
			lbl.visible = true
			var screen_pos: Vector2 = camera.unproject_position(world_pos)
			lbl.position = screen_pos - lbl.size * 0.5
			lbl.modulate.a = minf(1.0, (life / float(fl["max_life"])) * 1.5)
		alive.append(fl)
	_floaters = alive


## Refreshes top-bar dual economy stats, urgent co-op alerts, and P1/P2 hero cards from match state.
func update_hud(state: Dictionary) -> void:
	if play_root == null or state.is_empty():
		return

	var stage: Dictionary = state.get("stage", {})
	var waves: Array = stage.get("waves", [])
	var coop: Dictionary = state.get("coop", {})

	_lbl_gold.text = "🪙 %dG" % int(state.get("gold", 0))
	_lbl_gems.text = "💎 %d 晶钻" % int(state.get("gems", 0))
	_lbl_slot_buffs.text = "🎰 增益 %d" % _read_slot_buff_count(state)
	_lbl_wave.text = "🌊 %d / %d" % [int(state.get("wave_index", 0)) + 1, waves.size()]
	_lbl_hp.text = "❤️ %d / %d" % [int(state.get("base_hp", 0)), int(state.get("max_base_hp", 10))]
	_lbl_coop.text = "🤝 默契 %d" % int(coop.get("synergy_score", 0))
	var pct: int = int(state.get("ult_energy", 0))
	_lbl_ult.text = "🌳 100% 拉双杆!" if pct >= 100 else "🌳 %d%%" % pct
	_lbl_kills.text = "🏆 %d" % int(state.get("kills", 0))

	_update_coop_alert(state, coop)
	_update_hero_cards(state, state.get("players", []))


# === PRIVATE BUILDERS ===
func _build_top_bar(parent: VBoxContainer) -> void:
	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", 7)

	_lbl_gold = _add_hud_chip(top, "🪙 200G", UiThemeRef.GOLD_CHIP_BG, UiThemeRef.GOLD_TEXT)
	_lbl_gems = _add_hud_chip(top, "💎 0 晶钻", GEM_CHIP_BG, GEM_CHIP_FG)
	_lbl_slot_buffs = _add_hud_chip(top, "🎰 增益 0", SLOT_CHIP_BG, SLOT_CHIP_FG)
	_lbl_wave = _add_hud_chip(top, "🌊 1 / 5", UiThemeRef.PANEL_DARK, UiThemeRef.CREAM_LIGHT)
	_lbl_hp = _add_hud_chip(top, "❤️ 10 / 10", UiThemeRef.PANEL_DARK, UiThemeRef.CREAM_LIGHT)
	_lbl_coop = _add_hud_chip(top, "🤝 默契 0", UiThemeRef.COOP_CHIP_BG, UiThemeRef.COOP_CHIP_FG)
	_lbl_ult = _add_hud_chip(top, "🌳 0%", UiThemeRef.PANEL_DARK, UiThemeRef.CREAM_LIGHT)
	_lbl_kills = _add_hud_chip(top, "🏆 0", UiThemeRef.PANEL_DARK, UiThemeRef.CREAM_LIGHT)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)

	var btn_hero: Button = UiThemeRef.make_btn("⭐ 加点", UiThemeRef.GOLD, UiThemeRef.INK_DARK, 14)
	btn_hero.pressed.connect(func() -> void: hero_hall_pressed.emit())

	_btn_mute_play = UiThemeRef.make_btn("🔊 音效", UiThemeRef.BTN_DARK, UiThemeRef.CREAM_LIGHT, 14)
	_btn_mute_play.pressed.connect(func() -> void: mute_toggled.emit())

	var btn_pause: Button = UiThemeRef.make_btn("⏸ 暂停", UiThemeRef.BTN_DARK, UiThemeRef.CREAM_LIGHT, 14)
	btn_pause.pressed.connect(func() -> void: pause_pressed.emit())

	var btn_select: Button = UiThemeRef.make_btn("🗺️ 选关", UiThemeRef.BTN_DARK, UiThemeRef.CREAM_LIGHT, 14)
	btn_select.pressed.connect(func() -> void: exit_to_select_pressed.emit())

	top.add_child(btn_hero)
	top.add_child(_btn_mute_play)
	top.add_child(btn_pause)
	top.add_child(btn_select)
	parent.add_child(top)


func _build_wave_banner(parent: VBoxContainer) -> void:
	_panel_wave_banner = PanelContainer.new()
	_panel_wave_banner.visible = false
	_panel_wave_banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_panel_wave_banner.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(Color(1.0, 0.96, 0.88, 0.95), UiThemeRef.INK_DARK, 18, 3, 24, 8)
	)
	var wb_vbox: VBoxContainer = VBoxContainer.new()

	_lbl_wb_title = Label.new()
	_lbl_wb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_wb_title.add_theme_font_size_override("font_size", 20)
	_lbl_wb_title.add_theme_color_override("font_color", UiThemeRef.CRIMSON_BANNER_TEXT)

	_lbl_wb_sub = Label.new()
	_lbl_wb_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_wb_sub.add_theme_font_size_override("font_size", 15)
	_lbl_wb_sub.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)

	wb_vbox.add_child(_lbl_wb_title)
	wb_vbox.add_child(_lbl_wb_sub)
	_panel_wave_banner.add_child(wb_vbox)
	parent.add_child(_panel_wave_banner)


func _build_coop_alert(parent: VBoxContainer) -> void:
	_panel_coop_alert = PanelContainer.new()
	_panel_coop_alert.visible = false
	_panel_coop_alert.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_panel_coop_alert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel_coop_alert.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.GOLD_ALERT, UiThemeRef.INK_DARK, 20, 3, 14, 6)
	)

	var alert_row: HBoxContainer = HBoxContainer.new()
	alert_row.alignment = BoxContainer.ALIGNMENT_CENTER
	alert_row.add_theme_constant_override("separation", 10)
	alert_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel_coop_alert.add_child(alert_row)

	_coop_alert_boss_card = PortraitLibraryRef.make_portrait_card(
		null,
		38,
		UiThemeRef.GOLD,
		10,
		2
	)
	_coop_alert_boss_card.visible = false
	alert_row.add_child(_coop_alert_boss_card)

	_lbl_coop_alert = Label.new()
	_lbl_coop_alert.add_theme_font_size_override("font_size", 16)
	_lbl_coop_alert.add_theme_color_override("font_color", UiThemeRef.INK_DARK)
	_lbl_coop_alert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alert_row.add_child(_lbl_coop_alert)

	parent.add_child(_panel_coop_alert)


func _build_bottom_dock(parent: VBoxContainer) -> void:
	var bot: HBoxContainer = HBoxContainer.new()
	bot.alignment = BoxContainer.ALIGNMENT_CENTER
	bot.add_theme_constant_override("separation", 10)

	_p1_card = _build_hero_hud_card(bot, UiThemeRef.P1_CYAN)

	var ctrl_pill: Dictionary = UiThemeRef.make_pill(
		"P1: WASD走  F抱/喂/建塔1  G扔  E互动/拉霸/游艺/建塔2  Q普攻(无CD)  R招牌技\n"
		+ "P2: 方向键走  K抱/喂/建塔1  L扔  J互动/拉霸/游艺/建塔2  U普攻(无CD)  O招牌技",
		UiThemeRef.TEXT_LIGHT,
		UiThemeRef.CTRL_BAR_BG,
		13
	)
	var ctrl_lbl: Label = ctrl_pill["label"]
	ctrl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ctrl_panel: PanelContainer = ctrl_pill["panel"]
	ctrl_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.CTRL_BAR_BG, UiThemeRef.CTRL_BAR_BORDER, 18, 2, 14, 6)
	)
	bot.add_child(ctrl_panel)

	_p2_card = _build_hero_hud_card(bot, UiThemeRef.P2_PINK)
	parent.add_child(bot)


func _add_hud_chip(parent: HBoxContainer, text: String, bg: Color, fg: Color) -> Label:
	var pill: Dictionary = UiThemeRef.make_pill(text, fg, bg, 15)
	var panel: PanelContainer = pill["panel"]
	panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(bg, UiThemeRef.INK_DARK, 13, 3, 10, 5)
	)
	parent.add_child(panel)
	return pill["label"]


func _build_hero_hud_card(parent: HBoxContainer, border_col: Color) -> Dictionary:
	var panel: PanelContainer = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.PANEL_DARK_STRONG, border_col, 16, 3, 12, 8)
	)

	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)

	var portrait_card: PanelContainer = PortraitLibraryRef.make_portrait_card(
		null,
		60,
		border_col,
		14,
		3
	)
	row.add_child(portrait_card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vbox.add_theme_constant_override("separation", 3)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(vbox)

	var name_lbl: Label = Label.new()
	name_lbl.add_theme_font_size_override("font_size", 15)
	name_lbl.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var skills_lbl: Label = Label.new()
	skills_lbl.add_theme_font_size_override("font_size", 13)
	skills_lbl.add_theme_color_override("font_color", UiThemeRef.TEXT_SOFT_LIGHT)
	skills_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var towers_lbl: Label = Label.new()
	towers_lbl.add_theme_font_size_override("font_size", 13)
	towers_lbl.add_theme_color_override("font_color", border_col.lightened(0.35))
	towers_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var focus_panel: PanelContainer = PanelContainer.new()
	focus_panel.visible = false
	focus_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(FOCUS_BADGE_BG, FOCUS_BADGE_BORDER, 9, 2, 8, 3)
	)
	var focus_lbl: Label = Label.new()
	focus_lbl.add_theme_font_size_override("font_size", 13)
	focus_lbl.add_theme_color_override("font_color", FOCUS_BADGE_FG)
	focus_lbl.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
	focus_lbl.add_theme_constant_override("outline_size", 3)
	focus_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_panel.add_child(focus_lbl)

	vbox.add_child(name_lbl)
	vbox.add_child(skills_lbl)
	vbox.add_child(towers_lbl)
	vbox.add_child(focus_panel)
	parent.add_child(panel)
	return {
		"panel": panel,
		"portrait": portrait_card,
		"hero_id": "",
		"name": name_lbl,
		"skills": skills_lbl,
		"towers": towers_lbl,
		"focus_panel": focus_panel,
		"focus_lbl": focus_lbl,
		"accent_col": border_col.lightened(0.35),
	}


# === PRIVATE UPDATERS ===
func _read_slot_buff_count(state: Dictionary) -> int:
	if state.has("slot_buff_count"):
		return int(state.get("slot_buff_count", 0))
	var raw_buffs: Variant = state.get("slot_buffs", null)
	if raw_buffs is Array:
		return (raw_buffs as Array).size()
	if raw_buffs is int:
		return int(raw_buffs)
	var casino_v: Variant = state.get("casino", null)
	if casino_v is Dictionary:
		var casino: Dictionary = casino_v as Dictionary
		if casino.has("buff_count"):
			return int(casino.get("buff_count", 0))
		if casino.get("buffs", null) is Array:
			return (casino["buffs"] as Array).size()
		if casino.has("spin_count"):
			return int(casino.get("spin_count", 0))
	return 0


func _update_coop_alert(state: Dictionary, coop: Dictionary) -> void:
	var shielded_boss_kind: String = ""
	var enemies: Array = state.get("enemies", [])
	for raw_enemy: Variant in enemies:
		var enemy: Dictionary = raw_enemy
		if bool(enemy.get("is_boss", false)) and float(enemy.get("coop_shield_hp", 0.0)) > 0.0:
			shielded_boss_kind = String(enemy.get("kind", "boss"))
			break

	var alert: String = ""
	var show_boss_portrait: bool = false
	var bell_left: float = float(coop.get("bell_left_timer", 0.0))
	var bell_right: float = float(coop.get("bell_right_timer", 0.0))
	if bell_left > 0.0 and bell_right <= 0.0:
		alert = "🔔 左侧警钟亭已响 (%.1fs)！队友快敲右侧警钟亭破石盾！" % bell_left
		show_boss_portrait = (shielded_boss_kind != "")
	elif bell_right > 0.0 and bell_left <= 0.0:
		alert = "🔔 右侧警钟亭已响 (%.1fs)！队友快敲左侧警钟亭破石盾！" % bell_right
		show_boss_portrait = (shielded_boss_kind != "")
	elif coop.get("heavy_waiting", null) is Dictionary:
		alert = "🤝 队友正在等合抬重炮！快跑过去按 F / K 一起抬！"
		show_boss_portrait = false
	elif shielded_boss_kind != "":
		alert = "🛡️ 石精 Boss 开启双人共鸣岩盾！同步敲两侧警钟亭，或接力抛投合成🌟合体弹破盾！"
		show_boss_portrait = true

	if show_boss_portrait and shielded_boss_kind != _active_alert_boss_kind:
		PortraitLibraryRef.set_card_texture(
			_coop_alert_boss_card,
			PortraitLibraryRef.get_boss_texture(shielded_boss_kind)
		)
		_active_alert_boss_kind = shielded_boss_kind

	if _coop_alert_boss_card != null:
		_coop_alert_boss_card.visible = show_boss_portrait
	_panel_coop_alert.visible = (alert != "")
	_lbl_coop_alert.text = alert


func _update_hero_cards(state: Dictionary, players: Array) -> void:
	var mods: Dictionary = state.get("mods", {})
	var cost_mult: float = float(mods.get("cost_mult", 1.0))

	for idx: int in range(2):
		var card: Dictionary = _p1_card if idx == 0 else _p2_card
		var panel: PanelContainer = card["panel"]
		if idx >= players.size():
			panel.visible = false
			continue
		panel.visible = true

		var player: Dictionary = players[idx]
		var hero_id: String = String(player.get("hero_id", "koala"))
		if String(card.get("hero_id", "")) != hero_id:
			PortraitLibraryRef.set_card_texture(
				card["portrait"] as PanelContainer,
				PortraitLibraryRef.get_hero_texture(hero_id)
			)
			card["hero_id"] = hero_id

		var meta: Dictionary = GameData.get_hero(hero_id)
		var progress: Dictionary = GameData.get_hero_progress(hero_id)

		var key_basic: String = "Q" if idx == 0 else "U"
		var key_sig: String = "R" if idx == 0 else "O"
		var key_t1: String = "F" if idx == 0 else "K"
		var key_t2: String = "E" if idx == 0 else "J"
		var points: int = int(progress.get("points", 0))
		var pts_tag: String = " (+%d点)" % points if points > 0 else ""

		var holding: Variant = player.get("holding", null)
		var state_badge: String = ""
		if holding is Dictionary and String((holding as Dictionary).get("kind", "")) == "combo_core":
			state_badge = " · 🌟合体弹!"
		elif float(player.get("sleep_timer", 0.0)) > 0.0:
			state_badge = " · 💤熟睡!"

		var short_hero: String = String(meta.get("short", String(player.get("name", ""))))
		var p_prefix: String = "P%d·%s" % [idx + 1, short_hero]
		var name_lbl: Label = card["name"]
		name_lbl.text = "%s Lv.%d%s%s" % [
			p_prefix,
			int(progress.get("level", 1)),
			pts_tag,
			state_badge,
		]

		var sig_cd: float = float(player.get("ult_cd", player.get("skill_cd", 0.0)))
		var sig_txt: String = "就绪!" if sig_cd <= 0.0 else "%ds" % ceili(sig_cd)

		var skills_lbl: Label = card["skills"]
		skills_lbl.text = "%s普攻[无CD]  %s招牌技[%s]" % [
			key_basic,
			key_sig,
			sig_txt,
		]

		var towers_lbl: Label = card["towers"]
		towers_lbl.text = _format_player_towers(player, idx, key_t1, key_t2, cost_mult)
		towers_lbl.add_theme_color_override("font_color", card["accent_col"] as Color)

		var focus_hint: String = String(player.get("focus_hint", ""))
		var focus_panel: PanelContainer = card["focus_panel"]
		var focus_lbl: Label = card["focus_lbl"]
		if focus_hint != "":
			focus_lbl.text = focus_hint
			focus_panel.visible = true
		else:
			focus_panel.visible = false


func _format_player_towers(
	player: Dictionary,
	player_idx: int,
	key_t1: String,
	key_t2: String,
	cost_mult: float
) -> String:
	var raw_towers: Variant = player.get("towers", null)
	var towers: Array = []
	if raw_towers is Array and not (raw_towers as Array).is_empty():
		towers = raw_towers as Array
	else:
		towers = GameData.p1_towers if player_idx == 0 else GameData.p2_towers

	var parts: Array[String] = []
	var keys: Array[String] = [key_t1, key_t2]
	for i: int in range(mini(2, towers.size())):
		var cid: String = String(towers[i])
		var critter: Dictionary = GameData.get_critter(cid)
		var cname: String = String(critter.get("short", cid))
		var cost: int = maxi(1, int(round(float(critter.get("cost", 50)) * cost_mult)))
		parts.append("%s建%s(%dG)" % [keys[i], cname, cost])

	if parts.is_empty():
		return "%s/%s 空屋舍原地建工匠防御塔" % [key_t1, key_t2]
	return " / ".join(parts)
