extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	var session := NetSession.new()
	root.add_child(session)

	check(session.register_player(1, "tok_a", 0, 0), "registra J1 com Lycan")
	check(not session.register_player(2, "tok_b", 1, 0), "bloqueia heroi duplicado no registro")
	check(session.register_player(2, "tok_b", 1, 1), "registra J2 com Vesper")
	check(not session.reserve_hero("tok_b", 0), "bloqueia reserva de heroi ocupado")
	for index in [6,7,8]:
		check(session.reserve_hero("tok_b",index),"reserva do novo herói %d" % index)
	check(not session.reserve_hero("tok_b",NetSession.HERO_COUNT),"recusa índice inexistente")
	check(session.reserve_hero("tok_b", 2), "permite trocar para heroi livre")
	check(not session.all_ready(2), "nao inicia antes de todos confirmarem")
	check(session.set_ready("tok_a", true) and session.set_ready("tok_b", true), "confirma prontidao no lobby")
	check(session.all_ready(2), "todos prontos para iniciar partida privada")

	var dropped := session.mark_disconnected(2)
	check(dropped == "tok_b" and not session.players["tok_b"].connected, "marca desconexao preservando vaga")
	var restored := session.reconnect(9, "tok_b")
	check(restored.get("peer_id", -1) == 9 and restored.get("hero", -1) == 2 and restored.get("connected", false), "reconexao restaura vaga e heroi")

	var fog := [Rect2(1100, 595, 340, 129)]
	var entities := [
		{"id": "blue_1", "team": 0, "pos": Vector2(500, 650)},
		{"id": "red_hidden", "team": 1, "pos": Vector2(1250, 650)},
		{"id": "red_open", "team": 1, "pos": Vector2(1800, 650)},
	]
	var snap_outside := NetSession.build_snapshot(0, [Vector2(500, 650)], entities, fog)
	check(snap_outside.size() == 2, "cliente fora da nevoa nao recebe inimigo oculto")
	var leaked := false
	for item in snap_outside:
		if item.id == "red_hidden":
			leaked = true
	check(not leaked, "nenhum vazamento de coordenadas da nevoa (VIS-01)")

	var snap_inside := NetSession.build_snapshot(0, [Vector2(1180, 650)], entities, fog)
	check(snap_inside.size() == 3, "aliado dentro da mesma nevoa enxerga ocupante")

	session.close()
	quit(1 if failed else 0)
