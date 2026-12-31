extends Node2D

const Unit = preload("res://scripts/systems/world_unit.gd")
const Kind = Unit.Kind
const WIDTH := 3344.0
const FLOORS := [720.0, 1620.0]
const PASSAGES := [755, 1020, 2324, 2589]
const SLAM_RADIUS := 104.0
const SPAWN := Vector2(180,1156)
const BASE_GATE := 510.0
const SAFE_GATE := 245.0
const MIDDLE := 1180.0
const BRIDGES := [1270,2074]
const FOG := [Rect2(1100,595,340,129),Rect2(1904,595,340,129),
	Rect2(1100,1495,340,129),Rect2(1904,1495,340,129)]
const JUNGLE := [Vector2(1460,1320),Vector2(1672,1320),Vector2(1884,1320)]
var overview := false
var recall := 0.0
var healing := 0.0
var block_recall := false
@export var rules: WorldRules
@onready var hero = $Hero
@onready var progress = $Progression
@onready var skills = $Hero/Combat/Skills
var units: Array = []
var tower_count := [[0,0],[0,0]]
var gates := {}
var wave := 0
var countdown := 0.0
var elapsed := 0.0
var deaths := 0
var last_hits := 0
var jungle_kills := 0
var opened_at := -1.0
var finished := false
var winner := -1
var respawn := 0.0
var camps: Dictionary = {}
var bots: Array = []
var blood_moon_active := false
var blood_moon_warning := false
var blood_moon_timer := 0.0

func _ready() -> void:
	blood_moon_timer = rules.blood_moon_interval
	progress.register(hero, 0)
	if Music.has_meta("selected_hero"):
		var pick := int(Music.get_meta("selected_hero"))
		Music.remove_meta("selected_hero")
		var combat = hero.get_node("Combat")
		var index := _hero_index(combat.roster, pick)
		if index >= 0:
			combat._select(index)
	skills.progress = progress
	skills.damaged.connect(_interrupt)
	progress.changed.connect(skills.update_stats)
	skills.update_stats()
	_setup_map()
	if Music.has_meta("bot_teams"):
		var bot_cfg: Dictionary = Music.get_meta("bot_teams")
		Music.remove_meta("bot_teams")
		_spawn_bots(bot_cfg.get("blue", []), bot_cfg.get("red", []))
	send_wave()

func _setup_map(populate := true) -> void:
	_build_map()
	for side in 2:
		_gate(side,-1,SAFE_GATE,800,1800)
		_gate(side,2,BASE_GATE,1150,300)
		if populate:
			spawn(Kind.CORE,side,-1,Vector2(_mirror(side,390),1075))
		for lane in 2:
			_gate(side,lane,BASE_GATE,475 if lane == 0 else 1550,1050 if lane == 0 else 500)
			if not populate:
				continue
			for x in [635,925]:
				var tower = spawn(Kind.TOWER,side,lane,Vector2(_mirror(side,x),FLOORS[lane]))
				tower.outer = x == 925
	if populate:
		for camp in JUNGLE:
			spawn(Kind.NEUTRAL,2,-1,camp)

func _hero_index(roster: Array[HeroDefinition], kit: int) -> int:
	for i in roster.size():
		if roster[i].kit == kit:
			return i
	return -1

func _spawn_bots(blue_ids: Array, red_ids: Array) -> void:
	var roster_list: Array[HeroDefinition] = hero.get_node("Combat").roster
	for team in 2:
		var ids: Array = blue_ids if team == 0 else red_ids
		for i in ids.size():
			var slot := _hero_index(roster_list, ids[i])
			if slot < 0:
				continue
			var body = preload("res://scenes/heroes/test_hero.tscn").instantiate()
			body.set_script(preload("res://scripts/systems/duelist.gd"))
			body.position = Vector2(_mirror(team, 260 + i * 52), 1156)
			body.collision_layer = 16 if team == 0 else 64
			body.collision_mask = 1 | (64 if team == 0 else 16)
			body.add_to_group("duelists")
			if team == 1:
				body.add_to_group("training_targets")
			var local_in := body.get_node_or_null("LocalInput")
			if local_in:
				body.remove_child(local_in)
				local_in.free()
			body.get_node("Nameplate").tag = "BOT "
			body.get_node("Nameplate").team_color = Color("52ddff") if team == 0 else Color("ff516a")
			var combat := preload("res://scripts/systems/basic_attack.gd").new()
			combat.name = "Combat"
			combat.roster = roster_list
			body.add_child(combat)
			var bot_skills := preload("res://scripts/systems/skills.gd").new()
			bot_skills.name = "Skills"
			bot_skills.training_mode = false
			bot_skills.training_level = 1
			combat.add_child(bot_skills)
			body.add_child(preload("res://scripts/input/arena_bot.gd").new())
			body.set_meta("bot_team", team)
			body.set_meta("bot_lane", i % 2)
			add_child(body)
			combat._select(slot)
			body.active = true
			bots.append({"node": body, "team": team, "spawn": body.position, "respawn": 0.0})

func _build_map() -> void:
	for x in [-12, WIDTH+12]:
		_platform(Vector2(x,860),Vector2(24,1960))
	# Todas as coordenadas seguem a arte a dois pixels de jogo por pixel da textura.
	for side in 2:
		var sign_x := 1 if side == 0 else -1
		var bridge: float = BRIDGES[side]
		for y in FLOORS:
			var top: bool = y == FLOORS[0]
			_surface(_mirror(side,80),y,160,0,false)
			_surface(_mirror(side,225),y,130,0,false)
			_surface(_mirror(side,395),y,210,0,false)
			_surface(_mirror(side,590),y,180,0,false)
			_surface(_mirror(side,755),y,150,460 if not top else 0,top)
			_surface(_mirror(side,890),y,120,0,false)
			_surface(_mirror(side,1025),y,150,440 if not top else 0,top)
			_surface(bridge,y,340,0,false,true)
		_surface(_mirror(side,340),MIDDLE,680,0,false)
		_surface(_mirror(side,755),MIDDLE,150,460,true)
		_surface(_mirror(side,890),MIDDLE,120,0,false)
		_surface(_mirror(side,1025),MIDDLE,150,460,true)
		_surface(_mirror(side,1180),MIDDLE,160,280,true)
		_surface(_mirror(side,1416),1320,232,0,false)
		_surface(_mirror(side,1105),1370,128,190,true)
		_surface(_mirror(side,1170),908,128,188,true)
		_surface(_mirror(side,1340),1010,96,290,true)
		var shuttle := AnimatableBody2D.new()
		_block(shuttle, Vector2(_mirror(side,830),949),Vector2(148,14), Color("55346c"))
		shuttle.get_child(0).one_way_collision = true
		shuttle.add_to_group("one_way")
		shuttle.set_meta("jump_height",229 + rules.jump_clearance)
		shuttle.set_script(preload("res://scripts/systems/shuttle.gd"))
		shuttle.travel = Vector2(sign_x*120,0)
		add_child(shuttle)
	_surface(WIDTH/2 - 161,720,142,0,false)
	_surface(WIDTH/2,720,180,0,true)
	_surface(WIDTH/2 + 161,720,142,0,false)
	_surface(WIDTH/2,1010,220,310,true)
	_surface(WIDTH/2,1320,520,320,true)
	_surface(WIDTH/2,1620,464,300,false)

func _surface(x: float, y: float, width: float, rise: float, drop: bool, _fog := false) -> void:
	var body := StaticBody2D.new()
	_block(body,Vector2(x,y+6),Vector2(width,12), Color.TRANSPARENT)
	if drop:
		body.get_child(0).one_way_collision = true
		body.add_to_group("one_way")
	if rise > 0:
		body.set_meta("jump_height",rise + rules.jump_clearance)
	add_child(body)

func at_base(_player = null) -> bool:
	return not finished and respawn <= 0 and skills.hp > 0 and hero.position.x < SAFE_GATE

func _interrupt() -> void:
	if recall > 0:
		skills.feedback.emit("Retorno interrompido por dano")
	recall = 0
	block_recall = true

func _teleport() -> void:
	hero.position = SPAWN
	hero.velocity = Vector2.ZERO
	hero.rooted = 0
	skills._end_rush()
	skills.previous = SPAWN
	if is_instance_valid(hero.ignored_floor):
		hero.remove_collision_exception_with(hero.ignored_floor)
		hero.ignored_floor = null
	recall = 0

func _return_home(delta: float) -> void:
	if not Input.is_action_pressed("build_menu"):
		block_recall = false
		recall = 0
	if at_base():
		recall = 0
		if skills.hp < skills.maximum:
			healing += delta * rules.base_heal_per_second * skills.maximum
			skills._heal(int(healing))
			healing -= int(healing)
	elif respawn <= 0 and Input.is_action_pressed("build_menu"):
		if block_recall:
			block_recall = false
			return
		recall += delta
		if recall + 0.00001 >= rules.recall_seconds:
			_teleport()
			skills.feedback.emit("Base protegida • toque F para comprar")

func _mirror(side: int, x: float) -> float:
	return x if side == 0 else WIDTH - x

func _block(body: PhysicsBody2D, point: Vector2, size: Vector2, color: Color) -> void:
	body.position = point
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	body.add_child(shape)
	var block := Polygon2D.new()
	var half := size / 2
	block.polygon = PackedVector2Array([-half, Vector2(half.x,-half.y), half, Vector2(-half.x,half.y)])
	block.color = color
	body.add_child(block)

func _platform(point: Vector2, size: Vector2, one_way := false) -> void:
	var body := StaticBody2D.new()
	_block(body, point, size, Color.TRANSPARENT)
	if one_way:
		body.get_child(0).one_way_collision = true
		body.add_to_group("one_way")
	add_child(body)

func _gate(side: int, lane: int, x: float, y: float, height: float) -> void:
	var gate := StaticBody2D.new()
	gate.collision_layer = 32 if side == 0 else 8
	gate.collision_mask = 0
	_block(gate, Vector2(_mirror(side,x),y), Vector2(10,height),
		Color("54eaffaa") if side == 0 else Color("ff5369aa"))
	add_child(gate)
	gates[Vector2i(side,lane)] = gate

func spawn(kind: int, team: int, lane: int, point: Vector2):
	var unit := Unit.new()
	unit.configure(self, kind, team, lane, point)
	units.append(unit)
	if kind == Kind.TOWER:
		tower_count[team][lane] += 1
	add_child(unit)
	return unit

func send_wave() -> void:
	wave += 1
	countdown = rules.wave_interval
	var count := mini(rules.wave_limit, rules.first_wave + wave - 1)
	for side in 2:
		for lane in 2:
			for i in count:
				var kind := Kind.ZOMBIE if i % 2 == 0 else Kind.SKELETON
				spawn(kind, side, lane, Vector2(_mirror(side, 740 - 48 * i), FLOORS[lane]))

func towers(team: int, lane := -1) -> int:
	if lane<0:
		return tower_count[team][0]+tower_count[team][1]
	return tower_count[team][lane]

func core_factor(team: int) -> float:
	return 1.0 + rules.core_bonus * towers(team)

func open_core(team: int) -> bool:
	return towers(team, 0) == 0 or towers(team, 1) == 0

func remove_unit(unit) -> void:
	units.erase(unit)
	if unit.finisher == hero:
		if unit.kind == Kind.NEUTRAL:
			jungle_kills += 1
		elif unit.kind <= Kind.SKELETON and unit.team == 1:
			last_hits += 1
	if unit.kind <= Kind.NEUTRAL:
		progress.resolve(unit, unit.team, unit.kind == Kind.NEUTRAL, unit.finisher)
	match unit.kind:
		Kind.NEUTRAL:
			camps[unit.home] = rules.neutral_return
		Kind.TOWER:
			tower_count[unit.team][unit.lane] -= 1
			for other in units:
				if other.kind == Kind.TOWER and other.team == unit.team and other.lane == unit.lane and not other.outer:
					other.strengthen()
			if towers(unit.team, unit.lane) == 0:
				var key := Vector2i(unit.team,unit.lane)
				gates[key].queue_free()
				gates.erase(key)
				var middle := Vector2i(unit.team,2)
				if gates.has(middle):
					gates[middle].queue_free()
					gates.erase(middle)
				if unit.team == 1 and opened_at < 0:
					opened_at = elapsed
		Kind.CORE:
			winner = 1 - unit.team
			finished = true
			progress.process_mode = Node.PROCESS_MODE_DISABLED
			hero.process_mode = Node.PROCESS_MODE_DISABLED

func zone_at(point: Vector2) -> int:
	for i in FOG.size():
		if FOG[i].has_point(point):
			return i
	return -1

func sees(observer: Vector2, subject: Vector2) -> bool:
	var zone := zone_at(subject)
	return zone < 0 or zone == zone_at(observer)

func protected(point: Vector2) -> bool:
	return point.x < SAFE_GATE or point.x > WIDTH - SAFE_GATE

func clear_path(a: Vector2, b: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters2D.create(a,b,8 | 32)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func tower_covers(tower, point: Vector2) -> bool:
	return tower.lane == int(point.y > 1100) and tower.position.distance_to(point) <= tower.reach and clear_path(tower.position, point)

func can_attack(unit, enemy) -> bool:
	var player := is_fighter(enemy)
	if player and (not living(enemy) or protected(enemy.position)):
		return false
	if not player and (enemy.hp <= 0 or (enemy.kind == Kind.CORE and not open_core(enemy.team))):
		return false
	if not sees(unit.position,enemy.position):
		return false
	if unit.kind == Kind.TOWER and player:
		return tower_covers(unit, enemy.position)
	var start: Vector2 = unit.position
	var end: Vector2 = enemy.position
	return start.distance_to(end) <= unit.reach and clear_path(start, end)

func players_in_world() -> Array:
	return [hero]

func is_fighter(body) -> bool:
	return body == hero

func living(_body) -> bool:
	return respawn <= 0 and skills.hp > 0

func find_target(unit):
	if unit.team == 2:
		return _nearest_hero(unit,null,INF)
	if unit.retaliation > 0 and is_instance_valid(unit.focus) and can_attack(unit, unit.focus):
		return unit.focus
	var best = null
	var score := INF
	for enemy in units:
		if enemy.team == unit.team or enemy.team == 2:
			continue
		if unit.kind != Kind.CORE and enemy.kind != Kind.CORE and enemy.lane != unit.lane:
			continue
		if unit.kind >= Kind.TOWER and enemy.kind >= Kind.TOWER:
			continue
		var distance := absf(enemy.position.x - unit.position.x)
		if distance <= unit.reach and distance < score and can_attack(unit, enemy):
			best = enemy
			score = distance
	if best != null and unit.kind == Kind.TOWER:
		return best
	return _nearest_hero(unit,best,score)

func _nearest_hero(unit,best,score: float):
	for player in players_in_world():
		if progress.teams[player] == unit.team or not can_attack(unit,player):
			continue
		var distance: float = unit.position.distance_to(player.position)
		if distance < score:
			best = player
			score = distance
	return best

# Ponto de integração para duelos entre heróis, sem criar bots.
func hero_attacked(defending_team: int, victim: Vector2, attacker: Node2D) -> void:
	for tower in units:
		if tower.kind == Kind.TOWER and tower.team == defending_team and tower.position.distance_to(victim) <= tower.reach:
			tower.focus = attacker
			tower.retaliation = rules.attack_interval * 2

func hit(unit, enemy, amount: int) -> void:
	if finished:
		return
	if unit.kind == Kind.CORE:
		amount = roundi(amount * core_factor(unit.team))
	if not is_fighter(enemy):
		enemy.take_damage(amount, false)
		return
	_hit_player(enemy,amount)

func _hit_player(_player,amount: int) -> void:
	if protected(hero.position) or respawn > 0:
		return
	skills.receive_damage(amount)
	if skills.hp <= 0:
		deaths += 1
		respawn = minf(progress.rules.return_cap, rules.respawn_delay + (progress.level()-1)*progress.rules.return_per_level)
		hero.hide()
		hero.process_mode = Node.PROCESS_MODE_DISABLED

func slam(unit, point: Vector2) -> void:
	for enemy in units.duplicate() + players_in_world():
		if is_fighter(enemy):
			if unit.team == progress.teams[enemy]:
				continue
		elif enemy.team != 1 - unit.team or enemy.kind >= Kind.TOWER:
			continue
		if point.distance_to(enemy.position) <= SLAM_RADIUS and can_attack(unit,enemy):
			if is_fighter(enemy):
				enemy.rooted = rules.root_duration
			else:
				enemy.restrain(rules.root_duration,0)
			hit(unit,enemy,unit.power * 2)

func update_camera() -> void:
	var camera := $Hero/Camera2D as Camera2D
	if Input.is_action_just_pressed("overview"):
		overview = not overview
	camera.zoom = Vector2.ONE * (minf(get_viewport_rect().size.x/WIDTH,get_viewport_rect().size.y/1880) if overview else 0.83)
	camera.global_position = Vector2(1672,940) if overview else hero.position

func _physics_process(delta: float) -> void:
	update_camera()
	if finished:
		return
	elapsed += delta
	if respawn > 0:
		respawn -= delta
		if respawn <= 0:
			_teleport()
			skills.equip(skills.hero)
			skills.hp = skills.maximum
			hero.show()
			hero.process_mode = Node.PROCESS_MODE_INHERIT
	_return_home(delta)
	for entry in bots:
		var bot = entry.node
		if not is_instance_valid(bot):
			continue
		if entry.respawn > 0.0:
			entry.respawn -= delta
			if entry.respawn <= 0.0:
				bot.position = entry.spawn
				bot.velocity = Vector2.ZERO
				bot.stun = 0.0
				bot.snare = 0.0
				bot.pull_time = 0.0
				var bs = bot.get_node("Combat/Skills")
				bs.training_level = progress.level(entry.team)
				bs.equip(bs.hero)
				bs.hp = bs.maximum
				bot.get_node("CollisionShape2D").set_deferred("disabled", false)
				bot.show()
				bot.active = true
				bot.process_mode = Node.PROCESS_MODE_INHERIT
		elif bot.hp <= 0:
			var bs = bot.get_node("Combat/Skills")
			bs.grab_target = null
			bs.grab_time = 0.0
			bs._end_rush()
			bot.get_node("CollisionShape2D").set_deferred("disabled", true)
			bot.hide()
			bot.active = false
			bot.process_mode = Node.PROCESS_MODE_DISABLED
			entry.respawn = minf(progress.rules.return_cap, rules.respawn_delay + (progress.level(entry.team) - 1) * progress.rules.return_per_level)
		else:
			bot.get_node("Combat/Skills").training_level = progress.level(entry.team)
	for unit in units:
		unit.visible = sees(hero.position, unit.position)
	step_waves(delta)

func step_waves(delta: float) -> void:
	for point in camps.keys():
		camps[point] -= delta
		if camps[point] <= 0:
			camps.erase(point)
			spawn(Kind.NEUTRAL, 2, -1, point)
	countdown -= delta
	if countdown <= 0:
		send_wave()
	_step_blood_moon(delta)

func _step_blood_moon(delta: float) -> void:
	if rules.blood_moon_interval <= 0.0:
		blood_moon_active = false
		blood_moon_warning = false
		return
	blood_moon_timer -= delta
	if blood_moon_active:
		if blood_moon_timer <= 0.0:
			blood_moon_active = false
			blood_moon_timer = rules.blood_moon_interval
	else:
		blood_moon_warning = blood_moon_timer <= rules.blood_moon_warning
		if blood_moon_timer <= 0.0:
			blood_moon_warning = false
			blood_moon_active = true
			blood_moon_timer = rules.blood_moon_duration

func magic_bonus() -> float:
	return rules.blood_moon_bonus if blood_moon_active else 0.0
