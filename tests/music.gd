extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var music = root.get_node("Music")
	await process_frame
	print(root.size,root.get_visible_rect(),music.toggle.get_global_rect())
	paused = true
	for state in [true,false]:
		var click := InputEventMouseButton.new()
		click.position = Vector2(root.get_visible_rect().size.x-25,22)
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = state
		root.push_input(click,true)
		await process_frame
	print("click ",music.muted)
	if not music.muted:
		quit(1)
		return
	var key := InputEventKey.new()
	key.physical_keycode = KEY_P
	key.pressed = true
	root.push_input(key,true)
	await process_frame
	quit(int(music.muted))
