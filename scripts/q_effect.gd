extends Node2D

var actor: Node2D
var profile: HeroDefinition
var direction: Vector2
var age := 0.0
var trail := Vector2.ZERO
var trail_complete := false

func start(body: Node2D, hero: HeroDefinition, aim: Vector2) -> void:
	actor = body
	profile = hero
	direction = aim
	global_position = body.global_position
	z_index = 3

func _process(delta: float) -> void:
	age += delta
	if age >= 0.48:
		queue_free()
		return
	if is_instance_valid(actor) and age <= profile.skill_a.duration and not trail_complete:
		trail = to_local(actor.global_position)
		if profile.kit==HeroDefinition.Kit.LYCAN:
			trail = trail.limit_length(profile.skill_a.reach)
			trail_complete = actor.get_node("Combat/Skills").rushing<=0
	queue_redraw()

func _draw() -> void:
	var t := age / 0.48
	preload("res://scripts/cast_art.gd").paint(self,profile.kit,direction,t)
	var tint := Color(profile.color, 1.0 - t)
	if get_node("/root/Music").reduced_motion:
		draw_arc(Vector2.ZERO,30,direction.angle()-0.7,direction.angle()+0.7,20,tint,2,true)
		return
	var ink = preload("res://scripts/battle_ink.gd")
	if get_node("/root/Music").detail>0:
		if profile.kit==HeroDefinition.Kit.FRANK:
			ink.FX.stamp(self,ink.RING,Vector2.ZERO,profile.skill_a.reach,tint,t)
		elif profile.kit==HeroDefinition.Kit.LYCAN and trail.length()>4:
			ink.FX.stamp(self,ink.FX.flash,trail,24,tint)
		elif profile.kit in [HeroDefinition.Kit.ANKH,HeroDefinition.Kit.PHANTOM]:
			ink.FX.stamp(self,ink.SIGIL,direction*30,36+t*16,tint,t*PI)
	match profile.kit:
		HeroDefinition.Kit.FRANK:
			var r := profile.skill_a.reach
			draw_circle(Vector2.ZERO, r, Color(tint, tint.a * 0.14))
			draw_arc(Vector2.ZERO, r, 0, TAU, 64, tint, 3)
			var front := r*(1.0-pow(1.0-t,4))
			draw_arc(Vector2.ZERO,front,0,TAU,56,Color("bcffec",tint.a),2,true)
			for i in 9:
				var v := Vector2.from_angle(i*TAU/9)
				var bolt := PackedVector2Array()
				for j in 7:
					var u := j/6.0
					var bend := sin(i*9+j*7+floor(t*8))*sin(u*PI)*r*0.105
					bolt.append(v*lerpf(front*0.16,front,u)+v.orthogonal()*bend)
				draw_polyline(bolt,Color(tint,0.42*tint.a),5,true)
				draw_polyline(bolt,Color("e5fff2",tint.a),1.5,true)
		HeroDefinition.Kit.LYCAN:
			if trail.length()<3:
				return
			for i in [-1,0,1]:
				var edge := PackedVector2Array()
				for j in 12:
					var u := j/11.0
					var spread: float = i*(5+11*sin(u*PI))
					var p := trail*u+direction.orthogonal()*(spread+4*sin(u*TAU))
					edge.append(p)
				draw_polyline(edge,Color(tint,0.46*tint.a),6,true)
				draw_polyline(edge,Color("ffe7cd",tint.a),1.8,true)
		HeroDefinition.Kit.PHANTOM:
			for i in 3:
				var radius := 10.0+fposmod(t+i/3.0,1.0)*31
				draw_arc(direction*18,radius,t*TAU+i*2,t*TAU+i*2+PI,26,tint,2,true)
		HeroDefinition.Kit.ANKH:
			var p := direction*32
			for side in [-1,1]:
				var a: float = direction.angle()+side*(0.2+t*PI)
				draw_arc(p,20+12*t,a,a+2.4,24,tint,3,true)
				draw_circle(p+Vector2.from_angle(a)*(20+12*t),3,Color(Color.WHITE,tint.a))
		_:
			draw_arc(direction * 25, 12 + t * 38, 0, TAU, 32, tint, 4)
