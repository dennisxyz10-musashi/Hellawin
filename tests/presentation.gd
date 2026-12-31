extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ",label)
	failed = failed or not ok

func run() -> void:
	var menu = root.get_node("SessionMenu")
	var music = root.get_node("Music")
	check(music.DEFAULT_MUSIC == 0.30,"volume inicial")
	change_scene_to_file("res://scenes/ui/home.tscn")
	await scene_changed
	menu.open_options()
	check(paused and menu.overlay.visible,"guia de controles")
	menu._select("Continuar")
	check(not paused and not menu.overlay.visible,"volta ao menu")
	music.reduced_motion = true
	change_scene_to_file("res://scenes/ui/bots_select.tscn")
	await scene_changed
	var icons := {}
	for button in current_scene.hero_buttons:
		if button.icon:
			icons[button.icon] = true
	check(icons.size()==9,"nove retratos distintos")
	change_scene_to_file("res://scenes/maps/bot_graveyard.tscn")
	await scene_changed
	for i in 4:
		await process_frame
	var hud = current_scene.find_child("CombatHUD",true,false)
	check(hud != null and hud.level==1,"HUD no início")
	var progress = current_scene.get_node("Progression")
	progress.xp[progress.local_team] = progress.rules.xp_step
	for i in 2:
		await process_frame
	check(hud.level==2 and hud.life>0 and hud.banner.contains("NÍVEL"),"aviso de nível")
	var pair = current_scene.fighters
	pair[1].position = pair[0].position
	for i in 2:
		await process_frame
	check(absf(pair[0].get_node("Nameplate").global_position.y-pair[1].get_node("Nameplate").global_position.y)>=35,"placas separadas no combate")
	quit(1 if failed else 0)
