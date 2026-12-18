extends Node
# Procedural audio (synthesized in-code = no external files needed!)
var engine_player: AudioStreamPlayer
var engine_pitch := 1.0

var music_player: AudioStreamPlayer

func _ready():
	# MUSIC!
	music_player = AudioStreamPlayer.new()
	var stream = AudioStreamWAV.new()
	var f = FileAccess.open("res://assets/audio/music.wav", FileAccess.READ)
	if f:
		f.get_buffer(12)  # skip to fmt
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		f.seek(44)
		stream.data = f.get_buffer(f.get_length() - 44)
		f.close()
	else:
		push_error("Missing music file 'res://assets/audio/music.wav' — music stream will be silent (audio_manager.gd).")
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = stream.data.size() / 2
	music_player.stream = stream
	music_player.volume_db = -18
	add_child(music_player)
	music_player.play()
	# engine sound (generated loop!)!
	engine_player = AudioStreamPlayer.new()
	engine_player.stream = _make_engine_loop()
	engine_player.volume_db = -12
	add_child(engine_player)
	engine_player.play()

func _make_engine_loop() -> AudioStreamWAV:
	# synthesize engine hum (procedural!)!
	var rate = 22050
	var frames = rate / 2
	var data = PackedByteArray()
	data.resize(frames * 2)
	for i in range(frames):
		var t = float(i) / rate
		var v = sin(TAU * 60 * t) * 0.3 + sin(TAU * 120 * t) * 0.15 + randf() * 0.05
		var s = int(clamp(v, -1, 1) * 32000)
		data.encode_s16(i * 2, s)
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

func _process(_delta):
	var scene = get_tree().current_scene
	var player = scene.get_node_or_null("Player") if scene != null else null
	if player and engine_player:
		# pitch follows speed!
		engine_pitch = 0.8 + player.speed_kmh / 120.0
		engine_pitch = clamp(engine_pitch, 0.8, 3.0)
		engine_player.pitch_scale = engine_pitch

func play_effect(type: String):
	# one-shot effects!
	var p = AudioStreamPlayer.new()
	p.stream = _make_noise()
	p.volume_db = -6
	p.finished.connect(p.queue_free)
	add_child(p)
	p.play()

func _make_noise() -> AudioStreamWAV:
	var rate = 22050
	var frames = rate / 4
	var data = PackedByteArray()
	data.resize(frames * 2)
	for i in range(frames):
		var env = 1.0 - float(i) / frames
		var s = int((randf() * 2 - 1) * env * 25000)
		data.encode_s16(i * 2, s)
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav
