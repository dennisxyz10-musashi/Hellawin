extends "res://scripts/systems/training_target.gd"

enum Kind { ZOMBIE, SKELETON, NEUTRAL, TOWER, CORE }
const Art = preload("res://scripts/unit_art.gd")
const FRAMES = [
	Rect2(58,28,353,358), Rect2(450,28,359,358), Rect2(928,40,239,345),
	Rect2(87,455,251,348), Rect2(500,500,236,267), Rect2(920,490,245,280),
	Rect2(25,888,375,316), Rect2(442,930,364,213), Rect2(870,870,320,328)]
var kind: Kind
var team: int
var lane: int
var outer := false
var empowered := false
var world
var power: int
var reach: float
var wait := 0.0
var flash := 0.0
var beam := Vector2.ZERO
const SLAM_TIME := 0.34
var slam_left := 0.0
var warning := 0.0
var marked := Vector2.ZERO
var attacks := 0
var home: Vector2
var size: Vector2
var tint: Color
var focus: Node2D
var retaliation := 0.0
var finisher: Node2D
var possession := 0.0
var silence := 0.0

var native_team := -1
var network_id := 0
var displayed_hp := -1
var impact_time := 0.0
const FX = preload("res://data/fx_palette.tres")
@onready var music = get_node("/root/Music")

func _process(delta: float) -> void:
	if displayed_hp>hp:
		impact_time = 0.14
	displayed_hp = hp
	impact_time = maxf(0.0,impact_time-delta)

func change_side(side: int) -> void:
	team = side
	tint = [Color("52ddff"), Color("ff526b"), Color("c58bff")][team]
	if world.has_method("valid_hit"):
		collision_layer = [4,64,128][team]
	else:
		collision_layer = 16 if team == 0 else 4
	var targetable: bool = team != 0 or world.has_method("valid_hit")
	if targetable and not is_in_group("training_targets"):
		add_to_group("training_targets")
	elif not targetable and is_in_group("training_targets"):
		remove_from_group("training_targets")
	walk_speed = 0

func can_possess(caster) -> bool:
	return hp>0 and kind<=Kind.SKELETON and team!=world.progress.teams.get(caster,0) and possession<=0

func possess(duration: float, caster = null) -> bool:
	if not can_possess(caster):
		return false
	native_team = team
	possession = duration
	change_side(world.progress.teams.get(caster,0))
	return true

func interrupt_spell(duration: float) -> void:
	silence = duration
	warning = 0

func configure(map, type: Kind, side: int, route: int, point: Vector2) -> void:
	world = map
	if not world.egyptian:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	kind = type
	team = side
	lane = route
	position = point
	home = point
	var rules: WorldRules = world.rules
	tint = [Color("52ddff"), Color("ff526b"), Color("c58bff")][team]
	match kind:
		Kind.CORE:
			max_hp = rules.core_hp
			power = rules.core_damage
			reach = rules.core_range
			size = Vector2(120,210)
		Kind.TOWER:
			max_hp = rules.tower_hp
			power = rules.tower_damage
			reach = rules.tower_range
			size = Vector2(116,196)
		Kind.NEUTRAL:
			max_hp = rules.neutral_hp
			power = rules.neutral_damage
			reach = rules.neutral_range
			size = Vector2(72,64)
		_:
			max_hp = rules.creep_hp
			power = rules.creep_damage
			reach = rules.creep_range * (1.6 if kind == Kind.SKELETON else 1.0)
			size = Vector2(36,46)
	if kind != Kind.CORE:
		position.y -= size.y / 2
	change_side(team)
	collision_mask = 1
	var collider := CollisionShape2D.new()
	collider.shape = RectangleShape2D.new()
	collider.shape.size = size
	add_child(collider)
	z_index = 1 if kind >= Kind.TOWER else 3

func strengthen() -> void:
	if empowered or hp <= 0:
		return
	empowered = true
	var extra := roundi(max_hp * world.rules.tower_bonus)
	max_hp += extra
	hp += extra
	power = roundi(power * (1.0 + world.rules.tower_bonus))

func is_structure() -> bool:
	return kind >= Kind.TOWER

func accepts_basic(origin: Vector2, attacker = null) -> bool:
	return kind != Kind.TOWER or (world.tower_covers(self, origin) and world.can_attack(self, attacker if attacker else world.hero))

func take_damage(amount: int, from_player := true, pierce := 0.0, attacker = null) -> int:
	if world.finished or hp <= 0:
		return 0
	finisher = (attacker if attacker else world.hero) if from_player else null
	if from_player and kind <= Kind.NEUTRAL:
		world.progress.record(self, finisher, mini(amount, hp))
	if kind == Kind.TOWER and not outer:
		for other in world.units:
			if other.kind == Kind.TOWER and other.team == team and other.lane == lane and other.outer and other.hp > 0:
				return 0
	if kind == Kind.CORE:
		if not world.open_core(team):
			return 0
		var defense: float = (world.core_factor(team)-1.0)*(1.0-pierce)
		amount = maxi(1, roundi(amount / (1.0+defense))) if amount > 0 else 0
	return super.take_damage(amount)

func defeated() -> void:
	world.remove_unit(self)
	queue_free()

func move_unit(delta: float) -> void:
	if kind < Kind.TOWER:
		if kind <= Kind.SKELETON and lane >= 0 and world.open_core(1-team):
			var base_x: float = world.WIDTH - position.x if team == 0 else position.x
			if base_x < world.BASE_GATE-22 and world.towers(1-team,lane)==0:
				position.y = world.MIDDLE - size.y/2
				lane = -1
				velocity = Vector2.ZERO
		super.move_unit(delta)
		if kind == Kind.NEUTRAL and (position.y > home.y+30 or absf(position.x-home.x)>190):
			position = home-Vector2(0,size.y/2)
			velocity = Vector2.ZERO
			pull_time = 0
	else:
		velocity = Vector2.ZERO
		stun = 0
		pull_time = 0

func _physics_process(delta: float) -> void:
	if hp <= 0 or world.finished:
		return
	super._physics_process(delta)
	silence = maxf(0,silence-delta)
	if possession > 0:
		possession -= delta
		if possession <= 0:
			change_side(native_team)
	if hp <= 0:
		return
	slam_left = maxf(0,slam_left-delta)
	flash -= delta
	retaliation -= delta
	wait -= delta
	queue_redraw()
	if warning > 0:
		warning -= delta
		if warning <= 0:
			slam_left = SLAM_TIME
			world.slam(self, marked)
		return
	if stun > 0:
		return
	if kind == Kind.CORE and not world.open_core(team):
		return
	if wait > 0 and walk_speed == 0:
		return
	var enemy = world.find_target(self)
	if enemy == null:
		if kind <= Kind.SKELETON:
			walk_speed = world.rules.creep_speed * (1 if team == 0 else -1)
		elif kind == Kind.NEUTRAL:
			walk_speed = clampf(home.x - position.x, -60, 60)
		return
	walk_speed = 0
	if wait > 0:
		return
	wait = world.rules.attack_interval
	attacks += 1
	if kind == Kind.CORE and attacks % 3 == 0 and silence <= 0:
		marked = enemy.position
		warning = world.rules.warning_time
		wait += warning
		return
	flash = 0.22 if kind < Kind.TOWER else 0.2
	beam = enemy.position
	var dmg := outgoing(power)
	if kind == Kind.TOWER and enemy.get("kind") != null and enemy.kind <= Kind.SKELETON:
		dmg = roundi(dmg * world.rules.tower_creep_multiplier)
	world.hit(self, enemy, dmg)
	if kind == Kind.TOWER and world.rules.tower_splash_ratio > 0.0 and world.rules.tower_splash_radius > 0.0:
		var splash := roundi(dmg * world.rules.tower_splash_ratio)
		if splash > 0:
			for other in world.units.duplicate():
				if other != enemy and is_instance_valid(other) and other.hp > 0 and other.team != team and other.kind <= Kind.SKELETON:
					if other.position.distance_to(beam) <= world.rules.tower_splash_radius:
						world.hit(self, other, splash)

func _draw() -> void:
	var dark := Color("17132e")
	var frame := 4 if kind == Kind.SKELETON else 5
	var width := 43.0
	var height := size.y
	var bob := 0.0
	if kind == Kind.CORE:
		frame = team
		width = 230.0
		height = 228.0
	elif kind == Kind.TOWER:
		frame = 2+team
		width = 144.0
	elif kind == Kind.NEUTRAL:
		frame = 6 + world.JUNGLE.find(home)
		width = 86
		if frame == 7:
			height = 49
			bob = -12 + 6*sin(world.progress.clock*4)
	elif absf(velocity.x)>1:
		bob = -absf(sin(position.x/14))*3
	var flip := team==1 and kind < Kind.TOWER
	if kind<Kind.TOWER and flash>0 and absf(beam.x-position.x)>3:
		flip = beam.x<position.x
	var flash_max := 0.22 if kind < Kind.TOWER else 0.2
	var fade := clampf(flash/flash_max,0,1)
	var motion := 0.0 if music.reduced_motion else 1.0
	var recoil := sin(fade*PI)*motion
	var angle := 0.0
	var shift := Vector2.ZERO
	var breath := 0.0
	var atk_sx := 1.0
	var atk_sy := 1.0
	var clock: float = world.elapsed
	if kind<Kind.TOWER:
		var dir_sign := -1.0 if flip else 1.0
		angle = (0.055*sin(position.x*0.114) if absf(velocity.x)>1 else 0.0) + dir_sign * recoil * 0.28
		shift.x = dir_sign * recoil * 11.0
		shift.y = -recoil * 4.5
		atk_sx = 1.0 + recoil * 0.14
		atk_sy = 1.0 - recoil * 0.08
		breath = 0.025*sin(clock*3.8+position.x*0.15)
	elif kind==Kind.CORE:
		breath = 0.014*sin(clock*2.4)
		angle = 0.04*recoil
		if warning>0:
			shift.y = -8.0*sin(warning*PI)
	else:
		shift.x = (1 if team==1 else -1)*recoil*5
		shift.y = 2*recoil
	if kind==Kind.NEUTRAL:
		var phase := clock*4+home.x*0.04
		if frame==8:
			atk_sx += 0.05*sin(phase)*motion
			atk_sy -= 0.06*sin(phase)*motion
		elif frame==6:
			angle += sin(phase)*0.035
	if motion==0:
		bob = -12 if frame==7 else 0
	var foot := Vector2(0,size.y/2)
	draw_set_transform(foot,0,Vector2(1,0.22))
	draw_circle(Vector2.ZERO,width*0.33,Color("120c2190"))
	if kind<=Kind.SKELETON:
		draw_arc(Vector2.ZERO,width*0.36,0.15,PI-0.15,16,Color(tint,0.78),3,true)
		draw_set_transform(Vector2.ZERO)
		if motion>0 and music.detail==2 and absf(velocity.x)>4:
			var stride := fposmod(position.x*signf(velocity.x)/43.0,1.0)
			var dust := foot-Vector2(signf(velocity.x)*(12+16*stride),3+stride*6)
			FX.stamp(self,Art.Ink.SMOKE,dust,7+6*stride,Color(tint,0.42*(1-stride)))
	draw_set_transform(foot+shift*motion,angle*motion,Vector2((-1 if flip else 1)*atk_sx,atk_sy+breath*motion))
	var flash_color := Color.WHITE.lerp(Color(1.8,1.25,1.1),motion*impact_time/0.14)
	if world.egyptian:
		preload("res://scripts/egypt_art.gd").unit(self,width,height,bob,tint*flash_color)
	else:
		Art.body(self,frame,width,height,bob,flash_color,clock)
		if kind<=Kind.SKELETON:
			var wind := sin(clock*9+position.x*0.12)*motion
			var neck := Vector2(0,-height*0.6)
			var tip := neck+Vector2(-21,wind*3+4)
			draw_colored_polygon(PackedVector2Array([neck,neck+Vector2(-8,-2),tip,tip+Vector2(6,2),tip+Vector2(1,6),neck+Vector2(0,3)]),tint)
			draw_line(neck,neck+Vector2(-10,-1),tint.lightened(0.5),1.4,true)
	draw_set_transform(Vector2.ZERO)
	if kind >= Kind.TOWER:
		var title := "T1" if outer else ("T2+" if empowered else "T2 • SELADA")
		if kind == Kind.CORE:
			title = "ESFINGE ETERNA" if world.egyptian else ("GUARDIÃO" if team == 0 else "COVEIRO")
			if not world.open_core(team):
				title += " • SELADA" if world.egyptian else " • SELADO"
		else:
			var span := sqrt(maxf(0, reach * reach - pow(size.y/2-24,2)))
			draw_line(Vector2(-span, size.y/2-3), Vector2(span, size.y/2-3), Color(tint,0.68), 3)
			for edge in [-span,span]:
				draw_line(Vector2(edge, size.y/2-14), Vector2(edge, size.y/2), tint, 3)
			if team!=world.progress.local_team and world.hero.visible and not world.overview:
				var offset: Vector2 = world.hero.position-position
				if offset.length()<reach+100 and lane==int(world.hero.position.y>1100):
					var axis := offset.angle()
					var threat := Color("ff996c") if offset.length()<=reach else Color("ffe3ab")
					draw_arc(Vector2.ZERO,reach,axis-0.26,axis+0.26,24,Color(dark,0.65),4,true)
					draw_arc(Vector2.ZERO,reach,axis-0.26,axis+0.26,24,threat,1.6,true)
					for mark in range(-2,3):
						var ray := Vector2.from_angle(axis+mark*0.10)
						var p := ray*reach
						if world.egyptian:
							draw_arc(p,5 if mark==0 else 3,0,TAU,4,threat,2,true)
						else:
							draw_line(p-ray*4,p+ray*(9 if mark==0 else 4),threat,2,true)
		draw_string_outline(ThemeDB.fallback_font,Vector2(-148,-size.y/2-30),title,HORIZONTAL_ALIGNMENT_CENTER,296,16,5,dark)
		draw_string(ThemeDB.fallback_font,Vector2(-148,-size.y/2-30),title,HORIZONTAL_ALIGNMENT_CENTER,296,16,tint)
	elif stun > 0 or snare > 0:
		draw_arc(Vector2.ZERO, 24, 0, TAU, 24, Color.GOLD, 2)
	var bar := Rect2(-size.x/2, -size.y/2 - (21 if kind>=Kind.TOWER else 11), size.x, 6)
	draw_rect(bar, dark)
	bar.size.x *= float(hp) / max_hp
	draw_rect(bar, tint)
	if flash > 0 and beam != position:
		Art.attack(self,frame,to_local(beam),fade)
	if slam_left>0:
		Art.slam(self,to_local(marked),world.SLAM_RADIUS,1.0-slam_left/SLAM_TIME)
	if warning > 0:
		var fraction := 1.0-clampf(warning/maxf(world.rules.warning_time,0.01),0,1)
		if music.detail>0:
			FX.stamp(self,FX.seal,to_local(marked),world.SLAM_RADIUS,Color(1,0.38,0.12,0.48))
		var center := to_local(marked)
		if music.detail>0 and not music.reduced_motion:
			var charge: float = world.SLAM_RADIUS*(1.0-fraction)
			for i in 4:
				var a := i*PI/2+fraction*0.85
				draw_arc(center,charge+2,a,a+0.86,16,Color("ffe19c",0.55+fraction*0.4),2.5,true)
				var tip := center+Vector2.from_angle(a)*charge
				draw_circle(tip,2.5,Color("ffe4a1"))
		for i in 8:
			var axis := Vector2.from_angle(i*PI/4)
			var tip: Vector2 = center+axis*(world.SLAM_RADIUS-9)
			var wing := axis.orthogonal()*5
			draw_polyline(PackedVector2Array([tip+axis*8+wing,tip,tip+axis*8-wing]),Color("ffe6a2"),2,true)
		draw_circle(center,world.SLAM_RADIUS,Color(1,0.15,0,0.18))
		if not music.reduced_motion:
			draw_circle(center,world.SLAM_RADIUS*fraction,Color(1,0.34,0.12,0.27))
		draw_arc(to_local(marked),world.SLAM_RADIUS-6,-PI/2,-PI/2+fraction*TAU,48,Color.WHITE,3)
		draw_arc(to_local(marked), world.SLAM_RADIUS, 0, TAU, 48, Color.ORANGE, 4)
