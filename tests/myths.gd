extends SceneTree

var failed := false
var w
var p
var enemy
var s
var c

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	print("OK " if ok else "FALHA ",label)
	failed = failed or not ok

func reset_pair(kit: int) -> void:
	p.position = Vector2(1610,696)
	enemy.position = Vector2(1670,696)
	c._select(kit)
	s.cooldowns.clear()
	s.hp = s.maximum
	enemy.get_node("Combat/Skills").hp = enemy.max_hp
	enemy.stun = 0
	enemy.pull_time = 0
	enemy.get_node("Combat").aim = Vector2.LEFT
	enemy.get_node("Combat/Skills").slow_time = 0
	enemy.get_node("Combat/Skills").slow_amount = 0

func run() -> void:
	root.get_node("Music").set_meta("bot_picks",[9,10,11,12,5,2])
	w = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	await physics_frame
	p = w.hero
	enemy = w.fighters[1]
	c = p.get_node("Combat")
	s = c.get_node("Skills")
	check(c.roster.size()==13 and s.hero.kit==9,"13 heróis no mapa")
	for kit in range(9,13):
		reset_pair(kit)
		check(not s.cast(2,Vector2.RIGHT),"ultimate bloqueada antes do nível 12 "+s.hero.hero_name)
	w.progress.xp[0] = w.progress.rules.xp_step*11
	reset_pair(9)
	s.charge = 1
	c.remaining = 0
	c.command(Vector2.RIGHT,true,false)
	check(s.charge==0 and enemy.hp<enemy.max_hp,"machado consome Momentum")
	enemy.position.x = 1635
	check(s.cast(0,Vector2.RIGHT) and p.flight.x>0,"investida de Taurus")
	s.extra.step(s,0.02)
	check(enemy.pull_time>0 and enemy.goal.x>enemy.position.x,"chifres empurram")
	check(s.cast(1,Vector2.RIGHT) and enemy.goal.x<enemy.position.x,"machado atrai")
	check(s.cast(2,Vector2.RIGHT) and s.ultimate>0,"investida prolongada")
	reset_pair(10)
	check(s.cast(0,Vector2.RIGHT) and s.extra.myths.zone_left>0,"faixa de fogo")
	s.extra.step(s,0.02)
	check(s.extra.myths.stacks(enemy)==1 and enemy.hp<enemy.max_hp,"queimadura acumula")
	check(s.cast(1,Vector2.RIGHT) and p.flight.x>0,"espiral de Boitatá")
	var before: int = enemy.hp
	check(s.cast(2,Vector2.RIGHT),"forma colossal")
	s.extra.pulse(s)
	check(enemy.hp<before,"aura de fogo")
	reset_pair(11)
	check(s.cast(0,Vector2.RIGHT) and s.extra.myths.shots.size()==3,"três serpentes")
	for i in 15:
		s.extra.step(s,1.0/60)
	check(enemy.hp<enemy.max_hp,"serpentes alcançam inimigo")
	check(s.cast(1,Vector2.RIGHT),"área corrosiva")
	s.extra.step(s,0.02)
	check(enemy.get_node("Combat/Skills").slow_time>0,"veneno desacelera")
	check(s.cast(2,Vector2.RIGHT) and enemy.stun==0,"aviso antes da petrificação")
	var brain = w.brains[1]
	brain.target = p
	brain.reaction = 1
	s.pulse = 0.15
	var evade = brain.think(w,enemy,0.01)
	check(evade.aim.x>0 and not evade.attack,"bot interrompe ataque para desviar o olhar")
	s.extra.pulse(s)
	check(enemy.stun>0,"petrifica quem encara")
	reset_pair(11)
	enemy.get_node("Combat").aim = Vector2.RIGHT
	s.cast(2,Vector2.RIGHT)
	s.extra.pulse(s)
	check(enemy.stun==0 and enemy.hp==enemy.max_hp,"virar evita o olhar")
	reset_pair(12)
	var victim = enemy.get_node("Combat/Skills")
	s.extra.myths.basic(s,enemy)
	check(is_equal_approx(victim.slow_time,s.hero.frost_seconds) and is_equal_approx(victim.slow_amount,s.hero.passive_bonus),"Permafrost respeita duração e intensidade do recurso")
	check(victim.slow_time<s.hero.cooldown,"há janela para movimentação entre golpes sem bônus")
	victim.slow_time = 0
	victim.slow_amount = 0
	check(s.cast(0,Vector2.RIGHT),"lança bola de neve")
	for i in 15:
		s.extra.step(s,1.0/60)
	check(enemy.hp<enemy.max_hp and enemy.get_node("Combat/Skills").slow_time>0,"impacto da bola de neve")
	check(s.cast(1,Vector2.RIGHT) and is_instance_valid(s.extra.myths.wall),"parede sólida criada")
	var wall = s.extra.myths.wall
	s.extra.step(s,3)
	check(wall.is_queued_for_deletion(),"parede expira")
	before = enemy.hp
	check(s.cast(2,Vector2.RIGHT),"tempestade do Yeti")
	s.extra.pulse(s)
	check(enemy.hp<before,"tempestade atinge alvo")
	w.queue_free()
	await process_frame
	quit(int(failed))
