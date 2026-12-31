extends Node

@export_range(0.1,1.0) var reaction := 0.48
@onready var actor = get_parent()
@onready var combat = actor.get_node("Combat")
var decision := 0.0
var axis := 0.0
var turn := 0
var fighting := 0.0

func _physics_process(delta: float) -> void:
	if not actor.active:
		return
	fighting += delta
	decision -= delta
	var jump := false
	var drop := false
	if actor.can_act() and decision<=0:
		decision = reaction
		var nearest
		var distance := INF
		for unit in get_tree().get_nodes_in_group("duelists"):
			if unit.hp<=0 or unit.collision_layer==actor.collision_layer:
				continue
			var d: float = actor.position.distance_to(unit.position)
			if d<distance:
				distance = d
				nearest = unit
		if nearest:
			var offset: Vector2 = nearest.position-actor.position
			var aim := offset.normalized()
			var reach: float = combat.definition.reach
			axis = signf(offset.x) if absf(offset.x)>minf(250,reach*0.68) else 0.0
			jump = offset.y < -65 or (actor.is_on_wall() and absf(offset.x)>reach)
			drop = offset.y > 70
			if absf(offset.y)>75:
				axis = signf(offset.x)
			combat.command(aim,distance<=reach,false)
			if distance<minf(420,reach+85) and fighting>2.5:
				var slot := [0,1,2,0,1][turn%5] as int
				if slot==2 and fighting<8:
					slot = 0
				if combat.definition.kit!=HeroDefinition.Kit.PHANTOM or slot!=1:
					combat.get_node("Skills").cast(slot,aim)
				turn += 1
	actor.step_movement(delta,axis,jump,drop,false)
