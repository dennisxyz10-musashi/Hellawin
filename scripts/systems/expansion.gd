extends RefCounted

const Kit = HeroDefinition.Kit
var myths := preload("res://scripts/systems/myths.gd").new()
const Bomb = preload("res://scripts/systems/pumpkin.gd")
const ELEMENTS = ["Fogo","Gelo","Raio"]
const COLORS = [Color("ff853e"),Color("59ddff"),Color("dc85ff")]
var head := 0
var resonance := 0
var mine_wait := 0.0
var facing := Vector2.RIGHT
var flash := 0.0
var effect_slot := 0
var requiem_power := 1.0
var lightning_haste := 0.0

func bomb(s, mode: Bomb.Mode, offset: Vector2) -> void:
	var node := Bomb.new()
	s.actor.get_parent().add_child(node)
	node.launch(s,mode,offset)

func _interrupt(target, duration: float, cancel: bool) -> void:
	if target.is_in_group("duelists"):
		var enemy = target.get_node("Combat/Skills")
		enemy.silence = maxf(enemy.silence,duration)
		if cancel:
			enemy._end_rush()
			enemy.grab_time = 0
			enemy.grab_target = null
			if enemy.hero.kit in [Kit.BANSHEE,Kit.JACK]:
				enemy.ultimate = 0
				enemy.actor.flight = Vector2.ZERO
	elif target.has_method("interrupt_spell"):
		target.interrupt_spell(duration)

func _element(s,target,element: int,spec: AbilityDefinition,basic := false) -> void:
	if target.hp<=0 or (target.has_method("is_structure") and target.is_structure()):
		return
	var duration: float = s._control(spec.duration,target)
	match element:
		0:
			if not basic:
				var burn := AbilityDefinition.new()
				burn.bleed_ticks = 3
				burn.interval = 0.5
				burn.periodic_damage = maxi(1, roundi(spec.damage * 0.20 / 3.0))
				if target.has_method("bleed_from"):
					target.bleed_from(burn, s._deal.bind(true, spec if spec == s.hero.ultimate else null, s.generation))
				else:
					s._deal(target, maxi(1, roundi(spec.damage * 0.20)), true, spec if spec == s.hero.ultimate else null)
		1:
			var slow := spec.bonus*(0.5 if basic else 1.0)
			if target.has_method("apply_slow"):
				target.apply_slow(duration,slow)
			elif target.is_in_group("duelists"):
				var enemy = target.get_node("Combat/Skills")
				enemy.slow_time = maxf(enemy.slow_time,duration)
				enemy.slow_amount = maxf(enemy.slow_amount,slow)
		2:
			if not basic:
				target.stun = maxf(target.stun,duration*0.32)
				if target.is_in_group("duelists") or not target.has_method("is_structure"):
					lightning_haste = 3.0

func basic_hit(s,target) -> void:
	if s.hero.kit>=Kit.TAURUS:
		myths.basic(s,target)
	if s.hero.kit==Kit.BANSHEE:
		resonance = mini(s.hero.resonance_hits,resonance+1)
	elif s.hero.kit==Kit.CERBERUS:
		_element(s,target,head,s.hero.skill_a,true)

func _power(s) -> float:
	if resonance<s.hero.resonance_hits:
		return 1.0
	resonance = 0
	return 1.0+s.hero.passive_bonus

func _cone(s,spec: AbilityDefinition) -> Array:
	var victims := []
	for target in s._targets(s.global_position,spec.effective_reach()):
		if facing.dot(s.global_position.direction_to(target.global_position))>=cos(deg_to_rad(spec.cone_degrees/2)):
			victims.append(target)
	return victims

func _line(s, length: float, half_width: float) -> Array:
	var victims := []
	var end_pos: Vector2 = s.global_position + facing * length
	for target in s._targets(s.global_position, length + half_width):
		var along := facing.dot(target.global_position - s.global_position)
		if along < 0.0 or along > length:
			continue
		var closest := Geometry2D.get_closest_point_to_segment(target.global_position, s.global_position, end_pos)
		if closest.distance_to(target.global_position) <= half_width:
			victims.append(target)
	return victims

func cast(s,slot: int,aim: Vector2) -> void:
	var spec: AbilityDefinition = s.slots[slot]
	facing = aim
	flash = 0.32
	effect_slot = slot
	if s.hero.kit>=Kit.TAURUS:
		myths.cast(s,slot,aim)
		return
	match s.hero.kit:
		Kit.BANSHEE:
			if slot==2:
				requiem_power = 0
				s.ultimate = spec.duration
				s.pulse = 0
				return
			var victims: Array = _cone(s,spec) if slot==0 else s._targets(s.global_position,spec.reach)
			var power := 1.0 if victims.is_empty() else _power(s)
			for target in victims:
				if s._deal(target,roundi(spec.damage*power))<=0 or target.hp<=0:
					continue
				if slot==0:
					_interrupt(target,s._control(spec.duration,target),true)
				elif not (target.has_method("is_structure") and target.is_structure()):
					var away: Vector2 = s.global_position.direction_to(target.position)
					target.pull(target.position+away*spec.impulse,spec.impulse,s._control(spec.duration,target))
		Kit.CERBERUS:
			if slot==1:
				head = (head+1)%3
				s.feedback.emit("Three Souls • "+ELEMENTS[head])
				return
			var targets := _line(s, minf(spec.effective_reach(), 150.0), 34.0) if (slot == 0 and head in [0, 1]) else _cone(s, spec)
			for target in targets:
				for element in ([0,1,2] if slot==2 else [head]):
					if target.hp<=0:
						break
					if s._deal(target,spec.damage,true,spec if slot==2 else null)>0:
						_element(s,target,element,spec)
		Kit.JACK:
			if slot==0:
				for fraction in [0.34,0.67,1.0]:
					bomb(s,Bomb.Mode.BARRAGE,aim*spec.reach*fraction)
			elif slot==1:
				s.buff = spec.duration
				mine_wait = 0
			else:
				s.ultimate = spec.duration
				s.pulse = 0
				s.actor.flight = Vector2(signf(aim.x) if absf(aim.x)>0.05 else 1.0,0)

func step(s,delta: float) -> void:
	if s.hero.kit>=Kit.TAURUS:
		myths.step(s,delta)
	flash = maxf(0,flash-delta)
	lightning_haste = maxf(0.0, lightning_haste - delta)
	if s.hero.kit!=Kit.JACK:
		return
	if s.buff>0:
		mine_wait -= delta
		if mine_wait<=0:
			bomb(s,Bomb.Mode.MINE,Vector2.ZERO)
			mine_wait += s.hero.skill_b.interval
	if s.ultimate>0 and s.hp>0:
		var spec: AbilityDefinition = s.hero.ultimate
		s.actor.flight.x = signf(s.actor.flight.x)*spec.speed
		s.actor.flight.y = -spec.impulse if s.ultimate>spec.duration*0.75 else 0.0
	elif not s.actor.flight.is_zero_approx():
		s.actor.flight = Vector2.ZERO
		s.actor.velocity = Vector2.ZERO

func pulse(s) -> void:
	if s.hero.kit>=Kit.TAURUS:
		myths.pulse(s)
		return
	var spec: AbilityDefinition = s.hero.ultimate
	if s.hero.kit==Kit.JACK:
		bomb(s,Bomb.Mode.HAVOC,Vector2.DOWN*spec.reach)
		return
	for target in s._targets(s.global_position,spec.reach):
		if target.has_method("is_structure") and target.is_structure():
			continue
		if requiem_power==0:
			requiem_power = _power(s)
		if s._deal(target,roundi(spec.periodic_damage*requiem_power),true,spec)>0:
			_interrupt(target,s._control(spec.bonus,target),false)

func paint(s) -> void:
	if flash>0:
		preload("res://scripts/cast_art.gd").paint(s,s.hero.kit,facing,1-flash/0.32,effect_slot)
	if s.hero.kit>=Kit.TAURUS:
		myths.paint(s)
		return
	if s.hero.kit==Kit.CERBERUS:
		for i in 3:
			s.draw_circle(Vector2((i-1)*11,-49),5 if i==head else 2,COLORS[i])
	if s.hero.kit==Kit.BANSHEE:
		for i in s.hero.resonance_hits:
			s.draw_circle(Vector2((i-1)*10,-49),3,Color.CYAN if i<resonance else Color("554673"))
		if s.ultimate>0:
			var r: float = s.hero.ultimate.reach
			s.draw_arc(Vector2.ZERO,r,0,TAU,48,Color(0.7,0.4,1,0.5),2)
			s.draw_arc(Vector2.ZERO,r*fposmod(s.ultimate,0.6)/0.6,0,TAU,48,Color(0.5,1,1,0.75),4)
	if flash<=0 or s.hero.kit==Kit.JACK:
		return
	var spec: AbilityDefinition = s.slots[effect_slot]
	var t := 1.0-flash/0.32
	if effect_slot==1 and s.hero.kit==Kit.BANSHEE:
		var reduced: bool = s.get_node("/root/Music").reduced_motion
		var radius := spec.reach*(1.0 if reduced else 1.0-pow(1.0-t,3.0))
		s.draw_arc(Vector2.ZERO,radius,0,TAU,64,Color(0.45,0.3,1,0.45*(1-t)),8,true)
		s.draw_arc(Vector2.ZERO,radius,0,TAU,64,Color(0.6,1,1,1-t),2,true)
		for i in 8:
			var angle := i*TAU/8
			s.draw_arc(Vector2.ZERO,radius*0.8,angle,angle+0.5,8,Color(0.8,1,1,1-t),2,true)
	elif effect_slot==0 and s.hero.kit==Kit.CERBERUS and head!=2:
		# Fogo e gelo acertam uma faixa reta, apenas raio usa cone.
		var end := facing*minf(spec.effective_reach(),150)
		for side in [-1,1]:
			var edge: Vector2 = facing.orthogonal()*side*34
			s.draw_line(edge,end+edge,Color(COLORS[head],1-t),2,true)
		if s.fx_settings.detail>0 and not s.fx_settings.reduced_motion:
			var ink = preload("res://scripts/battle_ink.gd")
			for i in 6:
				ink.FX.stamp(s,ink.FLAME if head==0 else ink.STAR,end*(i+t)/6,27,Color(COLORS[head],1-t),facing.angle()+PI/2)
	elif effect_slot!=1:
		var half := deg_to_rad(spec.cone_degrees*0.5)
		for i in 3:
			var tint: Color = s.hero.color
			if s.hero.kit==Kit.CERBERUS:
				tint = COLORS[i if effect_slot==2 else head]
			var reach := spec.effective_reach()
			var rich: bool = s.fx_settings.detail>0 and not s.fx_settings.reduced_motion
			var radius := reach*(1-i*0.17)*(1-pow(1-t,2) if rich else 1.0)
			if rich and s.hero.kit==Kit.CERBERUS and (head==2 or effect_slot==2):
				var axis := facing.rotated((i-1)*half*0.65)
				var bolt := PackedVector2Array()
				for j in 9:
					var u := j/8.0
					var offset := sin(i*5+j*11+floor(t*6))*sin(u*PI)*9
					bolt.append(axis*radius*u+axis.orthogonal()*offset)
				s.draw_polyline(bolt,Color(tint,0.68*(1-t)),5,true)
				s.draw_polyline(bolt,Color(Color.WHITE,1-t),1.6,true)
			elif rich and s.hero.kit==Kit.BANSHEE:
				var sound := PackedVector2Array()
				for j in 33:
					var u := j/32.0
					var ripple := sin(u*TAU*6-t*12)*sin(PI*u)*minf(6,radius*0.1)
					sound.append(facing.rotated(lerpf(-half,half,u))*(radius+ripple))
				s.draw_polyline(sound,Color(tint,0.4*(1-t)),6,true)
				s.draw_polyline(sound,Color("bafffc",1-t),1.6,true)
			s.draw_arc(Vector2.ZERO,radius,facing.angle()-half,facing.angle()+half,24,Color(tint,1-t),1.5,true)
