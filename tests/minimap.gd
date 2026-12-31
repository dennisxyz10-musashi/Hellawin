extends SceneTree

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

	var mini := Minimap.new()
	mini.world = world
	root.add_child(mini)
	await physics_frame

	var p := mini.map_to_mini(Vector2(world.WIDTH * 0.5, 940.0))
	check(p.x > 80.0 and p.x < 140.0, "projecao horizontal central correta")
	var markers := mini.visible_markers()
	check(markers.size() >= 10, "minimapa lista torres, cores e heroi")

	var fog_enemy = world.spawn(world.Kind.ZOMBIE, 1, 0, world.FOG[0].get_center())
	world.hero.position = world.SPAWN
	var hidden_found := false
	for m in mini.visible_markers():
		if m.pos.distance_to(mini.map_to_mini(fog_enemy.position)) < 1.5 and m.team == 1:
			hidden_found = true
	check(not hidden_found, "minimapa oculta inimigo na nevoa (VIS-01)")

	quit(1 if failed else 0)
