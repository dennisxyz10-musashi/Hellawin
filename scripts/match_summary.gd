extends Control

const UI = preload("res://scripts/interface_style.gd")
var egyptian := false
var title := ""
var hero_name := ""
var duration := ""
var portrait: Texture2D
var tint: Color
var stats := []
var items := []
var art := preload("res://assets/art/neon_graveyard.png")

func setup(w,skills,clock: Callable) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(860,310)
	egyptian = w.egyptian
	var team: int = w.progress.local_team
	var won: bool = w.winner==team
	tint = UI.GOLD if won else Color("ff8399")
	title = "VITÓRIA" if won else "DERROTA"
	hero_name = "%s   ·   Nível %d" % [skills.hero.hero_name,w.progress.level()]
	portrait = UI.PORTRAITS[skills.hero.kit]
	duration = clock.call(w.elapsed)
	stats = [
		["Obeliscos destruídos" if egyptian else "Torres destruídas","%d / 4"%(4-w.towers(1-team))],
		["Sua rota aberta",clock.call(w.opened_at) if w.opened_at>=0 else "—"],
		["Tropas",str(w.last_hits)],["Neutros",str(w.jungle_kills)],["Mortes",str(w.deaths)]
	]
	for item in skills.inventory.slots:
		items.append(item.icon)

func _text(x: int,y: int,width: int,caption: String,px: int,color: Color,align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(ThemeDB.fallback_font,Vector2(x,y),caption,align,width,px,color)

func _draw() -> void:
	if egyptian:
		draw_rect(Rect2(12,12,836,117),Color("422344"))
		for i in 8:
			var peak := Vector2(110+i*92,20+absf(3.5-i)*14)
			for side in [-1,1]:
				draw_colored_polygon(PackedVector2Array([peak,Vector2(peak.x,129),Vector2(peak.x+side*76,129)]),Color("a26547") if side==-1 else Color("6b414d"))
		draw_texture_rect(preload("res://assets/shared/vfx/textures/magic_01.png"),Rect2(374,14,112,112),false,Color("ffda8066"))
	else:
		draw_texture_rect_region(art,Rect2(12,12,836,117),Rect2(0,0,art.get_width(),art.get_height()*0.245),Color("746282"))
	draw_rect(Rect2(12,12,836,117),Color("0e0a225a"))
	draw_line(Vector2(12,129),Vector2(848,129),tint,2)
	_text(0,43,860,"P H A R A O H . E X E" if egyptian else "N E O N    G R A V E Y A R D",13,UI.PALE)
	_text(0,98,860,title,44,tint)
	_text(685,66,145,"DURAÇÃO",12,UI.PALE)
	_text(685,96,145,duration,24,Color.WHITE)
	draw_texture_rect(portrait,Rect2(40,26,90,90),false)
	_text(36,169,320,hero_name,20,UI.PALE,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 6:
		var tile := Rect2(554+46*i,142,37,37)
		draw_rect(tile,Color("251e38"))
		draw_rect(tile,Color("53415e"),false,1)
		if i<items.size():
			draw_texture_rect(items[i],tile.grow(-1),false)
	for i in stats.size():
		var x := 31+i*161
		draw_rect(Rect2(x,196,154,87),Color("211c36"))
		draw_line(Vector2(x,196),Vector2(x+154,196),Color(tint,0.48),2)
		_text(x,232,154,stats[i][1],24,Color.WHITE)
		_text(x,263,154,stats[i][0],14,Color("c7bddc"))
