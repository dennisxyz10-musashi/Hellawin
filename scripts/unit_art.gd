extends RefCounted

const Ink = preload("res://scripts/battle_ink.gd")
const FX = preload("res://data/fx_palette.tres")
const ATLAS = preload("res://assets/art/graveyard_units.png")

static func body(c, frame: int, width: float, height: float, bob: float, color: Color, time: float) -> void:
	var source: Rect2 = c.FRAMES[frame]
	var box := Rect2(-width/2,-height+bob,width,height)
	if frame==7 and not c.music.reduced_motion and c.music.detail>0:
		# O peito permanece estável enquanto as extremidades das asas batem.
		var stroke := sin(time*11)*9
		for i in 16:
			var u := i/16.0
			var wing := pow(absf(2*u-1),2)
			var piece := Rect2(box.position+Vector2(width*u,stroke*wing),Vector2(width/16+0.35,height))
			c.draw_texture_rect_region(ATLAS,piece,Rect2(source.position+Vector2(source.size.x*u,0),Vector2(source.size.x/16,source.size.y)),color)
	else:
		c.draw_texture_rect_region(ATLAS,box,source,color)

static func attack(c, frame: int, point: Vector2, fade: float) -> void:
	var ink: Color = c.tint
	var detail: int = c.music.detail
	var gentle: bool = c.music.reduced_motion
	var t := 1.0-fade
	var side := 1.0 if c.team==0 else -1.0
	var start := Vector2(side*14,-6)
	if c.kind==c.Kind.TOWER:
		start = Vector2(side*53,-69)
	elif c.kind==c.Kind.CORE:
		start = Vector2(side*83,-5)
	elif c.kind==c.Kind.NEUTRAL:
		start = Vector2(signf(point.x)*25,-10 if frame!=7 else -3)
	if c.world.egyptian and c.is_structure():
		start = Vector2(0,c.size.y/2-(228 if c.kind==c.Kind.CORE else c.size.y)*0.7)
	if c.world.egyptian and c.kind==c.Kind.TOWER:
		start.x += side*42
	var aim := start.direction_to(point)
	var angle := aim.angle()
	var radius := 19.0
	if gentle:
		Ink.ray(c,start,point,ink,fade,2)
		c.draw_circle(point,4,Color(ink,fade))
		return
	match c.kind:
		c.Kind.ZOMBIE:
			Ink.slash(c,start,angle,clampf(start.distance_to(point),17,47),t,ink)
		c.Kind.SKELETON:
			# O dano é imediato. A cauda se retrai após o contato.
			Ink.ray(c,start.lerp(point,t*t),point,ink,fade,3)
			if detail>0:
				FX.stamp(c,Ink.TRACE,start,15,Color(ink,fade),angle)
		c.Kind.NEUTRAL:
			radius = 30
			match frame:
				6:
					ink = Color("ff953b")
					Ink.ray(c,start,point,ink,fade,6)
					if detail>0:
						for i in 5:
							var u := (i+t)/5.0
							FX.stamp(c,Ink.FIRE,start.lerp(point,u),12+u*17,Color(ink,fade),angle+u*2)
				7:
					ink = Color("ec91ff")
					for i in 3:
						var u := (i+t)/3.0
						c.draw_arc(start.lerp(point,u),5+u*13,angle-1,angle+1,14,Color(ink,fade),2,true)
				_:
					ink = Color("9eff54")
					for i in [-1,1]:
						var joint: Vector2 = start.lerp(point,0.48)+aim.orthogonal()*i*(9+t*10)
						c.draw_polyline(PackedVector2Array([start,joint,point]),Color(ink,fade),2.5,true)
					if detail>0:
						FX.stamp(c,Ink.SMOKE,point,20+25*t,Color(ink,fade),-t)
		c.Kind.TOWER:
			radius = 36
			Ink.ray(c,start,point,ink,fade,6*fade+1)
			if detail>0:
				FX.stamp(c,FX.flash,start,49,Color(ink,fade))
				# O acerto é instantâneo. As faíscas saem do ponto de contato.
				for i in 3:
					var pos := start.lerp(point,(i+t)/3.0)
					c.draw_set_transform(pos,angle,Vector2(0.38,1))
					c.draw_arc(Vector2.ZERO,8+i*2,0,TAU,16,Color(ink,fade),2,true)
				c.draw_set_transform(point,angle)
				for side_y in [-1,1]:
					var edge := PackedVector2Array()
					for j in 9:
						var u := j/8.0
						var along := -u*start.distance_to(point)
						var span: float = side_y*sin(PI*u)*(3+10*t)*sin(u*TAU+t*PI)
						edge.append(Vector2(along,span))
					c.draw_polyline(edge,Color(ink,0.72*fade),1.5,true)
				if detail==2:
					for i in 5:
						var axis := Vector2.from_angle(PI+(i-2)*0.48)
						var tip := axis*(9+t*(26+7*(i%2)))+Vector2.DOWN*18*t*t
						c.draw_line(tip-axis*9*fade,tip,Color("fff2c9",fade),2,true)
				c.draw_set_transform(Vector2.ZERO)
			if c.world.rules.tower_splash_radius>0 and c.world.rules.tower_splash_ratio>0:
				c.draw_arc(point,c.world.rules.tower_splash_radius,0,TAU,32,Color(ink,fade*0.68),2,true)
		c.Kind.CORE:
			radius = 47
			Ink.slash(c,start,angle,clampf(start.distance_to(point),26,86),t,ink)
			Ink.ray(c,start.lerp(point,t),point,ink,fade,5)
			if detail>0:
				FX.stamp(c,Ink.SIGIL,point,44,Color(ink,fade),t)
				for i in 3:
					var a := angle+PI*0.5+i*TAU/3+t*0.6
					var orbit := 15.0+t*30
					c.draw_arc(point,orbit,a,a+1.05,10,Color(ink,fade),3,true)
					var spark := point+Vector2.from_angle(a+1.05)*orbit
					c.draw_circle(spark,2.4,Color(Color.WHITE,fade))
	Ink.burst(c,point,ink,radius,t,detail)

static func slam(c, center: Vector2, r: float, t: float) -> void:
	var ink := Color("ffae44")
	if c.music.reduced_motion:
		c.draw_arc(center,r,0,TAU,48,Color(ink,1-t),3,true)
		return
	var front := r*(1-pow(1-t,3))
	c.draw_arc(center,front,0,TAU,52,Color(ink,1-t),6,true)
	for i in 9:
		var dir := Vector2.from_angle(i*TAU/9)
		var edge := dir*front
		var crack := PackedVector2Array([center+edge*0.16,center+edge*0.5+dir.orthogonal()*6,center+edge*0.72-dir.orthogonal()*3,center+edge])
		c.draw_polyline(crack,Color("33152a",1-t),5,true)
		c.draw_polyline(crack,Color(ink,1-t),2,true)
		if c.music.detail==2:
			FX.stamp(c,Ink.SMOKE,center+edge,22,Color(ink,0.7*(1-t)),i)
			var arc := 4*t*(1-t)*(18+8*(i%3))
			var shard := center+edge*0.78+Vector2.UP*arc
			var face := Vector2.from_angle(i+t*4)*(4+i%3)
			var wing := face.orthogonal()*0.6
			c.draw_colored_polygon(PackedVector2Array([shard-face,shard+wing,shard+face,shard-wing]),Color("3d213a",1-t))
			c.draw_line(shard-face,shard+wing,Color("ffdf93",1-t),1.5,true)
	Ink.burst(c,center,ink,60,t,c.music.detail)
