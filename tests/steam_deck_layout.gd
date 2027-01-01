extends SceneTree

var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("OK " if ok else "FALHA ", label)
	failed = failed or not ok

func run() -> void:
	root.size = Vector2i(1280, 800)
	for path in [
		"res://scenes/ui/home.tscn",
		"res://scenes/ui/bots_select.tscn",
		"res://scenes/ui/private_lobby.tscn",
	]:
		var scene = load(path).instantiate()
		root.add_child(scene)
		current_scene = scene
		await physics_frame
		check(is_instance_valid(scene), "cena carrega em 1280x800: " + path.get_file())
		if scene.name=="Home":
			await process_frame
			var buttons: Array = scene.entries.duplicate()
			buttons.append_array([scene.history_button,scene.settings,scene.expedition,scene.egypt_button])
			for i in buttons.size():
				var button: Button = buttons[i]
				var bounds := button.get_global_rect()
				var clear := root.get_visible_rect().encloses(bounds)
				for j in i:
					clear = clear and not bounds.intersects(buttons[j].get_global_rect())
				check(clear and button.focus_mode==Control.FOCUS_ALL,"área e foco de "+button.text)
			check(scene.egypt_button.find_valid_focus_neighbor(SIDE_TOP)==scene.expedition,"direcional da prévia ao Solo")
			check(scene.expedition.find_valid_focus_neighbor(SIDE_BOTTOM)==scene.egypt_button,"direcional do Solo à prévia")
		scene.queue_free()
		await physics_frame

	quit(1 if failed else 0)
