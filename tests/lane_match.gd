extends SceneTree

func _initialize() -> void:
	run.call_deferred()

# Partida automatizada sem interferir durante o jogo em vida, economia, posição ou relógio.
func run() -> void:
	var world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	var factor := 1.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--hp="):
			factor = clampf(arg.trim_prefix("--hp=").to_float(),1,8)
	world.rules = world.rules.duplicate()
	world.rules.tower_hp = roundi(world.rules.tower_hp*factor)
	world.rules.core_hp = roundi(world.rules.core_hp*factor)
	print("HP x",factor)
	root.add_child(world)
	world.get_node("Display").process_mode = Node.PROCESS_MODE_DISABLED
	current_scene = world
	var hero = world.hero
	var combat = hero.get_node("Combat")
	combat._select(1)
	hero.get_node("LocalInput").set_physics_process(false)
	combat.get_node("Input").set_physics_process(false)
	var milestone := 0
	while not world.finished and world.elapsed<1500:
		await physics_frame
		if world.elapsed>=milestone:
			print("LANE ",milestone," ",hero.position," deaths ",world.deaths," towers ",world.towers(1)," units ",world.units.size())
			milestone+=120
		if world.elapsed>10 and hero.position.x<700 and world.deaths==0:
			print("FALHA saída da base")
			quit(1)
			return
		if world.respawn>0 or world.finished:
			continue
		if world.at_base():
			for index in [0,2,1,4,10,6]:
				if world.progress.buy(hero,index):
					break
		var target
		var best := INF
		for unit in world.units:
			if unit.team!=1 or unit.hp<=0 or unit.position.x<hero.position.x-70:
				continue
			if unit.kind==world.Kind.CORE:
				if not world.open_core(1) or hero.position.y<1000:
					continue
			elif unit.lane!=0 or hero.position.y>800:
				continue
			var distance: float = unit.position.distance_to(hero.position)
			if distance<best and world.sees(hero.position,unit.position) and world.clear_path(hero.position,unit.position):
				best = distance
				target = unit
		var jump: bool = hero.position.x>=720 and hero.position.x<825 and hero.position.y>900
		var down: bool = world.open_core(1) and hero.position.x>=2540 and hero.position.x<2650 and hero.position.y<800
		var reach := preload("res://scripts/systems/strike.gd").basic_reach(hero,combat.definition)
		var walk := 0.0 if jump or down or best<reach*0.88 else 1.0
		if target and target.kind==world.Kind.TOWER and not world.can_attack(target,hero):
			walk = 1.0
		if world.open_core(1) and hero.position.y<800 and not down:
			walk = signf(world.PASSAGES[-1]-hero.position.x)
		if hero.position.x>=720 and hero.position.x<825 and hero.position.y>700:
			walk = 0
		# Segure até o fim da subida, inclusive depois de sair da faixa de início.
		hero.step_movement(1.0/60,walk,jump,down,jump or hero.lift_top!=INF)
		if target and best<600:
			var aim: Vector2 = hero.position.direction_to(target.position)
			combat.command(aim,true,false)
			if world.skills.cooldowns.get(world.skills.slots[0],0)<=0:
				world.skills.cast(0,aim)
	print("MATCH ",world.finished," winner ",world.winner," time ",world.elapsed," deaths ",world.deaths," wave ",world.wave)
	quit(0 if world.finished else 1)
