extends Control

const MODES := [
	["Neon Graveyard", "Avance pelas duas rotas e derrote o Coveiro.", "res://scenes/maps/neon_graveyard.tscn"],
	["Treino livre", "Experimente os heróis e suas habilidades no nível 12.", "res://scenes/main.tscn"],
	["Duelo local", "Teclado e mouse contra controle. Tela compartilhada.", "res://scenes/maps/duel.tscn"],
	["3v3 contra bots", "Escolha seu herói, sorteie o mapa e jogue em Neon Graveyard.", "res://scenes/ui/bots_select.tscn"],
	["Sala privada", "Entre pelo IP do anfitrião. Escolha seu herói e jogue sem bots.", "res://scenes/ui/private_lobby.tscn"],
	["Arena local 3v3", "Um teclado e cinco controles. Sem bots.", "res://scenes/maps/teams.tscn"]
]

const UI = preload("res://scripts/interface_style.gd")
const CITY = preload("res://assets/art/neon_graveyard.png")
const TAGS := ["SOLO","PRÁTICA","2 LOCAIS","3 × 3","REDE","6 LOCAIS"]
const ORDER := [3,4,0,1,2,5]
var elapsed := 0.0
var row := 0
var entries: Array[Button] = []
var title_font := FontVariation.new()
var hint := Label.new()
var menu := Control.new()
var loading: Array[String] = []
var textures: Array[Resource] = []
var total := 0
var pending := ""
var history_button := Button.new()
var egypt_button := Button.new()
var expedition := Button.new()
var egypt := preload("res://scripts/pharaoh_preview.gd").new()
var history := preload("res://scripts/match_history.gd").new()
var settings := Button.new()
var music

func _ready() -> void:
	music = get_node("/root/Music")
	title_font.base_font = preload("res://assets/shared/ui/fonts/Oxanium.ttf")
	title_font.variation_embolden = 0.9
	title_font.variation_transform = Transform2D(Vector2(1,0),Vector2(-0.09,1),Vector2.ZERO)
	add_child(menu)
	menu.position = Vector2(54,0)
	menu.size = Vector2(410,648)
	for i in ORDER.size():
		var id: int = ORDER[i]
		var b := Button.new()
		b.icon = [preload("res://assets/shared/icons/flame.svg"),preload("res://assets/shared/icons/zap.svg"),preload("res://assets/shared/icons/sword.svg"),preload("res://assets/shared/icons/trophy.svg"),preload("res://assets/shared/icons/wifi.svg"),preload("res://assets/shared/icons/shield.svg")][id]
		b.add_theme_color_override("icon_normal_color",UI.CYAN)
		b.add_theme_color_override("icon_focus_color",UI.GOLD)
		b.text = "  "+MODES[id][0]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.position = Vector2(0,154+i*55)
		b.size = Vector2(397,46)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size",18)
		b.pressed.connect(_play.bind(MODES[id][2]))
		b.focus_entered.connect(_highlight.bind(i))
		b.mouse_entered.connect(b.grab_focus)
		menu.add_child(b)
		entries.append(b)
		var tag := Label.new()
		tag.text = TAGS[id]+"   ›"
		tag.position = Vector2(273,12)
		tag.size = Vector2(104,20)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tag.add_theme_font_size_override("font_size",13)
		tag.modulate = UI.CYAN
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tag)
	menu.add_child(hint)
	hint.position = Vector2(2,492)
	hint.size = Vector2(395,55)
	hint.modulate = Color("d6cee9")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	settings.icon = preload("res://assets/shared/icons/settings.svg")
	settings.add_theme_color_override("icon_normal_color", UI.CYAN)
	settings.text = "Controles e opções"
	settings.pressed.connect(func(): get_node("/root/SessionMenu").open_options())
	settings.position = Vector2(0,565)
	settings.size = Vector2(210,40)
	menu.add_child(settings)
	history_button.text = "Histórico"
	history_button.position = Vector2(218,565)
	history_button.size = Vector2(105,40)
	menu.add_child(history_button)
	add_child(history)
	history_button.pressed.connect(history.open)
	egypt_button.text = "Egito   ·   Prévia"
	egypt_button.position = Vector2(797,565)
	egypt_button.size = Vector2(235,40)
	egypt_button.pressed.connect(egypt.open.bind(egypt_button))
	menu.add_child(egypt_button)
	expedition.text = "Pharaoh.exe  ·  Solo β"
	expedition.icon = preload("res://assets/shared/icons/zap.svg")
	expedition.position = Vector2(797,511)
	expedition.size = Vector2(235,44)
	expedition.pressed.connect(_play.bind("res://scenes/maps/pharaoh_solo.tscn"))
	UI.accent(expedition)
	menu.add_child(expedition)
	add_child(egypt)
	entries[0].grab_focus()
	_highlight(0)
	if not music.reduced_motion:
		UI.enter(menu)

func _highlight(index: int) -> void:
	if pending != "":
		return
	if index!=row:
		get_node("/root/Sfx").play("focus")
	row = index
	hint.text = MODES[ORDER[index]][1]
	for i in entries.size():
		if i==index:
			UI.accent(entries[i])
		else:
			entries[i].remove_theme_stylebox_override("normal")
			entries[i].remove_theme_color_override("font_color")
		entries[i].get_child(0).modulate = UI.GOLD if i==index else UI.CYAN

func _play(path: String) -> void:
	if pending != "":
		return
	get_node("/root/Sfx").play("buy")
	# Aquece as texturas em paralelo. Scripts e cenas ficam na thread principal.
	var art := "res://assets/art/"
	if path == MODES[4][2]:
		for file in ResourceLoader.list_directory(art):
			if file.get_extension() not in ["png","jpg"] or ResourceLoader.has_cached(art+file):
				continue
			if ResourceLoader.load_threaded_request(art+file,"Texture2D")==OK:
				loading.append(art+file)
	total = loading.size()
	pending = path
	for button in entries:
		button.disabled = true
	settings.disabled = true
	history_button.disabled = true
	expedition.disabled = true
	egypt_button.disabled = true
	hint.text = "Preparando Pharaoh.exe…" if path.ends_with("pharaoh_solo.tscn") else "Preparando " + MODES[ORDER[row]][0] + "…"

func _check_loading() -> void:
	for i in range(loading.size()-1,-1,-1):
		var status := ResourceLoader.load_threaded_get_status(loading[i])
		if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			textures.append(ResourceLoader.load_threaded_get(loading[i]))
		loading.remove_at(i)
	if not loading.is_empty():
		hint.text = "Preparando %s…  %d%%" % [MODES[ORDER[row]][0],int(100.0*(total-loading.size())/total)]
		return
	var path := pending
	pending = ""
	if get_tree().change_scene_to_file(path)==OK:
		return
	textures.clear()
	for button in entries:
		button.disabled = false
	settings.disabled = false
	history_button.disabled = false
	expedition.disabled = false
	egypt_button.disabled = false
	entries[row].grab_focus()
	hint.text = "Falha ao abrir o modo. Selecione para tentar de novo."

func _process(delta: float) -> void:
	if pending != "":
		_check_loading()
		return
	menu.position.y = (size.y-648)*0.5
	if not music.reduced_motion:
		elapsed += delta
		queue_redraw()

func _draw() -> void:
	var font := preload("res://assets/shared/ui/fonts/Exo2.ttf")
	var t := elapsed
	var h := maxf(size.y*1.16,size.x*0.67)
	var center := Vector2(465+(size.x-465)*0.5+6*sin(t*0.18),-5)
	var rect := Rect2(center-Vector2(h*0.89,0),Vector2(h*1.78,h))
	draw_rect(Rect2(Vector2.ZERO,size),UI.INK)
	draw_texture_rect(CITY,rect,false,Color("e7dafa"))
	if music.detail>0:
		var halo := preload("res://assets/shared/vfx/textures/flare_01.png")
		for j in 5:
			var at := Vector2(490+j*161, size.y-65+28*sin(t*0.65+j))
			draw_texture_rect(halo,Rect2(at-Vector2(150,110),Vector2(300,220)),false,Color(0.61,0.27,1,0.26))
	for i in [8,24,40][music.detail]:
		var x := 450+fposmod(i*131.5+12*sin(t*0.7+i),size.x-450)
		var y := size.y-fposmod(i*91.1+t*(11+i%5*4),size.y)
		var a := 0.45+0.25*sin(t*2+i)
		if music.detail==2 and i%3==0:
			draw_texture_rect(preload("res://assets/shared/vfx/textures/star_04.png"),Rect2(x-13,y-13,26,26),false,Color(1,0.74,0.34,a))
		draw_circle(Vector2(x,y),1.6,Color(1,0.81,0.39,a))
	for i in 4:
		var at := Vector2(480+fposmod(t*33+i*47,size.x-455),110+28*sin(t+i*4))
		var wing := 6*sin(t*8+i)
		for side in [-1,1]:
			draw_colored_polygon(PackedVector2Array([at,at+Vector2(side*7,-4),at+Vector2(side*15,wing-3),at+Vector2(side*7,2),at+Vector2(0,5)]),Color("211632"))
	draw_rect(Rect2(0,0,434,size.y),Color("0e0b1af8"))
	for i in 64:
		draw_rect(Rect2(434+3*i,0,3.1,size.y),Color(0.055,0.043,0.102,0.97*pow(1-i/64.0,1.6)))
	var y0 := (size.y-648)*0.5
	draw_set_transform(Vector2(54,y0))
	draw_string(font,Vector2(4,46),"N E O N    G R A V E Y A R D",HORIZONTAL_ALIGNMENT_LEFT,-1,14,UI.CYAN)
	draw_string(title_font,Vector2(1,118),"HELLAWIN",HORIZONTAL_ALIGNMENT_LEFT,-1,73,Color("972c28"))
	draw_string(title_font,Vector2(1,114),"HELLAWIN",HORIZONTAL_ALIGNMENT_LEFT,-1,73,Color("ffbf60"))
	draw_line(Vector2(3,134),Vector2(399,134),Color("6d4855"),1)
	draw_string(font,Vector2(309,591),"v"+str(ProjectSettings.get_setting("application/config/version")),HORIZONTAL_ALIGNMENT_RIGHT,85,14,Color("ab9fbf"))
	draw_set_transform(Vector2.ZERO)
