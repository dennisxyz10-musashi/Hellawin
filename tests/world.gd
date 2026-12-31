extends SceneTree

const Kind = preload("res://scripts/systems/world_unit.gd").Kind
var world
var failed := false

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ",label)
	failed = failed or not ok

func find_unit(kind: int, team: int, lane: int, outer := false):
	for unit in world.units:
		if unit.kind == kind and unit.team == team and unit.lane == lane and unit.outer == outer:
			return unit
	return null

func run() -> void:
	world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await frames(12)
	var hero = world.hero
	var core = find_unit(Kind.CORE,1,-1)
	check(world.wave == 1 and world.units.size() == 25, "primeira onda 3 x 4")
	check(world.towers(0)==4 and world.towers(1)==4, "oito torres")
	check(not world.clear_path(Vector2(125,540),Vector2(290,540)), "barreira permanente")
	Input.action_press("move_right")
	await frames(70)
	Input.action_release("move_right")
	check(hero.position.x > 460, "aliado atravessa barreiras da base")
	hero.position = world.SPAWN
	hero.velocity = Vector2.ZERO
	check(core.take_damage(99)==0 and world.core_factor(1)==2, "chefe selado")
	var neutral = find_unit(Kind.NEUTRAL,2,-1)
	for fog in world.FOG:
		check(not world.sees(world.SPAWN,fog.get_center()) and world.sees(fog.get_center(),fog.get_center()),"visão da ponte")
	hero.position = neutral.position
	var camp = neutral.home
	neutral.take_damage(500)
	check(world.progress.xp[0]==60 and world.progress.wallets[hero]>=100 and world.camps[camp]>=42,"recompensa e espera da jungle")
	world.camps[camp]=0.1
	hero.position = world.SPAWN
	check(world.camps.size()==1, "neutro derrotado")
	var initial: int = world.skills.hp
	world.hit(core,hero,100)
	check(world.skills.hp == initial,"proteção permanente de retorno")
	await frames(730)
	var damaged := false
	for unit in world.units:
		if unit.kind <= Kind.SKELETON and unit.hp < unit.max_hp:
			damaged = true
	check(damaged,"tropas se encontram e combatem")
	await frames(950)
	check(world.wave==3 and world.camps.is_empty(),"ondas e retorno do neutro")
	world.countdown = 999
	for unit in world.units.duplicate():
		if unit.kind <= Kind.SKELETON:
			unit.take_damage(999,false)
	var front = find_unit(Kind.TOWER,1,1,true)
	var inner = find_unit(Kind.TOWER,1,1)
	hero.position = Vector2(2450,1596)
	check(not world.can_attack(find_unit(Kind.TOWER,1,0,true),hero), "torre superior não atinge rota inferior")
	var creep = world.spawn(Kind.ZOMBIE,0,1,Vector2(2310,1620))
	hero.position = Vector2(2350,1596)
	await frames(3)
	check(world.find_target(front)!=hero and world.find_target(front)!=null,"prioridade das tropas")
	world.hero_attacked(1,front.position,hero)
	check(world.find_target(front)==hero,"retaliação")
	creep.take_damage(999)
	world.hit(front,hero,999)
	check(world.respawn > 0 and not hero.visible,"herói abatido")
	await frames(250)
	check(hero.visible and hero.position.x < 225 and world.skills.hp==world.skills.hero.max_hp,"retorno")
	hero.position = Vector2(2250,1596)
	await frames(2)
	world.spawn(Kind.ZOMBIE,1,1,Vector2(2320,1620))
	var blocker = null
	for unit in world.units:
		if unit.team == 1 and unit.lane == 1 and unit.kind == Kind.ZOMBIE and unit.position.x > hero.position.x and unit.position.x < front.position.x:
			blocker = unit
	hero.get_node("Combat").command(Vector2.RIGHT,true,true)
	await frames(16)
	check(blocker != null and blocker.hp < blocker.max_hp and front.hp == front.max_hp, "tropa intercepta bala")
	var blocker_hp: int = blocker.hp
	world.skills.cast(0,Vector2.RIGHT)
	await frames(16)
	check(blocker.hp < blocker_hp and front.hp == front.max_hp, "lança atinge tropa e preserva a torre")
	hero.position = world.SPAWN
	var old_hp: int = front.hp
	await frames(20)
	check(front.hp <= old_hp,"torre sem regeneração")
	front.take_damage(9999)
	check(inner.max_hp>world.rules.tower_hp and inner.power>world.rules.tower_damage,"reforço interno")
	find_unit(Kind.TOWER,1,0,true).take_damage(9999)
	check(not world.open_core(1) and core.take_damage(99)==0,"duas rotas incompletas")
	check(not world.clear_path(Vector2(2780,1156),Vector2(2900,1156)),"acesso central protegido")
	check(not world.clear_path(Vector2(2780,1596),Vector2(2900,1596)),"barreira bloqueia")
	hero.position = Vector2(2730,1596)
	hero.get_node("Combat")._select(0)
	check(world.skills.cast(0,Vector2.RIGHT),"Q diante da barreira")
	await frames(18)
	check(hero.position.x>2790 and hero.position.x<2834 and hero.dash.is_zero_approx(),"barreira interrompe Q")
	Input.action_press("move_right")
	await frames(18)
	Input.action_release("move_right")
	check(hero.position.x < 2834,"herói não atravessa barreira inimiga")
	hero.position = world.SPAWN
	hero.velocity = Vector2.ZERO
	inner.take_damage(9999)
	await frames(3)
	check(world.clear_path(Vector2(2780,1596),Vector2(2900,1596)) and not world.clear_path(Vector2(2780,696),Vector2(2900,696)),"só rota limpa abre")
	check(world.clear_path(Vector2(2780,1156),Vector2(2900,1156)),"acesso ao Coveiro pela faixa central")
	check(world.open_core(1) and world.core_factor(1)==1.25 and core.take_damage(100)==80,"defesa por torre")
	hero.position = Vector2(2860,1156)
	await frames(12)
	check(world.skills.hp < world.skills.hero.max_hp, "ataque do chefe")
	world.slam(core,hero.position)
	check(hero.rooted>0,"controle do chefe")
	core.take_damage(9999)
	check(world.finished and world.winner==0,"vitória")
	var duration: float = world.elapsed
	await frames(6)
	check(world.elapsed==duration and duration>world.opened_at and world.opened_at>0,"duração e abertura de rota")
	check(world.deaths==1 and world.jungle_kills==1,"mortes e neutros")
	check(world.get_node("Display/Summary/MatchSummary").title=="VITÓRIA","resumo final")
	change_scene_to_file("res://scenes/maps/neon_graveyard.tscn")
	await frames(8)
	world = current_scene
	check(world.elapsed<1 and world.deaths==0 and world.opened_at<0,"estatísticas reiniciadas")
	for outer in [true,false]:
		find_unit(Kind.TOWER,0,0,outer).take_damage(9999,false)
	find_unit(Kind.CORE,0,-1).take_damage(99999,false)
	await frames(5)
	check(world.finished and world.winner==1 and world.get_node("Display/Summary/MatchSummary").title=="DERROTA","derrota e placar")
	quit(int(failed))
