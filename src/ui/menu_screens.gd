class_name MenuScreens
extends RefCounted
## Title screen and Stage/Deck/Co-op/Hero Select screen presentation layer.
##
## Owns `title_root` and `select_root` Controls attached to the game's UI CanvasLayer.
## Emits user-intent signals and renders from ViewModel Dictionaries without mutating game state.


# === PRELOADS ===
const UiThemeRef = preload("res://src/ui/ui_theme.gd")


# === SIGNALS ===
signal start_adventure_pressed
signal hero_hall_pressed
signal coop_guide_pressed
signal mute_toggled
signal back_to_title_pressed
signal stage_selected(stage_id: int)
signal deck_toggled(critter_id: String)
signal mode_changed(is_two_player: bool)
signal difficulty_changed(diff: String)
signal hero_cycled(player_num: int, delta: int)
signal start_match_pressed


# === CONSTANTS ===
const COOP_TIPS: Array = [
	"🌟 一传一接 → 双人超能弹",
	"🤝 双人合抬重炮 / 瞄准3×超载",
	"🔔 同步敲双钟 → 击碎Boss护盾",
	"🌈 Q+U同放 → 双雄虹光天罚",
]

const DIFFICULTY_OPTIONS: Array = [
	{"id": "chill", "label": "🌿 休闲"},
	{"id": "normal", "label": "⚔️ 标准"},
	{"id": "chaos", "label": "🔥 狂暴"},
]


# === VIEW REFERENCES ===
var title_root: Control = null
var select_root: Control = null

var _btn_mute_title: Button = null
var _stage_cards: HBoxContainer = null
var _lbl_stage_title: Label = null
var _lbl_stage_desc: Label = null
var _lbl_deck_hdr: Label = null
var _deck_grid: GridContainer = null
var _btn_mode_2p: Button = null
var _btn_mode_1p: Button = null
var _diff_buttons: Dictionary = {}
var _btn_p1_hero: Button = null
var _btn_p2_hero: Button = null
var _btn_start_match: Button = null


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


## Updates the mute button label on the Title screen.
func set_mute_label(muted: bool) -> void:
	if _btn_mute_title != null:
		_btn_mute_title.text = "🔇 已静音" if muted else "🔊 音效开"


## Refreshes all dynamic widgets on the Stage Select screen from a ViewModel Dictionary.
## Expected keys: `selected_stage`, `selected_deck`, `is_two_player`, `difficulty`, `p1_hero_id`, `p2_hero_id`.
func refresh_select(vm: Dictionary) -> void:
	if select_root == null:
		return

	var selected_stage: int = int(vm.get("selected_stage", 1))
	var selected_deck: Array = vm.get("selected_deck", [])
	var is_two_player: bool = bool(vm.get("is_two_player", true))
	var difficulty: String = String(vm.get("difficulty", "normal"))
	var p1_hero_id: String = String(vm.get("p1_hero_id", "koala"))
	var p2_hero_id: String = String(vm.get("p2_hero_id", "kangaroo"))

	_refresh_stage_cards(selected_stage)
	_refresh_stage_info(selected_stage, selected_deck.size())
	_refresh_deck_grid(selected_deck)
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
		"✨ OverRushed v1.0 · Godot 4.4 任天堂 2.5D · 强制双人强协作版",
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
		"活体魔兽工坊 · 双人同场动态协作塔防 (Godot 4)",
		Color.WHITE,
		UiThemeRef.CRIMSON_BANNER,
		18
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
	vbox.add_child(mid_spacer)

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

	var btn_start: Button = UiThemeRef.make_btn("🎮 开始双人冒险", UiThemeRef.CRIMSON_BRIGHT, Color.WHITE, 19)
	btn_start.pressed.connect(func() -> void: start_adventure_pressed.emit())

	var btn_hero: Button = UiThemeRef.make_btn("🦸 五大动物英雄", UiThemeRef.GOLD, UiThemeRef.INK_DARK, 18)
	btn_hero.pressed.connect(func() -> void: hero_hall_pressed.emit())

	var btn_coop: Button = UiThemeRef.make_btn("🤝 双人必看机制", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 17)
	btn_coop.pressed.connect(func() -> void: coop_guide_pressed.emit())

	dock.add_child(btn_start)
	dock.add_child(btn_hero)
	dock.add_child(btn_coop)
	vbox.add_child(dock)


# === SELECT SCREEN BUILDER ===
func _build_select_screen(parent_layer: CanvasLayer) -> void:
	select_root = Control.new()
	select_root.name = "SelectScreen"
	select_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	select_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_layer.add_child(select_root)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	select_root.add_child(margin)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	margin.add_child(hbox)

	# Left Column: Back button, preview badge, live diorama space, stage cards
	var left_col: VBoxContainer = VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 10)
	hbox.add_child(left_col)

	var left_top: HBoxContainer = HBoxContainer.new()
	var btn_back: Button = UiThemeRef.make_btn("← 封面", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 14)
	btn_back.pressed.connect(func() -> void: back_to_title_pressed.emit())
	left_top.add_child(btn_back)

	var preview_pill: Dictionary = UiThemeRef.make_pill(
		"🎥 Godot 4 实时 2.5D 立体沙盘预览（点击下方切换关卡）",
		UiThemeRef.CREAM_LIGHT,
		UiThemeRef.PANEL_DARK,
		14
	)
	var preview_panel: PanelContainer = preview_pill["panel"]
	preview_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.PANEL_DARK, UiThemeRef.INK_DARK, 14, 3, 14, 6)
	)
	left_top.add_child(preview_panel)
	left_col.add_child(left_top)

	var left_spacer: Control = Control.new()
	left_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(left_spacer)

	_stage_cards = HBoxContainer.new()
	_stage_cards.add_theme_constant_override("separation", 10)
	left_col.add_child(_stage_cards)

	# Right Setup Panel
	var pane: PanelContainer = PanelContainer.new()
	pane.custom_minimum_size = Vector2(430.0, 0.0)
	pane.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.CREAM_BG, UiThemeRef.INK_DARK, 22, 4, 15, 13)
	)
	hbox.add_child(pane)

	var pv: VBoxContainer = VBoxContainer.new()
	pv.add_theme_constant_override("separation", 9)
	pane.add_child(pv)

	_lbl_stage_title = Label.new()
	_lbl_stage_title.add_theme_font_size_override("font_size", 18)
	_lbl_stage_title.add_theme_color_override("font_color", UiThemeRef.CRIMSON_TEXT)
	pv.add_child(_lbl_stage_title)

	_lbl_stage_desc = Label.new()
	_lbl_stage_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_stage_desc.add_theme_font_size_override("font_size", 13)
	_lbl_stage_desc.add_theme_color_override("font_color", UiThemeRef.TEXT_SUB)
	pv.add_child(_lbl_stage_desc)

	_lbl_deck_hdr = Label.new()
	_lbl_deck_hdr.text = "1. 出战防御塔（6 选 4 · 带入 4 格祭坛）"
	_lbl_deck_hdr.add_theme_font_size_override("font_size", 13)
	_lbl_deck_hdr.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	pv.add_child(_lbl_deck_hdr)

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
	hero_hdr_lbl.text = "4. 出战 3D 英雄（点击切换）"
	hero_hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_hdr_lbl.add_theme_font_size_override("font_size", 13)
	hero_hdr_lbl.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	hero_hdr_row.add_child(hero_hdr_lbl)

	var btn_skills: Button = UiThemeRef.make_btn("⭐ 技能树", UiThemeRef.GOLD, UiThemeRef.INK_DARK, 12)
	btn_skills.pressed.connect(func() -> void: hero_hall_pressed.emit())
	hero_hdr_row.add_child(btn_skills)
	pv.add_child(hero_hdr_row)

	var hero_pick_row: HBoxContainer = HBoxContainer.new()
	hero_pick_row.add_theme_constant_override("separation", 8)

	_btn_p1_hero = UiThemeRef.make_btn("P1 · 考拉", UiThemeRef.HERO_BTN_DARK, UiThemeRef.P1_CYAN_LIGHT, 14)
	_btn_p1_hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_p1_hero.pressed.connect(func() -> void: hero_cycled.emit(1, 1))

	_btn_p2_hero = UiThemeRef.make_btn("P2 · 袋鼠", UiThemeRef.HERO_BTN_DARK, UiThemeRef.P2_PINK_LIGHT, 14)
	_btn_p2_hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_p2_hero.pressed.connect(func() -> void: hero_cycled.emit(2, 1))

	hero_pick_row.add_child(_btn_p1_hero)
	hero_pick_row.add_child(_btn_p2_hero)
	pv.add_child(hero_pick_row)

	var pane_spacer: Control = Control.new()
	pane_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(pane_spacer)

	_btn_start_match = UiThemeRef.make_btn("⚔️ 双人守卫工坊！", UiThemeRef.CRIMSON, Color.WHITE, 18)
	_btn_start_match.pressed.connect(func() -> void: start_match_pressed.emit())
	pv.add_child(_btn_start_match)


# === SELECT SCREEN REFRESH HELPERS ===
func _refresh_stage_cards(selected_stage: int) -> void:
	UiThemeRef.clear_children(_stage_cards)
	for raw_sid: Variant in GameData.STAGE_IDS:
		var sid: int = int(raw_sid)
		var stage: Dictionary = GameData.get_stage(sid)
		var stars: int = GameData.get_best_stars(sid)
		var star_txt: String = "★".repeat(stars) + "☆".repeat(3 - stars)
		var bg: Color = UiThemeRef.GOLD_CARD if selected_stage == sid else UiThemeRef.CREAM_LIGHT
		var btn: Button = UiThemeRef.make_btn(
			"第 %d 关 · %s\n%s · %s" % [sid, String(stage["short_name"]), String(stage["waves_label"]), star_txt],
			bg,
			UiThemeRef.INK_DARK,
			14
		)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func() -> void: stage_selected.emit(sid))
		_stage_cards.add_child(btn)


func _refresh_stage_info(selected_stage: int, deck_count: int) -> void:
	var cur: Dictionary = GameData.get_stage(selected_stage)
	_lbl_stage_title.text = "第 %d 关 · %s (%s)" % [
		selected_stage,
		String(cur["title"]),
		String(cur["waves_label"]),
	]
	_lbl_stage_desc.text = "%s\n关底：%s · 初始 %dG" % [
		String(cur["desc"]),
		String(cur["boss_label"]),
		int(cur["start_gold"]),
	]
	_lbl_deck_hdr.text = "1. 出战防御塔（6 选 4 · 已选 %d / 4）" % deck_count


func _refresh_deck_grid(selected_deck: Array) -> void:
	UiThemeRef.clear_children(_deck_grid)
	for raw_cid: Variant in GameData.CRITTER_IDS:
		var cid: String = String(raw_cid)
		var critter: Dictionary = GameData.get_critter(cid)
		var picked: bool = selected_deck.has(cid)
		var heavy_tag: String = "[重炮]" if bool(critter["heavy"]) else ""
		var bg: Color = UiThemeRef.GOLD_PICK if picked else Color(1.0, 0.97, 0.90)
		var btn: Button = UiThemeRef.make_btn(
			"%s %s\n%s %dG" % [
				String(critter["emoji"]),
				String(critter["short"]),
				heavy_tag,
				int(critter["cost"]),
			],
			bg,
			UiThemeRef.INK_DARK,
			12
		)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func() -> void: deck_toggled.emit(cid))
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
	var h1: Dictionary = GameData.get_hero(p1_hero_id)
	var h2: Dictionary = GameData.get_hero(p2_hero_id)
	var pr1: Dictionary = GameData.get_hero_progress(String(h1["id"]))
	var pr2: Dictionary = GameData.get_hero_progress(String(h2["id"]))
	_btn_p1_hero.text = "%s P1·%s (Lv.%d)" % [String(h1["emoji"]), String(h1["short"]), int(pr1["level"])]
	_btn_p2_hero.text = "%s P2·%s (Lv.%d)" % [String(h2["emoji"]), String(h2["short"]), int(pr2["level"])]
	_btn_p2_hero.disabled = not is_two_player
	_btn_start_match.text = "⚔️ 双人协作守卫工坊！" if is_two_player else "⚔️ 单人试玩工坊！"


func _apply_toggle_style(btn: Button, bg: Color) -> void:
	btn.add_theme_stylebox_override("normal", UiThemeRef.make_style(bg, UiThemeRef.INK_DARK, 14, 3, 10, 7))
	btn.add_theme_stylebox_override("hover", UiThemeRef.make_style(bg.lightened(0.08), UiThemeRef.INK_DARK, 14, 3, 10, 7))
	btn.add_theme_stylebox_override("pressed", UiThemeRef.make_style(bg.darkened(0.08), UiThemeRef.INK_DARK, 14, 3, 10, 7))
