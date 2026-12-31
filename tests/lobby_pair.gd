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
	b.session.close()
	a.session.close()
	quit(0)
