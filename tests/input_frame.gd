extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var original := InputFrame.new()
	original.tick = 42
	original.move_x = 0.75
	original.jump = true
	original.down = false
	original.jump_held = true
	original.aim = Vector2(3.0, 4.0)
	original.attack = true
	original.cycle_hero = false
	original.set_skill(0, true)
	original.set_skill(2, true)
	original.training_hit = true

	var payload := original.to_dict()
	var restored := InputFrame.from_dict(payload)
	check(restored.tick == 42, "tick preservado")
	check(is_equal_approx(restored.move_x, 0.75), "move_x preservado")
	check(restored.jump and not restored.down and restored.jump_held, "flags de salto preservadas")
	check(restored.aim.is_equal_approx(Vector2(0.6, 0.8)), "mira normalizada")
	check(restored.attack and not restored.cycle_hero, "ataque e troca preservados")
	check(restored.has_skill(0) and not restored.has_skill(1) and restored.has_skill(2), "bitmask de habilidades")
	check(restored.training_hit, "training_hit preservado")

	var sanitized := InputFrame.from_dict({
		"t": -5,
		"x": 9.5,
		"a": Vector2.ZERO,
		"s": 255,
	})
	check(sanitized.tick == 0, "tick negativo sanitizado")
	check(is_equal_approx(sanitized.move_x, 1.0), "move_x limitado a 1.0")
	check(sanitized.aim.is_equal_approx(Vector2.RIGHT), "mira zero volta para direita")
	check(sanitized.skills == 7, "mascara limitada aos 3 slots")

	var empty := InputFrame.from_dict({})
	check(empty.tick == 0 and empty.move_x == 0.0 and empty.aim == Vector2.RIGHT, "dicionario vazio seguro")

	quit(1 if failed else 0)
