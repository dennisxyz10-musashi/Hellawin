extends Node2D

enum Mode { BASIC, BARRAGE, MINE, HAVOC }
var source
var generation: int
var mode: Mode
var origin: Vector2
var travel: Vector2
var seconds := 0.0
var height := 0.0
var age := 0.0
var radius := 0.0
var damage := 0
var hit: Callable
var burst := false
var mask := 1|4|8|32

func launch(skills, type: Mode, offset: Vector2) -> void:
	set_meta("caster",skills.global_position)
	source = skills
	generation = source.generation
	mode = type
	origin = source.global_position
	global_position = origin
	travel = offset
	z_index = 6
	var hero: HeroDefinition = source.hero
	if source.actor.is_in_group("duelists"):
		mask = 1 | (64 if source.actor.collision_layer==4 else 4)
		if source.actor.is_in_group("map_fighters"):
			mask |= 128 | 8 | 32
	if mode==Mode.BASIC:
		hit = source.basic_impact()
		radius = hero.bomb_radius
		seconds = travel.length()/hero.projectile_speed
	else:
		var spec: AbilityDefinition = source.slots[mode-1]
		damage = spec.damage
		radius = spec.area_radius
		seconds = spec.duration if mode==Mode.MINE else travel.length()/spec.speed
	if mode in [Mode.BASIC,Mode.BARRAGE]:
		height = travel.length()*0.22
	seconds = maxf(0.05,seconds)

func _physics_process(delta: float) -> void:
	age += delta
	if not is_instance_valid(source) or source.generation!=generation or source.hp<=0:
		queue_free()
		return
	queue_redraw()
	if burst:
		if age>0.19:
			queue_free()
		return
	if mode==Mode.MINE:
		if age>seconds:
			queue_free()
		elif age>0.15 and not source._targets(global_position,radius*0.7).is_empty():
			explode()
		return
	var t := minf(1,age/seconds)
	var next := origin + travel*t + Vector2.UP*(4*height*t*(1-t))
	var ray := PhysicsRayQueryParameters2D.create(global_position,next,mask,[source.actor.get_rid()])
	ray.hit_from_inside = true
	var contact := get_world_2d().direct_space_state.intersect_ray(ray)
	if contact.is_empty():
		global_position = next
		if t>=1:
			explode()
	else:
		global_position = contact.position + contact.normal*2
		explode(contact.collider)

func explode(direct = null) -> void:
	burst = true
	age = 0
	var victims: Array = source._targets(global_position,radius)
	if direct and direct.is_in_group("training_targets") and direct.hp>0 and not victims.has(direct):
		victims.append(direct)
	for target in victims:
		if mode==Mode.BASIC:
			if target==direct or origin.distance_to(target.position)<=source.hero.reach:
				hit.call(target)
		else:
			source._deal(target,damage,true,source.hero.ultimate if mode==Mode.HAVOC else null)

func _draw() -> void:
	var ink = preload("res://scripts/battle_ink.gd")
	var settings = get_node("/root/Music")
	if burst:
		var t := minf(1,age/0.19)
		if settings.detail>0 and not settings.reduced_motion:
			ink.FX.stamp(self,ink.FIRE,Vector2.ZERO,radius*(0.65+t*0.45),Color(1,0.52,0.1,1-t),t)
			ink.burst(self,Vector2.ZERO,Color("ffbe43"),radius*0.72,t,settings.detail)
		draw_circle(Vector2.ZERO,radius*t,Color(1,0.36,0.03,0.35*(1-t)))
		draw_arc(Vector2.ZERO,radius*t,0,TAU,28,Color(1,0.85,0.2,1-t),4)
		return
	if mode==Mode.MINE:
		var trigger := radius*0.7
		var armed := age>0.15
		var tint := Color("ff8960") if armed else Color("8ce6eb")
		draw_circle(Vector2.ZERO,trigger,Color(tint,0.09))
		draw_arc(Vector2.ZERO,trigger,0,TAU,40,Color(tint,0.62),1.5,true)
		var left := clampf(1-age/maxf(0.05,seconds),0,1)
		if seconds>0 and left>0:
			draw_arc(Vector2.ZERO,trigger,-PI/2,-PI/2+TAU*left,40,tint,2.5,true)
		if armed:
			for i in 4:
				var axis := Vector2.from_angle(PI/4+i*PI/2)
				draw_line(axis*(trigger-4),axis*(trigger+3),Color("ffdb94"),2,true)
	elif settings.detail>0 and not settings.reduced_motion and seconds>0 and not travel.is_zero_approx():
		# Reconstituir só o trecho já percorrido da parábola, sem antecipar colisões.
		var last := Vector2.ZERO
		for i in range(1,7):
			var u := clampf((age-i*0.012)/seconds,0,1)
			var p := to_local(origin+travel*u+Vector2.UP*(4*height*u*(1-u)))
			ink.ray(self,last,p,Color("ff9434"),(7-i)/8.0,7-i)
			last = p
			if u<=0:
				break
	if settings.detail>0:
		var size := 14.0 if mode==Mode.MINE else 16.0
		ink.FX.stamp(self,ink.FX.flash,Vector2.ZERO,size*1.65,Color("ff873a"))
		draw_texture_rect_region(preload("res://assets/art/graveyard_units.png"),Rect2(-size,-size,size*2,size*2),Rect2(870,870,320,328))
		return
	draw_circle(Vector2.ZERO,11,Color("33122a"))
	draw_circle(Vector2.ZERO,9,Color("ff7419"))
	draw_line(Vector2(0,-8),Vector2(3,-14),Color("85ffc9"),3)
	for side in [-1,1]:
		draw_line(Vector2(6*side,-4),Vector2(2*side,0),Color("351431"),3)
	draw_arc(Vector2.ZERO,5,0.3,2.84,8,Color("ffed77"),2)
