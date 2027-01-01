extends SceneTree

var failed := false
var actor
var target
var skills
var combat

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func next_hero(x: float) -> void:
	actor.position = Vector2(x, 506)
	actor.velocity = Vector2.ZERO
	target.position = Vector2(630, 494)
	target.velocity = Vector2.ZERO
	target.reset()
	combat.command(Vector2.RIGHT, false, true)
	await frames(3)

func run() -> void:
	for binding in [
		["skill_a", KEY_Q, JOY_BUTTON_LEFT_SHOULDER],
		["skill_b", KEY_E, JOY_BUTTON_RIGHT_SHOULDER],
		["ultimate", KEY_SPACE, JOY_BUTTON_Y],
		["training_hit", KEY_H, JOY_BUTTON_DPAD_LEFT]
	]:
		var key := InputEventKey.new()
		key.physical_keycode = binding[1]
		var button := InputEventJoypadButton.new()
		button.button_index = binding[2]
		button.device = 0
		check(key.is_action(binding[0]) and button.is_action(binding[0]), "atalhos " + binding[0])
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	actor = scene.get_node("CombatTraining/Hero")
	target = scene.get_node("CombatTraining/Target")
	combat = actor.get_node("Combat")
	skills = combat.get_node("Skills")
	await frames(5)
	skills.training_level = 11
	check(not skills.cast(2, Vector2.RIGHT), "bloqueio antes do nível 12")
	skills.training_level = 12
	var extra = target.duplicate()
	target.get_parent().add_child(extra)
	extra.position = Vector2(540,494)
	var outside = target.duplicate()
	target.get_parent().add_child(outside)
	outside.position = Vector2(755,494)
	actor.position.x = 480
	Input.action_press("skill_a")
	await frames(2)
	Input.action_release("skill_a")
	check(not skills.cast(0, Vector2.RIGHT), "recarga Q")
	await frames(18)
	check(target.hp == 361 and absf(actor.position.x-480-skills.hero.skill_a.reach)<0.1, "investida atravessa e para no alcance")
	check(extra.hp==361 and extra.ticks==4 and target.ticks==4,"Q atinge dois e aplica sangramento uma vez")
	check(outside.hp==400 and actor.get_collision_exceptions().is_empty(),"limite de alcance e colisões restauradas")
	extra.queue_free()
	outside.queue_free()
	await frames(32)
	check(target.hp == 354, "sangramento")
	Input.action_press("move_left")
	await frames(3)
	check(actor.speed_factor > 1, "Blood Scent ao perseguir")
	Input.action_release("move_left")
	skills.cast(1, Vector2.RIGHT)
	check(target.outgoing(40) == 26 and skills.attack_rate() > 1, "uivo")
	skills.simulate_hit()
	var before: int = skills.hp
	Input.action_press("ultimate")
	await frames(3)
	Input.action_release("ultimate")
	check(skills.hp == before and skills.moon(), "transformação sem cura instantânea")
	skills.receive_damage(40,true)
	check(skills.hp == before-20,"resistência mágica")
	skills.receive_damage(40)
	check(skills.hp == before-40,"resistência física")
	var damage: int = skills._deal(target,50)
	check(skills.hp == before-40+roundi(damage*0.2),"dreno de magia")
	await frames(310)
	check(skills.ultimate == 0 and target.outgoing(40) == 40 and target.ticks == 0, "expiração")
	await next_hero(510)
	skills.cast(1, Vector2.RIGHT)
	check(skills.hp == 215, "pacto")
	var distant = target.duplicate()
	distant.position.x = 790
	target.get_parent().add_child(distant)
	var second = target.duplicate()
	second.position.x = 710
	target.get_parent().add_child(second)
	await frames(3)
	skills.cast(0, Vector2.RIGHT)
	await frames(25)
	check(target.hp == 332 and second.hp == 332, "lança perfura dois alvos uma vez")
	check(skills.hp == 249, "roubo de vida")
	check(distant.hp == 400,"limite de 217 px da lança perfurante")
	distant.queue_free()
	second.queue_free()
	actor.position.x = target.position.x - 65
	await frames(2)
	skills.simulate_hit()
	before = skills.hp
	skills.cast(2, Vector2.RIGHT)
	await frames(35)
	check(target.hp == 288 and skills.hp == before + 22, "drenagem periódica")
	await next_hero(300)
	check(not skills.cast(1,Vector2.RIGHT) and not skills.cooldowns.has(skills.hero.skill_b),"E de Frank sem alvo conserva recarga")
	actor.position.x = 525
	await frames(3)
	skills.simulate_hit()
	check(skills.charge == 1, "bateria ao receber dano")
	skills.cast(1, Vector2.RIGHT)
	await frames(25)
	check(target.hp==373 and target.stun>0 and absf(target.position.x-actor.position.x)<50,"agarrão com choque amplificado")
	await frames(118)
	check(skills.grab_target==null and target.hp==292 and target.position.x>750,"quatro choques e arremesso")
	target.reset()
	actor.position.x = 588
	target.position = Vector2(630,494)
	target.velocity = Vector2.ZERO
	await frames(3)
	skills.cast(0, Vector2.RIGHT)
	await frames(6)
	check(target.hp == 335 and target.position.y < 470, "lançamento de Frank")
	await frames(40)
	skills.cast(2, Vector2.RIGHT)
	await frames(35)
	check(target.hp == 155 and target.snare > 0, "soco sísmico")
	await next_hero(300)
	skills.cast(1, Vector2.RIGHT)
	Input.action_press("move_right")
	await frames(42)
	Input.action_release("move_right")
	check(actor.speed_factor > 1 and actor.position.x <= 590, "Wind Rider mantém colisão")
	Input.action_press("move_left")
	await frames(18)
	Input.action_release("move_left")
	await frames(15)
	check(skills.charge == 1, "carga por movimento")
	combat.command(Vector2.RIGHT, true, false)
	await frames(25)
	check(target.hp == 361 and skills.charge < 1, "ataque carregado")
	skills.cast(0, Vector2.RIGHT)
	await frames(25)
	check(target.hp == 319 and target.stun > 0 and target.outgoing(40) == 0 and target.position.y < 490, "Twister ergue e atordoa")
	await frames(80)
	check(target.outgoing(40) == 40, "fim do atordoamento")
	actor.position.x = 466
	skills.cast(2, Vector2.RIGHT)
	await frames(36)
	var initial_hp: int = target.hp
	check(initial_hp==319-skills.hero.ultimate.periodic_damage and target.position.x>630,"primeiro pulso e empurrão do tornado")
	await frames(45)
	check(target.hp<initial_hp and target.slow_time==0,"Hurricane periódico antes da lentidão")
	await frames(80)
	check(skills.ultimate==0 and target.slow_time>2 and is_equal_approx(target.slow_amount,0.30),"lentidão ao terminar o tornado")
	await frames(160)
	check(target.slow_time==0 and target.slow_amount==0,"fim da lentidão")
	await next_hero(300)
	check(skills.ultimate == 0 and actor.speed_factor == 1, "troca cancela bônus")
	await next_hero(300)
	await next_hero(300)
	await next_hero(300)
	while combat.definition.kit!=HeroDefinition.Kit.VESPER:
		await next_hero(300)
	skills.cooldowns.clear()
	actor.position.x = 430
	skills.hp = 35
	check(not skills.cast(1, Vector2.RIGHT) and skills.hp == 35, "pacto não mata")
	skills.cast(0, Vector2.RIGHT)
	await next_hero(300)
	skills.simulate_hit()
	before = skills.hp
	await frames(25)
	check(target.hp == 332 and skills.hp == before, "projétil mantém origem sem curar outro perfil")
	quit(int(failed))
