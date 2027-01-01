extends AudioStreamPlayer

const CONFIG_PATH := "user://audio.cfg"
const DEFAULT_MUSIC := 0.30
var toggle := Button.new()
var detail := 2

func set_detail(value: int) -> void:
	detail = clampi(value,0,2)
	_save_volumes()

var muted := false
var reduced_motion := false
var volumes := {
	"music": DEFAULT_MUSIC,
	"actions": 0.85,
	"ambient": 0.70,
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	preload("res://scripts/interface_style.gd").style_root(get_tree().root)
	_load_volumes()
	var song := load("res://assets/audio/supernatural_mischief.mp3") as AudioStreamMP3
	song.loop = true
	stream = song
	_apply_music_volume()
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
	var icon := preload("res://assets/shared/icons/volume-x.svg") if muted else preload("res://assets/shared/icons/volume-2.svg")
	toggle.draw_texture(icon,Vector2(6,4),ink)

func _exit_tree() -> void:
	stop()
	stream = null

func get_volume(channel: String) -> float:
	return float(volumes.get(channel, 0.75))

func set_volume(channel: String, value: float) -> void:
	volumes[channel] = clampf(value, 0.0, 1.0)
	if channel == "music":
		_apply_music_volume()
	_save_volumes()

func channel_db(channel: String) -> float:
	var v := get_volume(channel)
	return -80.0 if v <= 0.001 else linear_to_db(v)

func _apply_music_volume() -> void:
	var v := get_volume("music")
	volume_db = -80.0 if v <= 0.001 else linear_to_db(v) - 10.0

func _load_volumes() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CONFIG_PATH) == OK:
		detail = clampi(int(cfg.get_value("display","detail",2)),0,2)
		reduced_motion = cfg.get_value("display","reduced_motion",false)
		for key in volumes.keys():
			volumes[key] = clampf(float(cfg.get_value("audio", key, volumes[key])), 0.0, 1.0)

func _save_volumes() -> void:
	var cfg := ConfigFile.new()
	for key in volumes.keys():
		cfg.set_value("audio", key, volumes[key])
	cfg.set_value("display","reduced_motion",reduced_motion)
	cfg.set_value("display","detail",detail)
	cfg.save(CONFIG_PATH)

func set_reduced_motion(enabled: bool) -> void:
	reduced_motion = enabled
	_save_volumes()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_music"):
		_switch()
