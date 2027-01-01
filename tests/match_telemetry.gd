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
	check(rec.siege_s==-1.0,"sem cerco antes da abertura")
	world.opened_at = 65.4
	check(is_equal_approx(MatchTelemetry.capture(world).siege_s,60.0),"mede tempo após abertura")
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
	var sample := []
	for seconds in [900, 1500.0, 899.9, 1500.1, 0, -1, INF, null, "900"]:
		sample.append({"finished":true,"mode":MatchTelemetry.BOT_MODE,"elapsed_s":seconds})
	sample.append({"finished":false,"mode":MatchTelemetry.BOT_MODE,"elapsed_s":600})
	sample.append({"finished":true,"mode":"Sala privada","elapsed_s":1000})
	sample.append({"finished":true,"mode":"Solo","elapsed_s":1200})
	var summary := MatchTelemetry.duration_summary(sample)
	check(summary.contains("20:00") and summary.ends_with("2/4"),"média do 3v3 e limites inclusivos sem misturar modos")
	check(MatchTelemetry.duration_summary([{},rec]).contains("Conclua"),"sem amostra válida não exibe média")

	check(rec.lineups.is_empty(),"Solo não inventa uma escalação")
	for invalid in [null,[],[[],[]],[[2],[13]],[[1.5],[1]],[["1"],[3]],[[1],[2,3]]]:
		check(not MatchTelemetry.valid_lineups(invalid),"ignora formação ausente ou inválida")
	world.queue_free()
	await process_frame
	root.get_node("Music").set_meta("bot_picks",[0,5,10,1,12,2])
	var match_world = load("res://scenes/maps/bot_graveyard.tscn").instantiate()
	root.add_child(match_world)
	current_scene = match_world
	await physics_frame
	var teams: Array = MatchTelemetry.capture(match_world).lineups
	check(teams==[[0,10,12],[5,1,2]],"agrupa por equipe em vez da ordem dos assentos")
	check(MatchTelemetry.valid_lineups(JSON.parse_string(JSON.stringify(teams))),"formação sobrevive à leitura do histórico")
	var row := {"mode":MatchTelemetry.BOT_MODE,"finished":true,"kit":0,"team":0,"winner":0,"elapsed_s":1000,"lineups":teams}
	var loss := row.merged({"winner":1,"elapsed_s":1400,"lineups":[[0,12,10],[6,8,7]]},true)
	var history := [row,loss,rec,{},row.merged({"mode":"Sala privada"},true),row.merged({"finished":false},true),row.merged({"lineups":[[0,10,12],[0,5,2]]},true)]
	var records := MatchTelemetry.bot_records(JSON.parse_string(JSON.stringify(history)))
	check(records.size()==2,"repetir exige partida local concluída e seis heróis distintos")
	var trio := MatchTelemetry.trio_summary(records,[12,10,0])
	check(trio.contains("1V  1D") and trio.contains("20:00"),"mesmo trio em posições diferentes")
	check(MatchTelemetry.trio_summary(records,[12,1,0]).contains("ainda"),"outro trio não herda partidas")
	quit(1 if failed else 0)
