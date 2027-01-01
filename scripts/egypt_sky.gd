extends Node2D

const GOLD := Color("ffcc78")
const TEAL := Color("67fff2")
const INK := Color("1a1532")
const SEAL = preload("res://assets/shared/vfx/textures/magic_03.png")
const SUN = preload("res://assets/shared/vfx/textures/flare_01.png")
@onready var arena = get_parent()

func _ready() -> void:
	arena.get_node("Mist").modulate = Color(1.6,1.7,0.52)
	queue_redraw.call_deferred()

func _draw() -> void:
	draw_rect(Rect2(-900,-900,5200,4000),INK)
	for i in 160:
		var color := Color("251947").lerp(Color("ed8051"),i/80.0) if i<80 else Color("ed8051").lerp(Color("372042"),(i-80)/80.0)
		draw_rect(Rect2(-900,-320+i*10,5200,11),color)
	for j in 140:
		draw_circle(Vector2(j*167%3344,j*73%425),1+j%3,Color("ffe8bc99"))
	var sun := Vector2(1672,339)
	draw_texture_rect(SUN,Rect2(sun-Vector2(520,520),Vector2(1040,1040)),false,GOLD)
	draw_circle(sun,160,GOLD)
	draw_circle(sun+Vector2(6,-10),150,Color("3c2143"))
	draw_texture_rect(SEAL,Rect2(sun-Vector2(134,134),Vector2(268,268)),false,GOLD)
	for j in 12:
		var peak := Vector2(j*312,260+(j*151)%280)
		if absf(peak.x-sun.x)<380:
			peak.y = 535
		for side in [-1,1]:
			draw_colored_polygon(PackedVector2Array([peak,peak+Vector2(0,650),peak+Vector2(side*700,650)]),Color("794055") if side<0 else Color("492949"))
			draw_line(peak,peak+Vector2(side*82,76),GOLD,6)
			for k in range(1,14):
				var y := k*34
				draw_line(peak+Vector2(0,y),peak+Vector2(side*y,y),Color("ffcf811a"),2)
	for i in 16:
		var x := 44+i*218
		draw_rect(Rect2(x,836,76,834),Color("302040"))
		for j in 6:
			draw_rect(Rect2(x-8,850+j*120,92,8),Color("905465"))
		draw_rect(Rect2(x-24,784,124,64),Color("462643"))
		draw_rect(Rect2(x-24,820,124,9),Color("c6724a"))
		for step in 4:
			var v := Vector2(x+38,916+step*120)
			draw_arc(v,22,0,TAU,5,Color("b16b48"),3)
			draw_line(v-Vector2(0,15),v+Vector2(0,15),Color("d88354"),4)
			draw_texture_rect(SUN,Rect2(v-Vector2(82,82),Vector2(164,164)),false,Color("ff8a3744"))
	draw_rect(Rect2(-900,1420,5200,600),Color("122643"))
	for i in 190:
		draw_line(Vector2(i*133%3400,1420+i*47%405),Vector2(i*133%3400+25+i%77,1420+i*47%405),Color("43b7ca47"),3)
	for child in arena.get_children():
		if not child is StaticBody2D or child.get_child_count()==0:
			continue
		var shape = child.get_child(0)
		if not shape is CollisionShape2D or not shape.shape is RectangleShape2D or shape.shape.size.y!=12:
			continue
		var width: float = shape.shape.size.x
		var pos: Vector2 = child.position-Vector2(width/2,6)
		var edge := TEAL if shape.one_way_collision else GOLD
		var depth := 21 if shape.one_way_collision else 68
		draw_rect(Rect2(pos,Vector2(width,depth)),INK)
		draw_rect(Rect2(pos+Vector2(2,9),Vector2(width-4,depth-13)),Color("734151"))
		draw_line(pos,pos+Vector2(width,0),edge,5)
		draw_line(pos+Vector2(0,depth),pos+Vector2(width,depth),Color(edge,0.52),3)
		for i in int(width/32):
			var v := pos+Vector2(16+32*i,depth/2)
			if shape.one_way_collision:
				draw_polyline(PackedVector2Array([v+Vector2(-6,-3),v+Vector2(0,3),v+Vector2(6,-3)]),edge,2)
			else:
				draw_arc(v,12,0,TAU,5,Color("ce8251"),3)
	for x in [180,1672,3164]:
		var point := Vector2(x,1080 if x!=1672 else 905)
		draw_texture_rect(SEAL,Rect2(point-Vector2(85,85),Vector2(170,170)),false,Color(TEAL,0.68))
		draw_texture_rect(SUN,Rect2(point-Vector2(142,142),Vector2(284,284)),false,Color(TEAL,0.35))
