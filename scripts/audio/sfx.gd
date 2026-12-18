extends Node
## Autoload "Sfx": efeitos sonoros e música de fundo. Tecla M liga/desliga a música.

const SFX_DIR := "res://Assets/sfx/"

var sfx_volume_db := -3.0
var music_volume_db := -17.0
var music_on := true

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.volume_db = music_volume_db
	var stream := _get_stream("music")
	if stream != null:
		_music.stream = stream
		_music.finished.connect(func() -> void: _music.play())
		add_child(_music)
		_music.play()


func _get_stream(sfx_name: String) -> AudioStream:
	if _streams.has(sfx_name):
		return _streams[sfx_name]
	var path := SFX_DIR + sfx_name + ".wav"
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path) as AudioStream
	_streams[sfx_name] = s
	return s


func play(sfx_name: String, pitch: float = 1.0, volume_offset_db: float = 0.0) -> void:
	var s := _get_stream(sfx_name)
	if s == null:
		return
	for p in _pool:
		if not p.playing:
			p.stream = s
			p.pitch_scale = pitch
			p.volume_db = sfx_volume_db + volume_offset_db
			p.play()
			return
	var first := _pool[0]
	first.stream = s
	first.pitch_scale = pitch
	first.volume_db = sfx_volume_db + volume_offset_db
	first.play()


func play_varied(sfx_name: String, spread: float = 0.12) -> void:
	play(sfx_name, 1.0 + randf_range(-spread, spread))


## Abaixa a música do jogo (ex.: durante uma memória) e restaura depois.
func duck_music(db: float = -40.0, time: float = 0.8) -> void:
	if _music != null and is_instance_valid(_music):
		create_tween().tween_property(_music, "volume_db", db, time)


func restore_music(time: float = 1.2) -> void:
	if _music != null and is_instance_valid(_music):
		create_tween().tween_property(_music, "volume_db", music_volume_db, time)


func set_music_on(value: bool) -> void:
	music_on = value
	if _music != null:
		_music.stream_paused = not value


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		set_music_on(not music_on)
