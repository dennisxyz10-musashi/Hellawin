extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var sfx = preload("res://scripts/sfx.gd").new()
	root.add_child(sfx)
	await physics_frame

	check(sfx.players.size() == sfx.POOL_SIZE, "pool de AudioStreamPlayer criado")
	for key in ["attack", "skill", "hit", "coin", "buy", "tower", "blood_moon"]:
		check(sfx.play(key), "evento suportado: " + key)
	check(not sfx.play("evento_inexistente"), "rejeita evento desconhecido")
	var wav := sfx._build_tone(440.0, 220.0, 0.05)
	check(wav is AudioStreamWAV and wav.data.size() > 0, "sintese procedural WAV valida")

	quit(1 if failed else 0)
