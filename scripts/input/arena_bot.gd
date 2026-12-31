extends Node

@export_range(0.1,1.0) var reaction := 0.42
@onready var actor = get_parent()
@onready var combat = actor.get_node("Combat")
var decision := 0.0
var axis := 0.0
var turn := 0
var fighting := 0.0

func _pick_world_target(world) -> Node2D:
	var team: int = int(actor.get_meta("bot_team", 0 if actor.collision_layer == 16 else 1))
	var defend_x: float = world.BASE_GATE + 320.0 if team == 0 else world.WIDTH - world.BASE_GATE - 320.0
	var best_def: Node2D = null
	var best_def_d := INF
	var best_farm: Node2D = null
	var best_farm_d := INF
	var candidates: Array = []
	for u in world.units:
		if is_instance_valid(u) and u.hp > 0 and u.team != team:
			candidates.append(u)
	for d in get_tree().get_nodes_in_group("duelists"):
		if is_instance_valid(d) and d != actor and d.visible and d.hp > 0 and d.collision_layer != actor.collision_layer:
			candidates.append(d)
	for enemy in candidates:
		var pos: Vector2 = enemy.position
		var dist: float = actor.position.distance_to(pos)
		var threatening: bool = (pos.x < defend_x) if team == 0 else (pos.x > defend_x)
		if threatening and dist < best_def_d:
			best_def_d = dist
			best_def = enemy
		if dist < best_farm_d:
			best_farm_d = dist
			best_farm = enemy
	return best_def if best_def != null else best_farm

func _physics_process(delta: float) -> void:
	if not actor.active or not actor.visible or actor.hp <= 0:
		return
	fighting += delta
	decision -= delta
	var jump := false
	var drop := false
	var world = actor.get_parent()
	var is_world: bool = world != null and world.get("units") != null
	if actor.can_act() and decision <= 0:
		decision = reaction
		var nearest: Node2D = null
		var distance := INF
		if is_world:
			nearest = _pick_world_target(world)
			if nearest:
				distance = actor.position.distance_to(nearest.position)
		else:
			for unit in get_tree().get_nodes_in_group("duelists"):
				if unit.hp <= 0 or unit.collision_layer == actor.collision_layer:
					continue
				var d: float = actor.position.distance_to(unit.position)
				if d < distance:
					distance = d
					nearest = unit
		if nearest:
			var offset: Vector2 = nearest.position - actor.position
			var aim := offset.normalized()
			var reach: float = combat.definition.reach
			axis = signf(offset.x) if absf(offset.x) > minf(250, reach * 0.68) else 0.0
			jump = offset.y < -65 or (actor.is_on_wall() and absf(offset.x) > reach)
			drop = offset.y > 70
			if absf(offset.y) > 75:
				axis = signf(offset.x)
			combat.command(aim, distance <= reach, false)
			if distance < minf(420, reach + 85) and fighting > 2.0:
				var slot := [0, 1, 2, 0, 1][turn % 5] as int
				if slot == 2 and fighting < 8:
					slot = 0
				if combat.definition.kit != HeroDefinition.Kit.PHANTOM or slot != 1:
					combat.get_node("Skills").cast(slot, aim)
				turn += 1
		elif is_world:
			var team: int = int(actor.get_meta("bot_team", 0))
			var lane: int = int(actor.get_meta("bot_lane", 0))
			var target_y: float = world.FLOORS[lane]
			var target_x: float = world.WIDTH * 0.65 if team == 0 else world.WIDTH * 0.35
			axis = signf(target_x - actor.position.x)
			jump = target_y < actor.position.y - 65
			drop = target_y > actor.position.y + 70
	actor.step_movement(delta, axis, jump, drop, false)
