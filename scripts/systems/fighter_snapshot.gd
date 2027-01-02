extends RefCounted

static func capture(actor) -> Array:
	var c = actor.get_node("Combat")
	var s = c.get_node("Skills")
	var visual = actor.get_node("Visual")
	var cooldowns := PackedFloat32Array()
	for slot in s.slots:
		cooldowns.append(s.cooldowns.get(slot,0.0))
	var state := [actor.position,actor.velocity,c.aim,c.remaining,s.hp,s.ultimate,s.buff,s.center,s.shield,actor.is_on_floor(),actor.get_node("Visual").cast_anim,s.extra.head,s.extra.resonance,s.extra.flash,s.extra.effect_slot,s.extra.facing,
		s.rift_time,s.rift_center,s.rushing,s.charge,s.rush_direction,cooldowns,
		visual.attack_anim,visual.phase,actor.stun,actor.snare,actor.ticks,s.silence,s.slow_time,s.effect_time,visual.scale.x,
		s.shield_time,s.pending_slot,s.grab_time,actor.rooted,c.full_cycle]
	var m = s.extra.myths
	if m.zone_left>0 or not m.shots.is_empty():
		state.append_array([m.zone,m.zone_start,m.zone_left,m.shots.duplicate(true)])
	state.append(c.hit_time)
	return state

static func apply(actor,data: Array) -> void:
	var c = actor.get_node("Combat")
	var s = c.get_node("Skills")
	actor.position = data[0]
	actor.velocity = data[1]
	c.aim = data[2]
	# A direção do arco é a do início do ataque, mesmo se a mira virar.
	if data[3] > c.remaining and s.hero and s.hero.kit == HeroDefinition.Kit.TAURUS:
		c.sweep_dir = c.aim
	c.remaining = data[3]
	if data[4]<s.hp:
		actor.get_node("Visual").hit = 0.16
	s.hp = data[4]
	s.ultimate = data[5]
	s.buff = data[6]
	s.center = data[7]
	s.shield = data[8]
	actor.set_meta("on_floor",data[9])
	actor.get_node("Visual").cast_anim = data[10]
	s.extra.head = data[11]
	s.extra.resonance = data[12]
	s.extra.flash = data[13]
	s.extra.effect_slot = data[14]
	s.extra.facing = data[15]
	s.rift_time = data[16]
	s.rift_center = data[17]
	s.rushing = data[18]
	s.charge = data[19]
	s.rush_direction = data[20]
	for j in s.slots.size():
		s.cooldowns[s.slots[j]] = data[21][j]
	var visual = actor.get_node("Visual")
	if data[22]>visual.attack_anim and not c.aim.is_zero_approx():
		visual.swing_aim = c.aim.normalized()
	visual.attack_anim = data[22]
	actor.get_node("Visual").phase = data[23]
	actor.stun = data[24]
	actor.snare = data[25]
	actor.ticks = data[26]
	s.silence = data[27]
	s.slow_time = data[28]
	s.effect_time = data[29]
	actor.get_node("Visual").scale.x = data[30]
	if data.size()>=36:
		s.shield_time = data[31]
		s.pending_slot = data[32]
		s.grab_time = data[33]
		actor.rooted = data[34]
		c.full_cycle = data[35]
	if data.size()>=40:
		s.extra.myths.zone = data[36]
		s.extra.myths.zone_start = data[37]
		s.extra.myths.zone_left = data[38]
		s.extra.myths.shots = data[39]
	else:
		s.extra.myths.shots.clear()
		s.extra.myths.zone_left = 0
	c.hit_time = data.back() if data.size() in [37,41] else 0.0
	c.queue_redraw()
	s.queue_redraw()
