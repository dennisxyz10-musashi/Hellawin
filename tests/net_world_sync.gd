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

	var hidden = world.spawn(world.Kind.ZOMBIE, 1, 0, world.FOG[0].get_center())
	var snap_out := NetWorldSync.build_team_snapshot(world, 0, [world.SPAWN])
	check(snap_out.wave == world.wave and snap_out.xp.size() == 2, "metadados do mundo sincronizados")

	var leaked := false
	for u in snap_out.units:
		if u.id == hidden.get_instance_id():
			leaked = true
	check(not leaked, "snapshot de rede nao vaza unidade oculta na nevoa (VIS-01)")

	var snap_in := NetWorldSync.build_team_snapshot(world, 0, [world.FOG[0].get_center()])
	var seen := false
	for u in snap_in.units:
		if u.id == hidden.get_instance_id():
			seen = true
	check(seen, "snapshot inclui unidade quando aliado entra na mesma nevoa")

	quit(1 if failed else 0)
