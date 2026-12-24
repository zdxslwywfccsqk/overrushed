class_name UiTheme
extends RefCounted
## Centralized Nintendo-inspired UI palette and style/widget factories.
##
## Provides cohesive warm-cream, ink-outlined, high-contrast colors and reusable
## StyleBoxFlat / Button / Pill builders with zero gameplay or state dependencies.


# === PALETTE CONSTANTS ===
const INK_DARK: Color = Color(0.14, 0.08, 0.20)
const SHADOW_DARK: Color = Color(0.08, 0.04, 0.14, 0.45)
const BACKDROP_DIM: Color = Color(0.08, 0.04, 0.14, 0.78)

const CREAM_BG: Color = Color(0.98, 0.93, 0.82)
const CREAM_LIGHT: Color = Color(1.0, 0.96, 0.88)
const CREAM_BTN: Color = Color(1.0, 0.96, 0.86)
const CREAM_CARD: Color = Color(1.0, 0.97, 0.90, 0.95)
const LOGO_CREAM: Color = Color(1.0, 0.96, 0.84)
const DISABLED_BG: Color = Color(0.92, 0.88, 0.80)

const CRIMSON: Color = Color(0.92, 0.26, 0.28)
const CRIMSON_BRIGHT: Color = Color(0.94, 0.32, 0.30)
const CRIMSON_BANNER: Color = Color(0.90, 0.22, 0.32)
const CRIMSON_TEXT: Color = Color(0.62, 0.13, 0.11)
const CRIMSON_BANNER_TEXT: Color = Color(0.72, 0.12, 0.12)

const GOLD: Color = Color(1.0, 0.80, 0.26)
const GOLD_BRIGHT: Color = Color(1.0, 0.85, 0.35)
const GOLD_CARD: Color = Color(1.0, 0.82, 0.30)
const GOLD_ALERT: Color = Color(1.0, 0.82, 0.28, 0.96)
const GOLD_PICK: Color = Color(1.0, 0.84, 0.34)
const GOLD_TEXT: Color = Color(1.0, 0.88, 0.45)
const GOLD_STAR: Color = Color(1.0, 0.82, 0.26)
const GOLD_CHIP_BG: Color = Color(0.32, 0.20, 0.06, 0.92)

const MINT: Color = Color(0.30, 0.82, 0.64)

const PANEL_DARK: Color = Color(0.15, 0.09, 0.22, 0.90)
const PANEL_DARK_STRONG: Color = Color(0.15, 0.09, 0.22, 0.92)
const BTN_DARK: Color = Color(0.18, 0.11, 0.26, 0.92)
const HERO_BTN_DARK: Color = Color(0.18, 0.12, 0.28)
const COOP_CHIP_BG: Color = Color(0.28, 0.09, 0.46, 0.92)
const COOP_CHIP_FG: Color = Color(0.95, 0.84, 1.0)
const CTRL_BAR_BG: Color = Color(0.14, 0.08, 0.22, 0.85)
const CTRL_BAR_BORDER: Color = Color(0.36, 0.25, 0.48)

const P1_CYAN: Color = Color(0.30, 0.78, 0.95)
const P1_CYAN_LIGHT: Color = Color(0.56, 0.88, 1.0)
const P2_PINK: Color = Color(1.0, 0.42, 0.56)
const P2_PINK_LIGHT: Color = Color(1.0, 0.65, 0.78)

const TEXT_SUB: Color = Color(0.26, 0.18, 0.32)
const TEXT_MUTED: Color = Color(0.22, 0.14, 0.32)
const TEXT_BODY: Color = Color(0.18, 0.11, 0.26)
const TEXT_SKILL: Color = Color(0.16, 0.10, 0.24)
const TEXT_LIGHT: Color = Color(0.95, 0.92, 1.0)
const TEXT_SOFT_LIGHT: Color = Color(0.94, 0.90, 1.0)


# === STATIC FACTORY HELPERS ===
## Builds a rounded, ink-outlined StyleBoxFlat with soft drop shadow.
static func make_style(
	bg: Color,
	border: Color = INK_DARK,
	radius: int = 16,
	border_w: int = 3,
	pad_h: int = 12,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = SHADOW_DARK
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


## Builds a styled Nintendo-polish Button with normal, hover, pressed, and disabled states.
static func make_btn(
	text: String,
	bg: Color,
	fg: Color = INK_DARK,
	font_sz: int = 17
) -> Button:
	var btn: Button = Button.new()
	btn.text = text
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)
	btn.add_theme_color_override("font_disabled_color", Color(fg.r, fg.g, fg.b, 0.65))
	btn.add_theme_stylebox_override("normal", make_style(bg, INK_DARK, 16, 3, 18, 10))
	btn.add_theme_stylebox_override("hover", make_style(bg.lightened(0.08), INK_DARK, 16, 3, 18, 10))
	btn.add_theme_stylebox_override("pressed", make_style(bg.darkened(0.08), INK_DARK, 16, 3, 18, 10))
	btn.add_theme_stylebox_override("disabled", make_style(bg.darkened(0.06), INK_DARK, 16, 3, 18, 10))
	return btn


## Builds a pill-shaped PanelContainer + Label pair and returns {"panel": PanelContainer, "label": Label}.
static func make_pill(
	text: String,
	fg: Color,
	bg: Color = PANEL_DARK,
	font_sz: int = 14
) -> Dictionary:
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", make_style(bg, INK_DARK, 16, 3, 12, 6))
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_sz)
	label.add_theme_color_override("font_color", fg)
	panel.add_child(label)
	return {
		"panel": panel,
		"label": label,
	}


## Removes and queues all direct children of a container node for deletion.
static func clear_children(node: Node) -> void:
	if node == null:
		return
	for child: Node in node.get_children():
		child.queue_free()
