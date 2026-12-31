class_name NetSession
extends Node

signal lobby_updated

const DEFAULT_PORT := 7777
const HERO_COUNT = HeroDefinition.Kit.JACK + 1
const MAX_PLAYERS := 6

var map_mode := false
var full_team := false
var drawn_map := -1
var in_match := false
var peer: ENetMultiplayerPeer
var players := {} # token -> { "peer_id": int, "team": int, "hero": int, "connected": bool }
var peer_to_token := {} # peer_id -> token

func _ready() -> void:
	multiplayer.peer_disconnected.connect(_left)

func _left(id: int) -> void:
	var token: String = peer_to_token.get(id,"")
	if peer and multiplayer.is_server() and not mark_disconnected(id).is_empty():
		if map_mode and not in_match:
			drawn_map = -1
			players.erase(token)
			var i := 0
			for p in players.values():
				p.team = i%2
				p.ready = false
				i += 1
		broadcast_lobby()

func host(port := DEFAULT_PORT, address := "*") -> Error:
	close()
	peer = ENetMultiplayerPeer.new()
	peer.set_bind_ip(address)
	var err := peer.create_server(port, MAX_PLAYERS-1)
	if err == OK and multiplayer:
		multiplayer.multiplayer_peer = peer
	return err

func join(address: String, port := DEFAULT_PORT) -> Error:
	close()
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err == OK and multiplayer:
		multiplayer.multiplayer_peer = peer
	return err

func close() -> void:
	in_match = false
	if peer:
		peer.close()
		peer = null
	if multiplayer and multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer = null
	map_mode = false
	full_team = false
	drawn_map = -1
	players.clear()
	peer_to_token.clear()

@rpc("any_peer", "reliable")
func request_join(token: String, hero: int) -> void:
	if not multiplayer.is_server() or token.length()!=64:
		return
	var sender := multiplayer.get_remote_sender_id()
	if peer_to_token.has(sender):
		return
	# Durante o duelo só o titular da vaga desconectada pode entrar.
	if (in_match or drawn_map>=0) and not players.has(token):
		return
	if players.has(token):
		if players[token].connected:
			return
		reconnect(sender,token)
		if in_match:
			players[token].ready = true
	else:
		if hero<0 or hero>=HERO_COUNT or is_hero_taken(hero):
			for i in HERO_COUNT:
				if not is_hero_taken(i):
					hero = i
					break
		register_player(sender,token,players.size()%2,hero)
	broadcast_lobby()

@rpc("any_peer", "reliable")
func request_hero(hero: int) -> void:
	if drawn_map<0 and not in_match and multiplayer.is_server() and reserve_hero(peer_to_token.get(multiplayer.get_remote_sender_id(),""),hero):
		broadcast_lobby()

@rpc("any_peer", "reliable")
func request_lobby_ready(state: bool) -> void:
	if drawn_map<0 and not in_match and multiplayer.is_server() and set_ready(peer_to_token.get(multiplayer.get_remote_sender_id(),""),state):
		broadcast_lobby()

func broadcast_lobby() -> void:
	if peer and multiplayer.is_server():
		var roster := {}
		for player in players.values():
			if player.connected:
				roster[str(player.peer_id)] = player.duplicate()
		for id in peer_to_token:
			if id != 1:
				sync_lobby.rpc_id(id,roster,map_mode,full_team,drawn_map)
	lobby_updated.emit()

@rpc("authority", "call_remote", "reliable")
func sync_lobby(snapshot: Dictionary, on_map := false, strict := false, chosen := -1) -> void:
	map_mode = on_map
	full_team = strict
	drawn_map = chosen
	players = snapshot.duplicate(true)
	lobby_updated.emit()

func register_player(peer_id: int, token: String, team: int, hero := -1) -> bool:
	if hero>=HERO_COUNT or hero < -1 or token.is_empty() or players.has(token) or players.size() >= MAX_PLAYERS:
		return false
	if hero >= 0 and is_hero_taken(hero):
		return false
	players[token] = {
		"peer_id": peer_id,
		"team": clampi(team, 0, 1),
		"hero": hero,
		"ready": false,
		"connected": true,
	}
	peer_to_token[peer_id] = token
	return true

func is_hero_taken(hero: int, ignore_token := "") -> bool:
	if hero < 0:
		return false
	for token in players:
		if token != ignore_token and players[token].hero == hero:
			return true
	return false

func reserve_hero(token: String, hero: int) -> bool:
	if not players.has(token) or hero >= HERO_COUNT or hero < 0 or is_hero_taken(hero, token):
		return false
	players[token].hero = hero
	players[token].ready = false
	return true

func set_ready(token: String, state: bool) -> bool:
	if not players.has(token) or players[token].hero < 0:
		return false
	players[token].ready = state
	return true

func all_ready(min_players := 2) -> bool:
	if players.size() < min_players:
		return false
	for token in players:
		var p: Dictionary = players[token]
		if not p.connected or not p.ready or p.hero < 0:
			return false
	return true

func mark_disconnected(peer_id: int) -> String:
	if not peer_to_token.has(peer_id):
		return ""
	var token: String = peer_to_token[peer_id]
	peer_to_token.erase(peer_id)
	if players.has(token):
		players[token].connected = false
		players[token].ready = false
		players[token].peer_id = -1
	return token

func reconnect(new_peer_id: int, token: String) -> Dictionary:
	if not players.has(token):
		return {}
	var old_peer: int = players[token].peer_id
	if old_peer >= 0:
		peer_to_token.erase(old_peer)
	players[token].peer_id = new_peer_id
	players[token].connected = true
	peer_to_token[new_peer_id] = token
	return players[token].duplicate()

static func fog_index(point: Vector2, fog_zones: Array) -> int:
	for i in fog_zones.size():
		if fog_zones[i].has_point(point):
			return i
	return -1

static func can_team_see(viewer_team: int, viewer_positions: Array, target_team: int, target_pos: Vector2, fog_zones: Array) -> bool:
	if viewer_team == target_team:
		return true
	var zone := fog_index(target_pos, fog_zones)
	if zone == -1:
		return true
	for pos in viewer_positions:
		if fog_index(pos, fog_zones) == zone:
			return true
	return false

static func build_snapshot(viewer_team: int, viewer_positions: Array, entities: Array, fog_zones: Array) -> Array:
	var visible := []
	for entity in entities:
		if can_team_see(viewer_team, viewer_positions, entity.team, entity.pos, fog_zones):
			visible.append(entity.duplicate())
	return visible
