extends AudioStreamPlayer

var toggle := Button.new()
var muted := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var song := load("res://assets/audio/supernatural_mischief.mp3") as AudioStreamMP3
	song.loop = true
	stream = song
	volume_db = -13
	if DisplayServer.get_name() != "headless":
		play()
	var hud := CanvasLayer.new()
	hud.layer = 95
	add_child(hud)
	hud.add_child(toggle)
	toggle.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	toggle.offset_left = -43
	toggle.offset_right = -7
	toggle.offset_top = 7
	toggle.offset_bottom = 39
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	toggle.pressed.connect(_switch)
	toggle.draw.connect(_speaker)
	_refresh()

func _switch() -> void:
	muted = not muted
	stream_paused = muted
	_refresh()

func _refresh() -> void:
	toggle.tooltip_text = "Ativar música (P)" if muted else "Silenciar música (P)"
	toggle.queue_redraw()

func _speaker() -> void:
	var ink := Color("ff817a") if muted else Color("ffce79")
	toggle.draw_colored_polygon(PackedVector2Array([Vector2(7,13),Vector2(11,13),
		Vector2(17,8),Vector2(17,24),Vector2(11,19),Vector2(7,19)]),ink)
	if muted:
		for sign_y in [-1,1]:
			toggle.draw_line(Vector2(21,16-4*sign_y),Vector2(29,16+4*sign_y),ink,2,true)
	else:
		for radius in [6,10]:
			toggle.draw_arc(Vector2(18,16),radius,-0.85,0.85,14,ink,2,true)

func _exit_tree() -> void:
	stop()
	stream = null

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_music"):
		_switch()
