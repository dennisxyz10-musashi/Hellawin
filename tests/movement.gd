extends SceneTree

var failed := false
var hero: CharacterBody2D

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label, " ", hero.position)
	failed = failed or not ok

func send(action: String, pad: bool, pressed: bool, key: Key = KEY_W) -> void:
	var event = InputMap.action_get_events(action)[int(pad)].duplicate()
	if not pad and action == "jump":
		event = InputEventKey.new()
		event.physical_keycode = key
	event.device = 0
	if event is InputEventKey:
		event.keycode = event.physical_keycode
	if event is InputEventJoypadMotion:
		if not pressed:
			event.axis_value = 0.0
	else:
		event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func run() -> void:
	var arena = load("res://scenes/maps/test_arena.tscn").instantiate()
	root.add_child(arena)
	hero = arena.get_node("Hero")
	await frames(10)
	check(hero.is_on_floor() and absf(hero.position.y - 506) < 1, "chão")
	var initial := hero.position
	hero.position.y -= 20
	hero.velocity.y = 320
	await frames(2)
	send("jump", false, true)
	await frames(1)
	send("jump", false, false)
	await frames(5)
	check(hero.velocity.y<0 and not hero.is_on_floor(),"salto solicitado antes de pousar")
	hero.position = initial
	hero.velocity = Vector2.ZERO
	await frames(4)
	send("jump", false, true, KEY_SPACE)
	check(Input.is_action_pressed("ultimate") and not Input.is_action_pressed("jump"), "Espaço reservado")
	send("jump", false, false, KEY_SPACE)
	for key in [KEY_W, KEY_UP, KEY_NONE]:
		var pad: bool = key == KEY_NONE
		print("Controle" if pad else OS.get_keycode_string(key))
		send("jump", pad, true, key)
		await frames(3)
		send("jump", pad, false, key)
		await frames(60)
		check(hero.is_on_floor() and absf(hero.position.y - 366) < 1, "subida")
		send("move_down", pad, true)
		await frames(3)
		send("move_down", pad, false)
		await frames(35)
		check(hero.is_on_floor() and absf(hero.position.y - 506) < 1, "descida")
		var start := hero.position.x
		send("move_right", pad, true)
		await frames(10)
		send("move_right", pad, false)
		await frames(12)
		check(hero.position.x > start + 30, "direita")
		send("move_left", pad, true)
		await frames(10)
		send("move_left", pad, false)
		await frames(12)
		check(absf(hero.position.x - start) < 6, "esquerda")

	hero.profile = hero.profile.duplicate()
	hero.profile.gravity *= 2.0
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	await frames(12)
	check(hero.position.y > 400 and hero.position.y < 430, "gravidade dobrada")
	await frames(30)
	hero.profile.gravity /= 2.0
	hero.position = Vector2(1360, 506)
	await frames(4)
	Input.action_press("jump")
	await frames(2)
	Input.action_release("jump")
	var hit_ceiling := false
	for i in 24:
		await physics_frame
		hit_ceiling = hit_ceiling or hero.is_on_ceiling()
	check(hit_ceiling, "teto sólido")
	await frames(40)
	var shuttle: AnimatableBody2D = arena.get_node("Shuttle")
	hero.position = shuttle.position + Vector2(0, -36)
	await frames(6)
	var offset_x := hero.position.x - shuttle.position.x
	var carried := true
	var drift := 0.0
	var min_x := hero.position.x
	var max_x := min_x
	for i in 250:
		await physics_frame
		min_x = minf(min_x, hero.position.x)
		max_x = maxf(max_x, hero.position.x)
		carried = carried and hero.is_on_floor()
		drift = maxf(drift, absf(hero.position.x - shuttle.position.x - offset_x))
	print("Variação relativa máxima (px): ", drift)
	# A leitura pode variar um passo de física em cada sentido do trajeto.
	var peak_speed: float = shuttle.travel.length() * PI / shuttle.period
	check(carried and max_x - min_x > 290 and drift <= 2 * peak_speed / Engine.physics_ticks_per_second,
		"transporte de ida e volta")
	quit(int(failed))
