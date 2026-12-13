extends Node
## مدير الصوت: يبني الباصات، يولّد كل الأصوات برمجيًا، ويستخدم pool ثابتًا من المشغلات.

const SFX_POOL_SIZE: int = 16
const UI_POOL_SIZE: int = 6
const BUS_CONFIG: Array[Dictionary] = [
	{"name": &"Music", "db": -16.0},
	{"name": &"Ambience", "db": -14.0},
	{"name": &"SFX", "db": -7.0},
	{"name": &"UI", "db": -11.0},
]

## كل الأصوات المولّدة (اسم -> AudioStreamWAV).
var streams: Dictionary = {}
## المشغلات الجاهزة للمؤثرات.
var _sfx_players: Array[AudioStreamPlayer] = []
var _ui_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer
var _sfx_cursor: int = 0
var _ui_cursor: int = 0
var _ready_done: bool = false


func _ready() -> void:
	_build_buses()
	streams = SfxSynth.build_all()
	_build_players()
	Settings.changed.connect(_on_settings_changed)
	Settings.apply_audio()
	_ready_done = true


func _build_buses() -> void:
	for entry in BUS_CONFIG:
		var bus_name: StringName = entry["name"]
		if AudioServer.get_bus_index(bus_name) < 0:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")
		var bus_idx := AudioServer.get_bus_index(bus_name)
		if bus_idx >= 0:
			AudioServer.set_bus_volume_db(bus_idx, float(entry["db"]))


func _build_players() -> void:
	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		p.name = "Sfx%d" % i
		add_child(p)
		_sfx_players.append(p)
	for i in UI_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = &"UI"
		p.name = "Ui%d" % i
		add_child(p)
		_ui_players.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "Music"
	_music_player.bus = &"Music"
	add_child(_music_player)
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.name = "Ambience"
	_ambience_player.bus = &"Ambience"
	add_child(_ambience_player)


func _on_settings_changed() -> void:
	Settings.apply_audio()


## يشغّل مؤثرًا صوتيًا من الـ pool. لا ينشئ مشغّلًا جديدًا أبدًا.
func play_sfx(sound: StringName, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not streams.has(sound):
		return
	var player := _next(_sfx_players, true)
	_trigger(player, streams[sound] as AudioStream, volume_db, pitch)


## يشغّل صوت واجهة.
func play_ui(sound: StringName, volume_db: float = 0.0) -> void:
	if not streams.has(sound):
		return
	var player := _next(_ui_players, false)
	_trigger(player, streams[sound] as AudioStream, volume_db, 1.0)


func _next(pool: Array[AudioStreamPlayer], sfx: bool) -> AudioStreamPlayer:
	if sfx:
		_sfx_cursor = (_sfx_cursor + 1) % pool.size()
		return pool[_sfx_cursor]
	_ui_cursor = (_ui_cursor + 1) % pool.size()
	return pool[_ui_cursor]


func _trigger(player: AudioStreamPlayer, stream: AudioStream, volume_db: float, pitch: float) -> void:
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch, 0.3, 3.0)
	player.play()


## يبدأ موسيقى العاصفة والحلقة المحيطية (بلا تكرار مشغلات).
func start_ambience() -> void:
	if streams.has(&"music_storm"):
		_music_player.stream = streams[&"music_storm"] as AudioStream
		_music_player.volume_db = -60.0
		_music_player.play()
		var tw := create_tween()
		tw.tween_property(_music_player, "volume_db", 0.0, 1.5)
	if streams.has(&"ambience_wind"):
		_ambience_player.stream = streams[&"ambience_wind"] as AudioStream
		_ambience_player.play()


func stop_ambience() -> void:
	_music_player.stop()
	_ambience_player.stop()


## يخفض الموسيقى أثناء الإيقاف المؤقت.
func duck_music(ducked: bool) -> void:
	if not is_instance_valid(_music_player):
		return
	var target := -14.0 if ducked else 0.0
	var tw := create_tween()
	tw.tween_property(_music_player, "volume_db", target, 0.25)
