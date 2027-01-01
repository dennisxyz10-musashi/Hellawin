extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var egypt := OS.get_cmdline_user_args().has("egypt")
	var world = load("res://scenes/maps/pharaoh_solo.tscn" if egypt else "res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await create_timer(3.0).timeout
	var samples: Array[int] = []
	var start := Time.get_ticks_usec()
	var last := start
	while last-start < 10000000:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples.append(now-last)
		last = now
	samples.sort()
	print(world.name+" %s | %.1f FPS | p95 %.2f ms | %d frames | partida %.1f s" % [
		root.size, samples.size()*1e6/(last-start), samples[ceili(samples.size()*0.95)-1]/1000.0, samples.size(), world.elapsed])
	var result := int(world.elapsed<10)
	world.queue_free()
	var player := root.get_node("Music") as AudioStreamPlayer
	player.stop()
	player.stream = null
	# Aguarde a fila de áudio liberar a reprodução antes de encerrar a Godot.
	await create_timer(0.25).timeout
	quit(result)
