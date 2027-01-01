extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(312026)
	if OS.get_cmdline_user_args().has("myths"):
		root.get_node("Music").set_meta("bot_picks",[0,9,10,11,12,4])
	if OS.get_cmdline_user_args().has("extra"):
		root.get_node("Music").set_meta("bot_picks",[4,6,7,8,1,2])
	var w = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	var reached := {}
	var fights := {}
	var reborn := {}
	var due := {}
	var length := 60
	if OS.get_cmdline_user_args().has("long"):
		length = 600
	for second in length:
		for tick in 60:
			await physics_frame
			if w.finished:
				break
		for i in range(1,6):
			var p = w.fighters[i]
			if absf(p.position.y-w.FLOORS[w.brains[i].lane]+24)<40:
				reached[i] = true
			if p.hp<p.max_hp:
				fights[i] = true
			if not p.active:
				due.get_or_add(i,w.elapsed+w.seats[i].dead+1.1)
			elif w.seats[i].deaths>0:
				reborn[i] = true
				due.erase(i)
			if due.has(i) and w.elapsed>due[i]:
				print("FALHA renascimento atrasado ",i)
				quit(1)
				return
		if second%15==4 or w.finished:
			print("t=",second+1," onda=",w.wave," torres=",w.tower_count," equipes=",w.fighters.map(func(p): return [p.position.round(),p.hp])," renasceram=",reborn.size())
		if w.finished:
			break
	var ok: bool = reached.size()==5 and fights.size()==5 and not reborn.is_empty() and (not w.finished or w.winner in [0,1])
	print("OK " if ok else "FALHA ","rotas ",reached.keys()," combate ",fights.keys()," retorno ",reborn.keys()," vencedor ",w.winner)
	w.queue_free()
	await process_frame
	quit(int(not ok))
