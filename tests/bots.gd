extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var scene = load("res://scenes/maps/bots.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	Input.action_press("key_next_hero")
	await physics_frame
	Input.action_release("key_next_hero")
	Input.action_press("key_jump")
	await physics_frame
	Input.action_release("key_jump")
	await physics_frame
	var picks := {}
	for actor in scene.fighters:
		picks[actor.get_node("Combat").index]=true
	if picks.size()!=6 or scene.choosing:
		print("FALHA escolha")
		quit(1)
		return
	print("OK seleção de seis heróis")
	scene.attach_bot(scene.fighters[0])
	for i in 5400:
		await physics_frame
		if scene.over:
			print("OK resultado em ",i/60.0," s ",scene.get_node("Canvas/Status").text)
			quit(0)
			return
	print("FALHA partida não terminou")
	quit(1)
