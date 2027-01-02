extends SceneTree

var failed := false
var group := []
var port := 27520

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func check(ok: bool,label: String) -> void:
	print("OK " if ok else "FALHA ",label)
	failed = failed or not ok

func until(condition: Callable,label: String) -> void:
	for i in 300:
		await process_frame
		if condition.call():
			check(true,label)
			return
	check(false,label)
	quit(1)
	await process_frame

func lobby(i: int):
	var branch := Node.new()
	branch.name = "Peer%d"%i
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var node = load("res://scenes/ui/private_lobby.tscn").instantiate()
	branch.add_child(node)
	node.bind_address = "127.0.0.1"
	node.port_input.text = str(port)
	group.append(node)
	return node

func run() -> void:
	var a = lobby(0)
	a.mode.select(1)
	a._on_host()
	var b = lobby(1)
	b._on_join()
	await until(func(): return b.session.players.size()==2 and b.session.map_mode,"modo do mapa sincronizado")
	a._on_toggle_ready()
	b._on_toggle_ready()
	await until(func(): return not a.start.disabled,"todos prontos")
	a._start()
	await until(func(): return a.duel and b.duel and not a.duel.waiting and b.duel.last_packet>0,"mapa nos dois lados")
	var w = a.duel.arena
	var standard_hp := Vector2i(w.rules.tower_hp,w.rules.core_hp)
	var v = b.duel.arena
	await frames(20)
	check(w.units.size()==25 and v.units.size()==25 and v.towers(0)==4,"primeira onda e torres")
	check(w.at_base() and v.at_base() and v.hero.position.x>3000,"bases opostas")
	var red = w.fighters[1]
	var blue = w.fighters[0]
	var red_s = red.get_node("Combat/Skills")
	var blue_s = blue.get_node("Combat/Skills")
	check(red_s._deal(blue,50)==0 and blue.hp==blue.max_hp,"base invulnerável")
	w.progress.wallets[red] = 8000
	b.duel.order(0,0,0)
	await until(func(): return v.skills.inventory.slots.size()==1,"compra autorizada na base")
	check(red_s.inventory.slots.size()==1 and v.progress.wallets[v.hero]==w.progress.wallets[red] and w.progress.wallets[blue]==0,"carteiras independentes")
	check(v.build_for(1)[0]==PackedByteArray([0]),"compra no painel público")
	b.duel.order(1,0,0)
	await until(func(): return v.skills.inventory.sales==1 and v.skills.inventory.slots.is_empty(),"venda replicada")
	check(v.build_for(1)[0].is_empty(),"venda no painel público")
	check(not w.trade(1,2,1,3),"talento bloqueado antes do marco")
	w.progress.xp[1] = w.progress.rules.xp_step*2
	w.progress.changed.emit()
	await until(func(): return v.progress.next_choice()==3,"talento disponível para o convidado")
	var panel = v.get_node("TalentMenu")
	panel.open_menu()
	check(panel.panel.visible and not paused,"talentos do convidado não pausam a rede")
	panel._pick(3,0)
	await until(func(): return v.progress.talents.has(3) and v.progress.level()==3,"talento e nível do time vermelho")
	check(blue_s.current_level()==1 and red_s.current_level()==3 and not red_s.cast(2,Vector2.LEFT),"nível por time e bloqueio da ultimate")
	var x: float = red.position.x
	Input.action_press("move_left")
	await until(func(): return red.position.x<x-10 and v.hero.position.x<x-5,"comando do convidado")
	Input.action_release("move_left")
	await frames(5)
	red.position = Vector2(1500,696)
	blue.position = Vector2(1270,696)
	red.velocity = Vector2.ZERO
	blue.velocity = Vector2.ZERO
	await until(func(): return not v.fighters[0].visible and not w.snapshot(1).actors.has(0) and blue.visible,"névoa remove o oponente do pacote")
	b.duel.order(0,1,0)
	await frames(8)
	check(red_s.inventory.slots.is_empty(),"host bloqueia compra fora da base")
	red.position = Vector2(1350,696)
	await until(func(): return v.fighters[0].visible and w.snapshot(1).actors.has(0),"visão na mesma ponte")
	var hp: int = blue.hp
	red.get_node("Combat").command(Vector2.LEFT,true,false)
	await frames(18)
	check(blue.hp<hp and v.fighters[0].hp==blue.hp,"ataque do vermelho no azul")
	var mob = w.spawn(w.Kind.ZOMBIE,0,0,Vector2(1330,720))
	var gold: int = w.progress.wallets[red]
	red_s._deal(mob,9999)
	check(w.snapshot(1).actors[1][0].back()>0,"acerto confirmado ao autor remoto")
	check(w.snapshot(0).actors[1][0].back()==0,"rival não recebe confirmação da mira")
	check(w.progress.wallets[red]>gold and w.seats[1].kills==1,"crédito de tropas para o convidado")
	w._hit_player(red,9999)
	await frames(9)
	check(v.respawn>0 and not v.hero.visible,"morte e contagem de retorno")
	w.seats[1].dead = 0.02
	await frames(10)
	check(red.active and v.at_base() and v.hero.hp==red.max_hp,"renascimento na própria base")
	red.position = Vector2(1660,1596)
	Input.action_press("build_menu")
	await frames(50)
	red.take_damage(10)
	await frames(6)
	check(w.seats[1].returning<0.2,"dano interrompe retorno do convidado")
	await frames(184)
	Input.action_release("build_menu")
	check(w.at_base(red),"retorno de três segundos")
	var round_id: int = a.round_id
	b._lost()
	await until(func(): return a.duel.waiting,"mapa congelado ao cair")
	var paused_at: float = w.elapsed
	await frames(10)
	check(w.elapsed==paused_at,"relógio congelado")
	await until(func(): return b.duel and not a.duel.waiting and b.duel.last_packet>0,"retomada do mapa")
	v = b.duel.arena
	check(b.round_id==round_id and v.progress.talents.has(3) and v.skills.inventory.sales==1 and v.progress.wallets[v.hero]==w.progress.wallets[red],"reconexão restaura progressão")
	var core = w.units.filter(func(u): return u.kind==w.Kind.CORE and u.team==0)[0]
	check(core.take_damage(99999)==0,"guardião selado")
	red.get_node("Combat").hit_time = 0
	red_s._deal(core,10)
	check(red.get_node("Combat").hit_time==0,"guardião selado não confirma acerto")
	core.marked = Vector2(630,1156)
	core.slam_left = 0.22
	v._sync_units(w.snapshot(1).units)
	var replica = v.replicas[core.network_id]
	check(is_equal_approx(replica.slam_left,0.22) and replica.warning==0,"impacto do núcleo replicado sem duplicar aviso")
	core.marked = w.FOG[0].get_center()
	red.position = Vector2(2900,1156)
	v._sync_units(w.snapshot(1).units)
	check(replica.slam_left==0 and replica.marked==Vector2.ZERO,"impacto oculto não vaza posição")
	core.slam_left = 0
	for outer in [true,false]:
		for unit in w.units.duplicate():
			if unit.kind==w.Kind.TOWER and unit.team==0 and unit.lane==0 and unit.outer==outer:
				unit.take_damage(99999,true,0,red)
	await frames(10)
	check(v.open_core(0) and not v.gates.has(Vector2i(0,2)),"abertura do guardião replicada")
	core.take_damage(99999,true,0,red)
	await until(func(): return v.finished and v.winner==1 and w.winner==1,"vitória sincronizada")
	b.leave_round()
	await until(func(): return not a.duel and not b.duel,"retorno à sala")
	for i in range(2,6):
		var client = lobby(i)
		client._on_join()
		await until(func(): return client.session.players.size()==i+1,"entrada J%d"%(i+1))
		if i%2==0:
			check(a.start.disabled,"aguarda equipes equilibradas")
		if i==3:
			await frames(8)
			for member in group:
				member._on_toggle_ready()
			await until(func(): return not a.start.disabled,"quatro confirmações")
			a._start()
			await until(func(): return group.all(func(c): return c.duel and not c.duel.waiting and c.duel.arena.fighters.size()==4),"2v2 iniciado")
			await until(func(): return client.duel.last_packet>0,"estado recebido no 2v2")
			check(Vector2i(client.duel.arena.rules.tower_hp,client.duel.arena.rules.core_hp)==standard_hp,"2v2 preserva a vida do 1v1")
			client.leave_round()
			await until(func(): return group.all(func(c): return not c.duel),"retorno do 2v2")
	await frames(8)
	a.mode.select(2)
	a._mode_changed(2)
	await until(func(): return group.all(func(c): return c.session.full_team and c.draft.visible),"seleção 3v3 nos seis computadores simulados")
	check(group[1].draft.hero_buttons[0].disabled,"herói do anfitrião indisponível")
	group[1].draft.hero_buttons[8].pressed.emit()
	await until(func(): return group.all(func(c): return c.draft.hero_buttons[8].disabled or c.hero_idx==8) and group[1].hero_idx==8,"Jack reservado em todas as telas")
	for i in range(2,6):
		var chosen := 7+i
		group[i].draft.hero_buttons[chosen].pressed.emit()
		await until(func(): return group[i].hero_idx==chosen and a.draft.hero_buttons[chosen].disabled,"reserva do kit "+str(chosen))
	for client in group:
		client.draft.confirm_btn.pressed.emit()
	await until(func(): return not a.start.disabled,"seis confirmações")
	a.draft.confirm_btn.pressed.emit()
	await until(func(): return group.all(func(c): return c.session.drawn_map==0 and c.draft.launching and c.draft.map_status.text.contains("NEON GRAVEYARD")),"sorteio único para todos")
	await until(func(): return group.all(func(c): return c.duel and not c.duel.waiting and c.duel.last_packet>=0 if c!=a else c.duel!=null and not c.duel.waiting),"seis participantes no mapa")
	w = a.duel.arena
	await frames(15)
	var roster := {}
	for i in 6:
		var scene = group[i].duel.arena
		roster[scene.skills.hero.kit]=true
		check(scene.fighters.size()==6 and scene.local_slot==i and scene.hero==scene.fighters[i] and scene.progress.local_team==i%2,"equipe e câmera de J%d"%(i+1))
	check(roster.size()==6,"seis heróis únicos")
	check(roster.has_all([9,10,11,12]),"quatro novos heróis em rede")
	var red_map: Minimap = group[1].duel.arena.get_node("Display/Minimap")
	check(red_map.visible_markers().any(func(m): return m.kind==Minimap.SELF and m.team==1),"minimapa identifica jogador vermelho")
	check(w.rules.tower_hp==roundi(standard_hp.x*w.rules.tower_hp_3v3) and w.rules.core_hp==roundi(standard_hp.y*w.rules.core_hp_3v3),"escala de vida exclusiva do 3v3")
	check(group[1].duel.arena.units.all(func(u): return (u.kind!=w.Kind.CORE or u.max_hp==w.rules.core_hp) and (u.kind!=w.Kind.TOWER or u.max_hp==w.rules.tower_hp)),"vida das estruturas replicada")
	var ally = w.fighters[2]
	w.hero.position = Vector2(1260,696)
	ally.position = Vector2(1320,696)
	check(w.skills._deal(ally,100)==0 and ally.hp==ally.max_hp,"sem fogo amigo")
	check(not w.snapshot(1).actors.has(0),"oculto dos três inimigos")
	var hidden_view: Dictionary = w.snapshot(1)
	check(hidden_view.builds.size()==6 and hidden_view.builds[0].size()==2 and hidden_view.builds[0][0] is PackedByteArray and hidden_view.builds[0][1] is Dictionary,"build pública sem posição ou vida")
	await frames(10)
	check(red_map.visible_markers().filter(func(m): return m.kind==Minimap.HERO and m.team==0).size()==1,"minimapa remoto descarta as posições ocultas")
	w.fighters[5].position = Vector2(1340,696)
	await frames(10)
	check(group[1].duel.arena.fighters[0].visible and group[3].duel.arena.fighters[0].visible,"visão da ponte compartilhada por equipe")
	check(red_map.visible_markers().filter(func(m): return m.kind==Minimap.HERO and m.team==0).size()==3,"visão da equipe chega ao minimapa vermelho")
	w.progress.xp[0]=w.progress.rules.xp_step*3
	w.progress.changed.emit()
	await frames(9)
	check(group[2].duel.arena.progress.level()==4 and group[4].duel.arena.progress.level()==4 and group[5].duel.arena.progress.level()==1,"XP coletivo separado no 3v3")
	group[4]._lost()
	await until(func(): return a.duel.waiting,"pausa no 3v3")
	await until(func(): return group[4].duel and not a.duel.waiting and group[4].duel.last_packet>0,"retomada dos seis jogadores")
	check(group[4].duel.arena.local_slot==4 and a.duel.peers.size()==5,"retomada mantém o time")
	group[5].leave_round()
	await until(func(): return group.all(func(c): return not c.duel),"seis retornam à sala")
	await until(func(): return group.all(func(c): return c.draft.visible and not c.is_ready and c.session.drawn_map==-1),"nova seleção após a partida")
	group[5].session.close()
	await until(func(): return a.session.players.size()==5,"libera a vaga na seleção")
	for i in 5:
		group[i]._on_toggle_ready()
	await until(func(): return a.session.all_ready(),"cinco confirmações")
	check(a.start.disabled,"3v3 não inicia com vaga vazia")
	for client in group:
		client.session.close()
	quit(int(failed))
