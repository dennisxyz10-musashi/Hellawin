extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func axis(id: JoyAxis, value: float) -> void:
	var motion := InputEventJoypadMotion.new()
	motion.device = 0
	motion.axis = id
	motion.axis_value = value
	send(motion)

func run() -> void:
	var level = load("res://scenes/main.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	var arena = level.get_node("CombatTraining")
	var hero = arena.get_node("Hero")
	var combat = hero.get_node("Combat")
	var target = arena.get_node("Target")
	await frames(10)
	check(combat.definition.hero_name == "Lycan" and target.hp == 400, "treino inicial")
	combat.command(Vector2.RIGHT, true, false)
	check(target.hp == 400, "alcance limitado")
	check(combat.hit_time==0,"errar não confirma dano na mira")
	await frames(25)
	hero.position.x = 550
	await frames(2)
	var mouse := InputEventMouseMotion.new()
	mouse.position = root.get_stretch_transform() * hero.get_global_transform_with_canvas() * Vector2(70, 0)
	mouse.relative = Vector2(2, 0)
	send(mouse)
	var click := InputEventMouseButton.new()
	click.position = mouse.position
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	send(click)
	await frames(6)
	click.pressed = false
	send(click)
	check(combat.hit_time>0,"mira confirma dano aplicado")
	var after_lycan: int = 400-combat.definition.damage
	check(combat.definition.damage==31,"dano base experimental de Lycan")
	check(target.hp == after_lycan and combat.remaining > 0, "clique e bloqueio por recarga")
	Input.action_press("next_hero")
	await frames(2)
	Input.action_release("next_hero")
	check(combat.definition.hero_name == "Vesper" and combat.remaining > 0, "troca preserva recarga")
	hero.position.x = 420
	await frames(25)
	for direction in [Vector2.UP, Vector2.LEFT, Vector2.DOWN, Vector2(1, -1), Vector2.RIGHT]:
		axis(JOY_AXIS_RIGHT_X, direction.x)
		axis(JOY_AXIS_RIGHT_Y, direction.y)
		await frames(2)
		check(combat.aim.dot(direction.normalized()) > 0.99, "analógico " + str(direction))
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	await frames(3)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	check(target.hp == after_lycan, "projétil em trânsito")
	await frames(24)
	var after_vesper: int = after_lycan-combat.definition.damage
	check(target.hp == after_vesper, "impacto único de Vesper")
	check(combat.definition.reach==217,"alcance de Vesper")
	hero.position.x = 260
	combat.command(Vector2.RIGHT,true,false)
	await frames(30)
	check(target.hp==after_vesper,"fora do alcance de 217 px")
	var bag = combat.get_node("Skills").inventory
	var sight = bag.CATALOG[31]
	check(sight.id==&"twilight" and bag.equip(sight,"Vesper"),"Mira Crepuscular equipada")
	hero.position.x = 308
	combat.command(Vector2.RIGHT,true,false)
	await frames(32)
	check(target.hp==after_vesper,"Mira não alcança 298 px")
	hero.position.x = 310
	combat.command(Vector2.RIGHT,true,false)
	await frames(32)
	check(target.hp==after_vesper-combat.definition.damage,"Mira alcança 296 px")
	bag.sell(sight)
	target.hp = 350
	hero.position.x = 420
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(2, 100)
	wall.add_child(shape)
	wall.position = Vector2(450, 500)
	arena.add_child(wall)
	await frames(2)
	combat.command(Vector2.RIGHT, true, false)
	await frames(30)
	check(target.hp == 350, "parede fina bloqueia disparo")
	wall.queue_free()
	hero.position.x = 550
	await frames(2)
	combat.command(Vector2.RIGHT, true, true)
	check(target.hp == 286, "Frank")
	await frames(55)
	combat.command(Vector2.RIGHT, true, true)
	await frames(10)
	check(target.hp == 260, "Saci")
	target.take_damage(999)
	check(target.hp == 0, "vida mínima")
	await frames(100)
	check(target.hp == target.max_hp, "reinício do alvo")
	for name in ["Phantom", "Ankh", "Banshee", "Cerberus", "Jack", "Taurus", "Boitatá", "Medusa", "Yeti", "Lycan", "Vesper", "Frank", "Saci"]:
		combat.command(Vector2.RIGHT, false, true)
		hero.position = Vector2(300, 506)
		hero.velocity = Vector2.ZERO
		await frames(4)
		Input.action_press("jump")
		await frames(33)
		if name == "Vesper":
			check(is_equal_approx(hero.velocity.y, 115.0), "planeio ao segurar salto")
		Input.action_release("jump")
		await frames(40)
		check(combat.definition.hero_name == name and hero.is_on_floor() and absf(hero.position.y - 366) < 1,
			name + " alcança a plataforma inferior")
	quit(int(failed))
