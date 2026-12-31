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
	skills.feedback.connect(_notice)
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
				"Guardião" if unit.team == 0 else "Coveiro",unit.hp,unit.max_hp,world.towers(unit.team)]
	$Hint.text = "Use as passagens perto das torres para mudar de rota.   •   Segure F para voltar à base."
	if world.open_core(1-team):
		$Hint.text = "Rota aberta! Derrote o Coveiro na base vermelha. Proteção das torres restantes: +%d%%" % roundi((world.core_factor(1)-1)*100)
		if team==1:
			$Hint.text = "Rota aberta! Derrote o Guardião na base azul."
	if absf(world.hero.position.x - world.WIDTH/2) < 380 and absf(world.hero.position.y-1296)<105:
		$Hint.text = "Caverna   •   %d XP e %d Gold por criatura   •   Retorno em %d s" % [
			progress.rules.neutral_xp,progress.rules.neutral_gold,world.rules.neutral_return]
	var zone: int = world.zone_at(world.hero.position)
	if zone >= 0:
		$Hint.text = "Ponte na névoa   •   Oculto para quem está fora   •   Piso sólido"
	for x in world.PASSAGES:
		if absf(world.hero.position.x - x) < 76:
			$Hint.text = "Passagem   •   W / ↑ para subir     •     S / ↓ para descer"
	if timer > 0:
		$Hint.text = message
	if world.at_base():
		$Hint.text = "Base protegida    •    F / View   Loja    •    Siga até as torres para mudar de rota"
	elif world.recall > 0:
		$Hint.text = "Retornando à base em %.1f s    •    Mantenha F / View pressionado" % (world.rules.recall_seconds-world.recall)
	$Result.text = ""
	if world.respawn > 0:
		$Result.text = "Retorno à base em %d" % ceili(world.respawn)
	if world.finished:
		if not $Summary.visible:
			$Summary/Heading.text = "NEON GRAVEYARD     /     "+("VITÓRIA" if world.winner==team else "DERROTA")
			if not get_node("/root/Music").reduced_motion:
				preload("res://scripts/interface_style.gd").enter($Summary)
			$Summary.show()
			if not world.online_match:
				$Summary/Actions.hide()
				for i in 2:
					var action := Button.new()
					action.text = ["Jogar novamente  ·  R / Start","Menu inicial"][i]
					action.position = Vector2(147+i*290,230)
					action.size = Vector2(276,44)
					action.pressed.connect(get_node("/root/SessionMenu")._select.bind(["Reiniciar","Menu inicial"][i]),CONNECT_DEFERRED)
					$Summary.add_child(action)
			$Result.anchor_top = 0.5
			$Result.offset_top = -69
			$Result.add_theme_font_size_override("font_size",23)
			$Result.add_theme_constant_override("outline_size",1)
			$Result.add_theme_constant_override("line_spacing",14)
			$Summary/Heading.modulate = Color("6cecff") if world.winner == team else Color("ff8998")
		$Hint.text = "Partida encerrada"
		var breach := _clock(world.opened_at) if world.opened_at >= 0 else "—"
		$Result.text = "%s    •    %s    •    Nível %d\n" % [
			"Vitória!" if world.winner == team else "Derrota",_clock(world.elapsed),progress.level()]
		$Result.text += "Torres derrubadas   %d / 4     •     Primeira rota aberta   %s\n" % [4-world.towers(1-team),breach]
		$Result.text += "Últimos golpes   %d tropas   /   %d neutros     •     Mortes   %d" % [
			world.last_hits,world.jungle_kills,world.deaths]
		if world.online_match:
			$Hint.text = "Partida encerrada • Voltando à sala"
		elif Input.is_action_just_pressed("restart_map"):
			get_tree().reload_current_scene()
