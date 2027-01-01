extends Control

const HERO_PATHS := [
	"res://data/heroes/lycan.tres",
	"res://data/heroes/vesper.tres",
	"res://data/heroes/frank.tres",
	"res://data/heroes/saci.tres",
	"res://data/heroes/phantom.tres",
	"res://data/heroes/ankh.tres",
	"res://data/heroes/banshee.tres",
	"res://data/heroes/cerberus.tres",
	"res://data/heroes/jack.tres",
	"res://data/heroes/taurus.tres",
	"res://data/heroes/boitata.tres",
	"res://data/heroes/medusa.tres",
	"res://data/heroes/yeti.tres",
]
const GUIDE := [
	["Atravesse inimigos causando dano.","Enfraqueça inimigos próximos.","Ganhe resistência, dreno e velocidade de ataque. Acelere seus aliados."],
	["Perfure inimigos em linha reta.","Sacrifique vida para aumentar o dano.","Drene a vida de inimigos próximos."],
	["Lance os inimigos ao ar.","Agarre e eletrocute o alvo mais próximo.","Soque o chão e imobilize inimigos na direção da mira."],
	["Lance e atordoe o alvo.","Use o vento para se deslocar.","Arraste inimigos com um furacão."],
	["Abra uma fenda no primeiro inimigo visível na mira.","Mire em uma tropa inimiga para controlá-la.","Silencie inimigos ao seu redor."],
	["Imobilize o alvo e reduza sua cura.","Proteja aliados próximos com escudos.","Atordoe e cause dano em área."],
	["Silencie em cone e interrompa ataques especiais.","Empurre os inimigos ao redor.","Cause dano e silêncio em pulsos."],
	["Ataque com o elemento ativo.","Alterne entre as três cabeças.","Combine os três elementos em cone."],
	["Lance três bombas em sequência.","Deixe minas no caminho.","Solte bombas abaixo de você."],
	["Empurre e atordoe contra paredes.","Puxe inimigos com o machado.","Avance resistindo a controle."],
	["Incendeie uma faixa de chão.","Avance queimando por contato.","Cresça e queime inimigos ao redor."],
	["Lance três serpentes perseguidoras.","Crie uma zona de veneno e lentidão.","Petrifique quem olhar para você após o aviso."],
	["Lance uma bola de neve crescente.","Erga uma parede temporária.","Crie uma nevasca que causa dano e lentidão."],
]
const MAPS := [
	["Neon Graveyard", "Duas rotas, névoa nas pontes, Blood Moon e Coveiro.", "res://scenes/maps/neon_graveyard.tscn"],
]

var roster: Array[HeroDefinition] = []
var selected := 0
var blue_bots: Array[int] = []
var red_bots: Array[int] = []
var hero_buttons: Array[Button] = []
var info_title: Label
var info_body: Label
var teams_label: Label
var slots_ui: Array[OptionButton] = []
var past_matches := []
var repeat_button: Button
var trio_label: Label
var reroll := Button.new()
var map_status: Label
var confirm_btn: Button
var launching := false
var online := false

func _ready() -> void:
	for path in HERO_PATHS:
		var res := load(path) as HeroDefinition
		if res:
			roster.append(res)
	_build_ui()
	if not online:
		_roll_bots()
	_select(0)
	if not online and not hero_buttons.is_empty():
		hero_buttons[0].grab_focus()

func _panel(rect: Rect2, border: Color) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	var style := StyleBoxFlat.new()
	style.bg_color = Color("161229e8")
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	p.add_theme_stylebox_override("panel", style)
	add_child(p)
	return p

func _build_ui() -> void:
	var header := Label.new()
	header.position = Vector2(48, 26)
	header.text = "HELLAWIN   •   3v3 CONTRA BOTS   —   SELEÇÃO DE HERÓI"
	if online:
		header.text = "HELLAWIN   /   SALA PRIVADA     •     ESCOLHA SEU HERÓI"
	header.add_theme_font_size_override("font_size", 24)
	header.modulate = Color("ffab55")
	add_child(header)

	_panel(Rect2(48, 78, 370, 440), Color("5b4482"))
	var grid_title := Label.new()
	grid_title.position = Vector2(66, 90)
	grid_title.text = "ELENCO DISPONÍVEL"
	grid_title.add_theme_font_size_override("font_size", 15)
	grid_title.modulate = Color("cdc2ef")
	add_child(grid_title)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(66, 122)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	add_child(grid)

	for i in roster.size():
		var h := roster[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(76, 86)
		btn.text = h.hero_name
		btn.add_theme_font_size_override("font_size", 13)
		btn.pressed.connect(_choose.bind(i))
		if not online:
			btn.tooltip_text = "Selecionar "+h.hero_name
		btn.icon = preload("res://scripts/interface_style.gd").PORTRAITS[h.kit]
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.add_theme_constant_override("icon_max_width",52)
		grid.add_child(btn)
		hero_buttons.append(btn)

	_panel(Rect2(436, 78, 344, 440), Color("ffab55"))
	info_title = Label.new()
	info_title.position = Vector2(456, 94)
	info_title.size = Vector2(304, 38)
	info_title.add_theme_font_size_override("font_size", 24)
	add_child(info_title)

	info_body = Label.new()
	info_body.position = Vector2(456, 140)
	info_body.size = Vector2(304, 360)
	info_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_body.add_theme_font_size_override("font_size", 14)
	info_body.modulate = Color("e5def8")
	add_child(info_body)

	_panel(Rect2(798, 78, 306, 440), Color("52ddff"))
	var team_title := Label.new()
	team_title.position = Vector2(816, 94)
	team_title.text = "EQUIPES 3v3  •  SEM REPETIÇÃO"
	if online:
		team_title.text = "EQUIPES   /   SEM BOTS"
	team_title.add_theme_font_size_override("font_size", 15)
	team_title.modulate = Color("a4edff")
	add_child(team_title)

	teams_label = Label.new()
	teams_label.position = Vector2(816, 130)
	teams_label.size = Vector2(270, 270)
	teams_label.add_theme_font_size_override("font_size", 16)
	add_child(teams_label)

	if not online:
		_build_slots()
		past_matches = MatchTelemetry.bot_records(MatchTelemetry.history_from())
		repeat_button = Button.new()
		repeat_button.text = "Última escalação"
		repeat_button.position = Vector2(48,581)
		repeat_button.size = Vector2(190,38)
		repeat_button.disabled = past_matches.is_empty()
		repeat_button.tooltip_text = "Recupera os seis heróis do último 3v3 local registrado com escalação."
		repeat_button.pressed.connect(_repeat_lineup)
		add_child(repeat_button)
		trio_label = Label.new()
		trio_label.position = Vector2(255,588)
		trio_label.modulate = Color("94ebff")
		trio_label.tooltip_text = "Últimas 50 partidas locais, com os mesmos três aliados em qualquer posição."
		add_child(trio_label)
	reroll.position = Vector2(816, 456)
	reroll.size = Vector2(270, 42)
	reroll.text = "Sortear bots novamente"
	reroll.pressed.connect(func():
		_roll_bots()
		_refresh_teams()
	)
	add_child(reroll)
	reroll.visible = not online

	map_status = Label.new()
	map_status.position = Vector2(48, 536)
	map_status.size = Vector2(640, 46)
	map_status.add_theme_font_size_override("font_size", 17)
	map_status.modulate = Color("ffce79")
	map_status.text = "Neon Graveyard   •   Derrube as torres e derrote o Coveiro."
	add_child(map_status)

	confirm_btn = Button.new()
	confirm_btn.position = Vector2(706, 534)
	confirm_btn.size = Vector2(260, 50)
	confirm_btn.text = "Confirmar e jogar"
	preload("res://scripts/interface_style.gd").accent(confirm_btn)
	confirm_btn.add_theme_font_size_override("font_size", 17)
	confirm_btn.pressed.connect(_start_match)
	add_child(confirm_btn)

	var back := Button.new()
	back.position = Vector2(978, 534)
	back.size = Vector2(126, 50)
	back.text = "Voltar"
	back.pressed.connect(_back)
	add_child(back)

func _back() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/home.tscn")

func _choose(index: int) -> void:
	_select(index)

func _select(index: int) -> void:
	if launching or index < 0 or index >= roster.size():
		return
	var previous := selected
	selected = index
	for group in [blue_bots,red_bots]:
		var position_in_team: int = group.find(selected)
		if position_in_team>=0:
			group[position_in_team] = previous
	var h := roster[selected]
	info_title.text = h.hero_name
	info_title.modulate = h.color
	var style_type := "Corpo a corpo" if h.projectile_speed <= 0 else "À distância"
	info_body.text = (
		"Vida: %d HP   •   %s\n" % [h.max_hp, style_type] +
		"Ataque: %s (%d dano • %d px)\n\n" % [h.attack_name, h.damage, roundi(h.reach)] +
		"Passiva: %s\n\n" % h.passive
	)
	for i in 3:
		var spell: AbilityDefinition = [h.skill_a,h.skill_b,h.ultimate][i]
		var key: String = ["Q","E","Ult. 12"][i]
		info_body.text += "%s   %s   ·   %.1f s\n%s" % [key,spell.title,spell.cooldown,GUIDE[h.kit][i]]
		if i<2:
			info_body.text += "\n\n"
	for i in hero_buttons.size():
		var st := StyleBoxFlat.new()
		st.bg_color = Color("241c3d") if i == selected else Color("171329")
		st.border_color = roster[i].color if i == selected else Color("4a3a6a")
		st.set_border_width_all(3 if i == selected else 1)
		st.set_corner_radius_all(8)
		hero_buttons[i].add_theme_stylebox_override("normal", st)
		hero_buttons[i].add_theme_stylebox_override("focus", st)
	_refresh_teams()

func _roll_bots() -> void:
	var pool: Array[int] = []
	for i in roster.size():
		if i != selected:
			pool.append(i)
	pool.shuffle()
	blue_bots.assign([pool[0], pool[1]] if pool.size() >= 2 else [])
	red_bots.assign([pool[2], pool[3], pool[4]] if pool.size() >= 5 else [])

func _build_slots() -> void:
	teams_label.size = Vector2(270,26)
	teams_label.modulate = Color("79e4ff")
	var enemy := Label.new()
	enemy.position = Vector2(816,256)
	enemy.text = "TIME VERMELHO"
	enemy.modulate = Color("ff8996")
	add_child(enemy)
	for i in 5:
		var row_y := 164+i*43 if i<2 else 287+(i-2)*43
		var role := Label.new()
		role.position = Vector2(816,row_y+8)
		role.text = ["Apoio","Inferior","Apoio","Inferior","Superior"][i]
		role.add_theme_font_size_override("font_size",14)
		add_child(role)
		var choice := OptionButton.new()
		choice.position = Vector2(897,row_y)
		choice.size = Vector2(189,36)
		choice.fit_to_longest_item = false
		choice.tooltip_text = "Heróis já escolhidos trocam de posição"
		for h in roster:
			choice.add_item(h.hero_name)
		choice.item_selected.connect(_change_bot.bind(i))
		add_child(choice)
		slots_ui.append(choice)
	var note := Label.new()
	note.position = Vector2(816,421)
	note.text = "Escolha repetida troca os bots de lugar."
	note.add_theme_font_size_override("font_size",13)
	note.modulate = Color("cfc4e6")
	add_child(note)

func _change_bot(kit: int, slot: int) -> void:
	if online or launching or kit==selected or kit<0 or kit>=roster.size() or slot<0 or slot>=5:
		return
	var picks := blue_bots+red_bots
	var occupied := picks.find(kit)
	if occupied>=0:
		picks[occupied] = picks[slot]
	picks[slot] = kit
	blue_bots.assign(picks.slice(0,2))
	red_bots.assign(picks.slice(2))
	_refresh_teams()

func _repeat_lineup() -> void:
	if launching or online or past_matches.is_empty():
		return
	var teams: Array = past_matches.back().lineups
	blue_bots.assign(teams[0].slice(1).map(func(id): return int(id)))
	red_bots.assign(teams[1].map(func(id): return int(id)))
	_select(int(teams[0][0]))

func _refresh_teams() -> void:
	trio_label.text = MatchTelemetry.trio_summary(past_matches,[selected]+blue_bots)
	teams_label.text = "TIME AZUL    •    Você: "+roster[selected].hero_name
	var picks := blue_bots+red_bots
	for i in slots_ui.size():
		var choice := slots_ui[i]
		for kit in roster.size():
			choice.set_item_disabled(kit,kit==selected)
		choice.select(picks[i])

func _start_match() -> void:
	if launching:
		return
	launching = true
	confirm_btn.disabled = true
	reroll.disabled = true
	repeat_button.disabled = true
	for choice in slots_ui:
		choice.disabled = true
	for i in 5:
		var pick: Array = MAPS[randi() % MAPS.size()]
		map_status.text = "Sorteando mapa...  %s" % pick[0]
		await get_tree().create_timer(0.14).timeout
	var chosen: Array = MAPS[randi() % MAPS.size()]
	map_status.text = "MAPA SORTEADO   •   "+chosen[0]
	# A simulação alterna azul e vermelho. Guarde a escalação para reinícios.
	var picks := [selected,red_bots[0],blue_bots[0],red_bots[1],blue_bots[1],red_bots[2]]
	get_node("/root/Music").set_meta("bot_picks",picks)
	await get_tree().create_timer(0.65).timeout
	get_tree().change_scene_to_file("res://scenes/maps/bot_graveyard.tscn")

func _draw() -> void:
	draw_texture_rect(preload("res://assets/art/neon_graveyard.png"),Rect2(Vector2.ZERO,size),false)
	draw_rect(Rect2(Vector2.ZERO,size),Color("100c23c9"))
