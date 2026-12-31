extends Node2D

const WINDUP := 0.16
var skill: AbilityDefinition
var damage: int
var side: float
var traveled := 0.0
var age := 0.0
var struck: Array[RID] = []
var source: RID
var stopped := false
var tail := 0.25
var deal: Callable
var control: Callable

func launch(actor: CharacterBody2D, aim: Vector2, ability: AbilityDefinition, power: int, hit: Callable, duration: Callable) -> void:
	set_meta("caster",actor.global_position)
	deal = hit
	control = duration
	skill = ability
	damage = power
	source = actor.get_rid()
	struck.append(source)
	if actor.is_in_group("duelists"):
		for ally in get_tree().get_nodes_in_group("duelists"):
			if ally != actor and ally.collision_layer == actor.collision_layer:
				struck.append(ally.get_rid())
	side = -1.0 if aim.x < 0 else 1.0
	var shape := actor.get_node("CollisionShape2D") as CollisionShape2D
	global_position = shape.global_position + Vector2.DOWN * shape.shape.get_rect().size.y * 0.5
	z_index = 4

func _physics_process(delta: float) -> void:
	age += delta
	queue_redraw()
	if age < WINDUP:
		return
	if stopped:
		tail -= delta
		if tail <= 0:
			queue_free()
		return
	var space := get_world_2d().direct_space_state
	var terrain: Array[RID] = [source]
	for target in get_tree().get_nodes_in_group("training_targets"):
		terrain.append(target.get_rid())
	var start := traveled
	var limit := minf(skill.effective_reach(), traveled + skill.speed * delta)
	# Seguir o mesmo piso em passos curtos, inclusive com física lenta.
	while traveled < limit:
		var next := minf(traveled + 4.0, limit)
		var point := global_position + Vector2(side * next, -3)
		var wall := PhysicsRayQueryParameters2D.create(
			global_position + Vector2(side * traveled, -3), point, 1 | 8 | 32, terrain)
		var floor_ray := PhysicsRayQueryParameters2D.create(point, point + Vector2.DOWN * 7, 1, terrain)
		if not space.intersect_ray(wall).is_empty() or space.intersect_ray(floor_ray).is_empty():
			stopped = true
			break
		traveled = next
	if traveled > start:
		var query := PhysicsShapeQueryParameters2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(traveled - start, skill.wave_height)
		query.shape = box
		query.transform = Transform2D(0, global_position + Vector2(side * (start + traveled) / 2, -box.size.y / 2))
		query.exclude = struck
		for hit in space.intersect_shape(query):
			var target = hit.collider
			if target.is_in_group("training_targets") and not struck.has(hit.rid):
				if target.has_method("is_structure") and target.is_structure() and not skill.damages_structures:
					continue
				struck.append(hit.rid)
				if deal.is_valid() and deal.call(target,damage,true,skill) > 0:
					target.restrain(control.call(skill.duration,target), skill.snare_radius)
	stopped = stopped or traveled >= skill.effective_reach()

func _draw() -> void:
	var green := Color(0.35, 1, 0.58, tail / 0.25)
	draw_set_transform(Vector2.ZERO, 0, Vector2(side, 1))
	if age < WINDUP + 0.22:
		var y := -100.0 * (1.0 - minf(age / WINDUP, 1.0))
		draw_rect(Rect2(6, y - 54, 46, 46), Color(0.13, 0.47, 0.32))
		for i in 4:
			draw_rect(Rect2(1 + 14 * i, y - 24, 12, 24), green)
		draw_line(Vector2(6, y - 32), Vector2(52, y - 32), Color.WHITE, 4)
	if age < WINDUP:
		return
	for i in 8:
		var x := traveled - i * 21
		if x < 0:
			break
		var h := skill.wave_height * (1.0 - i * 0.11)
		draw_colored_polygon(PackedVector2Array([Vector2(x-21,0), Vector2(x-4,-h), Vector2(x,0)]), green)
	draw_line(Vector2(maxf(0, traveled-165),-3), Vector2(traveled,-3), Color.WHITE, 5)
