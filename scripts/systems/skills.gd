extends Node2D

signal casted
signal damaged
signal feedback(message: String)

const Expansion = preload("res://scripts/systems/expansion.gd")
const VESPER_E_ART = preload("res://assets/art/vesper_e.png")
const VESPER_ULT_ART = preload("res://assets/art/vesper_ult.png")
const LYCAN_Q_ART = preload("res://assets/art/lycan_q.png")
const LYCAN_ULT_ART = preload("res://assets/art/lycan_ult.png")
const FRANK_VFX_ART = preload("res://assets/art/frank_vfx.png")
const SHOP_AURA_ART = preload("res://assets/art/shop_aura.png")
var extra := Expansion.new()
const FX = preload("res://data/fx_palette.tres")
@onready var fx_settings = get_node("/root/Music")
const Kit = HeroDefinition.Kit
@export_range(1, 15) var training_level := 12
@export_range(1, 500) var test_damage := 40

@onready var actor = get_parent().get_parent()
var hero: HeroDefinition
var slots: Array[AbilityDefinition]
var cooldowns: Dictionary = {}
@export_range(0.0,0.2,0.01,"suffix:s") var input_grace := 0.10
var pending_slot := -1
var pending_aim := Vector2.ZERO
var hp: int
var reflecting := false
var charge := 0.0
var effect_time := 0.0
var previous := Vector2.ZERO
var buff := 0.0
var ultimate := 0.0
var pulse := 0.0
var rushing := 0.0
var rush_origin := Vector2.ZERO
var rush_last := Vector2.ZERO
var rush_direction := Vector2.ZERO
var rush_hits := {}
var rush_exceptions := []
var center := Vector2.ZERO
var hurricane_dir := Vector2.RIGHT
var hurricane_hits := []
var slow_time := 0.0
var slow_amount := 0.0
var grab_target: Node2D
var grab_time := 0.0
var grab_tick := 0.0
var grab_power := 1.0
var generation := 0
@export var training_mode := true
var inventory = preload("res://scripts/systems/inventory.gd").new()
var auras = preload("res://scripts/systems/auras.gd").new()
const EQUIPMENT = preload("res://data/rules/equipment.tres")
var progress
var lifesteal := 0.0

@onready var current_wind := preload("res://scripts/attack_layer.gd").new()
const Layer = preload("res://scripts/attack_layer.gd")
@onready var accent := Layer.new()

func _ready() -> void:
	add_child(accent)
	add_child(current_wind)
	z_index = -1
	add_to_group("hero_skills")

func moon() -> bool:
	return hero != null and hero.kit == Kit.LYCAN and ultimate > 0 and hp > 0

func health_limit() -> int:
	var growth: float = progress.growth() if progress else 1.0
	return roundi(hero.max_hp * (growth + inventory.value("titan_heart") + inventory.value("chassis")))
var maximum := 1
var shield_event := -1.0
var shield_break := false
var shield := 0:
	set(value):
		if value!=shield:
			shield_event = effect_time
			shield_break = value==0
		shield = value
var shield_time := 0.0
var silence := 0.0
var curse := 0.0
var healing_loss := 0.0
var marked: WeakRef
var rift_time := 0.0
var rift_tick := 0.0
var rift_center := Vector2.ZERO

func update_stats() -> void:
	var old := maximum
	maximum = health_limit()
	if hp > 0:
		hp = clampi(hp + maximum - old, 1, maximum)

func current_level() -> int:
	return progress.level() if progress else training_level

func receive_damage(amount: int, magic := false, pierce := 0.0) -> void:
	if hp <= 0 or amount <= 0 or (progress and progress.get_parent().at_base(actor)):
		return
	var lost := maxi(1, roundi(amount * (1.0 - progress.talent(1)))) if progress else amount
	var protection: float = inventory.value("spellguard" if magic else "ironhide") + auras.bonus(self,"soulkeeper")
	if hero.kit==Kit.CERBERUS and extra.head==1:
		protection += hero.passive_bonus
	if not magic:
		protection += inventory.secondary("chassis")
	lost = maxi(1,roundi(lost*(1.0-protection*(1.0-pierce))))
	if moon():
		lost = maxi(1,roundi(lost * (1.0-hero.ultimate.resistance)))
	var before := hp
	var absorbed := mini(lost,shield)
	shield -= absorbed
	lost -= absorbed
	hp = maxi(0, hp - lost)
	if hp==0 and hero.kit>=Kit.TAURUS:
		extra.myths.clear()
		actor.flight = Vector2.ZERO
	if lost <= 0:
		return
	DamageNumber.pop(actor.get_parent(), actor.global_position, lost, Color("ff6b7a"))
	damaged.emit()
	var threshold: float = maximum * EQUIPMENT.emergency_threshold
	if hp > 0 and before > threshold and hp <= threshold and inventory.last_stand <= 0 and inventory.value("last_stand") > 0:
		shield = roundi(maximum * inventory.value("last_stand"))
		shield_time = EQUIPMENT.emergency_duration
		inventory.last_stand = EQUIPMENT.emergency_cooldown
	if hero.kit == Kit.FRANK:
		charge = minf(2,charge+1.0+inventory.value("tesla"))
		if inventory.value("tesla")==0:
			charge = 1.0
		if not reflecting and inventory.value("static_charge")>0 and hp>0:
			reflecting = true
			for nearby in _targets(global_position,inventory.secondary("static_charge")):
				if not nearby.has_method("is_structure") or not nearby.is_structure():
					_deal(nearby,int(inventory.value("static_charge")))
			reflecting = false

func equip(profile: HeroDefinition) -> void:
	var fraction := float(hp) / maximum if hero and not training_mode else 1.0
	generation += 1
	pending_slot = -1
	extra.myths.clear()
	extra = Expansion.new()
	actor.flight = Vector2.ZERO
	hero = profile
	inventory.active_hero = hero.hero_name
	shield = 0
	shield_event = -1.0
	marked = null
	rift_time = 0
	silence = 0
	curse = 0
	grab_target = null
	grab_time = 0.0
	shield_time = 0.0
	slots = [hero.skill_a, hero.skill_b, hero.ultimate]
	maximum = health_limit()
	hp = maxi(1, floori(maximum * fraction))
	charge = 0
	previous = global_position
	buff = 0
	ultimate = 0
	_end_rush()
	actor.speed_factor = 1.0

func _rush_step(delta: float) -> void:
	var skill := hero.skill_a
	var traveled := rush_direction.dot(global_position-rush_origin)
	var remaining := skill.reach - global_position.distance_to(rush_origin)
	var segment := global_position-rush_last
	if segment.length_squared() > 0.0001:
		for target in _targets(global_position,skill.area_radius+segment.length()):
			var id: int = target.get_instance_id()
			var along := rush_direction.dot(target.global_position-rush_origin)
			if rush_hits.has(id) or along < 0 or along > traveled+0.01:
				continue
			var closest := Geometry2D.get_closest_point_to_segment(target.global_position,rush_last,global_position)
			if closest.distance_to(target.global_position) > skill.area_radius:
				continue
			rush_hits[id] = true
			if _deal(target,skill.damage) > 0 and target.hp > 0:
				target.bleed_from(skill, _deal.bind(true,null,generation))
				target.ticks += int(inventory.value("black_claws"))
				if target.is_in_group("duelists"):
					cooldowns[skill] = maxf(0,cooldowns.get(skill,0.0)-inventory.value("wolf_step"))
	var blocked: bool = not segment.is_zero_approx() and actor.is_on_wall()
	if remaining <= 0.01 or blocked or actor.rooted > 0 or rushing <= 0:
		if rush_hits.is_empty():
			feedback.emit("Savage Rush • nenhum alvo atingido")
		_end_rush()
		return
	rush_last = global_position
	actor.dash = rush_direction * minf(skill.speed,remaining/delta)
	rushing -= delta

func _end_rush() -> void:
	for body in rush_exceptions:
		if is_instance_valid(body):
			actor.remove_collision_exception_with(body)
	rush_exceptions.clear()
	rush_hits.clear()
	if not actor.dash.is_zero_approx():
		actor.velocity = Vector2.ZERO
	actor.dash = Vector2.ZERO
	rushing = 0

func _targets(origin: Vector2, radius: float) -> Array:
	var nearby := []
	for target in get_tree().get_nodes_in_group("training_targets"):
		if actor.is_in_group("map_fighters") and not actor.get_parent().valid_hit(actor,target):
			continue
		if target == actor or target.hp <= 0 or origin.distance_to(target.global_position) > radius:
			continue
		if actor.is_in_group("duelists") and actor.collision_layer == target.collision_layer:
			continue
		var ray := PhysicsRayQueryParameters2D.create(origin, target.global_position, 1 | 8 | 32, [actor.get_rid()])
		var result := get_world_2d().direct_space_state.intersect_ray(ray)
		if result.is_empty() or result.collider == target:
			nearby.append(target)
	return nearby

func simulate_hit() -> void:
	if not training_mode:
		return
	var target = get_tree().get_first_node_in_group("training_targets")
	var loss: int = target.outgoing(test_damage) if target else 0
	receive_damage(mini(hp-1,loss))

func _heal(amount: int) -> void:
	if curse > 0:
		amount = roundi(amount * (1.0-healing_loss))
	if hp > 0:
		hp = mini(maximum, hp + amount)

func attack_rate() -> float:
	var rate := 1.0 + hero.skill_b.bonus if hero.kit == Kit.LYCAN and buff > 0 else 1.0
	if moon():
		rate += hero.ultimate.bonus
	if hero.kit==Kit.CERBERUS and extra.head==2:
		rate += hero.passive_bonus
	if hero.kit == Kit.CERBERUS and extra.lightning_haste > 0.0:
		rate += 0.30
	return rate + inventory.value("overdrive") + auras.bonus(self,"warbeat") + auras.lycan_haste(self)

func _power() -> float:
	if hero.kit == Kit.FRANK and charge >= 1.0:
		charge -= 1
		return 1.0 + hero.passive_bonus
	return 1.0

func _outgoing(amount: int) -> int:
	if actor.is_in_group("duelists") and actor.weakened > 0:
		return roundi(amount * (1.0 - actor.reduction))
	return amount

func basic_impact() -> Callable:
	var power := _power()
	var pierce := 0.0
	if hero.kit==Kit.CERBERUS and extra.head==0:
		power += hero.passive_bonus
	if hero.kit in [Kit.SACI,Kit.JACK,Kit.TAURUS] and charge >= 1.0:
		power += hero.passive_bonus
		pierce = inventory.value("double_gust")
		charge = 0
	if hero.kit == Kit.VESPER and buff > 0:
		power += hero.skill_b.bonus
	if progress:
		power *= progress.growth()
	return _hit.bind(roundi(hero.damage * power), hero, generation, false, global_position,pierce)

func _control(duration: float, target) -> float:
	var boost := minf(EQUIPMENT.control_cap, inventory.value("voodoo_circuit"))
	var defense: float = target.get_node("Combat/Skills").inventory.value("unbound") if target.is_in_group("duelists") else 0.0
	if target.is_in_group("duelists"):
		var victim = target.get_node("Combat/Skills")
		if victim.hero.kit==Kit.TAURUS and victim.ultimate>0:
			defense = minf(0.9,defense+victim.hero.ultimate.bonus)
		if victim.moon():
			defense += victim.inventory.value("alpha")
	return duration * (1.0+boost) * (1.0-defense)

func _deal(target, amount: int, magic := true, ult: AbilityDefinition = null, token := -1, extra_pierce := 0.0) -> int:
	if actor.is_in_group("map_fighters") and not actor.get_parent().valid_hit(actor,target):
		return 0
	var structure: bool = target.has_method("is_structure") and target.is_structure()
	if ult != null and structure and not ult.damages_structures:
		return 0
	var bonus: float = inventory.value("hexcore" if magic else "hellclaw") + auras.bonus(self,"hellbanner")
	if magic and progress and progress.get_parent().has_method("magic_bonus"):
		bonus += progress.get_parent().magic_bonus()
	if inventory.value("bounty_hunter") > 0:
		if structure:
			bonus += EQUIPMENT.structure_bonus
		elif target.has_method("is_structure") and target.team == 2:
			bonus += inventory.value("bounty_hunter")
	var damage := _outgoing(roundi(amount*(1.0+bonus)))
	var penetration: float = inventory.value("soulpiercer" if magic else "bonebreaker")
	penetration = minf(1,penetration+extra_pierce)
	if not magic and target.has_meta("armor_until") and Engine.get_physics_frames()<target.get_meta("armor_until"):
		penetration = minf(1.0,penetration+float(target.get_meta("armor_loss")))
	var dealt: int
	if target.is_in_group("duelists"):
		dealt = target.take_damage(damage,magic,penetration)
		if dealt>0 and actor.is_in_group("map_fighters"):
			actor.get_parent().hero_attacked(progress.teams[target],target.position,actor)
	elif target.has_method("is_structure"):
		dealt = target.take_damage(damage,true,penetration,actor)
	else:
		dealt = target.take_damage(damage)
	if dealt > 0 and (token == -1 or generation == token):
		var arena = actor.get_parent()
		var seen: bool = target.is_visible_in_tree()
		if arena.has_method("team_sees") and actor.is_in_group("map_fighters"):
			seen = arena.team_sees(progress.teams[actor],target.position)
		if seen:
			get_parent().hit_time = get_parent().HIT_TIME
			get_parent().queue_redraw()
		var drain: float = inventory.value("soul_eater" if magic else "bloodfang")
		if target.ticks>0:
			drain += inventory.value("bloody_fangs")
		if not magic and hp*2<maximum:
			drain += inventory.value("vamp_ammo")
		if moon():
			drain += hero.ultimate.drain
		lifesteal += dealt * drain
		_heal(int(lifesteal))
		lifesteal -= int(lifesteal)
	return dealt

func _hit(target, damage: int, owner_profile: HeroDefinition, token: int, special: bool, origin := Vector2.ZERO,pierce := 0.0) -> void:
	if not special and target.has_method("accepts_basic") and not target.accepts_basic(origin,actor):
		feedback.emit("Entre no alcance da torre para acertar o ataque básico")
		return
	if owner_profile.kit == Kit.PHANTOM and generation == token:
		if marked and marked.get_ref() == target:
			damage = roundi(damage*(1.0+owner_profile.passive_bonus))
			marked = null
		else:
			marked = weakref(target)
	if not special and owner_profile.kit==Kit.MEDUSA and generation==token:
		damage = roundi(damage*(1+hero.passive_bonus*extra.myths.stacks(target)))
	var dealt: int = _deal(target,damage,special,null,token,pierce)
	if dealt <= 0:
		return
	if not special and generation == token:
		extra.basic_hit(self,target)
	if progress and not special and generation == token:
		_heal(roundi(dealt * progress.talent(0)))
	if owner_profile.kit == Kit.SACI and special:
		target.velocity.y = -owner_profile.skill_a.impulse
		target.stun = _control(owner_profile.skill_a.duration+inventory.value("cyber_cap"),target)
	if owner_profile.kit == Kit.VESPER and generation == token:
		_heal(roundi(dealt * owner_profile.passive_bonus))
	if owner_profile.kit == Kit.ANKH:
		if target.is_in_group("duelists"):
			var enemy = target.get_node("Combat/Skills")
			enemy.curse = owner_profile.skill_a.duration
			enemy.healing_loss = owner_profile.passive_bonus
		if special:
			target.restrain(_control(owner_profile.skill_a.duration,target),0)

func health_cost(skill: AbilityDefinition) -> int:
	return roundi(skill.cost*(1.0-inventory.value("stable_pact")))

# Apenas o último toque perto do fim da recarga fica pendente.
# O próprio cast revalida custo, alvo e restrições quando a habilidade fica pronta.
func request_cast(slot: int, aim: Vector2) -> void:
	if slot<0 or slot>=slots.size() or aim.is_zero_approx():
		return
	var left: float = cooldowns.get(slots[slot],0.0)
	if left>0 and left<=input_grace and hp>health_cost(slots[slot]) and silence<=0 and (slot!=2 or current_level()>=12):
		pending_slot = slot
		pending_aim = aim
		return
	# Uma tentativa rejeitada não deve apagar outro comando já antecipado.
	if cast(slot,aim):
		pending_slot = -1

func _resolve_pending() -> void:
	if pending_slot<0:
		return
	if hp<=0 or silence>0 or (actor.has_method("can_act") and not actor.can_act()):
		pending_slot = -1
		return
	var left: float = cooldowns.get(slots[pending_slot],0.0)
	if left>input_grace:
		pending_slot = -1
	elif left<=0:
		var slot := pending_slot
		pending_slot = -1
		cast(slot,pending_aim)

func _visible_target(target: Node2D) -> bool:
	var world = actor.get_parent()
	if world.has_method("team_sees"):
		return world.team_sees(world.progress.teams[actor],target.position)
	return not world.has_method("sees") or world.sees(actor.position,target.position)

func possession_candidate(aim: Vector2) -> Node2D:
	var best: Node2D
	var score := -INF
	for target in _targets(global_position,hero.skill_b.reach):
		if not target.has_method("can_possess") or not target.can_possess(actor) or not _visible_target(target):
			continue
		var offset: Vector2 = target.global_position-global_position
		var alignment := aim.dot(offset.normalized())
		if not best or alignment>score or (is_equal_approx(alignment,score) and offset.length_squared()<global_position.distance_squared_to(best.global_position)):
			best = target
			score = alignment
	return best

func _rift_point(aim: Vector2,skill: AbilityDefinition) -> Vector2:
	var end := global_position+aim*skill.reach
	var ray := PhysicsRayQueryParameters2D.create(global_position,end,1 | 8 | 32,[actor.get_rid()])
	var hit := get_world_2d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		end = hit.position-aim*minf(2,global_position.distance_to(hit.position))
	# A fenda para no primeiro inimigo visível na linha, de qualquer equipe.
	var depth := global_position.distance_to(end)
	for target in _targets(global_position,skill.reach):
		var offset: Vector2 = target.global_position-global_position
		var along := aim.dot(offset)
		if along>=0 and along<depth and absf(aim.cross(offset))<=skill.area_radius*0.33 and _visible_target(target):
			depth = along
	return global_position+aim*depth

func grip_candidate() -> Node2D:
	var closest: Node2D
	var best := INF
	for target in _targets(global_position,hero.skill_b.reach+inventory.value("magnet")):
		if (target.has_method("is_structure") and target.is_structure()) or not _visible_target(target):
			continue
		var distance := global_position.distance_squared_to(target.global_position)
		if distance < best:
			best = distance
			closest = target
	return closest

func cast(slot: int, aim: Vector2) -> bool:
	if slot < 0 or slot >= slots.size() or aim.is_zero_approx():
		return false
	var skill := slots[slot]
	if silence > 0:
		feedback.emit("Silenciado")
		return false
	if slot == 2 and hero.kit == Kit.FRANK and not actor.is_on_floor():
		feedback.emit("Frank precisa estar no chão")
		return false
	if slot == 2 and current_level() < 12:
		feedback.emit("Ultimate disponível no nível 12")
		return false
	var cost := health_cost(skill)
	if cooldowns.get(skill, 0.0) > 0 or hp <= cost:
		if cooldowns.get(skill, 0.0) > 0:
			feedback.emit("%s • recarga %.1f s" % [skill.title, cooldowns[skill]])
		else:
			feedback.emit("%s exige mais de %d de vida" % [skill.title,cost])
		return false
	var grip: Node2D
	if slot==1 and hero.kit==Kit.FRANK:
		grip = grip_candidate()
		if not grip:
			feedback.emit("Magnetic Grip • aproxime-se de um inimigo")
			return false
	if slot == 1 and hero.kit == Kit.PHANTOM:
		var victim = possession_candidate(aim.normalized())
		if not victim or not victim.possess(skill.duration,actor):
			feedback.emit("Possession exige uma tropa inimiga visível e próxima")
			return false
	feedback.emit(["Q / LB", "E / RB", "Espaço / Y"][slot] + "   •   " + skill.title)
	casted.emit()
	hp -= cost
	var discount: float = progress.talent(2) if progress else 0.0
	if slot != 2:
		discount += inventory.value("time_rift")+inventory.value("escape")
	cooldowns[skill] = skill.cooldown * (1.0 - minf(discount,EQUIPMENT.cooldown_cap))
	aim = aim.normalized()
	if hero.kit>=Kit.BANSHEE:
		extra.cast(self,slot,aim)
		return true
	match slot:
		0: _first(skill, aim)
		1: _second(skill,grip)
		2:
			if hero.kit in [Kit.PHANTOM,Kit.ANKH]:
				ultimate = skill.duration
				for target in _targets(global_position,skill.reach):
					if _deal(target,skill.damage,true,skill) <= 0:
						continue
					if hero.kit == Kit.ANKH:
						target.stun = _control(skill.duration,target)
					elif target.is_in_group("duelists"):
						target.get_node("Combat/Skills").silence = _control(skill.duration,target)
					elif target.has_method("interrupt_spell"):
						target.interrupt_spell(skill.duration)
				return true
			if hero.kit == Kit.FRANK:
				var wave := preload("res://scripts/systems/shockwave.gd").new()
				actor.get_parent().add_child(wave)
				var shock := skill.duplicate() as AbilityDefinition
				shock.duration += inventory.value("seismic")
				wave.launch(actor, aim, shock, roundi(skill.damage * _power()), _deal, _control)
				return true
			ultimate = skill.duration
			pulse = 0
			center = global_position
			if hero.kit == Kit.SACI:
				hurricane_dir = aim.normalized() if not aim.is_zero_approx() else Vector2.RIGHT
				center = global_position + hurricane_dir * 44.0
				hurricane_hits.clear()
	return true

func _first(skill: AbilityDefinition, aim: Vector2) -> void:
	var flash := preload("res://scripts/q_effect.gd").new()
	actor.get_parent().add_child(flash)
	flash.start(actor, hero, aim)
	match hero.kit:
		Kit.LYCAN:
			rush_origin = global_position
			rush_last = rush_origin
			rush_direction = aim
			rushing = skill.reach / skill.speed + get_physics_process_delta_time() * 2
			actor.dash = rush_direction * minf(skill.speed,skill.reach/get_physics_process_delta_time())
			for body in get_tree().get_nodes_in_group("training_targets"):
				if body == actor or not (actor.collision_mask & body.collision_layer):
					continue
				if actor.is_in_group("duelists") and actor.collision_layer == body.collision_layer:
					continue
				actor.add_collision_exception_with(body)
				rush_exceptions.append(body)
		Kit.FRANK:
			var power := _power()
			var targets := _targets(global_position, skill.reach)
			if targets.is_empty():
				feedback.emit("Thunder Slam • nenhum alvo próximo")
			for target in targets:
				target.velocity.y = -skill.impulse
				if inventory.value("heavy_impact")>0:
					target.set_meta("armor_loss",inventory.value("heavy_impact"))
					target.set_meta("armor_until",Engine.get_physics_frames()+roundi(inventory.secondary("heavy_impact")*Engine.physics_ticks_per_second))
				_deal(target,roundi(skill.damage * power))
		Kit.PHANTOM:
			rift_center = _rift_point(aim,skill)
			rift_time = skill.duration
			rift_tick = 0
		Kit.VESPER, Kit.SACI, Kit.ANKH:
			var shot := preload("res://scripts/systems/strike.gd").new()
			actor.get_parent().add_child(shot)
			var impact := _hit.bind(skill.damage, hero, generation, true)
			if hero.kit == Kit.VESPER:
				var count := [0]
				var owner_profile := hero
				var token := generation
				var bonus: float = inventory.value("crimson_spear")
				impact = func(victim):
					if victim.has_method("is_structure") and victim.is_structure():
						return
					_hit(victim,roundi(skill.damage*(1+count[0]*bonus)),owner_profile,token,true)
					count[0] += 1
			shot.launch(actor, aim, hero, impact, skill, hero.kit == Kit.VESPER)

func _second(skill: AbilityDefinition,grip: Node2D) -> void:
	buff = skill.duration + inventory.value("turbo")
	if hero.kit == Kit.ANKH:
		_apply_blessing(skill)
		for ally in get_tree().get_nodes_in_group("duelists"):
			if ally != actor and ally.hp>0 and ally.collision_layer == actor.collision_layer and global_position.distance_to(ally.position) <= skill.reach:
				ally.get_node("Combat/Skills")._apply_blessing(skill)
	if hero.kit == Kit.LYCAN:
		for target in _targets(global_position, skill.reach):
			target.weakened = skill.duration
			target.reduction = skill.bonus
	elif hero.kit == Kit.FRANK:
		grab_target = grip
		grab_time = _control(skill.duration,grip)
		grab_tick = 0.0
		grab_power = _power()
		feedback.emit("Magnetic Grip • choque!")

func _apply_blessing(skill: AbilityDefinition) -> void:
	# A bênção não substitui uma proteção mais forte nem acumula escudos.
	if shield>skill.damage and shield_time>0:
		return
	shield_time = maxf(shield_time,skill.duration) if shield==skill.damage else skill.duration
	shield = skill.damage

func _tick_ultimate() -> void:
	if hero.kit>=Kit.BANSHEE:
		extra.pulse(self)
		return
	if hero.kit in [Kit.ANKH,Kit.PHANTOM]:
		return
	var skill := hero.ultimate
	if hero.kit == Kit.LYCAN:
		return
	if hero.kit != Kit.SACI:
		center = global_position
	var power := _power()
	for target in _targets(center, skill.reach+inventory.value("night_swarm")):
		var lost: int = _deal(target,roundi(skill.periodic_damage * power),true,skill)
		if lost <= 0:
			continue
		if hero.kit == Kit.VESPER:
			_heal(roundi(lost * skill.bonus))
		elif hero.kit == Kit.SACI:
			if not hurricane_hits.has(target):
				hurricane_hits.append(target)
			target.pull(target.global_position + hurricane_dir * skill.impulse, skill.impulse, skill.interval)

func _physics_process(delta: float) -> void:
	effect_time += delta
	auras.refresh(self,delta)
	actor.wings = inventory.value("polymer_wings")
	actor.walk_bonus = inventory.value("ghoststep")
	inventory.last_stand = maxf(0,inventory.last_stand-delta)
	if hp > 0 and hp < maximum and inventory.value("reanimator") > 0:
		inventory.regen += maximum * inventory.value("reanimator") * delta
		_heal(int(inventory.regen))
		inventory.regen -= int(inventory.regen)
	else:
		inventory.regen = 0
	curse = maxf(0,curse-delta)
	silence = maxf(0,silence-delta)
	shield_time -= delta
	if shield_time <= 0:
		shield = 0
	if rift_time > 0:
		rift_time -= delta
		rift_tick -= delta
		if rift_tick <= 0:
			rift_tick += hero.skill_a.interval
			for target in _targets(rift_center,hero.skill_a.area_radius):
				_deal(target,hero.skill_a.periodic_damage)
	for skill in cooldowns:
		cooldowns[skill] = maxf(0, cooldowns[skill] - delta)
	_resolve_pending()
	buff = maxf(0, buff - delta)
	if ultimate > 0:
		if hero.kit == Kit.SACI:
			center += hurricane_dir * hero.ultimate.speed * delta
		if pulse <= 0:
			_tick_ultimate()
			pulse += hero.ultimate.interval
		pulse -= delta
		ultimate = maxf(0, ultimate - delta)
		if ultimate <= 0 and hero.kit == Kit.SACI:
			for target in hurricane_hits:
				if is_instance_valid(target) and target.hp > 0:
					var dur := _control(2.5, target)
					if target.has_method("apply_slow"):
						target.apply_slow(dur, hero.ultimate.bonus+inventory.value("cutting_wind"))
					elif target.is_in_group("duelists"):
						var target_skills = target.get_node("Combat/Skills")
						target_skills.slow_time = maxf(target_skills.slow_time, dur)
						target_skills.slow_amount = maxf(target_skills.slow_amount, hero.ultimate.bonus+inventory.value("cutting_wind"))
			hurricane_hits.clear()
	extra.step(self,delta)
	if not actor.dash.is_zero_approx():
		_rush_step(delta)
	if grab_time>0 and not is_instance_valid(grab_target):
		grab_time = 0
	if is_instance_valid(grab_target) and grab_time > 0.0:
		if grab_target.hp <= 0 or hp <= 0:
			grab_target = null
			grab_time = 0.0
		else:
			var facing := signf(get_parent().aim.x) if absf(get_parent().aim.x) > 0.1 else 1.0
			var anchor := global_position + Vector2(facing*42.0,-6.0)
			var path := PhysicsRayQueryParameters2D.create(global_position,anchor,1|8|32,[actor.get_rid(),grab_target.get_rid()])
			if not get_world_2d().direct_space_state.intersect_ray(path).is_empty():
				grab_time = 0
				grab_target = null
				return
			grab_target.global_position = anchor
			grab_target.velocity = Vector2.ZERO
			grab_target.stun = maxf(grab_target.stun, 0.12)
			if grab_tick <= 0.00001:
				grab_tick += hero.skill_b.interval
				_deal(grab_target, roundi(hero.skill_b.periodic_damage * grab_power))
			grab_tick -= delta
			grab_time -= delta
			if grab_time <= 0.00001:
				var throw_dir: Vector2 = get_parent().aim.normalized() if not get_parent().aim.is_zero_approx() else Vector2(facing, -0.2).normalized()
				grab_target.pull(grab_target.global_position + throw_dir * hero.skill_b.impulse * 0.45, hero.skill_b.impulse, 0.35)
				grab_target = null
				grab_time = 0.0
	slow_time = maxf(0.0, slow_time - delta)
	if slow_time <= 0.0:
		slow_amount = 0.0
	actor.speed_factor = 1.0 - slow_amount
	if hero.kit==Kit.TAURUS and actor.is_on_floor() and absf(actor.velocity.x)>10:
		charge = minf(1,charge+absf(actor.velocity.x)*delta/hero.passive_distance)
	if hero.kit in [Kit.SACI,Kit.JACK]:
		var threshold: float = inventory.value("fast_breath") if inventory.value("fast_breath")>0 else hero.passive_distance
		charge = minf(1, charge + previous.distance_to(global_position) / threshold)
		if buff > 0:
			actor.speed_factor += hero.skill_b.bonus+inventory.secondary("turbo")
			if hero.kit == Kit.SACI:
				for target in _targets(global_position, 52.0):
					if target.has_method("is_structure") and target.is_structure():
						continue
					var dur := _control(0.6, target)
					if target.has_method("apply_slow"):
						target.apply_slow(dur, 0.20)
					elif target.is_in_group("duelists"):
						var target_skills = target.get_node("Combat/Skills")
						target_skills.slow_time = maxf(target_skills.slow_time, dur)
						target_skills.slow_amount = maxf(target_skills.slow_amount, 0.20)
	elif hero.kit == Kit.LYCAN:
		for target in _targets(global_position, hero.passive_distance+inventory.value("neon_collar")):
			if target.visible and target.hp < target.max_hp and actor.velocity.x * (target.global_position.x - global_position.x) > 0:
				actor.speed_factor += hero.passive_bonus
				break
	previous = global_position
	queue_redraw()

const Ink = preload("res://scripts/battle_ink.gd")

func _draw() -> void:
	accent.hide()
	current_wind.hide()
	if hero and fx_settings.detail>0 and not fx_settings.reduced_motion:
		if ultimate>0:
			var origin := to_local(center) if hero.kit==Kit.SACI else Vector2.ZERO
			var extent := hero.ultimate.reach
			if hero.kit==Kit.VESPER:
				extent += inventory.value("night_swarm")
			elif hero.kit in [Kit.LYCAN,Kit.JACK,Kit.TAURUS]:
				extent = 46.0
			if hero.kit not in [Kit.SACI,Kit.YETI,Kit.BOITATA]:
				Ink.field(self,origin,extent,hero.kit,hero.color,effect_time,fx_settings.detail)
		if buff>0 and hero.kit==Kit.LYCAN:
			var age := hero.skill_b.duration+inventory.value("turbo")-buff
			if age>=0 and age<0.4:
				var reach := hero.skill_b.reach
				for i in 2:
					var f := clampf(age*3-i*0.22,0,1)
					draw_arc(Vector2.ZERO,reach*f,0,TAU,48,Color(hero.color,1-f),3,true)
		if grab_time>0 and is_instance_valid(grab_target):
			var target := to_local(grab_target.global_position)
			var bolt := PackedVector2Array()
			for j in 9:
				var offset := sin(j*5+effect_time*65)*sin(PI*j/8)*7
				bolt.append(target*j/8+target.normalized().orthogonal()*offset)
			draw_polyline(bolt,Color(hero.color,0.55),6,true)
			draw_polyline(bolt,Color.WHITE,1.6,true)
	var t := effect_time
	var aura_colors := [Color("ffbe4f"), Color("67d4ff"), Color("ff6b8a")]
	for i in 3:
		var id = auras.IDS[i]
		if inventory.value(id)>0:
			var intensity := 0.9 if auras.bonus(self,id)>inventory.value(id) else 0.5
			var r := 42.0 + i * 7.0
			draw_set_transform(Vector2.ZERO, t * (0.9 if i % 2 == 0 else -0.7))
			draw_texture_rect(SHOP_AURA_ART, Rect2(-r, -r, r * 2.0, r * 2.0), false, Color(aura_colors[i], intensity))
			draw_set_transform(Vector2.ZERO)
	var vis := actor.get_node_or_null("Visual")
	var face := signf(vis.scale.x) if vis and absf(vis.scale.x) > 0.01 else 1.0
	if hero and hero.kit == Kit.VESPER:
		if buff > 0.0:
			var f := int(t * 14.0) % 8
			var c := VESPER_E_ART.get_size() / Vector2(4.0, 2.0)
			var reg := Rect2(Vector2((f % 4) * c.x, (f / 4) * c.y), c)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1.0))
			draw_texture_rect_region(VESPER_E_ART, Rect2(-66, -62, 132, 124), reg, Color(1, 1, 1, 0.9))
			draw_set_transform(Vector2.ZERO)
		if ultimate > 0.0:
			var uf := int(t * 10.0) % 12
			var uc := VESPER_ULT_ART.get_size() / Vector2(4.0, 3.0)
			var ureg := Rect2(Vector2((uf % 4) * uc.x, (uf / 4) * uc.y), uc)
			var ur: float = maxf(hero.ultimate.reach + inventory.value("night_swarm"), 84.0) * 1.25
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1.0))
			draw_texture_rect_region(VESPER_ULT_ART, Rect2(-ur, -ur, ur * 2.0, ur * 2.0), ureg, Color(1, 1, 1, 0.85))
			draw_set_transform(Vector2.ZERO)
	if hero and hero.kit == Kit.LYCAN:
		if rushing > 0.0 or not actor.dash.is_zero_approx():
			var qf := int(t * 18.0) % 8
			var qc := LYCAN_Q_ART.get_size() / Vector2(4.0, 2.0)
			var qreg := Rect2(Vector2((qf % 4) * qc.x, (qf / 4) * qc.y), qc)
			draw_set_transform(Vector2.ZERO, rush_direction.angle())
			draw_texture_rect_region(LYCAN_Q_ART, Rect2(-64, -48, 128, 96), qreg, Color(1, 1, 1, 0.95))
			draw_set_transform(Vector2.ZERO)
		if moon():
			var lf := int(t * 14.0) % 12
			var lc := LYCAN_ULT_ART.get_size() / Vector2(4.0, 3.0)
			var lreg := Rect2(Vector2((lf % 4) * lc.x, (lf / 4) * lc.y), lc)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1.0))
			draw_texture_rect_region(LYCAN_ULT_ART, Rect2(-72, -82, 144, 144), lreg, Color(1, 1, 1, 0.92))
			draw_set_transform(Vector2.ZERO)
	if hero and hero.kit == Kit.SACI and fx_settings.detail > 0 and not fx_settings.reduced_motion:
		if buff > 0:
			current_wind.paint(Layer.VORTEX,Vector2(0,16),Vector2(104,42),0,t,Color("77ffda"),Color("357aff"))
		if ultimate > 0:
			accent.paint(Layer.WIND,to_local(center)+Vector2(0,-24),Vector2(116,134),0,t,Color("58f7ec"),Color("5d42ff"))
	if hero and hero.kit == Kit.FRANK and is_instance_valid(grab_target) and grab_time > 0.0:
		var ff := int(t * 16.0) % 8
		var fc := FRANK_VFX_ART.get_size() / Vector2(4.0, 2.0)
		var freg := Rect2(Vector2((ff % 4) * fc.x, (ff / 4) * fc.y), fc)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(face, 1.0))
		draw_texture_rect_region(FRANK_VFX_ART, Rect2(-18, -46, 98, 86), freg, Color(1, 1, 1, 0.92))
		draw_set_transform(Vector2.ZERO)
	if rift_time > 0:
		var origin := to_local(rift_center)
		var r := hero.skill_a.area_radius
		var remaining := clampf(rift_time/hero.skill_a.duration,0,1)
		draw_circle(origin,r,Color(hero.color,0.18))
		if fx_settings.detail>0:
			var turn := 0.0 if fx_settings.reduced_motion else remaining*TAU
			FX.stamp(self,FX.vortex,origin,r,Color(hero.color,0.68),turn)
			if fx_settings.detail==2:
				FX.stamp(self,FX.seal,origin,r*0.85,Color(hero.color.lightened(0.35),0.45),-turn*0.5)
		draw_arc(origin,r,0,TAU,56,Color(hero.color,0.65),2,true)
		draw_arc(origin,r-3,-PI/2,TAU*remaining-PI/2,56,Color("f1dfff"),2,true)
		for i in 4:
			var axis := Vector2.from_angle(i*PI/2)
			draw_line(origin+axis*(r-8),origin+axis*r,hero.color,3,true)
	var wave_age := (effect_time-shield_event)/0.28
	if shield_event>=0 and wave_age>=0 and wave_age<1 and hp>0 and fx_settings.detail>0 and not fx_settings.reduced_motion:
		var wave_radius := 30+wave_age*18 if shield_break else 30+14*pow(1-wave_age,2)
		for i in 6:
			var arc := i*TAU/6+wave_age*0.25
			var gap := 0.08+wave_age*0.34 if shield_break else 0.1
			draw_arc(Vector2.ZERO,wave_radius,arc+gap,arc+TAU/6-gap,9,Color("ffeabb",1-wave_age),2.5,true)
			if shield_break and fx_settings.detail==2:
				var dir := Vector2.from_angle(arc)
				draw_line(dir*wave_radius,dir*(wave_radius+6),Color("ffbf54",1-wave_age),2,true)
	if shield > 0:
		var gold := Color("ffda81")
		draw_circle(Vector2.ZERO,30,Color(gold,0.11))
		if fx_settings.detail>0:
			FX.stamp(self,FX.seal,Vector2.ZERO,33,Color(gold,0.4))
		draw_arc(Vector2.ZERO,29,0,TAU,48,Color(gold,0.26),5,true)
		for i in 6:
			var angle := i*TAU/6
			draw_arc(Vector2.ZERO,30,angle+0.06,angle+TAU/6-0.06,10,gold,1.6,true)
			draw_circle(Vector2.RIGHT.rotated(angle)*30,1.5,Color.WHITE)
		draw_arc(Vector2.ZERO,25,-2.65,-1.85,12,Color.WHITE,2,true)
	if buff > 0 or rushing > 0:
		draw_arc(Vector2.ZERO, 32, 0, TAU, 40, hero.color, 2)
	if hero.kit>=Kit.BANSHEE:
		extra.paint(self)
		return
	if ultimate <= 0:
		return
	var offset := to_local(center) if hero.kit == Kit.SACI else Vector2.ZERO
	var radius := 40.0 if hero.kit == Kit.LYCAN else hero.ultimate.reach+inventory.value("night_swarm")
	draw_circle(offset, radius, Color(hero.color, 0.09))
	draw_arc(offset, radius, 0, TAU, 80, hero.color, 2)
	if hero.kit == Kit.VESPER:
		if fx_settings.reduced_motion or fx_settings.detail==0:
			return
		for i in 8:
			var p := Vector2.from_angle(i * TAU / 8 + ultimate * 3) * radius * (0.45 + (i % 3) * 0.2)
			var flap := sin(t*20+i)*6
			draw_colored_polygon(PackedVector2Array([p+Vector2(-9,flap-3),p+Vector2(0,-2),p+Vector2(9,flap-3),p+Vector2(4,3),p+Vector2(0,6),p+Vector2(-4,3)]),hero.color)
