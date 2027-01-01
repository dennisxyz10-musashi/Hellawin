extends ColorRect

const UI = preload("res://scripts/interface_style.gd")
const Logbook = preload("res://scripts/systems/match_telemetry.gd")
var records := []
var page := 0
var back := Button.new()
var older := Button.new()
var newer := Button.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color("09071ce8")
	for button in [back,newer,older]:
		add_child(button)
		button.size = Vector2(158,41)
	back.text = "Voltar   ·   Esc"
	newer.text = "Mais recentes"
	older.text = "Mais antigas"
	back.pressed.connect(close)
	newer.pressed.connect(_page.bind(-1))
	older.pressed.connect(_page.bind(1))
	UI.accent(back)
	resized.connect(_layout)
	_layout()
	hide()

func _layout() -> void:
	var base := size*0.5+Vector2(-451,221)
	back.position = base
	newer.position = base+Vector2(572,0)
	older.position = base+Vector2(744,0)
	queue_redraw()

func open() -> void:
	records = Logbook.history_from()
	records.reverse()
	page = 0
	get_parent().menu.hide()
	show()
	_page(0)
	back.grab_focus()

func close() -> void:
	hide()
	get_parent().menu.show()
	get_parent().history_button.grab_focus()

func _page(step: int) -> void:
	page = clampi(page+step,0,maxi(0,ceili(records.size()/6.0)-1))
	newer.disabled = page==0
	older.disabled = (page+1)*6>=records.size()
	if not get_viewport().gui_get_focus_owner():
		back.grab_focus()
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	draw_set_transform(size*0.5-Vector2(451,252))
	draw_string(font,Vector2(0,30),"Histórico de partidas",0,-1,30,UI.GOLD)
	draw_string(font,Vector2(0,61),"Últimas 50 partidas locais    /    "+Logbook.duration_summary(records),0,902,14,UI.CYAN)
	if records.is_empty():
		draw_string(font,Vector2(0,254),"Conclua uma partida para ver seu primeiro resultado.",1,902,18,UI.PALE)
	for i in 6:
		var index := page*6+i
		if index>=records.size():
			break
		var row: Dictionary = records[index]
		var y := 84+i*63
		var tint := UI.CYAN if int(row.get("team",0))==int(row.get("winner",-1)) else Color("ff8299")
		draw_rect(Rect2(0,y,902,58),Color("211c36"))
		draw_rect(Rect2(0,y,4,58),tint)
		var kit := int(row.get("kit",-1))
		if kit>=0 and kit<UI.PORTRAITS.size():
			draw_texture_rect(UI.PORTRAITS[kit],Rect2(15,y+5,48,48),false)
		draw_string(font,Vector2(76,y+24),"VITÓRIA" if tint==UI.CYAN else "DERROTA",0,-1,15,tint)
		draw_string(font,Vector2(76,y+45),str(row.get("mode","")),0,-1,13,UI.PALE)
		draw_string(font,Vector2(196,y+24),Logbook.format_summary(row),0,696,15,UI.PALE)
		var details := str(row.get("date",""))+"     •     Equipe "+("azul" if int(row.get("team",0))==0 else "vermelha")
		var siege: Variant = row.get("siege_s",-1)
		if (siege is float or siege is int) and siege>=0:
			details += "     •     Após abrir rota   %02d:%02d"%[floori(siege/60.0),int(siege)%60]
		if row.has("version"):
			details += "     •     v"+str(row.version)
		draw_string(font,Vector2(196,y+45),details,0,690,13,Color("beaeda"))
