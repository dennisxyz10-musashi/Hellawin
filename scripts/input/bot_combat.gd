extends RefCounted

const Kit = HeroDefinition.Kit
const Strike = preload("res://scripts/systems/strike.gd")

# Limita a antecipação a alvos já visíveis. Não prevê mudanças de direção.
static func aim(offset: Vector2, velocity: Vector2, speed: float, prediction: float) -> Vector2:
	if speed<=0 or prediction<=0:
		return offset.normalized()
	var lead := velocity*minf(0.28,offset.length()/speed)*prediction
	return (offset+lead.limit_length(65)).normalized()

static func retreat_skill(p,enemy) -> int:
	var s = p.get_node("Combat/Skills")
	var spell: AbilityDefinition = s.hero.skill_b
	if s.silence>0 or s.cooldowns.get(spell,0)>0 or s.hp<=s.health_cost(spell):
		return -1
	var distance: float = p.position.distance_to(enemy.position)
	match s.hero.kit:
		Kit.ANKH:
			if s.shield<=0 and distance<=Strike.basic_reach(enemy,enemy.get_node("Combat").definition):
				return 1
		Kit.BANSHEE,Kit.LYCAN:
			if distance<=spell.reach:
				return 1
	return -1

static func choose(w,p,enemy,hero_target: bool) -> int:
	var s = p.get_node("Combat/Skills")
	if s.silence>0 or s.hp<=0:
		return -1
	var kit: int = s.hero.kit
	var distance: float = p.position.distance_to(enemy.position)
	var best := -1
	var score := 0
	for i in 3:
		var spell: AbilityDefinition = s.slots[i]
		if s.cooldowns.get(spell,0)>0 or s.hp<=s.health_cost(spell):
			continue
		if i==2 and (not hero_target or s.current_level()<12):
			continue
		var value := 0
		if i==1 and kit==Kit.PHANTOM:
			if s.possession_candidate(p.position.direction_to(enemy.position)):
				value = 60
		elif i==1 and kit==Kit.ANKH:
			if _ally_hurt(w,p,spell.reach) or (hero_target and s.shield<=0 and s.hp<s.maximum*0.7):
				value = 95
		elif not hero_target:
			continue
		elif i==0:
			var reach := spell.effective_reach()
			if kit in [Kit.PHANTOM,Kit.JACK,Kit.FRANK,Kit.LYCAN]:
				reach = spell.reach
			if kit==Kit.CERBERUS and s.extra.head!=2:
				reach = minf(150,reach)
			if distance<=reach:
				value = 65
		elif i==1:
			match kit:
				Kit.FRANK:
					if distance<=spell.reach+s.inventory.value("magnet") and s.grip_candidate()==enemy:
						value = 80 if distance>s.hero.skill_a.reach else 45
				Kit.VESPER:
					if s.hp-s.health_cost(spell)>s.maximum*0.35 and distance<=s.hero.reach:
						value = 78
				Kit.LYCAN,Kit.BANSHEE:
					if distance<=spell.reach:
						value = 85 if s.hp<s.maximum*0.5 else 50
				Kit.CERBERUS:
					if s.extra.head!=1 and s.hp<s.maximum*0.5 or s.extra.head==1 and s.hp>s.maximum*0.7:
						value = 55
				Kit.SACI,Kit.JACK:
					if distance<s.hero.reach*0.8:
						value = 45
				Kit.BOITATA:
					# Preserve a distância até uma oportunidade de finalizar ou escapar.
					if distance<=spell.reach and (enemy.hp<=spell.damage or s.ultimate>0 or distance<=spell.area_radius):
						value = 75
				Kit.TAURUS,Kit.MEDUSA,Kit.YETI:
					if distance<=spell.reach:
						value = 70 if kit==Kit.TAURUS else 55
		else:
			var reach := spell.reach
			match kit:
				Kit.FRANK:
					if not p.is_on_floor() or absf(p.position.y-enemy.position.y)>spell.wave_height*0.5:
						continue
					reach = spell.effective_reach()
				Kit.CERBERUS:
					reach = spell.effective_reach()
				Kit.LYCAN:
					reach = s.hero.reach
				Kit.SACI:
					reach += 44
				Kit.VESPER:
					reach += s.inventory.value("night_swarm")
				Kit.JACK:
					reach = s.hero.reach
			if distance<=reach:
				value = 90
		if value>score:
			score = value
			best = i
	return best

static func _ally_hurt(w,p,radius: float) -> bool:
	for ally in w.fighters:
		if ally==p or not w.living(ally) or w.progress.teams[ally]!=w.progress.teams[p]:
			continue
		if ally.hp<ally.max_hp*0.65 and p.position.distance_to(ally.position)<=radius and ally.get_node("Combat/Skills").shield<=0:
			return true
	return false

static func evade(w,p,team: int) -> float:
	for u in w.units:
		if u.kind!=w.Kind.CORE or u.team==team or u.warning<=0:
			continue
		if u.warning>w.rules.warning_time-w.danger_reaction or not w.team_sees(team,u.marked):
			continue
		if p.position.distance_to(u.marked)<w.SLAM_RADIUS+12:
			# Se a saída termina dentro da barreira protegida, fuja para o campo.
			var free_edge: float = w.SAFE_GATE+5+p.get_node("CollisionShape2D").shape.size.x*0.5
			if w._mirror(u.team,u.marked.x)-w.SLAM_RADIUS<=free_edge:
				return 1.0 if u.team==0 else -1.0
			var side := signf(p.position.x-u.marked.x)
			return side if side!=0 else (-1.0 if team==0 else 1.0)
	return 0.0
