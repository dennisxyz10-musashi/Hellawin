extends Node2D

var actor: Node2D
var profile: HeroDefinition
var direction: Vector2
var age := 0.0
var trail := Vector2.ZERO

func start(body: Node2D, hero: HeroDefinition, aim: Vector2) -> void:
	actor = body
	profile = hero
	direction = aim
	global_position = body.global_position
	z_index = 3

func _process(delta: float) -> void:
	age += delta
	if age >= 0.48:
		queue_free()
		return
	if age <= profile.skill_a.duration and is_instance_valid(actor):
		trail = to_local(actor.global_position)
	queue_redraw()

func _draw() -> void:
	var t := age / 0.48
	var tint := Color(profile.color, 1.0 - t)
	match profile.kit:
		HeroDefinition.Kit.FRANK:
			var r := profile.skill_a.reach
			draw_circle(Vector2.ZERO, r, Color(tint, tint.a * 0.14))
			draw_arc(Vector2.ZERO, r, 0, TAU, 64, tint, 3)
			for i in 12:
				var v := Vector2.from_angle(i * TAU / 12)
				draw_polyline(PackedVector2Array([v * 18, v * r * 0.6, v.rotated(0.22) * r * 0.48,
					v * r * minf(1, 0.65 + t)]), tint, 4)
		HeroDefinition.Kit.LYCAN:
			for i in [-1, 0, 1]:
				var shift: Vector2 = direction.orthogonal() * (i * 13)
				draw_line(shift - direction * 25, trail + shift + direction * 25, tint, 6)
		_:
			draw_arc(direction * 25, 12 + t * 38, 0, TAU, 32, tint, 4)
