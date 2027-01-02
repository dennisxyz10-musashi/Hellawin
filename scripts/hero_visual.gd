extends Node2D

const Kit = HeroDefinition.Kit
const SPRITES := {
	Kit.BANSHEE: [preload("res://assets/art/banshee_run.png"), Vector2i(4, 2), Rect2(-35,-42,67,67), 1, 3],
	Kit.CERBERUS: [preload("res://assets/art/cerberus_run.png"), Vector2i(4, 2), Rect2(-41,-26,78,63), 0, 3],
	Kit.TAURUS: [preload("res://assets/art/taurus_run.png"), Vector2i(4,2), Rect2(-39,-49,78,82), 0, 3],
	Kit.BOITATA: [preload("res://assets/art/boitata_run.png"), Vector2i(4,2), Rect2(-40,-36,80,68), 0, 3],
	Kit.MEDUSA: [preload("res://assets/art/medusa_run.png"), Vector2i(4,2), Rect2(-36,-47,72,76), 0, 3],
	Kit.YETI: [preload("res://assets/art/yeti_run.png"), Vector2i(4,2), Rect2(-39,-47,78,78), 0, 3],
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
var run_blend := 0.0
var vertical_stretch := 0.0
var impact_speed := 0.0
var landing_force := 0.0
var takeoff := 0.0
var facing_hold := 0.0
var swing_aim := Vector2.RIGHT
var lean_blend := 0.0
@export_range(0,1,0.05) var rim_strength := 0.48
var air_blend := 0.0
var form_blend := 0.0
var brake := 0.0
var previous_speed := 0.0
var air_rising := false
var prev_remaining := 0.0
var prev_buff := 0.0
var prev_ult := 0.0
var attack_anim := 0.0
var cast_anim := 0.0
var last_aim_x := 1.0
var stride := 0.0
var old_position := Vector2.ZERO
var last_hp := -1
var gentle := false
var prior_cast := 0.0
@onready var music = get_node("/root/Music")

func _audible() -> bool:
	return is_visible_in_tree() and not actor.is_in_group("no_reticle") and get_viewport_rect().grow(25).has_point(get_global_transform_with_canvas().origin)

func _cue(event: String) -> void:
	if _audible():
		get_node("/root/Sfx").play(event)

func _ready() -> void:
	if combat:
		old_position = actor.position
		actor.get_node("Body").hide()
		actor.get_node("Nameplate").position.y = -29
		skills.damaged.connect(_on_damage)
		skills.casted.connect(func(): cast_anim = 0.28)

func _on_damage() -> void:
	hit = 0.16
	if skills.hp > 0 or music.reduced_motion or not is_visible_in_tree():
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
	gentle = music.reduced_motion
	var travel: float = absf(actor.position.x-old_position.x)
	if travel<80 and _grounded() and absf(actor.velocity.x)>10:
		var step_length := 22.0 if combat.definition.kit!=Kit.SACI else 34.0
		stride += minf(travel,absf(actor.velocity.x)*delta*1.5)/step_length
	old_position = actor.position
	if last_hp>=0 and skills.hp<last_hp:
		_cue("hit")
	if cast_anim>prior_cast+0.12:
		_cue(get_node("/root/Sfx").cast_sound(combat.definition.kit))
	prior_cast = cast_anim
	last_hp = skills.hp
	if _grounded() and absf(previous_speed)>actor.profile.speed*0.52 and absf(actor.velocity.x)<absf(previous_speed)-delta*actor.profile.acceleration*0.65:
		brake = signf(previous_speed)
	else:
		brake = move_toward(brake,0,delta*8)
	previous_speed = actor.velocity.x
	var transformed: bool = combat.definition.kit==Kit.BOITATA and skills.ultimate>0
	form_blend = move_toward(form_blend,1.0 if transformed else 0.0,delta*6)
	var pace := clampf(absf(actor.velocity.x)/maxf(1,actor.profile.speed),0,1) if _grounded() else 0.0
	air_blend = lerpf(air_blend,0.0 if _grounded() else 1.0,1-exp(-delta*24))
	if absf(actor.velocity.y)>42 or _grounded():
		air_rising = actor.velocity.y<0
	run_blend = lerpf(run_blend,pace,1-exp(-delta*18))
	phase += delta*lerpf(3.0,13.0,run_blend)
	facing_hold = maxf(0,facing_hold-delta)
	if combat.remaining > prev_remaining+0.01:
		swing_aim = combat.aim.normalized() if not combat.aim.is_zero_approx() else Vector2(signf(scale.x),0)
		attack_anim = 0.16
		_cue("attack")
	var facing: Vector2 = swing_aim if attack_anim>0.06 and cast_anim<=0 else combat.aim
	if attack_anim > 0.0 or cast_anim > 0.0 or absf(combat.aim.x - last_aim_x) > 0.05:
		if absf(facing.x) > 0.1:
			scale.x = signf(facing.x)
			facing_hold = 0.09
		last_aim_x = combat.aim.x
	elif absf(actor.velocity.x) > 18.0 and facing_hold<=0:
		scale.x = signf(actor.velocity.x)
	hit = maxf(0,hit-delta)
	dust = maxf(0,dust-delta)
	takeoff = maxf(0,takeoff-delta)
	if not was_air and not _grounded() and actor.velocity.y < -140 and actor.dash.is_zero_approx() and actor.flight.is_zero_approx():
		takeoff = 0.17
	if was_air and _grounded():
		var weight := clampf(impact_speed/850,0,1)
		landing_force = weight
		dust = 0.23 if weight>0.16 else 0.0
		landing = 0.10*weight
	impact_speed = maxf(0,actor.velocity.y)
	was_air = not _grounded()
	landing = maxf(0,landing-delta)
	scale.x = signf(scale.x)*visual_scale
	var stretch := clampf(-actor.velocity.y/12500,-0.045,0.055)-landing
	vertical_stretch = lerpf(vertical_stretch,stretch,1-exp(-delta*28))
	scale.y = visual_scale*(1.0 if gentle else 1.0+vertical_stretch)
	position = Vector2(-signf(scale.x)*hit*35,24*(1-scale.y))
	modulate = Color.WHITE.lerp(Color(1.6,0.65,0.65),hit/0.16*(0.25 if gentle else 1.0))
	var tilt := clampf(actor.velocity.x*signf(scale.x)/maxf(1,actor.profile.speed),-1,1)
	lean_blend = lerpf(lean_blend,tilt,1-exp(-delta*15))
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

func _runes(kit: int,c: Color,cast: float) -> void:
	var power := sin(PI*cast)
	var center := Vector2(0,-7)
	var radius := 22+cast*24
	for i in 6:
		var a := phase*0.18+i*TAU/6
		var d := Vector2.from_angle(a)
		var pos := center+d*radius
		var color := Color(c.lightened(0.4),power*0.85)
		match kit:
			Kit.FRANK,Kit.ANKH:
				var ortho := d.orthogonal()*3.0
				draw_colored_polygon(PackedVector2Array([pos-d*7,pos+ortho,pos+d*7,pos-ortho]),color)
			Kit.BANSHEE,Kit.SACI,Kit.PHANTOM:
				draw_arc(center,radius-3*(i%2),a,a+0.7,12,color,2,true)
			Kit.CERBERUS,Kit.JACK:
				draw_line(pos,pos+Vector2(3,-10)*power,color,3,true)
				draw_circle(pos,2.4,color)
			_:
				draw_line(pos-d*6,pos+d*5,color,1.6,true)

func _impact() -> void:
	if gentle:
		return
	if hit>0:
		var t := 1.0-hit/0.16
		for i in 7:
			var d := Vector2.from_angle(i*TAU/7.0+0.25)
			var tip := Vector2(0,-6)+d*(19+sqrt(t)*(17+4*(i%3)))
			draw_line(tip-d*12*(1-t),tip,Color(1,0.83,0.42,1-t),2.5,true)
	if music.detail<=0:
		return
	var kit: int = combat.definition.kit
	var sand: bool = actor.get_parent().get("egyptian")==true
	var ground := Color("ffce81") if sand else Color("bbabed")
	var accent: Color = combat.definition.color
	if takeoff>0:
		var t := 1-takeoff/0.17
		for side in [-1,1]:
			var foot := Vector2(side*(10+7*t),19+18*t)
			draw_line(foot,foot+Vector2(side*4,11*(1-t)),Color(accent,0.78*(1-t)),2,true)
	if dust>0:
		var t := 1.0-dust/0.23
		var heavy := kit in [Kit.FRANK,Kit.TAURUS,Kit.YETI,Kit.CERBERUS]
		var spread := landing_force*(1.3 if heavy else 0.9)
		var fade := (1-t)*landing_force
		if music.detail==2:
			draw_set_transform(Vector2(0,20),0,Vector2(1,0.24))
			draw_arc(Vector2.ZERO,12+spread*sqrt(t)*25,0,TAU,32,Color(accent,fade*0.72),2,true)
			draw_set_transform(Vector2.ZERO)
		for i in (8 if heavy else 6):
			var x := (1 if i%2 else -1)*(9+t*spread*(14+3*i))
			var point := Vector2(x,21-4*t*(1-t)*(5+2*(i%3))*spread)
			if kit in [Kit.BANSHEE,Kit.PHANTOM,Kit.SACI]:
				draw_arc(point,2+4*t,0,PI,8,Color(accent,fade),1.6,true)
			elif kit in [Kit.BOITATA,Kit.JACK,Kit.YETI]:
				draw_line(point,point+Vector2(signf(x)*3,-4),Color(accent.lightened(0.35),fade),2,true)
			else:
				draw_circle(point,3.2-t*2,Color(ground,0.72*fade))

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
			frame = cfg[4] if air_rising else total-1
		elif moving:
			frame = int(stride) % total
		var attack := clampf(1-attack_anim/0.16,0,1)
		var cast := clampf(1-cast_anim/0.28,0,1)
		# A corrida continua por baixo do golpe. A pose segue a mira.
		var melee: bool = combat.definition.projectile_speed<=0
		var swing := sin(PI*pow(attack,0.65))*(0.32 if gentle else 1.0)
		var release := sin(PI*cast)*(0.35 if gentle else 1.0)
		var recover := sin(PI*clampf((attack-0.53)/0.47,0,1)) if not gentle else 0.0
		var pose: Vector2 = swing_aim if attack_anim>0 and cast_anim<=0 else combat.aim
		var aim := Vector2(pose.x*signf(scale.x),pose.y).normalized()
		var cell := sheet.get_size() / Vector2(grid)
		var region := Rect2(Vector2((frame % grid.x) * cell.x, (frame / grid.x) * cell.y), cell)
		var bob := 0.0 if kit == Kit.VESPER else (-absf(sin(stride*PI/4))*1.8*run_blend if not gentle else 0.0)
		if kit==Kit.BANSHEE and not gentle:
			bob += sin(phase)*3.0
		var lean := 0.0 if kit == Kit.VESPER else (0.045*run_blend*lean_blend if not gentle else 0.0)
		if not moving and _grounded() and not gentle:
			bob += sin(phase)*0.95
		if not gentle:
			lean -= brake*signf(scale.x)*0.075
			lean += air_blend*clampf(actor.velocity.y/5000.0,-0.11,0.12)
		var lunge := (8.0 if melee else -4.0)*(swing-0.23*recover)
		lean += (0.13 if melee else -0.09)*swing-0.07*release
		var sx := 1.0 + 0.08*swing-0.04*release
		var sy := 1.0 - 0.05*swing+0.06*release
		if _grounded():
			draw_set_transform(Vector2(0,20),0,Vector2(1,0.22))
			draw_circle(Vector2.ZERO,21,Color("0c061575"))
			draw_set_transform(Vector2.ZERO)
		if not gentle:
			if cast_anim>0:
				_runes(kit,combat.definition.color,cast)
			if moving and _grounded() and absf(actor.velocity.x)>140:
				for i in 3:
					var t := fposmod(stride*0.28+i*0.333,1.0)
					draw_circle(Vector2(-signf(actor.velocity.x*scale.x)*(12+t*20),20-t*(6+i*2)),2.4-t,Color(combat.definition.color,0.5*(1-t)))
			if skills.ultimate>0 or skills.buff>0:
				for i in 3:
					var a := phase*0.5+i*TAU/3
					draw_set_transform(Vector2(0,18),0,Vector2(1,0.32))
					draw_arc(Vector2.ZERO,26,a,a+1.55,15,Color(combat.definition.color,0.8),3,true)
					draw_set_transform(Vector2.ZERO)
		var modulate_tint := Color.WHITE.lerp(combat.definition.color.lightened(0.35), cast_anim / 0.28 * 0.55)
		# Compense a rotação na altura dos pés durante ataques no chão.
		var pivot := Vector2.DOWN*21*(1-air_blend)
		var offset := pivot-(pivot*Vector2(sx,sy)).rotated(lean)
		draw_set_transform(offset+aim*lunge+Vector2(0,bob-2*release),lean,Vector2(sx,sy))
		var bounds: Rect2 = cfg[2]
		if kit==Kit.BOITATA and form_blend>0:
			var morph := smoothstep(0,1,form_blend)
			bounds = Rect2(bounds.position.lerp(Vector2(-59,-76),morph),bounds.size.lerp(Vector2(118,118),morph))
		if music.detail>0:
			var shadow := Rect2(bounds.position+Vector2(0,1.45),bounds.size)
			draw_texture_rect_region(sheet,shadow,region,Color("100b20bc"))
			if music.detail==2 and rim_strength>0:
				var glint := Rect2(bounds.position+Vector2(-1.0,-0.95),bounds.size)
				var rim: Color = combat.definition.color.lightened(0.32)
				draw_texture_rect_region(sheet,glint,region,Color(rim*1.65,rim_strength))
		if not gentle and music.detail==2 and not actor.flight.is_zero_approx():
			var travel: Vector2 = actor.flight.normalized()
			travel.x *= signf(scale.x)
			for i in [2,1]:
				var echo := Rect2(bounds.position-travel*float(i)*12,bounds.size)
				draw_texture_rect_region(sheet,echo,region,Color(combat.definition.color,0.26/float(i)))
		draw_texture_rect_region(sheet, bounds, region, modulate_tint)
		draw_set_transform(Vector2.ZERO)
		_impact()
		if attack_anim>0 and not gentle:
			var c: Color = combat.definition.color
			var angle := aim.angle()
			if melee:
				var tip := angle-1.15+pow(attack,0.7)*2.45
				var ribbon := PackedVector2Array()
				for j in 12:
					var u := j/11.0
					var axis := Vector2.from_angle(tip-1.35*(1-u))
					ribbon.append(Vector2(0,-4)+axis*(29+u*7))
				draw_polyline(ribbon,Color(c,0.42*swing),5,true)
				draw_polyline(ribbon.slice(4),Color(c.lightened(0.55),swing),1.8,true)
			else:
				var muzzle := Vector2(0,-5)+aim*(32+lunge)
				var side := aim.orthogonal()*5*swing
				var head := muzzle+aim*19*swing
				if swing>0.01:
					draw_colored_polygon(PackedVector2Array([muzzle-aim*4,muzzle+side,head,muzzle-side]),Color(c,0.8*swing))
					draw_line(muzzle,head,Color(Color.WHITE,swing),2,true)
		if cast_anim > 0.0 and not gentle:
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
