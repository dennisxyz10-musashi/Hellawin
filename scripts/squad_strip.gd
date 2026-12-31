extends Node2D

const Visual = preload("res://scripts/hero_visual.gd")
const COLORS := [Color("63e4ff"),Color("ff728d")]
const PANEL := Color("100f22ee")
var game
var is_map := false
var previous := {}

func _ready() -> void:
	game = get_parent().get_parent()
	is_map = game.has_method("team_sees")
	if is_map:
		position.y = 62

func _process(delta: float) -> void:
	if is_map:
		visible = not game.finished and not game.get_node("Display/BuildMenu").visible
	for actor in game.fighters:
		var hp := clampf(float(actor.hp)/maxi(1,actor.max_hp),0,1)
		previous[actor] = maxf(hp,move_toward(previous.get(actor,hp),hp,delta*0.68))
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var width := get_viewport_rect().size.x
	var order := [0,0]
	for i in game.fighters.size():
		var p = game.fighters[i]
		var team: int = i%2 if is_map else int(i>=3)
		if is_map and team!=game.local_slot%2:
			continue
		var def: HeroDefinition = p.get_node("Combat").definition
		var offset: float = 16+order[team]*125
		var x := offset if team==0 else width-offset-119-(42 if not is_map else 0)
		order[team] += 1
		var active: bool = p.hp>0
		var tint: Color = COLORS[team] if active else Color("857d94")
		var hp := clampf(float(p.hp)/maxi(p.max_hp,1),0,1)
		var pos := Vector2(x,12)
		draw_rect(Rect2(pos,Vector2(119,43)),PANEL)
		draw_rect(Rect2(pos,Vector2(119,43)),Color(tint,0.48),false,1)
		draw_rect(Rect2(pos,Vector2(3,43)),tint)
		var art: Array = Visual.SPRITES[def.kit]
		var cell: Vector2 = art[0].get_size()/Vector2(art[1])
		var rect := Rect2(Vector2(art[3]*cell.x,0),cell)
		draw_texture_rect_region(art[0],Rect2(pos+Vector2(2,1),Vector2(39,40)),rect,Color.WHITE if active else Color("706779"))
		var label := def.hero_name
		if not active:
			label = "FORA"
		elif not is_map and game.choosing and game.confirmed.has(p):
			label = "✓ "+label
		draw_string(font,pos+Vector2(41,18),label,HORIZONTAL_ALIGNMENT_LEFT,77,13,tint)
		var bar := pos+Vector2(41,25)
		draw_rect(Rect2(bar,Vector2(70,7)),Color("44324d"))
		draw_rect(Rect2(bar,Vector2(70*previous.get(p,hp),7)),Color("ffb957"))
		draw_rect(Rect2(bar,Vector2(70*hp,7)),tint)
		if p.get_node("Combat/Skills").ultimate>0:
			draw_line(pos+Vector2(4,41),pos+Vector2(117,41),Color("ffd280"),3)
