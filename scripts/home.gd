extends Control

const MODES := [
	["Neon Graveyard", "Avance pelas duas rotas e derrote o Coveiro.", "res://scenes/maps/neon_graveyard.tscn"],
	["Treino livre", "Experimente os heróis e suas habilidades no nível 12.", "res://scenes/main.tscn"],
	["Duelo local", "Teclado e mouse contra controle. Tela compartilhada.", "res://scenes/maps/duel.tscn"],
	["3v3 contra bots", "Escolha seu herói, sorteie o mapa e jogue em Neon Graveyard.", "res://scenes/ui/bots_select.tscn"],
	["Sala privada · 3v3", "Entre pelo IP do anfitrião. Escolha seu herói e jogue sem bots.", "res://scenes/ui/private_lobby.tscn"],
	["Arena 3v3 · Experimental", "Um teclado e cinco controles. Sem bots.", "res://scenes/maps/teams.tscn"]
]

func _ready() -> void:
	var list := VBoxContainer.new()
	list.position = Vector2(78,203)
	list.custom_minimum_size.x = 390
	list.add_theme_constant_override("separation",7)
	add_child(list)
	for mode in MODES:
		var button := Button.new()
		button.text = mode[0]
		button.custom_minimum_size.y = 47
		button.add_theme_font_size_override("font_size",21)
		button.pressed.connect(_play.bind(mode[2]))
		button.focus_entered.connect(_describe.bind(mode[1]))
		button.mouse_entered.connect(button.grab_focus)
		list.add_child(button)
	var hint := Label.new()
	hint.name = "Hint"
	hint.position = Vector2(78,539)
	hint.modulate = Color("a4edff")
	add_child(hint)
	list.get_child(0).grab_focus()

func _describe(text: String) -> void:
	$Hint.text = text

func _play(path: String) -> void:
	get_tree().change_scene_to_file(path)

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var moon := Vector2(size.x - 270,260)
	for i in range(12,0,-1):
		draw_circle(moon, 125 + 13*i, Color(0.58,0.15,0.58,0.032))
	draw_circle(moon,128,Color("ff994e"))
	for layer in 3:
		for i in range(24):
			var h := 60 + (i * 73 + layer * 41) % 152
			var p := Vector2(size.x - 39*i, size.y - h - (2-layer)*60)
			var c := Color("422758").darkened(layer*0.28)
			draw_rect(Rect2(p, Vector2(37,size.y)),c)
			draw_line(p + Vector2(18,-25),p+Vector2(18,0),c,5)
			draw_line(p + Vector2(9,-16),p+Vector2(27,-16),c,5)
	draw_rect(Rect2(0,0,540,size.y),Color("110e21"))
	draw_string(font, Vector2(76,140), "HELLAWIN", HORIZONTAL_ALIGNMENT_LEFT,-1,76,Color("ffab55"))
	draw_string(font, Vector2(81,181), "NEON GRAVEYARD     /     PROTÓTIPO LOCAL", HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("cdc2ef"))
	draw_string(font, Vector2(78,size.y-48), "Esc / Start    Menu      •      F3    Diagnóstico", HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("b9aecf"))
