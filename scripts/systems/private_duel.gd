extends Node2D

var traces := []

# Apenas o anfitrião simula combate. O segundo jogador envia comandos.
var arena
var remote_id := 0
var command := InputFrame.new()
var idle := 0
var finish_delay := 0.0
var sent_result := false
signal completed

func launch(picks: Array, guest: int) -> void:
	remote_id = guest
	arena = preload("res://scenes/maps/duel.tscn").instantiate()
	add_child(arena)
	z_index = 1
	arena.z_index = -1
	arena.choosing = false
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
	arena.get_node("Canvas/Help").text = ("J1 • Azul" if host else "J2 • Vermelho") + "    /    Duelo privado    •    Esc para sair"

func _physics_process(delta: float) -> void:
	if not arena or remote_id==0:
		return
	var actor = arena.red
	if arena.over:
		if multiplayer.is_server():
			arena.set_physics_process(false)
			if not sent_result:
				sent_result = true
				result.rpc_id(remote_id,arena.get_node("Canvas/Status").text)
				arena.get_node("Canvas/Help").text = "Voltando à sala…"
			finish_delay += delta
			if finish_delay>4:
				completed.emit()
		return
	if not multiplayer.is_server():
		var frame: InputFrame = actor.get_node("LocalInput").capture()
		var aim: InputFrame = actor.get_node("Combat/Input").capture(actor.get_node("Combat"))
		send_controls.rpc_id(1,frame.tick,frame.move_x,frame.jump,frame.jump_held,frame.down,aim.aim,aim.attack,aim.skills)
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
		display.rpc_id(remote_id,_state(arena.blue),_state(actor),arena.get_node("Canvas/Status").text,_shots())

@rpc("any_peer","reliable")
func send_controls(tick: int, axis: float, jump: bool, held: bool, down: bool, aim: Vector2, attack: bool, skills: int) -> void:
	if not multiplayer.is_server() or multiplayer.get_remote_sender_id()!=remote_id or tick<=command.tick:
		return
	if not aim.is_finite() or not is_finite(axis):
		return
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
	var visible_shots := []
	for child in arena.get_children():
		if child.get_script()==preload("res://scripts/systems/pumpkin.gd"):
			visible_shots.append([child.global_position,Vector2.DOWN,Color.ORANGE,false])
		elif child.get_script()==preload("res://scripts/systems/strike.gd"):
			visible_shots.append([child.global_position,child.direction,child.stats.color,child.pierces])
		elif child.get_script()==preload("res://scripts/systems/shockwave.gd"):
			visible_shots.append([child.global_position+Vector2(child.side*child.traveled,-18),Vector2(child.side,0),Color.GREEN,true])
	return visible_shots

func _draw() -> void:
	for trace in traces:
		draw_line(trace[0],trace[0]-trace[1]*(64 if trace[3] else 17),trace[2],6)
		draw_circle(trace[0],4,Color.WHITE)

func _state(actor) -> Array:
	var c = actor.get_node("Combat")
	var s = c.get_node("Skills")
	return [actor.position,actor.velocity,c.aim,c.remaining,s.hp,s.ultimate,s.buff,s.center,s.shield,actor.is_on_floor(),actor.get_node("Visual").cast_anim,s.extra.head,s.extra.resonance,s.extra.flash,s.extra.effect_slot,s.extra.facing]

@rpc("authority","unreliable_ordered")
func display(blue: Array,red: Array,status: String,shots: Array) -> void:
	if not arena or arena.over:
		return
	traces = shots
	queue_redraw()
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
		c.queue_redraw()
		s.queue_redraw()
	arena.get_node("Canvas/Status").text = status

@rpc("authority","reliable")
func result(status: String) -> void:
	traces.clear()
	queue_redraw()
	arena.over = true
	arena.get_node("Canvas/Status").text = status
	arena.get_node("Canvas/Help").text = "Voltando à sala…"
