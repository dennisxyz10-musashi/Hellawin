extends CanvasLayer

@onready var world = get_parent()
@onready var skills = $"../Hero/Combat/Skills"
var timer := 0.0
var message := ""

func _clock(seconds: float) -> String:
	return "%02d:%02d" % [int(seconds/60),int(seconds)%60]

func _ready() -> void:
	$Info.hide()
	$Loadout.hide()
	var hud := preload("res://scripts/match_hud.gd").new()
	hud.name = "CombatHUD"
	add_child(hud)
	move_child(hud,$Boss.get_index())
	var mini := preload("res://scripts/minimap.gd").new()
	mini.name = "Minimap"
	mini.world = world
	add_child(mini)
	mini.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT,Control.PRESET_MODE_KEEP_SIZE)
	mini.position -= Vector2(14,80)
	var board := preload("res://scripts/build_board.gd").new()
	board.world = world
	board.name = "BuildBoard"
	add_child(board)
	skills.feedback.connect(_notice)
	var talent_ui = preload("res://scripts/talent_menu.gd").new()
	talent_ui.name = "TalentMenu"
	talent_ui.world = world
	talent_ui.progress = world.get_node("Progression")
	world.add_child.call_deferred(talent_ui)
	var frame := StyleBoxFlat.new()
	frame.bg_color = Color("100e22f8")
	frame.border_color = Color("a87748")
	frame.set_border_width_all(2)
	frame.set_corner_radius_all(16)
	$Summary.add_theme_stylebox_override("panel",frame)

func _notice(text: String) -> void:
	message = text
	timer = 1.3

func _process(delta: float) -> void:
	timer -= delta
	var network := world.has_method("trade")
	var team: int = world.progress.local_team
	if network and world.paused_for_peer:
		return
	var progress = world.progress
	world.hero.get_node("Body").color = skills.hero.color
	$Boss.text = ""
	for unit in world.units:
		if unit.kind == world.Kind.CORE and world.open_core(unit.team) and absf(unit.position.x-world.hero.position.x) < 600:
			$Boss.text = "%s   •   %d / %d HP   •   %d torres" % [
				"Esfinge Eterna" if world.egyptian else ("Guardião" if unit.team == 0 else "Coveiro"),unit.hp,unit.max_hp,world.towers(unit.team)]
	$Hint.text = "Use as passagens perto das torres para mudar de rota.   •   Segure F para voltar à base."
	if world.open_core(1-team):
		$Hint.text = "Rota aberta! Derrote o Coveiro na base vermelha. Proteção das torres restantes: +%d%%" % roundi((world.core_factor(1)-1)*100)
		if team==1:
			$Hint.text = "Rota aberta! Derrote o Guardião na base azul."
		elif world.has_method("siege_route"):
			var route: int = world.siege_route(team)
			if route>=0:
				$Hint.text = "Aliados em cerco   •   Rota %s   •   Ataque o Coveiro pela passagem central"%("superior" if route==0 else "inferior")
	if absf(world.hero.position.x - world.WIDTH/2) < 380 and absf(world.hero.position.y-1296)<105:
		$Hint.text = "Caverna   •   %d XP e %d Gold por criatura   •   Retorno em %d s" % [
			progress.rules.neutral_xp,progress.rules.neutral_gold,world.rules.neutral_return]
	var zone: int = world.zone_at(world.hero.position)
	if zone >= 0:
		$Hint.text = "Ponte na névoa   •   Visão restrita   •   "+("S / ↓ para descer" if world.hero.position.y<1100 else "Segure W / ↑ para subir")
	for x in world.PASSAGES:
		if absf(world.hero.position.x - x) < 76:
			$Hint.text = "Passagem   •   Segure W / ↑ para subir     •     S / ↓ para descer"
	if not world.egyptian and absf(world.hero.position.x-world.WIDTH/2)<world.JUNGLE_WIDTH/2 and absf(world.hero.position.y-986)<45:
		$Hint.text = "Jungle   •   Segure W / ↑ para subir ao topo   •   S / ↓ para descer"
	if world.at_base():
		$Hint.text = "Base protegida    •    F / View   Loja    •    Tab   Builds    •    G   Talentos"
	if world.egyptian:
		$Hint.text = $Hint.text.replace("o Coveiro","a Esfinge Eterna").replace("Caverna","Templo do Nilo").replace("Ponte na névoa","Passagem de areia")
	if world.recall > 0:
		$Hint.text = "Retornando à base em %.1f s    •    Mantenha F / View pressionado" % (world.rules.recall_seconds-world.recall)
	elif timer > 0:
		$Hint.text = message
	$Result.text = ""
	if world.respawn > 0:
		$Result.text = "Retorno à base em %d" % ceili(world.respawn)
	if world.finished:
		if not $Summary.visible:
			$Summary/Heading.hide()
			if DisplayServer.get_name()!="headless" and not get_tree().has_meta("playtest"):
				var logbook := preload("res://scripts/systems/match_telemetry.gd")
				if not logbook.save_record(logbook.capture(world)):
					push_warning("Não foi possível gravar o histórico da partida.")
			$Summary.offset_top = -190
			$Summary.offset_bottom = 190
			$Summary/Actions.offset_top = 317
			var shade := ColorRect.new()
			shade.color = Color("070419b8")
			shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(shade)
			shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			move_child(shade,$Summary.get_index())
			var card := preload("res://scripts/match_summary.gd").new()
			card.name = "MatchSummary"
			card.setup(world,skills,_clock)
			$Summary.add_child(card)
			$Result.hide()
			$Boss.hide()
			$CombatHUD.hide()
			$Bottom.hide()
			$Hint.hide()
			if not get_node("/root/Music").reduced_motion:
				preload("res://scripts/interface_style.gd").enter($Summary)
			$Summary.show()
			if not world.online_match:
				$Summary/Actions.hide()
				for i in 2:
					var action := Button.new()
					action.text = ["Jogar novamente  ·  R / Start","Menu inicial"][i]
					action.position = Vector2(147+i*290,309)
					action.size = Vector2(276,44)
					action.pressed.connect(get_node("/root/SessionMenu")._select.bind(["Reiniciar","Menu inicial"][i]),CONNECT_DEFERRED)
					$Summary.add_child(action)
					if i==0:
						preload("res://scripts/interface_style.gd").accent(action)
						action.grab_focus()
		$Hint.text = "Partida encerrada"
		if world.online_match:
			$Hint.text = "Partida encerrada • Voltando à sala"
		elif Input.is_action_just_pressed("restart_map"):
			get_tree().reload_current_scene()
