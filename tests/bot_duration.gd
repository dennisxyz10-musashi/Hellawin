extends SceneTree

# O sexto controlador substitui o teclado só neste ensaio. Sem bônus de dano ou vida.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(312026)
	var extra := OS.get_cmdline_user_args().has("extra")
	var picks := [4,6,7,8,1,2] if extra else [0,1,2,3,4,5]
	if OS.get_cmdline_user_args().has("myths"):
		picks = [0,9,10,11,12,4]
	root.get_node("Music").set_meta("bot_picks",picks)
	var w = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	# Permite comparar cenários sem editar o recurso compartilhado.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("hp="):
			var factors := arg.trim_prefix("hp=").split(",")
			if factors.size()!=2 or not factors[0].is_valid_float() or not factors[1].is_valid_float() or not (float(factors[0])>=1 and float(factors[0])<=8 and float(factors[1])>=1 and float(factors[1])<=8):
				print("FALHA use hp=torres,bases com valores entre 1 e 8")
				quit(1)
				return
			w.rules = w.rules.duplicate()
			w.rules.tower_hp_3v3 = float(factors[0])
			w.rules.core_hp_3v3 = float(factors[1])
	root.add_child(w)
	print("HP torres=",w.rules.tower_hp," bases=",w.rules.core_hp)
	w.get_node("Display").process_mode = Node.PROCESS_MODE_DISABLED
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
