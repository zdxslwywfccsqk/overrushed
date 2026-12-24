class_name TowerWorkshopModal
extends RefCounted
## 0.2x Bullet-Time Tower Workshop Modal for OverRushed v4.0.
##
## Opens when a player presses E / J near a Lv.3+ defense tower:
## - Mode A (Lv.3, no branch): Choose between 2 distinct workshop evolution branches (Lv.4).
## - Mode B (Lv.4/5, branched): Upgrade either of the 2 exclusive branch skills (Lv.1-3)
##   and/or upgrade the tower body from Lv.4 to Lv.5.
## Supports both keyboard shortcuts (P1: F/E/R/G, P2: K/J/O/L) and mouse clicks.


# === PRELOADS ===
const UiThemeRef = preload("res://src/ui/ui_theme.gd")
const PortraitLibraryRef = preload("res://src/ui/portrait_library.gd")
const TurretSystemRef = preload("res://src/gameplay/turret_system.gd")


# === SIGNALS ===
signal branch_selected(branch_id: String)
signal skill_upgrade_selected(skill_id: String)
signal lv5_upgrade_selected
signal closed


# === CONSTANTS ===
const VIGNETTE_BG: Color = Color(0.05, 0.04, 0.10, 0.56)
const PANEL_BG: Color = Color(0.16, 0.11, 0.20, 0.97)
const CARD_BG: Color = Color(0.24, 0.18, 0.30, 0.96)
const CARD_READY_BG: Color = Color(0.18, 0.30, 0.24, 0.96)
const BTN_BUY_BG: Color = Color(0.26, 0.78, 0.48, 1.0)
const BTN_LOCK_BG: Color = Color(0.32, 0.26, 0.36, 0.92)


# === VIEW REFERENCES ===
var root: ColorRect = null

var _main_panel: PanelContainer = null
var _portrait_card: PanelContainer = null
var _lbl_title: Label = null
var _lbl_sub: Label = null
var _lbl_gold: Label = null
var _content_box: VBoxContainer = null
var _btn_close: Button = null


# === RUNTIME STATE ===
var _open: bool = false
var _owner_player_id: int = 1
var _target_critter: Dictionary = {}
var _active_branch_ids: Array[String] = []
var _active_skill_ids: Array[String] = []


# === PUBLIC API ===
## Constructs the workshop modal under `parent_layer` (initially hidden).
func build(parent_layer: CanvasLayer) -> void:
	root = ColorRect.new()
	root.name = "TowerWorkshopModal"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.color = VIGNETTE_BG
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.visible = false
	parent_layer.add_child(root)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	_main_panel = PanelContainer.new()
	_main_panel.custom_minimum_size = Vector2(740.0, 440.0)
	var sb: StyleBoxFlat = UiThemeRef.make_style(PANEL_BG, UiThemeRef.GOLD, 24, 5, 22, 18)
	sb.shadow_color = Color(0.04, 0.02, 0.08, 0.76)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0.0, 6.0)
	_main_panel.add_theme_stylebox_override("panel", sb)
	center.add_child(_main_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_main_panel.add_child(vbox)

	# Header Row
	var hdr: HBoxContainer = HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vbox.add_child(hdr)

	_portrait_card = PortraitLibraryRef.make_portrait_card(null, 62, UiThemeRef.GOLD, 14, 3)
	hdr.add_child(_portrait_card)

	var title_col: VBoxContainer = VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 3)
	hdr.add_child(title_col)

	_lbl_title = Label.new()
	_lbl_title.add_theme_font_size_override("font_size", 20)
	_lbl_title.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
	_lbl_title.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
	_lbl_title.add_theme_constant_override("outline_size", 4)
	title_col.add_child(_lbl_title)

	_lbl_sub = Label.new()
	_lbl_sub.add_theme_font_size_override("font_size", 13)
	_lbl_sub.add_theme_color_override("font_color", UiThemeRef.CREAM_LIGHT)
	title_col.add_child(_lbl_sub)

	var gold_pill: PanelContainer = PanelContainer.new()
	gold_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gold_pill.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.GOLD_CHIP_BG, UiThemeRef.GOLD, 14, 3, 14, 7)
	)
	_lbl_gold = Label.new()
	_lbl_gold.text = "🪙 0G"
	_lbl_gold.add_theme_font_size_override("font_size", 18)
	_lbl_gold.add_theme_color_override("font_color", UiThemeRef.GOLD_TEXT)
	gold_pill.add_child(_lbl_gold)
	hdr.add_child(gold_pill)

	# Dynamic Body (Branch Cards OR Skills & Lv.5 Rows)
	_content_box = VBoxContainer.new()
	_content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	vbox.add_child(_content_box)

	# Footer Close Button
	_btn_close = UiThemeRef.make_btn("返回战场 (G / L / ESC)", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 15)
	_btn_close.custom_minimum_size = Vector2(280.0, 42.0)
	_btn_close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_btn_close.pressed.connect(close)
	vbox.add_child(_btn_close)


## True while the workshop modal is open and receiving bullet-time protection.
func is_open() -> bool:
	return _open and root != null and root.visible


## Returns the currently inspected tower dictionary.
func get_target_critter() -> Dictionary:
	return _target_critter


## Returns the ID (1 or 2) of the player who opened the workshop.
func get_owner_player_id() -> int:
	return _owner_player_id


## Opens the modal for tower `c` triggered by player `p`, rendering current `state`.
func open_for_tower(p: Dictionary, c: Dictionary, state: Dictionary) -> void:
	if root == null:
		return
	_owner_player_id = int(p.get("id", 1))
	_target_critter = c
	_open = true
	refresh(state)
	root.visible = true
	SoundFX.play("click")


## Rebuilds the dynamic branch or skill cards from live `state`.
func refresh(state: Dictionary) -> void:
	if _content_box == null or _target_critter.is_empty():
		return
	var c: Dictionary = _target_critter
	var ck: String = String(c.get("kind", "frog"))
	var meta: Dictionary = GameData.get_critter(ck)
	var branch_id: String = String(c.get("branch", ""))
	var lv: int = int(c.get("level", 1))
	var gold: int = int(state.get("gold", 0))
	var role: String = String(meta.get("role", ""))
	var k_left: String = "F" if _owner_player_id == 1 else "K"
	var k_right: String = "E" if _owner_player_id == 1 else "J"
	var k_lv5: String = "R" if _owner_player_id == 1 else "O"
	var k_close: String = "G" if _owner_player_id == 1 else "L"

	PortraitLibraryRef.set_card_texture(_portrait_card, PortraitLibraryRef.get_critter_texture(ck))
	_lbl_gold.text = "🪙 %dG" % gold
	_btn_close.text = "返回战场 ([%s] / ESC / Space)" % k_close

	UiThemeRef.clear_children(_content_box)
	_active_branch_ids.clear()
	_active_skill_ids.clear()

	if branch_id == "":
		var bcost: int = TurretSystemRef.get_upgrade_cost(state, c)
		_lbl_title.text = "🔧 工坊转职 · %s [%s] Lv.3 → Lv.4" % [String(meta.get("name", ck)), role]
		_lbl_sub.text = "0.2× 慢动作保护中 · P%d 按 [%s] 选左分支 / [%s] 选右分支，或鼠标直接点击（转职需 %dG）" % [
			_owner_player_id,
			k_left,
			k_right,
			bcost,
		]
		_build_branch_choice_cards(ck, bcost, gold, k_left, k_right)
	else:
		var bdef: Dictionary = GameData.get_tower_branch_def(ck, branch_id)
		_lbl_title.text = "%s %s · Lv.%d（%s）" % [
			String(bdef.get("icon", "👑")),
			String(bdef.get("name", branch_id)),
			lv,
			String(bdef.get("tag", "")),
		]
		_lbl_sub.text = "0.2× 慢动作保护中 · P%d 按 [%s] 升技① / [%s] 升技② / [%s] 升Lv.5，或鼠标点击" % [
			_owner_player_id,
			k_left,
			k_right,
			k_lv5,
		]
		_build_skill_and_lv5_rows(state, c, bdef, gold, k_left, k_right, k_lv5)


## Routes keyboard shortcuts while the modal is open; returns true if consumed.
func handle_hotkey(kc: int) -> bool:
	if not is_open():
		return false
	if kc == KEY_ESCAPE or kc == KEY_SPACE or kc == KEY_G or kc == KEY_L:
		close()
		return true

	var is_left: bool = (kc == KEY_F or kc == KEY_K or kc == KEY_1 or kc == KEY_KP_1)
	var is_right: bool = (kc == KEY_E or kc == KEY_J or kc == KEY_2 or kc == KEY_KP_2)
	var is_lv5: bool = (kc == KEY_R or kc == KEY_O or kc == KEY_3 or kc == KEY_KP_3)

	if String(_target_critter.get("branch", "")) == "":
		if is_left and _active_branch_ids.size() >= 1:
			branch_selected.emit(_active_branch_ids[0])
			return true
		if is_right and _active_branch_ids.size() >= 2:
			branch_selected.emit(_active_branch_ids[1])
			return true
	else:
		if is_left and _active_skill_ids.size() >= 1:
			skill_upgrade_selected.emit(_active_skill_ids[0])
			return true
		if is_right and _active_skill_ids.size() >= 2:
			skill_upgrade_selected.emit(_active_skill_ids[1])
			return true
		if is_lv5:
			lv5_upgrade_selected.emit()
			return true
	return true


## Hides the workshop modal and notifies listeners.
func close() -> void:
	if not _open:
		return
	_open = false
	if root != null:
		root.visible = false
	closed.emit()


# === PRIVATE BUILDERS ===
func _build_branch_choice_cards(
	ck: String,
	bcost: int,
	gold: int,
	k_left: String,
	k_right: String
) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 14)
	_content_box.add_child(row)

	var branches: Array = GameData.get_tower_branches(ck)
	var keys: Array[String] = [k_left, k_right]
	for idx: int in range(mini(2, branches.size())):
		var b: Dictionary = branches[idx] as Dictionary
		var bid: String = String(b.get("id", ""))
		_active_branch_ids.append(bid)
		var accent: Color = b.get("accent", UiThemeRef.GOLD) as Color
		var can_afford: bool = gold >= bcost and bcost > 0

		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override(
			"panel",
			UiThemeRef.make_style(CARD_BG, accent, 18, 4, 14, 12)
		)
		row.add_child(card)

		var cv: VBoxContainer = VBoxContainer.new()
		cv.add_theme_constant_override("separation", 7)
		card.add_child(cv)

		var hdr_lbl: Label = Label.new()
		hdr_lbl.text = "%s %s" % [String(b.get("icon", "👑")), String(b.get("name", bid))]
		hdr_lbl.add_theme_font_size_override("font_size", 19)
		hdr_lbl.add_theme_color_override("font_color", accent.lightened(0.22))
		hdr_lbl.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
		hdr_lbl.add_theme_constant_override("outline_size", 4)
		cv.add_child(hdr_lbl)

		var tag_pill: Dictionary = UiThemeRef.make_pill(
			String(b.get("tag", "")),
			UiThemeRef.INK_DARK,
			accent.lightened(0.18),
			12
		)
		(tag_pill["panel"] as PanelContainer).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		cv.add_child(tag_pill["panel"])

		var desc_lbl: Label = Label.new()
		desc_lbl.text = String(b.get("desc", ""))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 13)
		desc_lbl.add_theme_color_override("font_color", UiThemeRef.CREAM_LIGHT)
		cv.add_child(desc_lbl)

		var sk_hdr: Label = Label.new()
		sk_hdr.text = "解锁专属双技能（均可升至 Lv.3）："
		sk_hdr.add_theme_font_size_override("font_size", 12)
		sk_hdr.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
		cv.add_child(sk_hdr)

		for sk_v: Variant in b.get("skills", []):
			var sk: Dictionary = sk_v as Dictionary
			var sk_lbl: Label = Label.new()
			sk_lbl.text = "· %s %s：%s" % [
				String(sk.get("icon", "⭐")),
				String(sk.get("name", "")),
				String(sk.get("desc", "")),
			]
			sk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sk_lbl.add_theme_font_size_override("font_size", 12)
			sk_lbl.add_theme_color_override("font_color", UiThemeRef.TEXT_SOFT_LIGHT)
			cv.add_child(sk_lbl)

		var sp: Control = Control.new()
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_child(sp)

		var btn_txt: String = "[%s] 改装此分支 (%dG)" % [keys[idx], bcost]
		var btn: Button = UiThemeRef.make_btn(
			btn_txt,
			BTN_BUY_BG if can_afford else BTN_LOCK_BG,
			UiThemeRef.INK_DARK if can_afford else UiThemeRef.TEXT_SOFT_LIGHT,
			15
		)
		btn.custom_minimum_size = Vector2(0.0, 42.0)
		var bid_cap: String = bid
		btn.pressed.connect(func() -> void: branch_selected.emit(bid_cap))
		cv.add_child(btn)


func _build_skill_and_lv5_rows(
	state: Dictionary,
	c: Dictionary,
	bdef: Dictionary,
	gold: int,
	k_left: String,
	k_right: String,
	k_lv5: String
) -> void:
	var skills: Array = bdef.get("skills", [])
	var keys: Array[String] = [k_left, k_right]
	for idx: int in range(mini(2, skills.size())):
		var sk: Dictionary = skills[idx] as Dictionary
		var sid: String = String(sk.get("id", ""))
		_active_skill_ids.append(sid)
		var cur_lv: int = TurretSystemRef.get_tower_skill_lv(c, sid)
		var max_lv: int = int(sk.get("max_lv", 3))
		var scost: int = TurretSystemRef.get_tower_skill_cost(state, c, sid)
		var is_max: bool = cur_lv >= max_lv
		var can_buy: bool = (not is_max) and scost > 0 and gold >= scost

		var pips: String = ""
		for pi: int in range(max_lv):
			pips += "★" if pi < cur_lv else "☆"

		var row_card: PanelContainer = PanelContainer.new()
		row_card.add_theme_stylebox_override(
			"panel",
			UiThemeRef.make_style(
				CARD_READY_BG if can_buy else CARD_BG,
				UiThemeRef.GOLD if is_max else (UiThemeRef.P1_CYAN if idx == 0 else UiThemeRef.P2_PINK),
				16,
				3,
				14,
				10
			)
		)
		_content_box.add_child(row_card)

		var rh: HBoxContainer = HBoxContainer.new()
		rh.add_theme_constant_override("separation", 12)
		row_card.add_child(rh)

		var info_v: VBoxContainer = VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 3)
		rh.add_child(info_v)

		var name_l: Label = Label.new()
		name_l.text = "%s %s  %s  (Lv.%d/%d)" % [
			String(sk.get("icon", "⭐")),
			String(sk.get("name", sid)),
			pips,
			cur_lv,
			max_lv,
		]
		name_l.add_theme_font_size_override("font_size", 16)
		name_l.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
		info_v.add_child(name_l)

		var desc_l: Label = Label.new()
		desc_l.text = String(sk.get("desc", ""))
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.add_theme_font_size_override("font_size", 13)
		desc_l.add_theme_color_override("font_color", UiThemeRef.CREAM_LIGHT)
		info_v.add_child(desc_l)

		var btn_txt: String = "已满级 MAX" if is_max else "[%s] 升级 (%dG)" % [keys[idx], scost]
		var btn: Button = UiThemeRef.make_btn(
			btn_txt,
			BTN_BUY_BG if can_buy else BTN_LOCK_BG,
			UiThemeRef.INK_DARK if can_buy else UiThemeRef.TEXT_SOFT_LIGHT,
			14
		)
		btn.custom_minimum_size = Vector2(180.0, 44.0)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.disabled = is_max
		var sid_cap: String = sid
		btn.pressed.connect(func() -> void: skill_upgrade_selected.emit(sid_cap))
		rh.add_child(btn)

	# Row 3: Tower Body Lv.4 -> Lv.5 Ultimate Promotion
	var cur_tlv: int = int(c.get("level", 4))
	var lv5_max: bool = cur_tlv >= TurretSystemRef.MAX_TURRET_LEVEL
	var lv5_cost: int = TurretSystemRef.get_upgrade_cost(state, c)
	var can_lv5: bool = (not lv5_max) and lv5_cost > 0 and gold >= lv5_cost

	var lv5_card: PanelContainer = PanelContainer.new()
	lv5_card.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(
			CARD_READY_BG if can_lv5 else CARD_BG,
			UiThemeRef.GOLD,
			16,
			3,
			14,
			10
		)
	)
	_content_box.add_child(lv5_card)

	var l5h: HBoxContainer = HBoxContainer.new()
	l5h.add_theme_constant_override("separation", 12)
	lv5_card.add_child(l5h)

	var l5v: VBoxContainer = VBoxContainer.new()
	l5v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l5v.add_theme_constant_override("separation", 3)
	l5h.add_child(l5v)

	var l5_title: Label = Label.new()
	l5_title.text = "👑 塔身终极晋升 · Lv.%d / Lv.5" % cur_tlv
	l5_title.add_theme_font_size_override("font_size", 16)
	l5_title.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
	l5v.add_child(l5_title)

	var l5_desc: Label = Label.new()
	l5_desc.text = "大幅强化本塔基础伤害、攻击速度、最大弹匣/耐久，并立刻补满至 100%！"
	l5_desc.add_theme_font_size_override("font_size", 13)
	l5_desc.add_theme_color_override("font_color", UiThemeRef.CREAM_LIGHT)
	l5v.add_child(l5_desc)

	var l5_btn: Button = UiThemeRef.make_btn(
		"👑 已达 Lv.5 MAX" if lv5_max else "[%s] 升至 Lv.5 (%dG)" % [k_lv5, lv5_cost],
		UiThemeRef.GOLD if can_lv5 else BTN_LOCK_BG,
		UiThemeRef.INK_DARK if can_lv5 else UiThemeRef.TEXT_SOFT_LIGHT,
		14
	)
	l5_btn.custom_minimum_size = Vector2(180.0, 44.0)
	l5_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l5_btn.disabled = lv5_max
	l5_btn.pressed.connect(func() -> void: lv5_upgrade_selected.emit())
	l5h.add_child(l5_btn)
