class_name DamageNumber
extends Node2D

var text := ""
var tint := Color("ffdf73")
var life := 0.65
var max_life := 0.65
var drift := 0.0

static func pop(parent: Node, pos: Vector2, amount: int, color := Color("ffdf73")) -> void:
	if amount <= 0 or parent == null or DisplayServer.get_name() == "headless":
		return
	var node := DamageNumber.new()
	node.text = str(amount)
	node.tint = color
	node.global_position = pos + Vector2(randf_range(-14.0, 14.0), -26.0)
	node.drift = 0 if parent.get_node("/root/Music").reduced_motion else randf_range(-35,35)
	node.z_index = 40
	parent.add_child(node)

func _process(delta: float) -> void:
	life -= delta
	position += Vector2(drift,-18-72*pow(maxf(0,life/max_life),2))*delta
	if life <= 0.0:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var a := clampf(life / max_life, 0.0, 1.0)
	var font := ThemeDB.fallback_font
	var pop := 1.0 if drift==0 else 1.0+0.26*sin(PI*clampf((1-a)*3.5,0,1))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*pop)
	draw_string_outline(font, Vector2(-30, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 60, 18, 4, Color(0.08, 0.06, 0.14, a))
	draw_string(font, Vector2(-30, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 60, 18, Color(tint.r, tint.g, tint.b, a))
