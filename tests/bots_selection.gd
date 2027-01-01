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
		if hero_name == "Yeti":
			var lineup := [0,10,5,1,2]
			for slot in 5:
				menu.slots_ui[slot].item_selected.emit(lineup[slot])
			menu._change_bot(10,0)
			if menu.blue_bots != [10,0]:
				print("FALHA troca entre bots")
				quit(1)
				return
			menu._change_bot(0,0)
			menu._select(0)
			menu._select(12)
			if menu.blue_bots+menu.red_bots != lineup or not menu.slots_ui[0].is_item_disabled(12):
				print("FALHA escalação manual")
				quit(1)
				return
			print("OK escalação manual sem duplicatas")
			var row := {"mode":MatchTelemetry.BOT_MODE,"finished":true,"kit":12,"team":0,"winner":0,"elapsed_s":1210,"lineups":[[12,0,10],[5,1,2]]}
			menu.past_matches = MatchTelemetry.bot_records(JSON.parse_string(JSON.stringify([row])))
			menu._select(5)
			menu._roll_bots()
			menu.repeat_button.pressed.emit()
			if menu.selected!=12 or menu.blue_bots+menu.red_bots!=lineup or not menu.trio_label.text.contains("20:10"):
				print("FALHA repetir última escalação")
				quit(1)
				return
			print("OK recupera jogador, aliados e oponentes do histórico")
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
