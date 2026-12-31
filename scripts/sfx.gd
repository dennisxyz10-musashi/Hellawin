extends Node

const POOL_SIZE := 8
const SAMPLE_RATE := 22050
const PRESETS := {
	"attack": [420.0, 260.0, 0.07, "actions"],
	"skill": [520.0, 780.0, 0.14, "actions"],
	"hit": [190.0, 95.0, 0.08, "actions"],
	"coin": [880.0, 1320.0, 0.10, "actions"],
	"buy": [660.0, 990.0, 0.14, "actions"],
	"tower": [160.0, 75.0, 0.16, "ambient"],
	"blood_moon": [220.0, 110.0, 0.35, "ambient"],
}

var players: Array[AudioStreamPlayer] = []
var cache := {}
var cursor := 0
var last_played := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)

func play(event_name: String) -> bool:
	if not PRESETS.has(event_name):
		return false
	if DisplayServer.get_name() == "headless":
		return true
	var now := Time.get_ticks_msec()
	if now-last_played.get(event_name,-1000)<120:
		return false
	last_played[event_name] = now
	var stream := _get_stream(event_name)
	if stream == null or players.is_empty():
		return false
	var channel: String = PRESETS[event_name][3]
	var p := players[cursor]
	cursor = (cursor + 1) % players.size()
	p.stream = stream
	var music := get_node_or_null("/root/Music")
	p.volume_db = music.channel_db(channel) - 17.0 if music else -12.0
	p.play()
	return true

func _get_stream(event_name: String) -> AudioStream:
	if cache.has(event_name):
		return cache[event_name]
	for ext in ["ogg", "wav"]:
		var path := "res://assets/audio/sfx/%s.%s" % [event_name, ext]
		if ResourceLoader.exists(path):
			var loaded := load(path) as AudioStream
			if loaded:
				cache[event_name] = loaded
				return loaded
	var spec: Array = PRESETS[event_name]
	var wav := _build_tone(float(spec[0]), float(spec[1]), float(spec[2]))
	cache[event_name] = wav
	return wav

func _build_tone(f0: float, f1: float, duration: float) -> AudioStreamWAV:
	var count := maxi(1, int(SAMPLE_RATE * duration))
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in count:
		var t := float(i) / float(count)
		var freq := lerpf(f0, f1, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env := (1.0 - t) * minf(1.0, t * 20.0)
		var sample := clampi(int(sin(phase) * env * 14000.0), -32768, 32767)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
