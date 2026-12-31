extends CanvasLayer

var overlay := ColorRect.new()
var diagnostics := Label.new()
var resume: Button

func _ready() -> void:
	for binding in [["ui_accept",JOY_BUTTON_A],["ui_cancel",JOY_BUTTON_B]]:
		var event := InputEventJoypadButton.new()
		event.device = -1
		event.button_index = binding[1]
		if not InputMap.action_has_event(binding[0],event):
			InputMap.action_add_event(binding[0],event)
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.color = Color(0.035,0.025,0.09,0.9)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	overlay.hide()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 360
	box.add_theme_constant_override("separation",12)
	center.add_child(box)
	var title := Label.new()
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
		if text == "Continuar":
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
	add_child(diagnostics)
	diagnostics.position = Vector2(24,95)
	diagnostics.add_theme_constant_override("outline_size",6)
	diagnostics.hide()

func _select(option: String) -> void:
	overlay.hide()
	get_tree().paused = false
	if option == "Reiniciar":
		get_tree().reload_current_scene()
	elif option == "Menu inicial":
		diagnostics.hide()
		get_tree().change_scene_to_file("res://scenes/ui/home.tscn")

func _input(event: InputEvent) -> void:
	var scene := get_tree().current_scene
	if not scene or scene.name == "Home":
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		diagnostics.visible = not diagnostics.visible
		return
	if not event.is_action_pressed("ui_cancel") and not event.is_action_pressed("pause_match"):
		return
	if scene.name=="PrivateLobby" and scene.duel:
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
		get_tree().paused = true
		overlay.show()
		resume.grab_focus()
	else:
		return
	get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	if not diagnostics.visible:
		return
	var scene := get_tree().current_scene
	diagnostics.text = "%d FPS    •    Física %.2f ms    •    %d nós" % [
		Engine.get_frames_per_second(),Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,
		get_tree().get_node_count()]
	if scene and scene.name == "PrivateLobby" and scene.duel:
		var latency: int = scene.duel.ping_ms()
		diagnostics.text += "    •    Rodada %d    •    Ping %s" % [
			scene.round_id, ("%d ms" % latency) if latency >= 0 else "…"]
	if scene and scene.name == "NeonGraveyard":
		diagnostics.text += "    •    %d unidades    •    %d moedas    •    %s" % [
			scene.units.size(),scene.progress.drops.size(),str(scene.hero.position.round())]
