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
	current_scene.history.open()
	check(current_scene.history.visible and not current_scene.menu.visible,"histórico disponível")
	current_scene.history.close()
	current_scene.egypt_button.pressed.emit()
	check(current_scene.egypt.visible and not current_scene.menu.visible,"prévia do Egito")
	current_scene.egypt.select(3)
	check(current_scene.egypt.detail.text.contains("Esfinge"),"detalhe das bases")
	current_scene.egypt.close()
	check(current_scene.menu.visible,"volta do histórico")
	music.reduced_motion = true
	change_scene_to_file("res://scenes/ui/bots_select.tscn")
	await scene_changed
	var icons := {}
	for button in current_scene.hero_buttons:
		if button.icon:
			icons[button.icon] = true
	check(icons.size()==13,"treze retratos distintos")
	for i in 13:
		current_scene._select(i)
		await process_frame
		check(current_scene.info_body.size.y<=374 and current_scene.info_body.text.contains(current_scene.roster[i].ultimate.title),"guia de habilidades "+str(i))
	change_scene_to_file("res://scenes/maps/bot_graveyard.tscn")
	await scene_changed
	for i in 4:
		await process_frame
	var hud = current_scene.find_child("CombatHUD",true,false)
	var plate = current_scene.hero.get_node("Nameplate")
	check(plate.local_player and not current_scene.fighters[1].get_node("Nameplate").local_player,"marcador exclusivo do jogador local")
	var skills = current_scene.hero.get_node("Combat/Skills")
	skills.shield = 40
	skills.shield_time = 1
	await process_frame
	check(is_equal_approx(plate.protection,40.0/skills.maximum),"escudo proporcional à vida máxima")
	skills.shield = 0
	await process_frame
	check(plate.protection==0,"indicador desaparece ao perder o escudo")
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
	var board = current_scene.get_node("Display/BuildBoard")
	var key := InputEventKey.new()
	key.keycode = KEY_TAB
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	await process_frame
	check(board.visible and not paused,"Tab abre builds sem pausar")
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	await process_frame
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	await process_frame
	check(not board.visible,"segundo Tab fecha builds")
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	var talents = current_scene.get_node("TalentMenu")
	progress.xp[progress.local_team] = progress.rules.xp_step*2
	talents.open_menu()
	await process_frame
	check(root.get_visible_rect().encloses(talents.panel.get_global_rect()),"painel inteiro dentro da tela")
	check(paused and talents.panel.visible,"talentos offline pausam a ação")
	talents._pick(3,1)
	check(progress.talents.get(3,-1)==1,"escolha offline")
	talents.close_menu()
	current_scene.online_match = true
	talents.open_menu()
	check(not paused and talents.panel.visible,"talentos em rede sem pausa")
	talents.close_menu()
	current_scene.online_match = false
	quit(1 if failed else 0)
