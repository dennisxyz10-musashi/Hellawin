extends Node2D

const MAX_BASIC_REACH := 310.0
const VESPER_Q_ART = preload("res://assets/art/vesper_q.png")
const VESPER_ATK_ART = preload("res://assets/art/vesper_attack.png")
const LYCAN_ATK_ART = preload("res://assets/art/lycan_attack.png")
const SACI_VFX_ART = preload("res://assets/art/saci_vfx.png")
const FRANK_VFX_ART = preload("res://assets/art/frank_vfx.png")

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
var effect_time := 0.0
var fade_left := 0.09

static func basic_reach(actor: Node, definition: HeroDefinition) -> float:
	var limit := MAX_BASIC_REACH
	var scene := actor.get_tree().current_scene
	if scene and scene.get("rules")!=null and scene.rules.get("tower_range")!=null:
		limit = float(scene.rules.tower_range)
	var reach := minf(definition.reach,limit)
	if actor.has_node("Combat/Skills"):
		reach += actor.get_node("Combat/Skills").inventory.value("twilight")
	return reach

func launch(actor: PhysicsBody2D, aim: Vector2, definition: HeroDefinition,
		on_hit: Callable, skill: AbilityDefinition = null, piercing := false) -> void:
	set_meta("caster",actor.global_position)
	excluded.append(actor.get_rid())
	if actor.is_in_group("duelists"):
		mask = 1 | (64 if actor.collision_layer == 4 else 4)
		if actor.is_in_group("map_fighters"):
			mask |= 128 | 8 | 32
	impact = on_hit
	pierces = piercing
	tornado = skill != null and definition.kit == HeroDefinition.Kit.SACI
	global_position = actor.global_position
	direction = aim
	stats = definition
	distance_left = skill.effective_reach() if skill else stats.reach
	if not skill:
		distance_left = basic_reach(actor,definition)
	speed = skill.speed if skill else stats.projectile_speed
	if speed == 0.0:
		_advance(distance_left)

func _physics_process(delta: float) -> void:
	effect_time += delta
	if distance_left > 0.0:
		_advance(minf(distance_left, speed * delta))
	else:
		# A pausa por desconexão também congela o fim da animação.
		fade_left -= delta
		if fade_left <= 0:
			queue_free()
		else:
			queue_redraw()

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

func _draw() -> void:
	if speed>0 and not tornado and not get_node("/root/Music").reduced_motion:
		var tint := Color(stats.color,0.24)
		for i in 4:
			var offset := -direction*(9+i*8)+direction.orthogonal()*sin(effect_time*31+i)*3
			draw_circle(offset,6.0-i,tint)
		draw_circle(Vector2.ZERO,10,Color(stats.color,0.18))
	if tornado:
		var frame := int(effect_time * 1000.0 / 55) % 8
		var cell := SACI_VFX_ART.get_size() / Vector2(4.0, 2.0)
		var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
		draw_set_transform(Vector2.ZERO, direction.angle())
		draw_texture_rect_region(SACI_VFX_ART, Rect2(-46, -42, 92, 84), region)
		draw_set_transform(Vector2.ZERO)
	elif pierces:
		if stats.kit == HeroDefinition.Kit.VESPER:
			var frame := int(effect_time * 1000.0 / 65) % 8
			var cell := VESPER_Q_ART.get_size() / Vector2(4.0, 2.0)
			var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
			draw_set_transform(Vector2.ZERO, direction.angle())
			draw_texture_rect_region(VESPER_Q_ART, Rect2(-52, -28, 72, 56), region)
			draw_set_transform(Vector2.ZERO)
		else:
			var side := direction.orthogonal() * 10
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO, -direction * 35 + side,
				-direction * 95, -direction * 35 - side]), stats.color)
			draw_line(-direction * 75, Vector2.ZERO, Color.WHITE, 4)
	elif speed > 0.0:
		if stats.kit == HeroDefinition.Kit.VESPER:
			var frame := int(effect_time * 1000.0 / 55) % 8
			var cell := VESPER_ATK_ART.get_size() / Vector2(4.0, 2.0)
			var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
			draw_set_transform(Vector2.ZERO, direction.angle())
			draw_texture_rect_region(VESPER_ATK_ART, Rect2(-32, -16, 42, 32), region)
			draw_set_transform(Vector2.ZERO)
		elif stats.kit == HeroDefinition.Kit.MEDUSA:
			var wing := direction.orthogonal()*5
			draw_line(-direction*30,Vector2.ZERO,Color("fcda87"),2,true)
			draw_colored_polygon(PackedVector2Array([direction*7,-direction*6+wing,-direction*6-wing]),stats.color)
			for i in 3:
				draw_line(-direction*(17+i*4),-direction*(22+i*4)+wing,stats.color,2,true)
		elif stats.kit == HeroDefinition.Kit.BOITATA:
			for i in 6:
				draw_circle(-direction*i*5,9-i,Color(stats.color,0.88-i*0.12))
			draw_circle(Vector2.ZERO,5,Color("80ffe1"))
		elif stats.kit == HeroDefinition.Kit.SACI:
			var frame := int(effect_time * 1000.0 / 50) % 8
			var cell := SACI_VFX_ART.get_size() / Vector2(4.0, 2.0)
			var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
			draw_set_transform(Vector2.ZERO, direction.angle())
			draw_texture_rect_region(SACI_VFX_ART, Rect2(-34, -20, 48, 40), region)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_line(-direction * 16, Vector2.ZERO, stats.color, 5.0)
			draw_circle(Vector2.ZERO, 4.0, Color.WHITE)
	else:
		if stats.kit == HeroDefinition.Kit.LYCAN:
			var frame := int(effect_time * 1000.0 / 45) % 8
			var cell := LYCAN_ATK_ART.get_size() / Vector2(4.0, 2.0)
			var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
			draw_set_transform(Vector2.ZERO, direction.angle())
			draw_texture_rect_region(LYCAN_ATK_ART, Rect2(4, -34, 78, 68), region)
			draw_set_transform(Vector2.ZERO)
		elif stats.kit == HeroDefinition.Kit.FRANK:
			var frame := int(effect_time * 1000.0 / 45) % 8
			var cell := FRANK_VFX_ART.get_size() / Vector2(4.0, 2.0)
			var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
			draw_set_transform(Vector2.ZERO, direction.angle())
			draw_texture_rect_region(FRANK_VFX_ART, Rect2(4, -38, 86, 76), region)
			draw_set_transform(Vector2.ZERO)
		elif stats.kit == HeroDefinition.Kit.JACK:
			var angle := direction.angle()
			var r := maxf(36.0, end.length() * 0.72)
			draw_arc(direction * 14.0, r, angle - 0.85, angle + 0.85, 18, Color("ff4d1a"), 11.0)
			draw_arc(direction * 14.0, r - 3.0, angle - 0.72, angle + 0.72, 16, Color("ffbe33"), 6.0)
			draw_arc(direction * 14.0, r - 5.0, angle - 0.55, angle + 0.55, 14, Color("fff7c2"), 2.5)
		else:
			var f := clampf(fade_left/0.09,0,1)
			var angle := direction.angle()
			var length := maxf(12,end.length())
			for i in 3:
				draw_arc(Vector2.ZERO,length-4*i,angle-0.64*f,angle+0.64*f,22,Color(stats.color,0.8*f/(i+1)),3,true)
			draw_line(direction*12,end,Color(stats.color,f),4,true)
			draw_circle(end,3*f,Color.WHITE)
