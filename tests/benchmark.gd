extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	var world = load("res://scenes/maps/neon_graveyard.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world.overview = true
	await create_timer(3.0).timeout
	var samples: Array[float] = []
	var start := Time.get_ticks_usec()
	var last := start
	while last - start < 15000000:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples.append((now-last)/1000.0)
		last = now
	samples.sort()
	print("BENCH %s %s %.1f FPS p95 %.2f ms %d frames %d units %d pads" % [
		RenderingServer.get_video_adapter_name(),root.size,samples.size()*1000000.0/(last-start),
		samples[floori(samples.size()*0.95)],samples.size(),world.units.size(),Input.get_connected_joypads().size()])
	root.get_node("Music").stop()
	await create_timer(0.3).timeout
	quit()
