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

func run() -> void:
	var a = lobby("Host")
	var b = lobby("Client")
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
	await wait_for(func(): return b.duel.arena.over,"placar replicado")
	a._return_room()
	await wait_for(func(): return not b.duel and not a.duel and not b.is_ready,"retorno à sala")
	b.session.close()
	a.session.close()
	quit(0)
