extends Node2D

const MAX_BASIC_REACH := 310.0
const VESPER_Q_ART = preload("res://assets/art/vesper_q.png")
const VESPER_ATK_ART = preload("res://assets/art/vesper_attack.png")
const LYCAN_ATK_ART = preload("res://assets/art/lycan_attack.png")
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
const Ink = preload("res://scripts/battle_ink.gd")
const FADE := 0.14
var fade_left := FADE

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

const Layer = preload("res://scripts/attack_layer.gd")
@onready var accent := Layer.new()

func _ready() -> void:
	add_child(accent)

func _wake(mid: Color, edge: Color) -> void:
	var side := direction.orthogonal()
	for signum in [-1,1]:
		var path := PackedVector2Array()
		for i in 17:
			var u := i / 16.0
			var wave := sin(u * 6.2 - effect_time * 19) * 7.0 * u
			path.append(-direction * u * 52 + side * (wave + signum * sin(u * PI) * 5))
		for i in 16:
			var u := i / 16.0
			draw_line(path[i], path[i+1], Color(mid.lerp(edge,u),1-u),3.8-3*u,true)

func _draw() -> void:
	accent.hide()
	var settings = get_node("/root/Music")
	var detail: int = 0 if settings.reduced_motion else settings.detail
	if speed>0 and distance_left<=0:
		if detail > 0:
			accent.paint(Layer.FLASH,Vector2.ZERO,Vector2(68,68),direction.angle(),1-fade_left/FADE,stats.color,stats.color.darkened(0.4))
		Ink.burst(self,Vector2.ZERO,stats.color,22,clampf(1-fade_left/FADE,0,1),detail)
		return
	if tornado:
		if detail > 0:
			accent.paint(Layer.WIND,Vector2(0,-6),Vector2(80,90),0,effect_time,Color("45ffd8"),Color("3562ee"))
		else:
			draw_arc(Vector2.ZERO,21,0,TAU,24,stats.color,3,true)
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
		elif detail > 0 and stats.kit == HeroDefinition.Kit.MEDUSA:
			_wake(Color("baff52"),Color("b642ff"))
			draw_set_transform(Vector2.ZERO,direction.angle())
			draw_colored_polygon(PackedVector2Array([Vector2(12,0),Vector2(-13,-8),Vector2(-6,0),Vector2(-13,8)]),Color("5ee868"))
			draw_line(Vector2(-12,0),Vector2(11,0),Color("fff0a0"),2,true)
			draw_set_transform(Vector2.ZERO)
		elif detail > 0 and stats.kit == HeroDefinition.Kit.SACI:
			_wake(Color("95fff5"),Color("3975ff"))
			accent.paint(Layer.VORTEX,Vector2.ZERO,Vector2(50,36),direction.angle(),effect_time,Color("43ffd9"),Color("176aff"))
		elif detail > 0 and stats.kit == HeroDefinition.Kit.BOITATA:
			_wake(Color("ffdb51"),Color("ff3415"))
			accent.paint(Layer.FIRE,Vector2.ZERO,Vector2(58,46),direction.angle(),0.29+0.06*sin(effect_time*27),Color("ffad24"),Color("ec2519"))
		else:
			Ink.projectile(self,direction,stats.kit,stats.color,effect_time,detail)
	else:
		if stats.kit in [HeroDefinition.Kit.LYCAN,HeroDefinition.Kit.FRANK] and detail>0:
			Ink.burst(self,end,stats.color,24,clampf(1-fade_left/FADE,0,1),detail)
		if stats.kit == HeroDefinition.Kit.LYCAN:
			var frame := clampi(int(effect_time*8/FADE),0,7)
			var cell := LYCAN_ATK_ART.get_size() / Vector2(4.0, 2.0)
			var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
			draw_set_transform(Vector2.ZERO, direction.angle())
			draw_texture_rect_region(LYCAN_ATK_ART, Rect2(4, -34, 78, 68), region)
			draw_set_transform(Vector2.ZERO)
		elif stats.kit == HeroDefinition.Kit.FRANK:
			var frame := clampi(int(effect_time*8/FADE),0,7)
			var cell := FRANK_VFX_ART.get_size() / Vector2(4.0, 2.0)
			var region := Rect2(Vector2((frame % 4) * cell.x, (frame / 4) * cell.y), cell)
			draw_set_transform(Vector2.ZERO, direction.angle())
			draw_texture_rect_region(FRANK_VFX_ART, Rect2(4, -38, 86, 76), region)
			draw_set_transform(Vector2.ZERO)
		else:
			var t := clampf(1-fade_left/FADE,0,1)
			var length := maxf(14,end.length())
			var color := stats.color
			if settings.reduced_motion:
				draw_line(Vector2.ZERO,end,Color(color,1-t),3,true)
				return
			if detail > 0 and stats.kit == HeroDefinition.Kit.CERBERUS:
				Ink.jaws(self,end,direction.angle(),t,color)
			elif detail > 0 and stats.kit == HeroDefinition.Kit.JACK:
				accent.paint(Layer.SLASH,Vector2.ZERO,Vector2.ONE*length*2.4,direction.angle(),t,Color("ffc03f"),Color("d42a11"))
				if detail == 2:
					for i in 4:
						var v := direction.rotated(-0.96+0.48*i+t*0.5)
						Ink.FX.stamp(self,Ink.FLAME,v*length,16,Color("ffa43a",1-t),v.angle()+PI/2)
			elif detail > 0 and stats.kit == HeroDefinition.Kit.YETI:
				accent.paint(Layer.SLASH,Vector2.ZERO,Vector2.ONE*length*2.4,direction.angle(),t,Color("92faff"),Color("264bff"))
			else:
				Ink.slash(self,Vector2.ZERO,direction.angle(),length,t,color)
			if detail>0:
				Ink.burst(self,end,color,22,t,detail)
			if detail>0 and stats.kit==HeroDefinition.Kit.YETI:
				for i in [-1,0,1]:
					var p: Vector2 = end+direction.orthogonal()*i*13
					Ink.FX.stamp(self,Ink.STAR,p,12,Color(color,1-t),t)
