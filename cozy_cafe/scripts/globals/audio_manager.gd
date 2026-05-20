extends Node

# Gerenciador de áudio leve — usa AudioStreamPlayer com tons procedurais
# quando não há arquivo de áudio real disponível.

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_pool_size := 8

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Master"
	_music_player.volume_db = -10.0
	add_child(_music_player)
	for i in _sfx_pool_size:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.volume_db = -5.0
		add_child(p)
		_sfx_players.append(p)

func play_sfx(type: String) -> void:
	# Gera beeps simples para feedback sem arquivo externo
	var player := _get_free_sfx()
	if not player:
		return
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = 22050.0
	stream.buffer_length = 0.1
	player.stream = stream
	player.play()
	var pb: AudioStreamGeneratorPlayback = player.get_stream_playback()
	if not pb:
		return
	var freq: float = 440.0
	match type:
		"correct":  freq = 660.0
		"wrong":    freq = 220.0
		"serve":    freq = 880.0
		"timeout":  freq = 180.0
		"coin":     freq = 990.0
		"click":    freq = 550.0
	var frames := int(stream.mix_rate * 0.08)
	for i in frames:
		var t := float(i) / stream.mix_rate
		var env := 1.0 - (float(i) / frames)
		pb.push_frame(Vector2(sin(TAU * freq * t) * env * 0.3,
		                      sin(TAU * freq * t) * env * 0.3))

func _get_free_sfx() -> AudioStreamPlayer:
	for p in _sfx_players:
		if not p.playing:
			return p
	return _sfx_players[0]
