extends Node2D

const ACTIONS := ["move_left","move_right","move_down","jump","aim_left","aim_right",
	"aim_up","aim_down","attack","next_hero","skill_a","skill_b","ultimate"]
@export var roster: Array[HeroDefinition]
@export var bots_mode := false
@export var teams_mode := false
var fighters := []
var confirmed := {}
var blue
var red
var choosing := true
var over := false
var ready_blue := false
var ready_red := false

func _ready() -> void:
	for action in ACTIONS:
		var prefixes := ["key_", "pad_"]
		if teams_mode:
			prefixes = ["key_", "pad0_", "pad1_", "pad2_", "pad3_", "pad4_"]
		for prefix in prefixes:
			var local: String = prefix + action
			if InputMap.has_action(local):
				InputMap.erase_action(local)
			InputMap.add_action(local, InputMap.action_get_deadzone(action))
			for event in InputMap.action_get_events(action):
				var pad := event is InputEventJoypadMotion or event is InputEventJoypadButton
				if pad == prefix.begins_with("pad"):
					var binding = event.duplicate()
					if pad and teams_mode:
						var id := int(prefix[3])
						var connected := Input.get_connected_joypads()
						binding.device = connected[id] if id < connected.size() else 32+id
					InputMap.action_add_event(local,binding)
	_floor(Vector2(576,592),Vector2(1152,64))
	_floor(Vector2(-12,275),Vector2(24,700))
	_floor(Vector2(1164,275),Vector2(24,700))
	_floor(Vector2(280,438),Vector2(280,16),true)
	_floor(Vector2(872,438),Vector2(280,16),true)
	_floor(Vector2(576,308),Vector2(300,16),true)
	if teams_mode:
		var strip := preload("res://scripts/squad_strip.gd").new()
		strip.name = "Squads"
		$Canvas.add_child(strip)
		for i in 6:
			var x := 118 + i*138 if i<3 else 1034 - (i-3)*138
			var actor = _fighter(x,"key_" if i==0 else "pad%d_" % (i-1),i)
			if i>=3:
				actor.collision_layer = 64
				actor.get_node("Combat/Input").direction = Vector2.LEFT
				actor.get_node("Combat").aim = Vector2.LEFT
				actor.get_node("Nameplate").team_color = Color("ff516a")
			actor.get_node("Nameplate").tag = "J%d " % (i+1)
			fighters.append(actor)
			if bots_mode and i>0:
				attach_bot(actor)
		$Canvas/Help.text = "T / →   Trocar herói     •     W / A   Confirmar     •     Conecte os controles antes de entrar"
		if bots_mode:
			$Canvas/Help.text = "T   Trocar herói     •     W   Começar com cinco bots"
		return
	blue = _fighter(240, "key_", 0)
	red = _fighter(912, "pad_", 1)
	red.collision_layer = 64
	red.get_node("Nameplate").team_color = Color("ff516a")
	red.get_node("Combat/Input").direction = Vector2.LEFT
	red.get_node("Combat").aim = Vector2.LEFT
	$Canvas/Help.text = "J1   T para trocar, W para confirmar     •     J2   Direcional → para trocar, A para confirmar"

func attach_bot(actor) -> void:
	actor.add_to_group("no_reticle")
	actor.get_node("Combat").queue_redraw()
	actor.get_node("LocalInput").set_physics_process(false)
	actor.get_node("Combat/Input").set_physics_process(false)
	actor.add_child(preload("res://scripts/input/arena_bot.gd").new())

func _floor(point: Vector2, size: Vector2, one_way := false) -> void:
	var floor_body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	shape.one_way_collision = one_way
	if one_way:
		floor_body.add_to_group("one_way")
	floor_body.add_child(shape)
	floor_body.position = point
	add_child(floor_body)
	var rect := ColorRect.new()
	rect.position = -size/2
	rect.size = size
	rect.color = Color("281e3f") if one_way else Color("21182f")
	if size.x>50:
		var edge := Color("77edeb") if point.x<500 else (Color("ff728e") if point.x>650 else Color("ffbf63"))
		for j in 3:
			var line := ColorRect.new()
			line.position.y = [0,3,9][j]
			line.size = Vector2(size.x,[3,6,2][j])
			line.color = Color(edge,[0.95,0.26,0.45][j])
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rect.add_child(line)
	floor_body.add_child(rect)

func _fighter(x: float, prefix: String, slot: int):
	var body = preload("res://scenes/heroes/test_hero.tscn").instantiate()
	body.set_script(preload("res://scripts/systems/duelist.gd"))
	body.position = Vector2(x,536)
	body.collision_layer = 4
	body.collision_mask = 1 | 4 | 64
	body.add_to_group("duelists")
	body.add_to_group("training_targets")
	body.get_node("LocalInput").prefix = prefix
	var combat := preload("res://scripts/systems/basic_attack.gd").new()
	combat.name = "Combat"
	combat.roster = roster
	body.add_child(combat)
	var input := preload("res://scripts/input/combat_input.gd").new()
	input.name = "Input"
	input.prefix = prefix
	combat.add_child(input)
	var skills := preload("res://scripts/systems/skills.gd").new()
	skills.name = "Skills"
	combat.add_child(skills)
	add_child(body)
	combat._select(slot)
	return body

func opponent(actor):
	return red if actor == blue else blue

func _draw() -> void:
	draw_rect(Rect2(0,0,1152,648),Color("110e23"))
	for i in 16:
		draw_circle(Vector2(576,226),380-i*17,Color(0.85,0.28,0.38,0.019))
	for i in 80:
		draw_circle(Vector2((i*79)%1152,65+(i*131)%280),0.65+i%3*0.3,Color("cd92ff88"))
	draw_circle(Vector2(576,235),105,Color("582438"))
	draw_circle(Vector2(576,235),92,Color("e77550"))
	draw_circle(Vector2(576,235),86,Color("ff995c"))
	for side in [-1,1]:
		draw_colored_polygon(PackedVector2Array([Vector2(576+side*58,196),Vector2(576+side*10,226),Vector2(576+side*41,224)]),Color("692544"))
	var grin := PackedVector2Array()
	for i in 11:
		grin.append(Vector2(516+i*12,261-0.65*pow(i-5,2)+9*(i%2)))
	draw_polyline(grin,Color("692544"),6,true)
	for i in 34:
		var h := 75 + (i*67)%154
		var p := Vector2(i*35,560-h)
		draw_rect(Rect2(p,Vector2(33,h)),Color("251c3b"))
		for j in 4:
			draw_rect(Rect2(p+Vector2(6+j%2*13,12+floorf(j/2.0)*21),Vector2(5,11)),Color("d9747440") if i%3 else Color("89bef94f"))
		draw_line(p+Vector2(16,-22),p+Vector2(16,0),Color("251c3b"),4)
		draw_line(p+Vector2(9,-16),p+Vector2(23,-16),Color("251c3b"),4)

func _pick(actor, prefix: String) -> bool:
	var combat = actor.get_node("Combat")
	if Input.is_action_just_pressed(prefix+"next_hero"):
		var slot: int = (combat.index+1) % roster.size()
		if slot == opponent(actor).get_node("Combat").index:
			slot = (slot+1) % roster.size()
		combat._select(slot)
	return Input.is_action_just_pressed(prefix+"jump")

func _physics_process(_delta: float) -> void:
	if over:
		if Input.is_action_just_pressed("restart_map"):
			get_tree().reload_current_scene()
		return
	if teams_mode:
		_teams_step()
		return
	for actor in [blue,red]:
		actor.get_node("Body").color = actor.get_node("Combat").definition.color
	if choosing:
		ready_blue = ready_blue or _pick(blue,"key_")
		ready_red = ready_red or _pick(red,"pad_")
		$Canvas/Status.text = "J1   %s          /          ESCOLHA SEU HERÓI          /          J2   %s" % [
			"Pronto" if ready_blue else "Teclado", "Pronto" if ready_red else "Controle"]
		if ready_blue and ready_red:
			choosing = false
			blue.set_deferred("active",true)
			red.set_deferred("active",true)
			$Canvas/Help.text = "J1   Clique · Q · E · Espaço      /      J2   RT · LB · RB · Y      /      Esc ou Start para pausar"
		return
	$Canvas/Status.text = _summary(blue) + "         ×         " + _summary(red)
	if blue.hp <= 0 or red.hp <= 0:
		over = true
		for actor in [blue,red]:
			actor.active = false
			actor.process_mode = Node.PROCESS_MODE_DISABLED
		$Canvas/Status.text = "Empate" if blue.hp == red.hp else ("J1 venceu!" if red.hp == 0 else "J2 venceu!")
		$Canvas/Help.text = "R / Start para jogar novamente    •    Esc para opções"

func _summary(actor) -> String:
	var skills = actor.get_node("Combat/Skills")
	var slots := PackedStringArray()
	for skill in skills.slots:
		var wait: float = skills.cooldowns.get(skill,0.0)
		slots.append("%.1fs" % wait if wait > 0 else "✓")
	return "%s   %d HP   •   %s" % [skills.hero.hero_name,skills.hp,"   ".join(slots)]

func _next_available(actor) -> void:
	var combat = actor.get_node("Combat")
	var taken := {}
	for player in confirmed:
		taken[player.get_node("Combat").index] = true
	for offset in range(1, roster.size()+1):
		var slot: int = (combat.index+offset) % roster.size()
		if not taken.has(slot):
			combat._select(slot)
			return

func _teams_step() -> void:
	if choosing:
		for actor in fighters:
			if confirmed.has(actor) or (bots_mode and actor!=fighters[0]):
				continue
			var prefix: String = actor.get_node("LocalInput").prefix
			if Input.is_action_just_pressed(prefix+"next_hero"):
				var original: int = actor.get_node("Combat").index
				_next_available(actor)
				if bots_mode:
					for bot in fighters.slice(1):
						if bot.get_node("Combat").index==actor.get_node("Combat").index:
							bot.get_node("Combat")._select(original)
							break
			if Input.is_action_just_pressed(prefix+"jump"):
				confirmed[actor] = true
				actor.get_node("Nameplate").tag = "✓ J%d " % (fighters.find(actor)+1)
				for other in fighters:
					if not confirmed.has(other) and other.get_node("Combat").index == actor.get_node("Combat").index:
						_next_available(other)
		for actor in fighters:
			actor.get_node("Body").color = actor.get_node("Combat").definition.color
		$Canvas/Status.text = "3v3   •   %d / 6 prontos" % confirmed.size()
		if bots_mode:
			$Canvas/Status.text = "3v3   •   Treino com bots"
			if confirmed.has(fighters[0]):
				for bot in fighters.slice(1):
					confirmed[bot] = true
		if confirmed.size() == 6:
			choosing = false
			for actor in fighters:
				actor.get_node("Nameplate").tag = "J%d " % (fighters.find(actor)+1)
				actor.set_deferred("active",true)
			$Canvas/Help.text = "Elimine a equipe adversária    •    Esc / Start para pausar"
		return
	var alive := [0,0]
	for actor in fighters:
		if actor.hp <= 0:
			actor.active = false
			actor.hide()
			actor.collision_layer = 0
			actor.process_mode = Node.PROCESS_MODE_DISABLED
		else:
			alive[int(actor.collision_layer == 64)] += 1
	$Canvas/Status.text = "Azul    %d   ×   %d    Vermelho" % alive
	if alive.has(0):
		over = true
		for actor in fighters:
			actor.active = false
			actor.process_mode = Node.PROCESS_MODE_DISABLED
		$Canvas/Status.text = "Empate" if alive[0]==alive[1] else ("Azul venceu!" if alive[0] else "Vermelho venceu!")
		$Canvas/Help.text = "R / Start para jogar novamente    •    Esc para opções"
