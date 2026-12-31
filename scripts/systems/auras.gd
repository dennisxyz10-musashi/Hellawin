extends RefCounted

const RULES = preload("res://data/rules/equipment.tres")
const IDS := [&"warbeat", &"soulkeeper", &"hellbanner"]
var nearby := {}
var remaining := 0.0

func refresh(source, delta: float) -> void:
	remaining -= delta
	if remaining > 0:
		return
	var elapsed: float = RULES.aura_interval - remaining
	remaining = RULES.aura_interval
	for other in nearby.keys():
		if not is_instance_valid(other) or other.hp <= 0 or source.hp <= 0:
			nearby.erase(other)
			continue
		nearby[other] -= elapsed
		if nearby[other] <= 0:
			nearby.erase(other)
	if source.hp <= 0:
		return
	for ally in source.get_tree().get_nodes_in_group("hero_skills"):
		if ally == source or ally.hp <= 0 or ally.actor.collision_layer != source.actor.collision_layer:
			continue
		if source.global_position.distance_to(ally.global_position) <= RULES.aura_radius:
			nearby[ally] = RULES.aura_grace

func bonus(owner, id: StringName) -> float:
	if owner.hp <= 0:
		return 0
	var own: float = owner.inventory.value(id)
	for ally in nearby:
		if is_instance_valid(ally) and ally.hp > 0 and (own > 0 or ally.inventory.value(id)>0):
			return RULES.team_aura
	return own

func lycan_haste(owner) -> float:
	if owner.hp > 0:
		for ally in owner.get_tree().get_nodes_in_group("hero_skills"):
			if ally != owner and ally.hp > 0 and ally.moon() and owner.actor.collision_layer == ally.actor.collision_layer:
				if owner.global_position.distance_to(ally.global_position) <= ally.hero.ultimate.reach:
					return ally.hero.ultimate.ally_haste + ally.inventory.value("pack_fury")
	return 0
