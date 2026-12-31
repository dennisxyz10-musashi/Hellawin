extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func snap(label: String) -> void:
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var texture := root.get_texture().get_image()
	if texture:
		print(label, " ",texture.get_size()," ",texture.save_png(ProjectSettings.globalize_path("res://../build/"+label+".png")))

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../build"))
	for scene in ["ui/home","ui/bots_select","maps/neon_graveyard","maps/duel","maps/teams","maps/bots","maps/bot_graveyard","ui/private_lobby","main"]:
		var level = load("res://scenes/" + scene + ".tscn").instantiate()
		root.add_child(level)
		current_scene = level
		await snap(scene.get_file())
		if scene=="ui/home":
			for frame in 18:
				await process_frame
			await snap("home")
			root.get_node("SessionMenu").open_options()
			await snap("options")
			root.get_node("SessionMenu")._select("Continuar")
		if scene=="maps/bot_graveyard":
			level.overview = true
			for i in 330:
				await physics_frame
			await snap("bot_battle")
			level.overview = false
			for unit in level.units:
				if unit.kind==level.Kind.TOWER and unit.outer and unit.lane==0:
					unit.take_damage(roundi(unit.hp*0.6),false)
			await snap("minimap")
			level.hero.position = Vector2(1590,696)
			await physics_frame
			level.get_node("Hero/Combat/Skills").cast(1,Vector2.RIGHT)
			level.get_node("Hero/Combat").command(Vector2.RIGHT,true,false)
			await snap("battle")
		if scene=="ui/private_lobby":
			level.bind_address = "127.0.0.1"
			level.port_input.text = "27525"
			level._on_host()
			for i in range(1,6):
				level.session.register_player(100+i,str(i),i%2,i)
			level._refresh()
			await snap("online_select")
			level.session.close()
		if scene=="maps/teams":
			for i in 3:
				level.fighters[i].get_node("Combat")._select(6+i)
			await snap("roster")
		if scene=="maps/neon_graveyard":
			var shop = level.get_node("Display/BuildMenu")
			level.progress.wallets[level.hero] = 2400
			for index in [0,10,16,8]:
				level.progress.buy(level.hero,index)
			shop.show()
			shop._refresh()
			shop.purchases[16].grab_focus()
			await snap("hellshop")
			shop.purchases[20].grab_focus()
			await snap("exclusive")
			shop.hide()
			level.overview = true
			await snap("map")
			level.overview = false
			level.hero.position = Vector2(1580,1296)
			await snap("jungle")
			level.hero.position = Vector2(1270,696)
			await snap("fog")
			for outer in [true,false]:
				for unit in level.units.duplicate():
					if unit.kind==level.Kind.TOWER and unit.outer==outer and unit.lane==0 and unit.team==1:
						unit.take_damage(99999)
			for unit in level.units:
				if unit.kind==level.Kind.CORE and unit.team==1:
					unit.take_damage(99999)
					break
			for i in 16:
				await process_frame
			await snap("result")
		level.queue_free()
		await process_frame
	root.get_node("Music").stop()
	await create_timer(0.3).timeout
	quit()
