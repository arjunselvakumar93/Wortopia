extends Node

## Audio management (music and SFX)
class_name AudioManager

var current_music: AudioStreamPlayer = null
var current_location: String = ""

@export var master_volume: float = 0.8
@export var music_volume: float = 0.6
@export var sfx_volume: float = 0.8

func _ready() -> void:
	AudioServer.set_bus_mute(0, false)
	GameManager.instance.location_changed.connect(_on_location_changed)

func _on_location_changed(new_location: String) -> void:
	current_location = new_location
	play_location_music(new_location)

func play_location_music(location: String) -> void:
	var music_path = "res://assets/audio/music/location_" + location + ".ogg"

	if current_music:
		current_music.stop()

	var music_file = load(music_path)
	if music_file:
		current_music = AudioStreamPlayer.new()
		add_child(current_music)
		current_music.stream = music_file
		current_music.bus = "Music"
		current_music.play()

func play_sfx(sfx_name: String, volume_db: float = 0.0) -> void:
	var sfx_path = "res://assets/audio/sfx/" + sfx_name + ".ogg"
	var sfx_file = load(sfx_path)

	if sfx_file:
		var sfx_player = AudioStreamPlayer.new()
		add_child(sfx_player)
		sfx_player.stream = sfx_file
		sfx_player.bus = "SFX"
		sfx_player.volume_db = volume_db
		sfx_player.finished.connect(sfx_player.queue_free)
		sfx_player.play()

func set_music_volume(volume: float) -> void:
	music_volume = clamp(volume, 0.0, 1.0)
	var bus_idx = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus_idx, linear2db(music_volume))

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)
	var bus_idx = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus_idx, linear2db(sfx_volume))
