class_name DamageNumber
extends Node2D

const FLASH = preload("res://assets/shared/vfx/textures/flare_01.png")
const RING = preload("res://assets/shared/vfx/textures/circle_03.png")
var detail := 0
var text := ""
var tint := Color("ffdf73")
var life := 0.65
var max_life := 0.65
var origin := Vector2.ZERO
var drift := 0.0

static func pop(parent: Node, pos: Vector2, amount: int, color := Color("ffdf73")) -> void:
	if amount <= 0 or parent == null or DisplayServer.get_name() == "headless":
		return
	var node := DamageNumber.new()
	node.detail = parent.get_node("/root/Music").detail
	node.origin = pos
	node.text = str(amount)
	node.tint = color
	# Distribuição local sem consumir a sequência aleatória da partida.
	var index: int = parent.get_meta("damage_lane",0)
	parent.set_meta("damage_lane",(index+1)%5)
	var offset: Vector2 = [Vector2(0,-34),Vector2(-32,-56),Vector2(32,-56),Vector2(-46,-30),Vector2(46,-30)][index]
	node.position = pos+offset
	node.drift = 0.0 if parent.get_node("/root/Music").reduced_motion else (offset.x*0.65 if index!=0 else 1.0)
	node.z_index = 40
	parent.add_child(node)

func _process(delta: float) -> void:
	life -= delta
	if drift!=0:
		position += Vector2(drift,-18-72*pow(maxf(0,life/max_life),2))*delta
	if life <= 0.0:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var a := clampf(life / max_life, 0.0, 1.0)
	var opacity := minf(1.0,a*2.6)
	var font := preload("res://assets/shared/ui/fonts/Oxanium.ttf")
	if a>0.7 and drift!=0:
		var phase := (1-a)/0.3
		var point := origin-position
		if detail>0:
			var radius := 16+phase*28
			draw_texture_rect(FLASH,Rect2(point-Vector2(42,42),Vector2(84,84)),false,Color(tint,0.72*(1-phase)))
			if detail==2:
				draw_texture_rect(RING,Rect2(point-Vector2.ONE*radius,Vector2.ONE*radius*2),false,Color(tint,0.57*(1-phase)))
		for i in [0,3,6][detail]:
			var ray := Vector2.from_angle(TAU*i/6+drift*0.05)
			var edge := point+ray*(8+phase*22)
			draw_line(edge,edge+ray*(1-phase)*10,Color(tint,1-phase),2.2,true)
	var pop := 1.0 if drift==0 else 1.0+0.26*sin(PI*clampf((1-a)*3.5,0,1))
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*pop)
	draw_string_outline(font, Vector2(-30, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 60, 18, 4, Color(0.08, 0.06, 0.14, opacity))
	draw_string(font, Vector2(-30, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 60, 18, Color(tint.lightened(0.2),opacity))
