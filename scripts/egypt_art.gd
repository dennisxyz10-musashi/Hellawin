extends RefCounted

const GOLD := Color("ffc668")
const INK := Color("1a1731")
const BRONZE := Color("985534")
const LIGHT = preload("res://assets/shared/vfx/textures/flare_01.png")

static func unit(c, width: float, h: float, bob: float, color: Color) -> void:
	var p := Vector2(0,-h*0.5+bob)
	if c.kind==c.Kind.TOWER or c.kind==c.Kind.CORE:
		var boss: bool = c.kind==c.Kind.CORE
		var r := width*(0.27 if boss else 0.23)
		for sign_x in [-1,1]:
			var edge: float = r*sign_x
			c.draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(edge,0),Vector2(edge*0.64,-h*0.83),Vector2(0,-h)]),BRONZE if sign_x==1 else Color("d7944b"))
			c.draw_line(Vector2(edge*0.75,-16),Vector2(edge*0.43,-h*0.75),INK,6)
			c.draw_line(Vector2(edge*0.75,-16),Vector2(edge*0.43,-h*0.75),color,2)
			if boss:
				c.draw_colored_polygon(PackedVector2Array([Vector2(edge*1.34,-44),Vector2(edge,-h*0.85),Vector2.ZERO]),INK)
				for j in 6:
					c.draw_line(Vector2(edge*0.63,-68-j*16),Vector2(edge*1.1,-72-j*16),GOLD,5)
				c.draw_circle(Vector2(edge,-14),15,GOLD)
		for i in 3:
			c.draw_rect(Rect2(-r-12+i*4,-10-i*10,2*r+24-i*8,10),GOLD if i==1 else INK)
		p.y = -h*0.7
		c.draw_circle(p,r*0.83,GOLD)
		c.draw_circle(p,r*0.73,INK)
		for side in [-1,1]:
			c.draw_line(p+Vector2(side*3,2),p+Vector2(side*r*0.54,-6),color,6,true)
		c.draw_texture_rect(LIGHT,Rect2(p-Vector2(50,50),Vector2(100,100)),false,Color(color,0.65))
		c.draw_circle(Vector2(0,-h*0.92),9,color)
		if boss:
			for side in [-1,1]:
				var ear := Vector2(side*r*0.72,p.y-24)
				c.draw_colored_polygon(PackedVector2Array([ear+Vector2(-14,6),ear+Vector2(side*10,-36),ear+Vector2(14,6)]),GOLD)
				c.draw_line(ear,ear+Vector2(side*8,-24),INK,5)
				c.draw_line(p+Vector2(side*34,9),p+Vector2(side*12,32),BRONZE,5)
			for i in 3:
				c.draw_arc(p+Vector2(0,8),47+i*8,0.62,2.52,18,GOLD if i!=1 else color,4,true)
			c.draw_colored_polygon(PackedVector2Array([p+Vector2(-8,12),p+Vector2(8,12),p+Vector2(0,20)]),GOLD)
			c.draw_line(p+Vector2(0,-43),p+Vector2(0,-14),GOLD,6)
			c.draw_circle(p+Vector2(0,-24),6,color)
	elif c.kind==c.Kind.ZOMBIE:
		for leg in [-1,1]:
			c.draw_line(p,Vector2(leg*8,bob),INK,7)
		c.draw_rect(Rect2(p-Vector2(11,6),Vector2(22,21)),BRONZE)
		for i in 4:
			c.draw_line(p+Vector2(-12,i*5-5),p+Vector2(12,i*5-1),Color("ffe6aa"),4)
		p.y -= 12
		c.draw_circle(p,14,Color("ffdf9a"))
		c.draw_rect(Rect2(p-Vector2(11,3),Vector2(24,9)),INK)
		c.draw_line(p+Vector2(1,1),p+Vector2(10,1),color,4)
	else:
		var radius := width*0.34
		for side in [-1,1]:
			for i in 3:
				var offset := Vector2(side*radius,(i-1)*radius*0.59)
				c.draw_line(p,p+offset*1.36,GOLD,4)
				c.draw_line(p+offset*1.36,p+offset*1.36+Vector2(3,8),INK,3)
		c.draw_circle(p,radius,INK)
		c.draw_arc(p,radius*0.79,0,TAU,20,color,4)
		c.draw_line(p+Vector2.UP*radius,p+Vector2.DOWN*radius,GOLD,3)
		c.draw_circle(p+Vector2.RIGHT*radius*0.76,radius*0.4,color)
