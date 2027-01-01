extends CanvasLayer

var credits := AcceptDialog.new()
var overlay := ColorRect.new()
var diagnostics := Label.new()
var resume: Button
var previous_focus: Control
var pause_actions: Array[Button] = []
var tip := Label.new()
var title := Label.new()
const UI = preload("res://scripts/interface_style.gd")

func _ready() -> void:
	for binding in [["ui_accept",JOY_BUTTON_A],["ui_cancel",JOY_BUTTON_B]]:
		var event := InputEventJoypadButton.new()
		event.device = -1
		event.button_index = binding[1]
		if not InputMap.action_has_event(binding[0],event):
			InputMap.action_add_event(binding[0],event)
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.color = Color(0.035,0.025,0.09,0.77)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	overlay.hide()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var card := PanelContainer.new()
	var style := UI.panel(Color("151126fa"),Color("715582"),14)
	style.set_content_margin_all(25)
	card.add_theme_stylebox_override("panel",style)
	center.add_child(card)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",42)
	card.add_child(columns)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 360
	box.add_theme_constant_override("separation",12)
	columns.add_child(box)
	title.text = "HELLAWIN   /   PAUSA"
	title.add_theme_font_size_override("font_size",26)
	title.modulate = Color("ffb360")
	box.add_child(title)
	for text in ["Continuar","Reiniciar","Menu inicial"]:
		var button := Button.new()
		button.custom_minimum_size.y = 50
		button.text = text
		button.pressed.connect(_select.bind(text))
		box.add_child(button)
		if text != "Continuar":
			pause_actions.append(button)
		else:
			UI.accent(button)
			resume = button
	var audio_title := Label.new()
	audio_title.text = "CONFIGURAÇÕES DE ÁUDIO"
	audio_title.add_theme_font_size_override("font_size",15)
	audio_title.modulate = Color("a4edff")
	box.add_child(audio_title)
	for entry in [
		["music", "Música"],
		["actions", "Ações dos personagens"],
		["ambient", "Sons ambientes"],
	]:
		var channel: String = entry[0]
		var label := Label.new()
		label.add_theme_font_size_override("font_size",14)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = Music.get_volume(channel)
		label.text = "%s: %d%%" % [entry[1], roundi(slider.value * 100)]
		slider.value_changed.connect(func(v: float):
			Music.set_volume(channel, v)
			label.text = "%s: %d%%" % [entry[1], roundi(v * 100)]
		)
		box.add_child(label)
		box.add_child(slider)
	var motion := CheckButton.new()
	motion.text = "Reduzir movimento e flashes"
	motion.button_pressed = Music.reduced_motion
	motion.toggled.connect(Music.set_reduced_motion)
	box.add_child(motion)
	var guide := VBoxContainer.new()
	guide.custom_minimum_size.x = 425
	guide.add_theme_constant_override("separation",8)
	columns.add_child(guide)
	for item in [["COMO JOGAR",""],["Mover","A e D  /  Analógico"],["Saltar • segure para subir","W ou ↑  /  A"],["Descer pela passagem","S ou ↓  /  ↓"],["Atacar","Clique esquerdo  /  RT"],["Habilidades","Q e E  /  LB e RB"],["Ultimate • nível 12","Espaço  /  Y"],["Visão geral","M  /  R3"],["Loja na base","F  /  View"],["Builds  /  Talentos","Tab  /  G"],["Silenciar música","P"]]:
		var line := HBoxContainer.new()
		guide.add_child(line)
		for i in 2:
			var lab := Label.new()
			lab.text = item[i]
			lab.custom_minimum_size.x = 207
			lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i==0 else HORIZONTAL_ALIGNMENT_RIGHT
			lab.modulate = UI.CYAN if i==1 else (UI.GOLD if item[1]=="" else UI.PALE)
			lab.add_theme_font_size_override("font_size",22 if item[1]=="" else 15)
			line.add_child(lab)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.modulate = Color("eac48f")
	guide.add_child(tip)
	var quality := OptionButton.new()
	for label in ["Efeitos • Econômico","Efeitos • Equilibrado","Efeitos • Completo"]:
		quality.add_item(label)
	quality.select(Music.detail)
	quality.item_selected.connect(Music.set_detail)
	guide.add_child(quality)
	var notices := Button.new()
	notices.text = "Créditos e licenças"
	guide.add_child(notices)
	credits.title = "HELLAWIN • Recursos e licenças"
	credits.ok_button_text = "Voltar"
	add_child(credits)
	var content := RichTextLabel.new()
	content.custom_minimum_size = Vector2(690,370)
	content.text = FileAccess.get_file_as_string("res://assets/shared/CREDITS.txt")+"\n\n"+Engine.get_license_text()
	credits.add_child(content)
	notices.pressed.connect(func(): credits.popup_centered())
	add_child(diagnostics)
	diagnostics.position = Vector2(24,95)
	diagnostics.add_theme_constant_override("outline_size",6)
	diagnostics.hide()

func open_options() -> void:
	if overlay.visible:
		return
	var home: bool = get_tree().current_scene.name=="Home"
	if get_tree().current_scene.get("egyptian")==true:
		tip.text = "PHARAOH.EXE   •   SOLO\nDestrua os dois obeliscos de uma rota para enfrentar a Esfinge Eterna. O ritual solar aumenta o dano mágico. Use S ou ↓ nas plataformas turquesa."
	else:
		tip.text = "NEON GRAVEYARD\nDestrua as duas torres de uma rota e derrote o guardião rival. Para voltar à base, segure F ou View por 3 segundos sem sofrer dano."
	previous_focus = get_viewport().gui_get_focus_owner()
	for b in pause_actions:
		b.visible = not home
	title.text = "OPÇÕES" if home else "PARTIDA PAUSADA"
	resume.text = "Voltar" if home else "Continuar"
	get_tree().paused = true
	overlay.show()
	resume.grab_focus()

func _select(option: String) -> void:
	overlay.hide()
	get_tree().paused = false
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()
	if option == "Reiniciar":
		get_tree().reload_current_scene()
	elif option == "Menu inicial":
		diagnostics.hide()
		get_tree().change_scene_to_file("res://scenes/ui/home.tscn")

func _input(event: InputEvent) -> void:
	var scene := get_tree().current_scene
	if not scene:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		diagnostics.visible = not diagnostics.visible
		return
	if not event.is_action_pressed("ui_cancel") and not event.is_action_pressed("pause_match"):
		return
	if credits.visible:
		credits.hide()
		get_viewport().set_input_as_handled()
		return
	var board = get_tree().get_first_node_in_group("active_build_board")
	if board and board.visible:
		board.hide()
		get_viewport().set_input_as_handled()
		return
	if scene.name=="Home":
		if scene.egypt.visible:
			scene.egypt.close()
			get_viewport().set_input_as_handled()
			return
		if scene.history.visible:
			scene.history.close()
			get_viewport().set_input_as_handled()
			return
		if scene.pending != "":
			return
		if overlay.visible:
			_select("Continuar")
		else:
			open_options()
		get_viewport().set_input_as_handled()
		return
	if scene.name=="PrivateLobby" and scene.duel:
		if scene.duel==scene.map_link and scene.duel.arena.has_node("TalentMenu") and scene.duel.arena.get_node("TalentMenu").panel.visible:
			scene.duel.arena.get_node("TalentMenu").close_menu()
			get_viewport().set_input_as_handled()
			return
		if scene.duel==scene.map_link and scene.duel.arena.get_node("Display/BuildMenu").visible:
			return
		scene.leave_round()
		get_viewport().set_input_as_handled()
		return
	if overlay.visible:
		_select("Continuar")
	elif not get_tree().paused:
		if event.is_action_pressed("restart_map") and (scene.get("finished") == true or scene.get("over") == true):
			return
		open_options()
	else:
		return
	get_viewport().set_input_as_handled()

var frames: Array[int] = []
var diagnostic_round := -1

func _process(_delta: float) -> void:
	if not diagnostics.visible:
		frames.clear()
		return
	var scene := get_tree().current_scene
	var current_round: int = scene.round_id if scene and scene.name=="PrivateLobby" and scene.duel else 0
	if current_round != diagnostic_round:
		frames.clear()
		diagnostic_round = current_round
	var now := Time.get_ticks_usec()
	frames.append(now)
	while frames.size()>2 and now-frames.front()>500000:
		frames.pop_front()
	var fps := "…" if frames.size()<3 else str(roundi(1000000.0*(frames.size()-1)/maxi(1,now-frames[0])))
	var physics := "…" if now-frames[0]<450000 else "%.2f ms" % (Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000)
	diagnostics.text = "%s FPS    •    Física %s    •    %d nós" % [
		fps,physics,
		get_tree().get_node_count()]
	if scene and scene.name == "PrivateLobby" and scene.duel:
		var latency: int = scene.duel.ping_ms()
		diagnostics.text += "    •    Rodada %d    •    Ping %s" % [
			scene.round_id, ("%d ms" % latency) if latency >= 0 else "…"]
	if scene and scene.name in ["NeonGraveyard","PharaohSolo"]:
		diagnostics.text += "    •    %d unidades    •    %d moedas    •    %s" % [
			scene.units.size(),scene.progress.drops.size(),str(scene.hero.position.round())]
