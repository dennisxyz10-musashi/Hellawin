extends Node2D

# Este nó sobrevive às rodadas. Somente o anfitrião associa sessões às vagas.
@onready var room = get_parent()
var arena
var round_id := 0
var seats := []
var picks := []
var peers := {}
var confirmed := {}
var frames := {}
var idle := {}
var recall := {}
var last_packet := -1
var waiting := false
var time_left := 0.0
var result_time := 0.0
const CHUNK := 1050
var fragments := {}
var serial := 0
var latency_target := 1

func launch(id: int) -> void:
	var players: Dictionary = room.session.players
	seats = players.keys()
	picks = seats.map(func(key): return players[key].hero)
	_open(id,picks,0)
	refresh_peers()

func _open(id: int, heroes: Array, slot: int) -> void:
	round_id = id
	room.round_id = id
	room.duel = self
	room.root_box.hide()
	room.draft.hide()
	room.session.in_match = true
	var chosen: Array = room.draft.MAPS[room.session.drawn_map]
	arena = load(chosen[2]).instantiate()
	var rules = arena.rules
	arena.set_script(load("res://scripts/systems/network_world.gd"))
	arena.rules = rules
	arena.prepare(heroes,slot,multiplayer.is_server())
	add_child(arena)
	fragments.clear()
	last_packet = -1
	serial = 0
	result_time = 0
	if multiplayer.is_server():
		_pause()

func clear_round() -> void:
	if arena:
		arena.process_mode = Node.PROCESS_MODE_DISABLED
		arena.queue_free()
		arena = null
	waiting = false
	peers.clear()
	frames.clear()
	idle.clear()
	recall.clear()
	confirmed.clear()

func _pause() -> void:
	if not waiting:
		time_left = room.recovery_seconds
		waiting = true
		arena.paused_for_peer = true
		arena.process_mode = Node.PROCESS_MODE_DISABLED
		frames.clear()
		idle.clear()
		recall.clear()

func refresh_peers() -> void:
	if not arena or arena.finished:
		return
	for i in range(1,seats.size()):
		var player: Dictionary = room.session.players[seats[i]]
		if not player.connected:
			_pause()
			confirmed.erase(i)
			peers.erase(peers.find_key(i))
		elif not peers.has(player.peer_id):
			peers[player.peer_id] = i
			latency_target = player.peer_id
			_enter.rpc_id(player.peer_id,round_id,picks,i,arena.snapshot(i))

@rpc("authority","reliable")
func _enter(id: int, heroes: Array, slot: int, packet: Dictionary) -> void:
	if room.duel or slot<=0 or slot>=heroes.size():
		return
	_open(id,heroes,slot)
	arena.apply_snapshot(packet)
	_loaded.rpc_id(1,id)

func _sender(id: int) -> int:
	if not arena or not multiplayer.is_server() or id!=round_id or arena.finished:
		return -1
	return peers.get(multiplayer.get_remote_sender_id(),-1)

@rpc("any_peer","reliable")
func _loaded(id: int) -> void:
	var slot := _sender(id)
	if slot<1 or not waiting:
		return
	confirmed[slot] = true
	if confirmed.size()==seats.size()-1 and room.session.all_ready():
		waiting = false
		arena.process_mode = Node.PROCESS_MODE_INHERIT
		arena.paused_for_peer = false
		arena.get_node("Display/Result").text = ""
		_send_world(false)

func _connected(id: int) -> bool:
	if not multiplayer.get_peers().has(id):
		return false
	var peer: ENetPacketPeer = multiplayer.multiplayer_peer.get_peer(id)
	return peer != null and peer.get_state()==ENetPacketPeer.STATE_CONNECTED

func ping_ms() -> int:
	if not _connected(latency_target):
		return -1
	var peer = multiplayer.multiplayer_peer.get_peer(latency_target)
	return int(peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))

func _input_frame() -> InputFrame:
	var p = arena.hero
	var f: InputFrame = p.get_node("LocalInput").capture()
	if arena.get_node("Display/BuildMenu").visible or arena.respawn>0:
		var empty := InputFrame.new()
		empty.tick = f.tick
		return empty
	var fire: InputFrame = p.get_node("Combat/Input").capture(p.get_node("Combat"))
	f.aim = fire.aim
	f.attack = fire.attack
	f.skills = fire.skills
	return f

@rpc("any_peer","reliable")
func _command(id: int,tick: int,axis: float,jump: bool,held: bool,down: bool,aim: Vector2,fire: bool,slots: int,home: bool) -> void:
	var i := _sender(id)
	if i<1 or waiting or not is_finite(axis) or not aim.is_finite():
		return
	var f: InputFrame = frames.get_or_add(i,InputFrame.new())
	if tick<=f.tick:
		return
	idle[i] = 0.0
	f.tick = tick
	f.move_x = clampf(axis,-1,1)
	f.jump = f.jump or jump
	f.jump_held = held
	f.down = f.down or down
	f.aim = aim.normalized()
	f.attack = fire
	f.skills |= slots & 7
	recall[i] = home

func order(action: int,index: int,tier: int) -> void:
	if multiplayer.is_server():
		arena.trade(0,action,index,tier)
	else:
		if not _connected(1):
			return
		_trade.rpc_id(1,round_id,action,index,tier)

@rpc("any_peer","reliable")
func _trade(id: int,action: int,index: int,tier: int) -> void:
	var slot := _sender(id)
	if slot>0 and not waiting:
		arena.trade(slot,action,index,tier)

func _send_world(final: bool) -> void:
	serial += 1
	for peer in peers:
		if not _connected(peer):
			continue
		var packet: Dictionary = arena.snapshot(peers[peer])
		var raw := var_to_bytes(packet)
		var body := raw.compress(FileAccess.COMPRESSION_FASTLZ)
		if final:
			_result.rpc_id(peer,round_id,serial,raw.size(),body)
		elif body.size()<=CHUNK:
			_view.rpc_id(peer,round_id,serial,raw.size(),body)
		else:
			for offset in range(0,body.size(),CHUNK):
				_part.rpc_id(peer,round_id,serial,raw.size(),body.size(),offset,body.slice(offset,offset+CHUNK))

# Quadros incompletos nunca são exibidos. O próximo estado completo os substitui.
@rpc("authority","unreliable")
func _part(id: int,number: int,size: int,total: int,offset: int,data: PackedByteArray) -> void:
	if not arena or round_id!=id or number<=last_packet or total<=0 or total>2097152:
		return
	if offset<0 or offset>=total or offset%CHUNK!=0 or data.size()!=mini(CHUNK,total-offset):
		return
	for n in fragments.keys():
		if n<number-2:
			fragments.erase(n)
		elif n>number+2:
			return
	var pieces: Dictionary = fragments.get_or_add(number,{})
	pieces[offset] = data
	if pieces.size()!=ceili(float(total)/CHUNK):
		return
	var body := PackedByteArray()
	for start in range(0,total,CHUNK):
		body.append_array(pieces[start])
	fragments.erase(number)
	_view(id,number,size,body)

@rpc("authority","unreliable_ordered")
func _view(id: int,number: int,size: int,packed: PackedByteArray) -> void:
	if not arena or round_id!=id or number<=last_packet or size<=0 or size>2097152:
		return
	var state = bytes_to_var(packed.decompress(size,FileAccess.COMPRESSION_FASTLZ))
	if state is Dictionary:
		last_packet = number
		for n in fragments.keys():
			if n<=number:
				fragments.erase(n)
		arena.paused_for_peer = false
		arena.apply_snapshot(state)

@rpc("authority","reliable")
func _result(id: int,number: int,size: int,packed: PackedByteArray) -> void:
	_view(id,number,size,packed)

@rpc("authority","reliable")
func _hold(id: int,seconds: int) -> void:
	if arena and round_id==id and not arena.finished:
		arena.paused_for_peer = true
		arena.get_node("Display/Result").text = "Aguardando reconexão • %d s" % seconds

func _physics_process(delta: float) -> void:
	if not arena:
		return
	if waiting:
		var last := ceili(time_left)
		time_left -= delta
		if time_left<=0:
			room._return_room()
			return
		arena.get_node("Display/Result").text = "Aguardando jogadores • %d s" % ceili(time_left)
		if ceili(time_left)!=last:
			for peer in peers:
				if _connected(peer):
					_hold.rpc_id(peer,round_id,ceili(time_left))
		return
	if arena.finished:
		if multiplayer.is_server():
			if result_time==0:
				_send_world(true)
				for p in arena.fighters:
					p.process_mode = Node.PROCESS_MODE_DISABLED
			result_time += delta
			if result_time>=8:
				room._return_room()
		return
	if arena.paused_for_peer:
		return
	var local := _input_frame()
	var home := Input.is_action_pressed("build_menu")
	if not multiplayer.is_server():
		if not _connected(1):
			return
		_command.rpc_id(1,round_id,local.tick,local.move_x,local.jump,local.jump_held,local.down,local.aim,local.attack,local.skills,home)
		return
	frames[0] = local
	recall[0] = home
	for i in seats.size():
		var f: InputFrame = frames.get_or_add(i,InputFrame.new())
		if i>0:
			idle[i] = idle.get(i,0.0)+delta
			if idle[i]>0.35:
				# Evita caminhar, atacar ou voltar à base com comandos antigos.
				f.move_x = 0
				f.attack = false
				f.jump_held = false
				recall[i] = false
		arena.step_player(i,f,recall.get(i,false),delta)
		f.jump = false
		f.down = false
		f.skills = 0
	if Engine.get_physics_frames()%3==0:
		_send_world(false)
