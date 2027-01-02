extends Control

const HEROES := ["Lycan", "Vesper", "Frank", "Saci", "Phantom", "Ankh", "Banshee", "Cerberus", "Jack", "Taurus", "Boitatá", "Medusa", "Yeti"]

var session := NetSession.new()
var local_token := ""
var ticket := Crypto.new().generate_random_bytes(32).hex_encode()
var bind_address := "*"
var address_input: LineEdit
var port_input: LineEdit
var status_label: Label
var roster_label: Label
var hero_btn: Button
var ready_btn: Button
var hero_idx := 0
var is_ready := false
var root_box := VBoxContainer.new()
var start := Button.new()
var duel
var map_link := preload("res://scripts/systems/map_session.gd").new()
var mode := OptionButton.new()
var draft := preload("res://scripts/online_select.gd").new()
var draw_time := 0.0
var choosing := false
# O endereço de rede continua válido enquanto houver uma sala, mesmo sem arena.
var match_link := preload("res://scripts/systems/private_duel.gd").new()
var round_id := 0
@export_range(5,120,1,"suffix:s") var recovery_seconds := 30
var retry_left := 0.0
var retry_delay := 0.0
var retry_attempt := false
var last_host := ""
var last_port := 0

func _ready() -> void:
	session.name = "Session"
	add_child(session)
	match_link.name = "Match"
	add_child(match_link)
	map_link.name = "Graveyard"
	add_child(map_link)
	match_link.completed.connect(_return_room)
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_lost)
	multiplayer.server_disconnected.connect(_lost)
	session.lobby_updated.connect(_refresh)
	var preview := preload("res://scripts/room_preview.gd").new()
	preview.name = "Teams"
	preview.position = Vector2(643,62)
	add_child(preview)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_box.visibility_changed.connect(func(): preview.visible = root_box.visible)
	root_box.position = Vector2(60, 46)
	root_box.custom_minimum_size = Vector2(460, 480)
	root_box.add_theme_constant_override("separation", 8)
	add_child(root_box)

	var title := Label.new()
	title.text = "HELLAWIN   /   SALA PRIVADA"
	title.add_theme_font_size_override("font_size", 24)
	title.modulate = Color("ffab55")
	root_box.add_child(title)

	var net_row := HBoxContainer.new()
	net_row.add_theme_constant_override("separation", 8)
	address_input = LineEdit.new()
	address_input.text = "127.0.0.1"
	address_input.custom_minimum_size.x = 220
	net_row.add_child(address_input)
	port_input = LineEdit.new()
	port_input.text = str(NetSession.DEFAULT_PORT)
	port_input.custom_minimum_size.x = 90
	net_row.add_child(port_input)
	root_box.add_child(net_row)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 10)
	var host_btn := Button.new()
	host_btn.text = "Criar sala"
	host_btn.pressed.connect(_on_host)
	action_row.add_child(host_btn)
	var join_btn := Button.new()
	join_btn.text = "Entrar por IP"
	join_btn.pressed.connect(_on_join)
	action_row.add_child(join_btn)
	root_box.add_child(action_row)

	mode.add_item("Duelo • 1 contra 1")
	mode.add_item("Neon Graveyard • 1v1, 2v2 ou 3v3")
	mode.add_item("3v3 • Seis jogadores, sem bots")
	mode.select(2)
	mode.item_selected.connect(_mode_changed)
	root_box.add_child(mode)

	hero_btn = Button.new()
	hero_btn.text = "Herói: " + HEROES[hero_idx]
	hero_btn.pressed.connect(func():
		if session.map_mode and session.players.has(local_token):
			_show_draft()
		else:
			_on_cycle_hero())
	root_box.add_child(hero_btn)

	ready_btn = Button.new()
	ready_btn.text = "Confirmar prontidão"
	ready_btn.pressed.connect(_on_toggle_ready)
	root_box.add_child(ready_btn)
	start.text = "Iniciar duelo 1×1"
	start.disabled = true
	start.pressed.connect(_start)
	root_box.add_child(start)

	status_label = Label.new()
	status_label.text = "Desconectado. Crie uma sala ou informe o IP do anfitrião."
	status_label.modulate = Color("a4edff")
	root_box.add_child(status_label)

	roster_label = Label.new()
	roster_label.text = "Jogadores na sala: 0"
	root_box.add_child(roster_label)
	roster_label.hide()

	var back_btn := Button.new()
	back_btn.text = "Voltar ao menu"
	back_btn.pressed.connect(_on_back)
	root_box.add_child(back_btn)

	draft.hide()
	add_child(draft)
	draft.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/interface_style.gd").accent(host_btn)
	host_btn.grab_focus()
	_refresh()

func _show_draft() -> void:
	root_box.hide()
	draft.show()
	draft.sync()
	draft.hero_buttons[hero_idx].grab_focus()

func _port() -> int:
	return clampi(int(port_input.text), 1024, 65535)

func _mode_changed(index: int) -> void:
	$Teams.queue_redraw()
	if duel or not session.peer or not multiplayer.is_server():
		return
	session.map_mode = index!=0
	session.full_team = index==2
	for p in session.players.values():
		p.ready = false
	session.broadcast_lobby()

func _on_host() -> void:
	retry_left = 0
	var err := session.host(_port(),bind_address)
	if err != OK:
		status_label.text = "Falha ao abrir porta %d (erro %d)." % [_port(), err]
		return
	session.map_mode = mode.selected!=0
	session.full_team = mode.selected==2
	local_token = "host_1"
	session.register_player(1, local_token, 0, hero_idx)
	is_ready = false
	status_label.text = "Sala aberta na porta %d. Aguardando jogadores..." % _port()
	session.broadcast_lobby()

func _on_join(automatic := false) -> void:
	if not automatic:
		retry_left = 0
		last_host = address_input.text.strip_edges()
		last_port = _port()
	retry_attempt = automatic
	var err := session.join(last_host, last_port)
	if err != OK:
		status_label.text = "Falha ao conectar em %s:%d (erro %d)." % [last_host, last_port, err]
		return
	local_token = ""
	status_label.text = "Conectando a %s:%d..." % [last_host, last_port]
	_refresh()

func _connected() -> void:
	local_token = str(multiplayer.get_unique_id())
	session.request_join.rpc_id(1,ticket,hero_idx)
	status_label.text = "Conectado. Aguardando confirmação da sala."

func _lost() -> void:
	if duel and not (duel.arena.finished if duel==map_link else duel.arena.over):
		retry_left = recovery_seconds
	retry_delay = 1.0
	retry_attempt = false
	_clear_match()
	session.close()
	local_token = ""
	is_ready = false
	status_label.text = "Sem conexão. Use Entrar para tentar novamente."
	_refresh()

func _process(delta: float) -> void:
	if draw_time>0 and not duel:
		draw_time = maxf(0,draw_time-delta)
		if draw_time<=0 and session.drawn_map>=0 and session.all_ready() and multiplayer.is_server():
			round_id += 1
			map_link.launch(round_id)
	if retry_left > 0:
		retry_left = maxf(0,retry_left-delta)
		retry_delay -= delta
		if retry_left <= 0:
			if retry_attempt:
				session.close()
			status_label.text = "Reconexão esgotada. Use Entrar para tentar novamente."
		elif retry_delay <= 0:
			retry_delay = 4.0
			_on_join(true)
		else:
			status_label.text = "Conexão interrompida. Reconectando… %d s" % ceili(retry_left)
	if duel==match_link and duel.waiting and multiplayer.is_server():
		duel.time_left -= delta
		duel.arena.get_node("Canvas/Help").text = "Duelo pausado • Aguardando reconexão por %d s • Esc para voltar" % maxi(0,ceili(duel.time_left))
		if duel.time_left <= 0:
			_return_room()
			status_label.text = "Prazo de reconexão encerrado."

func _on_cycle_hero() -> void:
	for step in range(1, HEROES.size() + 1):
		var candidate := (hero_idx + step) % HEROES.size()
		if not session.is_hero_taken(candidate, local_token):
			hero_idx = candidate
			if session.players.has(local_token):
				if multiplayer.is_server():
					session.reserve_hero(local_token,hero_idx)
					session.broadcast_lobby()
				else:
					session.request_hero.rpc_id(1,hero_idx)
					return
			break
	_refresh()

func _on_toggle_ready() -> void:
	if not session.players.has(local_token):
		status_label.text = "Crie ou entre em uma sala primeiro."
		return
	if multiplayer.is_server():
		session.set_ready(local_token,not is_ready)
		session.broadcast_lobby()
	else:
		session.request_lobby_ready.rpc_id(1,not is_ready)

func _start() -> void:
	if start.disabled or duel or not multiplayer.is_server():
		return
	if session.map_mode:
		session.drawn_map = randi_range(0,draft.MAPS.size()-1)
		draw_time = 1.5
		session.broadcast_lobby()
		return
	for p in session.players.values():
		if p.peer_id!=1:
			round_id += 1
			_begin([hero_idx,p.hero],p.peer_id,round_id)
			_begin.rpc_id(p.peer_id,[hero_idx,p.hero],p.peer_id,round_id)
			break

@rpc("authority","call_remote","reliable")
func _begin(picks: Array,guest: int,match_id: int) -> void:
	if duel:
		return
	root_box.hide()
	session.in_match = true
	round_id = match_id
	duel = match_link
	duel.launch(picks,guest,round_id)

@rpc("authority","call_remote","reliable")
func _restore(picks: Array,guest: int,match_id: int,blue: Array,red: Array,status: String,shots: Array) -> void:
	if duel or guest != multiplayer.get_unique_id():
		return
	_begin(picks,guest,match_id)
	duel._apply_display(match_id,blue,red,status,shots)

func _recover_guest() -> void:
	if duel.arena.over:
		_return_room()
		return
	if not session.all_ready():
		duel.suspend_round(recovery_seconds)
		return
	if not duel.waiting or duel.remote_id != 0:
		return
	for player in session.players.values():
		if player.peer_id == 1:
			continue
		duel.remote_id = player.peer_id
		var arena = duel.arena
		_restore.rpc_id(player.peer_id,[hero_idx,player.hero],player.peer_id,round_id,
			duel._state(arena.blue),duel._state(arena.red),
			arena.get_node("Canvas/Status").text,duel._shots())
		break

func leave_round() -> void:
	if not duel:
		return
	if multiplayer.is_server():
		_return_room()
	else:
		_request_return.rpc_id(1,round_id)

@rpc("any_peer","reliable")
func _request_return(match_id: int) -> void:
	if multiplayer.is_server() and duel and match_id == round_id and session.peer_to_token.has(multiplayer.get_remote_sender_id()):
		_return_room()

func _return_room() -> void:
	if not duel or not multiplayer.is_server():
		return
	# Se a espera acabou ou o anfitrião cancelou, a vaga volta a ficar livre.
	for token in session.players.keys():
		if not session.players[token].connected:
			session.players.erase(token)
		else:
			session.players[token].ready = false
	var n := 0
	for p in session.players.values():
		p.team = n%2
		n += 1
	_clear_match.rpc()
	session.broadcast_lobby()

@rpc("authority","call_local","reliable")
func _clear_match() -> void:
	if duel:
		duel.clear_round()
		duel = null
	session.in_match = false
	session.drawn_map = -1
	draw_time = 0
	draft.hide()
	choosing = false
	root_box.show()
	hero_btn.grab_focus()

func _exit_tree() -> void:
	if multiplayer and multiplayer.has_multiplayer_peer():
		multiplayer.multiplayer_peer = null

func _on_back() -> void:
	session.close()
	get_tree().change_scene_to_file("res://scenes/ui/home.tscn")

func _refresh() -> void:
	if duel==map_link and multiplayer.is_server():
		map_link.refresh_peers()
		return
	if duel and multiplayer.is_server() and (duel.waiting or not session.all_ready()):
		_recover_guest()
		return
	if duel:
		return
	var count := session.players.size()
	mode.disabled = session.peer!=null and not multiplayer.is_server()
	if session.peer:
		mode.select(2 if session.full_team else int(session.map_mode))
	var balanced := count in [2,4,6] if session.map_mode else count==2
	if session.full_team:
		balanced = count==6
	if session.drawn_map<0:
		draw_time = 0
	start.disabled = session.drawn_map>=0 or not (session.peer and multiplayer.is_server() and balanced and session.all_ready())
	start.text = "Sortear mapa e jogar" if session.map_mode else "Iniciar duelo 1×1"
	if session.players.has(local_token):
		retry_left = 0
		retry_attempt = false
		hero_idx = session.players[local_token].hero
		is_ready = session.players[local_token].ready
		status_label.text = "Escolha o herói e confirme."
		if not balanced:
			status_label.text = "Mapa para 2, 4 ou 6 jogadores." if session.map_mode else "Duelo para 2 jogadores."
		elif session.all_ready():
			status_label.text = "Todos prontos • o anfitrião pode iniciar."
	var can_choose := session.map_mode and session.players.has(local_token)
	if can_choose:
		if not choosing or session.drawn_map>=0:
			_show_draft()
		else:
			draft.sync()
		if session.full_team and count<6:
			status_label.text = "Aguardando seis jogadores • %d/6" % count
	else:
		draft.hide()
		root_box.show()
	choosing = can_choose
	hero_btn.text = ("Escolher herói • " if can_choose else "Herói: ") + HEROES[hero_idx]
	ready_btn.visible = not can_choose
	ready_btn.text = "Cancelar prontidão" if is_ready else "Confirmar prontidão"
	var lines := PackedStringArray(["Jogadores na sala: %d" % session.players.size()])
	for token in session.players:
		var p: Dictionary = session.players[token]
		var team_name := "Azul" if p.team == 0 else "Vermelho"
		var h_name: String = HEROES[p.hero] if p.hero >= 0 and p.hero < HEROES.size() else "—"
		var state := "PRONTO" if p.ready else "escolhendo"
		if not p.connected:
			state = "desconectado"
		lines.append("• %s  (%s)  —  %s  [%s]" % ["Você" if token==local_token else "J%d"%lines.size(), team_name, h_name, state])
	roster_label.text = "\n".join(lines)
	$Teams.queue_redraw()
