extends Node2D

@export var team_color := Color("5ee9ff")
@onready var skills = get_node_or_null("../Combat/Skills")
var caption := ""
var tag := ""
var fraction := 0.0
var protection := 0.0
var recent_hp := 0.0
var loss_hold := 0.0
var last_row := -29.0
var previous_tint := Color.TRANSPARENT
var local_player := false

func _ready() -> void:
	var actor := get_parent()
	local_player = actor.get_parent().has_method("players_in_world") and actor.name=="Hero"

# Só desloca a placa. Cada herói reserva espaço depois dos anteriores.
func _arrange() -> void:
	var actor := get_parent()
	var arena := actor.get_parent()
	if not arena or not arena.has_method("players_in_world"):
		return
	var earlier := []
	for player in arena.players_in_world():
		if player == actor:
			break
		if is_instance_valid(player) and player.is_visible_in_tree() and absf(player.global_position.x-actor.global_position.x)<116:
			var plate = player.get_node_or_null("Nameplate")
			if plate and plate.fraction>0:
				earlier.append(plate)
	position.y = -29
	for row in earlier.size():
		var clear := true
		for plate in earlier:
			if absf(plate.global_position.y-global_position.y)<35:
				clear = false
				break
		if clear:
			break
		position.y -= 36

func _process(delta: float) -> void:
	if not skills:
		return
	_arrange()
	var label: String = tag + skills.hero.hero_name
	var health := clampf(float(skills.hp) / skills.maximum, 0, 1)
	var shield := clampf(float(skills.shield)/skills.maximum,0,1)
	var previous_hp := recent_hp
	if fraction>health:
		loss_hold = 0.16
	loss_hold = maxf(0,loss_hold-delta)
	if health<=0 or health>=recent_hp or get_node("/root/Music").reduced_motion:
		recent_hp = health
	elif loss_hold<=0:
		recent_hp = move_toward(recent_hp,health,delta*0.85)
	if caption != label or fraction != health or protection != shield or previous_hp!=recent_hp or position.y!=last_row or team_color!=previous_tint:
		last_row = position.y
		previous_tint = team_color
		caption = label
		fraction = health
		protection = shield
		queue_redraw()

func _draw() -> void:
	if caption.is_empty() or fraction<=0:
		return
	var font := ThemeDB.fallback_font
	if position.y < -30:
		var anchor := Vector2(0,-position.y-54)
		draw_line(Vector2(0,-31),anchor,Color("100d22cc"),3,true)
		draw_line(Vector2(0,-31),anchor,Color(team_color,0.7),1,true)
		draw_circle(anchor,2.5,team_color)
	draw_rect(Rect2(-52,-64,104,20),Color("100d2288"))
	draw_string_outline(font, Vector2(-56,-48), caption, HORIZONTAL_ALIGNMENT_CENTER,112,15,5,Color("100d22"))
	var gold := Color("ffda81")
	draw_string(font, Vector2(-56,-48), caption, HORIZONTAL_ALIGNMENT_CENTER,112,15,gold if local_player else Color.WHITE)
	if local_player:
		draw_colored_polygon(PackedVector2Array([Vector2(-10,-31),Vector2(0,-21),Vector2(10,-31)]),Color("100d22"))
		draw_colored_polygon(PackedVector2Array([Vector2(-6,-30),Vector2(0,-24),Vector2(6,-30)]),gold)
	draw_rect(Rect2(-44,-43,88,11),Color("100d22"))
	draw_rect(Rect2(-42,-41,84,7),Color("45253d"))
	if recent_hp>fraction:
		draw_rect(Rect2(-42,-41,84*recent_hp,7),Color("ffb76c"))
	draw_rect(Rect2(-42,-41,84*fraction,7),team_color)
	draw_rect(Rect2(-42,-41,84*fraction,2),Color(Color.WHITE,0.32))
	if fraction<=0.25:
		draw_rect(Rect2(-45,-44,90,13),Color("ff775b"),false,1.5)
	for x in [-21,0,21]:
		draw_line(Vector2(x,-41),Vector2(x,-34),Color(0,0,0,0.45),1)
	if protection>0:
		draw_rect(Rect2(-42,-43,84*protection,3),gold)
