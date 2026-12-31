extends Control

const ART = preload("res://assets/art/neon_graveyard.png")
const Visual = preload("res://scripts/hero_visual.gd")
const COLORS = [Color("65ecff"),Color("ff849a")]

func _label(point: Vector2,caption: String,ink: Color,size_px: int) -> void:
	draw_string(ThemeDB.fallback_font,point,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,ink)

func _draw() -> void:
	var room = get_parent()
	if not room.mode:
		return
	var map: bool = room.mode.selected!=0
	var slots := 3 if map else 1
	draw_rect(Rect2(0,0,446,510),Color("19162b"))
	draw_rect(Rect2(0,0,446,510),Color("463857"),false,1)
	draw_texture_rect_region(ART,Rect2(1,1,444,156),Rect2(0,0,ART.get_width(),ART.get_height()*0.62),Color("cfc4ec") if map else Color("9483ae"))
	draw_rect(Rect2(1,112,444,45),Color("100d21dd"))
	_label(Vector2(16,142),"NEON GRAVEYARD" if map else "ARENA   /   DUELO",Color("ffbc67"),20)
	var rows := [0,0]
	for side in 2:
		var x := 15+211*side
		_label(Vector2(x,188),"AZUL" if side==0 else "VERMELHO",COLORS[side],15)
		for j in slots:
			draw_rect(Rect2(x,202+j*76,202,68),Color("100e1d"))
			_label(Vector2(x+14,242+j*76),"Vaga livre",Color("857d98"),14)
	for token in room.session.players:
		var p: Dictionary = room.session.players[token]
		var side: int = p.team
		if rows[side]>=slots or p.hero<0:
			continue
		var point := Vector2(15+211*side,202+rows[side]*76)
		rows[side]+=1
		var tint: Color = COLORS[side]
		draw_rect(Rect2(point,Vector2(202,68)),Color("211d34"))
		draw_rect(Rect2(point,Vector2(3,68)),tint)
		var kit: Array = Visual.SPRITES[p.hero]
		var cell: Vector2 = kit[0].get_size()/Vector2(kit[1])
		draw_texture_rect_region(kit[0],Rect2(point+Vector2(5,3),Vector2(61,61)),Rect2(Vector2(kit[3]*cell.x,0),cell))
		var title: String = room.HEROES[p.hero]+(" • Você" if token==room.local_token else "")
		_label(point+Vector2(66,27),title,Color.WHITE,14)
		var state := "Pronto" if p.ready else "Escolhendo"
		_label(point+Vector2(66,50),state if p.connected else "Desconectado",tint if p.ready else Color("b6afc8"),13)
	_label(Vector2(16,464),"3v3   •   Seis jogadores, sem bots" if room.mode.selected==2 else "Equipes de 1, 2 ou 3 jogadores" if map else "Um jogador por equipe",Color("dfdaee"),15)
	_label(Vector2(16,488),"O anfitrião inicia após todos confirmarem.",Color("a49cb7"),14)
