extends RefCounted

const K = HeroDefinition.Kit
var zone := Vector2.ZERO
var zone_start := Vector2.ZERO
var zone_left := 0.0
var tick := 0.0
var wall: StaticBody2D
var dash_left := 0.0
var dash_slot := 0
var heading := Vector2.RIGHT
var struck := {}
var shots := []
var toxins := {}
var venom_tick := 0.0

func clear() -> void:
	if is_instance_valid(wall):
		wall.queue_free()
	wall = null
	shots.clear()
	toxins.clear()
	zone_left = 0
	dash_left = 0

func mobile(target) -> bool:
	return not target.has_method("is_structure") or not target.is_structure()

func slow(s,target,duration: float,amount: float) -> void:
	if not mobile(target):
		return
	var time: float = s._control(duration,target)
	if target.has_method("apply_slow"):
		target.apply_slow(time,amount)
	elif target.is_in_group("duelists"):
		var enemy = target.get_node("Combat/Skills")
		enemy.slow_time = maxf(enemy.slow_time,time)
		enemy.slow_amount = maxf(enemy.slow_amount,amount)

func stacks(target) -> int:
	return toxins.get(target.get_instance_id(),{}).get("count",0)

func basic(s,target) -> void:
	if not mobile(target) or target.hp<=0:
		return
	if s.hero.kit==K.YETI:
		slow(s,target,s.hero.frost_seconds,s.hero.passive_bonus)
	elif s.hero.kit in [K.BOITATA,K.MEDUSA]:
		toxins[target.get_instance_id()] = {"body":weakref(target),"count":mini(3,stacks(target)+1),"left":3.0}

func endpoint(s,aim: Vector2,length: float) -> Vector2:
	var end: Vector2 = s.global_position+aim*length
	var ray := PhysicsRayQueryParameters2D.create(s.global_position,end,1|8|32,[s.actor.get_rid()])
	var hit = s.get_world_2d().direct_space_state.intersect_ray(ray)
	return end if hit.is_empty() else hit.position-aim*2

func cast(s,slot: int,aim: Vector2) -> void:
	var kit: int = s.hero.kit
	var spec: AbilityDefinition = s.slots[slot]
	var side := Vector2.LEFT if aim.x<0 else Vector2.RIGHT
	if slot==2:
		s.ultimate = spec.duration
		s.pulse = spec.interval if kit==K.MEDUSA else 0
		if kit!=K.TAURUS:
			return
	if kit==K.TAURUS and slot==1:
		for t in s._targets(s.global_position,spec.reach):
			if s._deal(t,spec.damage)>0 and mobile(t):
				t.pull(s.global_position,spec.impulse/spec.duration,s._control(spec.duration,t))
	elif kit==K.TAURUS or (kit==K.BOITATA and slot==1):
		struck.clear()
		dash_slot = slot
		dash_left = spec.reach/spec.speed
		heading = side if kit==K.TAURUS else aim
		s.actor.flight = heading*spec.speed
	elif slot==0 and kit in [K.MEDUSA,K.YETI]:
		for i in (3 if kit==K.MEDUSA else 1):
			var dir := aim.rotated((i-1)*0.32) if kit==K.MEDUSA else aim
			shots.append({"pos":s.global_position,"dir":dir,"left":spec.reach})
	else:
		zone_start = s.global_position
		zone = s._rift_point(aim,spec) if kit==K.MEDUSA else endpoint(s,side,spec.reach)
		zone_left = spec.duration
		tick = 0
		if kit==K.YETI:
			wall = StaticBody2D.new()
			var collider := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(16,90)
			collider.shape = shape
			wall.add_child(collider)
			s.actor.get_parent().add_child(wall)
			wall.global_position = zone+Vector2.UP*21
			for t in s._targets(zone,spec.area_radius):
				s._deal(t,spec.damage)

func pulse(s) -> void:
	var spec: AbilityDefinition = s.hero.ultimate
	if s.hero.kit==K.TAURUS:
		return
	for t in s._targets(s.global_position,spec.reach):
		if not mobile(t):
			continue
		if s.hero.kit==K.MEDUSA:
			if t.has_node("Combat") and t.get_node("Combat").aim.dot(t.global_position.direction_to(s.global_position))<=0:
				continue
			if not t.has_node("Combat") and t.has_method("is_structure") and t.velocity.dot(s.global_position-t.global_position)<=0:
				continue
			if s._deal(t,spec.damage,true,spec)>0:
				t.stun = maxf(t.stun,s._control(spec.duration,t))
		elif s._deal(t,spec.damage,true,spec)>0 and s.hero.kit==K.YETI:
			slow(s,t,spec.interval+0.1,spec.bonus)
	if s.hero.kit==K.MEDUSA:
		s.ultimate = 0

func step(s,dt: float) -> void:
	if s.hp<=0:
		clear()
		s.actor.flight = Vector2.ZERO
		return
	var kit: int = s.hero.kit
	if dash_left>0:
		var spec: AbilityDefinition = s.slots[dash_slot]
		dash_left = maxf(0,dash_left-dt)
		if s.actor.is_on_wall() or s.actor.rooted>0 or (dash_slot!=2 and s.actor.get("stun")!=null and s.actor.stun>0):
			dash_left = 0
		if dash_left<=0:
			s.actor.flight = Vector2.ZERO
			s.actor.velocity = Vector2.ZERO
		for t in s._targets(s.global_position,spec.area_radius):
			if not mobile(t) or struck.has(t.get_instance_id()):
				continue
			struck[t.get_instance_id()] = true
			if s._deal(t,spec.damage,true,spec if dash_slot==2 else null)>0 and kit==K.TAURUS:
				var ray := PhysicsRayQueryParameters2D.create(t.global_position,t.global_position+heading*spec.impulse,1|8|32,[t.get_rid()])
				t.pull(t.position+heading*spec.impulse,spec.impulse/0.22,0.22)
				if not s.get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
					t.stun = s._control(spec.duration,t)
	if zone_left>0:
		zone_left = maxf(0,zone_left-dt)
		if kit==K.YETI:
			if zone_left<=0 and is_instance_valid(wall):
				wall.queue_free()
		else:
			tick -= dt
			if tick<=0:
				var spec: AbilityDefinition = s.hero.skill_a if kit==K.BOITATA else s.hero.skill_b
				tick += spec.interval
				var center := zone.lerp(zone_start,0.5) if kit==K.BOITATA else zone
				for t in s._targets(center,spec.area_radius+center.distance_to(zone)):
					if kit==K.BOITATA and Geometry2D.get_closest_point_to_segment(t.global_position,zone_start,zone).distance_to(t.global_position)>spec.area_radius:
						continue
					if s._deal(t,spec.damage)>0:
						if kit==K.MEDUSA:
							slow(s,t,spec.interval+0.1,spec.bonus)
						else:
							basic(s,t)
	for shot in shots.duplicate():
		_projectile(s,shot,dt)
	venom_tick -= dt
	for id in toxins.keys():
		var status: Dictionary = toxins[id]
		var t = status.body.get_ref()
		status.left -= dt
		if not t or t.hp<=0 or status.left<=0:
			toxins.erase(id)
		elif venom_tick<=0:
			s._deal(t,status.count*(3 if kit==K.BOITATA else 2))
	if venom_tick<=0:
		venom_tick = 0.75

func _projectile(s,shot: Dictionary,dt: float) -> void:
	var spec: AbilityDefinition = s.hero.skill_a
	var snow: bool = s.hero.kit==K.YETI
	var fraction: float = 1.0-shot.left/spec.reach
	var radius: float = lerpf(10,spec.area_radius,fraction) if snow else spec.area_radius
	var move := minf(shot.left,dt*spec.speed)
	var nearest := INF
	for t in s._targets(shot.pos,radius if snow else 115):
		var offset: Vector2 = t.global_position-shot.pos
		if offset.length()<=radius:
			_impact(s,t,spec,snow,fraction)
			shots.erase(shot)
			return
		if not snow and s._visible_target(t) and offset.dot(shot.dir)>0 and offset.length()<nearest:
			nearest = offset.length()
			shot.dir = shot.dir.slerp(offset.normalized(),minf(1,dt*9))
	var dest: Vector2 = shot.pos+shot.dir*move
	var ray := PhysicsRayQueryParameters2D.create(shot.pos,dest,1|8|32,[s.actor.get_rid()])
	shot.left -= move
	var hit: Dictionary = s.get_world_2d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty() and hit.collider.is_in_group("training_targets"):
		_impact(s,hit.collider,spec,snow,fraction)
	if shot.left<=0 or not hit.is_empty():
		shots.erase(shot)
		return
	shot.pos = dest

func _impact(s,t,spec: AbilityDefinition,snow: bool,fraction: float) -> void:
	if s._deal(t,roundi(spec.damage*(1+fraction if snow else 1)))>0 and snow:
		slow(s,t,spec.duration,spec.bonus)

func paint(s) -> void:
	var kit: int = s.hero.kit
	var color: Color = s.hero.color
	if zone_left>0:
		var point: Vector2 = s.to_local(zone)
		if kit==K.YETI:
			for i in 5:
				var base := point+Vector2(i*5-10,24)
				var tip := base+Vector2(0,-76-sin(i*2)*13)
				s.draw_line(base,tip,color,6,true)
				s.draw_line(base,tip,Color.WHITE,2,true)
		elif kit==K.BOITATA:
			var start: Vector2 = s.to_local(zone_start)
			s.draw_line(start,point,Color(color,0.24),s.hero.skill_a.area_radius*2)
			for i in 18:
				var foot := start.lerp(point,i/17.0)+Vector2.DOWN*21
				s.draw_line(foot,foot+Vector2.UP*(20+12*sin(i+s.effect_time*7)),color,6,true)
				s.draw_circle(foot,4,Color("75ffdb"))
		else:
			s.draw_circle(point,s.hero.skill_b.area_radius,Color(color,0.24))
			s.draw_arc(point,s.hero.skill_b.area_radius,0,TAU,48,color,2,true)
	for shot in shots:
		var pos: Vector2 = s.to_local(shot.pos)
		var r := 7.0
		if kit==K.YETI:
			r = lerpf(10,s.hero.skill_a.area_radius,1-shot.left/s.hero.skill_a.reach)
		s.draw_line(pos,pos-shot.dir*22,Color(color,0.6),r,true)
		s.draw_circle(pos,r,color)
		s.draw_circle(pos,r*0.65,Color.WHITE)
	if s.ultimate>0 and kit!=K.TAURUS:
		var radius: float = s.hero.ultimate.reach
		s.draw_circle(Vector2.ZERO,radius,Color(color,0.11))
		s.draw_arc(Vector2.ZERO,radius,0,TAU,64,color,2,true)
		if kit==K.MEDUSA:
			s.draw_string(ThemeDB.fallback_font,Vector2(-110,-94),"DESVIE O OLHAR",HORIZONTAL_ALIGNMENT_CENTER,220,16,Color("ffdb66"))
		else:
			for i in 16:
				var dir := Vector2.from_angle(i*TAU/16+s.effect_time)
				s.draw_circle(dir*radius*(0.45+0.5*absf(sin(i))),3,color)
