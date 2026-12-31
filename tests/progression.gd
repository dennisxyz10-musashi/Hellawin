extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func button(action: String) -> void:
	for state in [true,false]:
		var event = InputMap.action_get_events(action)[0].duplicate()
		event.keycode = event.physical_keycode
		event.pressed = state
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func run() -> void:
	var world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await physics_frame
	var player = world.hero
	var p = world.progress
	var skills = world.skills
	var menu = world.get_node("Display/BuildMenu")
	check(p.level()==1 and not skills.cast(2,Vector2.RIGHT), "nível inicial e bloqueio")
	var allies := [Node2D.new(),Node2D.new()]
	for ally in allies:
		world.add_child(ally)
		ally.position = Vector2(3300,500)
		p.register(ally,0)
	var enemy := Node2D.new()
	world.add_child(enemy)
	enemy.position = Vector2(3300,500)
	p.register(enemy,1)
	p.rules = p.rules.duplicate()
	p.rules.creep_gold = 100
	var victim = world.spawn(world.Kind.ZOMBIE,1,1,Vector2(200,1180))
	victim.take_damage(999)
	check(p.xp[0] == 24 and p.xp[1] == 0, "XP de equipe uma vez")
	check(p.wallets[player]==105 and p.wallets[allies[0]]==30 and p.wallets[allies[1]]==30, "105 + 30 + 30")
	var distant = world.spawn(world.Kind.SKELETON,1,1,Vector2(1700,1180))
	distant.take_damage(999)
	check(p.xp[0]==24 and p.drops.size()==1 and p.drops[0].value==40,"distante sem XP e drop reduzido")
	enemy.position = p.drops[0].point
	p._physics_process(0.01)
	p._physics_process(0.01)
	check(p.wallets[enemy]==40 and p.drops.is_empty(),"outro time coleta uma vez")
	var unit = world.spawn(world.Kind.ZOMBIE,1,1,Vector2(210,1180))
	unit.take_damage(20)
	unit.take_damage(999,false)
	check(p.wallets[player]==205 and p.wallets[allies[1]]==60,"contribuição sem último golpe")
	var expired = world.spawn(world.Kind.ZOMBIE,1,1,Vector2(210,1180))
	expired.take_damage(20)
	p.clock += 7
	expired.take_damage(999,false)
	check(p.drops.size()==1 and p.xp[0]==72,"janela expirada mantém XP")
	player.position = p.drops[0].point
	p._physics_process(0.01)
	check(p.wallets[player]==245 and p.wallets[allies[0]]==72,"coleta 40 + 12 + 12")
	p.wallets[player] += 270
	await button("build_menu")
	check(paused and menu.visible,"painel abre e pausa")
	menu.purchases[0].pressed.emit()
	menu.buy_button.pressed.emit()
	check(skills.inventory.slots.size()==1 and p.wallets[player]==65 and not p.buy(player,0),"compra única")
	check(not p.buy(player,1),"saldo insuficiente")
	await button("build_menu")
	check(not paused and not menu.visible,"painel fecha")
	check(not p.choose(3,0),"talento bloqueado")
	p.xp[0]=1100
	p.changed.emit()
	check(skills.current_level()==12 and skills.cast(2,Vector2.RIGHT),"ultimate automática no 12")
	for tier in [3,6,9]:
		check(p.choose(tier,0) and not p.choose(tier,1),"escolha única " + str(tier))
	p.xp[0]=1400
	p.changed.emit()
	check(p.choose(15,2) and p.next_choice()==0 and skills.maximum==410,"ascensão e crescimento linear")
	check(p.multiplier(1)>1 and p.multiplier(0)==1,"comeback")
	var cash: int = p.wallets[player]
	player.position.x=600
	world.hit(world.units[0],player,9999)
	check(not player.visible and p.wallets[player]==cash,"morte preserva Gold")
	quit(int(failed))
