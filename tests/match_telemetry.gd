extends SceneTree

const MatchTelemetry = preload("res://scripts/systems/match_telemetry.gd")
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

	world.elapsed = 125.4
	world.deaths = 2
	world.last_hits = 18
	world.jungle_kills = 3
	var rec := MatchTelemetry.capture(world)
	check(rec.hero == "Lycan", "captura nome do heroi")
	check(is_equal_approx(rec.elapsed_s, 125.4) and rec.deaths == 2, "captura tempo e mortes")
	check(rec.towers_blue == 4 and rec.towers_red == 4, "captura contagem de torres")

	var line := MatchTelemetry.format_summary(rec)
	check(line.contains("02:05") and line.contains("Lycan"), "resumo legivel formatado")

	var tmp_path := "user://test_telemetry_tmp.json"
	check(MatchTelemetry.save_record(rec, tmp_path), "salva historico JSON em user://")
	check(FileAccess.file_exists(tmp_path), "arquivo JSON criado")
	for i in 51:
		rec.elapsed_s = i
		MatchTelemetry.save_record(rec,tmp_path)
	var loaded := MatchTelemetry.history_from(tmp_path)
	check(loaded.size()==50 and loaded.front().elapsed_s==1 and loaded.back().elapsed_s==50,"mantém os 50 resultados mais recentes")
	check(loaded.back().mode=="Solo" and loaded.back().team==0 and loaded.back().kit==0,"modo, equipe e retrato")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))

	quit(1 if failed else 0)
