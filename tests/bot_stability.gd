extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	failed = failed or not ok
	print("OK " if ok else "FALHA ",message)

func run() -> void:
	var picks := [8,7,6,0,2,1]
	root.get_node("Music").set_meta("bot_picks",picks)
	var w = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	for tick in 3:
		await physics_frame
	check(not w.online_match and w.brains.size()==5 and w.progress.teams.size()==6,"partida offline e equipes completas")
	var enemy = w.fighters[1]
	var ally = w.fighters[2]
	var s = enemy.get_node("Combat/Skills")
	check(s.current_level()==1 and not s.cast(2,Vector2.LEFT),"ultimate bloqueada no início")
	check(s._deal(w.hero,20)==0,"jogador protegido na base")
	enemy.position = Vector2(1550,696)
	w.hero.position = Vector2(1600,696)
	ally.position = Vector2(1640,696)
	check(w.brains[1]._pick(w,enemy)==w.hero,"jogador pode ser alvo")
	check(s._deal(w.hero,30)>0 and w.hero.hp<w.hero.max_hp,"bot causa dano ao jogador")
	check(w.skills._deal(ally,40)==0 and w.skills._deal(enemy,40)>0,"jogador atinge adversário e poupa aliado")
	enemy.position = Vector2(1270,696)
	check(not w.brains[2]._valid(w,ally,enemy),"IA respeita a névoa")
	ally.position = Vector2(1280,696)
	check(w.brains[2]._valid(w,ally,enemy),"aliado na ponte revela inimigo")
	var tower = w.units.filter(func(u): return u.kind==w.Kind.TOWER and u.outer and u.team==0 and u.lane==0)[0]
	enemy.position = Vector2(955,696)
	check(w.can_attack(tower,enemy),"torre pode atacar bot")
	w.progress.xp[1] = 11*w.progress.rules.xp_step
	w.progress.changed.emit()
	check(s.current_level()==12 and w.skills.current_level()==1,"nível individual por equipe")
	for cycle in 3:
		for i in 6:
			var p = w.fighters[i]
			p.position = Vector2(1500+i*55,696)
			w._hit_player(p,99999)
			w._hit_player(p,99999)
			w.seats[i].dead = 0.15
		await physics_frame
		await physics_frame
		check(w.fighters.all(func(p): return not p.active and not p.visible and p.get_node("CollisionShape2D").disabled),"morte desativa colisores %d"%cycle)
		check(w.seats.all(func(t): return t.deaths==cycle+1),"uma morte por jogador %d"%cycle)
		for tick in 12:
			await physics_frame
		check(w.fighters.all(func(p): return p.active and p.visible and not p.get_node("CollisionShape2D").disabled and p.hp==p.max_hp),"renascimento dos seis %d"%cycle)
	var shop = w.get_node("Display/BuildMenu")
	var event := InputEventAction.new()
	event.action = "build_menu"
	event.pressed = true
	shop._input(event)
	check(paused and shop.visible,"loja pausa a partida offline")
	shop._close()
	check(not paused,"fechar loja retoma partida")
	Input.action_press("move_right")
	for tick in 12:
		await physics_frame
	Input.action_release("move_right")
	check(w.hero.position.x>w.SPAWN.x+10,"controle após renascer")
	for outer in [true,false]:
		for u in w.units.duplicate():
			if u.kind==w.Kind.TOWER and u.team==1 and u.lane==0 and u.outer==outer:
				u.take_damage(99999,true,0,w.hero)
	var core = w.units.filter(func(u): return u.kind==w.Kind.CORE and u.team==1)[0]
	# Reproduz o golpe final, partindo da passagem superior do lado inimigo.
	for slot in [1,3,5]:
		w.fighters[slot].position = Vector2(1700,696)
		w._hit_player(w.fighters[slot],99999)
		w.seats[slot].dead = 10.0
	core.hp = 1
	ally.position = Vector2(w.WIDTH-755,696)
	ally.velocity = Vector2.ZERO
	for i in 360:
		await physics_frame
		if w.finished:
			break
	check(w.finished and ally.position.y>1000,"bot desce pela passagem e finaliza o Coveiro")
	await process_frame
	check(w.finished and w.winner==0 and w.fighters.all(func(p): return p.process_mode==Node.PROCESS_MODE_DISABLED),"vitória para todos os combatentes")
	reload_current_scene()
	await scene_changed
	await physics_frame
	check(current_scene.fighters.map(func(p): return p.get_node("Combat").index)==picks and current_scene.brains.size()==5 and not current_scene.finished,"reinício mantém escalação sem duplicar bots")
	current_scene.queue_free()
	await process_frame
	quit(int(failed))
