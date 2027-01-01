extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for hero_name in ["Jack", "Cerberus", "Taurus", "Boitatá", "Medusa", "Yeti"]:
		var menu = load("res://scenes/ui/bots_select.tscn").instantiate()
		root.add_child(menu)
		current_scene = menu
		for i in menu.roster.size():
			if menu.roster[i].hero_name == hero_name:
				menu._select(i)
		var expected := [hero_name]
		for i in menu.blue_bots + menu.red_bots:
			expected.append(menu.roster[i].hero_name)
		menu._start_match()
		await scene_changed
		for i in 10:
			await physics_frame
		var actual := [current_scene.hero.get_node("Combat").definition.hero_name]
		for slot in [2,4,1,3,5]:
			var bot = current_scene.fighters[slot]
			actual.append(bot.get_node("Combat").definition.hero_name)
		if actual != expected or actual.size() != 6 or actual.count(hero_name) != 1:
			print("FALHA ", expected, " / ", actual)
			quit(1)
			return
		print("OK ", hero_name, " e cinco bots conforme seleção")
		current_scene.queue_free()
		await process_frame
	quit()
