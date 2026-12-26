class_name MenuScreens
extends RefCounted
## Title screen and Stage/Asymmetric-Tower/Co-op/Hero Select screen presentation layer.
##
## Owns `title_root` and `select_root` Controls attached to the game's UI CanvasLayer.
## Emits user-intent signals and renders from ViewModel Dictionaries without mutating game state.


# === PRELOADS ===
const UiThemeRef = preload("res://src/ui/ui_theme.gd")
const PortraitLibraryRef = preload("res://src/ui/portrait_library.gd")
const KrWorldMapRef = preload("res://src/ui/kr_world_map.gd")


# === SIGNALS ===
signal start_adventure_pressed
signal hero_hall_pressed
signal coop_guide_pressed
signal mute_toggled
signal back_to_title_pressed
signal stage_selected(stage_id: int)
signal deck_toggled(critter_id: String)
signal player_tower_toggled(player_num: int, critter_id: String)
signal mode_changed(is_two_player: bool)
signal difficulty_changed(diff: String)
signal hero_cycled(player_num: int, delta: int)
signal start_match_pressed


# === CONSTANTS ===
const COOP_TIPS: Array = [
	"🏠 工匠防御塔原地建 · 每人限带 2 塔",
	"🎰 晶钻老虎机 · 局内全强化 3 滚轮",
	"🎲 幸运游艺屋 50G 博盲盒/白嫖塔",
	"🔔 双钟破石盾 · R+O 双雄合击",
]

const DIFFICULTY_OPTIONS: Array = [
	{"id": "chill", "label": "🌿 休闲"},
	{"id": "normal", "label": "⚔️ 标准"},
	{"id": "chaos", "label": "🔥 狂暴"},
]

const HERO_SHOWCASE_CAPTIONS: Dictionary = {
	"koala": "考拉",
	"kangaroo": "袋鼠",
	"rabbit": "兔魔术师",
	"capybara": "卡皮巴拉",
	"platypus": "鸭嘴兽",
}

const P1_CARD_BG: Color = Color(0.84, 0.96, 1.0, 1.0)
const P2_CARD_BG: Color = Color(1.0, 0.88, 0.93, 1.0)
const IDLE_CARD_BG: Color = Color(1.0, 0.97, 0.90, 1.0)


# === VIEW REFERENCES ===
var title_root: Control = null
var select_root: Control = null

var _btn_mute_title: Button = null
var _world_map: Control = null
var _prep_drawer: PanelContainer = null
var _quick_dock: PanelContainer = null
var _quick_boss_card: PanelContainer = null
var _quick_title: Label = null
var _quick_meta: Label = null
var _lbl_total_stars: Label = null
var _btn_toggle_3d: Button = null
var _stage_cards: GridContainer = null
var _lbl_stage_title: Label = null
var _lbl_stage_desc: Label = null
var _lbl_deck_hdr: Label = null
var _tower_tab_row: HBoxContainer = null
var _btn_tab_p1: Button = null
var _btn_tab_p2: Button = null
var _deck_grid: GridContainer = null
var _btn_mode_2p: Button = null
var _btn_mode_1p: Button = null
var _diff_buttons: Dictionary = {}
var _p1_picker: Dictionary = {}
var _p2_picker: Dictionary = {}
var _btn_start_match: Button = null


# === UI LOCAL STATE ===
var _active_tower_tab: int = 1
var _last_vm: Dictionary = {}
var _showing_3d_preview: bool = false
var _prep_open: bool = false


# === PUBLIC API ===
## Constructs both Title and Stage-Select screen hierarchies under `parent_layer`.
func build(parent_layer: CanvasLayer) -> void:
	_build_title_screen(parent_layer)
	_build_select_screen(parent_layer)


## Switches visibility between "title", "select", and "play".
func set_active_screen(screen: String) -> void:
	if title_root != null:
		title_root.visible = (screen == "title")
	if select_root != null:
		select_root.visible = (screen == "select")
		if screen == "select":
			_showing_3d_preview = false
			_prep_open = false
			_apply_map_view_state()


## Updates the mute button label on the Title screen.
func set_mute_label(muted: bool) -> void:
	if _btn_mute_title != null:
		_btn_mute_title.text = "🔇 已静音" if muted else "🔊 音效开"


## Refreshes all dynamic widgets on the Stage Select screen from a ViewModel Dictionary.
## Expected keys: `selected_stage`, `selected_deck`, `p1_towers`, `p2_towers`,
## `is_two_player`, `difficulty`, `p1_hero_id`, `p2_hero_id`.
func refresh_select(vm: Dictionary) -> void:
	if select_root == null:
		return

	_last_vm = vm.duplicate(true)

	var selected_stage: int = int(vm.get("selected_stage", 1))
	var selected_deck: Array = vm.get("selected_deck", [])
	var is_two_player: bool = bool(vm.get("is_two_player", true))
	var difficulty: String = String(vm.get("difficulty", "normal"))
	var p1_hero_id: String = String(vm.get("p1_hero_id", "koala"))
	var p2_hero_id: String = String(vm.get("p2_hero_id", "kangaroo"))

	var p1_towers: Array = _resolve_player_towers(vm, "p1_towers", selected_deck, 0)
	var p2_towers: Array = _resolve_player_towers(vm, "p2_towers", selected_deck, 2)

	if not is_two_player:
		_active_tower_tab = 1

	_refresh_stage_cards(selected_stage)
	_refresh_world_map(selected_stage)
	_refresh_stage_info(selected_stage, is_two_player, selected_deck.size())
	_refresh_tower_tabs(is_two_player, p1_towers.size(), p2_towers.size())
	_refresh_deck_grid(is_two_player, selected_deck, p1_towers, p2_towers)
	_refresh_mode_buttons(is_two_player)
	_refresh_difficulty_buttons(difficulty)
	_refresh_hero_buttons(p1_hero_id, p2_hero_id, is_two_player)


# === TITLE SCREEN BUILDER ===
func _build_title_screen(parent_layer: CanvasLayer) -> void:
	title_root = Control.new()
	title_root.name = "TitleScreen"
	title_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	title_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_layer.add_child(title_root)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 26)
	title_root.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Top bar
	var top_bar: HBoxContainer = HBoxContainer.new()
	var ver_pill: Dictionary = UiThemeRef.make_pill(
		"✨ OverRushed v7.0 · 动物村防卫战 · 12关四大章节 · 任天堂 2.5D",
		UiThemeRef.GOLD_BRIGHT,
		UiThemeRef.PANEL_DARK,
		14
	)
	var ver_panel: PanelContainer = ver_pill["panel"]
	ver_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.PANEL_DARK, UiThemeRef.INK_DARK, 20, 3, 16, 6)
	)
	top_bar.add_child(ver_panel)

	var top_spacer: Control = Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(top_spacer)

	_btn_mute_title = UiThemeRef.make_btn("🔊 音效开", UiThemeRef.BTN_DARK, UiThemeRef.CREAM_LIGHT, 14)
	_btn_mute_title.pressed.connect(func() -> void: mute_toggled.emit())
	top_bar.add_child(_btn_mute_title)
	vbox.add_child(top_bar)

	# Logo
	var logo_box: VBoxContainer = VBoxContainer.new()
	logo_box.alignment = BoxContainer.ALIGNMENT_CENTER

	var logo_lbl: Label = Label.new()
	logo_lbl.text = "OVERRUSHED"
	logo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo_lbl.add_theme_font_size_override("font_size", 76)
	logo_lbl.add_theme_color_override("font_color", UiThemeRef.LOGO_CREAM)
	logo_lbl.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
	logo_lbl.add_theme_constant_override("outline_size", 16)
	logo_box.add_child(logo_lbl)

	var sub_pill: Dictionary = UiThemeRef.make_pill(
		"动物村防卫战：石精来袭！· 工匠防御塔 × 晶钻老虎机 × 非对称双人协作",
		Color.WHITE,
		UiThemeRef.CRIMSON_BANNER,
		17
	)
	var sub_panel: PanelContainer = sub_pill["panel"]
	sub_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.CRIMSON_BANNER, UiThemeRef.INK_DARK, 16, 3, 22, 7)
	)
	logo_box.add_child(sub_panel)
	vbox.add_child(logo_box)

	var mid_spacer: Control = Control.new()
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(mid_spacer)

	# 5-Hero Portrait Showcase Strip
	var hero_strip: HBoxContainer = HBoxContainer.new()
	hero_strip.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_strip.add_theme_constant_override("separation", 14)
	hero_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for raw_hid: Variant in GameData.HERO_IDS:
		var hid: String = String(raw_hid)
		var hero_meta: Dictionary = GameData.get_hero(hid)
		var hero_col: VBoxContainer = VBoxContainer.new()
		hero_col.alignment = BoxContainer.ALIGNMENT_CENTER
		hero_col.add_theme_constant_override("separation", 4)
		hero_col.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var tex: Texture2D = PortraitLibraryRef.get_hero_texture(hid)
		var portrait_card: PanelContainer = PortraitLibraryRef.make_portrait_card(
			tex,
			64,
			UiThemeRef.GOLD,
			16,
			3
		)
		hero_col.add_child(portrait_card)

		var cap_text: String = String(HERO_SHOWCASE_CAPTIONS.get(hid, String(hero_meta["short"])))
		var cap_pill: Dictionary = UiThemeRef.make_pill(
			cap_text,
			UiThemeRef.CREAM_LIGHT,
			UiThemeRef.PANEL_DARK,
			11
		)
		var cap_panel: PanelContainer = cap_pill["panel"]
		cap_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cap_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cap_panel.add_theme_stylebox_override(
			"panel",
			UiThemeRef.make_style(UiThemeRef.PANEL_DARK, UiThemeRef.INK_DARK, 10, 2, 8, 2)
		)
		var cap_lbl: Label = cap_pill["label"]
		cap_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hero_col.add_child(cap_panel)

		hero_strip.add_child(hero_col)
	vbox.add_child(hero_strip)

	# Co-op Highlights Strip
	var strip: HBoxContainer = HBoxContainer.new()
	strip.alignment = BoxContainer.ALIGNMENT_CENTER
	strip.add_theme_constant_override("separation", 10)
	for raw_tip: Variant in COOP_TIPS:
		var tip: String = String(raw_tip)
		var tip_pill: Dictionary = UiThemeRef.make_pill(tip, UiThemeRef.INK_DARK, UiThemeRef.CREAM_CARD, 13)
		var tip_panel: PanelContainer = tip_pill["panel"]
		tip_panel.add_theme_stylebox_override(
			"panel",
			UiThemeRef.make_style(UiThemeRef.CREAM_CARD, UiThemeRef.INK_DARK, 14, 3, 12, 6)
		)
		strip.add_child(tip_panel)
	vbox.add_child(strip)

	# Action Dock
	var dock: HBoxContainer = HBoxContainer.new()
	dock.alignment = BoxContainer.ALIGNMENT_CENTER
	dock.add_theme_constant_override("separation", 14)

	var btn_start: Button = UiThemeRef.make_btn("🎮 开始动物村守卫", UiThemeRef.CRIMSON_BRIGHT, Color.WHITE, 19)
	btn_start.pressed.connect(func() -> void: start_adventure_pressed.emit())

	var btn_hero: Button = UiThemeRef.make_btn("🦸 五大动物英雄", UiThemeRef.GOLD, UiThemeRef.INK_DARK, 18)
	btn_hero.pressed.connect(func() -> void: hero_hall_pressed.emit())

	var btn_coop: Button = UiThemeRef.make_btn("🤝 双人必看机制", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 17)
	btn_coop.pressed.connect(func() -> void: coop_guide_pressed.emit())

	dock.add_child(btn_start)
	dock.add_child(btn_hero)
	dock.add_child(btn_coop)
	vbox.add_child(dock)


# === SELECT SCREEN BUILDER (KINGDOM RUSH GRAND WORLD MAP + SLIDE-OUT BATTLE PREP) ===
func _build_select_screen(parent_layer: CanvasLayer) -> void:
	select_root = Control.new()
	select_root.name = "SelectScreen"
	select_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	select_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_layer.add_child(select_root)

	# 1) Full-screen Hand-Painted Kingdom Rush World Map (default grand view!)
	_world_map = KrWorldMapRef.new()
	_world_map.name = "KrWorldMap"
	_world_map.stage_pin_clicked.connect(_on_world_map_pin_clicked)
	select_root.add_child(_world_map)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	select_root.add_child(margin)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 14)
	margin.add_child(hbox)

	# Left Column: Grand Campaign Top Bar + Open Map Space + Bottom Quick-Launch Dock
	var left_col: VBoxContainer = VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_col.add_theme_constant_override("separation", 10)
	hbox.add_child(left_col)

	var left_top: HBoxContainer = HBoxContainer.new()
	left_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_top.add_theme_constant_override("separation", 8)

	var btn_back: Button = UiThemeRef.make_btn("← 封面", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 14)
	btn_back.pressed.connect(func() -> void: back_to_title_pressed.emit())
	left_top.add_child(btn_back)

	var preview_pill: Dictionary = UiThemeRef.make_pill(
		"🗺️ 动物村防卫战 · 12 关战役大地图（点击任意旗帜整装出征）",
		UiThemeRef.LOGO_CREAM,
		UiThemeRef.PANEL_DARK,
		14
	)
	var preview_panel: PanelContainer = preview_pill["panel"]
	preview_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.PANEL_DARK, UiThemeRef.GOLD, 14, 3, 14, 6)
	)
	left_top.add_child(preview_panel)

	var star_pill: Dictionary = UiThemeRef.make_pill("★ 0 / 36", UiThemeRef.GOLD_BRIGHT, UiThemeRef.PANEL_DARK, 14)
	_lbl_total_stars = star_pill["label"] as Label
	(star_pill["panel"] as PanelContainer).add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.PANEL_DARK, UiThemeRef.GOLD, 14, 3, 12, 6)
	)
	left_top.add_child(star_pill["panel"])

	var top_sp: Control = Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_top.add_child(top_sp)

	var btn_heroes_top: Button = UiThemeRef.make_btn("🦸 英雄技能", UiThemeRef.GOLD, UiThemeRef.INK_DARK, 13)
	btn_heroes_top.pressed.connect(func() -> void: hero_hall_pressed.emit())
	left_top.add_child(btn_heroes_top)

	var btn_coop_top: Button = UiThemeRef.make_btn("🤝 双人机制", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 13)
	btn_coop_top.pressed.connect(func() -> void: coop_guide_pressed.emit())
	left_top.add_child(btn_coop_top)

	_btn_toggle_3d = UiThemeRef.make_btn("🎥 3D 沙盘", UiThemeRef.BTN_DARK, UiThemeRef.CREAM_LIGHT, 13)
	_btn_toggle_3d.pressed.connect(_on_toggle_3d_preview)
	left_top.add_child(_btn_toggle_3d)
	left_col.add_child(left_top)

	var left_spacer: Control = Control.new()
	left_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_col.add_child(left_spacer)

	# Bottom Quick-Launch Parchment Dock (shown when Battle Prep drawer is closed so the whole continent shines!)
	_quick_dock = PanelContainer.new()
	_quick_dock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_quick_dock.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.CREAM_BG, UiThemeRef.INK_DARK, 18, 4, 14, 8)
	)
	var qrow: HBoxContainer = HBoxContainer.new()
	qrow.alignment = BoxContainer.ALIGNMENT_CENTER
	qrow.add_theme_constant_override("separation", 12)
	_quick_dock.add_child(qrow)

	_quick_boss_card = PortraitLibraryRef.make_portrait_card(null, 46, UiThemeRef.GOLD, 12, 3)
	qrow.add_child(_quick_boss_card)

	var qinfo: VBoxContainer = VBoxContainer.new()
	qinfo.alignment = BoxContainer.ALIGNMENT_CENTER
	qinfo.add_theme_constant_override("separation", 2)
	_quick_title = Label.new()
	_quick_title.add_theme_font_size_override("font_size", 16)
	_quick_title.add_theme_color_override("font_color", UiThemeRef.CRIMSON_TEXT)
	qinfo.add_child(_quick_title)
	_quick_meta = Label.new()
	_quick_meta.add_theme_font_size_override("font_size", 12)
	_quick_meta.add_theme_color_override("font_color", UiThemeRef.TEXT_SUB)
	qinfo.add_child(_quick_meta)
	qrow.add_child(qinfo)

	var btn_open_prep: Button = UiThemeRef.make_btn("⚔️ 整装出征", UiThemeRef.CRIMSON_BRIGHT, Color.WHITE, 16)
	btn_open_prep.pressed.connect(func() -> void:
		SoundFX.play("click")
		_prep_open = true
		_apply_map_view_state()
	)
	qrow.add_child(btn_open_prep)
	left_col.add_child(_quick_dock)

	# Compact 12-stage grid (shown ONLY when toggled into 3D Diorama Preview mode for quick stage flipping!)
	_stage_cards = GridContainer.new()
	_stage_cards.columns = 3
	_stage_cards.visible = false
	_stage_cards.add_theme_constant_override("h_separation", 6)
	_stage_cards.add_theme_constant_override("v_separation", 6)
	left_col.add_child(_stage_cards)

	# Right Slide-Out Battle Prep Drawer (opens cleanly when clicking any stage flag on the KR map!)
	_prep_drawer = PanelContainer.new()
	_prep_drawer.custom_minimum_size = Vector2(464.0, 0.0)
	_prep_drawer.visible = false
	_prep_drawer.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.CREAM_BG, UiThemeRef.INK_DARK, 22, 4, 15, 12)
	)
	hbox.add_child(_prep_drawer)

	var pv: VBoxContainer = VBoxContainer.new()
	pv.add_theme_constant_override("separation", 6)
	_prep_drawer.add_child(pv)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	_lbl_stage_title = Label.new()
	_lbl_stage_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_stage_title.add_theme_font_size_override("font_size", 17)
	_lbl_stage_title.add_theme_color_override("font_color", UiThemeRef.CRIMSON_TEXT)
	_lbl_stage_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_row.add_child(_lbl_stage_title)

	var btn_close_prep: Button = UiThemeRef.make_btn("✕ 地图", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 12)
	btn_close_prep.pressed.connect(func() -> void:
		SoundFX.play("click")
		_prep_open = false
		_apply_map_view_state()
	)
	title_row.add_child(btn_close_prep)
	pv.add_child(title_row)

	_lbl_stage_desc = Label.new()
	_lbl_stage_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_stage_desc.add_theme_font_size_override("font_size", 12)
	_lbl_stage_desc.add_theme_color_override("font_color", UiThemeRef.TEXT_SUB)
	pv.add_child(_lbl_stage_desc)

	_lbl_deck_hdr = Label.new()
	_lbl_deck_hdr.text = "1. 工匠防御塔非对称配置（P1 / P2 各选 2 座屋舍防御塔）"
	_lbl_deck_hdr.add_theme_font_size_override("font_size", 13)
	_lbl_deck_hdr.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	pv.add_child(_lbl_deck_hdr)

	_tower_tab_row = HBoxContainer.new()
	_tower_tab_row.add_theme_constant_override("separation", 8)

	_btn_tab_p1 = UiThemeRef.make_btn("🟦 配置 P1 专属塔 (2/2)", UiThemeRef.P1_CYAN, UiThemeRef.INK_DARK, 12)
	_btn_tab_p1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_p1.pressed.connect(func() -> void: _on_select_tower_tab(1))

	_btn_tab_p2 = UiThemeRef.make_btn("🩷 配置 P2 专属塔 (2/2)", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 12)
	_btn_tab_p2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_p2.pressed.connect(func() -> void: _on_select_tower_tab(2))

	_tower_tab_row.add_child(_btn_tab_p1)
	_tower_tab_row.add_child(_btn_tab_p2)
	pv.add_child(_tower_tab_row)

	_deck_grid = GridContainer.new()
	_deck_grid.columns = 3
	_deck_grid.add_theme_constant_override("h_separation", 6)
	_deck_grid.add_theme_constant_override("v_separation", 6)
	pv.add_child(_deck_grid)

	# Mode selector
	var mode_hdr: Label = Label.new()
	mode_hdr.text = "2. 协作模式"
	mode_hdr.add_theme_font_size_override("font_size", 13)
	mode_hdr.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	pv.add_child(mode_hdr)

	var mode_row: HBoxContainer = HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 8)

	_btn_mode_2p = UiThemeRef.make_btn("👥 双人同屏强协作", UiThemeRef.GOLD, UiThemeRef.INK_DARK, 13)
	_btn_mode_2p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_mode_2p.pressed.connect(func() -> void: mode_changed.emit(true))

	_btn_mode_1p = UiThemeRef.make_btn("🧑 单人试玩", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 13)
	_btn_mode_1p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_mode_1p.pressed.connect(func() -> void: mode_changed.emit(false))

	mode_row.add_child(_btn_mode_2p)
	mode_row.add_child(_btn_mode_1p)
	pv.add_child(mode_row)

	# Difficulty selector
	var diff_hdr: Label = Label.new()
	diff_hdr.text = "3. 挑战难度"
	diff_hdr.add_theme_font_size_override("font_size", 13)
	diff_hdr.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	pv.add_child(diff_hdr)

	var diff_row: HBoxContainer = HBoxContainer.new()
	diff_row.add_theme_constant_override("separation", 6)
	_diff_buttons.clear()
	for raw_opt: Variant in DIFFICULTY_OPTIONS:
		var opt: Dictionary = raw_opt
		var diff_id: String = String(opt["id"])
		var btn_diff: Button = UiThemeRef.make_btn(
			String(opt["label"]),
			UiThemeRef.CREAM_BTN,
			UiThemeRef.INK_DARK,
			12
		)
		btn_diff.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_diff.pressed.connect(func() -> void: difficulty_changed.emit(diff_id))
		diff_row.add_child(btn_diff)
		_diff_buttons[diff_id] = btn_diff
	pv.add_child(diff_row)

	# Hero selector
	var hero_hdr_row: HBoxContainer = HBoxContainer.new()
	var hero_hdr_lbl: Label = Label.new()
	hero_hdr_lbl.text = "4. 出战 3D 英雄（◀ / ▶ 切换）"
	hero_hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_hdr_lbl.add_theme_font_size_override("font_size", 13)
	hero_hdr_lbl.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	hero_hdr_row.add_child(hero_hdr_lbl)

	var btn_skills: Button = UiThemeRef.make_btn("⭐ 技能树", UiThemeRef.GOLD, UiThemeRef.INK_DARK, 12)
	btn_skills.pressed.connect(func() -> void: hero_hall_pressed.emit())
	hero_hdr_row.add_child(btn_skills)
	pv.add_child(hero_hdr_row)

	var hero_pick_col: VBoxContainer = VBoxContainer.new()
	hero_pick_col.add_theme_constant_override("separation", 5)
	_p1_picker = _build_hero_picker_row(hero_pick_col, 1, UiThemeRef.P1_CYAN, UiThemeRef.P1_CYAN_LIGHT)
	_p2_picker = _build_hero_picker_row(hero_pick_col, 2, UiThemeRef.P2_PINK, UiThemeRef.P2_PINK_LIGHT)
	pv.add_child(hero_pick_col)

	var pane_spacer: Control = Control.new()
	pane_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(pane_spacer)

	_btn_start_match = UiThemeRef.make_btn("⚔️ 双人守卫动物村！", UiThemeRef.CRIMSON, Color.WHITE, 18)
	_btn_start_match.pressed.connect(func() -> void: start_match_pressed.emit())
	pv.add_child(_btn_start_match)


# === SELECT SCREEN REFRESH HELPERS ===
func _on_world_map_pin_clicked(stage_id: int) -> void:
	_prep_open = true
	_apply_map_view_state()
	stage_selected.emit(stage_id)


func _on_toggle_3d_preview() -> void:
	SoundFX.play("click")
	_showing_3d_preview = not _showing_3d_preview
	if _showing_3d_preview:
		_prep_open = true
	_apply_map_view_state()


func _apply_map_view_state() -> void:
	if _world_map != null:
		_world_map.visible = not _showing_3d_preview
	if _stage_cards != null:
		_stage_cards.visible = _showing_3d_preview
	if _prep_drawer != null:
		_prep_drawer.visible = _prep_open
	if _quick_dock != null:
		_quick_dock.visible = (not _prep_open) and (not _showing_3d_preview)
	if _btn_toggle_3d != null:
		_btn_toggle_3d.text = "🗺️ 返回大地图" if _showing_3d_preview else "🎥 3D 沙盘"


func _refresh_world_map(selected_stage: int) -> void:
	if _world_map != null and _world_map.has_method("refresh"):
		_world_map.call("refresh", selected_stage)
	var total_stars: int = 0
	for raw_sid: Variant in GameData.STAGE_IDS:
		total_stars += GameData.get_best_stars(int(raw_sid))
	if _lbl_total_stars != null:
		_lbl_total_stars.text = "★ %d / %d" % [total_stars, GameData.STAGE_IDS.size() * 3]
	var cur: Dictionary = GameData.get_stage(selected_stage)
	if _quick_boss_card != null:
		PortraitLibraryRef.set_card_texture(_quick_boss_card, PortraitLibraryRef.get_stage_boss_texture(selected_stage))
	if _quick_title != null:
		_quick_title.text = "第 %d 关 · %s (%s)" % [selected_stage, String(cur["title"]), String(cur["waves_label"])]
	if _quick_meta != null:
		_quick_meta.text = "%s  ·  初始 %dG / %d💎" % [String(cur["boss_label"]), int(cur["start_gold"]), int(cur.get("start_gems", 3))]


func _on_select_tower_tab(tab_num: int) -> void:
	_active_tower_tab = clampi(tab_num, 1, 2)
	SoundFX.play("click")
	if not _last_vm.is_empty():
		refresh_select(_last_vm)


func _resolve_player_towers(
	vm: Dictionary,
	key: String,
	fallback_deck: Array,
	slice_start: int
) -> Array:
	if vm.has(key) and vm.get(key) is Array:
		return vm.get(key) as Array
	var out: Array = []
	for idx: int in range(slice_start, mini(slice_start + 2, fallback_deck.size())):
		out.append(String(fallback_deck[idx]))
	return out


func _build_hero_picker_row(
	parent: VBoxContainer,
	player_num: int,
	accent_col: Color,
	label_col: Color
) -> Dictionary:
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.HERO_BTN_DARK, accent_col, 14, 3, 8, 5)
	)
	parent.add_child(panel)

	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)

	var btn_prev: Button = UiThemeRef.make_btn("◀", UiThemeRef.BTN_DARK, accent_col, 14)
	btn_prev.custom_minimum_size = Vector2(36.0, 42.0)
	_apply_compact_btn_style(btn_prev, UiThemeRef.BTN_DARK, accent_col, 10, 2, 6, 4)
	btn_prev.pressed.connect(func() -> void: hero_cycled.emit(player_num, -1))
	row.add_child(btn_prev)

	var portrait_card: PanelContainer = PortraitLibraryRef.make_portrait_card(
		null,
		48,
		accent_col,
		12,
		3
	)
	row.add_child(portrait_card)

	var info_col: VBoxContainer = VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_col.add_theme_constant_override("separation", 2)
	info_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(info_col)

	var lbl_name: Label = Label.new()
	lbl_name.add_theme_font_size_override("font_size", 14)
	lbl_name.add_theme_color_override("font_color", label_col)
	lbl_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_col.add_child(lbl_name)

	var lbl_meta: Label = Label.new()
	lbl_meta.add_theme_font_size_override("font_size", 12)
	lbl_meta.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
	lbl_meta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_col.add_child(lbl_meta)

	var btn_next: Button = UiThemeRef.make_btn("▶", UiThemeRef.BTN_DARK, accent_col, 14)
	btn_next.custom_minimum_size = Vector2(36.0, 42.0)
	_apply_compact_btn_style(btn_next, UiThemeRef.BTN_DARK, accent_col, 10, 2, 6, 4)
	btn_next.pressed.connect(func() -> void: hero_cycled.emit(player_num, 1))
	row.add_child(btn_next)

	return {
		"panel": panel,
		"portrait": portrait_card,
		"name": lbl_name,
		"meta": lbl_meta,
		"btn_prev": btn_prev,
		"btn_next": btn_next,
	}


func _refresh_stage_cards(selected_stage: int) -> void:
	UiThemeRef.clear_children(_stage_cards)
	# 3 columns x 4 rows = 4 Chapters x 3 Stages per chapter cleanly visible on one screen!
	_stage_cards.columns = 3
	_stage_cards.add_theme_constant_override("h_separation", 6)
	_stage_cards.add_theme_constant_override("v_separation", 6)
	var chap_accents: Dictionary = {
		1: Color(0.34, 0.76, 0.36), # Ch.1 Meadow Green
		2: Color(0.36, 0.72, 0.94), # Ch.2 Onsen Frost Blue
		3: Color(0.92, 0.56, 0.24), # Ch.3 Sunset Canyon Amber
		4: Color(0.58, 0.42, 0.94), # Ch.4 Starlit Citadel Violet
	}
	for raw_sid: Variant in GameData.STAGE_IDS:
		var sid: int = int(raw_sid)
		var stage: Dictionary = GameData.get_stage(sid)
		var chap: int = int(stage.get("chapter", 1))
		var stars: int = GameData.get_best_stars(sid)
		var star_txt: String = "★".repeat(stars) + "☆".repeat(3 - stars)
		var is_sel: bool = (selected_stage == sid)
		var bg: Color = UiThemeRef.GOLD_CARD if is_sel else UiThemeRef.CREAM_LIGHT
		var border_col: Color = UiThemeRef.INK_DARK if is_sel else (chap_accents.get(chap, UiThemeRef.INK_DARK) as Color)

		var btn: Button = UiThemeRef.make_btn("", bg, UiThemeRef.INK_DARK, 12)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(188.0, 48.0)
		_apply_compact_btn_style(btn, bg, border_col, 12, 3, 5, 4)
		btn.pressed.connect(func() -> void: stage_selected.emit(sid))

		var card_margin: MarginContainer = MarginContainer.new()
		card_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		card_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_margin.add_theme_constant_override("margin_left", 7)
		card_margin.add_theme_constant_override("margin_right", 7)
		card_margin.add_theme_constant_override("margin_top", 4)
		card_margin.add_theme_constant_override("margin_bottom", 4)
		btn.add_child(card_margin)

		var row: HBoxContainer = HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		row.add_theme_constant_override("separation", 7)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_margin.add_child(row)

		var boss_card: PanelContainer = PortraitLibraryRef.make_portrait_card(
			PortraitLibraryRef.get_stage_boss_texture(sid),
			36,
			UiThemeRef.GOLD if is_sel else border_col,
			9,
			2
		)
		row.add_child(boss_card)

		var info_col: VBoxContainer = VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info_col.add_theme_constant_override("separation", 1)
		info_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(info_col)

		var lbl_title: Label = Label.new()
		lbl_title.text = "%d.%s" % [sid, String(stage["short_name"])]
		lbl_title.add_theme_font_size_override("font_size", 13)
		lbl_title.add_theme_color_override("font_color", UiThemeRef.INK_DARK)
		lbl_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_col.add_child(lbl_title)

		var lbl_sub: Label = Label.new()
		lbl_sub.text = "%s · %s" % [star_txt, String(stage["waves_label"])]
		lbl_sub.add_theme_font_size_override("font_size", 11)
		lbl_sub.add_theme_color_override(
			"font_color",
			UiThemeRef.CRIMSON_TEXT if is_sel else UiThemeRef.TEXT_SUB
		)
		lbl_sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_col.add_child(lbl_sub)

		_stage_cards.add_child(btn)


func _refresh_stage_info(selected_stage: int, is_two_player: bool, deck_count: int) -> void:
	var cur: Dictionary = GameData.get_stage(selected_stage)
	_lbl_stage_title.text = "第 %d 关 · %s (%s)" % [
		selected_stage,
		String(cur["title"]),
		String(cur["waves_label"]),
	]
	var start_gems: int = int(cur.get("start_gems", 2))
	_lbl_stage_desc.text = "%s\n关底：%s · 初始 %dG / %d💎" % [
		String(cur["desc"]),
		String(cur["boss_label"]),
		int(cur["start_gold"]),
		start_gems,
	]
	if is_two_player:
		_lbl_deck_hdr.text = "1. 工匠防御塔非对称配置（每人限带 2 塔 · 点击下方切换配置）"
	else:
		_lbl_deck_hdr.text = "1. 出战工匠防御塔 (最多选 4 种 · 已选 %d/4)" % deck_count


func _refresh_tower_tabs(is_two_player: bool, p1_count: int, p2_count: int) -> void:
	if _tower_tab_row == null:
		return
	_tower_tab_row.visible = is_two_player
	if not is_two_player:
		return

	_btn_tab_p1.text = "🟦 配置 P1 专属塔 (%d/2)" % p1_count
	_btn_tab_p2.text = "🩷 配置 P2 专属塔 (%d/2)" % p2_count

	var p1_active: bool = (_active_tower_tab == 1)
	var p1_bg: Color = UiThemeRef.P1_CYAN if p1_active else UiThemeRef.CREAM_BTN
	var p1_border: Color = UiThemeRef.GOLD if p1_active else UiThemeRef.INK_DARK
	_apply_compact_btn_style(_btn_tab_p1, p1_bg, p1_border, 12, 3, 8, 5)

	var p2_active: bool = (_active_tower_tab == 2)
	var p2_bg: Color = UiThemeRef.P2_PINK if p2_active else UiThemeRef.CREAM_BTN
	var p2_border: Color = UiThemeRef.GOLD if p2_active else UiThemeRef.INK_DARK
	_apply_compact_btn_style(_btn_tab_p2, p2_bg, p2_border, 12, 3, 8, 5)
	_btn_tab_p2.add_theme_color_override("font_color", Color.WHITE if p2_active else UiThemeRef.INK_DARK)
	_btn_tab_p2.add_theme_color_override("font_hover_color", Color.WHITE if p2_active else UiThemeRef.INK_DARK)
	_btn_tab_p2.add_theme_color_override("font_pressed_color", Color.WHITE if p2_active else UiThemeRef.INK_DARK)


func _refresh_deck_grid(
	is_two_player: bool,
	selected_deck: Array,
	p1_towers: Array,
	p2_towers: Array
) -> void:
	UiThemeRef.clear_children(_deck_grid)
	for raw_cid: Variant in GameData.CRITTER_IDS:
		var cid: String = String(raw_cid)
		var critter: Dictionary = GameData.get_critter(cid)
		var in_p1: bool = is_two_player and p1_towers.has(cid)
		var in_p2: bool = is_two_player and p2_towers.has(cid)
		var solo_picked: bool = (not is_two_player) and selected_deck.has(cid)

		var bg: Color = IDLE_CARD_BG
		var card_border: Color = UiThemeRef.INK_DARK
		var frame_border: Color = UiThemeRef.INK_DARK
		var badge_text: String = ""
		var badge_bg: Color = UiThemeRef.GOLD
		var badge_fg: Color = UiThemeRef.INK_DARK

		if is_two_player:
			if in_p1 and in_p2:
				bg = UiThemeRef.GOLD_PICK
				card_border = UiThemeRef.GOLD
				frame_border = UiThemeRef.CRIMSON
				badge_text = "P1·P2"
				badge_bg = UiThemeRef.GOLD
				badge_fg = UiThemeRef.INK_DARK
			elif in_p1:
				bg = P1_CARD_BG
				card_border = UiThemeRef.P1_CYAN
				frame_border = UiThemeRef.GOLD
				badge_text = "P1"
				badge_bg = UiThemeRef.P1_CYAN
				badge_fg = UiThemeRef.INK_DARK
			elif in_p2:
				bg = P2_CARD_BG
				card_border = UiThemeRef.P2_PINK
				frame_border = UiThemeRef.GOLD
				badge_text = "P2"
				badge_bg = UiThemeRef.P2_PINK
				badge_fg = Color.WHITE
		else:
			if solo_picked:
				bg = UiThemeRef.GOLD_PICK
				card_border = UiThemeRef.CRIMSON
				frame_border = UiThemeRef.CRIMSON
				badge_text = "✓"
				badge_bg = UiThemeRef.GOLD
				badge_fg = UiThemeRef.INK_DARK

		var btn: Button = UiThemeRef.make_btn("", bg, UiThemeRef.INK_DARK, 12)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(126.0, 94.0)
		_apply_compact_btn_style(btn, bg, card_border, 14, 3, 6, 5)

		if is_two_player:
			var active_tab_cap: int = _active_tower_tab
			btn.pressed.connect(func() -> void: player_tower_toggled.emit(active_tab_cap, cid))
		else:
			btn.pressed.connect(func() -> void: deck_toggled.emit(cid))

		var card_margin: MarginContainer = MarginContainer.new()
		card_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		card_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_margin.add_theme_constant_override("margin_left", 6)
		card_margin.add_theme_constant_override("margin_right", 6)
		card_margin.add_theme_constant_override("margin_top", 5)
		card_margin.add_theme_constant_override("margin_bottom", 5)
		btn.add_child(card_margin)

		var col: VBoxContainer = VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 3)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_margin.add_child(col)

		var portrait_card: PanelContainer = PortraitLibraryRef.make_portrait_card(
			PortraitLibraryRef.get_critter_texture(cid),
			48,
			frame_border,
			12,
			3
		)
		col.add_child(portrait_card)

		var role_tag: String = String(critter.get("role", ""))
		var lbl: Label = Label.new()
		lbl.text = (
			"[%s] %s %dG" % [role_tag, String(critter["short"]), int(critter["cost"])]
			if role_tag != ""
			else "%s %dG" % [String(critter["short"]), int(critter["cost"])]
		)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override(
			"font_color",
			UiThemeRef.CRIMSON_TEXT if (in_p1 or in_p2 or solo_picked) else UiThemeRef.INK_DARK
		)
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(lbl)

		if badge_text != "":
			var badge_panel: PanelContainer = PanelContainer.new()
			badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			badge_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			badge_panel.offset_left = -46.0
			badge_panel.offset_right = -5.0
			badge_panel.offset_top = 4.0
			badge_panel.offset_bottom = 24.0
			badge_panel.add_theme_stylebox_override(
				"panel",
				UiThemeRef.make_style(badge_bg, UiThemeRef.GOLD, 8, 2, 5, 1)
			)
			var badge_lbl: Label = Label.new()
			badge_lbl.text = badge_text
			badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			badge_lbl.add_theme_font_size_override("font_size", 11)
			badge_lbl.add_theme_color_override("font_color", badge_fg)
			badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			badge_panel.add_child(badge_lbl)
			btn.add_child(badge_panel)

		_deck_grid.add_child(btn)


func _refresh_mode_buttons(is_two_player: bool) -> void:
	var bg_2p: Color = UiThemeRef.GOLD if is_two_player else UiThemeRef.CREAM_BTN
	var bg_1p: Color = UiThemeRef.GOLD if not is_two_player else UiThemeRef.CREAM_BTN
	_apply_toggle_style(_btn_mode_2p, bg_2p)
	_apply_toggle_style(_btn_mode_1p, bg_1p)


func _refresh_difficulty_buttons(difficulty: String) -> void:
	for raw_opt: Variant in DIFFICULTY_OPTIONS:
		var opt: Dictionary = raw_opt
		var diff_id: String = String(opt["id"])
		if not _diff_buttons.has(diff_id):
			continue
		var btn: Button = _diff_buttons[diff_id]
		var bg: Color = UiThemeRef.GOLD if difficulty == diff_id else UiThemeRef.CREAM_BTN
		_apply_toggle_style(btn, bg)


func _refresh_hero_buttons(p1_hero_id: String, p2_hero_id: String, is_two_player: bool) -> void:
	_update_hero_picker_row(_p1_picker, 1, p1_hero_id, true)
	_update_hero_picker_row(_p2_picker, 2, p2_hero_id, is_two_player)
	_btn_start_match.text = "⚔️ 双人协作守卫动物村！" if is_two_player else "⚔️ 单人守卫动物村！"


func _update_hero_picker_row(
	picker: Dictionary,
	player_num: int,
	hero_id: String,
	enabled: bool
) -> void:
	if picker.is_empty():
		return
	var meta: Dictionary = GameData.get_hero(hero_id)
	var pr: Dictionary = GameData.get_hero_progress(String(meta["id"]))
	var lv: int = int(pr["level"])
	var pts: int = int(pr["points"])

	PortraitLibraryRef.set_card_texture(
		picker["portrait"] as PanelContainer,
		PortraitLibraryRef.get_hero_texture(hero_id)
	)
	var lbl_name: Label = picker["name"]
	var lbl_meta: Label = picker["meta"]
	var btn_prev: Button = picker["btn_prev"]
	var btn_next: Button = picker["btn_next"]
	var panel: PanelContainer = picker["panel"]

	if enabled:
		lbl_name.text = "P%d · %s" % [player_num, String(meta["name"])]
		lbl_meta.text = "Lv.%d  ·  ⭐ %d 技能点" % [lv, pts]
		lbl_meta.add_theme_color_override(
			"font_color",
			UiThemeRef.GOLD_BRIGHT if pts > 0 else UiThemeRef.TEXT_SOFT_LIGHT
		)
		panel.modulate = Color.WHITE
	else:
		lbl_name.text = "P%d · %s（单人模式未启用）" % [player_num, String(meta["short"])]
		lbl_meta.text = "Lv.%d  ·  切换双人模式即可出战" % lv
		lbl_meta.add_theme_color_override("font_color", UiThemeRef.TEXT_SOFT_LIGHT)
		panel.modulate = Color(1.0, 1.0, 1.0, 0.48)

	btn_prev.disabled = not enabled
	btn_next.disabled = not enabled


func _apply_toggle_style(btn: Button, bg: Color) -> void:
	btn.add_theme_stylebox_override("normal", UiThemeRef.make_style(bg, UiThemeRef.INK_DARK, 14, 3, 10, 7))
	btn.add_theme_stylebox_override("hover", UiThemeRef.make_style(bg.lightened(0.08), UiThemeRef.INK_DARK, 14, 3, 10, 7))
	btn.add_theme_stylebox_override("pressed", UiThemeRef.make_style(bg.darkened(0.08), UiThemeRef.INK_DARK, 14, 3, 10, 7))


func _apply_compact_btn_style(
	btn: Button,
	bg: Color,
	border: Color,
	radius: int,
	border_w: int,
	pad_h: int,
	pad_v: int
) -> void:
	btn.add_theme_stylebox_override("normal", UiThemeRef.make_style(bg, border, radius, border_w, pad_h, pad_v))
	btn.add_theme_stylebox_override("hover", UiThemeRef.make_style(bg.lightened(0.08), border, radius, border_w, pad_h, pad_v))
	btn.add_theme_stylebox_override("pressed", UiThemeRef.make_style(bg.darkened(0.08), border, radius, border_w, pad_h, pad_v))
	btn.add_theme_stylebox_override("disabled", UiThemeRef.make_style(bg.darkened(0.06), border, radius, border_w, pad_h, pad_v))
