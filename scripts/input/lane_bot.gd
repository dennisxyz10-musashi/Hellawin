extends RefCounted

var slot_id: int
var fallback := false
var recalling := false
var defending := false
var pushing := false
var shop_done := false
var team: int
var lane: int
const DECISION_INTERVAL := 0.22
var reaction := 0.0
var target: Node2D
var protecting := false
const Tactics = preload("res://scripts/input/bot_combat.gd")
const Strike = preload("res://scripts/systems/strike.gd")
var cast_delay := 2.0
var route_lock := 0.0
var support_wait := 0.0

func _init(slot: int) -> void:
	slot_id = slot
	team = slot%2
	lane = int(slot in [3,4])
	reaction = slot*0.025

func reset() -> void:
	protecting = false
	target = null
	fallback = false
	recalling = false
	shop_done = false
	defending = false
	pushing = false
	reaction = 0
	cast_delay = 2.0
	route_lock = 0.0
	support_wait = 0.0

func _valid(w,p,u) -> bool:
	if not is_instance_valid(u) or u.is_queued_for_deletion() or not w.valid_hit(p,u):
		return false
	if not w.team_sees(team,u.position) or absf(u.position.y-p.position.y)>130:
		return false
	if not w.is_fighter(u):
		if u.kind==w.Kind.CORE and not w.open_core(u.team):
			return false
		if u.kind==w.Kind.TOWER and not u.outer and w.towers(u.team,u.lane)>1:
			return false
		if u.kind==w.Kind.NEUTRAL:
			return false
	return w.clear_path(p.position,u.position)

func _pick(w,p) -> Node2D:
	protecting = false
	var best: Node2D
	var score := INF
	var definition: HeroDefinition = p.get_node("Combat").definition
	var melee := definition.projectile_speed<=0
	var reach := Strike.basic_reach(p,definition)
	for u in w.fighters+w.units:
		var d: float = p.position.distance_to(u.position)
		if d>475 or not _valid(w,p,u):
			continue
		var value := d
		var rescue := false
		# Preserve o foco em alcance, sem perseguir um alvo que já escapou.
		if is_instance_valid(target) and u==target and d<=reach:
			value -= w.focus_margin
		if w.is_fighter(u):
			value -= 65 if u.hp*3<u.max_hp else 20
			if w.protect_bonus>0 and d<=reach+95 and not fallback and not pushing and w.threatens_ally(p,u):
				rescue = true
				value -= w.protect_bonus
			if d<=reach+55 and w.ally_pressuring(p,u):
				value -= w.ally_focus_bonus
			if d<=reach and u.hp<=definition.damage:
				value -= 110
			elif not melee and d<reach*0.55 and u.get_node("Combat").definition.projectile_speed<=0:
				value -= 75
			if melee and d<280:
				value -= 65
		elif u.kind==w.Kind.CORE:
			value -= 600 if pushing else 360
		elif u.kind==w.Kind.TOWER:
			if u.hp*4<u.max_hp:
				value -= 150
		elif u.hp<=definition.damage:
			value -= 42
		if value<score:
			score = value
			best = u
			protecting = rescue
	return best

func _shop(w,p) -> void:
	var skills = p.get_node("Combat/Skills")
	var account = skills.progress
	var tier: int = account.next_choice()
	while tier>0:
		var choice := 1 if tier==3 else (0 if skills.hero.projectile_speed<=0 else 2)
		if not w.trade(slot_id,2,choice,tier):
			break
		tier = account.next_choice()
	var build := [10,0,1,8,2,9] if skills.hero.projectile_speed<=0 else [2,0,4,10,5,1]
	for item in build:
		w.trade(slot_id,0,item,0)

func _strategy(w,p) -> void:
	var x: float = w._mirror(team,p.position.x)
	var danger := false
	var under_attack := [0,0]
	var invaders := [0,0]
	for u in w.fighters+w.units:
		if w.is_fighter(u):
			if not w.living(u) or w.progress.teams[u]==team:
				continue
		elif u.team!=1-team or u.kind>=w.Kind.TOWER:
			continue
		if not w.team_sees(team,u.position):
			continue
		var ux: float = w._mirror(team,u.position.x)
		if ux<w.defense_radius:
			if absf(u.position.y-w.MIDDLE)<160:
				danger = true
			else:
				var route := int(u.position.y>w.MIDDLE)
				under_attack[route] += 1
				if w.is_fighter(u):
					invaders[route] += 1
	# A terceira vaga reforça a rota ameaçada ou a mais próxima de abrir.
	var rotates: bool = slot_id<2 or (slot_id==2 and not w.brains.has(0))
	if w.guard_slot(team)==slot_id:
		# Antecipe a invasão pela rota já aberta, mesmo longe da base.
		for route in 2:
			if w.towers(team,route)==0 and invaders[route]>0:
				danger = true
		defending = w.open_core(team) and danger
	else:
		defending = false
	if rotates and x<930 and absf(p.position.y-w.MIDDLE)<100:
		var covered: Array = w.covered_routes(team,slot_id)
		for route in 2:
			under_attack[route] += invaders[route]*2 - covered[route]*2
		var urgent: bool = invaders[1-lane]>0 and covered[1-lane]==0 and invaders[lane]==0
		var previous := lane
		if route_lock<=0 or urgent:
			if urgent:
				lane = 1-lane
			elif slot_id==2 and not w.brains.has(0):
				# Cubra a rota superior enquanto o jogador não puder ocupá-la.
				lane = int(w.living(w.hero) and w.hero.position.y<w.MIDDLE-200 and under_attack[1]>under_attack[0])
			elif under_attack[0]!=under_attack[1]:
				lane = int(under_attack[1]>under_attack[0])
			elif w.towers(1-team,0)!=w.towers(1-team,1):
				lane = int(w.towers(1-team,1)<w.towers(1-team,0))
		if lane!=previous:
			route_lock = w.route_commitment
	# Reagrupar ao sair da base evita virar no meio de um salto.
	var rival := 1-team
	var can_push: bool = w.elapsed>=w.siege_start and w.open_core(rival) and not defending
	if not can_push:
		pushing = false
	elif x<930 and absf(p.position.y-w.MIDDLE)<100:
		var must_cover: bool = invaders[lane]>0 and w.covered_routes(team,slot_id)[lane]==0 and w.elapsed<w.siege_commit
		if must_cover:
			pushing = false
		else:
			var rally: int = w.siege_route(team)
			pushing = rotates or w.elapsed>=w.siege_commit or w.towers(rival,lane)==0
			if rally>=0 and (pushing or under_attack[lane]<=0):
				pushing = true
				lane = rally
			if pushing and w.towers(rival,lane)>0:
				lane = 1-lane
	elif w.towers(rival,lane)==0 and x>1700:
		pushing = true
	if w.at_base(p):
		if not shop_done:
			_shop(w,p)
			shop_done = true
		fallback = p.hp<p.max_hp*0.9
		recalling = false
		return
	shop_done = false
	var attacking_core: bool = pushing and is_instance_valid(target) and not w.is_fighter(target) and target.kind==w.Kind.CORE
	if attacking_core and (target.hp<target.max_hp*0.2 or w.elapsed>=w.siege_commit):
		fallback = false
	elif p.hp<p.max_hp*w.retreat_ratio and not defending:
		fallback = true
	elif p.hp>=p.max_hp*0.65:
		fallback = false
	recalling = (fallback or (defending and x>1650)) and not is_instance_valid(target)

func think(w,p,delta: float) -> InputFrame:
	var frame := _decide(w,p,delta)
	support_wait -= delta
	if p.can_act() and not recalling and support_wait<=0 and cast_delay<=0 and frame.skills==0:
		support_wait = 0.12
		var skills = p.get_node("Combat/Skills")
		if skills.hero.kit==HeroDefinition.Kit.ANKH and skills.silence<=0:
			var blessing: AbilityDefinition = skills.hero.skill_b
			if skills.cooldowns.get(blessing,0)<=0 and skills.hp>skills.health_cost(blessing) and Tactics.needs_blessing(w,p,blessing.reach):
				frame.set_skill(1,true)
				cast_delay = w.skill_interval
	if p.can_act() and not recalling:
		# O aviso pode vir de fora do alvo atual. Priorize o pulso mais próximo.
		var soonest := INF
		for enemy in w.fighters:
			if enemy==p or not w.living(enemy) or w.progress.teams[enemy]==team:
				continue
			var threat = enemy.get_node("Combat/Skills")
			if threat.hero.kit!=HeroDefinition.Kit.MEDUSA or threat.ultimate<=0 or threat.pulse>=soonest:
				continue
			if threat.pulse>threat.hero.ultimate.interval-w.danger_reaction:
				continue
			if p.position.distance_to(enemy.position)>threat.hero.ultimate.reach or not _valid(w,p,enemy):
				continue
			soonest = threat.pulse
			frame.aim = enemy.position.direction_to(p.position)
			frame.attack = false
			if not (frame.has_skill(1) and p.get_node("Combat").definition.kit==HeroDefinition.Kit.ANKH):
				frame.skills = 0
	if p.can_act() and p.rooted<=0 and p.is_on_floor() and w.open_core(1-team):
		var escape := Tactics.evade(w,p,team,frame.move_x)
		if escape!=0:
			var kit: int = p.get_node("Combat").definition.kit
			if frame.aim.x*escape<0:
				# Não dispare uma investida de volta ao impacto.
				if kit in [HeroDefinition.Kit.LYCAN,HeroDefinition.Kit.TAURUS]:
					frame.set_skill(0,false)
				if kit==HeroDefinition.Kit.BOITATA:
					frame.set_skill(1,false)
				if kit in [HeroDefinition.Kit.JACK,HeroDefinition.Kit.TAURUS]:
					frame.set_skill(2,false)
			frame.move_x = escape
			frame.jump = false
			frame.down = false
			recalling = false
	return frame

func _decide(w,p,delta: float) -> InputFrame:
	var f := InputFrame.new()
	f.jump_held = p.lift_top != INF
	if not p.can_act():
		return f
	route_lock = maxf(0,route_lock-delta)
	reaction -= delta
	cast_delay -= delta
	if reaction<=0:
		target = _pick(w,p)
		_strategy(w,p)
		reaction = DECISION_INTERVAL
	var forward := 1.0 if team==0 else -1.0
	if fallback:
		if not recalling and not w.at_base(p):
			f.move_x = -forward
			# Atire sem interromper a fuga, sem provocar torres no caminho de volta.
			if _valid(w,p,target) and w.is_fighter(target):
				var kit: HeroDefinition = p.get_node("Combat").definition
				var offset: Vector2 = target.position-p.position
				if kit.projectile_speed>0 and offset.length()<=Strike.basic_reach(p,kit):
					f.attack = true
					for tower in w.units:
						if tower.kind==w.Kind.TOWER and tower.team!=team and tower.hp>0 and w.tower_covers(tower,p.position):
							f.attack = false
							break
					f.aim = Tactics.aim(offset,target.velocity,kit.projectile_speed,w.aim_prediction)
			# Proteja a retirada mesmo quando uma tropa for o alvo principal.
			if cast_delay<=0:
				cast_delay = 0.10
				for enemy in w.fighters:
					if not _valid(w,p,enemy):
						continue
					var defensive := Tactics.retreat_skill(p,enemy)
					if defensive>=0:
						f.aim = p.position.direction_to(enemy.position)
						if f.aim.is_zero_approx():
							f.aim = Vector2(forward,0)
						f.attack = false
						f.set_skill(defensive,true)
						cast_delay = w.skill_interval
						break
		return f
	if defending and not w.at_base(p):
		var home_x: float = w._mirror(team,p.position.x)
		if recalling:
			return f
		if absf(p.position.y-w.MIDDLE)>150:
			var dx: float = w._mirror(team,755)-p.position.x
			if absf(dx)>24:
				f.move_x = signf(dx)
			elif p.is_on_floor():
				f.jump = p.position.y>w.MIDDLE
				f.jump_held = f.jump
				f.down = not f.jump
			return f
		if home_x>820:
			f.move_x = -forward
			return f
	# Uma vez na passagem, desça ou suba antes de perseguir outra onda.
	var at_entry: bool = pushing and not defending and w._mirror(team,p.position.x)>w.WIDTH-1000 and absf(p.position.y-w.MIDDLE)>145
	if not at_entry and _valid(w,p,target):
		var offset: Vector2 = target.position-p.position
		var combat = p.get_node("Combat")
		var reach := Strike.basic_reach(p,combat.definition)
		var ranged: bool = combat.definition.projectile_speed>0
		var structure: bool = not w.is_fighter(target) and target.is_structure()
		f.aim = Tactics.aim(offset,target.velocity,combat.definition.projectile_speed,w.aim_prediction)
		if f.aim.is_zero_approx():
			f.aim = Vector2(forward,0)
		f.attack = offset.length()<=reach or (target.has_method("is_structure") and target.is_structure() and offset.length()<=reach+48)
		var stop: float = reach * (w.ranged_spacing if ranged else w.melee_spacing)
		if not w.is_fighter(target) and target.kind==w.Kind.TOWER:
			stop = minf(stop,target.reach*0.85)
			f.attack = f.attack and w.tower_covers(target,p.position)
			if target.hp>target.max_hp*0.25 and p.hp<p.max_hp*w.tower_retreat_ratio:
				# Quando a tropa cai, saia do alcance atirando e espere a próxima onda.
				var cover = w.find_target(target)
				if cover==p:
					f.move_x = -forward
					return f
				if not cover or (w.is_fighter(cover) and not w.tower_covers(target,p.position)):
					return f
		var dx := absf(offset.x)
		var toward := signf(offset.x) if dx>1 else forward
		if pushing and not structure and w._mirror(team,p.position.x)>w.WIDTH-1450 and not defending:
			f.move_x = forward
		elif ranged and not structure and f.attack:
			# Faixa neutra evita trocas constantes de direção entre disparos.
			var distance := offset.length()
			if distance<stop-reach*0.12:
				f.move_x = -toward
			elif distance>stop+reach*0.08:
				f.move_x = toward
		elif dx>stop or (not f.attack and dx>12):
			f.move_x = toward
		if f.move_x!=0 and not structure and not defending:
			# Evita entrar sozinho no alcance de uma torre ao perseguir um herói.
			var next := Vector2(p.position.x+f.move_x*60,p.position.y)
			for tower in w.units:
				if tower.kind!=w.Kind.TOWER or tower.team==team or tower.hp<=0:
					continue
				if w.tower_covers(tower,next) and not w.tower_covers(tower,p.position):
					var cover = w.find_target(tower)
					if not cover or w.is_fighter(cover):
						f.move_x = 0
						break
		if cast_delay<=0 and not structure:
			var slot := Tactics.choose(w,p,target,w.is_fighter(target))
			if slot>=0:
				f.set_skill(slot,true)
				if slot==0 and combat.definition.kit in [HeroDefinition.Kit.VESPER,HeroDefinition.Kit.ANKH,HeroDefinition.Kit.SACI,HeroDefinition.Kit.MEDUSA,HeroDefinition.Kit.YETI]:
					f.aim = Tactics.aim(offset,target.velocity,combat.definition.skill_a.speed,w.aim_prediction)
				elif not offset.is_zero_approx():
					f.aim = offset.normalized()
				cast_delay = w.skill_interval
			else:
				cast_delay = 0.10
		return f
	# As passagens de 755 px ligam a base e as duas rotas em cada lado.
	if defending:
		f.move_x = forward if w._mirror(team,p.position.x)<430 else 0.0
		return f
	var side := team
	var x: float = w._mirror(team,p.position.x)
	var y: float = w.FLOORS[lane]-24
	if w.open_core(1-team) and x>w.WIDTH-1040:
		side = 1-team
		y = w.MIDDLE-24
	if absf(p.position.y-y)>65:
		var passage: float = w._mirror(side,755)
		var dx: float = passage-p.position.x
		if absf(dx)>24:
			f.move_x = signf(dx)
		elif p.is_on_floor():
			f.jump = p.position.y>y
			f.jump_held = f.jump
			f.down = not f.jump
	else:
		f.move_x = 1 if team==0 else -1
	f.aim = Vector2.RIGHT if team==0 else Vector2.LEFT
	return f
