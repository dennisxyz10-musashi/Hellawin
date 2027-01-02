extends Sprite2D

const WIND = preload("res://scripts/wind_funnel.gdshader")
const SLASH = preload("res://addons/reeboo_fx2d/shaders/fx2d_slash.gdshader")
const FIRE = preload("res://addons/reeboo_fx2d/shaders/fx2d_blob.gdshader")
const VORTEX = preload("res://addons/reeboo_fx2d/shaders/fx2d_swirl.gdshader")
const FLASH = preload("res://addons/reeboo_fx2d/shaders/fx2d_flash.gdshader")
var ink := ShaderMaterial.new()

func _init() -> void:
	texture = preload("res://addons/reeboo_fx2d/textures/quad.png")
	material = ink
	hide()

func paint(fx: Shader, at: Vector2, size: Vector2, angle: float, age: float, mid: Color, edge: Color) -> void:
	if ink.shader != fx:
		ink.shader = fx
		ink.set_shader_parameter("noise_tex", preload("res://addons/reeboo_fx2d/textures/noise.png"))
		ink.set_shader_parameter("life", 1.0)
		ink.set_shader_parameter("looping", fx == VORTEX)
		if fx == SLASH:
			ink.set_shader_parameter("arc_start", -1.16)
			ink.set_shader_parameter("arc_end", 1.16)
	ink.set_shader_parameter("color_mid", mid)
	ink.set_shader_parameter("color_edge", edge)
	ink.set_shader_parameter("fx_time", age)
	position = at
	scale = size / texture.get_size()
	rotation = angle
	show()
