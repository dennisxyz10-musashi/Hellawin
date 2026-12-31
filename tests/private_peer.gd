extends SceneTree

# Duas instâncias independentes. Inicie -- host antes de -- guest.
var stage := "inicialização"

func _initialize() -> void:
	run.call_deferred()

func tap(key: Key) -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args[0] not in ["host","guest"]:
		print("FALHA use -- host ou -- guest")
		quit(1)
		return
	var host := args[0]=="host"
	var lobby = load("res://scenes/ui/private_lobby.tscn").instantiate()
	root.add_child(lobby)
	current_scene = lobby
	lobby.bind_address = "127.0.0.1"
	lobby.port_input.text = "27492"
	create_timer(20).timeout.connect(func():
		print("FALHA tempo esgotado em ",stage)
		quit(1))
	if host:
		lobby.mode.select(0)
		lobby._on_host()
	else:
		lobby._on_join()
	stage = "entrada"
	while lobby.session.players.size()!=2:
		await process_frame
	for round_number in [1,2]:
		stage = "confirmação %d" % round_number
		lobby._on_toggle_ready()
		if host:
			while lobby.start.disabled:
				await process_frame
			lobby._start()
		while not lobby.duel:
			await process_frame
		stage = "comandos %d" % round_number
		if host:
			while lobby.duel.command.tick<15:
				await process_frame
		else:
			await create_timer(0.4).timeout
		if round_number==1:
			await tap(KEY_F3)
			var diagnostic = root.get_node("SessionMenu").diagnostics
			if not diagnostic.visible or not diagnostic.text.contains("Ping ") or lobby.duel.ping_ms()<0:
				print("FALHA painel F3 ",diagnostic.text)
				quit(1)
				return
			print("OK ",diagnostic.text)
			if not host:
				await tap(KEY_ESCAPE)
		else:
			stage = "queda ENet e retomada automática"
			if host:
				var arena = lobby.duel.arena
				var guest_id: int = lobby.duel.remote_id
				await create_timer(0.8).timeout
				arena.red.take_damage(47)
				lobby.session.peer.disconnect_peer(guest_id)
				while not lobby.duel.waiting:
					await process_frame
				while lobby.duel.waiting:
					await process_frame
				if lobby.duel.arena!=arena or lobby.duel.remote_id==guest_id:
					print("FALHA estado da retomada")
					quit(1)
					return
			else:
				var initial_id: int = lobby.multiplayer.get_unique_id()
				while lobby.duel and lobby.multiplayer.get_unique_id()==initial_id:
					await process_frame
				while not lobby.duel:
					await process_frame
			var fighter = lobby.duel.arena.red
			if lobby.round_id!=2 or fighter.hp!=fighter.max_hp-47:
				print("FALHA vida ou rodada após queda")
				quit(1)
				return
			print("OK retomada na rodada 2 com ",fighter.hp," HP")
			if host:
				await create_timer(0.5).timeout
				lobby.duel.arena.red.take_damage(9999)
			stage = "resultado"
			while not lobby.duel.arena.over:
				await process_frame
			if lobby.duel.arena.red.hp!=0 or lobby.duel.arena.get_node("Canvas/Status").text!="J1 venceu!":
				print("FALHA resultado ou vida")
				quit(1)
				return
		stage = "retorno %d" % round_number
		while lobby.duel or lobby.is_ready:
			await process_frame
		print("OK retorno da rodada ",round_number)
	if host:
		await create_timer(0.4).timeout
	lobby.session.close()
	quit(0)
