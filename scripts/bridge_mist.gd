extends Node2D

var clock := 0.0

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _draw() -> void:
	for area in get_parent().FOG:
		var local: bool = area.has_point(get_parent().get_node("Hero").global_position)
		for i in 28:
			var x: float = area.position.x+20+fposmod(i*47+clock*14,area.size.x-40)
			var y: float = area.end.y-23-(i%4)*14+sin(clock+i)*7
			draw_circle(Vector2(x,y),29+i%4*6,Color(0.69,0.39,1,0.06 if local else 0.135))
		draw_line(Vector2(area.position.x,area.end.y-4),area.end-Vector2(0,4),Color("dbbfff"),3)
