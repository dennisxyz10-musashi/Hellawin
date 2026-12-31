extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await physics_frame

	var mini: Minimap = world.get_node("Display/Minimap")
	await process_frame
	check(mini.visible and mini.mouse_filter==Control.MOUSE_FILTER_IGNORE,"HUD exibe mapa sem interceptar ataques")

	var p := mini.map_to_mini(Vector2(world.WIDTH * 0.5, 940.0))
	check(p.x > 80.0 and p.x < 140.0, "projecao horizontal central correta")
	var markers := mini.visible_markers()
	check(markers.size() >= 10, "minimapa lista torres, cores e heroi")

	var tower = world.units.filter(func(u): return u.kind==world.Kind.TOWER and u.outer and u.team==1)[0]
	tower.take_damage(tower.hp/2)
	check(mini.visible_markers().any(func(m): return m.kind==world.Kind.TOWER and is_equal_approx(m.health,0.5)),"proporção da vida da torre")
	tower.take_damage(tower.hp)
	check(mini.visible_markers().filter(func(m): return m.kind==world.Kind.TOWER).size()==7,"remove torre destruída")
	var fog_enemy = world.spawn(world.Kind.ZOMBIE, 1, 0, world.FOG[0].get_center())
	world.hero.position = world.SPAWN
	var hidden_found := false
	for m in mini.visible_markers():
		if m.pos.distance_to(mini.map_to_mini(fog_enemy.position)) < 1.5 and m.team == 1:
			hidden_found = true
	check(not hidden_found, "minimapa oculta inimigo na nevoa (VIS-01)")

	check(mini.visible_markers().any(func(m): return m.kind==Minimap.SELF and m.team==0),"jogador azul marcado")
	world.overview = true
	await process_frame
	await process_frame
	check(not mini.visible,"oculto na visão geral")
	world.overview = false
	world.get_node("Display/BuildMenu").show()
	await process_frame
	await process_frame
	check(not mini.visible,"oculto na loja")
	world.get_node("Display/BuildMenu").hide()
	await process_frame
	await process_frame
	check(mini.visible,"retorna após a loja")
	world.finished = true
	await process_frame
	await process_frame
	check(not mini.visible,"oculto no resultado")
	root.remove_child(world)
	world.free()
	var bot = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(bot)
	current_scene = bot
	await physics_frame
	mini = bot.get_node("Display/Minimap")
	check(mini.visible_markers().filter(func(m): return m.kind==Minimap.HERO).size()==5,"cinco bots no minimapa")
	var slots := []
	var kits := {}
	for marker in mini.visible_markers():
		if marker.kind in [Minimap.HERO,Minimap.SELF]:
			kits[marker.kit] = true
			var slot := mini._face_slot(Vector2(15,80),slots)
			check(not slots.has(slot),"retrato separado na base")
			slots.append(slot)
	check(kits.size()==6,"seis faces diferentes no 3v3")
	var foe = bot.fighters[1]
	foe.position = Vector2(1240,696)
	check(not mini.visible_markers().any(func(m): return m.kind==Minimap.HERO and m.pos==mini.map_to_mini(foe.position)),"inimigo some ao entrar na névoa")
	bot.fighters[2].position = Vector2(1270,696)
	check(mini.visible_markers().any(func(m): return m.kind==Minimap.HERO and m.pos==mini.map_to_mini(foe.position)),"aliado compartilha visão da ponte")
	foe.hide()
	check(not mini.visible_markers().any(func(m): return m.kind==Minimap.HERO and m.pos==mini.map_to_mini(foe.position)),"sem marcador residual do bot oculto")
	bot.queue_free()
	await process_frame
	quit(1 if failed else 0)
