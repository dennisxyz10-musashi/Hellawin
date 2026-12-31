extends "res://scripts/bots_select.gd"

@onready var room = get_parent()

func _ready() -> void:
	online = true
	super._ready()

func _choose(index: int) -> void:
	if launching or room.is_ready or room.session.is_hero_taken(index,room.local_token):
		return
	if multiplayer.is_server():
		room.session.reserve_hero(room.local_token,index)
		room.session.broadcast_lobby()
	else:
		room.session.request_hero.rpc_id(1,index)

func _back() -> void:
	if not launching:
		hide()
		room.root_box.show()
		room.hero_btn.grab_focus()

func _start_match() -> void:
	if launching:
		return
	if not room.start.disabled:
		room._start()
	else:
		room._on_toggle_ready()

func sync() -> void:
	launching = false
	_select(room.hero_idx)
	launching = room.session.drawn_map>=0
	for i in hero_buttons.size():
		var taken: bool = room.session.is_hero_taken(i,room.local_token)
		hero_buttons[i].disabled = taken or launching or (room.is_ready and i!=selected)
		hero_buttons[i].modulate = Color("c5bbda") if taken else Color.WHITE
		hero_buttons[i].tooltip_text = "Reservado" if taken else roster[i].hero_name
	confirm_btn.disabled = launching
	confirm_btn.text = "Cancelar confirmação" if room.is_ready else "Confirmar herói"
	if not room.start.disabled:
		confirm_btn.text = "Sortear mapa e jogar"
	var count: int = room.session.players.size()
	map_status.text = "%d/6 na sala   •   %s" % [count,"Aguardando o anfitrião" if room.session.all_ready() and (count==6 or (not room.session.full_team and count in [2,4])) else "O mapa será sorteado após as confirmações"]
	if room.session.full_team and count<6:
		map_status.text = "%d/6 na sala   •   Aguardando seis jogadores" % count
	if launching:
		map_status.text = "MAPA SORTEADO     /     "+MAPS[room.session.drawn_map][0].to_upper()
		confirm_btn.text = "Preparando partida…"

func _refresh_teams() -> void:
	var lines := PackedStringArray()
	for team in 2:
		lines.append("AZUL" if team==0 else "\nVERMELHO")
		var n := 0
		for token in room.session.players:
			var player: Dictionary = room.session.players[token]
			if player.team!=team:
				continue
			n += 1
			var name_tag: String = roster[player.hero].hero_name
			if token==room.local_token:
				name_tag += " (você)"
			lines.append("%s  %s" % ["✓" if player.ready else "·",name_tag])
		for i in range(n,3):
			lines.append("·  Vaga livre")
	teams_label.text = "\n".join(lines)
