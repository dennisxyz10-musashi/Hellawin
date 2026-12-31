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
		elif skills.hp <= skill.cost:
			state = "vida insuficiente"
		labels.append("%s  %s · %s" % [["Q/LB", "E/RB", "Espaço/Y"][i], skill.title, state])
	var passive := hero.passive
	if hero.kit in [HeroDefinition.Kit.FRANK, HeroDefinition.Kit.SACI, HeroDefinition.Kit.JACK]:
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
	$Target/Status.text = " · ".join(effects) if target.hp > 0 else ""

func _health_changed(hp: int, maximum: int, lost: int) -> void:
	$Target/HP.text = "%d / %d" % [hp, maximum] if hp else "Reiniciando..."
	$Target/Bar.scale.x = float(hp) / maximum
	$Target/Block.modulate = Color.WHITE if hp else Color.DIM_GRAY
	if lost > 0:
		combo_damage = lost if combo_time <= 0 else combo_damage + lost
		combo_time = 3.0
		var number := Label.new()
		number.text = "−%d" % lost
		number.position = Vector2(-16, -85)
		number.modulate = Color.GOLD
		$Target.add_child(number)
		var tween := number.create_tween()
		tween.tween_property(number, "position:y", -123, 0.48)
		tween.tween_callback(number.queue_free)
