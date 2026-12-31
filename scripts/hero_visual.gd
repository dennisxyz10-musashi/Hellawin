extends Node2D

const Kit = HeroDefinition.Kit
const SPRITES := {
	Kit.BANSHEE: [preload("res://assets/art/banshee_run.png"), Vector2i(4, 2), Rect2(-35,-42,67,67), 1, 3],
	Kit.CERBERUS: [preload("res://assets/art/cerberus_run.png"), Vector2i(4, 2), Rect2(-41,-26,78,63), 0, 3],
	Kit.JACK: [preload("res://assets/art/jack_run.png"), Vector2i(4, 2), Rect2(-41,-41,78,72), 0, 3],
	Kit.LYCAN: [preload("res://assets/art/lycan_run.png"), Vector2i(4, 2), Rect2(-37, -46, 74, 74), 1, 0],
	Kit.FRANK: [preload("res://assets/art/frank_run.png"), Vector2i(4, 2), Rect2(-41, -54, 82, 82), 1, 0],
	Kit.VESPER: [preload("res://assets/art/vesper_run.png"), Vector2i(4, 2), Rect2(-37, -46, 74, 74), 1, 0],
	Kit.SACI: [preload("res://assets/art/saci_run.png"), Vector2i(4, 1), Rect2(-36, -46, 72, 72), 0, 2],
	Kit.PHANTOM: [preload("res://assets/art/phantom_run.png"), Vector2i(4, 2), Rect2(-38, -48, 76, 76), 0, 2],
	Kit.ANKH: [preload("res://assets/art/ankh_run.png"), Vector2i(4, 2), Rect2(-38, -48, 76, 76), 0, 3],
}
const INK := Color("161329")
const METAL := Color("8387aa")
@onready var actor = get_parent()
@onready var combat = actor.get_node_or_null("Combat")
@onready var skills = combat.get_node_or_null("Skills") if combat else null
@export_range(1.0,1.6,0.05) var visual_scale := 1.25
var hit := 0.0
var was_air := false
var landing := 0.0
var dust := 0.0
var phase := 0.0
var prev_remaining := 0.0
var prev_buff := 0.0
var prev_ult := 0.0
var attack_anim := 0.0
var cast_anim := 0.0
var last_aim_x := 1.0

func _ready() -> void:
	if combat:
		actor.get_node("Body").hide()
		actor.get_node("Nameplate").position.y = -29
		skills.damaged.connect(_on_damage)
		skills.casted.connect(func(): cast_anim = 0.28)

func _on_damage() -> void:
	hit = 0.16
	if skills.hp > 0:
		return
	var burst := Node2D.new()
	actor.get_parent().add_child(burst)
	burst.global_position = global_position
	var color: Color = combat.definition.color
	for i in 12:
		var shard := Polygon2D.new()
		shard.polygon = PackedVector2Array([Vector2(-3,0),Vector2(0,-7),Vector2(3,0),Vector2(0,7)])
		shard.color = color.lightened(0.35 if i%2 else 0.0)
		burst.add_child(shard)
		var tween := shard.create_tween().set_parallel()
		tween.tween_property(shard,"position",Vector2.from_angle(i*TAU/12)*55+Vector2.UP*30,0.48)
		tween.tween_property(shard,"modulate:a",0.0,0.5)
	burst.create_tween().tween_interval(0.55).finished.connect(burst.queue_free)

func _grounded() -> bool:
	return actor.get_meta("on_floor",actor.is_on_floor())

func _process(delta: float) -> void:
	if not combat:
		return
	phase += delta * (13.0 if absf(actor.velocity.x)>10 else 3.0)
	if attack_anim > 0.0 or cast_anim > 0.0 or absf(combat.aim.x - last_aim_x) > 0.05:
		if absf(combat.aim.x) > 0.1:
			scale.x = signf(combat.aim.x)
		last_aim_x = combat.aim.x
	elif absf(actor.velocity.x) > 10.0:
		scale.x = signf(actor.velocity.x)
	hit = maxf(0,hit-delta)
	dust = maxf(0,dust-delta)
	if was_air and _grounded():
		dust = 0.23
		landing = 0.12
	was_air = not _grounded()
	landing = maxf(0,landing-delta)
	scale.x = signf(scale.x)*visual_scale
	scale.y = visual_scale*(1.0-landing+clampf(-actor.velocity.y/9000,-0.07,0.08))
	position = Vector2(-signf(scale.x)*hit*35,24*(1-scale.y))
	modulate = Color.WHITE.lerp(Color(2.4,0.55,0.55),hit/0.16)
	if combat.remaining > prev_remaining + 0.01:
		attack_anim = 0.16
	prev_remaining = combat.remaining
	if skills:
		if skills.buff > prev_buff + 0.05 or skills.ultimate > prev_ult + 0.05 or skills.rushing > 0.0:
			cast_anim = 0.28
		prev_buff = skills.buff
		prev_ult = skills.ultimate
	attack_anim = maxf(0.0, attack_anim - delta)
	cast_anim = maxf(0.0, cast_anim - delta)
	queue_redraw()

func _poly(points: Array, tint: Color) -> void:
	var vertices := PackedVector2Array(points)
	draw_colored_polygon(vertices,tint)
	vertices.append(vertices[0])
	draw_polyline(vertices,INK,1.5,true)

func _impact() -> void:
	if hit>0:
		var t := 1.0-hit/0.16
		for i in 7:
			var d := Vector2.from_angle(i*TAU/7.0+0.25)
			var tip := Vector2(0,-6)+d*(19+sqrt(t)*(17+4*(i%3)))
			draw_line(tip-d*12*(1-t),tip,Color(1,0.83,0.42,1-t),2.5,true)
	if dust>0:
		var t := 1.0-dust/0.23
		for i in 6:
			var x := (1 if i%2 else -1)*(9+t*(14+3*i))
			draw_circle(Vector2(x,21-t*(5+2*(i%3))),3.2-t*2.0,Color(0.82,0.73,1,0.58*(1-t)))

func _draw() -> void:
	if not combat:
		return
	var kit: int = combat.definition.kit
	if kit == Kit.LYCAN and (not actor.dash.is_zero_approx() or (skills and skills.rushing > 0.0)):
		return
	if SPRITES.has(kit):
		var cfg: Array = SPRITES[kit]
		var sheet: Texture2D = cfg[0]
		var grid: Vector2i = cfg[1]
		var total: int = grid.x * grid.y
		var moving := absf(actor.velocity.x) > 10.0
		var frame: int = cfg[3]
		if not _grounded():
			frame = cfg[4] if actor.velocity.y<0 else total-1
		elif moving:
			frame = int(phase) % total
		var attack := clampf(1-attack_anim/0.16,0,1)
		var cast := clampf(1-cast_anim/0.28,0,1)
		# A corrida continua por baixo do golpe. A pose segue a mira.
		var melee: bool = combat.definition.projectile_speed<=0
		var swing := sin(PI*pow(attack,0.65))
		var release := sin(PI*cast)
		var aim := Vector2(combat.aim.x*signf(scale.x),combat.aim.y).normalized()
		var cell := sheet.get_size() / Vector2(grid)
		var region := Rect2(Vector2((frame % grid.x) * cell.x, (frame / grid.x) * cell.y), cell)
		var bob := 0.0 if kit == Kit.VESPER else (-absf(sin(phase * 1.15)) * 2.0 if moving and _grounded() else 0.0)
		if kit==Kit.BANSHEE:
			bob += sin(phase)*3.0
		var lean := 0.0 if kit == Kit.VESPER else (0.03 * sin(phase) if moving and _grounded() else 0.0)
		var lunge := (8.0 if melee else -4.0)*swing
		lean += (0.13 if melee else -0.09)*swing-0.07*release
		var sx := 1.0 + 0.08*swing-0.04*release
		var sy := 1.0 - 0.05*swing+0.06*release
		if _grounded():
			draw_set_transform(Vector2(0,20),0,Vector2(1,0.22))
			draw_circle(Vector2.ZERO,21,Color("0c061575"))
			draw_set_transform(Vector2.ZERO)
		var modulate_tint := Color.WHITE.lerp(combat.definition.color.lightened(0.35), cast_anim / 0.28 * 0.55)
		draw_set_transform(aim*lunge+Vector2(0,bob-2*release), lean, Vector2(sx, sy))
		draw_texture_rect_region(sheet, cfg[2], region, modulate_tint)
		draw_set_transform(Vector2.ZERO)
		_impact()
		if attack_anim>0:
			var c: Color = combat.definition.color
			var angle := aim.angle()
			if melee:
				var tip := angle-1.05+attack*2.65
				for i in 3:
					draw_arc(Vector2(0,-4),33-i*3,tip-1.27+i*0.21,tip,18,Color(c.lightened(0.5),swing*(0.94-i*0.27)),2.3,true)
			else:
				var muzzle := Vector2(0,-5)+aim*32
				for i in [-1,0,1]:
					draw_line(muzzle,muzzle+aim.rotated(i*0.53)*(15-abs(i)*6)*swing,Color(c.lightened(0.55),swing),2,true)
		if cast_anim > 0.0:
			var ca := cast_anim / 0.28
			var c: Color = combat.definition.color
			draw_arc(Vector2(0, -8), 22.0 + (1.0 - ca) * 26.0, 0.0, TAU, 24, Color(c.r, c.g, c.b, ca * 0.8), 3.0)
		return
	var tint: Color = combat.definition.color
	var step := sin(phase)*6.0 if absf(actor.velocity.x)>10 else 0.0
	if not _grounded():
		step = -4.0
	for side in [-1,1]:
		if kit == Kit.SACI and side == -1:
			continue
		var foot := Vector2((6+step)*side if kit!=Kit.SACI else 0,20)
		draw_line(Vector2(0,6),foot,INK,9)
		draw_rect(Rect2(foot-Vector2(4,2),Vector2(12,6)),tint.darkened(0.25))
	draw_set_transform(Vector2(0,sin(phase)*0.9))
	draw_rect(Rect2(-10,-4,20,18),INK)
	draw_rect(Rect2(-8,0,16,10),tint.darkened(0.5))
	match kit:
		Kit.PHANTOM:
			_poly([Vector2(-16,15),Vector2(-13,-14),Vector2(0,-26),Vector2(12,-19),
				Vector2(15,11),Vector2(-3,17)],Color("4b3b87"))
			draw_circle(Vector2(3,-9),11,INK)
			draw_line(Vector2(-4,-9),Vector2(1,-8),tint,3)
			draw_arc(Vector2(14,4),7,phase,phase+5,18,tint,2)
		Kit.ANKH:
			_poly([Vector2(-16,10),Vector2(-16,-17),Vector2(0,-26),Vector2(14,-16),Vector2(10,12)],tint)
			draw_circle(Vector2(1,-7),11,Color("2d7880"))
			for i in 3:
				draw_line(Vector2(-11,i*5-1),Vector2(11,i*5-4),Color("fff3cb"),3)
			draw_line(Vector2(17,19),Vector2(17,-14),tint,3)
			draw_circle(Vector2(17,-16),4,Color("7ffff7"))
		Kit.LYCAN:
			_poly([Vector2(-14,-5),Vector2(-16,-25),Vector2(-5,-19),Vector2(11,-24),
				Vector2(14,-10),Vector2(20,-8),Vector2(12,0),Vector2(-6,0)],METAL)
			_poly([Vector2(-10,-1),Vector2(-27,-4),Vector2(-21,1),Vector2(-27,6),Vector2(-6,3)],tint)
			draw_line(Vector2(-11,0),Vector2(11,0),tint,5)
			for i in 3:
				draw_line(Vector2(9,6+i*3),Vector2(23-i,3+i*3),Color("92fff9"),1.7)
		Kit.VESPER:
			_poly([Vector2(-14,-12),Vector2(-25,17),Vector2(0,10),Vector2(4,-8)],Color("b73866"))
			draw_circle(Vector2(2,-10),11,Color("ffcfbf"))
			_poly([Vector2(-18,11),Vector2(-13,-17),Vector2(-6,-24),Vector2(9,-23),
				Vector2(17,-15),Vector2(4,-17),Vector2(-6,-6),Vector2(-8,8)],Color("dedafa"))
			draw_rect(Rect2(8,2,16,5),tint)
			draw_rect(Rect2(9,5,5,7),tint)
		Kit.FRANK:
			draw_rect(Rect2(-14,-21,28,20),Color("85b593"))
			draw_rect(Rect2(-15,-24,30,6),INK)
			for i in [-1,1]:
				draw_rect(Rect2(i*15-7,-4,14,19),METAL)
				draw_rect(Rect2(i*15-7,7,14,4),INK)
			draw_circle(Vector2(0,5),7,INK)
			draw_circle(Vector2(0,5),5,tint)
		Kit.SACI:
			draw_circle(Vector2(1,-9),11,Color("995334"))
			_poly([Vector2(-13,-14),Vector2(-9,-21),Vector2(-23,-20),
				Vector2(-9,-28),Vector2(5,-24),Vector2(15,-14)],Color("fc405b"))
			draw_arc(Vector2.ZERO,17,phase,phase+4.6,22,tint,2)
			draw_arc(Vector2.ZERO,20,phase+3,phase+6,22,Color.WHITE,1)
	draw_line(Vector2(1,-10),Vector2(10,-11),INK,5)
	draw_line(Vector2(4,-10),Vector2(9,-11),Color.WHITE,2)
