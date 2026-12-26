class_name KrWorldMap
extends Control
## Full-screen Kingdom Rush style hand-painted Campaign World Map with 12 interactive
## stage flag pins, golden dotted adventure trail, 4 chapter banners, and animated selection halo.

const UiThemeRef = preload("res://src/ui/ui_theme.gd")

signal stage_pin_clicked(stage_id: int)

const MAP_RES_PATH: String = "res://assets/world_map_kr.jpg"

# Normalized (x, y) coordinates on the 16:9 hand-painted continent map (Stages 1..12)
const STAGE_PINS: Dictionary = {
	1: Vector2(0.205, 0.765), # Ch.1 Meadow - Oak Cottages
	2: Vector2(0.365, 0.720), # Ch.1 Meadow - Cobble Crossroads
	3: Vector2(0.495, 0.545), # Ch.1 Finale - Highland Fork
	4: Vector2(0.285, 0.445), # Ch.2 Onsen - Maple Clearing
	5: Vector2(0.225, 0.250), # Ch.2 Onsen - Glacier Mountain Pass
	6: Vector2(0.405, 0.325), # Ch.2 Finale - Hot Springs Terrace
	7: Vector2(0.585, 0.365), # Ch.3 Windmill - Red-Rock Trail
	8: Vector2(0.615, 0.205), # Ch.3 Windmill - Northern Windmill Crest
	9: Vector2(0.805, 0.275), # Ch.3 Finale - Twin-Windmill Plateau
	10: Vector2(0.655, 0.635), # Ch.4 Starlit - Twilight Ruins Arch
	11: Vector2(0.695, 0.790), # Ch.4 Starlit - Crystal Stone Gate
	12: Vector2(0.845, 0.635), # Ch.4 GRAND FINALE - Starlit Royal Citadel
}

const CHAPTER_BANNERS: Array = [
	{"chap": 1, "pos": Vector2(0.22, 0.90), "title": "🌿 第一章 · 青草橡树村", "col": Color(0.22, 0.66, 0.28)},
	{"chap": 2, "pos": Vector2(0.18, 0.12), "title": "♨️ 第二章 · 雾泉温泉乡", "col": Color(0.22, 0.58, 0.86)},
	{"chap": 3, "pos": Vector2(0.75, 0.11), "title": "🌾 第三章 · 落日风车峡", "col": Color(0.86, 0.46, 0.16)},
	{"chap": 4, "pos": Vector2(0.84, 0.88), "title": "🌙 第四章 · 星辉古堡夜", "col": Color(0.48, 0.30, 0.84)},
]

const CHAPTER_COLORS: Dictionary = {
	1: Color(0.26, 0.78, 0.34),
	2: Color(0.28, 0.72, 0.96),
	3: Color(0.95, 0.54, 0.18),
	4: Color(0.64, 0.42, 0.98),
}

const BOSS_STAGES: Array[int] = [3, 6, 9, 12]

var _bg_rect: TextureRect = null
var _trail_layer: Control = null
var _pins_layer: Control = null
var _pin_nodes: Dictionary = {}
var _selected_stage: int = 1
var _pulse_clock: float = 0.0
var _last_layout_size: Vector2 = Vector2.ZERO


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_layers()
	resized.connect(_layout_all)
	call_deferred("_layout_all")


func _process(delta: float) -> void:
	if not visible:
		return
	if size != _last_layout_size:
		_layout_all()
	_pulse_clock += delta
	if _trail_layer != null:
		_trail_layer.queue_redraw()


func refresh(selected_stage: int) -> void:
	_selected_stage = selected_stage
	for sid_v: Variant in GameData.STAGE_IDS:
		var sid: int = int(sid_v)
		if not _pin_nodes.has(sid):
			continue
		var info: Dictionary = _pin_nodes[sid]
		var btn: Button = info["btn"] as Button
		var stars_lbl: Label = info["stars"] as Label
		var name_lbl: Label = info["name"] as Label
		var name_panel: PanelContainer = info["name_panel"] as PanelContainer
		var is_sel: bool = (sid == selected_stage)
		var stage: Dictionary = GameData.get_stage(sid)
		var chap: int = int(stage.get("chapter", 1))
		var chap_col: Color = CHAPTER_COLORS.get(chap, UiThemeRef.GOLD) as Color
		var is_boss: bool = BOSS_STAGES.has(sid)
		var stars: int = GameData.get_best_stars(sid)

		var bg_col: Color = UiThemeRef.CRIMSON_BRIGHT if is_boss else chap_col
		if is_sel:
			bg_col = UiThemeRef.GOLD
		var border_col: Color = UiThemeRef.INK_DARK if not is_sel else Color(1.0, 0.98, 0.76)
		var bw: int = 4 if is_sel else 3
		btn.add_theme_stylebox_override("normal", UiThemeRef.make_style(bg_col, border_col, 24, bw, 4, 2))
		btn.add_theme_stylebox_override("hover", UiThemeRef.make_style(bg_col.lightened(0.14), UiThemeRef.GOLD_BRIGHT, 24, 4, 4, 2))
		btn.add_theme_stylebox_override("pressed", UiThemeRef.make_style(bg_col.darkened(0.10), UiThemeRef.GOLD_BRIGHT, 24, 4, 4, 2))
		var fg: Color = UiThemeRef.INK_DARK if is_sel else Color.WHITE
		btn.add_theme_color_override("font_color", fg)
		btn.add_theme_color_override("font_hover_color", fg)
		btn.add_theme_color_override("font_pressed_color", fg)

		stars_lbl.text = "★".repeat(stars) + "☆".repeat(3 - stars)
		stars_lbl.add_theme_color_override("font_color", UiThemeRef.GOLD_BRIGHT if stars > 0 else Color(0.88, 0.86, 0.78))
		name_lbl.text = "%d.%s" % [sid, String(stage["short_name"])]
		name_panel.add_theme_stylebox_override(
			"panel",
			UiThemeRef.make_style(
				UiThemeRef.GOLD_CARD if is_sel else UiThemeRef.PANEL_DARK,
				UiThemeRef.INK_DARK if is_sel else chap_col,
				8,
				2,
				7,
				2
			)
		)
		name_lbl.add_theme_color_override("font_color", UiThemeRef.INK_DARK if is_sel else UiThemeRef.CREAM_LIGHT)
	_layout_all()
	if _trail_layer != null:
		_trail_layer.queue_redraw()


func _build_layers() -> void:
	# 1) Full-screen painted Kingdom Rush World Map texture
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = _load_map_texture()
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg_rect)

	# Subtle warm vignette border framing the continent
	var vig: ColorRect = ColorRect.new()
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.color = Color(0.06, 0.04, 0.10, 0.08)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)

	# 2) Trail & Selection Halo custom-drawn overlay
	_trail_layer = Control.new()
	_trail_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_trail_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trail_layer.draw.connect(_on_draw_trails)
	add_child(_trail_layer)

	# 3) Interactive Chapter Banners + 12 Stage Flag Pins
	_pins_layer = Control.new()
	_pins_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pins_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pins_layer)

	# 4 Chapter Region Banners
	for cb_v: Variant in CHAPTER_BANNERS:
		var cb: Dictionary = cb_v as Dictionary
		var banner: PanelContainer = PanelContainer.new()
		banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ccol: Color = cb["col"] as Color
		banner.add_theme_stylebox_override("panel", UiThemeRef.make_style(Color(ccol.r * 0.45, ccol.g * 0.45, ccol.b * 0.45, 0.90), UiThemeRef.GOLD, 14, 3, 14, 5))
		var lbl: Label = Label.new()
		lbl.text = String(cb["title"])
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", UiThemeRef.LOGO_CREAM)
		lbl.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		banner.add_child(lbl)
		banner.set_meta("norm_pos", cb["pos"])
		banner.set_meta("is_banner", true)
		_pins_layer.add_child(banner)

	# 12 Interactive Stage Flag Pins
	for sid_v: Variant in GameData.STAGE_IDS:
		var sid: int = int(sid_v)
		var is_boss: bool = BOSS_STAGES.has(sid)
		var wrap: VBoxContainer = VBoxContainer.new()
		wrap.alignment = BoxContainer.ALIGNMENT_CENTER
		wrap.add_theme_constant_override("separation", 2)
		wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.set_meta("norm_pos", STAGE_PINS.get(sid, Vector2(0.5, 0.5)))

		var btn_sz: float = 54.0 if is_boss else 46.0
		var btn: Button = Button.new()
		btn.text = ("👑%d" % sid) if sid == 12 else (("☠%d" % sid) if is_boss else str(sid))
		btn.custom_minimum_size = Vector2(btn_sz, btn_sz)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_size_override("font_size", 16 if is_boss else 17)
		var sid_cap: int = sid
		btn.pressed.connect(func() -> void: stage_pin_clicked.emit(sid_cap))
		wrap.add_child(btn)

		var stars_lbl: Label = Label.new()
		stars_lbl.text = "☆☆☆"
		stars_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stars_lbl.add_theme_font_size_override("font_size", 12)
		stars_lbl.add_theme_color_override("font_outline_color", UiThemeRef.INK_DARK)
		stars_lbl.add_theme_constant_override("outline_size", 5)
		stars_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrap.add_child(stars_lbl)

		var name_panel: PanelContainer = PanelContainer.new()
		name_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		name_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var name_lbl: Label = Label.new()
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 11)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_panel.add_child(name_lbl)
		wrap.add_child(name_panel)

		_pins_layer.add_child(wrap)
		_pin_nodes[sid] = {
			"wrap": wrap,
			"btn": btn,
			"stars": stars_lbl,
			"name": name_lbl,
			"name_panel": name_panel,
		}


func _layout_all() -> void:
	if _pins_layer == null:
		return
	var sz: Vector2 = size
	if sz.x < 10.0 or sz.y < 10.0:
		return
	_last_layout_size = sz
	for ch: Node in _pins_layer.get_children():
		if not (ch is Control) or not ch.has_meta("norm_pos"):
			continue
		var c: Control = ch as Control
		var np: Vector2 = c.get_meta("norm_pos") as Vector2
		var msz: Vector2 = c.get_combined_minimum_size()
		c.size = msz
		if bool(c.get_meta("is_banner", false)):
			c.position = Vector2(np.x * sz.x - msz.x * 0.5, np.y * sz.y - msz.y * 0.5)
		else:
			# Anchor pin button center directly onto the road coordinate
			c.position = Vector2(np.x * sz.x - msz.x * 0.5, np.y * sz.y - 26.0)


func _on_draw_trails() -> void:
	var sz: Vector2 = _trail_layer.size
	if sz.x < 10.0 or sz.y < 10.0:
		return

	# Draw Kingdom Rush dotted adventure trail connecting Stage 1 -> 12
	for sid: int in range(1, 12):
		if not STAGE_PINS.has(sid) or not STAGE_PINS.has(sid + 1):
			continue
		var a: Vector2 = (STAGE_PINS[sid] as Vector2) * sz
		var b: Vector2 = (STAGE_PINS[sid + 1] as Vector2) * sz
		var dist: float = a.distance_to(b)
		var steps: int = maxi(4, int(floor(dist / 22.0)))
		var passed: bool = GameData.get_best_stars(sid) > 0
		var dot_col: Color = Color(1.0, 0.88, 0.28, 0.96) if passed else Color(0.98, 0.94, 0.80, 0.86)
		for i: int in range(1, steps):
			var t: float = float(i) / float(steps)
			var pt: Vector2 = a.lerp(b, t)
			_trail_layer.draw_circle(pt, 6.0, Color(0.14, 0.08, 0.20, 0.78))
			_trail_layer.draw_circle(pt, 3.8, dot_col)

	# Draw animated golden selection halo around the active stage pin!
	if STAGE_PINS.has(_selected_stage):
		var sp: Vector2 = (STAGE_PINS[_selected_stage] as Vector2) * sz
		var r1: float = 34.0 + sin(_pulse_clock * 4.8) * 5.0
		var r2: float = 42.0 + cos(_pulse_clock * 4.8) * 4.0
		_trail_layer.draw_arc(sp, r1, 0.0, TAU, 36, Color(1.0, 0.90, 0.28, 0.95), 4.5, true)
		_trail_layer.draw_arc(sp, r2, 0.0, TAU, 36, Color(1.0, 0.98, 0.72, 0.55), 2.5, true)


func _load_map_texture() -> Texture2D:
	if ResourceLoader.exists(MAP_RES_PATH):
		var res: Resource = ResourceLoader.load(MAP_RES_PATH)
		if res is Texture2D:
			return res as Texture2D
	var abs_p: String = ProjectSettings.globalize_path(MAP_RES_PATH)
	if FileAccess.file_exists(abs_p):
		var img: Image = Image.new()
		if img.load(abs_p) == OK:
			img.generate_mipmaps()
			return ImageTexture.create_from_image(img)
	return null
