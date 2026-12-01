extends Control

@onready var character_name_label = $VBoxContainer/CharacterName
@onready var dialogue_text = $VBoxContainer/DialogueText
@onready var english_text = $VBoxContainer/EnglishText
@onready var audio_button = $VBoxContainer/AudioButton
@onready var continue_indicator = $VBoxContainer/ContinueIndicator

var is_visible_dialog = false
var current_audio_player: AudioStreamPlayer

func _ready():
	visible = false
	audio_button.pressed.connect(_on_audio_pressed)

func show_dialogue(character: String, dialogue_data: Dictionary):
	character_name_label.text = character
	dialogue_text.text = dialogue_data.get("text", "")
	english_text.text = dialogue_data.get("english", "")

	visible = true
	is_visible_dialog = true

	# Play audio if available
	if "audio" in dialogue_data and dialogue_data["audio"]:
		play_audio(dialogue_data["audio"])

func hide_dialogue():
	visible = false
	is_visible_dialog = false
	if current_audio_player:
		current_audio_player.stop()

func play_audio(audio_path: String):
	if current_audio_player:
		current_audio_player.queue_free()

	current_audio_player = AudioStreamPlayer.new()
	add_child(current_audio_player)

	var audio_stream = load(audio_path)
	if audio_stream:
		current_audio_player.stream = audio_stream
		current_audio_player.play()
	else:
		push_warning("Could not load audio: " + audio_path)

func _on_audio_pressed():
	if current_audio_player and not current_audio_player.playing:
		current_audio_player.play()

func _input(event):
	if is_visible_dialog and event is InputEventKey and event.pressed:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			hide_dialogue()
			get_tree().root.get_child(0).get_node("Town/Leo").end_dialogue() if get_tree().root.get_child(0).has_node("Town/Leo") else null
