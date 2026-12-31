extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func lobby(label: String):
	var branch := Node.new()
	branch.name = label
	root.add_child(branch)
	set_multiplayer(SceneMultiplayer.new(),branch.get_path())
	var node = preload("res://scenes/ui/private_lobby.tscn").instantiate()
	branch.add_child(node)
	node.bind_address = "127.0.0.1"
	node.port_input.text = "27491"
	return node

func wait_for(condition: Callable,label: String) -> void:
	for i in 240:
		await process_frame
		if condition.call():
			print("OK ",label)
			return
	print("FALHA ",label)
	quit(1)
	await process_frame

func effect(guest, script):
	for node in guest.duel.effects.copies.values():
		if node.get_script()==script:
			return node
	return null

func run() -> void:
	var a = lobby("Host")
	var b = lobby("Client")
	a.mode.select(0)
	a._on_host()
	b._on_join()
	await wait_for(func(): return a.session.players.size()==2 and b.session.players.size()==2 and b.hero_idx==1,"registro e escolha única")
	b._on_cycle_hero()
	await wait_for(func(): return b.hero_idx==2 and a.roster_label.text.contains("Frank"),"troca sincronizada")
	a._on_toggle_ready()
	b._on_toggle_ready()
	await wait_for(func(): return a.session.all_ready() and b.session.all_ready(),"prontidão dos dois")
	b.session.close()
	await wait_for(func(): return not a.session.all_ready(),"desconexão")
	b._on_join()
	await wait_for(func(): return b.session.players.size()==2 and b.hero_idx==2 and not b.is_ready,"reconexão preserva herói")
	b._on_toggle_ready()
	await wait_for(func(): return not a.start.disabled,"habilita partida")
	a._start()
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>0,"duelo conectado")
	await wait_for(func(): return a.duel.ping_ms()>=0 and b.duel.ping_ms()>=0,"ping disponível nos dois lados")
	a.duel.arena.blue.get_node("Combat/Skills").cast(0,Vector2.RIGHT)
	await wait_for(func(): return b.duel.arena.blue.get_node("Combat/Skills").rushing>0,"investida do Lycan replicada")
	await wait_for(func(): return b.duel.arena.blue.get_node("Combat/Skills").rushing==0,"fim da investida replicado")
	var first: float = a.duel.arena.red.position.x
	Input.action_press("move_left")
	await wait_for(func(): return b.duel.arena.red.position.x < first-30,"movimento do cliente validado e replicado")
	Input.action_release("move_left")
	a.duel.arena.red.position.x = a.duel.arena.blue.position.x+85
	a.duel.arena.red.velocity = Vector2.ZERO
	a.duel.arena.blue.velocity = Vector2.ZERO
	a.duel.arena.blue.get_node("Combat/Input").set_physics_process(false)
	Input.action_press("attack")
	await wait_for(func(): return b.duel.arena.blue.hp<320 and a.duel.arena.blue.hp==b.duel.arena.blue.hp,"ataque do cliente com dano calculado pelo host")
	Input.action_release("attack")
	a.duel.arena.red.take_damage(9999)
	await wait_for(func(): return b.duel.arena.over and b.duel.arena.red.hp==0 and b.duel.arena.get_node("Canvas/Status").text=="J1 venceu!","placar replicado")
	a._return_room()
	await wait_for(func(): return not b.duel and not a.duel and not b.is_ready,"retorno à sala")
	await wait_for(func(): return not a.is_ready and a.start.disabled and b.hero_idx==2,"sala preserva Frank e exige nova confirmação")
	a._on_toggle_ready()
	b._on_toggle_ready()
	await wait_for(func(): return not a.start.disabled and b.session.all_ready(),"nova confirmação dos dois")
	a._start()
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>0,"revanche sem reconectar")
	await wait_for(func():
		for peer in [a,b]:
			var arena = peer.duel.arena
			if arena.over or arena.blue.hp!=320 or arena.red.get_node("Combat").definition.hero_name!="Frank":
				return false
			if arena.red.hp!=arena.red.get_node("Combat/Skills").maximum:
				return false
		return true,"revanche com vida restaurada e resultado anterior limpo")
	a.duel.arena.blue.take_damage(9999)
	await wait_for(func(): return b.duel.arena.over and b.duel.arena.blue.hp==0 and b.duel.arena.get_node("Canvas/Status").text=="J2 venceu!","resultado invertido na revanche")
	a._return_room()
	await wait_for(func(): return not a.duel and not b.duel,"retorno após revanche")
	a._on_toggle_ready()
	b._on_toggle_ready()
	await wait_for(func(): return not a.start.disabled,"terceira rodada disponível")
	a._start()
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>2,"comandos em trânsito")
	var previous_round: int = a.round_id
	a.leave_round()
	await wait_for(func(): return not a.duel and not b.duel and not b.is_ready,"saída antes do placar")
	for i in 12:
		await process_frame
	a._on_toggle_ready()
	b._on_toggle_ready()
	await wait_for(func(): return not a.start.disabled,"prontidão após interrupção")
	a._start()
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>0,"nova rodada após interrupção")
	var tick: int = a.duel.command.tick
	b.duel.send_controls.rpc_id(1,previous_round,999999,1.0,false,false,false,Vector2.RIGHT,true,7)
	a.duel.result.rpc_id(a.duel.remote_id,previous_round,[],[],"Resultado antigo")
	b._request_return.rpc_id(1,previous_round)
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>tick+5 and a.duel.command.tick<999999 and not b.duel.arena.over,"ignora comandos, resultado e saída da rodada anterior")
	b.leave_round()
	await wait_for(func(): return not a.duel and not b.duel and not a.is_ready and not b.is_ready,"convidado volta à sala sem desconectar")
	a._on_toggle_ready()
	b._on_toggle_ready()
	await wait_for(func(): return not a.start.disabled,"prontos após saída do convidado")
	a._start()
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>0,"duelo antes da queda")
	var original = a.duel.arena
	var saved_round: int = a.round_id
	original.red.take_damage(67)
	var skills = original.blue.get_node("Combat/Skills")
	skills.cast(1,Vector2.RIGHT)
	var wave_script = preload("res://scripts/systems/shockwave.gd")
	await wait_for(func(): return original.red.is_on_floor(),"Frank no piso")
	original.red.get_node("Combat/Skills").cast(2,Vector2.LEFT)
	await wait_for(func(): return effect(b,wave_script)!=null,"soco e onda de Frank no convidado")
	b._lost()
	await wait_for(func(): return a.duel and a.duel.waiting and not b.duel,"queda pausa a mesma rodada")
	var remaining: float = skills.cooldowns[skills.hero.skill_b]
	var frozen_wave = original.get_children().filter(func(n): return n.get_script()==wave_script)[0]
	var frozen_age: float = frozen_wave.age
	var stranger = lobby("Stranger")
	stranger._on_join()
	await wait_for(func(): return not stranger.local_token.is_empty(),"outro cliente conectado ao transporte")
	var pos: Vector2 = original.red.position
	for i in 15:
		await physics_frame
	await wait_for(func(): return stranger.duel==null and stranger.session.players.is_empty() and a.session.players.size()==2 and a.duel.waiting,"outra sessão não assume o duelo")
	stranger.session.close()
	await wait_for(func(): return frozen_wave.age==frozen_age,"onda congelada até a reconexão")
	await wait_for(func(): return a.duel.waiting and skills.cooldowns[skills.hero.skill_b]==remaining and original.red.position==pos,"tempo, posição e recargas congelados")
	await wait_for(func(): return b.duel and not a.duel.waiting and a.duel.command.tick>0,"reconexão automática devolve controle")
	await wait_for(func(): return a.duel.arena==original and b.round_id==saved_round and b.hero_idx==2 and b.duel.arena.red.hp==original.red.hp and original.red.hp<original.red.max_hp and b.duel.arena.red.position.is_equal_approx(pos),"mesma rodada, herói, vida e posição")
	var mirror = b.duel.arena.blue.get_node("Combat/Skills")
	await wait_for(func(): return effect(b,wave_script)!=null and effect(b,wave_script).age>=frozen_age and mirror.cooldowns.get(mirror.hero.skill_b,0)>0,"onda em curso e recarga recuperadas")
	var frozen_id: int = frozen_wave.get_instance_id()
	await wait_for(func(): return effect(b,wave_script)==null and not is_instance_id_valid(frozen_id),"onda expira após o alcance efetivo")
	b.leave_round()
	await wait_for(func(): return not a.duel and not b.duel and not b.is_ready,"sala após recuperação")
	b._on_cycle_hero()
	await wait_for(func(): return b.hero_idx==3 and a.roster_label.text.contains("Saci"),"troca após reconexão")
	b._on_cycle_hero()
	await wait_for(func(): return b.hero_idx==4 and a.roster_label.text.contains("Phantom"),"Phantom confirmado no anfitrião")
	a._on_toggle_ready()
	b._on_toggle_ready()
	await wait_for(func(): return not a.start.disabled,"prontos após reconexão")
	a._start()
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>0,"nova partida após queda")
	var host_skill = a.duel.arena.red.get_node("Combat/Skills")
	var guest_skill = b.duel.arena.red.get_node("Combat/Skills")
	host_skill.cast(0,Vector2.LEFT)
	await wait_for(func(): return guest_skill.rift_time>0 and guest_skill.rift_center.is_equal_approx(host_skill.rift_center),"fenda do Phantom na mesma posição")
	await wait_for(func(): return guest_skill.rift_time<=0,"fim da fenda replicado")
	b.leave_round()
	await wait_for(func(): return not a.duel and not b.duel,"encerra teste na sala")
	a.session.reserve_hero(a.local_token,HeroDefinition.Kit.VESPER)
	a.session.reserve_hero(b.ticket,HeroDefinition.Kit.JACK)
	a.session.broadcast_lobby()
	await wait_for(func(): return a.hero_idx==1 and b.hero_idx==8,"Vesper e Jack selecionados")
	a._on_toggle_ready()
	b._on_toggle_ready()
	await wait_for(func(): return not a.start.disabled,"prontos para efeitos")
	a._start()
	await wait_for(func(): return a.duel and b.duel and a.duel.command.tick>0,"rodada de efeitos")
	var arena = a.duel.arena
	var strike = preload("res://scripts/systems/strike.gd")
	var pumpkin = preload("res://scripts/systems/pumpkin.gd")
	var flash = preload("res://scripts/q_effect.gd")
	arena.blue.get_node("Combat/Skills").cast(0,Vector2.RIGHT)
	await wait_for(func(): return effect(b,flash)!=null and effect(b,strike)!=null and effect(b,strike).pierces and effect(b,strike).stats.kit==HeroDefinition.Kit.VESPER,"Q e lança da Vesper replicados")
	await wait_for(func(): return effect(b,strike)!=null and effect(b,strike).effect_time>0 and b.duel.arena.blue.get_node("Combat/Skills").effect_time>0,"tempo das animações enviado pelo anfitrião")
	await wait_for(func(): return effect(b,strike)==null,"lança removida pelo anfitrião")
	arena.blue.get_node("Combat").command(Vector2.RIGHT,true,false)
	await wait_for(func(): return effect(b,strike)!=null and not effect(b,strike).pierces and not effect(b,strike).can_process(),"ataque visual sem segunda simulação")
	arena.red.get_node("Combat/Skills").cast(0,Vector2.LEFT)
	await wait_for(func(): return b.duel.effects.copies.values().filter(func(n): return n.get_script()==pumpkin).size()==3,"três bombas de Jack")
	await wait_for(func(): return effect(b,pumpkin)!=null and effect(b,pumpkin).burst,"explosão das bombas")
	await wait_for(func(): return b.duel.effects.copies.is_empty(),"efeitos encerrados nos dois lados")
	arena.red.get_node("Combat/Skills").cast(1,Vector2.LEFT)
	await wait_for(func(): return effect(b,pumpkin)!=null and effect(b,pumpkin).mode==pumpkin.Mode.MINE,"mina de Jack")
	b._lost()
	await wait_for(func(): return a.duel and a.duel.waiting,"espera pelo convidado")
	a.duel.time_left = 0.05
	await wait_for(func(): return not a.duel and a.session.players.size()==1 and not a.session.in_match,"prazo esgotado libera a vaga")
	b.retry_left = 0
	b.session.close()
	a.session.close()
	if DisplayServer.get_name() != "headless":
		var player := root.get_node("Music") as AudioStreamPlayer
		player.stop()
		player.stream = null
		await create_timer(0.35).timeout
	quit(0)
