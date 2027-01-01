extends SceneTree

var failed := false
var actor
var target
var skills

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label, " HP=", target.hp)
	failed = failed or not ok

func tap(code: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.device = 0
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await frames(2)

func place(x: float) -> void:
	actor.position = Vector2(300, 506)
	actor.velocity = Vector2.ZERO
	target.reset()
	target.position = Vector2(630, 494)
	target.velocity = Vector2.ZERO
	await frames(2)
	actor.position = Vector2(x, 506)
	await frames(4)

func run() -> void:
	var level = load("res://scenes/main.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	actor = level.get_node("CombatTraining/Hero")
	target = level.get_node("CombatTraining/Target")
	skills = actor.get_node("Combat/Skills")
	await frames(5)
	for test in [["Lycan", 500, 361], ["Vesper", 430, 332], ["Frank", 588, 335], ["Saci", 460, 358],
			["Phantom", 385, 384], ["Ankh", 500, 360], ["Banshee", 450, 340], ["Cerberus", 510, 365], ["Jack", 500, 360]]:
		await place(test[1])
		await tap(KEY_Q)
		await frames(18)
		check(skills.hero.hero_name == test[0] and target.hp == test[2], "Q " + test[0])
		var before: float = skills.cooldowns.get(skills.hero.skill_a, 0.0)
		await tap(KEY_Q)
		check(before > 0 and skills.cooldowns[skills.hero.skill_a] < before, "recarga " + test[0])
		await tap(KEY_T)
	for name in ["Taurus","Boitatá","Medusa","Yeti"]:
		await place(535)
		await tap(KEY_Q)
		await frames(30)
		check(skills.hero.hero_name==name and target.hp<400,"Q "+name)
		check(skills.cooldowns.get(skills.hero.skill_a,0)>0,"recarga "+name)
		await tap(KEY_T)
	await tap(KEY_T)
	await tap(KEY_T)
	await place(430)
	await tap(KEY_SPACE)
	check(target.hp == 400, "onda não é instantânea")
	await frames(36)
	check(target.hp == 220 and target.snare > 0, "onda para a direita")
	target.walk_speed = 180
	await frames(45)
	check(absf(target.position.x - 654) < 1 and target.outgoing(40) == 40, "snare limita deslocamento e permite atacar")
	await frames(87)
	check(target.snare == 0 and target.position.x > 675 and target.hp == 220, "expiração e impacto único")
	await place(840)
	skills.cooldowns.clear()
	skills.cast(2, Vector2.LEFT)
	await frames(40)
	check(target.hp == 220, "onda para a esquerda")
	await place(430)
	skills.cooldowns.clear()
	skills.cast(2, Vector2.LEFT)
	await frames(40)
	check(target.hp == 400, "alvo atrás de Frank")
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(2, 100)
	wall.add_child(shape)
	wall.position = Vector2(520, 500)
	level.add_child(wall)
	await frames(3)
	skills.cooldowns.clear()
	skills.cast(2, Vector2.RIGHT)
	await frames(50)
	check(target.hp == 400, "parede bloqueia onda")
	wall.queue_free()
	skills.cooldowns.clear()
	await tap(KEY_W)
	check(not skills.cast(2, Vector2.RIGHT) and not skills.cooldowns.has(skills.hero.ultimate),
		"soco no ar não inicia recarga")
	var combat = actor.get_node("Combat")
	combat._select(6)
	await place(583)
	skills.cooldowns.clear()
	skills.cast(1,Vector2.RIGHT)
	await frames(12)
	check(target.hp==362 and target.position.x>630,"Banshee repele com E")
	await place(570)
	skills.cast(2,Vector2.RIGHT)
	await frames(35)
	check(target.hp<=354,"Réquiem aplica pulsos")
	var training = level.get_node("CombatTraining")
	check(training.combo_damage==400-target.hp+38,"soma E e pulsos do Réquiem")
	training._process(3.1)
	check(training.combo_time==0 and not training.get_node("Guide/Ready").text.contains("sequência"),"limpa sequência")
	combat._select(7)
	await place(450)
	skills.cooldowns.clear()
	skills.cast(1,Vector2.RIGHT)
	skills.receive_damage(100)
	check(skills.extra.head==1 and skills.hp==skills.hero.max_hp-85,"Gelo reduz dano")
	await frames(40)
	skills.cast(1,Vector2.RIGHT)
	check(skills.extra.head==2 and is_equal_approx(skills.attack_rate(),1.15),"Raio acelera ataques")
	skills.cast(2,Vector2.RIGHT)
	check(target.hp==256 and target.ticks==3,"Três cabeças atacam juntas")
	await frames(95)
	check(target.hp==247 and target.ticks==0,"Queimadura em três pulsos")
	combat._select(8)
	await place(370)
	skills.cooldowns.clear()
	skills.cast(1,Vector2.RIGHT)
	await frames(5)
	check(skills.buff>0,"Jack ativa cavalgada")
	skills.cast(2,Vector2.RIGHT)
	await frames(24)
	check(actor.position.x>450 and actor.position.y<430,"Jack decola")
	await frames(105)
	check(actor.flight.is_zero_approx(),"Jack encerra voo")
	combat._select(3)
	skills.cooldowns.clear()
	var e = skills.hero.skill_b
	skills.cooldowns[e] = 0.095
	await tap(KEY_E)
	await frames(6)
	check(skills.buff>0 and skills.cooldowns[e]>1,"E antecipado durante os últimos 100 ms")
	skills.cooldowns[e] = 0.20
	await tap(KEY_E)
	await frames(14)
	check(skills.cooldowns[e]==0,"comando cedo demais não dispara")
	skills.cooldowns[e] = 0.09
	skills.request_cast(1,Vector2.RIGHT)
	skills.silence = 0.4
	await frames(10)
	check(skills.pending_slot==-1 and skills.cooldowns[e]==0,"silêncio cancela a fila")
	skills.silence = 0
	skills.cooldowns[skills.hero.skill_a] = 1.0
	skills.cooldowns[e] = 0.09
	skills.request_cast(1,Vector2.RIGHT)
	await tap(KEY_Q)
	await frames(6)
	check(skills.cooldowns[e]>1 and skills.pending_slot==-1,"Q indisponível preserva o E antecipado")
	skills.cooldowns[e] = 0.09
	skills.request_cast(1,Vector2.RIGHT)
	combat._select(0)
	await frames(10)
	check(skills.pending_slot==-1 and skills.buff==0,"troca cancela o comando anterior")
	quit(int(failed))
