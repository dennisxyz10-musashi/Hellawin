class_name HellawinTheme
extends RefCounted

const FONT_TITLE := "res://assets/shared/ui/fonts/Oxanium.ttf"
const FONT_BODY := "res://assets/shared/ui/fonts/Exo2.ttf"
const BG_DARK := Color("120e24")
const BG_CARD := Color("1c1636")
const BG_HOVER := Color("2b214d")
const ACCENT_ORANGE := Color("ffab55")
const ACCENT_CYAN := Color("52ddff")
const BORDER_IDLE := Color("5b4482")

static func build() -> Theme:
	var theme := Theme.new()
	var body_font := load(FONT_BODY) as FontFile
	var title_font := load(FONT_TITLE) as FontFile
	if body_font:
		theme.default_font = body_font
		theme.default_font_size = 16
	if title_font:
		theme.set_font("font", "HeaderLarge", title_font)

	var normal := _box(BG_CARD, BORDER_IDLE, 2, 8)
	var hover := _box(BG_HOVER, ACCENT_ORANGE, 2, 8)
	var focus := _box(BG_HOVER, ACCENT_CYAN, 3, 8)
	var pressed := _box(BG_DARK, ACCENT_ORANGE, 2, 8)
	theme.set_stylebox("normal", "Button", normal)
	theme.set_stylebox("hover", "Button", hover)
	theme.set_stylebox("focus", "Button", focus)
	theme.set_stylebox("pressed", "Button", pressed)
	theme.set_color("font_color", "Button", Color("f4f0ff"))
	theme.set_color("font_hover_color", "Button", ACCENT_ORANGE)

	var panel := _box(Color(BG_DARK, 0.94), ACCENT_ORANGE, 2, 12)
	theme.set_stylebox("panel", "Panel", panel)
	theme.set_stylebox("panel", "PanelContainer", panel)
	return theme

static func _box(bg: Color, border: Color, bw: int, radius: int) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.set_corner_radius_all(radius)
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	return st
