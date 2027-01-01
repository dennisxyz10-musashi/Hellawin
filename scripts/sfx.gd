extends Node

const POOL_SIZE := 8
const SAMPLE_RATE := 22050
const PRESETS := {
	"frost": [1440.0, 810.0, 0.24, "actions"],
	"ember": [280.0, 66.0, 0.26, "actions"],
	"slam": [176.0, 48.0, 0.23, "actions"],
	"wind": [390.0, 770.0, 0.22, "actions"],
	"focus": [620.0, 440.0, 0.045, "actions"],
	"attack": [420.0, 160.0, 0.12, "actions"],
	"skill": [520.0, 780.0, 0.14, "actions"],
	"hit": [190.0, 95.0, 0.08, "actions"],
	"coin": [880.0, 1320.0, 0.10, "actions"],
	"buy": [660.0, 990.0, 0.14, "actions"],
	"tower": [160.0, 75.0, 0.16, "ambient"],
	"blood_moon": [220.0, 110.0, 0.35, "ambient"],
}

const Kit = HeroDefinition.Kit

func cast_sound(kit: int) -> String:
	match kit:
		Kit.YETI: return "frost"
		Kit.BOITATA, Kit.CERBERUS, Kit.JACK: return "ember"
		Kit.TAURUS, Kit.FRANK, Kit.LYCAN: return "slam"
		Kit.BANSHEE, Kit.SACI, Kit.PHANTOM: return "wind"
	return "skill"

var variation := RandomNumberGenerator.new()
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
	p.pitch_scale = variation.randf_range(0.94,1.06) if channel=="actions" else 1.0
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
	var wav := _build_tone(float(spec[0]), float(spec[1]), float(spec[2]),event_name)
	cache[event_name] = wav
	return wav

func _build_tone(f0: float, f1: float, duration: float, event := "skill") -> AudioStreamWAV:
	var count := maxi(1, int(SAMPLE_RATE * duration))
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = event.hash()
	var low := 0.0
	var air := 0.0
	var cutoff := 0.08 if event in ["slam","ember","tower","blood_moon"] else 0.32
	for i in count:
		var t := float(i) / float(count)
		var freq := lerpf(f0, f1, 1.0-pow(1.0-t,3))
		phase += TAU * freq / float(SAMPLE_RATE)
		var noise := rng.randf_range(-1,1)
		low += cutoff*(noise-low)
		air += 0.032*(low-air)
		var hiss := low-air
		var env := (1.0-t)*minf(1.0,t*45.0)
		var body := sin(phase)
		match event:
			"attack","wind":
				body = hiss*1.65+body*0.12
				env *= sin(PI*t)
			"hit","tower","slam","blood_moon":
				body = body*0.8+sin(phase*1.51)*0.22+hiss*2.0+noise*0.62*exp(-36*t)
			"ember":
				body = low*2.4+noise*0.27*maxf(0,sin(phase*0.21))+body*0.29
			"frost","coin","buy":
				body = body*0.49+sin(phase*2.37)*0.29+sin(phase*3.14)*0.16+noise*exp(-27*t)*0.32
			"focus":
				body = (body*0.31+hiss)*env
			_:
				body = body*0.51+sin(phase*1.52)*0.23+hiss*0.67
		var sample := clampi(int(body * env * 14000.0), -32768, 32767)
		data[i * 2] = sample & 0xFF
		data[i * 2 + 1] = (sample >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
