extends "res://tests/private_peer.gd"

func run() -> void:
	var host := OS.get_cmdline_user_args().has("host")
	var lobby = load("res://scenes/ui/private_lobby.tscn").instantiate()
	root.add_child(lobby)
	current_scene = lobby
	lobby.bind_address = "127.0.0.1"
	lobby.port_input.text = "27521"
	create_timer(25).timeout.connect(func():
		print("FALHA tempo esgotado em ",stage)
		quit(1))
	if host:
		lobby.mode.select(1)
		lobby._on_host()
	else:
		lobby._on_join()
	stage = "sala"
	while lobby.session.players.size()!=2 or not lobby.session.map_mode:
		await process_frame
	lobby._on_toggle_ready()
	if host:
		while lobby.start.disabled:
			await process_frame
		lobby._start()
	stage = "mapa"
	while not lobby.duel or lobby.duel.waiting or (not host and lobby.duel.last_packet<1):
		await process_frame
	var w = lobby.duel.arena
	var red = w.fighters[1]
	var x: float = red.position.x
	stage = "loja"
	if host:
		w.progress.wallets[red] = 8000
	else:
		while w.progress.wallets[red]<8000:
			await process_frame
		await tap(KEY_F)
		var menu = w.get_node("Display/BuildMenu")
		if not menu.visible or paused:
			print("FALHA loja em rede")
			quit(1)
			return
		menu._select(0)
		menu._buy()
		menu._close()
	while red.get_node("Combat/Skills").inventory.slots.size()!=1:
		await process_frame
	print("OK compra")
	stage = "movimento"
	if not host:
		Input.action_press("move_left")
	while red.position.x>x-90:
		await process_frame
	Input.action_release("move_left")
	print("OK movimento")
	stage = "retomada"
	if host:
		await create_timer(0.6).timeout
		lobby.session.peer.disconnect_peer(lobby.duel.peers.keys()[0])
		while not lobby.duel.waiting:
			await process_frame
		while lobby.duel.waiting:
			await process_frame
	else:
		var initial_id: int = lobby.multiplayer.get_unique_id()
		while lobby.duel and lobby.multiplayer.get_unique_id()==initial_id:
			await process_frame
		while not lobby.duel or lobby.duel.last_packet<1:
			await process_frame
		w = lobby.duel.arena
		red = w.fighters[1]
	if red.position.x>x-90 or red.get_node("Combat/Skills").inventory.slots.size()!=1:
		print("FALHA restauração")
		quit(1)
		return
	print("OK retomada")
	stage = "resultado"
	if host:
		await create_timer(0.7).timeout
		for outer in [true,false]:
			for u in w.units.duplicate():
				if u.kind==w.Kind.TOWER and u.team==0 and u.lane==0 and u.outer==outer:
					u.take_damage(99999,true,0,red)
		for u in w.units.duplicate():
			if u.kind==w.Kind.CORE and u.team==0:
				u.take_damage(99999,true,0,red)
	while not w.finished or w.winner!=1:
		await process_frame
	print("OK vitória")
	if not host:
		lobby.leave_round()
	while lobby.duel:
		await process_frame
	if host:
		await create_timer(0.4).timeout
	lobby.session.close()
	quit(0)
