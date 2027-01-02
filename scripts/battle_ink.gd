extends RefCounted

# Desenhos transitórios no CanvasItem do ataque, sem emissores ou timers por golpe.
const FX = preload("res://data/fx_palette.tres")
const FLAME = preload("res://assets/shared/vfx/textures/flame_01.png")
const FIRE = preload("res://assets/shared/vfx/textures/fire_02.png")
const STAR = preload("res://assets/shared/vfx/textures/star_04.png")
const SMOKE = preload("res://assets/shared/vfx/textures/smoke_04.png")
const SIGIL = preload("res://assets/shared/vfx/textures/magic_03.png")
const TRACE = preload("res://assets/shared/vfx/textures/trace_01.png")
const RING = preload("res://assets/shared/vfx/textures/circle_03.png")
const K = HeroDefinition.Kit

static func burst(c: Node2D, point: Vector2, color: Color, radius: float, t: float, detail: int) -> void:
	var fade := 1.0-t
	if detail>0:
		FX.stamp(c,FX.flash,point,radius*(1.2-t),Color(color,fade))
		FX.stamp(c,FX.spark,point,radius*(0.55+t),Color(color.lightened(0.28),fade),t*0.6)
	if detail==2:
		for i in 6:
			var axis := Vector2.from_angle(i*2.4)
			var tip := point+axis*radius*(0.25+t)*(0.55+0.2*(i%3))
			c.draw_line(tip-axis*radius*0.25*fade,tip,Color(color.lightened(0.4),fade),2,true)
	c.draw_circle(point,maxf(0.5,radius*0.15*fade),Color(Color.WHITE,fade))

static func slash(c: Node2D, origin: Vector2, angle: float, r: float, t: float, ink: Color) -> void:
	# A lâmina afina nas duas pontas e percorre o arco em vez de só desaparecer.
	var edge := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 17:
		var u := i/16.0
		var axis := Vector2.from_angle(angle-1.45+t*1.2+u*1.7)
		edge.append(origin+axis*r)
		inner.append(origin+axis*(r-sin(PI*u)*minf(r*0.35,12.0)))
	inner.reverse()
	c.draw_polyline(edge,Color(ink,0.28*(1-t)),7,true)
	c.draw_colored_polygon(edge+inner.slice(1,16),Color(ink,0.95*(1-t)))
	c.draw_polyline(edge,Color(Color.WHITE,0.94*(1-t)),1.6,true)

static func ray(c: Node2D, start: Vector2, end: Vector2, color: Color, fade: float, width: float) -> void:
	c.draw_line(start,end,Color(color,fade*0.22),width*2.6,true)
	c.draw_line(start,end,Color(color,fade*0.9),width,true)
	c.draw_line(start,end,Color(Color.WHITE,fade),width*0.35,true)

static func projectile(c: Node2D, direction: Vector2, kit: int, color: Color, time: float, detail: int) -> void:
	var axis := direction.orthogonal()
	var tail := -direction*36
	if detail > 0 and kit in [K.BANSHEE,K.PHANTOM,K.ANKH]:
		_spirit_bolt(c,direction,kit,color,time,detail)
		return
	var warm := kit in [K.BOITATA,K.CERBERUS]
	if detail>0:
		FX.stamp(c,FLAME if warm else TRACE,tail*0.45,23,Color(color,0.85),direction.angle()-PI/2)
		FX.stamp(c,FX.flash,Vector2.ZERO,20,color)
	if detail==2:
		for sign_y in [-1,1]:
			var arc := PackedVector2Array()
			for i in 8:
				arc.append(-direction*i*5+axis*sign_y*sin(i*0.6-time*18)*i*0.9)
			c.draw_polyline(arc,Color(color,0.65),1.4,true)
	c.draw_colored_polygon(PackedVector2Array([tail,axis*5,direction*5,-axis*5]),color)
	c.draw_line(tail*0.45,direction*3,Color.WHITE,2.4,true)

static func _spirit_bolt(c: Node2D, direction: Vector2, kit: int, color: Color, time: float, detail: int) -> void:
	c.draw_set_transform(Vector2.ZERO,direction.angle())
	FX.stamp(c,FX.flash,Vector2.ZERO,21,Color(color,0.76))
	match kit:
		K.BANSHEE:
			for i in 4:
				var phase := fposmod(time*3+i*0.25,1.0)
				var center := Vector2(-10-52*phase,0)
				var r := 12.0+phase*10
				c.draw_arc(center,r,-1.02,1.02,16,Color(color,0.45*(1-phase)),6,true)
				c.draw_arc(center,r,-1.02,1.02,16,Color("b6fff9",1-phase),2,true)
			c.draw_line(Vector2(-14,0),Vector2(3,0),Color.WHITE,2,true)
		K.PHANTOM:
			for strand in [-1,1]:
				var path := PackedVector2Array()
				for j in 12:
					var u := j/11.0
					path.append(Vector2(-u*42,strand*(4+u*3)+sin(time*22-u*6)*8*u))
				c.draw_polyline(path,Color(color,0.45),4,true)
				c.draw_polyline(path,Color("caffe9"),1.2,true)
			c.draw_circle(Vector2.ZERO,8,Color("191335"))
			c.draw_arc(Vector2.ZERO,8,0,TAU,20,color,2,true)
			for side in [-1,1]:
				c.draw_line(Vector2(1,side*2),Vector2(4,side*5),Color("caffe9"),2,true)
		K.ANKH:
			ray(c,Vector2(-32,0),Vector2.ZERO,Color("ffbb49"),0.8,3)
			c.draw_circle(Vector2.ZERO,9,Color("201643"))
			c.draw_arc(Vector2.ZERO,9,0,TAU,24,Color("ffce70"),2,true)
			c.draw_arc(Vector2(3,0),3,0,TAU,12,Color("fff8b2"),1.5,true)
			c.draw_line(Vector2(-1,-4),Vector2(-1,4),Color.WHITE,1.5,true)
			c.draw_line(Vector2.ZERO,Vector2(-6,0),Color.WHITE,1.5,true)
			if detail == 2:
				for i in 8:
					var v := Vector2.from_angle(i*TAU/8+time*4)
					c.draw_line(v*11,v*(16 if i%2==0 else 13),Color("ffc957"),1.6,true)
	c.draw_set_transform(Vector2.ZERO)

static func jaws(c: Node2D, point: Vector2, angle: float, t: float, color: Color) -> void:
	var gap := 18.0*pow(1.0-minf(1,t*1.65),2)
	c.draw_set_transform(point,angle)
	for side in [-1,1]:
		for i in 3:
			var base := Vector2((i-1)*13,side*(gap+14))
			var tip := base+Vector2(5,-side*(19 if i==1 else 14))
			var left := base-Vector2(6,0)
			c.draw_colored_polygon(PackedVector2Array([left,base+Vector2(6,0),tip]),Color(color,1-t*t))
			c.draw_colored_polygon(PackedVector2Array([left,base,tip]),Color(Color.WHITE,1-t*t))
	c.draw_set_transform(Vector2.ZERO)

static func field(c: Node2D, point: Vector2, r: float, kit: int, color: Color, clock: float, detail: int) -> void:
	if r<=0 or detail<=0:
		return
	var texture := SIGIL
	match kit:
		K.YETI: texture = STAR
		K.BOITATA,K.JACK: texture = FLAME
		K.BANSHEE,K.PHANTOM: texture = SMOKE
		K.SACI: texture = FX.vortex
	FX.stamp(c,RING,point,r,Color(color,0.45),clock*0.25)
	if detail<2:
		return
	for i in 8:
		var a := i*TAU/8+clock*0.5
		var dir := Vector2.from_angle(a)
		var p := point+dir*r*(0.82+0.07*sin(i*4+clock*3))
		var tilt := a+PI/2 if texture==FLAME else -a
		FX.stamp(c,texture,p,clampf(r*0.14,6,21),Color(color.lightened(0.3),0.87),tilt)
		c.draw_arc(point,r-4,a-0.11,a+0.11,6,Color(color.lightened(0.28),0.75),2,true)
