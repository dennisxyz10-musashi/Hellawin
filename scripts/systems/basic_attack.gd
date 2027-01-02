extends Node2D

signal selected(definition: HeroDefinition)
signal recovery(seconds: float)

@export var roster: Array[HeroDefinition]
var index := 0
const HIT_TIME := 0.18
var hit_time := 0.0
var full_cycle := 0.0
var remaining := 0.0
var aim := Vector2.RIGHT
var definition: HeroDefinition:
	get:
		return roster[index]

var sweep_dir := Vector2.RIGHT
const Layer = preload("res://scripts/attack_layer.gd")
@onready var accent := Layer.new()

func _ready() -> void:
	add_child(accent)
	_select(0)

func _select(slot: int) -> void:
	index = slot
	hit_time = 0.0
	get_parent().profile = definition.movement
	$Skills.equip(definition)
	selected.emit(definition)

func _physics_process(delta: float) -> void:
	if hit_time>0:
		hit_time = maxf(0,hit_time-delta)
		queue_redraw()
	if remaining > 0.0:
		if definition.kit == HeroDefinition.Kit.TAURUS and full_cycle - remaining <= 0.22:
			queue_redraw()
		remaining = maxf(remaining - delta, 0.0)
		recovery.emit(remaining)

func command(direction: Vector2, fire: bool, cycle: bool) -> void:
	if cycle and not get_parent().is_in_group("duelists"):
		_select((index + 1) % roster.size())
	aim = direction.normalized()
	queue_redraw()
	if not fire or remaining > 0.0 or aim.is_zero_approx():
		return
	remaining = definition.cooldown / $Skills.attack_rate()
	full_cycle = remaining
	recovery.emit(remaining)
	if definition.kit==HeroDefinition.Kit.TAURUS:
		sweep_dir = aim
		var hit = $Skills.basic_impact()
		for t in $Skills._targets(global_position,definition.reach):
			if aim.dot(global_position.direction_to(t.global_position))>=0.45:
				hit.call(t)
		return
	var strike := preload("res://scripts/systems/strike.gd").new()
	get_parent().get_parent().add_child(strike)
	strike.launch(get_parent(), aim, definition, $Skills.basic_impact())

func _draw() -> void:
	accent.hide()
	if definition.kit == HeroDefinition.Kit.TAURUS and remaining > 0 and full_cycle - remaining < 0.21:
		var fraction := clampf((full_cycle-remaining)/0.21,0,1)
		var half := acos(0.45)
		var angle := sweep_dir.angle()
		var settings = get_node("/root/Music")
		if settings.detail > 0 and not settings.reduced_motion:
			accent.paint(Layer.SLASH,Vector2.ZERO,Vector2.ONE*definition.reach*2.35,angle,fraction,Color("ffb131"),Color("ee351d"))
		draw_arc(Vector2.ZERO,definition.reach,angle-half,angle+half,32,Color(definition.color,1-fraction),1.5,true)
	if get_parent().is_in_group("no_reticle"):
		return
	var target_pos := aim * 64.0
	var inp := get_node_or_null("Input")
	if inp and inp.mouse_active:
		target_pos = get_local_mouse_position()
		if target_pos.length_squared()<=inp.aim_center_radius*inp.aim_center_radius:
			target_pos = aim*38.0
	var c: Color = definition.color
	if $Skills.grab_time>0 and definition.kit==HeroDefinition.Kit.FRANK and not aim.is_zero_approx():
		# Direção de soltura. A distância final ainda depende das colisões.
		var origin := Vector2(42 if absf(aim.x)<=0.1 else 42*signf(aim.x),-6)
		var tip := origin+aim*minf(116,definition.skill_b.impulse*0.45)
		var wing := aim.orthogonal()*9
		var gold := Color("ffce75")
		draw_dashed_line(origin,tip,Color(gold,0.85),3,7)
		draw_polyline(PackedVector2Array([tip-aim*11+wing,tip,tip-aim*11-wing]),gold,3,true)
		draw_arc(origin,27,-PI/2,-PI/2+TAU*clampf($Skills.grab_time/definition.skill_b.duration,0,1),36,gold,2,true)
		return
	if not aim.is_zero_approx() and (not get_parent().is_in_group("duelists") or get_parent().is_in_group("map_fighters")):
		var distance := preload("res://scripts/systems/strike.gd").basic_reach(get_parent(),definition)
		var point := aim*distance
		var side := aim.orthogonal()
		var color := Color(c.lightened(0.35),0.86 if remaining<=0 else 0.42)
		var tip := PackedVector2Array([point-aim*7+side*6,point,point-aim*7-side*6])
		draw_polyline(tip,Color("130c22bb"),4,true)
		draw_polyline(tip,color,2,true)
		if distance>140:
			for i in 4:
				draw_circle(aim*lerpf(48,distance-18,i/4.0),1.4,Color(color,0.52))
	if inp and inp.get("pending_attack")!=null and inp.pending_attack>=Engine.get_physics_frames():
		for i in 4:
			var a := i*PI/2
			draw_arc(target_pos,20,a-0.38,a+0.38,8,Color("8cfff4"),2.4,true)
	if remaining>0 and full_cycle>0:
		draw_arc(target_pos,16,-PI*0.5,TAU*(1.0-remaining/full_cycle)-PI*0.5,32,Color("ffca74"),2,true)
	draw_arc(target_pos, 9.0, 0.0, TAU, 20, Color("100d22"), 3.5)
	draw_arc(target_pos, 9.0, 0.0, TAU, 20, c, 1.8)
	for dir in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(target_pos + dir * 5.0, target_pos + dir * 13.0, Color("100d22"), 3.0)
		draw_line(target_pos + dir * 5.0, target_pos + dir * 13.0, Color.WHITE, 1.5)
	draw_circle(target_pos, 2.0, Color.WHITE)
	if hit_time>0:
		var opacity := minf(1,hit_time*12)
		for i in 4:
			var axis := Vector2.from_angle(PI/4+i*PI/2)
			draw_line(target_pos+axis*6,target_pos+axis*14,Color("191022",opacity),4,true)
			draw_line(target_pos+axis*6,target_pos+axis*14,Color("ffe88e",opacity),2,true)
