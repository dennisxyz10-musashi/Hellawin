extends CanvasLayer

const MILESTONES := [3, 6, 9, 12, 15]
const DESCRIPTIONS := [
	"Vampirismo — Recupera +8% (+16% no Nv.15) do dano causado.",
	"Proteção — Reduz em 8% (16% no Nv.15) todo dano recebido.",
	"Recarga rápida — Reduz em 8% (16% no Nv.15) a recarga de habilidades.",
]

var world
var progress
var panel := Panel.new()
var rows := VBoxContainer.new()
var status_label := Label.new()
var first_focus: Button

func _ready() -> void:
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color("08051ad9")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	panel.visibility_changed.connect(func(): backdrop.visible = panel.visible)
	panel.size = Vector2(720,476)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("120e24f4")
	style.border_color = Color("ffab55")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_KEEP_SIZE)

	var title := Label.new()
	title.position = Vector2(26, 18)
	title.text = "HELLAWIN   •   ÁRVORE DE TALENTOS   [G]"
	title.add_theme_font_size_override("font_size", 22)
	title.modulate = Color("ffab55")
	panel.add_child(title)

	var close_btn := Button.new()
	close_btn.name = "Close"
	close_btn.position = Vector2(582, 16)
	close_btn.size = Vector2(114, 34)
	close_btn.text = "Fechar [G]"
	close_btn.pressed.connect(close_menu)
	panel.add_child(close_btn)

	status_label.position = Vector2(26, 54)
	status_label.size = Vector2(668, 26)
	status_label.add_theme_font_size_override("font_size", 14)
	status_label.modulate = Color("a4edff")
	panel.add_child(status_label)

	rows.position = Vector2(26, 88)
	rows.size = Vector2(668, 366)
	rows.add_theme_constant_override("separation", 10)
	panel.add_child(rows)

	panel.hide()

func _process(_delta: float) -> void:
	if panel.visible and (world.finished or world.get_node("Display/BuildMenu").visible):
		close_menu()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(world) or world.finished:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		if panel.visible:
			close_menu()
		elif not get_tree().paused:
			if world.has_node("Display/BuildBoard"):
				world.get_node("Display/BuildBoard").hide()
			open_menu()
		get_viewport().set_input_as_handled()
	elif panel.visible and event.is_action_pressed("ui_cancel"):
		close_menu()
		get_viewport().set_input_as_handled()

func open_menu() -> void:
	if not is_instance_valid(progress) or world.finished or world.get_node("Display/BuildMenu").visible or get_tree().paused:
		return
	_rebuild()
	panel.show()
	if not world.online_match:
		get_tree().paused = true
	if is_instance_valid(first_focus):
		first_focus.grab_focus()
	else:
		panel.get_node("Close").grab_focus()

func close_menu() -> void:
	if not panel.visible:
		return
	panel.hide()
	if not world.online_match:
		get_tree().paused = false

func _pick(milestone: int, choice: int) -> void:
	if world.online_match:
		if world.at_base() and milestone==progress.next_choice():
			world.link.order(2,choice,milestone)
		close_menu()
		return
	if progress.choose(milestone, choice):
		_rebuild()
		if first_focus:
			first_focus.grab_focus()
		else:
			panel.get_node("Close").grab_focus()

func _rebuild() -> void:
	for child in rows.get_children():
		child.queue_free()
	first_focus = null
	var lvl: int = progress.level()
	var next_m: int = progress.next_choice()
	status_label.text = "Nível da equipe: %d / 15   •   %s" % [
		lvl,
		"Escolha seu talento do Nível %d!" % next_m if next_m > 0 else "Nenhum talento pendente no momento."
	]
	var view_only: bool = world.online_match and not world.at_base()
	if view_only:
		status_label.text = "Partida em andamento   •   Volte à base para escolher seus talentos."
	for m in MILESTONES:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var tag := Label.new()
		tag.custom_minimum_size = Vector2(96, 52)
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.text = "NÍVEL %d" % m
		tag.add_theme_font_size_override("font_size", 16)
		tag.modulate = Color("ffce79") if lvl >= m else Color("776c94")
		row.add_child(tag)

		if m == 12:
			var ult_lbl := Label.new()
			ult_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ult_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ult_lbl.text = "Ultimate exclusiva desbloqueada automaticamente!" if lvl >= 12 else "Desbloqueia a Ultimate exclusiva no Nível 12"
			ult_lbl.modulate = Color("52ddff") if lvl >= 12 else Color("8a7fa6")
			row.add_child(ult_lbl)
		elif progress.talents.has(m):
			var chosen: int = int(progress.talents[m])
			var done_lbl := Label.new()
			done_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			done_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			done_lbl.text = "✓  " + DESCRIPTIONS[chosen]
			done_lbl.modulate = Color("6bed8c")
			row.add_child(done_lbl)
		elif m == next_m:
			for c in 3:
				var btn := Button.new()
				btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn.custom_minimum_size.y = 52
				var bonus: float = progress.rules.ascension_bonus if m==15 else progress.rules.talent_bonus
				btn.text = "%s +%d%%" % [progress.TALENTS[c],roundi(bonus*100)]
				btn.add_theme_font_size_override("font_size",14)
				btn.disabled = view_only
				btn.tooltip_text = DESCRIPTIONS[c]
				btn.pressed.connect(_pick.bind(m, c))
				var st := StyleBoxFlat.new()
				st.bg_color = Color("261d42")
				st.border_color = Color("52ddff")
				st.set_border_width_all(2)
				st.set_corner_radius_all(7)
				btn.add_theme_stylebox_override("normal", st)
				row.add_child(btn)
				if first_focus == null and not view_only:
					first_focus = btn
		else:
			var lock_lbl := Label.new()
			lock_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lock_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lock_lbl.text = "Bloqueado — alcance o Nível %d" % m
			lock_lbl.modulate = Color("776c94")
			row.add_child(lock_lbl)
		rows.add_child(row)
