extends Node2D

var combo_damage := 0
var combo_time := 0.0
var recovery_text := "Pronto"
var notice_time := 0.0

func _enter_tree() -> void:
	$Hero/Combat/Skills.feedback.connect(_notice)
	$Hero/Combat.selected.connect(_selected)
	$Hero/Combat.recovery.connect(_recovery)
	$Target.health_changed.connect(_health_changed)

func _selected(hero: HeroDefinition) -> void:
	$Guide/Feedback.text = ""
	combo_time = 0.0
	$Hero/Body.color = hero.color
	$Guide/Name.text = hero.hero_name + "   /   " + hero.attack_name
	$Guide/Name.modulate = hero.color

func _recovery(seconds: float) -> void:
	recovery_text = "Pronto" if seconds <= 0 else "Recarga   %.2f s" % seconds

func _notice(message: String) -> void:
	notice_time = 1.25
	$Guide/Feedback.text = message

func _process(delta: float) -> void:
	combo_time = maxf(0.0, combo_time - delta)
	$Guide/Ready.text = recovery_text
	if combo_time > 0:
		$Guide/Ready.text += "   •   Dano da sequência: %d" % combo_damage
	notice_time -= delta
	if notice_time <= 0:
		$Guide/Feedback.text = ""
	var skills = $Hero/Combat/Skills
	var hero: HeroDefinition = skills.hero
	var labels := PackedStringArray()
	for i in 3:
		var skill: AbilityDefinition = skills.slots[i]
		var wait: float = skills.cooldowns.get(skill, 0.0)
		var state := "%.1f s" % wait if wait > 0 else "pronta"
		if i == 2 and skills.training_level < 12:
			state = "nível 12"
		elif skills.hp <= skills.health_cost(skill):
			state = "vida insuficiente"
		elif skills.silence>0:
			state = "silêncio"
		elif skills.pending_slot==i:
			state = "na fila"
		elif wait>0 and wait<=skills.input_grace:
			state = "antecipe"
		elif wait<=0 and skills.health_cost(skill)>0:
			state = "−%d HP"%skills.health_cost(skill)
		labels.append("%s  %s · %s" % [["Q/LB", "E/RB", "Espaço/Y"][i], skill.title, state])
	var passive := hero.passive
	if hero.kit in [HeroDefinition.Kit.FRANK, HeroDefinition.Kit.SACI, HeroDefinition.Kit.JACK, HeroDefinition.Kit.TAURUS]:
		passive += " %d%%" % int(skills.charge * 100)
	if hero.kit==HeroDefinition.Kit.CERBERUS:
		passive += " • "+skills.extra.ELEMENTS[skills.extra.head]
	if hero.kit==HeroDefinition.Kit.BANSHEE:
		passive += " %d/%d" % [skills.extra.resonance,hero.resonance_hits]
	$Guide/Skills.text = "      ".join(labels) + "\nTreino Nv. %d   •   Vida %d/%d   •   %s   •   H / direcional ←  Simular golpe" % [
		skills.training_level, skills.hp, hero.max_hp, passive]
	var target = $Target
	var effects := PackedStringArray()
	if target.snare > 0:
		effects.append("Snare %.1f s" % target.snare)
	if target.stun > 0:
		effects.append("Atordoado")
	if target.weakened > 0:
		effects.append("Enfraquecido")
	if target.ticks > 0:
		effects.append("Sangrando")
	var near: bool = absf(target.position.x-$Hero.position.x)<106 and absf(target.position.y-$Hero.position.y)<70
	var lift := 54 if near else 0
	$Target/Bar.position.y = -48-lift
	$Target/HP.position.y = -76-lift
	$Target/Status.position.y = -108-lift
	if skills.grab_time>0:
		$Guide/Feedback.text = "Mire para arremessar   •   %.1f s" % skills.grab_time
	$Target/Status.text = " · ".join(effects) if target.hp > 0 else ""

func _health_changed(hp: int, maximum: int, lost: int) -> void:
	$Target/HP.text = "%d / %d" % [hp, maximum] if hp else "Reiniciando..."
	$Target/Bar.scale.x = float(hp) / maximum
	$Target/Block.modulate = Color.WHITE if hp else Color.DIM_GRAY
	if lost > 0:
		combo_damage = lost if combo_time <= 0 else combo_damage + lost
		combo_time = 3.0

func _ready() -> void:
	# Os efeitos ficam uma camada abaixo do herói e acima do cenário.
	$Hero.z_index = 2
	var panel := ColorRect.new()
	panel.color = Color("0b0c23ce")
	panel.size = Vector2(1152,172)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Guide.add_child(panel)
	$Guide.move_child(panel,0)
	$Target/Block.self_modulate = Color.TRANSPARENT
	$Target/Mark.hide()
	var dummy := Sprite2D.new()
	dummy.texture = preload("res://assets/art/graveyard_units.png")
	dummy.region_enabled = true
	dummy.region_rect = Rect2(500,500,236,267)
	dummy.scale = Vector2.ONE * 0.26
	$Target/Block.add_child(dummy)

func _draw() -> void:
	var city := preload("res://assets/art/neon_graveyard.png")
	draw_texture_rect_region(city,Rect2(0,0,1800,530),Rect2(0,0,city.get_width(),city.get_height()*0.35),Color("8c7eac"))
	for x in range(24,1800,48):
		draw_line(Vector2(x,530),Vector2(x,520),Color("fbb760"),2)
