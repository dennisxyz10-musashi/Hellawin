extends RefCounted

const GOLD := Color("ffbc65")
const CYAN := Color("81ebff")
const PORTRAITS := [
	preload("res://assets/art/portraits/lycan.png"),
	preload("res://assets/art/portraits/vesper.png"),
	preload("res://assets/art/portraits/frank.png"),
	preload("res://assets/art/portraits/saci.png"),
	preload("res://assets/art/portraits/phantom.png"),
	preload("res://assets/art/portraits/ankh.png"),
	preload("res://assets/art/portraits/banshee.png"),
	preload("res://assets/art/portraits/cerberus.png"),
	preload("res://assets/art/portraits/jack.png"),
	preload("res://assets/art/portraits/taurus.png"),
	preload("res://data/heroes/boitata_face.tres"),
	preload("res://assets/art/portraits/medusa.png"),
	preload("res://assets/art/portraits/yeti.png")
]
const INK := Color("100e20")
const PALE := Color("eee9ff")

static func panel(fill: Color,edge: Color,corner := 6) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = fill
	st.border_color = edge
	st.set_border_width_all(1)
	st.set_corner_radius_all(corner)
	st.content_margin_left = 9
	st.content_margin_right = 9
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	return st

static func style_root(window: Window) -> void:
	var skin := Theme.new()
	skin.default_font = preload("res://assets/shared/ui/fonts/Exo2.ttf")
	for kind in ["Button","OptionButton","CheckButton","LineEdit"]:
		for entry in [["normal","1b192fee","494264"],["hover","342946","ffbb68"],["pressed","613b36","ffbe65"],["disabled","19162a","342d49"]]:
			skin.set_stylebox(entry[0],kind,panel(Color(entry[1]),Color(entry[2])))
		var focus := panel(Color.TRANSPARENT,GOLD)
		focus.set_border_width_all(2)
		skin.set_stylebox("focus",kind,focus)
		skin.set_color("font_color",kind,PALE)
		skin.set_color("font_focus_color",kind,GOLD)
		skin.set_color("font_hover_color",kind,GOLD)
		skin.set_color("font_disabled_color",kind,Color("9188ac"))
	skin.set_stylebox("panel","TooltipPanel",panel(INK,Color("70608c")))
	skin.set_color("font_color","TooltipLabel",PALE)
	skin.set_stylebox("panel","PopupMenu",panel(INK,Color("70608c")))
	window.theme = skin

static func accent(button: Button) -> void:
	var st := panel(Color("583033"),Color("ffae51"))
	st.border_width_left = 4
	button.add_theme_stylebox_override("normal",st)
	button.add_theme_color_override("font_color",Color("ffdc94"))

static func enter(control: Control) -> void:
	if DisplayServer.get_name()=="headless":
		return
	control.modulate.a = 0.0
	control.create_tween().tween_property(control,"modulate:a",1.0,0.23)
