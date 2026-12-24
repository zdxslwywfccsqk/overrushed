class_name ModalManager
extends RefCounted
## Modal overlay controller managing Hero Hall, Co-op Guide, Wave Upgrades, Pause, and Match End.
##
## Owns all 5 modal Control trees attached to the UI CanvasLayer. Emits signals for every
## player action and never mutates simulation state or hero progression directly.


# === PRELOADS ===
const UiThemeRef = preload("res://src/ui/ui_theme.gd")
const PortraitLibraryRef = preload("res://src/ui/portrait_library.gd")


# === SIGNALS ===
signal hero_hall_closed
signal hero_tab_selected(hero_id: String)
signal skill_upgrade_requested(hero_id: String, skill_id: String)
signal skill_reset_requested(hero_id: String)
signal coop_guide_closed
signal upgrade_chosen(idx: int)
signal resume_requested
signal restart_requested
signal exit_to_select_requested
signal next_stage_requested


# === CONSTANTS ===
const COOP_GUIDE_TEXT: String = (
	"1. 🏠 非对称 2+2 屋舍防御塔原地建塔：战前 P1 与 P2 各配置 2 座专属工匠防御塔（弹弓塔/火炮塔/炼金塔/雷电塔/金炮塔/哨所）！"
	+ "走进任意路侧空屋舍地基，P1 按 F / E、P2 按 K / J 即可花 🪙 金币原地建造屋舍防御塔；靠近已有防御塔按 E / J 可直接升星强化！\n\n"
	+ "2. 🌟 搬料爆炒 & 接力合体弹：搬运谷仓浆果、灶房爆炒红椒与山泉冰水喂塔装弹；P1 按 G 扔出食材，"
	+ "P2 空中接住（或落地 1.8 秒内拾取）立刻共鸣为 🌟 双人合体超能弹，喂塔触发超载并打出 2.6× 破盾暴击！\n\n"
	+ "3. 🎰 💎 晶钻老虎机（局内所有强化的唯一途径！）& 🎲 幸运游艺屋：局内全部强化增益均来自 🎰 晶钻老虎机！"
	+ "清波守村、击杀精英石精、触发双人协作连携，或前往 🎲 幸运游艺屋（花 50G 博盲盒金币、晶钻喷泉或天降 Lv.2 屋舍防御塔）均可赚取 💎 晶钻！"
	+ "在 🎰 晶钻老虎机屋按 E / J 消耗 2 💎 开启 0.2× 慢动作保护转动 3 滚轮，抽全村逆天增益（三连 777 超级大奖）！\n\n"
	+ "4. 🔔 双钟破石盾 & 🌈 R+O 双雄合击：石精 Boss 开启双人共鸣岩盾时，2.8 秒内同步敲响两侧村口警钟亭"
	+ "粉碎岩盾并触发 2.2× 易伤眩晕！两人 2.6 秒内同放招牌技（R + O）引爆全屏 🌈 双雄虹光天罚，合力守卫村长古橡树屋！"
)


# === VIEW REFERENCES ===
var modal_heroes: Control = null
var modal_coop: Control = null
var modal_upgrade: Control = null
var modal_pause: Control = null
var modal_end: Control = null

var _active_hall_hero: String = "koala"
var _hall_tabs: HBoxContainer = null
var _hall_portrait_card: PanelContainer = null
var _lbl_hall_title: Label = null
var _lbl_hall_lv_xp: Label = null
var _lbl_hall_pts: Label = null
var _lbl_hall_info: Label = null
var _hall_skill_list: VBoxContainer = null

var _lbl_upg_title: Label = null
var _lbl_upg_hint: Label = null
var _upgrade_grid: HBoxContainer = null

var _lbl_end_title: Label = null
var _lbl_end_stars: Label = null
var _lbl_end_desc: Label = null
var _btn_end_next: Button = null


# === PUBLIC API ===
## Constructs all 5 modal overlays under `parent_layer` (initially hidden).
func build(parent_layer: CanvasLayer) -> void:
	_build_hero_hall_modal(parent_layer)
	_build_coop_guide_modal(parent_layer)
	_build_upgrade_modal(parent_layer)
	_build_pause_modal(parent_layer)
	_build_end_modal(parent_layer)


## Returns true when the Hero Hall skill-tree modal is currently visible.
func is_hero_hall_open() -> bool:
	return modal_heroes != null and modal_heroes.visible


## Opens the Hero Hall modal focused on `hero_id`.
func open_hero_hall(hero_id: String) -> void:
	if modal_heroes == null:
		return
	refresh_hero_hall(hero_id)
	modal_heroes.visible = true


## Closes the Hero Hall modal without re-emitting `hero_hall_closed`.
func close_hero_hall() -> void:
	if modal_heroes != null:
		modal_heroes.visible = false


## Rebuilds the Hero Hall tabs, hero summary, and 5-skill upgrade rows for `hero_id`.
func refresh_hero_hall(hero_id: String) -> void:
	if modal_heroes == null:
		return
	_active_hall_hero = hero_id

	UiThemeRef.clear_children(_hall_tabs)
	for raw_hid: Variant in GameData.HERO_IDS:
		var hid: String = String(raw_hid)
		var meta_tab: Dictionary = GameData.get_hero(hid)
		var pr_tab: Dictionary = GameData.get_hero_progress(hid)
		var is_active: bool = (hid == _active_hall_hero)
		var bg_tab: Color = UiThemeRef.GOLD if is_active else UiThemeRef.CREAM_LIGHT

		var btn_tab: Button = UiThemeRef.make_btn("", bg_tab, UiThemeRef.INK_DARK, 13)
		btn_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_tab.custom_minimum_size = Vector2(148.0, 48.0)
		btn_tab.add_theme_stylebox_override(
			"normal",
			UiThemeRef.make_style(bg_tab, UiThemeRef.INK_DARK, 14, 3, 6, 4)
		)
		btn_tab.add_theme_stylebox_override(
			"hover",
			UiThemeRef.make_style(bg_tab.lightened(0.08), UiThemeRef.INK_DARK, 14, 3, 6, 4)
		)
		btn_tab.add_theme_stylebox_override(
			"pressed",
			UiThemeRef.make_style(bg_tab.darkened(0.08), UiThemeRef.INK_DARK, 14, 3, 6, 4)
		)
		btn_tab.pressed.connect(func() -> void:
			refresh_hero_hall(hid)
			hero_tab_selected.emit(hid)
		)

		var tab_margin: MarginContainer = MarginContainer.new()
		tab_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		tab_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tab_margin.add_theme_constant_override("margin_left", 8)
		tab_margin.add_theme_constant_override("margin_right", 8)
		tab_margin.add_theme_constant_override("margin_top", 4)
		tab_margin.add_theme_constant_override("margin_bottom", 4)
		btn_tab.add_child(tab_margin)

		var tab_row: HBoxContainer = HBoxContainer.new()
		tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
		tab_row.add_theme_constant_override("separation", 8)
		tab_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tab_margin.add_child(tab_row)

		var tab_portrait: PanelContainer = PortraitLibraryRef.make_portrait_card(
			PortraitLibraryRef.get_hero_texture(hid),
			32,
			UiThemeRef.CRIMSON if is_active else UiThemeRef.INK_DARK,
			8,
			2
		)
		tab_row.add_child(tab_portrait)

		var tab_col: VBoxContainer = VBoxContainer.new()
		tab_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tab_col.add_theme_constant_override("separation", 0)
		tab_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tab_row.add_child(tab_col)

		var lbl_tab_name: Label = Label.new()
		lbl_tab_name.text = String(meta_tab["short"])
		lbl_tab_name.add_theme_font_size_override("font_size", 13)
		lbl_tab_name.add_theme_color_override("font_color", UiThemeRef.INK_DARK)
		lbl_tab_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tab_col.add_child(lbl_tab_name)

		var tab_pts: int = int(pr_tab["points"])
		var lbl_tab_lv: Label = Label.new()
		lbl_tab_lv.text = "Lv.%d%s" % [
			int(pr_tab["level"]),
			" · %d点" % tab_pts if tab_pts > 0 else "",
		]
		lbl_tab_lv.add_theme_font_size_override("font_size", 11)
		lbl_tab_lv.add_theme_color_override(
			"font_color",
			UiThemeRef.CRIMSON_TEXT if is_active else UiThemeRef.TEXT_SUB
		)
		lbl_tab_lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tab_col.add_child(lbl_tab_lv)

		_hall_tabs.add_child(btn_tab)

	var meta: Dictionary = GameData.get_hero(_active_hall_hero)
	var pr: Dictionary = GameData.get_hero_progress(_active_hall_hero)
	var hero_lv: int = int(pr["level"])
	var cur_xp: int = int(pr.get("xp", 0))
	var xp_req: int = GameData.xp_required(hero_lv)
	var xp_str: String = "MAX" if xp_req <= 0 else "%d / %d" % [cur_xp, xp_req]
	var avail_pts: int = int(pr["points"])

	PortraitLibraryRef.set_card_texture(
		_hall_portrait_card,
		PortraitLibraryRef.get_hero_texture(_active_hall_hero)
	)
	_lbl_hall_title.text = "%s · %s" % [String(meta["name"]), String(meta["title"])]
	_lbl_hall_pts.text = "⭐ 可用 %d 点" % avail_pts
	_lbl_hall_lv_xp.text = "%s  |  Lv.%d / %d  |  XP %s" % [
		String(meta["role"]),
		hero_lv,
		GameData.MAX_HERO_LEVEL,
		xp_str,
	]
	var skills: Array = meta.get("skills", [])
	var sk0: Dictionary = skills[0] if skills.size() > 0 and skills[0] is Dictionary else {}
	var sk4: Dictionary = skills[4] if skills.size() > 4 and skills[4] is Dictionary else {}
	var fallback_basic: String = String(sk0.get("name", "英雄普攻"))
	var fallback_skill: String = String(sk4.get("name", "招牌技"))
	var basic_name: String = String(meta.get("basic_name", meta.get("active_name", fallback_basic)))
	var skill_name: String = String(meta.get("skill_name", meta.get("ult_name", fallback_skill)))

	_lbl_hall_info.text = (
		"⚔️ 零CD普攻(Q/U)：【%s】   |   💥 招牌技(R/O)：【%s】\n"
		+ "核心被动【%s】：%s\n%s"
	) % [
		basic_name,
		skill_name,
		String(meta.get("passive_name", "")),
		String(meta.get("passive_desc", "")),
		String(meta.get("coop_desc", "")),
	]

	UiThemeRef.clear_children(_hall_skill_list)
	for raw_sk: Variant in skills:
		var sk: Dictionary = raw_sk
		var sid: String = String(sk["id"])
		var cur_lv: int = GameData.get_skill_lv(_active_hall_hero, sid)
		var max_lv: int = int(sk["max_lv"])

		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var lbl: Label = Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", UiThemeRef.TEXT_SKILL)
		lbl.text = "%s %s [Lv.%d/%d] — %s" % [
			String(sk["icon"]),
			String(sk["name"]),
			cur_lv,
			max_lv,
			String(sk["desc"]),
		]
		row.add_child(lbl)

		var can_upgrade: bool = cur_lv < max_lv and avail_pts > 0
		var btn_add: Button = UiThemeRef.make_btn(
			"MAX" if cur_lv >= max_lv else "+ 加点",
			UiThemeRef.GOLD if can_upgrade else UiThemeRef.DISABLED_BG,
			UiThemeRef.INK_DARK,
			13
		)
		btn_add.disabled = not can_upgrade
		var hero_cap: String = _active_hall_hero
		btn_add.pressed.connect(func() -> void: skill_upgrade_requested.emit(hero_cap, sid))
		row.add_child(btn_add)
		_hall_skill_list.add_child(row)


## Shows or hides the Co-op Guide modal.
func set_coop_guide_visible(vis: bool) -> void:
	if modal_coop != null:
		modal_coop.visible = vis


## Opens the inter-wave upgrade picker with wave number, bonus gold, and choice cards.
func open_upgrade_modal(
	wave_num: int,
	bonus_gold: int,
	choices: Array,
	next_wave_hint: String = ""
) -> void:
	if modal_upgrade == null:
		return
	if wave_num > 0:
		_lbl_upg_title.text = "✨ 第 %d 波石精击退！（奖金 +%dG）选一项强化" % [wave_num, bonus_gold]
	else:
		_lbl_upg_title.text = "✨ 波次守住！（奖金 +%dG）选一项强化" % bonus_gold

	if next_wave_hint != "":
		_lbl_upg_hint.text = next_wave_hint
	else:
		_lbl_upg_hint.text = "即将迎战第 %d 波石精军团 — 按数字键 1 / 2 / 3 或点击卡片选择强化" % (wave_num + 1)

	UiThemeRef.clear_children(_upgrade_grid)
	for i: int in range(choices.size()):
		var pk: Dictionary = choices[i]
		var btn: Button = UiThemeRef.make_btn(
			"[%d] %s\n%s" % [i + 1, String(pk.get("title", "")), String(pk.get("desc", ""))],
			UiThemeRef.CREAM_LIGHT,
			UiThemeRef.INK_DARK,
			14
		)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var choice_idx: int = i
		btn.pressed.connect(func() -> void: upgrade_chosen.emit(choice_idx))
		_upgrade_grid.add_child(btn)

	modal_upgrade.visible = true


## Closes the inter-wave upgrade modal.
func close_upgrade_modal() -> void:
	if modal_upgrade != null:
		modal_upgrade.visible = false


## Shows or hides the Pause modal.
func set_pause_visible(vis: bool) -> void:
	if modal_pause != null:
		modal_pause.visible = vis


## Populates and displays the Victory / Defeat modal from a ViewModel Dictionary.
func show_end_modal(won: bool, vm: Dictionary) -> void:
	if modal_end == null:
		return

	var coop: Dictionary = vm.get("coop", {})
	if won:
		var stage_name: String = String(vm.get("stage_name", vm.get("stage_short_name", "动物村")))
		var stars: int = clampi(int(vm.get("stars", 3)), 0, 3)
		var kills: int = int(vm.get("kills", 0))
		var synergy: int = int(vm.get("synergy_score", coop.get("synergy_score", 0)))
		var relays: int = int(vm.get("relay_count", coop.get("relay_count", 0)))
		var sync_breaks: int = int(vm.get("sync_breaks", coop.get("sync_breaks", 0)))
		var dual_ults: int = int(vm.get("dual_ults", coop.get("dual_ults", 0)))
		var has_next: bool = bool(vm.get("has_next_stage", int(vm.get("selected_stage", 3)) < 3))

		_lbl_end_title.text = String(vm.get(
			"title",
			"🎉 %s 守卫成功！村长古橡树屋安然无恙！" % stage_name
		))
		_lbl_end_stars.text = "★".repeat(stars) + "☆".repeat(3 - stars)
		_lbl_end_desc.text = String(vm.get(
			"desc",
			"击碎 %d 名石精军团 | 🤝 默契总分 %d · 合体弹 %d 次 · 双钟破盾 %d 次 · 双雄合击 %d 次" % [
				kills,
				synergy,
				relays,
				sync_breaks,
				dual_ults,
			]
		))
		_btn_end_next.visible = has_next
	else:
		var wave_num: int = int(vm.get("wave_num", int(vm.get("wave_index", 0)) + 1))
		_lbl_end_title.text = String(vm.get(
			"title",
			"😵 村长古橡树屋失守！石精军团冲破防线"
		))
		_lbl_end_stars.text = "☆☆☆"
		_lbl_end_desc.text = String(vm.get(
			"desc",
			"坚持到第 %d 波 · 提示：多用 2+2 工匠防御塔原地建塔，攒 💎 去 🎰 晶钻老虎机抽局内全强化增益，石精 Boss 举岩盾时同步敲响警钟亭！" % wave_num
		))
		_btn_end_next.visible = false

	modal_end.visible = true


## Hides all 5 modal overlays immediately.
func hide_all_modals() -> void:
	for modal: Control in [modal_heroes, modal_coop, modal_upgrade, modal_pause, modal_end]:
		if modal != null:
			modal.visible = false


# === PRIVATE MODAL BUILDERS ===
func _build_hero_hall_modal(parent_layer: CanvasLayer) -> void:
	var shell: Dictionary = _make_modal_shell(
		parent_layer,
		"HeroHallModal",
		"🦸 五大 3D 动物英雄 · KR 5 格技能树",
		Vector2(880.0, 645.0)
	)
	modal_heroes = shell["root"]
	var body: VBoxContainer = shell["body"]

	_hall_tabs = HBoxContainer.new()
	_hall_tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	_hall_tabs.add_theme_constant_override("separation", 6)
	body.add_child(_hall_tabs)

	# Luxury Bio Header Card
	var bio_panel: PanelContainer = PanelContainer.new()
	bio_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.CREAM_LIGHT, UiThemeRef.INK_DARK, 18, 3, 14, 12)
	)
	body.add_child(bio_panel)

	var bio_row: HBoxContainer = HBoxContainer.new()
	bio_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	bio_row.add_theme_constant_override("separation", 16)
	bio_panel.add_child(bio_row)

	_hall_portrait_card = PortraitLibraryRef.make_portrait_card(
		null,
		108,
		UiThemeRef.GOLD,
		20,
		4
	)
	bio_row.add_child(_hall_portrait_card)

	var bio_right: VBoxContainer = VBoxContainer.new()
	bio_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bio_right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bio_right.add_theme_constant_override("separation", 5)
	bio_row.add_child(bio_right)

	var title_row: HBoxContainer = HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	bio_right.add_child(title_row)

	_lbl_hall_title = Label.new()
	_lbl_hall_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_hall_title.add_theme_font_size_override("font_size", 18)
	_lbl_hall_title.add_theme_color_override("font_color", UiThemeRef.CRIMSON_TEXT)
	_lbl_hall_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_row.add_child(_lbl_hall_title)

	var pts_pill: Dictionary = UiThemeRef.make_pill(
		"⭐ 可用 0 点",
		UiThemeRef.INK_DARK,
		UiThemeRef.GOLD,
		13
	)
	var pts_panel: PanelContainer = pts_pill["panel"]
	pts_panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.GOLD, UiThemeRef.INK_DARK, 12, 2, 10, 4)
	)
	_lbl_hall_pts = pts_pill["label"]
	title_row.add_child(pts_panel)

	var btn_reset: Button = UiThemeRef.make_btn("🔄 免费洗点", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 13)
	btn_reset.add_theme_stylebox_override(
		"normal",
		UiThemeRef.make_style(UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 12, 2, 10, 4)
	)
	btn_reset.add_theme_stylebox_override(
		"hover",
		UiThemeRef.make_style(UiThemeRef.CREAM_BTN.lightened(0.08), UiThemeRef.INK_DARK, 12, 2, 10, 4)
	)
	btn_reset.add_theme_stylebox_override(
		"pressed",
		UiThemeRef.make_style(UiThemeRef.CREAM_BTN.darkened(0.08), UiThemeRef.INK_DARK, 12, 2, 10, 4)
	)
	btn_reset.pressed.connect(func() -> void: skill_reset_requested.emit(_active_hall_hero))
	title_row.add_child(btn_reset)

	_lbl_hall_lv_xp = Label.new()
	_lbl_hall_lv_xp.add_theme_font_size_override("font_size", 13)
	_lbl_hall_lv_xp.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	bio_right.add_child(_lbl_hall_lv_xp)

	_lbl_hall_info = Label.new()
	_lbl_hall_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_hall_info.add_theme_font_size_override("font_size", 13)
	_lbl_hall_info.add_theme_color_override("font_color", UiThemeRef.TEXT_BODY)
	bio_right.add_child(_lbl_hall_info)

	_hall_skill_list = VBoxContainer.new()
	_hall_skill_list.add_theme_constant_override("separation", 6)
	body.add_child(_hall_skill_list)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)

	var btn_ok: Button = UiThemeRef.make_btn("✅ 完成加点", UiThemeRef.CRIMSON, Color.WHITE, 15)
	btn_ok.pressed.connect(func() -> void:
		modal_heroes.visible = false
		hero_hall_closed.emit()
	)

	actions.add_child(btn_ok)
	body.add_child(actions)


func _build_coop_guide_modal(parent_layer: CanvasLayer) -> void:
	var shell: Dictionary = _make_modal_shell(
		parent_layer,
		"CoopGuideModal",
		"🤝 动物村防卫战 v3.2 · 双人协作必看机制",
		Vector2(760.0, 500.0)
	)
	modal_coop = shell["root"]
	var body: VBoxContainer = shell["body"]

	var lbl_text: Label = Label.new()
	lbl_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_text.add_theme_font_size_override("font_size", 14)
	lbl_text.add_theme_color_override("font_color", UiThemeRef.TEXT_BODY)
	lbl_text.text = COOP_GUIDE_TEXT
	body.add_child(lbl_text)

	var btn_ok: Button = UiThemeRef.make_btn("懂了，守护村长古橡树屋！", UiThemeRef.CRIMSON, Color.WHITE, 16)
	btn_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_ok.pressed.connect(func() -> void:
		modal_coop.visible = false
		coop_guide_closed.emit()
	)
	body.add_child(btn_ok)


func _build_upgrade_modal(parent_layer: CanvasLayer) -> void:
	var shell: Dictionary = _make_modal_shell(
		parent_layer,
		"UpgradeModal",
		"✨ 波次守住！选择一项双人强化",
		Vector2(780.0, 320.0)
	)
	modal_upgrade = shell["root"]
	_lbl_upg_title = shell["title_lbl"]
	var body: VBoxContainer = shell["body"]

	_lbl_upg_hint = Label.new()
	_lbl_upg_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_upg_hint.add_theme_font_size_override("font_size", 13)
	_lbl_upg_hint.add_theme_color_override("font_color", UiThemeRef.TEXT_MUTED)
	body.add_child(_lbl_upg_hint)

	_upgrade_grid = HBoxContainer.new()
	_upgrade_grid.add_theme_constant_override("separation", 12)
	body.add_child(_upgrade_grid)


func _build_pause_modal(parent_layer: CanvasLayer) -> void:
	var shell: Dictionary = _make_modal_shell(
		parent_layer,
		"PauseModal",
		"⏸ 动物村暂歇",
		Vector2(460.0, 220.0)
	)
	modal_pause = shell["root"]
	var body: VBoxContainer = shell["body"]

	var actions: HBoxContainer = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)

	var btn_resume: Button = UiThemeRef.make_btn("▶ 继续守村", UiThemeRef.CRIMSON, Color.WHITE, 15)
	btn_resume.pressed.connect(func() -> void: resume_requested.emit())

	var btn_restart: Button = UiThemeRef.make_btn("🔄 重开本关", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 15)
	btn_restart.pressed.connect(func() -> void: restart_requested.emit())

	var btn_select: Button = UiThemeRef.make_btn("🗺️ 选关", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 15)
	btn_select.pressed.connect(func() -> void: exit_to_select_requested.emit())

	actions.add_child(btn_resume)
	actions.add_child(btn_restart)
	actions.add_child(btn_select)
	body.add_child(actions)


func _build_end_modal(parent_layer: CanvasLayer) -> void:
	var shell: Dictionary = _make_modal_shell(
		parent_layer,
		"EndModal",
		"🎉 村长古橡树屋守卫成功！",
		Vector2(580.0, 310.0)
	)
	modal_end = shell["root"]
	_lbl_end_title = shell["title_lbl"]
	var body: VBoxContainer = shell["body"]

	_lbl_end_stars = Label.new()
	_lbl_end_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_end_stars.add_theme_font_size_override("font_size", 40)
	_lbl_end_stars.add_theme_color_override("font_color", UiThemeRef.GOLD_STAR)
	body.add_child(_lbl_end_stars)

	_lbl_end_desc = Label.new()
	_lbl_end_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_end_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_end_desc.add_theme_color_override("font_color", UiThemeRef.TEXT_BODY)
	body.add_child(_lbl_end_desc)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)

	_btn_end_next = UiThemeRef.make_btn("➡️ 下一关", UiThemeRef.CRIMSON, Color.WHITE, 15)
	_btn_end_next.pressed.connect(func() -> void: next_stage_requested.emit())

	var btn_replay: Button = UiThemeRef.make_btn("🔄 再来一局", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 15)
	btn_replay.pressed.connect(func() -> void: restart_requested.emit())

	var btn_select: Button = UiThemeRef.make_btn("🗺️ 选关", UiThemeRef.CREAM_BTN, UiThemeRef.INK_DARK, 15)
	btn_select.pressed.connect(func() -> void: exit_to_select_requested.emit())

	actions.add_child(_btn_end_next)
	actions.add_child(btn_replay)
	actions.add_child(btn_select)
	body.add_child(actions)


func _make_modal_shell(
	parent_layer: CanvasLayer,
	node_name: String,
	title_text: String,
	min_sz: Vector2
) -> Dictionary:
	var bg: ColorRect = ColorRect.new()
	bg.name = node_name
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = UiThemeRef.BACKDROP_DIM
	bg.visible = false
	parent_layer.add_child(bg)

	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(center)

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = min_sz
	panel.add_theme_stylebox_override(
		"panel",
		UiThemeRef.make_style(UiThemeRef.CREAM_BG, UiThemeRef.INK_DARK, 22, 4, 22, 18)
	)
	center.add_child(panel)

	var body: VBoxContainer = VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	panel.add_child(body)

	var title_lbl: Label = Label.new()
	title_lbl.text = title_text
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", UiThemeRef.CRIMSON_TEXT)
	body.add_child(title_lbl)

	return {
		"root": bg,
		"body": body,
		"title_lbl": title_lbl,
	}
