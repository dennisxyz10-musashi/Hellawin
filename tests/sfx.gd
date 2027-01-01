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

	var sounds := {}
	for kit in HeroDefinition.Kit.values():
		var cue := sfx.cast_sound(kit)
		sounds[cue] = true
		check(sfx.PRESETS.has(cue),"som cadastrado para kit %d"%kit)
	check(sounds.size()==5,"cinco famílias sonoras de magia")
	for id in sfx.PRESETS:
		var clip := sfx._get_stream(id) as AudioStreamWAV
		var bytes := clip.data
		var peak := 0
		for offset in range(0,bytes.size(),2):
			peak = maxi(peak,absi(bytes.decode_s16(offset)))
		check(peak>100 and peak<32767 and sfx._get_stream(id)==clip,"amplitude e cache de "+id)
	var notices := FileAccess.get_file_as_string("res://assets/shared/CREDITS.txt")
	check(notices.contains("SIL OPEN FONT LICENSE") and notices.contains("Lucide"),"licenças disponíveis no jogo")
	quit(1 if failed else 0)
