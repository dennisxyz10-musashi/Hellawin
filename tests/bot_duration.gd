extends SceneTree

# O sexto controlador substitui o teclado só neste ensaio. Sem bônus de dano ou vida.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var trial_seed := 312026
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("seed=") and arg.trim_prefix("seed=").is_valid_int():
			trial_seed = int(arg.trim_prefix("seed="))
	seed(trial_seed)
	print("SEMENTE ",trial_seed)
	var extra := OS.get_cmdline_user_args().has("extra")
	var picks := [4,6,7,8,1,2] if extra else [0,1,2,3,4,5]
	if OS.get_cmdline_user_args().has("myths"):
		picks = [0,9,10,11,12,4]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("picks="):
			var ids := arg.trim_prefix("picks=").split(",")
			picks.clear()
			for id in ids:
				if not id.is_valid_int() or int(id)<0 or int(id)>=HeroDefinition.Kit.size() or picks.has(int(id)):
					break
				picks.append(int(id))
			if picks.size()!=6 or ids.size()!=6:
				print("FALHA picks exige seis heróis diferentes")
				quit(1)
				return
	if OS.get_cmdline_user_args().has("mirror"):
		if OS.get_cmdline_user_args().has("swap"):
			print("FALHA escolha mirror ou swap")
			quit(1)
			return
		# Assentos 0/1 fazem cobertura, 2/5 começam no alto, 4/3 embaixo.
		picks = [picks[1],picks[0],picks[5],picks[4],picks[3],picks[2]]
	elif OS.get_cmdline_user_args().has("swap"):
		for i in range(0,6,2):
			var left: int = picks[i]
			picks[i] = picks[i+1]
			picks[i+1] = left
	root.get_node("Music").set_meta("bot_picks",picks)
	print("ELENCO ",picks)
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
	var approaches := [0,0]
	var pressure := [0,0,0,0,0,0]
	var defense := [0,0]
	var joint := [0,0]
	var changes := [0,0]
	var lanes := [-1,-1,-1,-1,-1,-1]
	var after_death := [false,false,false,false,false,false]
	var last_switch := [-100,-100,-100,-100,-100,-100]
	var respawn_changes := [0,0]
	var quick_returns := [0,0]
	var transit := [0,0]
	var traveling := [false,false,false,false,false,false]
	var threatened := [0,0]
	var covered := [0,0]
	var retreats := [0,0]
	var deaths := [0,0]
	var last_dead := [0,0,0,0,0,0]
	var siege := [0,0]
	var exposed := [0,0]
	var cores := [null,null]
	for unit in w.units:
		if unit.kind==w.Kind.CORE:
			cores[unit.team] = unit
	var previous := [w.rules.core_hp,w.rules.core_hp]
	for second in 1500:
		for tick in 60:
			await physics_frame
			if w.finished:
				break
		var attackers := [0,0]
		for i in w.fighters.size():
			var team: int = i%2
			var hero = w.fighters[i]
			var brain = w.brains[i]
			if w.seats[i].deaths != last_dead[i]:
				after_death[i] = true
				last_switch[i] = -100
				traveling[i] = false
			if w.living(hero):
				if lanes[i] >= 0 and lanes[i] != brain.lane:
					if after_death[i]:
						respawn_changes[team] += 1
					else:
						changes[team] += 1
						if second - last_switch[i] <= 8:
							quick_returns[team] += 1
						last_switch[i] = second
						traveling[i] = true
				lanes[i] = brain.lane
				after_death[i] = false
				if traveling[i]:
					if absf(hero.position.y-w.FLOORS[brain.lane]) <= 130:
						traveling[i] = false
					else:
						transit[team] += 1
			if brain.defending and w.living(hero):
				defense[team] += 1
			if w.open_core(1-team) and w._mirror(team,hero.position.x)>w.WIDTH-1040:
				if w.living(hero):
					approaches[team] += 1
					pressure[i] += 1
					attackers[team] += 1
					if w.brains[i].fallback:
						retreats[team] += 1
				deaths[team] += w.seats[i].deaths-last_dead[i]
			last_dead[i] = w.seats[i].deaths
		# Uma amostra por torre externa com herói inimigo no alcance.
		for tower in w.units:
			if tower.kind != w.Kind.TOWER or not tower.outer or tower.hp <= 0:
				continue
			var enemy_near := false
			var ally_near := false
			for slot in w.fighters.size():
				var fighter = w.fighters[slot]
				if not w.living(fighter) or fighter.position.distance_to(tower.position) > tower.reach:
					continue
				if slot % 2 == tower.team:
					ally_near = true
				else:
					enemy_near = true
			if enemy_near:
				threatened[tower.team] += 1
				if ally_near:
					covered[tower.team] += 1
		for side in 2:
			if attackers[side]>=2:
				joint[side] += 1
			var life: int = cores[side].hp if is_instance_valid(cores[side]) else 0
			if w.open_core(side):
				exposed[side] += 1
				if life<previous[side]:
					siege[side] += 1
			previous[side] = life
		if first<0 and w.towers(0)+w.towers(1)<8:
			first = ceili(w.elapsed)
		if breach<0 and (w.open_core(0) or w.open_core(1)):
			breach = ceili(w.elapsed)
		if second%60==59 or w.finished:
			print("t=",roundi(w.elapsed)," torres=",w.tower_count," bases=",w.units.filter(func(u): return u.kind==w.Kind.CORE).map(func(u): return [u.team,u.hp])," mortes=",w.seats.map(func(s): return s.deaths))
		if w.finished:
			break
	print("COORD dupla_s=",joint," defesa_s=",defense," trocas=",changes)
	print("ROTAS mesma_vida=",changes," apos_morte=",respawn_changes," retornos_8s=",quick_returns," transito_jogador_s=",transit)
	print("TORRES externas_ameacadas_s=",threatened," com_aliado_s=",covered)
	print("PRESENCA por posição em segundos=",pressure)
	print("INVASAO equipes [azul, vermelha] jogador-segundos=",approaches," em recuo=",retreats," mortes observadas=",deaths)
	print("CERCO bases [azul, vermelha] janelas de 1s expostas=",exposed," com dano=",siege," vida=",previous)
	print("MEDICAO elenco=",picks," primeira=",first," abertura=",breach," segundos=",roundi(w.elapsed)," vencedor=",w.winner)
	var valid: bool = w.finished and w.winner in [0,1] and breach>=first and first>0
	var w_duration: float = w.elapsed
	w.queue_free()
	await process_frame
	if not valid:
		print("SEM RESULTADO VÁLIDO até 25 minutos")
		quit(2)
	elif w_duration<900.0 or w_duration>1500.0:
		print("FORA DA META de 15 a 25 minutos")
		quit(3)
	else:
		print("OK vitória na faixa de 15 a 25 minutos")
		quit(0)
