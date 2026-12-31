extends Node2D

const MAX_BASIC_REACH := 310.0

var excluded: Array[RID] = []
var impact: Callable
var pierces := false
var speed: float
var mask := 1 | 4 | 8 | 32
var tornado := false
var direction: Vector2
var stats: HeroDefinition
var distance_left: float
var end := Vector2.ZERO

func launch(actor: PhysicsBody2D, aim: Vector2, definition: HeroDefinition,
		on_hit: Callable, skill: AbilityDefinition = null, piercing := false) -> void:
	excluded.append(actor.get_rid())
	if actor.is_in_group("duelists"):
		mask = 1 | (64 if actor.collision_layer == 4 else 4)
	impact = on_hit
	pierces = piercing
	tornado = skill != null and definition.kit == HeroDefinition.Kit.SACI
	global_position = actor.global_position
	direction = aim
	stats = definition
	distance_left = skill.effective_reach() if skill else stats.reach
	if not skill:
		var limit := MAX_BASIC_REACH
		var scene := get_tree().current_scene
		if scene and scene.get("rules") != null and scene.rules.get("tower_range") != null:
			limit = float(scene.rules.tower_range)
		distance_left = minf(distance_left, limit)
		# Somente a Mira da Vesper é aplicada depois do teto. A torre valida sua própria defesa.
		if actor.has_node("Combat/Skills"):
			distance_left += actor.get_node("Combat/Skills").inventory.value("twilight")
	speed = skill.speed if skill else stats.projectile_speed
	if speed == 0.0:
		_advance(distance_left)

func _physics_process(delta: float) -> void:
	if distance_left > 0.0:
		_advance(minf(distance_left, speed * delta))

func _advance(distance: float) -> void:
	# Varrer o trajeto inteiro para não saltar obstáculos entre passos de física.
	var destination := global_position + direction * distance
	distance_left -= distance
	while true:
		var ray := PhysicsRayQueryParameters2D.create(global_position, destination, mask, excluded)
		ray.hit_from_inside = true
		var hit := get_world_2d().direct_space_state.intersect_ray(ray)
		if hit.is_empty():
			break
		if hit.collider.has_method("take_damage") and impact.is_valid():
			impact.call(hit.collider)
			if pierces:
				excluded.append(hit.rid)
				continue
		destination = hit.position
		distance_left = 0.0
		break
	if speed > 0.0:
		global_position = destination
	else:
		end = destination - global_position
	queue_redraw()
	if distance_left <= 0.0:
		set_physics_process(false)
		get_tree().create_timer(0.09).timeout.connect(queue_free)

func _draw() -> void:
	if tornado:
		for i in 7:
			var angle := distance_left * 0.05 + i
			draw_arc(Vector2(0, 24 - i * 8), 6 + i * 4, angle, angle + PI * 1.6, 24, stats.color, 3)
	elif pierces:
		var side := direction.orthogonal() * 10
		draw_colored_polygon(PackedVector2Array([Vector2.ZERO, -direction * 35 + side,
			-direction * 95, -direction * 35 - side]), stats.color)
		draw_line(-direction * 75, Vector2.ZERO, Color.WHITE, 4)
	elif speed > 0.0:
		draw_line(-direction * 16, Vector2.ZERO, stats.color, 5.0)
		draw_circle(Vector2.ZERO, 4.0, Color.WHITE)
	else:
		if stats.kit == HeroDefinition.Kit.JACK:
			var angle := direction.angle()
			var r := maxf(36.0, end.length() * 0.72)
			draw_arc(direction * 14.0, r, angle - 0.85, angle + 0.85, 18, Color("ff4d1a"), 11.0)
			draw_arc(direction * 14.0, r - 3.0, angle - 0.72, angle + 0.72, 16, Color("ffbe33"), 6.0)
			draw_arc(direction * 14.0, r - 5.0, angle - 0.55, angle + 0.55, 14, Color("fff7c2"), 2.5)
		else:
			draw_line(Vector2.ZERO, end, stats.color, 7.0)
			draw_line(Vector2.ZERO, end, Color.WHITE, 2.0)
