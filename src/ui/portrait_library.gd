class_name PortraitLibrary
extends RefCounted
## Cached Nintendo Switch 3D-rendered portrait loader & framed avatar widget factory.
## Works identically in both imported Godot Editor/exported builds and cold-boot clones
## without a pre-built .godot/ import cache.
## Layer: UI Presentation (Level 3).


# === DEPENDENCIES ===

const UiThemeRef = preload("res://src/ui/ui_theme.gd")


# === CONSTANTS ===

const PORTRAIT_DIR: String = "res://src/ui/portraits/"

const HERO_KEYS: Dictionary = {
	"koala": "hero_koala",
	"kangaroo": "hero_kangaroo",
	"rabbit": "hero_rabbit",
	"capybara": "hero_capybara",
	"platypus": "hero_platypus",
}

const CRITTER_KEYS: Dictionary = {
	"frog": "critter_frog",
	"dragon": "critter_dragon",
	"slime": "critter_slime",
	"hedgehog": "critter_hedgehog",
	"greedfrog": "critter_greedfrog",
	"turtle": "critter_turtle",
}

const BOSS_KEYS: Dictionary = {
	"boss": "boss_crab",
	"boss_crab": "boss_crab",
	"boss_frost": "boss_frost",
	"boss_paladin": "boss_paladin",
}

const STAGE_BOSS_KEYS: Dictionary = {
	1: "boss_crab",
	2: "boss_crab",
	3: "boss_paladin",
	4: "boss_frost",
	5: "boss_paladin",
	6: "boss_frost",
	7: "boss_crab",
	8: "boss_frost",
	9: "boss_paladin",
	10: "boss_crab",
	11: "boss_frost",
	12: "boss_paladin",
}


# === STATIC CACHE ===

static var _cache: Dictionary = {}


# === PUBLIC API ===

## Loads and caches a portrait Texture2D by key (e.g., "hero_koala", "critter_frog", "boss_crab").
static func get_texture(key: String) -> Texture2D:
	if key == "":
		return null
	if _cache.has(key):
		return _cache[key] as Texture2D

	var res_path: String = "%s%s.png" % [PORTRAIT_DIR, key]
	var tex: Texture2D = null

	# 1. Standard Godot resource path (imported builds & exported PCK)
	if ResourceLoader.exists(res_path):
		var loaded: Resource = ResourceLoader.load(res_path)
		if loaded is Texture2D:
			tex = loaded as Texture2D

	# 2. Cold-boot fallback (when running directly from git clone without prior --import)
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var img: Image = Image.new()
			if img.load(abs_path) == OK:
				tex = ImageTexture.create_from_image(img)

	if tex != null:
		_cache[key] = tex
	return tex


## Convenience lookup for a hero ID ("koala" .. "platypus").
static func get_hero_texture(hero_id: String) -> Texture2D:
	return get_texture(String(HERO_KEYS.get(hero_id, "")))


## Convenience lookup for a living critter ID ("frog" .. "turtle").
static func get_critter_texture(critter_id: String) -> Texture2D:
	return get_texture(String(CRITTER_KEYS.get(critter_id, "")))


## Convenience lookup for a Boss enemy ID or stage ID.
static func get_boss_texture(boss_id: String) -> Texture2D:
	return get_texture(String(BOSS_KEYS.get(boss_id, "")))


## Convenience lookup for the flagship Boss portrait of a stage (1..3).
static func get_stage_boss_texture(stage_id: int) -> Texture2D:
	return get_texture(String(STAGE_BOSS_KEYS.get(stage_id, "boss_crab")))


## Creates a crisp Nintendo Switch rounded-frame portrait widget (with clip_children rounded corners).
static func make_portrait_card(
	tex: Texture2D,
	size_px: int,
	border_col: Color = UiThemeRef.INK_DARK,
	radius: int = 14,
	border_w: int = 3
) -> PanelContainer:
	var frame: PanelContainer = PanelContainer.new()
	frame.custom_minimum_size = Vector2(size_px, size_px)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = UiThemeRef.CREAM_LIGHT
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = border_w
	sb.content_margin_right = border_w
	sb.content_margin_top = border_w
	sb.content_margin_bottom = border_w
	sb.shadow_color = Color(0.08, 0.04, 0.14, 0.35)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	frame.add_theme_stylebox_override("panel", sb)

	var clip_box: PanelContainer = PanelContainer.new()
	clip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_box.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var inner_sb: StyleBoxFlat = StyleBoxFlat.new()
	inner_sb.bg_color = Color(1.0, 1.0, 1.0, 1.0)
	inner_sb.set_corner_radius_all(maxi(2, radius - border_w))
	clip_box.add_theme_stylebox_override("panel", inner_sb)
	frame.add_child(clip_box)

	var tr: TextureRect = TextureRect.new()
	tr.name = "PortraitTex"
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	clip_box.add_child(tr)

	return frame


## Updates the Texture2D inside a portrait card created by make_portrait_card().
static func set_card_texture(frame: PanelContainer, tex: Texture2D) -> void:
	if frame == null:
		return
	var tr: TextureRect = frame.find_child("PortraitTex", true, false) as TextureRect
	if tr != null:
		tr.texture = tex
