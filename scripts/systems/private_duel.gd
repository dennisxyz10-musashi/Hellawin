extends Node2D

var effects := preload("res://scripts/systems/duel_effects.gd").new()

# Apenas o anfitrião simula combate. O segundo jogador envia comandos.
var arena
var remote_id := 0
var command := InputFrame.new()
var idle := 0
var finish_delay := 0.0
var sent_result := false
signal completed

var round_id := 0
var waiting := false
var time_left := 0.0
var help_before_pause := ""

func suspend_round(seconds: float) -> void:
	if not waiting:
		help_before_pause = arena.get_node("Canvas/Help").text
		time_left = seconds
		waiting = true
		arena.process_mode = Node.PROCESS_MODE_DISABLED
	remote_id = 0
	command = InputFrame.new()
	idle = 0

func clear_round() -> void:
	waiting = false
	remote_id = 0
	if arena:
		arena.process_mode = Node.PROCESS_MODE_DISABLED
		arena.queue_free()
		arena = null
	effects.copies.clear()

func launch(picks: Array, guest: int, match_id: int) -> void:
	round_id = match_id
	command = InputFrame.new()
	idle = 0
	finish_delay = 0.0
	sent_result = false
	remote_id = guest
	arena = preload("res://scenes/maps/duel.tscn").instantiate()
	add_child(arena)
	z_index = 1
	arena.z_index = -1
	arena.choosing = false
	effects.setup(arena.blue.get_node("Combat").roster)
	var host := multiplayer.is_server()
	for i in 2:
		var actor = [arena.blue,arena.red][i]
		actor.get_node("Combat")._select(picks[i])
		actor.active = host
		actor.get_node("Nameplate").tag = "J%d " % (i+1)
		var move = actor.get_node("LocalInput")
		var fire = actor.get_node("Combat/Input")
		move.prefix = ""
		fire.prefix = ""
		move.set_physics_process(host and i==0)
		fire.set_physics_process(host and i==0)
		if not host:
			actor.collision_layer = 0
			actor.collision_mask = 0
			actor.remove_from_group("training_targets")
			actor.remove_from_group("duelists")
			actor.get_node("Combat/Skills").remove_from_group("hero_skills")
			actor.get_node("Combat/Skills").set_physics_process(false)
			actor.get_node("Combat").set_physics_process(false)
	arena.set_physics_process(host)
	arena.get_node("Canvas/Help").text = ("J1 • Azul" if host else "J2 • Vermelho") + "    /    Duelo privado    •    Esc para voltar à sala"

func _connected_peer() -> ENetPacketPeer:
	if not arena or not multiplayer.has_multiplayer_peer():
		return null
	var transport := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	var other := remote_id if multiplayer.is_server() else 1
	if not transport or not multiplayer.get_peers().has(other):
		return null
	var peer := transport.get_peer(other)
	if not peer or peer.get_state() != ENetPacketPeer.STATE_CONNECTED:
		return null
	return peer

func ping_ms() -> int:
	var peer := _connected_peer()
	return int(peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME)) if peer else -1

func _physics_process(delta: float) -> void:
	if not arena or remote_id==0 or waiting or not _connected_peer():
		return
	var actor = arena.red
	if arena.over:
		if multiplayer.is_server():
			arena.set_physics_process(false)
			if not sent_result:
				sent_result = true
				result.rpc_id(remote_id,round_id,_state(arena.blue),_state(actor),arena.get_node("Canvas/Status").text)
				arena.get_node("Canvas/Help").text = "Voltando à sala…"
			finish_delay += delta
			if finish_delay>4:
				completed.emit()
		return
	if not multiplayer.is_server():
		var frame: InputFrame = actor.get_node("LocalInput").capture()
		var aim: InputFrame = actor.get_node("Combat/Input").capture(actor.get_node("Combat"))
		send_controls.rpc_id(1,round_id,frame.tick,frame.move_x,frame.jump,frame.jump_held,frame.down,aim.aim,aim.attack,aim.skills)
		return
	if command.tick==0:
		return
	idle += 1
	if idle>20:
		command.move_x = 0
		command.attack = false
		command.jump_held = false
	command.apply_movement(actor,delta)
	if actor.can_act():
		command.apply_combat(actor.get_node("Combat"))
	command.skills = 0
	command.jump = false
	command.down = false
	if Engine.get_physics_frames()%2==0:
		display.rpc_id(remote_id,round_id,_state(arena.blue),_state(actor),arena.get_node("Canvas/Status").text,_shots())

@rpc("any_peer","reliable")
func send_controls(match_id: int, tick: int, axis: float, jump: bool, held: bool, down: bool, aim: Vector2, attack: bool, skills: int) -> void:
	if not arena or arena.over or match_id != round_id:
		return
	if not multiplayer.is_server() or multiplayer.get_remote_sender_id()!=remote_id or tick<=command.tick:
		return
	if not aim.is_finite() or not is_finite(axis):
		return
	# O primeiro comando do convidado confirma que ele já recebeu o estado salvo.
	if waiting:
		waiting = false
		arena.get_node("Canvas/Help").text = help_before_pause
		arena.process_mode = Node.PROCESS_MODE_INHERIT
	idle = 0
	command.tick = tick
	command.move_x = clampf(axis,-1,1)
	command.jump = command.jump or jump
	command.down = command.down or down
	command.jump_held = held
	command.aim = aim.normalized() if not aim.is_zero_approx() else Vector2.LEFT
	command.attack = attack
	command.skills |= skills & 7

func _shots() -> Array:
	return effects.capture(arena)

func _state(actor) -> Array:
	var c = actor.get_node("Combat")
	var s = c.get_node("Skills")
	var visual = actor.get_node("Visual")
	var cooldowns := PackedFloat32Array()
	for slot in s.slots:
		cooldowns.append(s.cooldowns.get(slot,0.0))
	return [actor.position,actor.velocity,c.aim,c.remaining,s.hp,s.ultimate,s.buff,s.center,s.shield,actor.is_on_floor(),actor.get_node("Visual").cast_anim,s.extra.head,s.extra.resonance,s.extra.flash,s.extra.effect_slot,s.extra.facing,
		s.rift_time,s.rift_center,s.rushing,s.charge,s.rush_direction,cooldowns,
		visual.attack_anim,visual.phase,actor.stun,actor.snare,actor.ticks,s.silence,s.slow_time,s.effect_time,visual.scale.x]

@rpc("authority","unreliable_ordered")
func display(match_id: int,blue: Array,red: Array,status: String,shots: Array) -> void:
	if not arena or arena.over or match_id != round_id:
		return
	effects.sync(arena,shots)
	for i in 2:
		var actor = [arena.blue,arena.red][i]
		var data: Array = [blue,red][i]
		var c = actor.get_node("Combat")
		var s = c.get_node("Skills")
		actor.position = data[0]
		actor.velocity = data[1]
		c.aim = data[2]
		c.remaining = data[3]
		if data[4]<s.hp:
			actor.get_node("Visual").hit = 0.16
		s.hp = data[4]
		s.ultimate = data[5]
		s.buff = data[6]
		s.center = data[7]
		s.shield = data[8]
		actor.set_meta("on_floor",data[9])
		actor.get_node("Visual").cast_anim = data[10]
		s.extra.head = data[11]
		s.extra.resonance = data[12]
		s.extra.flash = data[13]
		s.extra.effect_slot = data[14]
		s.extra.facing = data[15]
		s.rift_time = data[16]
		s.rift_center = data[17]
		s.rushing = data[18]
		s.charge = data[19]
		s.rush_direction = data[20]
		for j in s.slots.size():
			s.cooldowns[s.slots[j]] = data[21][j]
		actor.get_node("Visual").attack_anim = data[22]
		actor.get_node("Visual").phase = data[23]
		actor.stun = data[24]
		actor.snare = data[25]
		actor.ticks = data[26]
		s.silence = data[27]
		s.slow_time = data[28]
		s.effect_time = data[29]
		actor.get_node("Visual").scale.x = data[30]
		c.queue_redraw()
		s.queue_redraw()
	arena.get_node("Canvas/Status").text = status

@rpc("authority","reliable")
func result(match_id: int,blue: Array,red: Array,status: String) -> void:
	if not arena or arena.over or match_id != round_id:
		return
	# O último quadro normal pode se perder. O placar leva também o estado final.
	display(match_id,blue,red,status,[])
	arena.over = true
	arena.get_node("Canvas/Status").text = status
	arena.get_node("Canvas/Help").text = "Voltando à sala…"
