extends Node2D

@export var mist: Texture2D = preload("res://assets/shared/vfx/textures/smoke_04.png")
@onready var settings = get_node("/root/Music")
var clock := 0.0

func _process(delta: float) -> void:
	if not get_node("/root/Music").reduced_motion:
		clock += delta
	queue_redraw()

func _draw() -> void:
	for area in get_parent().FOG:
		var local: bool = area.has_point(get_parent().get_node("Hero").global_position)
		if not get_viewport_rect().intersects(get_global_transform_with_canvas()*area):
			continue
		for i in [0,4,7][settings.detail]:
			var u := fposmod(clock*0.067+i*0.297,1.0)
			var at := Vector2(area.position.x+area.size.x*u,area.end.y-47+sin(i+clock)*14)
			draw_texture_rect(mist,Rect2(at-Vector2(83,57),Vector2(166,114)),false,Color(0.73,0.47,1.0,sin(PI*u)*(0.13 if local else 0.34)))
		for i in 28:
			var x: float = area.position.x+20+fposmod(i*47+clock*14,area.size.x-40)
			var y: float = area.end.y-23-(i%4)*14+sin(clock+i)*7
			draw_circle(Vector2(x,y),29+i%4*6,Color(0.69,0.39,1,0.06 if local else 0.135))
		for i in [0,8,16][settings.detail]:
			var t := fposmod(clock*0.32 + i*0.31,1.0)
			var p := Vector2(area.position.x+12+fposmod(i*71,area.size.x-24)+sin(clock+i)*6,area.end.y-10-t*80)
			draw_circle(p,1.8,Color(0.9,0.77,1.0,sin(PI*t)*0.85))
		for edge in [area.position.x,area.end.x]:
			var base := Vector2(edge,area.end.y-4)
			var side := 1 if edge==area.position.x else -1
			draw_polyline(PackedVector2Array([base-Vector2(0,9),base,base+Vector2(side*24,0)]),Color("dbbfff"),2)
