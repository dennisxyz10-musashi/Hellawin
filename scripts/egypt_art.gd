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
		if not boss:
			# Cabeça de Anúbis voltada para a rota, com canhão retrátil.
			var facing := 1.0 if c.team==0 else -1.0
			var kick := 0.0 if c.music.reduced_motion else sin(PI*clampf(c.flash/0.2,0,1))
			var nose := p+Vector2(facing*(42-kick*7),0)
			for i in 2:
				var root := p+Vector2(facing*(-19+i*21),-15)
				var tip := root+Vector2(-facing*(12-i*5),-32)
				c.draw_colored_polygon(PackedVector2Array([root+Vector2(-10,0),tip,root+Vector2(10,0)]),GOLD)
				c.draw_line(root,tip.lerp(root,0.32),INK,6,true)
			c.draw_line(p,nose,INK,21,true)
			c.draw_line(p,nose,GOLD,15,true)
			c.draw_line(p,nose,INK,10,true)
			c.draw_line(p,nose,color,3,true)
			c.draw_circle(nose,9,INK)
			c.draw_arc(nose,8,0,TAU,20,GOLD,2,true)
			c.draw_circle(nose,4+kick*3,color)
			c.draw_line(p+Vector2(-facing*11,-16),p+Vector2(facing*10,-9),color,4,true)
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
		var swing := 0.0 if c.music.reduced_motion else sin(clampf(c.flash / 0.22, 0.0, 1.0) * PI)
		for leg in [-1,1]:
			c.draw_line(p + Vector2(leg*3, 8), Vector2(leg*9, bob), INK, 8)
			c.draw_line(p + Vector2(leg*3, 8), Vector2(leg*9, bob), Color("d9be88"), 4)
		c.draw_rect(Rect2(p-Vector2(12,7),Vector2(24,22)),INK)
		c.draw_rect(Rect2(p-Vector2(10,5),Vector2(20,18)),BRONZE)
		for i in 4:
			c.draw_line(p+Vector2(-11,i*5-4),p+Vector2(11,i*5-1),Color("ffe6aa"),3.5)
		# Braço estendido com golpe de faixa durante o ataque
		var arm_end := p + Vector2(18 + swing * 12, -2 - swing * 6)
		c.draw_line(p + Vector2(6, -1), arm_end, INK, 8)
		c.draw_line(p + Vector2(6, -1), arm_end, Color("ffe6aa"), 4)
		c.draw_circle(arm_end, 4.0, color)
		p.y -= 13
		c.draw_circle(p,14.5,INK)
		c.draw_circle(p,12.5,Color("ffdf9a"))
		c.draw_rect(Rect2(p-Vector2(11,3),Vector2(22,7)),INK)
		c.draw_line(p+Vector2(1,0),p+Vector2(10,0),color,4)
		c.draw_line(p+Vector2(-12,-7),p+Vector2(12,-7),GOLD,3)
	else:
		var radius := width*0.35
		var pulse := 0.0 if c.music.reduced_motion else sin(clampf(c.flash / 0.22, 0.0, 1.0) * PI)
		var camp: int = c.world.JUNGLE.find(c.home) if c.kind==c.Kind.NEUTRAL else -1
		var beat: float = 0.0 if c.music.reduced_motion else c.world.elapsed*5+c.home.x
		if camp>=0:
			color = [Color("ff9646"),Color("8ff9ff"),Color("beff65")][camp].lerp(Color.WHITE,pulse*0.4)
			if camp==1:
				p.y += 3*sin(beat)
				for side in [-1,1]:
					for i in 4:
						var feather := Vector2(side*(42-i*5),-17+i*7+sin(beat*2)*4-pulse*9)
						c.draw_line(p,p+feather,INK,9,true)
						c.draw_line(p,p+feather,GOLD,5,true)
						c.draw_line(p+feather*0.72,p+feather,color,3,true)
		for side in [-1,1]:
			for i in 3:
				var offset := Vector2(side*radius,(i-1)*radius*0.56+sin(beat+i*PI+side)*2)
				c.draw_line(p,p+offset*1.38,INK,6)
				c.draw_line(p,p+offset*1.38,GOLD,3)
		# Asas abrem durante o ataque
		if pulse > 0.05:
			for s in [-1, 1]:
				c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-radius*0.9, s*radius*(0.9+pulse*0.6)), p + Vector2(radius*0.4, s*radius*0.6)]), Color(color, 0.45 * pulse))
		c.draw_circle(p,radius+2.0,INK)
		c.draw_circle(p,radius,Color("262044"))
		c.draw_arc(p,radius*0.80,0,TAU,20,GOLD,3.5)
		c.draw_arc(p,radius*0.56,0,TAU,18,color,3.0)
		c.draw_line(p+Vector2.UP*radius,p+Vector2.DOWN*radius,GOLD,2.5)
		if camp==0:
			for i in 8:
				var axis := Vector2.from_angle(i*PI/4)
				c.draw_line(p+axis*(radius-3),p+axis*(radius+6+6*pulse),color,3,true)
		elif camp==1:
			c.draw_arc(p,radius*0.39,0,TAU,4,color,3,true)
			c.draw_circle(p,4,GOLD)
		elif camp==2:
			for side in [-1,1]:
				var base := p+Vector2(radius*0.55,side*13)
				var tip := p+Vector2(radius+15,side*(10-pulse*7))
				c.draw_polyline(PackedVector2Array([base,base+Vector2(19,side*7),tip]),GOLD,4,true)
				c.draw_circle(tip,3,color)
		c.draw_circle(p+Vector2.RIGHT*(radius*0.72 + pulse*4.0),radius*0.36,color)
		c.draw_texture_rect(LIGHT,Rect2(p+Vector2.RIGHT*radius*0.6-Vector2(14,14),Vector2(28,28)),false,Color(color,0.55+pulse*0.4))
