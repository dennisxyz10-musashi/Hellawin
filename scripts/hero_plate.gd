extends Node2D

@export var team_color := Color("5ee9ff")
@onready var skills = get_node_or_null("../Combat/Skills")
var caption := ""
var tag := ""
var fraction := 0.0
var protection := 0.0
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

func _process(_delta: float) -> void:
	if not skills:
		return
	_arrange()
	var label: String = tag + skills.hero.hero_name
	var health := clampf(float(skills.hp) / skills.maximum, 0, 1)
	var shield := clampf(float(skills.shield)/skills.maximum,0,1)
	if caption != label or fraction != health or protection != shield:
		caption = label
		fraction = health
		protection = shield
		queue_redraw()

func _draw() -> void:
	if caption.is_empty() or fraction<=0:
		return
	var font := ThemeDB.fallback_font
	draw_string_outline(font, Vector2(-56,-48), caption, HORIZONTAL_ALIGNMENT_CENTER,112,15,5,Color("100d22"))
	var gold := Color("ffda81")
	draw_string(font, Vector2(-56,-48), caption, HORIZONTAL_ALIGNMENT_CENTER,112,15,gold if local_player else Color.WHITE)
	if local_player:
		draw_colored_polygon(PackedVector2Array([Vector2(-10,-31),Vector2(0,-21),Vector2(10,-31)]),Color("100d22"))
		draw_colored_polygon(PackedVector2Array([Vector2(-6,-30),Vector2(0,-24),Vector2(6,-30)]),gold)
	draw_rect(Rect2(-44,-43,88,11),Color("100d22"))
	draw_rect(Rect2(-42,-41,84,7),Color("45253d"))
	draw_rect(Rect2(-42,-41,84*fraction,7),team_color)
	for x in [-21,0,21]:
		draw_line(Vector2(x,-41),Vector2(x,-34),Color(0,0,0,0.45),1)
	if protection>0:
		draw_rect(Rect2(-42,-43,84*protection,3),gold)
