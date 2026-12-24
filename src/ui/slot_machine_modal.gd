class_name SlotMachineModal
extends RefCounted
## 3-Reel Bullet-Time Gem Slot Machine modal overlay for OverRushed v3.0.
##
## Runs entirely on unscaled delta time while the 3D Animal Village runs at 0.2x
## slow-motion behind a translucent vignette. Emits `reward_claimed(roll)` once all
## three reels lock and the player confirms via button click or Space/Enter.


# === PRELOADS ===
const UiThemeRef = preload("res://src/ui/ui_theme.gd")
const CasinoCatalogRef = preload("res://src/data/casino_catalog.gd")


# === SIGNALS ===
signal reward_claimed(roll: Dictionary)


# === CONSTANTS ===
const REEL_STOP_TIMES: Array[float] = [0.70, 1.18, 1.68]
const SPIN_TICK_SEC: float = 0.065

const VIGNETTE_BG: Color = Color(0.06, 0.03, 0.12, 0.56)
const CABINET_BG: Color = Color(0.56, 0.09, 0.18, 0.97)
const CABINET_INNER_BG: Color = Color(0.20, 0.06, 0.16, 0.92)
const REEL_SPIN_BORDER: Color = Color(0.95, 0.78, 0.34, 0.85)
const REEL_LOCK_BORDER: Color = Color(1.0, 0.90, 0.34, 1.0)
const BTN_CLAIM_BG: Color = Color(0.24, 0.78, 0.48, 1.0)
const BTN_WAIT_BG: Color = Color(0.32, 0.22, 0.34, 0.90)
const TIER_JACKPOT_COL: Color = Color(1.0, 0.88, 0.26, 1.0)
const TIER_PAIR_COL: Color = Color(0.42, 0.92, 1.0, 1.0)
const TIER_SINGLE_COL: Color = Color(0.54, 0.96, 0.68, 1.0)
const TIER_MISS_COL: Color = Color(0.86, 0.72, 0.78, 1.0)


# === VIEW REFERENCES ===
var root: ColorRect = null

var _cabinet_panel: PanelContainer = null
var _lbl_header: Label = null
var _reel_widgets: Array[Dictionary] = []
var _result_panel: PanelContainer = null
var _lbl_result_title: Label = null
var _lbl_result_summary: Label = null
var _btn_confirm: Button = null


# === RUNTIME STATE ===
var _open: bool = false
var _spinning: bool = false
var _finished: bool = false
var _elapsed: float = 0.0
var _tick_accum: float = 0.0
var _pulse_clock: float = 0.0
var _reel_stopped: Array[bool] = [false, false, false]
var _reel_cursors: Array[int] = [0, 2, 4]
var _target_symbols: Array[Dictionary] = []
var _current_roll: Dictionary = {}


# === PUBLIC API ===
## Constructs the 3-reel slot machine cabinet modal under `parent_layer` (initially hidden).
func build(parent_layer: CanvasLayer) -> void:
	root = ColorRect.new()
	root.name = "SlotMachineModal"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.color = VIGNETTE_BG
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.visible = false
	parent_layer.add_child(root)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	_cabinet_panel = PanelContainer.new()
	_cabinet_panel.custom_minimum_size = Vector2(560.0, 380.0)
	_cabinet_panel.add_theme_stylebox_override("panel", _make_cabinet_style(UiThemeRef.GOLD))
	center.add_child(_cabinet_panel)

	var body: VBoxContainer = VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 14)
	_cabinet_panel.add_child(body)

	var header_pill: PanelContainer = PanelContainer.new()
	header_pill.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(CABINET_INNER_BG, UiThemeRef.GOLD, 16, 3, 14, 7)
	)
	body.add_child(header_pill)

	_lbl_header = Label.new()
	_lbl_header.text = "🎰 村落晶钻老虎机 · 英雄 拉霸中！(0.2× 慢动作保护)"
	_lbl_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_header.add_theme_font_size_override("font_size", 16)
	_lbl_header.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
	_lbl_header.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
	_lbl_header.add_theme_constant_override("outline_size", 4)
	header_pill.add_child(_lbl_header)

	var reels_row: HBoxContainer = HBoxContainer.new()
	reels_row.alignment = BoxContainer.ALIGNMENT_CENTER
	reels_row.add_theme_constant_override("separation", 16)
	body.add_child(reels_row)

	_reel_widgets.clear()
	for idx: int in range(3):
		var widget: Dictionary = _build_reel_window(reels_row, idx)
		_reel_widgets.append(widget)

	_result_panel = PanelContainer.new()
	_result_panel.custom_minimum_size = Vector2(500.0, 78.0)
	_result_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(CABINET_INNER_BG, UiThemeRef.GOLD_CARD, 16, 3, 16, 10)
	)
	body.add_child(_result_panel)

	var res_vbox: VBoxContainer = VBoxContainer.new()
	res_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	res_vbox.add_theme_constant_override("separation", 4)
	_result_panel.add_child(res_vbox)

	_lbl_result_title = Label.new()
	_lbl_result_title.text = "✨ 滚轮飞转中... 祈祷三连 777 超级暴击！"
	_lbl_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_result_title.add_theme_font_size_override("font_size", 18)
	_lbl_result_title.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
	_lbl_result_title.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
	_lbl_result_title.add_theme_constant_override("outline_size", 4)
	res_vbox.add_child(_lbl_result_title)

	_lbl_result_summary = Label.new()
	_lbl_result_summary.text = "三连同图触发 777 超级大奖 · 双图触发双星联动"
	_lbl_result_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_result_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_result_summary.add_theme_font_size_override("font_size", 14)
	_lbl_result_summary.add_theme_color_override("font_color", UiThemeRef.CREAM_LIGHT)
	res_vbox.add_child(_lbl_result_summary)

	_btn_confirm = UiThemeRef.make_btn(
		"✨ 收下增益，继续守村！ (Space/Enter)",
		BTN_CLAIM_BG,
		UiThemeRef.INK_DARK,
		17
	)
	_btn_confirm.custom_minimum_size = Vector2(390.0, 48.0)
	_btn_confirm.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_btn_confirm.disabled = true
	_btn_confirm.pressed.connect(try_confirm)
	body.add_child(_btn_confirm)

	_apply_confirm_button_state(false)


## Returns true while the slot machine modal is open and visible.
func is_open() -> bool:
	return _open and root != null and root.visible


## Opens the modal for `player_name` and starts the 3-reel bullet-time spin toward `roll`.
func open_and_spin(roll: Dictionary, player_name: String) -> void:
	if root == null:
		return

	_current_roll = roll.duplicate(true)
	_target_symbols = _extract_target_symbols(_current_roll)

	var sym_count: int = maxi(1, CasinoCatalogRef.SLOT_SYMBOLS.size())
	_reel_cursors = [
		randi() % sym_count,
		(randi() + 2) % sym_count,
		(randi() + 4) % sym_count,
	]
	_reel_stopped = [false, false, false]
	_elapsed = 0.0
	_tick_accum = 0.0
	_pulse_clock = 0.0
	_open = true
	_spinning = true
	_finished = false

	var display_name: String = player_name if player_name != "" else "村落英雄"
	_lbl_header.text = "🎰 村落晶钻老虎机 · %s 拉霸中！(0.2× 慢动作保护)" % display_name

	_lbl_result_title.text = "✨ 滚轮飞转中... 祈祷三连 777 超级暴击！"
	_lbl_result_title.add_theme_font_size_override("font_size", 18)
	_lbl_result_title.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT)
	_lbl_result_summary.text = "0.2× 慢动作保护已开启 · 滚轮逐个锁定中..."

	_result_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(CABINET_INNER_BG, UiThemeRef.GOLD_CARD, 16, 3, 16, 10)
	)
	_cabinet_panel.add_theme_stylebox_override("panel", _make_cabinet_style(UiThemeRef.GOLD))
	_apply_confirm_button_state(false)

	for i: int in range(3):
		var init_sym: Dictionary = _symbol_at_index(_reel_cursors[i])
		_apply_reel_visual(i, init_sym, false)

	root.visible = true
	SoundFX.play("click")


## Advances reel spinning, staggered lock-ins, SFX, and celebration glow using unscaled dt.
func update(unscaled_dt: float) -> void:
	if not _open:
		return

	var dt: float = clampf(unscaled_dt, 0.0, 0.1)
	_pulse_clock += dt

	if _spinning:
		_elapsed += dt
		_tick_accum += dt

		for i: int in range(3):
			if not _reel_stopped[i] and _elapsed >= REEL_STOP_TIMES[i]:
				_reel_stopped[i] = true
				_apply_reel_visual(i, _target_symbols[i], true)
				SoundFX.play("coin", 0.0, 0.98 + float(i) * 0.12)

		if _reel_stopped[0] and _reel_stopped[1] and _reel_stopped[2]:
			_spinning = false
			_finished = true
			_show_final_result()
			var tier: String = _get_roll_tier()
			if tier == "miss":
				SoundFX.play("alert")
			elif tier == "jackpot":
				SoundFX.play("win")
			else:
				SoundFX.play("levelup")
			return

		if _tick_accum >= SPIN_TICK_SEC:
			_tick_accum -= SPIN_TICK_SEC
			var sym_count: int = maxi(1, CasinoCatalogRef.SLOT_SYMBOLS.size())
			var any_spinning: bool = false
			for i: int in range(3):
				if not _reel_stopped[i]:
					_reel_cursors[i] = (_reel_cursors[i] + 1) % sym_count
					_apply_reel_visual(i, _symbol_at_index(_reel_cursors[i]), false)
					any_spinning = true
			if any_spinning:
				SoundFX.play("click", -4.0, 1.04 + randf_range(-0.05, 0.07))
	elif _finished:
		var tier: String = _get_roll_tier()
		if tier == "jackpot" and _cabinet_panel != null:
			var glow_t: float = 0.5 + 0.5 * sin(_pulse_clock * 9.0)
			var border_col: Color = UiThemeRef.GOLD.lerp(Color(1.0, 0.98, 0.72, 1.0), glow_t)
			_cabinet_panel.add_theme_stylebox_override("panel", _make_cabinet_style(border_col))


## Claims the completed roll reward and closes the modal (safe to bind to Space/Enter).
func try_confirm() -> void:
	if not _open or not _finished:
		return

	var claimed: Dictionary = _current_roll.duplicate(true)
	SoundFX.play("click")
	close()
	reward_claimed.emit(claimed)


## Immediately closes and hides the slot machine modal without emitting `reward_claimed`.
func close() -> void:
	_open = false
	_spinning = false
	_finished = false
	if root != null:
		root.visible = false


# === PRIVATE BUILDERS & VISUAL HELPERS ===
func _build_reel_window(parent: HBoxContainer, idx: int) -> Dictionary:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "ReelWindow%d" % idx
	panel.custom_minimum_size = Vector2(140.0, 140.0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 4)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vbox)

	var icon_lbl: Label = Label.new()
	icon_lbl.text = "🎰"
	icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_lbl.add_theme_font_size_override("font_size", 54)
	icon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(icon_lbl)

	var title_lbl: Label = Label.new()
	title_lbl.text = "旋转中"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
	title_lbl.add_theme_constant_override("outline_size", 4)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title_lbl)

	return {
		"panel": panel,
		"icon": icon_lbl,
		"title": title_lbl,
	}


func _apply_reel_visual(idx: int, sym: Dictionary, locked: bool) -> void:
	if idx < 0 or idx >= _reel_widgets.size():
		return

	var widget: Dictionary = _reel_widgets[idx]
	var panel: PanelContainer = widget["panel"]
	var icon_lbl: Label = widget["icon"]
	var title_lbl: Label = widget["title"]

	var base_col: Color = sym.get("color", UiThemeRef.GOLD) as Color
	var bg_col: Color = base_col.darkened(0.08) if locked else base_col.darkened(0.32)
	bg_col.a = 0.96 if locked else 0.88
	var border_col: Color = REEL_LOCK_BORDER if locked else REEL_SPIN_BORDER
	var border_w: int = 5 if locked else 3

	var sb: StyleBoxFlat = UiThemeRef.make_style(bg_col, border_col, 18, border_w, 8, 8)
	if locked:
		sb.shadow_color = Color(base_col.r, base_col.g, base_col.b, 0.55)
		sb.shadow_size = 8
		sb.shadow_offset = Vector2(0.0, 2.0)
	panel.add_theme_stylebox_override("panel", sb)

	icon_lbl.text = String(sym.get("icon", "🎰"))
	title_lbl.text = String(sym.get("name", "神秘增益"))


func _show_final_result() -> void:
	var tier: String = _get_roll_tier()
	var title_text: String = "🎲 幸运增益到手!"
	var title_col: Color = TIER_SINGLE_COL
	var title_sz: int = 20
	var banner_border: Color = TIER_SINGLE_COL

	if tier == "miss":
		title_text = "💨 谢谢惠顾！"
		title_col = TIER_MISS_COL
		title_sz = 22
		banner_border = TIER_MISS_COL
		_btn_confirm.text = "😅 下次一定中大奖！(Space/Enter)"
	elif tier == "jackpot":
		title_text = "🌟 777 超级三连大奖!!"
		title_col = TIER_JACKPOT_COL
		title_sz = 23
		banner_border = UiThemeRef.GOLD_BRIGHT
		_btn_confirm.text = "✨ 收下超级大奖，继续守村！(Space/Enter)"
	elif tier == "pair":
		title_text = "✨ 实打实场上大奖到手!"
		title_col = TIER_PAIR_COL
		title_sz = 21
		banner_border = TIER_PAIR_COL
		_btn_confirm.text = "✨ 收下增益，继续守村！(Space/Enter)"
	else:
		_btn_confirm.text = "✨ 收下增益，继续守村！(Space/Enter)"

	_lbl_result_title.text = title_text
	_lbl_result_title.add_theme_font_size_override("font_size", title_sz)
	_lbl_result_title.add_theme_color_override("font_color", title_col)

	var summary: String = String(_current_roll.get("summary", ""))
	if summary == "":
		summary = _fallback_summary(tier)
	_lbl_result_summary.text = summary

	_result_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(CABINET_INNER_BG, banner_border, 16, 3, 16, 10)
	)
	_apply_confirm_button_state(true)


func _apply_confirm_button_state(enabled: bool) -> void:
	if _btn_confirm == null:
		return
	_btn_confirm.disabled = not enabled
	if enabled:
		_btn_confirm.add_theme_color_override("font_color", UiThemeRef.INK_DARK)
		_btn_confirm.add_theme_color_override("font_hover_color", UiThemeRef.INK_DARK)
		_btn_confirm.add_theme_color_override("font_pressed_color", UiThemeRef.INK_DARK)
		_btn_confirm.add_theme_stylebox_override(
			"normal",
			UiThemeRef.make_style(BTN_CLAIM_BG, UiThemeRef.GOLD_BRIGHT, 16, 4, 18, 10)
		)
		_btn_confirm.add_theme_stylebox_override(
			"hover",
			UiThemeRef.make_style(BTN_CLAIM_BG.lightened(0.10), UiThemeRef.GOLD_BRIGHT, 16, 4, 18, 10)
		)
		_btn_confirm.add_theme_stylebox_override(
			"pressed",
			UiThemeRef.make_style(BTN_CLAIM_BG.darkened(0.08), UiThemeRef.GOLD, 16, 4, 18, 10)
		)
	else:
		_btn_confirm.add_theme_color_override("font_disabled_color", Color(0.86, 0.80, 0.90, 0.72))
		_btn_confirm.add_theme_stylebox_override(
			"disabled",
			UiThemeRef.make_style(BTN_WAIT_BG, UiThemeRef.INK_DARK, 16, 3, 18, 10)
		)


func _make_cabinet_style(border_col: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = UiThemeRef.make_style(CABINET_BG, border_col, 24, 5, 22, 18)
	sb.shadow_color = Color(0.08, 0.03, 0.14, 0.72)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0.0, 6.0)
	return sb


# === PRIVATE DATA RESOLUTION HELPERS ===
func _extract_target_symbols(roll: Dictionary) -> Array[Dictionary]:
	var resolved: Array[Dictionary] = []
	var raw_reels: Variant = roll.get("reels", [])
	if raw_reels is Array:
		for item: Variant in raw_reels as Array:
			resolved.append(_resolve_symbol(item))
			if resolved.size() >= 3:
				break
	while resolved.size() < 3:
		resolved.append(_symbol_at_index(resolved.size()))
	return resolved


func _resolve_symbol(entry: Variant) -> Dictionary:
	if entry is Dictionary:
		var d: Dictionary = entry as Dictionary
		if d.has("icon") and d.has("name"):
			return d
		if d.has("id"):
			return _find_symbol_by_id(String(d["id"]))
	elif entry is String:
		return _find_symbol_by_id(String(entry))
	elif entry is int:
		return _symbol_at_index(int(entry))
	return _symbol_at_index(0)


func _find_symbol_by_id(sym_id: String) -> Dictionary:
	for raw_sym: Variant in CasinoCatalogRef.SLOT_SYMBOLS:
		var sym: Dictionary = raw_sym as Dictionary
		if String(sym.get("id", "")) == sym_id:
			return sym
	return _symbol_at_index(0)


func _symbol_at_index(index: int) -> Dictionary:
	var syms: Array = CasinoCatalogRef.SLOT_SYMBOLS
	if syms.is_empty():
		return {
			"id": "damage",
			"icon": "⚔️",
			"name": "狂暴尖牙",
			"color": UiThemeRef.CRIMSON,
		}
	return syms[posmod(index, syms.size())] as Dictionary


func _get_roll_tier() -> String:
	var tier: String = String(_current_roll.get("tier", ""))
	if tier in ["jackpot", "pair", "single", "miss"]:
		return tier
	if _target_symbols.size() == 3:
		var id0: String = String(_target_symbols[0].get("id", ""))
		var id1: String = String(_target_symbols[1].get("id", ""))
		var id2: String = String(_target_symbols[2].get("id", ""))
		if id0 == id1 and id1 == id2:
			return "jackpot"
		if id0 == id1 or id1 == id2 or id0 == id2:
			return "pair"
	return "single"


func _fallback_summary(tier: String) -> String:
	var main_sym: Dictionary = _resolve_symbol(_current_roll.get("symbol", _target_symbols[0]))
	if tier == "jackpot":
		return String(main_sym.get("jackpot_desc", "777 三连超级增益生效！"))
	if tier == "pair":
		return String(main_sym.get("pair_desc", "双星联动增益生效！"))
	return String(main_sym.get("single_desc", "幸运增益生效！"))
