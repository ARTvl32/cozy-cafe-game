extends Node

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_pool_size := 8
var _music_pos: float = 0.0

const _SAMPLE_RATE: float = 22050.0
const _BPM: float = 76.0
const _BEATS_PER_CHORD: int = 4

# Progressão lofi: Cm7 → Fm7 → Bb7 → Ebmaj7
const _CHORDS: Array = [
	[130.81, 155.56, 196.00, 233.08],  # Cm7   (C3 Eb3 G3 Bb3)
	[174.61, 207.65, 261.63, 311.13],  # Fm7   (F3 Ab3 C4 Eb4)
	[116.54, 146.83, 174.61, 233.08],  # Bb7   (Bb2 D3 F3 Bb3)
	[155.56, 196.00, 233.08, 293.66],  # Ebmaj7(Eb3 G3 Bb3 D4)
]

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Master"
	_music_player.volume_db = -20.0
	add_child(_music_player)
	for i in _sfx_pool_size:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		p.volume_db = -5.0
		add_child(p)
		_sfx_players.append(p)
	_start_music()

func _start_music() -> void:
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = _SAMPLE_RATE
	stream.buffer_length = 0.5
	_music_player.stream = stream
	_music_player.play()

func _process(_delta: float) -> void:
	if not _music_player.playing:
		return
	var pb := _music_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if not pb:
		return
	var to_fill: int = pb.get_frames_available()
	for _i in to_fill:
		var s: float = _music_sample(_music_pos)
		pb.push_frame(Vector2(s, s))
		_music_pos += 1.0

func _music_sample(pos: float) -> float:
	var beat_len: float = _SAMPLE_RATE * 60.0 / _BPM
	var chord_len: float = beat_len * float(_BEATS_PER_CHORD)
	var prog_len: float = chord_len * float(_CHORDS.size())

	var t: float = pos / _SAMPLE_RATE
	var loop_pos: float = fmod(pos, prog_len)
	var chord_idx: int = int(loop_pos / chord_len) % _CHORDS.size()
	var chord_pos: float = fmod(loop_pos, chord_len)
	var chord: Array = _CHORDS[chord_idx]

	var env: float = _chord_envelope(chord_pos, chord_len)

	# Pad: senos suaves com chorus leve
	var pad: float = 0.0
	for freq in chord:
		var f: float = float(freq)
		pad += sin(TAU * f * t) * 0.10
		pad += sin(TAU * f * 2.0 * t) * 0.018       # 2° harmônico
		pad += sin(TAU * f * 1.004 * t) * 0.028      # chorus (leve detune)

	# Baixo nos beats 1 e 3 de cada acorde
	var bass_freq: float = float(chord[0]) * 0.5
	var beat_pos: float = fmod(chord_pos, beat_len)
	var on_beat: bool = fmod(chord_pos, beat_len * 2.0) < beat_len
	var bass_env: float = exp(-beat_pos / (beat_len * 0.35)) if on_beat else 0.0
	var bass: float = sin(TAU * bass_freq * t) * bass_env * 0.14

	# Crackle de vinil bem sutil
	var crackle: float = (randf() - 0.5) * 0.005

	return (pad * env + bass + crackle) * 0.45

func _chord_envelope(pos: float, length: float) -> float:
	var attack: float = length * 0.12
	var release: float = length * 0.18
	if pos < attack:
		return pos / attack
	if pos > length - release:
		return (length - pos) / release
	return 1.0

func set_music_volume(db: float) -> void:
	music_volume_db = db
	_music_player.volume_db = db

var music_volume_db: float = -20.0

func play_sfx(type: String) -> void:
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
