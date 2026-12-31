extends SceneTree

# O sexto controlador substitui o teclado só neste ensaio. Sem bônus de dano ou vida.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(312026)
	var extra := OS.get_cmdline_user_args().has("extra")
	var picks := [4,6,7,8,1,2] if extra else [0,1,2,3,4,5]
	root.get_node("Music").set_meta("bot_picks",picks)
	var w = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	w.brains[0] = w.Brain.new(0)
	var first := -1
	var breach := -1
	for second in 1500:
		for tick in 60:
			await physics_frame
			if w.finished:
				break
		if first<0 and w.towers(0)+w.towers(1)<8:
			first = ceili(w.elapsed)
		if breach<0 and (w.open_core(0) or w.open_core(1)):
			breach = ceili(w.elapsed)
		if second%60==59 or w.finished:
			print("t=",roundi(w.elapsed)," torres=",w.tower_count," bases=",w.units.filter(func(u): return u.kind==w.Kind.CORE).map(func(u): return [u.team,u.hp])," mortes=",w.seats.map(func(s): return s.deaths))
		if w.finished:
			break
	print("MEDICAO elenco=",picks," primeira=",first," abertura=",breach," segundos=",roundi(w.elapsed)," vencedor=",w.winner)
	var valid: bool = w.finished and w.winner in [0,1] and breach>=first and first>0
	w.queue_free()
	await process_frame
	quit(0 if valid else 2)
