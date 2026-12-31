extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await physics_frame

	check(not world.blood_moon_active and not world.blood_moon_warning, "inicia inativo")
	check(is_equal_approx(world.magic_bonus(), 0.0), "bonus magico zero fora da Blood Moon")

	world.blood_moon_timer = world.rules.blood_moon_warning - 0.1
	world._step_blood_moon(0.05)
	check(world.blood_moon_warning and not world.blood_moon_active, "aviso antes da Blood Moon")

	world._step_blood_moon(world.rules.blood_moon_warning)
	check(world.blood_moon_active and not world.blood_moon_warning, "Blood Moon ativa")
	check(is_equal_approx(world.magic_bonus(), world.rules.blood_moon_bonus), "bonus magico de +30% ativo")

	world._step_blood_moon(world.rules.blood_moon_duration + 0.1)
	check(not world.blood_moon_active and is_equal_approx(world.magic_bonus(), 0.0), "Blood Moon expira")

	world.rules.blood_moon_interval = 0.0
	world._step_blood_moon(1.0)
	check(not world.blood_moon_active and not world.blood_moon_warning, "desativavel com intervalo 0")

	quit(1 if failed else 0)
